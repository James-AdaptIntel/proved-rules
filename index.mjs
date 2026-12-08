// One way to call any rule in this library.
//
//   import { list, describe, run } from 'uk-proved-rules';
//   const answer = await run('cdpa_duration', facts);
//
// This file is for Node: it reads each rule's rule.json and recorded hash from disk.
// The per-rule modules (rules/<name>/<name>.mjs and run_model.mjs) have no such need
// and still run in a browser.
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

// The hash recorded for the built module, the same value check.py's module_is_current reads.
function moduleHash(folder, name) {
  const module = `${name}.mjs`;
  const lines = readFileSync(`${folder}${module}.sha256`, 'utf8').split('\n');
  for (const line of lines) {
    const [digest, , file] = [line.slice(0, 64), line.slice(64, 66), line.slice(66)];
    if (file === module) return digest;
  }
  throw new Error(`${module}.sha256 has no line for ${module}`);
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

export async function run(name, facts, { today: given } = {}) {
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

  const now = given instanceof Date ? given.toISOString().slice(0, 10) : (given ?? today());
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
