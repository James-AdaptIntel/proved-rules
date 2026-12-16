// The scenario runner offered as a tool in arm D of the "same model, different tools"
// measurement (evals/README.md). It runs the measurement's book under scenarios of the motor
// finance study and gives the study's own figures, with each agreement's figure beside them.
//
//   echo '{"scenarios": ["high_commission_55_and_26"]}' | node evals/motor_book/scenario_tool.mjs
//
// One JSON object in on standard input, one out on standard output. `scenarios` is a list of
// scenario keys; left out, every scenario is run. The rules as made are always run, since
// every other scenario is set against them. Where a scenario leaves agreements with no figure
// the book has no total under it, so the total and the change are null, as the study's own
// report shows "No figure" and no fall. A bad call gets {"error": "..."} and exit code 1.
// The tool's name, description and input schema as a model is offered them are in evals/arms.py.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { SCENARIOS } from '../../studies/motor_finance_book/scenarios.mjs';
import { line, study } from './reference.mjs';

// A scenario's row of the study's figures, without the splits by scheme and product. No
// figure is not a figure of nothing: with any agreement left without one, there is no total.
function summary(row) {
  const { by_scheme, by_product, ...kept } = row;
  if (row.no_figure === 0) return kept;
  return { ...kept, total_redress_pence: null, change_pence: null, change_percent: null,
    no_total_because: `the rule gives no figure for ${row.no_figure} of the agreements it answers` };
}

export function answer(call) {
  if (call === null || typeof call !== 'object' || Array.isArray(call)) throw new RangeError('the call must be a JSON object');
  const unknown = Object.keys(call).filter(key => key !== 'scenarios');
  if (unknown.length) throw new RangeError(`unknown field ${unknown[0]}: the only field is scenarios`);
  const known = SCENARIOS.map(scenario => scenario.key);
  const asked = call.scenarios ?? known;
  if (!Array.isArray(asked)) throw new RangeError('scenarios must be a list of scenario keys');
  for (const key of asked) {
    if (!known.includes(key)) throw new RangeError(`no scenario ${JSON.stringify(key)}: the scenarios are ${known.join(', ')}`);
  }
  const { book, rows, records } = study();
  const wanted = known.filter(key => key === 'as_made' || asked.includes(key));
  return {
    book: { agreements: book.length },
    scenarios: wanted.map(key => ({
      ...summary(rows[key]),
      each_agreement: book.map((entry, i) => line(entry, records[key][i], key === 'as_made' ? null : records.as_made[i])),
    })),
  };
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  try {
    const text = readFileSync(0, 'utf8').trim();
    console.log(JSON.stringify(answer(text === '' ? {} : JSON.parse(text))));
  } catch (error) {
    console.log(JSON.stringify({ error: String(error.message ?? error) }));
    process.exitCode = 1;
  }
}
