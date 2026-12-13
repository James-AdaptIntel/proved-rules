#!/usr/bin/env node
import { writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { describe, run } from '../../../index.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(__dirname, '..');
const RESULTS_DIR = resolve(ROOT, 'results');

const EMPTY_VENUES = Object.freeze({
  uk_trading_venue: false,
  uk_overseas_mtf_otf: false,
  gibraltar_trading_venue: false,
  eu_trading_venue: false,
});

const EU_ONLY_VENUES = Object.freeze({
  uk_trading_venue: false,
  uk_overseas_mtf_otf: false,
  gibraltar_trading_venue: false,
  eu_trading_venue: true,
});

const UK_AND_EU_VENUES = Object.freeze({
  uk_trading_venue: true,
  uk_overseas_mtf_otf: false,
  gibraltar_trading_venue: false,
  eu_trading_venue: true,
});

const EXPECTED_DIGESTS = Object.freeze({
  module_sha256: '39b92dce4548185aec60636f8f9cca5b418ae0c0f8a3fdab91acd68429f8bfac',
  wrapper_sha256: 'aa53cf32e564bad3ab3bf8b27337b58fd0e2c6ec9e2968b38508d42bf205ed1a',
  rule_json_sha256: '27e0738ef4d10e2e0e628c60debc27bfc0549f477fdd37142e1645e00da420c7',
});

// Verified real-world Gate 2 FIRDS instruments (2026-12-12 snapshot)
const INSTRUMENTS = [
  {
    option_isin: 'DE000F1P2C22',
    option_name: 'GNS SI 20261218 PS AM C 1400 0',
    option_mic: 'XEUR',
    upcoming_rca: 'DE',
    expiry_date: '2026-12-18',
    termntn_date: '2026-12-18',
    horizon_class: 'static_counterfactual_expires_2026_12_18',
    recorded_dates_ge_2028_04_03: false,
    underlying_isin: 'GB0002374006',
    underlying_name: 'Diageo plc',
    underlying_uk_venues_summary: 'XLON (RMKT) + 27 UK MLTFs',
    direct: {
      traded_or_admitted: EU_ONLY_VENUES,
      admission_requested: EMPTY_VENUES,
      totv_match: EMPTY_VENUES,
    },
    underlying_full: {
      kind: 'single_chain',
      immediate: UK_AND_EU_VENUES,
      deeper: [],
    },
  },
  {
    option_isin: 'DE000C6JPUT0',
    option_name: 'CEC SI 20261218 PS AM C 2.40 0',
    option_mic: 'XEUR',
    upcoming_rca: 'DE',
    expiry_date: '2026-12-18',
    termntn_date: '2026-12-18',
    horizon_class: 'static_counterfactual_expires_2026_12_18',
    recorded_dates_ge_2028_04_03: false,
    underlying_isin: 'DE000A40ZVV0',
    underlying_name: 'Ceconomy AG',
    underlying_uk_venues_summary: '0 UK venues (XEMA DE RMKT + TWEM NL MLTF)',
    direct: {
      traded_or_admitted: EU_ONLY_VENUES,
      admission_requested: EMPTY_VENUES,
      totv_match: EMPTY_VENUES,
    },
    underlying_full: {
      kind: 'single_chain',
      immediate: EU_ONLY_VENUES,
      deeper: [],
    },
  },
  {
    option_isin: 'DE000F3CNNG6',
    option_name: 'ROY SI 20301220 PS AM C 40.00 0',
    option_mic: 'XEUR',
    upcoming_rca: 'NL',
    expiry_date: '2030-12-20',
    termntn_date: '2030-12-20',
    horizon_class: 'recorded_dates_on_or_after_2028_04_03',
    recorded_dates_ge_2028_04_03: true,
    underlying_isin: 'GB00BP6MXD84',
    underlying_name: 'Shell plc',
    underlying_uk_venues_summary: 'XLON (RMKT) + IOED (OTFS) + 28 UK MLTFs',
    direct: {
      traded_or_admitted: EU_ONLY_VENUES,
      admission_requested: EMPTY_VENUES,
      totv_match: EMPTY_VENUES,
    },
    underlying_full: {
      kind: 'single_chain',
      immediate: UK_AND_EU_VENUES,
      deeper: [],
    },
  },
];

const REGIMES = [
  {
    regime_key: 'pre_flex_uk_mifir',
    label: 'Pre-flex UK MiFIR (2026-01-15)',
    trade_date: '2026-01-15',
    flexibility: { eu_only: false, fx: false, index_over_reporting: false },
  },
  {
    regime_key: 'ps26_15_flexibility',
    label: 'PS26/15 supervisory flexibility (2026-12-12)',
    trade_date: '2026-12-12',
    flexibility: { eu_only: true, fx: false, index_over_reporting: false },
  },
  {
    regime_key: 'mar_14',
    label: 'Prospective MAR 14 (2028-04-10)',
    trade_date: '2028-04-10',
    flexibility: { eu_only: false, fx: false, index_over_reporting: false },
  },
];

const METHODS = [
  { method_key: 'rca_only_shortcut', engine: 'non_kernel_shortcut' },
  { method_key: 'direct_venue_only', engine: 'proved_rules_kernel' },
  { method_key: 'relationship_default', engine: 'proved_rules_kernel' },
  { method_key: 'relationship_reading13_alt', engine: 'proved_rules_kernel' },
];

const FIRDS_SCENARIOS = [
  {
    scenario_key: 'both_present',
    label: '1. Retained (both derivative and UK underlying in FIRDS)',
    firds: { instrument_absent_t7: false, underlying_or_ref_absent_t7: false },
    stage2_firds_only_status: 'complete',
    noteForRegime: () =>
      'Both option ISIN and underlying ISIN present in FCA FIRDS; Stage 2 resolves underlying venues cleanly.',
  },
  {
    scenario_key: 'derivative_absent',
    label: '2. EU derivative removed from FIRDS, UK underlying retained (CP26/34 paras 3.13-3.14)',
    firds: { instrument_absent_t7: true, underlying_or_ref_absent_t7: false },
    stage2_firds_only_status: 'enrichment_incomplete',
    noteForRegime: (regimeKey) => regimeKey === 'ps26_15_flexibility'
      ? 'PS26/15 transitional regime: Stage 2 FIRDS-only loses option->underlying link (enrichment_incomplete); degraded fallback shifts to relief_under_supervisory_flexibility, whereas external link keeps default Reading 13=true at required (limb_a_direct_venue).'
      : 'MAR 14 regime: Stage 2 FIRDS-only loses option->underlying link (enrichment_incomplete); if underlying ISIN/venues are known via exchange/vendor feed, Stage 3 returns required under default per-limb Reading 5 (underlying_or_ref_absent_t7=false). Alternative literal MAR 14.5.3G derivative-absence reading remains an open legal question.',
  },
  {
    scenario_key: 'underlying_absent',
    label: '3. Derivative retained in FIRDS, underlying absent',
    firds: { instrument_absent_t7: false, underlying_or_ref_absent_t7: true },
    stage2_firds_only_status: 'enrichment_incomplete',
    noteForRegime: (regimeKey) => regimeKey === 'ps26_15_flexibility'
      ? 'PS26/15 transitional regime: MAR 14.5.3G T+7 safe harbour is not in force pre-2028; Stage 2 FIRDS-only halts at enrichment_incomplete and degraded fallback flips to relief_under_supervisory_flexibility, while external link stays required under Reading 13=true.'
      : 'MAR 14 regime: Stage 2 FIRDS-only halts at enrichment_incomplete; Stage 3 applies MAR 14.5.3G safe harbour -> optional_under_firds_safe_harbour when apply_firds_t7_safe_harbour=true.',
  },
  {
    scenario_key: 'both_absent',
    label: '4. Both derivative and underlying absent from FIRDS',
    firds: { instrument_absent_t7: true, underlying_or_ref_absent_t7: true },
    stage2_firds_only_status: 'enrichment_incomplete',
    noteForRegime: (regimeKey) => regimeKey === 'ps26_15_flexibility'
      ? 'PS26/15 transitional regime: MAR 14.5.3G T+7 safe harbour is not in force pre-2028; Stage 2 FIRDS-only halts at enrichment_incomplete and degraded fallback returns relief_under_supervisory_flexibility, while external link stays required under Reading 13=true.'
      : 'MAR 14 regime: Stage 2 FIRDS-only holds at enrichment_incomplete; Stage 3 returns optional_under_firds_safe_harbour (if underlying known externally) or out_of_scope (if degraded to underlying=none).',
  },
  {
    scenario_key: 'within_t7',
    label: '5. Reference data arrives within T+7 working days',
    firds: { instrument_absent_t7: false, underlying_or_ref_absent_t7: false },
    stage2_firds_only_status: 'complete_within_t7',
    noteForRegime: (regimeKey) => regimeKey === 'ps26_15_flexibility'
      ? 'PS26/15 transitional regime: snapshot data resolved; external/FIRDS link keeps default Reading 13=true at required (limb_a_direct_venue).'
      : 'MAR 14 regime: arrival within 7 working days makes instrument_absent_t7=false and underlying_or_ref_absent_t7=false; MAR 14.5.3G safe harbour is unavailable.',
  },
  {
    scenario_key: 'after_t7',
    label: '6. Reference data unavailable after T+7 working days',
    firds: { instrument_absent_t7: true, underlying_or_ref_absent_t7: true },
    stage2_firds_only_status: 'enrichment_incomplete_after_t7',
    noteForRegime: (regimeKey) => regimeKey === 'ps26_15_flexibility'
      ? 'PS26/15 transitional regime: MAR 14.5.3G T+7 safe harbour is not in force pre-2028; Stage 2 halts at enrichment_incomplete_after_t7, degraded fallback flips to relief_under_supervisory_flexibility, and external link remains required under Reading 13=true.'
      : 'MAR 14 regime: continued absence after T+7 triggers MAR 14.5.3G safe harbour (optional_under_firds_safe_harbour) when apply_firds_t7_safe_harbour=true, vs required when apply_firds_t7_safe_harbour=false.',
  },
];

function baseFacts({ trade_date, flexibility, direct, underlying, firds, readings }) {
  return {
    trade_date,
    flexibility,
    subject_to_uk_emir: true,
    uk_emir_reported_same_txn: true,
    direct,
    underlying,
    instrument_flags: {
      is_fx_derivative: false,
      is_crypto_derivative: false,
      is_article_89_fractional_right: false,
      fractional_ref_venues: EMPTY_VENUES,
      fractional_ref_admission_requested: EMPTY_VENUES,
    },
    firds,
    ...(readings ? { readings } : {}),
  };
}

function evalRcaShortcut(inst, reg) {
  const isGbRca = inst.upcoming_rca === 'GB';
  if (reg.regime_key === 'pre_flex_uk_mifir') {
    return {
      regime: 'uk_mifir_strict',
      status: isGbRca ? 'required' : 'not_required',
      basis: isGbRca ? 'non_kernel_rca_eq_gb' : 'non_kernel_rca_ne_gb',
      immediate_underlying_only_applied: false,
      uk_emir_fx_gate_triggered: false,
    };
  }
  if (reg.regime_key === 'ps26_15_flexibility') {
    return {
      regime: 'uk_mifir_with_flexibility',
      status: isGbRca ? 'required' : 'relief_under_supervisory_flexibility',
      basis: isGbRca ? 'non_kernel_rca_eq_gb' : 'non_kernel_eu_only_non_gb_rca',
      immediate_underlying_only_applied: false,
      uk_emir_fx_gate_triggered: false,
    };
  }
  return {
    regime: 'mar_14',
    status: isGbRca ? 'required' : 'not_required',
    basis: isGbRca ? 'non_kernel_rca_eq_gb' : 'non_kernel_rca_ne_gb',
    immediate_underlying_only_applied: false,
    uk_emir_fx_gate_triggered: false,
  };
}

function csvEscape(v) {
  const s = v === null || v === undefined ? '' : String(v);
  if (/[",\n\r]/.test(s)) {
    return `"${s.replaceAll('"', '""')}"`;
  }
  return s;
}

async function main() {
  const ruleMeta = describe('uk_transaction_reporting_scope');
  for (const [key, expected] of Object.entries(EXPECTED_DIGESTS)) {
    if (ruleMeta[key] !== expected) {
      throw new Error(
        `Research Note 001 kernel mismatch: ${key}; expected ${expected}, observed ${ruleMeta[key]}`
      );
    }
  }
  const readingSwitches = Object.fromEntries(
    Object.entries(ruleMeta.input.properties.readings.properties).map(([k, v]) => [k, v.default])
  );

  let totalKernelInvocations = 0;
  const invokeKernel = async (facts) => {
    totalKernelInvocations += 1;
    return run('uk_transaction_reporting_scope', facts, { today: '2026-12-13' });
  };

  const methodMatrix = [];
  for (const inst of INSTRUMENTS) {
    for (const reg of REGIMES) {
      for (const method of METHODS) {
        let answer;
        let readingsUsed = null;
        if (method.method_key === 'rca_only_shortcut') {
          answer = evalRcaShortcut(inst, reg);
        } else {
          const underlying = method.method_key === 'direct_venue_only'
            ? { kind: 'none' }
            : inst.underlying_full;
          if (method.method_key === 'relationship_reading13_alt') {
            readingsUsed = { eu_relief_blocked_by_other_uk_limb: false };
          }
          const facts = baseFacts({
            trade_date: reg.trade_date,
            flexibility: reg.flexibility,
            direct: inst.direct,
            underlying,
            firds: { instrument_absent_t7: false, underlying_or_ref_absent_t7: false },
            readings: readingsUsed,
          });
          const res = await invokeKernel(facts);
          answer = res.answer;
        }

        methodMatrix.push({
          matrix_section: 'regime_x_method',
          option_isin: inst.option_isin,
          option_name: inst.option_name,
          upcoming_rca: inst.upcoming_rca,
          expiry_date: inst.expiry_date,
          horizon_class: inst.horizon_class,
          recorded_dates_ge_2028_04_03: inst.recorded_dates_ge_2028_04_03,
          underlying_isin: inst.underlying_isin,
          underlying_name: inst.underlying_name,
          regime_key: reg.regime_key,
          trade_date: reg.trade_date,
          method_or_scenario: method.method_key,
          engine: method.engine,
          reading_overrides: readingsUsed ? JSON.stringify(readingsUsed) : '{}',
          stage2_firds_only_status: 'complete',
          regime: answer.regime,
          status: answer.status,
          basis: answer.basis,
          immediate_underlying_only_applied: answer.immediate_underlying_only_applied,
          uk_emir_fx_gate_triggered: answer.uk_emir_fx_gate_triggered,
          degraded_firds_only_status: '',
          degraded_firds_only_basis: '',
          notes: method.method_key === 'rca_only_shortcut'
            ? `Non-kernel heuristic (rca === 'GB'); observed RCA=${inst.upcoming_rca}`
            : '',
        });
      }
    }
  }

  const firdsInstruments = INSTRUMENTS.filter(i => i.option_isin === 'DE000F1P2C22' || i.option_isin === 'DE000F3CNNG6');
  const firdsRegimes = REGIMES.filter(r => r.regime_key === 'ps26_15_flexibility' || r.regime_key === 'mar_14');
  const firdsMatrix = [];
  const availInstRegimeStates = new Set();
  const availPrimaryInputs = new Set();
  const availAllInputs = new Set();

  for (const inst of firdsInstruments) {
    for (const reg of firdsRegimes) {
      for (const sc of FIRDS_SCENARIOS) {
        availInstRegimeStates.add(JSON.stringify([
          inst.option_isin,
          reg.regime_key,
          sc.firds.instrument_absent_t7,
          sc.firds.underlying_or_ref_absent_t7,
        ]));

        // Stage 3 kernel evaluated with full underlying structure (external/cached link known)
        const knownFacts = baseFacts({
          trade_date: reg.trade_date,
          flexibility: reg.flexibility,
          direct: inst.direct,
          underlying: inst.underlying_full,
          firds: sc.firds,
        });
        const knownKey = JSON.stringify(knownFacts);
        availPrimaryInputs.add(knownKey);
        availAllInputs.add(knownKey);
        const knownRes = await invokeKernel(knownFacts);

        // Degraded FIRDS-only pipeline path when Stage 2 cannot resolve underlying (underlying=none)
        const firdsOnlyUnderlying = (sc.scenario_key === 'both_present' || sc.scenario_key === 'within_t7')
          ? inst.underlying_full
          : { kind: 'none' };
        const degradedFacts = baseFacts({
          trade_date: reg.trade_date,
          flexibility: reg.flexibility,
          direct: inst.direct,
          underlying: firdsOnlyUnderlying,
          firds: sc.firds,
        });
        availAllInputs.add(JSON.stringify(degradedFacts));
        const degradedRes = await invokeKernel(degradedFacts);

        // Reading 5 sensitivity under MAR 14 (apply_firds_t7_safe_harbour: false)
        let reading5OffAnswer = null;
        if (reg.regime_key === 'mar_14' && (sc.firds.instrument_absent_t7 || sc.firds.underlying_or_ref_absent_t7)) {
          const r5Facts = baseFacts({
            trade_date: reg.trade_date,
            flexibility: reg.flexibility,
            direct: inst.direct,
            underlying: inst.underlying_full,
            firds: sc.firds,
            readings: { apply_firds_t7_safe_harbour: false },
          });
          availAllInputs.add(JSON.stringify(r5Facts));
          reading5OffAnswer = (await invokeKernel(r5Facts)).answer;
        }

        firdsMatrix.push({
          matrix_section: 'firds_availability',
          option_isin: inst.option_isin,
          option_name: inst.option_name,
          upcoming_rca: inst.upcoming_rca,
          expiry_date: inst.expiry_date,
          horizon_class: inst.horizon_class,
          recorded_dates_ge_2028_04_03: inst.recorded_dates_ge_2028_04_03,
          underlying_isin: inst.underlying_isin,
          underlying_name: inst.underlying_name,
          regime_key: reg.regime_key,
          trade_date: reg.trade_date,
          method_or_scenario: sc.scenario_key,
          engine: 'proved_rules_kernel',
          reading_overrides: '{}',
          stage2_firds_only_status: sc.stage2_firds_only_status,
          regime: knownRes.answer.regime,
          status: knownRes.answer.status,
          basis: knownRes.answer.basis,
          immediate_underlying_only_applied: knownRes.answer.immediate_underlying_only_applied,
          uk_emir_fx_gate_triggered: knownRes.answer.uk_emir_fx_gate_triggered,
          degraded_firds_only_status: degradedRes.answer.status,
          degraded_firds_only_basis: degradedRes.answer.basis,
          reading5_safe_harbour_off_status: reading5OffAnswer ? reading5OffAnswer.status : '',
          notes: sc.noteForRegime(reg.regime_key),
        });
      }
    }
  }

  const generatedAtUtc = process.env.PROVED_RULES_TIMESTAMP || new Date().toISOString().replace(/\.\d{3}Z$/, 'Z');
  const output = {
    generated_at_utc: generatedAtUtc,
    snapshot_date: '2026-12-12',
    methodology_disclosure: {
      total_scenario_rows: methodMatrix.length + firdsMatrix.length,
      kernel_backed_scenario_rows: methodMatrix.filter(r => r.engine === 'proved_rules_kernel').length + firdsMatrix.length,
      non_kernel_shortcut_rows: methodMatrix.filter(r => r.engine === 'non_kernel_shortcut').length,
      total_kernel_invocations: totalKernelInvocations,
      distinct_firds_availability_instrument_regime_states: availInstRegimeStates.size,
      distinct_firds_availability_primary_kernel_inputs: availPrimaryInputs.size,
      distinct_firds_availability_all_kernel_inputs: availAllInputs.size,
      stage2_note: 'Stage 2 completeness states (complete, enrichment_incomplete, complete_within_t7, enrichment_incomplete_after_t7) are stipulated FIRDS-availability scenarios rather than an end-to-end production enrichment pipeline or working-day deadline calculator.',
      duplicate_input_note: 'The 24 FIRDS-availability scenario rows represent 16 distinct instrument x regime x FIRDS-state combinations and 8 distinct primary Stage 3 kernel input configurations. Diageo and Shell are separate empirical witnesses but share identical scope-relevant venue boolean inputs. Including degraded-path (6) and Reading 5-off (3) sensitivity evaluations, the availability experiment exercises 17 distinct kernel input objects.',
      constant_snapshot_note: 'All regime comparisons hold the selected 2026-12-12 FIRDS instrument relationships constant as policy counterfactuals, rather than asserting execution availability on each simulated trade date.',
      hm_treasury_repeal_note: 'Prospective MAR 14 regime-transition counterfactuals assume that overlapping statutory UK MiFIR transaction-reporting scope provisions are repealed or displaced by 3 April 2028 (matching rule.json caution).',
      saturday_trade_date_note: '2026-12-12 is a Saturday used as the snapshot-aligned PS26/15 counterfactual date.',
    },
    rule_metadata: {
      name: ruleMeta.name,
      title: ruleMeta.title,
      status: ruleMeta.status,
      reviewed_by: ruleMeta.reviewed_by,
      checked_on: ruleMeta.checked_on,
      review_by: ruleMeta.review_by,
      module_sha256: ruleMeta.module_sha256,
      wrapper_sha256: ruleMeta.wrapper_sha256,
      rule_json_sha256: ruleMeta.rule_json_sha256,
      reading_switches_defaults: readingSwitches,
    },
    instruments: INSTRUMENTS.map(({ direct, underlying_full, ...rest }) => rest),
    regime_x_method_matrix: methodMatrix,
    firds_availability_matrix: firdsMatrix,
  };

  mkdirSync(RESULTS_DIR, { recursive: true });
  const jsonPath = resolve(RESULTS_DIR, 'counterfactual_matrix.json');
  writeFileSync(jsonPath, JSON.stringify(output, null, 2) + '\n', 'utf8');

  const csvColumns = [
    'matrix_section',
    'option_isin',
    'upcoming_rca',
    'expiry_date',
    'horizon_class',
    'recorded_dates_ge_2028_04_03',
    'underlying_isin',
    'regime_key',
    'trade_date',
    'method_or_scenario',
    'engine',
    'reading_overrides',
    'stage2_firds_only_status',
    'regime',
    'status',
    'basis',
    'immediate_underlying_only_applied',
    'uk_emir_fx_gate_triggered',
    'degraded_firds_only_status',
    'degraded_firds_only_basis',
    'reading5_safe_harbour_off_status',
    'notes',
  ];

  const allRows = [...methodMatrix, ...firdsMatrix];
  const csvLines = [
    csvColumns.join(','),
    ...allRows.map(row => csvColumns.map(col => csvEscape(row[col])).join(',')),
  ];
  const csvPath = resolve(RESULTS_DIR, 'counterfactual_matrix.csv');
  writeFileSync(csvPath, csvLines.join('\n') + '\n', 'utf8');

  console.log(`Rule: ${ruleMeta.name}`);
  console.log(`module_sha256:    ${ruleMeta.module_sha256}`);
  console.log(`wrapper_sha256:   ${ruleMeta.wrapper_sha256}`);
  console.log(`rule_json_sha256: ${ruleMeta.rule_json_sha256}`);
  console.log(`Wrote ${methodMatrix.length} regime_x_method rows + ${firdsMatrix.length} firds_availability rows (${allRows.length} total)`);
  console.log(`JSON: ${jsonPath}`);
  console.log(`CSV:  ${csvPath}`);
}

main().catch(err => {
  console.error(err);
  process.exit(1);
});
