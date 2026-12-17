// Repeated draws of the default book: the figure and its standard error for each seed, as the page works them.
const W = process.argv[2], from = +process.argv[3], to = +process.argv[4], size = +process.argv[5];
const { assess } = await import(`${W}/rules/motor_finance_redress/run_model.mjs`);
const { makeBook } = await import(`${W}/studies/motor_finance_book/book.mjs`);
const { SCENARIOS, planTasks, runTask, runsFrom, spreadOf } = await import(`${W}/studies/motor_finance_book/scenarios.mjs`);
for (let seed = from; seed <= to; seed += 1) {
  const book = makeBook(seed, size, {});
  const results = planTasks(size, size, SCENARIOS).map(task => runTask(assess, task, book.slice(task.from, task.to).map(e => e.facts)));
  console.log(JSON.stringify({ seed, size, spread: spreadOf(runsFrom(results, size, SCENARIOS), book) }));
}
