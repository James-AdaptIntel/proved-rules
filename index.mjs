// One way to call any rule in this library.
//
//   import { list, describe, run } from 'uk-proved-rules';
//   const answer = await run('cdpa_duration', facts);
//
// This file is for Node: it reads each rule's rule.json and recorded hash from disk.
// The per-rule modules (rules/<name>/<name>.mjs and run_model.mjs) have no such need
// and still run in a browser.
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { validate } from './lib/schema.mjs';

const RULES = fileURLToPath(new URL('./rules/', import.meta.url));

// The caller's facts were not accepted. `problems` is a list of plain sentences.
export class RuleInputError extends Error {
  constructor(problems) {
    super(`The facts were not accepted: ${problems.join('; ')}`);
    this.name = 'RuleInputError';
    this.problems = problems;
  }
}

export function list() {
  return readdirSync(RULES, { withFileTypes: true })
    .filter(entry => entry.isDirectory() && existsSync(`${RULES}${entry.name}/rule.json`))
    .map(entry => entry.name)
    .sort();
}

function known(name) {
  const names = list();
  if (typeof name !== 'string' || !names.includes(name)) {
    throw new Error(`Unknown rule ${JSON.stringify(name)}. The rules are: ${names.join(', ')}`);
  }
  return `${RULES}${name}/`;
}

// The hash of the built module as it is on disk, which must be the one recorded for it (the
// value check.py's module_is_current reads). A module that has been changed since it was
// checked is refused here. The hash covers the module built from MODEL.bend and nothing
// else: not run_model.mjs and not rule.json.
function moduleHash(folder, name) {
  const module = `${name}.mjs`;
  const lines = readFileSync(`${folder}${module}.sha256`, 'utf8').split('\n').map(line => line.trimEnd());
  const line = lines.find(each => each.slice(66) === module);
  if (line === undefined) throw new Error(`${module}.sha256 has no line for ${module}`);
  const recorded = line.slice(0, 64);
  const onDisk = createHash('sha256').update(readFileSync(`${folder}${module}`)).digest('hex');
  if (onDisk !== recorded) {
    throw new Error(`${module} is not the file its recorded hash names (${module}.sha256), so it is not the module that was checked. Restore it, or rebuild it with rules/${name}/build.sh.`);
  }
  return recorded;
}

export function describe(name) {
  const folder = known(name);
  const rule = JSON.parse(readFileSync(`${folder}rule.json`, 'utf8'));
  return { ...rule, module_sha256: moduleHash(folder, name) };
}

const STATUS = {
  proved: () => 'Proved by machine to keep its own stated claims. That does not show the reading of the source is right.',
  reviewed: by => `Reviewed by ${by.name} (${by.role}) on ${by.date}.`,
};

// The sentence that says how far a rule can be trusted. `rule` is what describe() returns.
export const statusSentence = rule => STATUS[rule.status](rule.reviewed_by);

const today = () => new Date().toISOString().slice(0, 10);

// The day to compare with a rule's review date: today, or the day the caller gives as a Date
// or as text written YYYY-MM-DD. Anything else is an error, since text in another form would
// compare wrongly without saying so.
function dayOf(given) {
  if (given === undefined || given === null) return today();
  if (given instanceof Date && !Number.isNaN(given.getTime())) return given.toISOString().slice(0, 10);
  if (typeof given === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(given)) {
    const date = new Date(`${given}T00:00:00Z`);
    if (!Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === given) return given;
  }
  throw new TypeError('the "today" option must be a Date or a date written YYYY-MM-DD');
}

export async function run(name, facts, { today: given } = {}) {
  const now = dayOf(given);
  const rule = describe(name);
  const folder = known(name);
  const problems = validate(rule.input, facts);
  if (problems.length > 0) throw new RuleInputError(problems);

  const module = await import(pathToFileURL(`${folder}${rule.entry.module}`).href);
  let answer;
  try {
    answer = module[rule.entry.export](facts);
  } catch (error) {
    // A wrapper refuses facts it does not model with a RangeError. Node raises the same
    // kind of error when the facts are too many to work through.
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
  const caution = [
    statusSentence(rule),
    rule.caution,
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
    module_sha256: rule.module_sha256,
  };
}
