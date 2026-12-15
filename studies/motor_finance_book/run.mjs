// The rule motor_finance_redress on a made-up book, one choice changed at a time.
//
//   node studies/motor_finance_book/run.mjs [--size N] [--seed S] [--out DIR] [--cores N|all]
//   node studies/motor_finance_book/run.mjs --render-only [--out DIR]
//   node studies/motor_finance_book/run.mjs --shape FILE --out DIR [--size N] [--seed S] [--cores N|all]
//
// With --render-only nothing is run: SENSITIVITY.md is written again from the sensitivity.json
// already in the folder (--out, this folder by default), which is left as it is.
//
// With --shape FILE the book is a made-up book in a shape the file describes, not the published
// one. FILE is JSON with any of these fields (see shape.example.json and README.md):
//   pcp_share (0 to 1; the rest are HP)
//   agreement_dates { from, to } as YYYY-MM-DD within 6 April 2007 to 1 November 2024, uniform
//     by day; or agreement_years { "2016": 1, "2017": 2, ... } year to weight, uniform by day
//     within each year; not both
//   term_months { "36": 1, "48": 2, ... } term (12 to 84 whole months) to weight
//   credit_pounds { min, max } whole pounds, uniform
//   apr_percent { min, max, zero_share } in steps of 0.1
//   balloon_share_of_credit { min, max } for a PCP
//   commission_share_of_charge { min, max }
//   discretionary_commission_share, tied_share, settled_early_share,
//   voluntary_termination_share, repossession_share (each 0 to 1)
// and may carry "size" and "seed" too; --size and --seed on the command line win. Weights are
// made to add to 1. A field left out keeps the published assumption. An unknown field, or a
// value out of its range, stops the run with a message naming it. With --shape, --out is
// required and must not be this folder, so the published study cannot be overwritten. The
// shape is recorded in sensitivity.json under book.shape and the assumptions in
// SENSITIVITY.md are written from it.
//
// Defaults: seed 2026, size 10000, out this folder, one core. Makes the book (book.mjs),
// writes each scenario's facts as JSONL to a temporary folder, runs
//   node lib/batch.mjs motor_finance_redress < in.jsonl > out.jsonl
// for each scenario, one after another, times each run, and writes sensitivity.json and
// SENSITIVITY.md. Both are generated: do not edit them. Every figure in them comes from the
// answers, the book or the rule's page. With --cores N (all: every core Node may use), each
// scenario's file is split across N child processes at once (../parallel.mjs); the answers,
// and so every figure but the times, are the same as on one core.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { arch, availableParallelism, cpus, platform, tmpdir, totalmem } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { runBatch } from '../parallel.mjs';
import { ASSUMPTIONS, assumptionsFor, makeBook } from './book.mjs';

const RULE = 'motor_finance_redress';
const ROOT = fileURLToPath(new URL('../../', import.meta.url));

// The machine a timing was measured on: its processor, how many cores it has, and how many
// the run used: the most child processes any scenario ran at once.
const machine = used => {
  const cores = cpus();
  return {
    processor: cores[0]?.model ?? 'unknown',
    cores: cores.length,
    cores_used: used,
    memory_gib: Math.round(totalmem() / 2 ** 30),
    platform: `${platform()} ${arch()}`,
    line: `${cores[0]?.model ?? 'an unknown processor'}, ${cores.length} cores (${used === 1 ? 'one' : used} used), ${Math.round(totalmem() / 2 ** 30)} GiB of memory, ${platform()} ${arch()}`,
  };
};
const HERE = fileURLToPath(new URL('.', import.meta.url));
const PAGE = join(ROOT, 'rules', RULE, 'README.md');

// ---- the scenarios ------------------------------------------------------------------------

const withReadings = readings => facts => ({ ...facts, readings });
const withSettings = settings => facts => ({ ...facts, schedule_readings: settings });

// Option 2 in place of option 1: the payments actually made, and the sum paid to settle, go.
// A part settlement is answered under option 1 only, so it goes too, as do arrears.
const withoutActualPayments = facts => {
  const out = { ...facts };
  if (out.payment_schedule) {
    out.payment_schedule = out.payment_schedule.map(({ paid_date, paid_pence, ...row }) => row);
  }
  if (out.early_settlement) {
    out.early_settlement = out.early_settlement
      .filter(entry => entry.kind !== 'part')
      .map(({ paid_pence, ...entry }) => entry);
  }
  return out;
};

// Option 3: no schedule at all. A part settlement cannot be answered without one, so it goes;
// the full settlement and any termination stay. The sum paid to settle is left in: without a
// schedule the rule does not use it.
const withoutSchedule = facts => {
  const { payment_schedule, ...out } = facts;
  if (out.early_settlement) {
    const kept = out.early_settlement.filter(entry => entry.kind !== 'part');
    out.early_settlement = kept;
  }
  return out;
};

const SCENARIOS = [
  { key: 'as_made', short: 'the rules as made', group: 'base', setting: null,
    plain: 'The rules as made, with every default', apply: facts => facts },
  { key: 'scheme_1_quashed', short: 'CONRED 6 quashed', group: 'switch', setting: { readings: { scheme_1: 'quashed' } },
    plain: 'CONRED 6 quashed: no figure for an agreement made before 1 April 2014' },
  { key: 'liability_rules_quashed', short: 'the liability rules quashed', group: 'switch', setting: { readings: { liability_rules: 'quashed' } },
    plain: 'The liability rules quashed: no figure for any scheme case' },
  { key: 'redress_rules_quashed', short: 'the redress rules quashed', group: 'switch', setting: { readings: { redress_rules: 'quashed' } },
    plain: 'The redress rules quashed: no figure where the rules as made find an unfair relationship causing loss' },
  { key: 'high_commission_55_and_26', short: 'high commission at 55% and 26%', group: 'switch', setting: { readings: { high_commission: '55_and_26' } },
    plain: 'High commission at 55% of the charge for credit and 26% of the credit, not 39% and 10%' },
  { key: 'commission_repayment_every_case', short: 'commission repayment in every case', group: 'switch', setting: { readings: { commission_repayment_remedy: 'every_case' } },
    plain: 'Commission repayment in every case with an unfair relationship causing loss' },
  { key: 'apr_adjustment_by_year', short: 'the APR adjustment by year', group: 'switch', setting: { readings: { apr_adjustment: 'by_year' } },
    plain: 'The APR adjustment by year from the FCA\'s Table 11 (2017 to 2020 only), not a flat 17% or 21%' },
  { key: 'compensatory_interest_eight_percent', short: 'interest at 8%', group: 'switch', setting: { readings: { compensatory_interest: 'eight_percent' } },
    plain: 'Compensatory interest at 8% a year, not the scheme\'s table' },
  { key: 'contract_rate_twelfth', short: 'the APR divided by 12 for a contract (contract_rate twelfth)', group: 'schedule', setting: { schedule_readings: { contract_rate: 'twelfth' } },
    plain: 'A contract worked again at the APR divided by 12, not the monthly rate equivalent to it (reading 16)' },
  { key: 'negative_differential_nil', short: 'a difference below nothing counted as nothing in cap 2 (negative_differential nil)', group: 'schedule', setting: { schedule_readings: { negative_differential: 'nil' } },
    plain: 'In cap 2, a payment difference below nothing counts as nothing, not netted (reading 20)' },
  { key: 'part_settlement_instalment_only', short: 'a part settlement not paid at the lower rate (part_settlement instalment_only)', group: 'schedule', setting: { schedule_readings: { part_settlement: 'instalment_only' } },
    plain: 'A part settlement not paid at the lower rate, so the whole sum is a difference (reading 18)' },
  { key: 'running_total_paid_so_far', short: 'cap 3 from the payments made so far (running_total paid_so_far)', group: 'schedule', setting: { schedule_readings: { running_total: 'paid_so_far' } },
    plain: 'Cap 3 under option 1 counts only what has been paid, not the payments still to come (reading 21). It reaches only an option 1 agreement still running on the redress date' },
  { key: 'option_2_not_1', short: 'the contract in place of the payments actually made (option 2 for option 1)', group: 'payments', setting: { transform: 'the payments actually made removed' },
    plain: 'Settled agreements without the payments actually made: option 2, the contract, in place of option 1. Arrears and part settlements go with them', apply: withoutActualPayments },
  { key: 'option_3', short: 'the formula in place of the schedule (option 3)', group: 'payments', setting: { transform: 'no payment_schedule' },
    plain: 'No payment schedule: the FCA\'s formula (option 3). A balloon cannot be given to the formula, so every PCP is worked as level payments', apply: withoutSchedule },
];
for (const scenario of SCENARIOS) {
  if (scenario.apply) continue;
  const { readings, schedule_readings: settings } = scenario.setting;
  scenario.apply = readings ? withReadings(readings) : withSettings(settings);
}

// ---- what is not run ----------------------------------------------------------------------

// Each quotation is checked against the rule's page when the table is made.
const NOT_RUN = [
  {
    reading: 17,
    choice: 'Holding the monthly rate to six decimal places, and cutting the part-month factor to nine',
    why: 'Neither is a setting of the rule.',
    effect: [
      'Six places, against the unrounded rate: "',
      { quote: 'it moves a settlement figure, up or down, by as much as about 42p on £10,000 over five years and £23.60 on £100,000 over ten' },
      '". The nine-place cut: "',
      { quote: 'With no part settlement, the shortfall is under 0.01p where £100,000 or less is owed' },
      '", and in the page\'s extreme case with a part settlement "',
      { quote: 'the figure comes out 2p low' },
      '".',
    ],
  },
  {
    reading: 17,
    choice: 'Compounding a part of a month',
    why: 'It is the only part-period reading the rule offers: part_period has the one value compound.',
    effect: [
      '"',
      { quote: 'A part of a month is its days over the days from one payment date to the next, compounded, as the first example takes 28 of 30.' },
      '" The page gives no figure for another reading.',
    ],
  },
  {
    reading: 17,
    choice: 'Counting the first period by its months and days, against one whole month or days of the month',
    why: 'The rule counts it one way only.',
    effect: [
      'On the page\'s £10,000 agreement, counting every first period as one month gives "',
      { quote: 'the redress £808.75 in place of £785.79 and £842.40 in place of £792.14' },
      '" at 45 and 61 days; counting the days against their month gives "',
      { quote: '£785.48 in place of £785.79 at 45 days' },
      '".',
    ],
  },
  {
    reading: 16,
    choice: 'The lender\'s own reworked figures (rework given)',
    why: 'They need the lender\'s numbers for each payment, which a made-up book does not have.',
    effect: [
      'Changing every payment, balloon included, by one factor: "',
      { quote: 'the worked PCP then gets £1,727.87 in place of £1,706.68' },
      '".',
    ],
  },
];

const squash = text => text.replace(/\s+/g, ' ');

function notRun() {
  const page = squash(readFileSync(PAGE, 'utf8'));
  return NOT_RUN.map(item => {
    const quotes = item.effect.filter(part => typeof part !== 'string').map(part => part.quote);
    for (const quote of quotes) {
      if (!page.includes(squash(quote))) throw new Error(`The rule's page no longer says: ${quote}`);
    }
    return {
      reading: item.reading,
      choice: item.choice,
      why: item.why,
      effect: item.effect.map(part => (typeof part === 'string' ? part : part.quote)).join(''),
      quotes_from_page: quotes,
    };
  });
}

// ---- running ------------------------------------------------------------------------------

const real = path => (existsSync(path) ? realpathSync(path) : resolve(path));

function parseArguments(argv) {
  const options = { size: 10000, seed: 2026, out: HERE, cores: 1, renderOnly: false, shape: undefined };
  const given = {};
  let shapeFile;
  if (argv.includes('--render-only')) {
    options.renderOnly = true;
    argv = argv.filter(arg => arg !== '--render-only');
  }
  for (let i = 0; i < argv.length; i += 2) {
    const [flag, value] = [argv[i], argv[i + 1]];
    if (value === undefined) throw new Error(`${flag} needs a value`);
    if (flag === '--size') { options.size = Number(value); given.size = true; }
    else if (flag === '--seed') { options.seed = Number(value); given.seed = true; }
    else if (flag === '--out') { options.out = value; given.out = true; }
    else if (flag === '--cores') options.cores = value === 'all' ? availableParallelism() : Number(value);
    else if (flag === '--shape') shapeFile = value;
    else throw new Error(`unknown option ${flag}: use --size N, --seed S, --out DIR, --cores N|all, --shape FILE, --render-only`);
  }
  if (shapeFile !== undefined) {
    if (options.renderOnly) throw new Error('--render-only does not take --shape: it only writes SENSITIVITY.md again from the sensitivity.json in --out');
    if (!given.out) throw new Error('--shape needs --out DIR, a folder of your own: the published study in this folder must not be overwritten');
    if (real(options.out) === real(HERE)) throw new Error('--out must not be the study\'s own folder: the published study must not be overwritten');
    let shape;
    try {
      shape = JSON.parse(readFileSync(shapeFile, 'utf8'));
    } catch (error) {
      throw new Error(`could not read the shape file ${shapeFile}: ${error.message}`);
    }
    if (shape === null || typeof shape !== 'object' || Array.isArray(shape)) throw new Error(`the shape file ${shapeFile} must hold one JSON object`);
    const { size, seed, ...rest } = shape;
    if (size !== undefined && !given.size) options.size = size;
    if (seed !== undefined && !given.seed) options.seed = seed;
    options.shape = rest;
  }
  if (!Number.isInteger(options.size) || options.size < 1) throw new Error('--size must be a whole number from 1');
  if (!Number.isInteger(options.seed) || options.seed < 0 || options.seed > 0xffffffff) throw new Error('--seed must be a whole number from 0 to 4294967295');
  if (!Number.isInteger(options.cores) || options.cores < 1) throw new Error('--cores must be a whole number from 1, or all');
  if (options.shape) assumptionsFor(options.shape);
  return options;
}

// The batch runner stops with status 1 if any line failed in the library, and runBatch then
// throws: a run with errors writes no table.
async function runScenario(folder, scenario, book, cores) {
  const inPath = join(folder, `${scenario.key}.in.jsonl`);
  const outPath = join(folder, `${scenario.key}.out.jsonl`);
  writeFileSync(inPath, book.map(entry => `${JSON.stringify({ id: entry.id, ...scenario.apply(entry.facts) })}\n`).join(''));
  const run = await runBatch(RULE, inPath, outPath, { cores });
  const records = readFileSync(outPath, 'utf8').split('\n').filter(Boolean).map(line => JSON.parse(line));
  if (records.length !== book.length) throw new Error(`${scenario.key}: ${records.length} answers for ${book.length} agreements`);
  records.forEach((record, i) => {
    if (record.line !== i + 1 || ('id' in record && record.id !== book[i].id)) throw new Error(`${scenario.key}: answers out of order at line ${i + 1}`);
  });
  return { records, seconds: run.seconds, cores: run.cores, preamble: run.preamble.split('\n')[0] };
}

// A refusal grouped by its message up to the first colon, or by the kind of ending.
const reasonOf = problems => {
  const first = problems[0];
  const kind = /^early_settlement\[\d+\]\.kind (voluntary_termination|repossession|lender_termination)\b/.exec(first);
  return kind ? kind[1] : first.split(':')[0];
};

const add = (table, key, by = 1) => {
  table[key] = (table[key] ?? 0) + by;
};
const sorted = table => Object.fromEntries(Object.entries(table).sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0)));
const percent = (change, base) => (base === 0 ? null : Math.round((change / base) * 1e6) / 1e4);

// A figure: the redress in pence, no figure counted as 0, or undefined if not answered.
const figureOf = record => (record.answer ? record.answer.redress_pence ?? 0 : undefined);

function summarise(scenario, records, base, book) {
  const refusedByReason = {};
  const noFigure = {};
  let answered = 0;
  let refused = 0;
  let errors = 0;
  let schemeCases = 0;
  let owed = 0;
  let total = 0;
  let moved = 0;
  let lost = 0;
  let gained = 0;
  const split = { by_scheme: {}, by_product: {} };
  for (const [group, values] of [['by_scheme', ['CONRED 5', 'CONRED 6']], ['by_product', ['PCP', 'HP']]]) {
    for (const value of values) {
      split[group][value] = { agreements: 0, answered: 0, owed_redress: 0, total_redress_pence: 0, change_pence: 0, moved: 0 };
    }
  }
  records.forEach((record, i) => {
    const entry = book[i];
    const parts = [split.by_scheme[entry.scheme], split.by_product[entry.product]];
    for (const part of parts) part.agreements += 1;
    if (record.error !== undefined) errors += 1;
    else if (record.refused) {
      refused += 1;
      add(refusedByReason, reasonOf(record.refused));
    } else {
      answered += 1;
      const answer = record.answer;
      if (answer.scheme_case) schemeCases += 1;
      if (answer.redress_pence === null) add(noFigure, answer.no_figure_because ?? 'none given');
      const pence = answer.redress_pence ?? 0;
      if (pence > 0) owed += 1;
      total += pence;
      for (const part of parts) {
        part.answered += 1;
        part.total_redress_pence += pence;
        if (pence > 0) part.owed_redress += 1;
      }
    }
    if (base) {
      const now = figureOf(record);
      const then = figureOf(base[i]);
      if (now === undefined && then !== undefined) lost += 1;
      if (now !== undefined && then === undefined) gained += 1;
      if (now !== undefined && then !== undefined && now !== then) {
        moved += 1;
        for (const part of parts) part.moved += 1;
      }
    }
  });
  const result = {
    key: scenario.key,
    group: scenario.group,
    plain: scenario.plain,
    short: scenario.short,
    setting: scenario.setting,
    agreements: records.length,
    answered,
    refused,
    refused_by_reason: sorted(refusedByReason),
    errors,
    scheme_cases: schemeCases,
    owed_redress: owed,
    no_figure: answered - records.filter(r => r.answer && r.answer.redress_pence !== null).length,
    no_figure_by_reason: sorted(noFigure),
    total_redress_pence: total,
  };
  return { result, split, lost, gained, moved };
}

async function main() {
  const options = parseArguments(process.argv.slice(2));
  if (options.renderOnly) {
    const existing = JSON.parse(readFileSync(join(options.out, 'sensitivity.json'), 'utf8'));
    writeFileSync(join(options.out, 'SENSITIVITY.md'), markdown(existing));
    process.stderr.write(`Wrote SENSITIVITY.md to ${options.out} from the sensitivity.json there.\n`);
    return 0;
  }
  const book = makeBook(options.seed, options.size, options.shape);
  mkdirSync(options.out, { recursive: true });
  const folder = mkdtempSync(join(tmpdir(), 'motor-book-'));
  const runs = [];
  try {
    for (const scenario of SCENARIOS) {
      process.stderr.write(`${scenario.key}: ${book.length} agreements ... `);
      const run = await runScenario(folder, scenario, book, options.cores);
      process.stderr.write(`${run.seconds.toFixed(1)} s${run.cores > 1 ? ` on ${run.cores} cores` : ''}\n`);
      runs.push({ scenario, ...run });
    }
  } finally {
    rmSync(folder, { recursive: true, force: true });
  }

  const moduleSha = /^([0-9a-f]{64})\s+motor_finance_redress\.mjs$/m.exec(readFileSync(join(ROOT, 'rules', RULE, `${RULE}.mjs.sha256`), 'utf8'))[1];
  for (const run of runs) {
    if (!run.preamble.includes(moduleSha)) throw new Error(`${run.scenario.key}: the batch runner names another module: ${run.preamble}`);
  }
  const git = args => execFileSync('git', args, { cwd: ROOT, encoding: 'utf8' }).trim();
  const ruleCommit = git(['rev-parse', 'HEAD']);
  const ruleTreeClean = git(['status', '--porcelain', '--', `rules/${RULE}`, 'base', 'lib', 'index.mjs']) === '';

  const baseRecords = runs[0].records;
  const baseSummary = summarise(runs[0].scenario, baseRecords, null, book);
  const scenarios = runs.map((run, index) => {
    const { result, split, lost, gained, moved } = summarise(run.scenario, run.records, index === 0 ? null : baseRecords, book);
    const change = result.total_redress_pence - baseSummary.result.total_redress_pence;
    for (const group of Object.keys(split)) {
      for (const [value, part] of Object.entries(split[group])) {
        part.change_pence = part.total_redress_pence - baseSummary.split[group][value].total_redress_pence;
      }
    }
    return {
      ...result,
      change_pence: change,
      change_percent: percent(change, baseSummary.result.total_redress_pence),
      moved,
      answered_under_as_made_but_not_here: lost,
      answered_here_but_not_under_as_made: gained,
      comparable: lost === 0 && gained === 0,
      ...split,
    };
  });

  const planted = {};
  for (const entry of book) if (entry.planted) add(planted, entry.planted);
  const base = scenarios[0];
  const unplanted = Object.entries(base.refused_by_reason)
    .filter(([reason]) => !(reason in planted)).reduce((sum, [, n]) => sum + n, 0);
  const count = test => book.filter(test).length;
  const counts = {
    agreements: book.length,
    by_product: { PCP: count(e => e.product === 'PCP'), HP: count(e => e.product === 'HP') },
    by_scheme: { 'CONRED 5': count(e => e.scheme === 'CONRED 5'), 'CONRED 6': count(e => e.scheme === 'CONRED 6') },
    zero_apr: count(e => e.facts.apr_basis_points === 0),
    discretionary_commission: count(e => e.facts.discretionary_commission !== undefined),
    tied: count(e => e.facts.tied === true),
    settled_in_full: count(e => e.shape.settled),
    option_1: count(e => e.shape.option_1),
    arrears: count(e => e.shape.arrears),
    part_settlement: count(e => e.shape.part_settlement),
    planted_terminations: sorted(planted),
    running_on_redress_date: count(e => !e.planted && !e.shape.settled
      && e.facts.payment_schedule.at(-1).due_date > ASSUMPTIONS.redress_date.date),
  };

  const coresUsed = Math.max(...runs.map(run => run.cores));
  const timing = {
    note: coresUsed === 1
      ? 'Wall time of each child process, starting Node and loading the module included, one at a time on one core.'
      : `Wall time of each scenario, from the start of the first of its child processes to the end of the last, starting Node and loading the module included: each scenario's file split across ${coresUsed} processes run at once, and the scenarios one after another. Splitting the file and joining the answers are not included.`,
    scenarios: Object.fromEntries(runs.map(run => [run.scenario.key, {
      seconds: Math.round(run.seconds * 1000) / 1000,
      agreements_a_second: Math.round((book.length / run.seconds) * 10) / 10,
    }])),
    total_seconds: Math.round(runs.reduce((sum, run) => sum + run.seconds, 0) * 1000) / 1000,
    per_300000_minutes: Math.round(((300000 / book.length) * runs[0].seconds / 60) * 10) / 10,
    machine: machine(coresUsed),
  };

  const report = {
    about: 'Generated by studies/motor_finance_book/run.mjs; do not edit. The rule motor_finance_redress run on a made-up book of agreements, once as the rules were made and once for each open choice changed alone. It says nothing about any real lender\'s book. Money is in whole pence.',
    rule: RULE,
    rule_commit: ruleCommit,
    rule_tree_clean: ruleTreeClean,
    module_sha256: moduleSha,
    generated: new Date().toISOString(),
    node: process.version,
    book: { seed: options.seed, size: options.size, ...(options.shape ? { shape: options.shape } : {}), assumptions: assumptionsFor(options.shape), counts },
    coverage: {
      agreements: book.length,
      answered: base.answered,
      refused: base.refused,
      refused_by_reason: base.refused_by_reason,
      planted_terminations: sorted(planted),
      refused_other_than_planted: unplanted,
      errors: base.errors,
      scenarios_refusing_more: scenarios.filter(s => !s.comparable).map(s => ({
        key: s.key, refused_by_reason: s.refused_by_reason,
        answered_under_as_made_but_not_here: s.answered_under_as_made_but_not_here,
      })),
    },
    scenarios,
    timing,
    not_run: notRun(),
  };

  writeFileSync(join(options.out, 'sensitivity.json'), `${JSON.stringify(report, null, 2)}\n`);
  writeFileSync(join(options.out, 'SENSITIVITY.md'), markdown(report));
  const failed = scenarios.reduce((sum, s) => sum + s.errors, 0);
  process.stderr.write(`Wrote sensitivity.json and SENSITIVITY.md to ${options.out}. ${failed} error lines.\n`);
  return failed > 0 ? 1 : 0;
}

// ---- the table ----------------------------------------------------------------------------

const commas = n => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
const pounds = pence => {
  const sign = pence < 0 ? '-' : '';
  const abs = Math.abs(pence);
  return `${sign}£${commas(Math.floor(abs / 100))}.${String(abs % 100).padStart(2, '0')}`;
};
const signedPounds = pence => (pence > 0 ? `+${pounds(pence)}` : pounds(pence));
const signedPercent = p => (p === null ? 'n/a' : `${p > 0 ? '+' : ''}${p.toFixed(2)}%`);
const listed = items => (items.length <= 1 ? items.join('') : `${items.slice(0, -1).join(', ')} and ${items.at(-1)}`);
// A list whose items hold commas of their own.
const series = items => (items.length <= 1 ? items.join('') : `${items.slice(0, -1).join('; ')}; and ${items.at(-1)}`);
const counted = (n, one, many = `${one}s`) => `${commas(n)} ${n === 1 ? one : many}`;
const capital = text => text.charAt(0).toUpperCase() + text.slice(1);
const KINDS = { voluntary_termination: ['voluntary termination', 'voluntary terminations'], repossession: ['repossession', 'repossessions'], lender_termination: ['termination by the lender', 'terminations by the lender'] };
const NO_FIGURE = { no_table_11_figure_for_the_year: 'Table 11 has no figure for the year' };
// Refusals in words, the most first: "21 voluntary terminations and 2 repossessions".
const reasons = table => listed(Object.entries(table)
  .sort(([a, m], [b, n]) => n - m || (a < b ? -1 : 1))
  .map(([reason, n]) => (KINDS[reason] ? counted(n, ...KINDS[reason]) : `${commas(n)} refused with "${reason}"`)));
const unplanted = (table, planted) => Object.fromEntries(Object.entries(table).filter(([reason]) => !(reason in planted)));

// A scenario that gives no figure for some agreements: the model has no answer for them, which
// is not an answer of nothing, so no fall is shown. When nothing is left with a figure (total 0
// and every agreement owed redress as made has moved) the total is "No figure" alone.
const STILL = 'on the agreements that still have a figure';
const hasNoFigure = s => s.no_figure > 0;
const allGone = (part, madePart) => part.total_redress_pence === 0 && part.moved === madePart.owed_redress;
const noFigureTotal = (s, base) => (allGone(s, base) ? 'No figure' : `${pounds(s.total_redress_pence)} ${STILL}`);

// What one change does to the total, in words, from its figures.
const effect = s => {
  if (hasNoFigure(s)) return `${s.short} gives no figure for ${counted(s.no_figure, 'agreement')}`;
  if (s.moved === 0) return `${s.short} moves no agreement in this book`;
  const over = `over ${counted(s.moved, 'agreement')}`;
  if (s.change_pence === 0) return `${s.short} leaves the total as it was, ${over}`;
  const verb = s.change_pence > 0 ? 'raises' : 'lowers';
  const share = s.change_percent === null ? '' : ` (${Math.abs(s.change_percent).toFixed(2)}%)`;
  return `${s.short} ${verb} the total by ${pounds(Math.abs(s.change_pence))}${share}, ${over}`;
};

function findings(report) {
  const rest = report.scenarios.slice(1);
  const rank = list => list.sort((a, b) => Math.abs(b.change_pence) - Math.abs(a.change_pence) || b.moved - a.moved || (a.key < b.key ? -1 : 1));
  const sentences = [];
  const open = rank(rest.filter(s => s.group === 'schedule' && s.comparable));
  if (open.length) {
    const [top, ...others] = open;
    sentences.push(`Of the schedule settings that could be run, ${series([effect(top), ...others.map(effect)])}.`);
  }
  const payments = rank(rest.filter(s => s.group === 'payments' && s.comparable));
  if (payments.length) sentences.push(`Taking payment data away, ${series(payments.map(effect))}.`);
  const apart = rest.filter(s => !s.comparable);
  if (apart.length) {
    sentences.push(`${capital(listed(apart.map(s => s.short)))} cannot be compared: the rule refused ${listed(apart.map(s => `${counted(s.answered_under_as_made_but_not_here, 'agreement')} under ${s.key}`))} that it answers under the rules as made.`);
  }
  return sentences.join(' ');
}

function markdown(report) {
  const { book, coverage, scenarios, timing } = report;
  const base = scenarios[0];
  const c = book.counts;
  const lines = [];
  lines.push('# Motor finance redress on a made-up book: how far each open choice moves it', '');
  lines.push('*Generated by `run.mjs` from `sensitivity.json`; do not edit.*', '');
  lines.push(
    (book.shape ? 'This is a made-up book in a described shape, not any lender\'s book. ' : '')
    + `This runs the rule [\`${report.rule}\`](../../rules/${report.rule}/) on a made-up book of ${commas(book.size)} motor finance agreements, `
    + 'once under the rules as made and then once for each choice changed alone: a switch for a point put to the Upper Tribunal in the challenges to the schemes, '
    + 'a setting the rules leave open for payment schedules, or less payment data. Every figure is the rule\'s own answer. '
    + 'The book is drawn at random from the assumptions set out below. It is not any lender\'s book and says nothing about one. '
    + 'How many agreements the rule answers here is a property of these assumptions, not of real data. '
    + 'On 15 December 2026 the FCA said it would no longer defend those challenges, so the Tribunal may never decide the points the switches stand for. '
    + 'Nothing here is legal advice, and the rule\'s reading of the scheme has not been checked by a lawyer.',
    '',
  );

  lines.push('## What each choice does to the total', '');
  lines.push(`Under the rules as made, the total redress is **${pounds(base.total_redress_pence)}**, owed on ${commas(base.owed_redress)} of the ${commas(base.agreements)} agreements. `
    + 'Each row below changes one thing from the rules as made. The last column counts the agreements whose redress differs from the rules as made. '
    + 'Where rules are quashed, or the FCA\'s Table 11 has no value for the year, the model gives no figure. That is not a figure of nothing, so no change in the total is shown for those rows: they show how many agreements have no figure instead.', '');
  lines.push('| Scenario | Total redress | Change | Change % | Agreements whose figure moved |', '|---|---:|---:|---:|---:|');
  for (const s of scenarios) {
    if (s.key === 'as_made') {
      lines.push(`| ${s.plain} | ${pounds(s.total_redress_pence)} | | | |`);
    } else if (!s.comparable) {
      lines.push(`| ${s.plain} | ${pounds(s.total_redress_pence)} | not compared: ${counted(s.answered_under_as_made_but_not_here, 'agreement')} refused (see Coverage) | | |`);
    } else if (hasNoFigure(s)) {
      lines.push(`| ${s.plain} | ${noFigureTotal(s, base)} | No figure for ${counted(s.no_figure, 'agreement')} | | ${commas(s.moved)} |`);
    } else {
      lines.push(`| ${s.plain} | ${pounds(s.total_redress_pence)} | ${signedPounds(s.change_pence)} | ${signedPercent(s.change_percent)} | ${commas(s.moved)} |`);
    }
  }
  lines.push('');
  lines.push('The same, by scheme and by product: the total, and in brackets the change from the rules as made. Where a scenario gives no figure for some agreements, no change is shown: a total is for the agreements that still have a figure, and "No figure" means none has one.', '');
  lines.push('| Scenario | CONRED 5 | CONRED 6 | PCP | HP |', '|---|---:|---:|---:|---:|');
  const parts = s => [s.by_scheme['CONRED 5'], s.by_scheme['CONRED 6'], s.by_product.PCP, s.by_product.HP];
  for (const s of scenarios) {
    let cells;
    if (s.key === 'as_made') cells = parts(s).map(p => pounds(p.total_redress_pence));
    else if (!s.comparable) cells = ['not compared', '', '', ''];
    else if (hasNoFigure(s)) {
      const made = parts(base);
      cells = parts(s).map((p, i) => (p.moved === 0 && p.change_pence === 0
        ? `${pounds(p.total_redress_pence)} (${signedPounds(p.change_pence)})`
        : allGone(p, made[i]) ? 'No figure' : `${pounds(p.total_redress_pence)} ${STILL}`));
    } else cells = parts(s).map(p => `${pounds(p.total_redress_pence)} (${signedPounds(p.change_pence)})`);
    lines.push(`| ${capital(s.short)} | ${cells.join(' | ')} |`);
  }
  lines.push('');
  const noFigure = scenarios.filter(s => s.no_figure > 0 && s.comparable);
  if (noFigure.length) {
    const why = s => {
      const other = Object.entries(s.no_figure_by_reason).filter(([reason]) => reason !== s.key);
      if (other.length === 0) return '';
      if (other.length === 1 && other[0][1] === s.no_figure) return `, because ${NO_FIGURE[other[0][0]] ?? other[0][0]}`;
      return ` (${listed(other.map(([reason, n]) => `${NO_FIGURE[reason] ?? reason}: ${commas(n)}`))})`;
    };
    lines.push(`Agreements with no figure, which is not the same as a figure of nothing and is not counted as £0: ${series(noFigure.map(s => `${s.short}, ${commas(s.no_figure)}${why(s)}`))}.`, '');
  }

  lines.push('## What the open choices do', '', findings(report), '');

  lines.push('## Coverage', '');
  const other = coverage.refused_other_than_planted;
  lines.push(`Under the rules as made, ${commas(coverage.answered)} of the ${commas(coverage.agreements)} agreements were answered and ${commas(coverage.refused)} refused`
    + (coverage.refused ? `: ${reasons(coverage.refused_by_reason)}.` : '.')
    + (other === 0
      ? (coverage.refused ? ' Every refusal is a termination the book plants on purpose.' : '')
      : ` ${counted(other, 'refusal')} ${other === 1 ? 'is' : 'are'} not one the book plants.`)
    + ' The rule refuses a voluntary termination or a repossession because the Early Settlement Regulations give no settlement figure for it (reading 22).'
    + ` Errors: ${commas(coverage.errors)}. Every other scenario refused the same agreements, except:`, '');
  if (coverage.scenarios_refusing_more.length) {
    for (const s of coverage.scenarios_refusing_more) {
      const fit = Object.keys(s.refused_by_reason).some(reason => /^payment_schedule does not fit/.test(reason));
      lines.push(`- \`${s.key}\` refused ${counted(s.answered_under_as_made_but_not_here, 'more agreement', 'more agreements')}: ${reasons(unplanted(s.refused_by_reason, coverage.planted_terminations))}.`
        + (fit && s.key === 'contract_rate_twelfth'
          ? ' The rule tests a schedule against its APR at the monthly rate contract_rate names. The book\'s schedules are priced at the rate equivalent to the APR, as an APR is worked out, so under twelfth only those at a low APR fit.'
          : ''));
    }
  } else {
    lines.push('- none.');
  }
  lines.push('');
  lines.push('These figures belong to this book. A real book can hold missing records, fees, other endings and other contracts that this one does not.', '');

  lines.push('## What the book assumes', '');
  for (const item of Object.values(book.assumptions)) lines.push(`- ${item.label}`);
  lines.push('');
  lines.push(`Drawn with seed ${book.seed}, the book has ${commas(c.by_product.PCP)} PCP and ${commas(c.by_product.HP)} HP agreements; `
    + `${commas(c.by_scheme['CONRED 5'])} under CONRED 5 and ${commas(c.by_scheme['CONRED 6'])} under CONRED 6; `
    + `${commas(c.zero_apr)} at 0% APR; ${commas(c.discretionary_commission)} with a discretionary commission arrangement and ${commas(c.tied)} with a tie. `
    + `${commas(c.settled_in_full)} were settled in full early, ${commas(c.option_1)} of them with the payments actually made (option 1), `
    + `of which ${commas(c.arrears)} have arrears and ${commas(c.part_settlement)} a part settlement. `
    + `${commas(c.running_on_redress_date)} are still running on the redress date.`, '');

  lines.push('## What is not run, and why', '');
  lines.push('These open choices are not settings of the rule, so the book cannot measure them. The effect given is the one the rule\'s page states.', '');
  for (const item of report.not_run) lines.push(`- **${item.choice}** (reading ${item.reading}). ${item.why} ${item.effect}`);
  lines.push('');

  lines.push('## The rule version, and running it again', '');
  lines.push(`- Rule: \`${report.rule}\`, at commit \`${report.rule_commit}\`${report.rule_tree_clean ? '' : ' (with changes to the rule not yet committed)'}.`);
  lines.push(`- Module SHA-256: \`${report.module_sha256}\`.`);
  lines.push(`- Book: seed ${book.seed}, ${commas(book.size)} agreements.`);
  lines.push(`- Generated ${report.generated.slice(0, 10)} with Node ${report.node}.`);
  lines.push(book.shape
    ? `- To run it again: save the shape under \`book\` in \`sensitivity.json\` as a file and run \`node studies/motor_finance_book/run.mjs --shape FILE --out DIR --size ${book.size} --seed ${book.seed}\`.`
    : `- To run it again: \`node studies/motor_finance_book/run.mjs --size ${book.size} --seed ${book.seed}\`.`);
  const made = timing.scenarios.as_made;
  const used = timing.machine.cores_used;
  const on = used === 1 ? 'on one core' : `on ${used} cores`;
  lines.push(`- Time: ${scenarios.length} runs took ${timing.total_seconds.toFixed(1)} seconds in all, one after another, `
    + (used === 1 ? 'on one core. ' : `each split across ${used} cores at once. `)
    + `The rules as made took ${made.seconds.toFixed(1)} seconds, ${commas(Math.round(made.agreements_a_second))} agreements a second, `
    + `so 300,000 agreements like these would take about ${timing.per_300000_minutes.toFixed(1)} minutes ${on}.`);
  lines.push(`- Machine: ${timing.machine.line}.`);
  lines.push('');
  return lines.join('\n');
}

try {
  process.exitCode = await main();
} catch (error) {
  process.stderr.write(`${error.message}\n`);
  process.exitCode = 2;
}
