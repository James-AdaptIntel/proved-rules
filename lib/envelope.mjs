// What every answer is wrapped in, and the checks made on the way to it: the facts against
// the rule's input description, the answer against its output description, and the status,
// caution and review date that travel with the answer.
//
// Nothing here needs Node. index.mjs (Node) and browser.mjs (a browser) both call it, so
// the two give the same answer for the same rule and facts. What differs between them is
// how a rule's description and module are found, and whether the module's hash is checked
// where it runs: see the top of each file.
import { validate } from './schema.mjs';

const MAX_JOINED_PROBLEMS = 50;

// The caller's facts were not accepted. `problems` is a list of plain sentences.
export class RuleInputError extends Error {
  constructor(problems) {
    const shown = problems.length > MAX_JOINED_PROBLEMS
      ? `${problems.slice(0, MAX_JOINED_PROBLEMS).join('; ')}; ... and ${problems.length - MAX_JOINED_PROBLEMS} more`
      : problems.join('; ');
    super(`The facts were not accepted: ${shown}`);
    this.name = 'RuleInputError';
    this.problems = problems;
  }
}

const isPlainSchema = schema => typeof schema === 'object' && schema !== null && !Array.isArray(schema);
const MAX_SNAPSHOT_DEPTH = 32;

function collectPropertySchema(schema, key, depth = 0) {
  if (!isPlainSchema(schema) || depth > MAX_SNAPSHOT_DEPTH) return undefined;
  if (isPlainSchema(schema.properties) && Object.hasOwn(schema.properties, key)) {
    return schema.properties[key];
  }
  for (const kw of ['allOf', 'anyOf', 'oneOf']) {
    if (!Array.isArray(schema[kw])) continue;
    for (const sub of schema[kw]) {
      const found = collectPropertySchema(sub, key, depth + 1);
      if (found !== undefined) return found;
    }
  }
  for (const kw of ['then', 'else']) {
    if (!isPlainSchema(schema[kw])) continue;
    const found = collectPropertySchema(schema[kw], key, depth + 1);
    if (found !== undefined) return found;
  }
  return undefined;
}

function snapshot(value, schema, seen = new WeakSet(), depth = 0) {
  if (typeof value !== 'object' || value === null) return value;
  if (depth > MAX_SNAPSHOT_DEPTH) return value;
  if (!isPlainSchema(schema)) return value;
  if (schema.type !== undefined) {
    const wanted = Array.isArray(schema.type) ? schema.type : [schema.type];
    const wantType = Array.isArray(value) ? 'array' : 'object';
    if (!wanted.includes(wantType)) return value;
  }
  if (seen.has(value)) return value;
  if (Array.isArray(value)) {
    if (schema.maxItems !== undefined && value.length > schema.maxItems) {
      return value;
    }
    seen.add(value);
    try {
      const out = new Array(value.length);
      const itemSchema = schema.items;
      for (let i = 0; i < value.length; i += 1) {
        out[i] = snapshot(value[i], itemSchema, seen, depth + 1);
      }
      return out;
    } finally {
      seen.delete(value);
    }
  }
  const out = {};
  seen.add(value);
  try {
    for (const key of Object.keys(value)) {
      const subSchema = collectPropertySchema(schema, key);
      Object.defineProperty(out, key, {
        value: snapshot(value[key], subSchema, seen, depth + 1),
        enumerable: true,
        writable: true,
        configurable: true,
      });
    }
    return out;
  } finally {
    seen.delete(value);
  }
}

const STATUS = {
  proved: () => 'Proved by machine to keep its own stated claims. That does not show the reading of the source is right.',
  reviewed: by => `Reviewed by ${by.name} (${by.role}) on ${by.date}.`,
};

// The sentence that says how far a rule can be trusted. `rule` is what describe() returns.
export const statusSentence = rule => STATUS[rule.status](rule.reviewed_by);

// For a rule whose source has since been replaced: the sentence that says so and names the
// rule written for the source as it now stands. Empty for any other rule. A rule's name
// stays tied to one version of its source (see "When a source changes" in CONTRIBUTING.md).
export const supersededSentence = rule => (rule.superseded_by
  ? `This rule follows its source as it stood up to ${rule.in_force_to}; for the source as it stands after that day, use the rule ${rule.superseded_by}.`
  : '');

const today = () => new Date().toISOString().slice(0, 10);

// The day to compare with a rule's review date: today, or the day the caller gives as a Date
// or as text written YYYY-MM-DD. Anything else is an error, since text in another form would
// compare wrongly without saying so.
export function dayOf(given) {
  if (given === undefined || given === null) return today();
  if (given instanceof Date && !Number.isNaN(given.getTime())) {
    const year = given.getUTCFullYear();
    if (year >= 1 && year <= 9999) {
      const iso = given.toISOString().slice(0, 10);
      if (/^\d{4}-\d{2}-\d{2}$/.test(iso)) return iso;
    }
  }
  if (typeof given === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(given)) {
    const date = new Date(`${given}T00:00:00Z`);
    if (!Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === given) return given;
  }
  throw new TypeError('the "today" option must be a Date or a date written YYYY-MM-DD');
}

// Checks the facts, runs the rule and wraps its answer. `name` is the name the caller asked
// for, `rule` is what describe() returns, `now` is a day from dayOf(), and `load` hands back
// the rule's entry function. `load` is called only once the facts have been accepted.
export async function answerFrom(name, rule, facts, now, load) {
  let plain;
  try {
    plain = snapshot(facts, rule.input);
  } catch (error) {
    if (error instanceof RangeError) {
      throw new RuleInputError(['these facts are too deep to inspect here']);
    }
    throw error;
  }
  const problems = validate(rule.input, plain);
  if (problems.length > 0) throw new RuleInputError(problems);

  const entry = await load();
  let answer;
  try {
    answer = entry(plain);
  } catch (error) {
    // A wrapper refuses facts it does not model with a RangeError. JavaScript raises the
    // same kind of error when the facts are too many to work through.
    if (error instanceof RangeError) {
      throw new RuleInputError([/call stack/i.test(error.message)
        ? 'these facts are too large for this rule to work out here (too many weeks or items)'
        : error.message]);
    }
    throw error;
  }
  const wrong = validate(rule.output, answer);
  if (wrong.length > 0) {
    throw new Error(`The description of ${name} (rule.json) does not fit what it returned: ${wrong.join('; ')}`);
  }

  const past = now > rule.review_by;
  const superseded = supersededSentence(rule);
  const caution = [
    statusSentence(rule),
    rule.caution,
    ...(superseded ? [superseded] : []),
    ...(past ? [`This rule was due to be read against its source again by ${rule.review_by}, and that date has passed, so the source may have changed.`] : []),
  ].join(' ');

  return {
    rule: rule.name,
    title: rule.title,
    answer,
    status: rule.status,
    reviewed_by: rule.reviewed_by,
    caution,
    sources: rule.sources,
    applies_in: rule.applies_in,
    checked_on: rule.checked_on,
    review_by: rule.review_by,
    past_review_date: past,
    not_covered: rule.not_covered,
    ...(rule.figures_on_file ? { figures_on_file: rule.figures_on_file } : {}),
    ...(rule.in_force_from ? { in_force_from: rule.in_force_from } : {}),
    ...(rule.in_force_to ? { in_force_to: rule.in_force_to } : {}),
    ...(rule.superseded_by ? { superseded_by: rule.superseded_by } : {}),
    module_sha256: rule.module_sha256,
    ...(rule.wrapper_sha256 ? { wrapper_sha256: rule.wrapper_sha256 } : {}),
    ...(rule.rule_json_sha256 ? { rule_json_sha256: rule.rule_json_sha256 } : {}),
  };
}
