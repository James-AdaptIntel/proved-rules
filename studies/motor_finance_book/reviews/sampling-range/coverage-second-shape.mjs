// Repeated draws of a second shape: the figure and its standard error for each seed, for the rows the page gives a range for.
const W = process.argv[2], from = +process.argv[3], to = +process.argv[4], size = +process.argv[5];
const { assess } = await import(`${W}/rules/motor_finance_redress/run_model.mjs`);
const { makeBook } = await import(`${W}/studies/motor_finance_book/book.mjs`);
const { SCENARIOS, planTasks, runTask, runsFrom, spreadOf } = await import(`${W}/studies/motor_finance_book/scenarios.mjs`);
const KEYS = ['as_made', 'high_commission_55_and_26', 'commission_repayment_every_case', 'compensatory_interest_eight_percent'];
const wanted = SCENARIOS.filter(s => KEYS.includes(s.key));
const shape = { pcp_share: 0.7, agreement_dates: { from: '2014-01-01', to: '2021-12-31' }, credit_pounds: { min: 8000, max: 35000 },
  apr_percent: { min: 3, max: 12 }, commission_share_of_charge: { min: 0.2, max: 0.5 }, discretionary_commission_share: 0.6 };
for (let seed = from; seed <= to; seed += 1) {
  const book = makeBook(seed, size, shape);
  const results = planTasks(size, size, wanted).map(task => runTask(assess, task, book.slice(task.from, task.to).map(e => e.facts)));
  console.log(JSON.stringify({ seed, size, spread: spreadOf(runsFrom(results, size, wanted), book) }));
}
