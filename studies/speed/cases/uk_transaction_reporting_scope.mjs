// Made-up UK MiFIR transaction-reporting trades, for timing the rule uk_transaction_reporting_scope
// over many trades (../speed.mjs). Seeded, so the same seed and size give the same cases. The
// figures it gives are of no interest: only how long the rule takes.
//
// The facts are those rules/uk_transaction_reporting_scope/rule.json takes, built from the synthetic
// blotter generator in ../../mifir_blotter/blotter.mjs with the baseline evaluation date and
// default legal readings.
import { checkSeedAndSize } from '../draw.mjs';
import { DEFAULT_AS_OF_DATE, generateSyntheticBlotter, rowToFacts } from '../../mifir_blotter/blotter.mjs';

export const ASSUMPTIONS = {
  blotter: {
    label: 'Synthetic blotter trades from studies/mifir_blotter/blotter.mjs: UK MiFID/EMIR firms (8/9) and UK branches outside UK EMIR (1/9), spanning UK equities, EU-only equities/bonds, Gibraltar instruments, EU options on UK shares, OTC CFDs/swaps (including Market Watch 65 chains), FX derivatives, cryptoasset derivatives, Art. 89 fractional rights, UK overseas MTF/OTF trades, index/basket derivatives, and FIRDS T+7 absence cases.',
  },
  trade_date: {
    label: `Execution date: baseline ${DEFAULT_AS_OF_DATE}, within the PS26/15 supervisory flexibility window (2026-08-03 to 2028-04-02).`,
    as_of_date: DEFAULT_AS_OF_DATE,
  },
  readings: {
    label: 'Default flexibility flags (all false) and default legal readings (DEFAULT_READINGS in rules/uk_transaction_reporting_scope/run_model.mjs).',
  },
};

export function makeCases(seed, size) {
  checkSeedAndSize(seed, size);
  return generateSyntheticBlotter(size, seed).map(row => ({
    id: row.trade_id,
    ...rowToFacts(row, { tradeDate: DEFAULT_AS_OF_DATE }),
  }));
}
