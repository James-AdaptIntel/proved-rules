// A whole file of cases through one rule, one at a time.
//
//   node lib/batch.mjs motor_finance_redress < agreements.jsonl > answers.jsonl
//
// Each input line is the facts for one case, as JSON, with an optional "id" of your own.
// Each gives one output line, in the same order:
//
//   {"line": 1, "id": "A1", "answer": {...}}       the rule's answer
//   {"line": 2, "id": "A2", "refused": ["..."]}    the facts were not accepted, and why
//   {"line": 3, "error": "..."}                    the library failed; please report it
//
// "line" is the line of the input. Blank lines are passed over. A line that cannot be
// answered does not stop the run. Input is read a line at a time, so memory does not grow
// with the size of the file.
//
// The checks are those of run() in index.mjs: the built module must be the one whose hash
// is recorded, the facts must fit the rule's description and so must the answer. What
// run() puts round every answer (status, caution, sources) is the same for the whole file,
// so it is not repeated on each line: the status and caution are written once to the error
// output, with the counts at the end.
//
// The exit status is 0 when every line was answered or refused, 1 if any line failed and
// 2 if the run could not start.
import { once } from 'node:events';
import { realpathSync } from 'node:fs';
import { createInterface } from 'node:readline';
import { pathToFileURL } from 'node:url';

import { assertSafeEntryModule, describe } from '../index.mjs';
import { answerFrom, dayOf, statusSentence, supersededSentence } from './envelope.mjs';

const RULES = new URL('../rules/', import.meta.url);

const isObject = value => value !== null && typeof value === 'object' && !Array.isArray(value);

// What to say about the whole run before it starts.
export function preamble(name, today) {
  const rule = describe(name);
  const superseded = supersededSentence(rule);
  return [
    `${name}, module ${rule.module_sha256}, wrapper ${rule.wrapper_sha256}, rule.json ${rule.rule_json_sha256}.`,
    [
      statusSentence(rule),
      rule.caution,
      ...(superseded ? [superseded] : []),
      ...(dayOf(today) > rule.review_by
        ? [`This rule was due to be read against its source again by ${rule.review_by}, and that date has passed, so the source may have changed.`]
        : []),
    ].join(' '),
  ].join('\n');
}

// Returns a function that takes one input line and its number and gives the output record,
// or null for a blank line.
export async function answerer(name, { today } = {}) {
  const now = dayOf(today);
  const rule = describe(name);
  const entryModule = assertSafeEntryModule(rule?.entry?.module);
  const module = await import(new URL(`${name}/${entryModule}`, RULES).href);
  const entry = module[rule.entry.export];
  const takesId = Object.hasOwn(rule.input.properties ?? {}, 'id');

  return async (text, line) => {
    if (text.trim() === '') return null;
    let facts;
    try {
      facts = JSON.parse(text);
    } catch {
      return { line, refused: ['this line is not JSON'] };
    }
    if (!isObject(facts)) return { line, refused: ['this line is not a JSON object'] };

    const record = { line };
    if (Object.hasOwn(facts, 'id')) {
      record.id = facts.id;
      if (!takesId) {
        const { id, ...rest } = facts;
        facts = rest;
      }
    }
    try {
      const { answer } = await answerFrom(name, rule, facts, now, async () => entry);
      return { ...record, answer };
    } catch (error) {
      if (error.name === 'RuleInputError') return { ...record, refused: error.problems };
      return { ...record, error: String(error.message ?? error) };
    }
  };
}

// Reads lines from `input`, writes records to `output` and returns the counts.
export async function batch(name, input, output, options = {}) {
  const answer = await answerer(name, options);
  const counts = { answered: 0, refused: 0, failed: 0 };
  let line = 0;
  for await (let text of createInterface({ input, crlfDelay: Infinity })) {
    line += 1;
    if (line === 1 && text.charCodeAt(0) === 0xfeff) text = text.slice(1);
    const record = await answer(text, line);
    if (record === null) continue;
    if ('answer' in record) counts.answered += 1;
    else if ('refused' in record) counts.refused += 1;
    else counts.failed += 1;
    if (!output.write(`${JSON.stringify(record)}\n`)) await once(output, 'drain');
  }
  return counts;
}

async function main([name, ...rest]) {
  if (name === undefined || rest.length > 0) {
    console.error('Use: node lib/batch.mjs <rule> < cases.jsonl > answers.jsonl');
    return 2;
  }
  let about;
  try {
    about = preamble(name);
  } catch (error) {
    console.error(error.message);
    return 2;
  }
  console.error(about);
  // A reader that stops early (head, say) closes the pipe: that is not a failure.
  process.stdout.on('error', error => {
    if (error.code === 'EPIPE') process.exit(0);
    throw error;
  });
  const started = performance.now();
  const { answered, refused, failed } = await batch(name, process.stdin, process.stdout);
  const seconds = ((performance.now() - started) / 1000).toFixed(1);
  console.error(`${answered} answered, ${refused} refused, ${failed} failed, in ${seconds} seconds.`);
  return failed > 0 ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(realpathSync(process.argv[1])).href) {
  process.exitCode = await main(process.argv.slice(2));
}
