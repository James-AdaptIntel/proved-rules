// The answers a rule gives to its own worked examples, as JSON on standard output. Used by
// mutation_check.py to see whether a planted mistake changes a worked example:
//
//   node lib/answers.mjs rules/cdpa_duration
//
// The facts are built as everywhere else (lib/examples.mjs) and passed to the function that
// rule.json names as its entry. A case the rule refuses (a wrapper refuses with a RangeError)
// is answered {refused: <its message>}; any other error stops the run.
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

import { workedExamples } from './examples.mjs';

const folder = resolve(process.argv[2] ?? '.');
const rule = JSON.parse(readFileSync(`${folder}/rule.json`, 'utf8'));
const entry = (await import(pathToFileURL(`${folder}/${rule.entry.module}`).href))[rule.entry.export];
const examples = await workedExamples(folder);
const answer = facts => {
  try {
    return entry(facts);
  } catch (error) {
    if (error instanceof RangeError) return { refused: error.message };
    throw error;
  }
};
process.stdout.write(JSON.stringify(examples.map(({ facts }) => answer(facts))));
