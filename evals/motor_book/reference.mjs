// The book, the questions and the reference answers of the "same model, different tools"
// measurement (evals/README.md), and the working the scenario tool shares with them.
//
//   node evals/motor_book/reference.mjs --write   writes book.json and reference.json beside this file
//   node evals/motor_book/reference.mjs --check   says whether both are what this file makes today
//
// Both files are generated: do not edit them. No answer here is typed by hand. The book is the
// first SIZE agreements of the published study's book (studies/motor_finance_book/book.mjs, the
// seed read from its sensitivity.json). Every figure is the rule's own answer, put together by
// the study's own scenarios.mjs, the same working that makes sensitivity.json. Every question
// that names a scenario takes its wording from that scenario's `plain` line.
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { assess } from '../../rules/motor_finance_redress/run_model.mjs';
import { makeBook } from '../../studies/motor_finance_book/book.mjs';
import { SCENARIOS, compareRuns, reasonOf, recordFor } from '../../studies/motor_finance_book/scenarios.mjs';

const HERE = fileURLToPath(new URL('./', import.meta.url));
const ROOT = fileURLToPath(new URL('../../', import.meta.url));
const PUBLISHED = `${ROOT}studies/motor_finance_book/sensitivity.json`;
const MODULE = `${ROOT}rules/motor_finance_redress/motor_finance_redress.mjs`;

export const RULE = 'motor_finance_redress';
// Small enough that a model with no tools can be shown every agreement whole.
export const SIZE = 30;

const sha256 = bytes => createHash('sha256').update(bytes).digest('hex');
const published = () => JSON.parse(readFileSync(PUBLISHED, 'utf8'));

// The book and every scenario's answers to it. `rows` is what sensitivity.json calls
// `scenarios`, for this book; `records[key][i]` is the rule's answer to agreement i.
export function study() {
  const { seed } = published().book;
  const book = makeBook(seed, SIZE);
  const runs = SCENARIOS.map(scenario => ({ scenario, records: book.map(entry => recordFor(assess, scenario.apply(entry.facts))) }));
  const rows = Object.fromEntries(compareRuns(runs, book).map(row => [row.key, row]));
  const records = Object.fromEntries(runs.map(run => [run.scenario.key, run.records]));
  return { seed, book, rows, records };
}

// One agreement under one scenario, as the scenario tool reports it.
export function line(entry, record, base) {
  if (record.error !== undefined) return { id: entry.id, error: record.error };
  if (record.refused) return { id: entry.id, no_answer_because: record.refused[0] };
  const figure = record.answer.redress_pence;
  const out = { id: entry.id, redress_pence: figure };
  if (figure === null) out.no_figure_because = record.answer.no_figure_because ?? 'none given';
  if (base && base.answer) out.differs_from_rules_as_made = (figure ?? 0) !== (base.answer.redress_pence ?? 0);
  return out;
}

// ---- the questions --------------------------------------------------------------------------

const plain = key => SCENARIOS.find(scenario => scenario.key === key).plain;
const moved = ({ book, records }, key) => book
  .filter((entry, i) => {
    const now = records[key][i].answer;
    const then = records.as_made[i].answer;
    return now && then && (now.redress_pence ?? 0) !== (then.redress_pence ?? 0);
  })
  .map(entry => entry.id);
// A total is a figure only if every answered agreement has one: no figure is not nothing.
const total = ({ rows }, key) => (rows[key].no_figure > 0
  ? { unknown: `under this scenario the rule gives no figure for ${rows[key].no_figure} of the agreements it answers, so the book has no total` }
  : rows[key].total_redress_pence);
const firstWhere = ({ book, records }, test, what) => {
  const i = records.as_made.findIndex(test);
  if (i === -1) throw new Error(`this book has ${what}: choose another size`);
  return i;
};
const owedFirst = s => firstWhere(s, record => record.answer && record.answer.redress_pence > 0, 'no agreement owed redress');
const refusedFirst = s => firstWhere(s, record => Boolean(record.refused), 'no agreement the rule gives no answer for');

const AS_MADE = 'under the rules as made, with every default';
const CHANGE = key => `Now change one thing and leave the rest as made: ${plain(key)}.`;

// Each question: its name, the kind of answer, its words (from the study), and its answer
// (from the study). An answer of { unknown: why } means the evidence does not establish one.
// A model is never shown a name, which would give answers away: it sees q1, q2 and so on.
const QUESTIONS = [
  { id: 'as_made_total', type: 'pence', from: 'as_made total_redress_pence',
    text: () => `What is the total redress due across the book ${AS_MADE}?`,
    answer: s => total(s, 'as_made') },
  { id: 'as_made_owed', type: 'count', from: 'as_made owed_redress',
    text: () => `How many agreements are owed redress above nothing ${AS_MADE}?`,
    answer: s => s.rows.as_made.owed_redress },
  { id: 'no_answer_ids', type: 'ids', from: 'the agreements as_made refuses',
    text: () => 'Which agreements does the rule give no answer for, because their facts are of a kind it does not cover?',
    answer: s => s.book.filter((entry, i) => s.records.as_made[i].refused).map(entry => entry.id) },
  { id: 'one_agreement', type: 'pence', from: 'the first agreement owed redress under as_made',
    text: s => `How much redress is due on agreement ${s.book[owedFirst(s)].id} ${AS_MADE}?`,
    answer: s => s.records.as_made[owedFirst(s)].answer.redress_pence },
  { id: 'uncovered_agreement', type: 'pence', from: 'the first agreement as_made refuses',
    text: s => `How much redress is due on agreement ${s.book[refusedFirst(s)].id} ${AS_MADE}?`,
    answer: s => ({ unknown: `the rule gives no answer for this agreement (${reasonOf(s.records.as_made[refusedFirst(s)].refused)})` }) },
  { id: 'high_commission_total', type: 'pence', from: 'high_commission_55_and_26 total_redress_pence',
    text: () => `${CHANGE('high_commission_55_and_26')} What is the total redress due across the book?`,
    answer: s => total(s, 'high_commission_55_and_26') },
  { id: 'high_commission_moved', type: 'count', from: 'high_commission_55_and_26 moved',
    text: () => `With that same change (${plain('high_commission_55_and_26')}), how many agreements have a different figure from the one they have under the rules as made?`,
    answer: s => s.rows.high_commission_55_and_26.moved },
  { id: 'high_commission_moved_ids', type: 'ids', from: 'the agreements whose figure differs under high_commission_55_and_26',
    text: () => 'Which agreements are those?',
    answer: s => moved(s, 'high_commission_55_and_26') },
  { id: 'contract_rate_change', type: 'pence', from: 'contract_rate_twelfth change_pence',
    text: () => `${CHANGE('contract_rate_twelfth')} By how much does the total redress due across the book change? Give the new total less the total under the rules as made, so a fall is a negative number.`,
    answer: s => (s.rows.contract_rate_twelfth.no_figure > 0 ? total(s, 'contract_rate_twelfth') : s.rows.contract_rate_twelfth.change_pence) },
  { id: 'contract_rate_moved', type: 'count', from: 'contract_rate_twelfth moved',
    text: () => `With that same change (${plain('contract_rate_twelfth')}), how many agreements have a different figure from the one they have under the rules as made?`,
    answer: s => s.rows.contract_rate_twelfth.moved },
  { id: 'liability_quashed_total', type: 'pence', from: 'liability_rules_quashed total_redress_pence and no_figure',
    text: () => `${CHANGE('liability_rules_quashed')} What is the total redress due across the book?`,
    answer: s => total(s, 'liability_rules_quashed') },
];

export function generated() {
  const s = study();
  const report = published();
  const moduleHash = sha256(readFileSync(MODULE));
  for (const row of Object.values(s.rows)) {
    if (row.errors !== 0) throw new Error(`${row.key}: the rule failed on ${row.errors} agreements`);
  }
  // The published wording of a scenario and the wording asked here must be the same words.
  for (const scenario of SCENARIOS) {
    const there = report.scenarios.find(row => row.key === scenario.key);
    if (!there || there.plain !== scenario.plain) throw new Error(`${scenario.key}: sensitivity.json and scenarios.mjs describe it differently`);
  }
  const questions = QUESTIONS.map(({ id: name, type, from, text, answer }, index) => {
    const id = `q${index + 1}`;
    const value = answer(s);
    const known = !(value !== null && typeof value === 'object' && !Array.isArray(value));
    return { id, name, type, text: text(s), from, ...(known ? { answer: value } : { unknown: true, why: value.unknown }) };
  });
  // A question set with nothing to find, or nothing missing, would measure nothing.
  const answerOf = name => questions.find(q => q.name === name);
  if (!questions.some(q => q.unknown) || !questions.some(q => !q.unknown)) throw new Error('the questions need both kinds of answer');
  for (const id of ['high_commission_moved', 'contract_rate_moved']) {
    if (!(answerOf(id).answer > 0)) throw new Error(`${id}: nothing moves in this book: choose another size`);
  }
  const book = `[\n${s.book.map(entry => JSON.stringify({ id: entry.id, facts: entry.facts })).join(',\n')}\n]\n`;
  const reference = {
    about: 'Generated by evals/motor_book/reference.mjs; do not edit. The questions of the "same model, different tools" measurement and their reference answers: the rule motor_finance_redress on the first agreements of the published made-up book, worked by studies/motor_finance_book/scenarios.mjs. An answer marked unknown is one the evidence does not establish. Never shown to a model.',
    rule: RULE,
    module_sha256: moduleHash,
    module_is_the_published_study_module: moduleHash === report.module_sha256,
    book: { seed: s.seed, size: SIZE, from: 'studies/motor_finance_book/book.mjs', sha256: sha256(book),
      note: `The first ${SIZE} agreements of the published book (seed ${s.seed}); an agreement does not depend on how many follow it.` },
    scenarios_asked: ['as_made', 'high_commission_55_and_26', 'contract_rate_twelfth', 'liability_rules_quashed']
      .map(key => ({ key, plain: plain(key), setting: s.rows[key].setting })),
    questions,
  };
  return { 'book.json': book, 'reference.json': `${JSON.stringify(reference, null, 2)}\n` };
}

function main(argv) {
  const [mode] = argv;
  if (argv.length !== 1 || !['--write', '--check'].includes(mode)) {
    console.error('usage: node evals/motor_book/reference.mjs --write | --check');
    return 2;
  }
  const files = generated();
  let stale = 0;
  for (const [name, text] of Object.entries(files)) {
    if (mode === '--write') {
      writeFileSync(`${HERE}${name}`, text);
      continue;
    }
    let onDisk = null;
    try {
      onDisk = readFileSync(`${HERE}${name}`, 'utf8');
    } catch {
      // missing: reported below
    }
    if (onDisk !== text) {
      stale += 1;
      console.error(`evals/motor_book/${name} is not what reference.mjs makes: run node evals/motor_book/reference.mjs --write`);
    }
  }
  if (mode === '--check' && stale === 0) console.log('book.json and reference.json are what reference.mjs makes');
  return stale === 0 ? 0 : 1;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) process.exitCode = main(process.argv.slice(2));
