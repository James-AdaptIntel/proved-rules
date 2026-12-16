// The scenarios of the motor finance study, and the working of every figure the study reports
// from the rule's answers. Nothing here imports anything, so it runs in a browser as it is.
//
// run.mjs (Node) and the page's tool on provedrules.com (a browser) both import it, so for the
// same book they cannot differ: a scenario is a change made to each agreement's facts before
// the rule answers it (`apply`), `summarise` reads the answers to one scenario, and `compareRuns`
// sets every scenario against the rules as made. The rule itself is not here: the caller
// supplies it (run.mjs through the batch runner, a browser through the rule's own `assess`).
//
// A record is what the batch runner writes for one agreement, or `recordFor` makes in its place:
//   { answer: { redress_pence, scheme_case, no_figure_because } }   the rule answered
//   { refused: [reason, ...] }                                       the facts were not accepted
//   { error: "..." }                                                 the rule failed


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

export const SCENARIOS = [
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

// A refusal grouped by its message up to the first colon, or by the kind of ending.
export const reasonOf = problems => {
  const first = problems[0];
  const kind = /^early_settlement\[\d+\]\.kind (voluntary_termination|repossession|lender_termination)\b/.exec(first);
  return kind ? kind[1] : first.split(':')[0];
};

export const add = (table, key, by = 1) => {
  table[key] = (table[key] ?? 0) + by;
};
export const sorted = table => Object.fromEntries(Object.entries(table).sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0)));
const percent = (change, base) => (base === 0 ? null : Math.round((change / base) * 1e6) / 1e4);

// A figure: the redress in pence, no figure counted as 0, or undefined if not answered.
const figureOf = record => (record.answer ? record.answer.redress_pence ?? 0 : undefined);

export function summarise(scenario, records, base, book) {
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
    // An agreement from a visitor's own file has no product, and may be dated outside both
    // schemes: it counts in the totals and in no part.
    const parts = [split.by_scheme[entry.scheme], split.by_product[entry.product]].filter(Boolean);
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

// ---- records and the comparison -----------------------------------------------------------

// The record for one agreement, made as the batch runner makes it, from the rule's own
// `assess` (run_model.mjs). A refusal is a RangeError; any other failure is an error. Only the
// fields the figures are worked from are kept.
export function recordFor(assess, facts) {
  try {
    const { redress_pence, scheme_case, no_figure_because } = assess(facts);
    return { answer: { redress_pence, scheme_case, ...(no_figure_because === undefined ? {} : { no_figure_because }) } };
  } catch (error) {
    if (error instanceof RangeError) return { refused: [error.message] };
    return { error: String(error.message ?? error) };
  }
}

// Every scenario's figures, each set against the first (the rules as made). `runs` is
// [{ scenario, records }, ...] in the order of SCENARIOS, `book` the agreements the records
// answer, in the same order. This is the `scenarios` list of sensitivity.json.
export function compareRuns(runs, book) {
  const baseRecords = runs[0].records;
  const baseSummary = summarise(runs[0].scenario, baseRecords, null, book);
  return runs.map((run, index) => {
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
}

// ---- splitting the work across workers ----------------------------------------------------

// The rules as made and the seven switches: the base and the points put to the Upper Tribunal,
// which is what the page's tool runs. The other six scenarios (the schedule settings and less
// payment data) are slower and need run.mjs.
export const DISPUTED_POINTS = SCENARIOS.filter(scenario => scenario.group === 'base' || scenario.group === 'switch');

// One task for each stretch of `chunk` agreements in each of `wanted` scenarios (all of them
// unless said): { scenario, from, to }, the scenario an index into SCENARIOS and the agreements
// from `from` up to (not including) `to`. A worker takes a task and the facts of those
// agreements and gives `runTask`'s answer, in any order and on any number of workers; `runsFrom`
// puts the answers together again.
export function planTasks(size, chunk, wanted = SCENARIOS) {
  const tasks = [];
  for (let from = 0; from < size; from += chunk) {
    for (const scenario of wanted) tasks.push({ scenario: SCENARIOS.indexOf(scenario), from, to: Math.min(from + chunk, size) });
  }
  return tasks;
}

// Runs one task. `facts` is the facts of agreements task.from to task.to, as the book makes
// them; `assess` is the rule's own (run_model.mjs).
export function runTask(assess, task, facts) {
  const { apply } = SCENARIOS[task.scenario];
  return { ...task, records: facts.map(each => recordFor(assess, apply(each))) };
}

// The runs `compareRuns` takes (the same `wanted`, the rules as made first), from the answers to
// every task of `planTasks`.
export function runsFrom(results, size, wanted = SCENARIOS) {
  const runs = wanted.map(scenario => ({ scenario, records: new Array(size) }));
  for (const { scenario, from, records } of results) {
    const run = runs.find(each => each.scenario === SCENARIOS[scenario]);
    if (run === undefined) throw new Error(`an answer for ${SCENARIOS[scenario].key}, which was not asked for`);
    records.forEach((record, i) => { run.records[from + i] = record; });
  }
  for (const run of runs) {
    for (let i = 0; i < size; i += 1) if (run.records[i] === undefined) throw new Error(`${run.scenario.key}: no answer for agreement ${i + 1}`);
  }
  return runs;
}

// ---- how far a sample can be trusted ------------------------------------------------------

// What a run of n made-up agreements says about the long-run average for its shape, worked from
// the run's own figures for each agreement. It is a range for that average per agreement, not a
// forecast of the next book's figure. For the rules as made,
// `mean_pence` is the figure per agreement (an agreement with no figure counts as nothing, as in
// the totals), `se_pence` its standard error (the average lies within about twice this of the
// mean) and `moved` the agreements with a figure above nothing. For another scenario they are the
// same for the change from the rules as made, worked from each agreement's own difference, so the
// draw both share cancels out, and `moved` is the differences that are not nothing. A change needs
// a figure on both sides: a scenario has none here if it, or the rules as made, gives no figure for
// some agreement. Where `moved` is small the range is not to be trusted: the caller screens it.
// This is about the sample and is not part of sensitivity.json: run.mjs does not write it.
export function spreadOf(runs, book) {
  const pence = record => (record.answer ? record.answer.redress_pence ?? 0 : 0);
  const n = book.length;
  const out = {};
  const measure = (values, counts) => {
    const mean = values.reduce((sum, v) => sum + v, 0) / n;
    const variance = n > 1 ? values.reduce((sum, v) => sum + (v - mean) ** 2, 0) / (n - 1) : 0;
    return { n, mean_pence: mean, se_pence: Math.sqrt(variance / n), moved: values.filter(counts).length };
  };
  const base = runs[0].records.map(pence);
  out[runs[0].scenario.key] = measure(base, v => v > 0);
  const hasNull = run => run.records.some(record => record.answer && record.answer.redress_pence === null);
  const baseHasNull = hasNull(runs[0]);
  for (const run of runs.slice(1)) {
    const lost = run.records.some((record, i) => (record.answer === undefined) !== (runs[0].records[i].answer === undefined));
    if (baseHasNull || hasNull(run) || lost) continue;
    out[run.scenario.key] = measure(run.records.map((record, i) => pence(record) - base[i]), v => v !== 0);
  }
  return out;
}
