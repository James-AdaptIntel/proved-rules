import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';

import {
  CSV_COLUMNS,
  PANEL_4_READINGS,
  analyzeEvaluatedRows,
  buildEvaluationRequests,
  classifyProjectionEvidenceStatus,
  collectFactualUkNexus,
  createCsvRecordFeeder,
  escapeCsvCell,
  escapeMdCell,
  factCacheKey,
  formatEnrichmentHoldsCsv,
  formatProjectionRetestsCsv,
  formatReadingDifferencesCsv,
  formatSummaryMd,
  generateSyntheticBlotter,
  parseBlotterCsv,
  parseConstituents,
  rowToFacts,
  serializeBlotterCsv,
  validateAndNormalizeRow,
} from '../studies/mifir_blotter/blotter.mjs';
import { parseArgs, runBlotterScan } from '../studies/mifir_blotter/run.mjs';
import { run as runModel } from '../rules/uk_transaction_reporting_scope/run_model.mjs';

function makeRawRow(overrides = {}) {
  return {
    trade_id: 'T-001',
    trade_timestamp_utc: '2026-07-06T12:00:00Z',
    entity_id: 'UKLE-01',
    firm_type: 'uk_mifid_emir',
    event_in_scope: 'true',
    package_id: '',
    instrument_isin: 'GB00TEST0001',
    underlying_isin: 'US00TEST0001',
    cfi_code: 'ESVUFR',
    execution_mic: 'XLON',
    upcoming_rca: 'GB',
    firds_snapshot_date: '2026-07-06',
    reporting_outcome: 'accepted',
    uk_emir_reported_same_txn: 'true',
    asset_class: 'equity',
    is_fx_derivative: 'false',
    is_crypto_derivative: 'false',
    is_article_89_fractional_right: 'false',
    direct_venues: 'uk',
    direct_admission_requested_venues: 'none',
    totv_match_venues: 'none',
    totv_test_basis: 'none',
    underlying_kind: 'none',
    immediate_venues: 'none',
    ultimate_venues: 'unknown',
    constituent_venues: 'none',
    index_constituents_confirmed: '',
    fractional_ref_venues: 'none',
    fractional_ref_admission_requested_venues: 'none',
    instrument_firds_absent_t7: 'false',
    underlying_or_ref_absent_t7: 'false',
    ...overrides,
  };
}

test('CSV round-trip preserves normalized blotter rows across 31 columns', () => {
  const rows = generateSyntheticBlotter(40, 2026);
  const csv = serializeBlotterCsv(rows);
  const lines = csv.trim().split('\n');
  assert.equal(lines[0].split(',').length, 31);
  assert.deepEqual(lines[0].split(','), [...CSV_COLUMNS]);
  const reparsed = parseBlotterCsv(csv);
  assert.equal(reparsed.length, 40);
  for (let i = 0; i < rows.length; i++) {
    assert.deepEqual(rowToFacts(reparsed[i]), rowToFacts(rows[i]));
    assert.deepEqual(reparsed[i].tags, rows[i].tags);
  }
});

test('Validation rejects adr_gdr/convertible without underlying and pre-2021 UTC timestamps', () => {
  assert.throws(
    () => validateAndNormalizeRow(makeRawRow({ asset_class: 'adr_gdr', underlying_kind: 'none' })),
    RangeError,
  );
  assert.throws(
    () => validateAndNormalizeRow(makeRawRow({ asset_class: 'convertible', underlying_kind: 'none' })),
    RangeError,
  );
  assert.throws(
    () => validateAndNormalizeRow(makeRawRow({ trade_timestamp_utc: '2020-12-31T22:59:59Z' })),
    RangeError,
  );
  assert.throws(
    () => validateAndNormalizeRow(makeRawRow({ trade_timestamp_utc: '2020-12-31T23:30:00Z' })),
    RangeError,
  );
});

test('rate_benchmark maps to none, FIRDS unknown maps to false with firds_t7_pending tag, and constituents deduplicate', () => {
  const rb = validateAndNormalizeRow(
    makeRawRow({
      asset_class: 'rate_benchmark',
      underlying_kind: 'single_chain',
      immediate_venues: 'uk',
      instrument_firds_absent_t7: 'unknown',
    }),
  );
  assert.equal(rb.underlying_kind, 'none');
  assert.equal(rb.instrument_firds_absent_t7, false);
  assert.ok(rb.tags.includes('firds_t7_pending'));

  const deduped = parseConstituents('uk|uk|eu|uk;eu|uk|none|uk;eu', 'constituent_venues');
  assert.equal(deduped.length, 4);
});

test('4-panel scanner detects MW65 traps, FX EMIR gate, ESMA TOTV warning, exclusions, and Reading 13 sensitivity', async t => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-scan-test-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));

  const customRows = [
    // 1. MW65 under-reporting blind spot (off-venue CFD on EU option over US share, not submitted)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-MW65-BLIND',
        instrument_isin: 'GB00BLIND001',
        asset_class: 'cfd',
        reporting_outcome: 'not_submitted',
        upcoming_rca: 'DE',
        direct_venues: 'none',
        underlying_kind: 'single_chain',
        immediate_venues: 'eu',
        ultimate_venues: 'none',
      }),
      0,
    ),
    // 2. MW65 inverse trap (off-venue CFD on US option over UK share, wrongly accepted)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-MW65-INVERSE',
        instrument_isin: 'GB00INVER002',
        asset_class: 'cfd',
        reporting_outcome: 'accepted',
        upcoming_rca: 'GB',
        direct_venues: 'none',
        underlying_kind: 'single_chain',
        immediate_venues: 'none',
        ultimate_venues: 'uk',
      }),
      1,
    ),
    // 3. UK branch FX derivative (red flag in Panel 2, drops out on MAR 14 in Panel 3)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-FX-BRANCH',
        instrument_isin: 'GB00FXBR0003',
        firm_type: 'uk_branch_non_emir',
        uk_emir_reported_same_txn: 'false',
        asset_class: 'fx_deriv',
        is_fx_derivative: 'true',
        direct_venues: 'uk',
      }),
      2,
    ),
    // 4. EU-listed option on UK share (Limb A -> Limb B shift in Panel 3, Reading 13 sensitivity in Panel 4)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-EU-OPT-UK',
        instrument_isin: 'DE00EUOPT004',
        asset_class: 'option',
        direct_venues: 'eu',
        underlying_kind: 'single_chain',
        immediate_venues: 'uk',
        ultimate_venues: 'uk',
        upcoming_rca: 'DE',
      }),
      3,
    ),
    // 5. Legacy ESMA 2017 TOTV row (Panel 3 warning)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-ESMA-TOTV',
        instrument_isin: 'XS00ESMA0005',
        direct_venues: 'none',
        totv_match_venues: 'uk',
        totv_test_basis: 'esma_2017',
      }),
      4,
    ),
    // 6. Excluded non-reportable event
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-EXCLUDED',
        event_in_scope: 'false',
        reporting_outcome: 'not_submitted',
      }),
      5,
    ),
  ];

  const csvPath = join(tmp, 'blotter.csv');
  const outDir = join(tmp, 'out');
  const { writeFileSync } = await import('node:fs');
  writeFileSync(csvPath, serializeBlotterCsv(customRows), 'utf8');

  const { report } = await runBlotterScan({
    synthetic: false,
    csv: csvPath,
    asOf: '2026-09-01',
    flexEuOnly: false,
    flexFx: false,
    flexIndexOverReporting: false,
    cores: 2,
    outDir,
  });

  assert.equal(report.total_rows, 6);
  assert.equal(report.panel1.in_scope_events, 5);
  assert.equal(report.panel1.excluded_non_reportable_events, 1);
  assert.equal(report.panel1.mw65_blind_spots, 1);
  assert.equal(report.panel1.mw65_inverse_traps, 1);
  assert.equal(report.panel2.red_flag_non_emir_fx, 1);
  assert.equal(report.panel3.dropping_out_fx, 1);
  assert.equal(report.panel3.eu_opt_uk_share_basis_shift, 1);
  assert.equal(report.panel3.esma_2017_mar14_warnings, 1);
  assert.equal(report.panel4.length, PANEL_4_READINGS.length);
  const reading13 = report.panel4.find(r => r.key === 'eu_relief_blocked_by_other_uk_limb');
  assert.ok(reading13 && reading13.changed_as_of >= 1);
  assert.ok(existsSync(join(outDir, 'summary.md')));
  assert.ok(existsSync(join(outDir, 'exceptions.csv')));
  const exCsv = readFileSync(join(outDir, 'exceptions.csv'), 'utf8');
  assert.ok(exCsv.includes('mw65_under_reporting_blind_spot'));
  assert.ok(exCsv.includes('mw65_inverse_over_reporting'));
  assert.ok(exCsv.includes('esma_2017_totv_retest_needed_for_mar14'));
});

test('Regression: relieved UK-EMIR FX does not trigger red_flag_non_emir_fx and optional index transition does not increment dropping_out_total', async t => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-regression-test-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));

  const rows = [
    // 1. Relieved UK-EMIR FX derivative on UK venue (gate triggered, but passed -> relief_under_supervisory_flexibility)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-FX-RELIEVED',
        trade_timestamp_utc: '2026-09-01T12:00:00Z',
        firm_type: 'uk_mifid_emir',
        uk_emir_reported_same_txn: 'true',
        asset_class: 'fx_deriv',
        is_fx_derivative: 'true',
        direct_venues: 'uk',
      }),
      0,
    ),
    // 2. Confirmed-zero instrument index: optional_voluntary_reporting in Panel 2 -> not_required on MAR 14
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-INDEX-ZERO',
        trade_timestamp_utc: '2026-09-01T12:00:00Z',
        asset_class: 'swap',
        execution_mic: 'XOFF',
        upcoming_rca: '',
        direct_venues: 'none',
        underlying_kind: 'instrument_index',
        constituent_venues: 'none',
        index_constituents_confirmed: 'true',
      }),
      1,
    ),
  ];

  const csvPath = join(tmp, 'blotter.csv');
  const { writeFileSync } = await import('node:fs');
  writeFileSync(csvPath, serializeBlotterCsv(rows), 'utf8');

  const { report, summaryMd } = await runBlotterScan({
    synthetic: false,
    csv: csvPath,
    asOf: '2026-09-01',
    flexEuOnly: false,
    flexFx: false,
    flexIndexOverReporting: false,
    cores: 1,
  });

  assert.equal(report.panel2.relieved_fx, 1);
  assert.equal(report.panel2.red_flag_non_emir_fx, 0);
  assert.equal(report.panel2.relieved_index_voluntary, 1);
  assert.equal(report.panel3.dropping_out_fx, 1);
  assert.equal(report.panel3.dropping_out_total, 1);
  assert.equal(report.panel3.dropping_out_eu_only, 0);
  assert.ok(summaryMd.includes('FX derivatives (not cryptoasset derivatives): 1'));
});

test('Regression: impossible calendar date and empty constituent pipe segment throw RangeError', () => {
  assert.throws(
    () => validateAndNormalizeRow(makeRawRow({ trade_timestamp_utc: '2026-02-30T12:00:00Z' })),
    RangeError,
  );
  assert.throws(
    () => parseConstituents('uk|', 'constituent_venues'),
    RangeError,
  );
  assert.throws(
    () => parseConstituents('uk||eu', 'constituent_venues'),
    RangeError,
  );
});

test('Regression: excluded-event over-reports and RCA discrepancy split (V1/V2)', async t => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-v1-v2-test-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));

  const rows = [
    // 1. Excluded non-reportable event wrongly accepted -> excluded_event_over_reports = 1
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-EXCL-ACCEPTED',
        event_in_scope: 'false',
        reporting_outcome: 'accepted',
      }),
      0,
    ),
    // 2. Excluded non-reportable event not submitted -> not counted as over-report
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-EXCL-NONE',
        event_in_scope: 'false',
        reporting_outcome: 'not_submitted',
      }),
      1,
    ),
    // 3. Post-MAR14 EU-only equity with upcoming_rca = GB -> not_required && RCA=GB -> upcoming_rca_gb_not_required (NOT upcoming_rca_discrepancies)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-RCA-GB-NOT-REQ',
        trade_timestamp_utc: '2028-04-10T12:00:00Z',
        direct_venues: 'eu',
        upcoming_rca: 'GB',
        reporting_outcome: 'not_submitted',
      }),
      2,
    ),
    // 4. EU-listed option on UK share with upcoming_rca = DE -> required && RCA != GB && hasUkNexus -> upcoming_rca_discrepancies = 1
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-RCA-NON-GB-NEXUS',
        trade_timestamp_utc: '2026-07-06T12:00:00Z',
        asset_class: 'option',
        direct_venues: 'eu',
        underlying_kind: 'single_chain',
        immediate_venues: 'uk',
        ultimate_venues: 'uk',
        upcoming_rca: 'DE',
      }),
      3,
    ),
  ];

  const csvPath = join(tmp, 'blotter.csv');
  const { writeFileSync } = await import('node:fs');
  writeFileSync(csvPath, serializeBlotterCsv(rows), 'utf8');

  const { report, summaryMd, exceptionsCsv } = await runBlotterScan({
    synthetic: false,
    csv: csvPath,
    asOf: '2026-09-01',
    flexEuOnly: false,
    flexFx: false,
    flexIndexOverReporting: false,
    cores: 1,
  });

  assert.equal(report.panel1.excluded_non_reportable_events, 2);
  assert.equal(report.panel1.excluded_event_over_reports, 1);
  assert.equal(report.panel1.upcoming_rca_discrepancies, 1);
  assert.equal(report.panel1.upcoming_rca_gb_not_required, 1);
  assert.ok(exceptionsCsv.includes('excluded_event_over_report'));
  assert.ok(exceptionsCsv.includes('upcoming_rca_non_gb_uk_nexus'));
  assert.ok(exceptionsCsv.includes('upcoming_rca_gb_not_required'));
  assert.ok(summaryMd.includes('`reviewed_by: null`'));
  assert.ok(summaryMd.includes('PS26/15 para 6.13 non-correction for pre-3 Aug 2026 periods is not modelled'));
  assert.ok(summaryMd.includes('Non-GB Upcoming RCA, but a UK connection'));
  assert.ok(summaryMd.includes('Upcoming RCA = GB on an out-of-scope instrument'));
});

test('Astra P2-1 & P2-18: strict CSV header/ISIN/none validation and tri-state enrichment holding', async t => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-p2-18-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));

  // Outcome aliases & canonical none constituent round-trip
  const aliased = validateAndNormalizeRow(
    makeRawRow({
      trade_id: 'T-ALIAS-1',
      reporting_outcome: 'no_report_found',
      constituent_venues: 'none',
    }),
  );
  assert.equal(aliased.reporting_outcome, 'not_submitted');
  const serialized = serializeBlotterCsv([aliased]);
  const lines = serialized.trim().split('\n');
  const idxConst = lines[0].split(',').indexOf('constituent_venues');
  assert.equal(lines[1].split(',')[idxConst], 'none');
  assert.throws(() => validateAndNormalizeRow(makeRawRow({ direct_venues: '' })), RangeError);

  const pendingAlias = validateAndNormalizeRow(makeRawRow({ reporting_outcome: 'pending' }));
  assert.equal(pendingAlias.reporting_outcome, 'pending_t1');

  // Invalid ISIN rejected
  assert.throws(() => validateAndNormalizeRow(makeRawRow({ instrument_isin: 'NOT_AN_ISIN' })), RangeError);
  assert.throws(() => validateAndNormalizeRow(makeRawRow({ underlying_isin: '12345' })), RangeError);

  // Duplicate and unrecognized CSV headers rejected
  const headerLine = lines[0];
  assert.throws(() => parseBlotterCsv(`${headerLine},trade_id\n${lines[1]},x\n`), /Duplicate CSV header/);
  assert.throws(() => parseBlotterCsv(`${headerLine},extra_col\n${lines[1]},x\n`), /Unrecognized CSV header/);

  // Missing required venue column (direct_venues) rejected
  const colIdx = lines[0].split(',').indexOf('direct_venues');
  const missingColCsv = `${lines[0]}\n${lines[1]}`
    .split('\n')
    .map(l => {
      const cells = l.split(',');
      cells.splice(colIdx, 1);
      return cells.join(',');
    })
    .join('\n');
  assert.throws(() => parseBlotterCsv(missingColCsv), /Missing required CSV columns/);

  // Tri-state enrichment_incomplete holding (P2-1): unknown direct_venues / emir / constituent excludes from kernel,
  // while ultimate_venues='unknown' stays informational and evaluates normally.
  const rows = [
    validateAndNormalizeRow(makeRawRow({ trade_id: 'T-UNK-DIR', direct_venues: 'unknown', reporting_outcome: 'accepted' }), 0),
    validateAndNormalizeRow(makeRawRow({ trade_id: 'T-UNK-EMIR', uk_emir_reported_same_txn: 'unknown', reporting_outcome: 'not_submitted' }), 1),
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-UNK-ULT',
        direct_venues: 'none',
        underlying_kind: 'single_chain',
        immediate_venues: 'eu',
        ultimate_venues: 'unknown',
        reporting_outcome: 'not_submitted',
        upcoming_rca: '',
      }),
      2,
    ),
  ];
  assert.equal(rows[0].enrichment_incomplete, true);
  assert.deepEqual(rows[0].enrichment_unknown_fields, ['direct_venues']);
  assert.equal(rows[1].enrichment_incomplete, true);
  assert.deepEqual(rows[1].enrichment_unknown_fields, ['uk_emir_reported_same_txn']);
  assert.equal(rows[2].enrichment_incomplete, false);

  const csvPath = join(tmp, 'unk.csv');
  writeFileSync(csvPath, serializeBlotterCsv(rows), 'utf8');
  const reparsed = parseBlotterCsv(readFileSync(csvPath, 'utf8'));
  assert.equal(reparsed[0].enrichment_incomplete, true);
  assert.equal(reparsed[1].enrichment_incomplete, true);

  const { report, exceptionsCsv, summaryMd } = await runBlotterScan({
    synthetic: false,
    csv: csvPath,
    asOf: '2026-09-01',
    cores: 1,
  });
  assert.equal(report.panel1.enrichment_incomplete, 2);
  assert.equal(report.panel1.under_reporting_blind_spots, 1);
  assert.ok(exceptionsCsv.includes('enrichment_incomplete'));
  assert.ok(exceptionsCsv.includes('unknown:direct_venues'));
  assert.ok(exceptionsCsv.includes('trade_date_flex_status'));
  assert.ok(summaryMd.includes('Held: missing reference data'));
  assert.ok(summaryMd.includes('Constant-facts rule replay'));
});

test('Astra P2-3, P2-5, P2-6, P2-12, P2-14, P2-15, P2-16 analytics accuracy', async t => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-p2-metrics-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));

  const rows = [
    // 1. Pre-window required & not_submitted (unrelieved_candidate_missed_reports = 1)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-UNREL-1',
        trade_timestamp_utc: '2026-07-06T12:00:00Z',
        reporting_outcome: 'not_submitted',
        direct_venues: 'eu',
        upcoming_rca: 'DE',
      }),
      0,
    ),
    // 2. In-window EU equity required under strict P1 & not_submitted (flex eligible on trade date -> NOT unrelieved)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-FLEXELIG-2',
        trade_timestamp_utc: '2026-09-01T12:00:00Z',
        reporting_outcome: 'not_submitted',
        direct_venues: 'eu',
        upcoming_rca: 'DE',
      }),
      1,
    ),
    // 3. EU option on UK share -> triggers eu_opt_uk_share_basis_shift AND direct_to_immediate_basis_shift
    // Plus Reading 13 basis-only change (still required under alt Reading 13? Actually relief under Reading 13=false -> status change!)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-EUOPT-UK-3',
        trade_timestamp_utc: '2026-09-01T12:00:00Z',
        asset_class: 'option',
        execution_mic: 'XEUR',
        direct_venues: 'eu',
        underlying_kind: 'single_chain',
        immediate_venues: 'uk',
        ultimate_venues: 'uk',
        upcoming_rca: 'DE',
        reporting_outcome: 'not_submitted',
      }),
      2,
    ),
    // 4. EU swap (not option!) on UK share -> increments direct_to_immediate_basis_shift ONLY, NOT eu_opt_uk_share_basis_shift
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-EUSWAP-UK-4',
        trade_timestamp_utc: '2026-09-01T12:00:00Z',
        asset_class: 'swap',
        execution_mic: 'XEUR',
        direct_venues: 'eu',
        underlying_kind: 'single_chain',
        immediate_venues: 'uk',
        ultimate_venues: 'uk',
        upcoming_rca: 'DE',
        reporting_outcome: 'accepted',
      }),
      3,
    ),
    // 5. OTC with EU direct_admission_requested + legacy ESMA 2017 TOTV -> Panel 3 dropping_out_mixed_other (not otc_on_eu) & esma_totv_retest_pending
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-ADMREQ-ESMA-5',
        trade_timestamp_utc: '2026-09-01T12:00:00Z',
        asset_class: 'swap',
        execution_mic: 'XXXX',
        direct_venues: 'none',
        direct_admission_requested_venues: 'eu',
        totv_match_venues: 'eu',
        totv_test_basis: 'esma_2017',
        upcoming_rca: '',
        reporting_outcome: 'accepted',
      }),
      4,
    ),
    // 6. MW65 inverse trap gated by basis === 'out_of_scope' && immediate_underlying_only_applied
    // (Off-venue CFD on US option -> UK share; out of scope pre-2028)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-MW65-INV-6',
        trade_timestamp_utc: '2026-09-01T12:00:00Z',
        asset_class: 'cfd',
        execution_mic: 'XXXX',
        direct_venues: 'none',
        underlying_kind: 'single_chain',
        immediate_venues: 'none',
        ultimate_venues: 'uk_overseas_mtf_otf',
        upcoming_rca: '',
        reporting_outcome: 'accepted',
      }),
      5,
    ),
    // 7. OTC derivative on UK-constituent index with non-GB upcoming_rca (tests collectFactualUkNexus across constituents)
    validateAndNormalizeRow(
      makeRawRow({
        trade_id: 'T-IDX-UK-NEXUS-7',
        trade_timestamp_utc: '2026-09-01T12:00:00Z',
        asset_class: 'future',
        direct_venues: 'none',
        underlying_kind: 'instrument_index',
        constituent_venues: 'uk',
        index_constituents_confirmed: 'true',
        immediate_venues: 'uk', // ignored when underlying_kind !== 'single_chain'
        upcoming_rca: 'DE',
        reporting_outcome: 'accepted',
      }),
      6,
    ),
  ];

  // Test collectFactualUkNexus directly for P2-14
  const staleImmRow = validateAndNormalizeRow(
    makeRawRow({
      trade_id: 'T-STALE-IMM',
      direct_venues: 'eu',
      underlying_kind: 'none',
      immediate_venues: 'uk',
    }),
  );
  assert.equal(collectFactualUkNexus(staleImmRow), false);
  assert.equal(collectFactualUkNexus(rows[6]), true);
  assert.equal(collectFactualUkNexus(rows[5], { uk_overseas_mtf_otf_pre_2028: true }), false); // ultimate_venues is not a limb!

  const csvPath = join(tmp, 'metrics.csv');
  writeFileSync(csvPath, serializeBlotterCsv(rows), 'utf8');

  const baseScan = await runBlotterScan({
    synthetic: false,
    csv: csvPath,
    asOf: '2026-09-01',
    cores: 1,
  });

  // T-UNREL-1 (pre-window) + T-EUOPT-UK-3 (unrelieved even in flex window) => 2 unrelieved of 3 blind spots
  assert.equal(baseScan.report.panel1.under_reporting_blind_spots, 3);
  assert.equal(baseScan.report.panel1.unrelieved_candidate_missed_reports, 2);
  assert.equal(baseScan.report.panel1.esma_totv_retest_pending, 1);
  assert.equal(baseScan.report.panel1.upcoming_rca_discrepancies, 3); // T-EUOPT-UK-3, T-EUSWAP-UK-4, T-IDX-UK-NEXUS-7
  // With Reading 7 false, uk_overseas_mtf_otf on ultimate_venues does NOT count as strict qualifying => mw65_inverse_traps = 0
  assert.equal(baseScan.report.panel1.mw65_inverse_traps, 0);

  // With Reading 7 true, T-MW65-INV-6 becomes mw65_inverse_traps = 1
  const r7Scan = await runBlotterScan({
    synthetic: false,
    csv: csvPath,
    asOf: '2026-09-01',
    readings: { uk_overseas_mtf_otf_pre_2028: true },
    cores: 1,
  });
  assert.equal(r7Scan.report.panel1.mw65_inverse_traps, 1);
  assert.match(r7Scan.summaryMd, /uk_overseas_mtf_otf_pre_2028=true/);

  // P2-6 strict eu_opt_uk_share_basis_shift vs direct_to_immediate_basis_shift
  assert.equal(baseScan.report.panel3.direct_to_immediate_basis_shift, 2);
  assert.equal(baseScan.report.panel3.eu_opt_uk_share_basis_shift, 1);

  // P2-5 dropping_out buckets sum strictly to dropping_out_total
  const p3 = baseScan.report.panel3;
  assert.equal(
    p3.dropping_out_fx +
      p3.dropping_out_gibraltar +
      p3.dropping_out_otc_on_eu +
      p3.dropping_out_eu_only +
      p3.dropping_out_mixed_other,
    p3.dropping_out_total,
  );
  assert.equal(p3.dropping_out_mixed_other, 1); // T-ADMREQ-ESMA-5

  // P2-16: status_changed + basis_only_changed == changed
  for (const r of baseScan.report.panel4) {
    assert.equal(r.status_changed_as_of + r.basis_only_changed_as_of, r.changed_as_of);
    assert.equal(r.status_changed_mar14 + r.basis_only_changed_mar14, r.changed_mar14);
  }
});

test('Astra P2-O4 & P2-S1: pruned Panel 4 matches unpruned evaluation identically and factCacheKey distinguishes all readings', () => {
  const rows = generateSyntheticBlotter(200, 2026);
  const pruned = buildEvaluationRequests(rows, { asOfDate: '2026-09-01', prunePanel4: true });
  const unpruned = buildEvaluationRequests(rows, { asOfDate: '2026-09-01', prunePanel4: false });

  assert.ok(pruned.uniqueFacts.size < unpruned.uniqueFacts.size, 'pruning should shrink unique fact vectors');

  const answersPruned = new Map();
  for (const [k, f] of pruned.uniqueFacts.entries()) answersPruned.set(k, runModel(f));
  const answersUnpruned = new Map();
  for (const [k, f] of unpruned.uniqueFacts.entries()) answersUnpruned.set(k, runModel(f));

  const r1 = analyzeEvaluatedRows(rows, pruned.rowSpecs, answersPruned, { asOfDate: '2026-09-01' });
  const r2 = analyzeEvaluatedRows(rows, unpruned.rowSpecs, answersUnpruned, { asOfDate: '2026-09-01' });
  assert.deepEqual(r1, r2);

  // Reading 7 label check (P2-8)
  const r7 = PANEL_4_READINGS.find(r => r.key === 'uk_overseas_mtf_otf_pre_2028');
  assert.ok(r7.label.includes('MTFs/OTFs operated by overseas firms from a UK establishment'));

  // factCacheKey varies on every single reading bit
  const baseFacts = rowToFacts(rows[0]);
  const baseKey = factCacheKey(baseFacts);
  for (const r of PANEL_4_READINGS) {
    const altFacts = { ...baseFacts, readings: { ...baseFacts.readings, [r.key]: !baseFacts.readings[r.key] } };
    assert.notEqual(factCacheKey(altFacts), baseKey);
  }
});

test('Astra P2-17 & P2-O7: CLI validation rejects conflicting/malformed args and applies --readings-json', t => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-cli-opts-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));

  assert.throws(() => parseArgs(['node', 'run.mjs', '--synthetic', '--csv', 'a.csv']), /not both/);
  assert.throws(() => parseArgs(['node', 'run.mjs', '--synthetic', '--size', '10abc']), /expected integer/);
  assert.throws(() => parseArgs(['node', 'run.mjs', '--synthetic', '--as-of', '2026-02-30']), /valid calendar date/);
  assert.throws(() => parseArgs(['node', 'run.mjs', '--synthetic', '--readings-json', '{"unknown_key":true}']), /unknown reading key/);

  const excludedOnlyCsv = join(tmp, 'excluded.csv');
  const row = validateAndNormalizeRow(makeRawRow({ trade_id: 'T-EXCL-ONLY', event_in_scope: 'false', reporting_outcome: 'not_submitted' }));
  writeFileSync(excludedOnlyCsv, serializeBlotterCsv([row]), 'utf8');

  // Even on all-excluded rows, invalid asOf must fail
  assert.throws(
    () => execFileSync('node', ['studies/mifir_blotter/run.mjs', '--csv', excludedOnlyCsv, '--as-of', '2026-02-30']),
    /valid calendar date/,
  );

  // Valid --readings-json succeeds via CLI
  const outMd = execFileSync(
    'node',
    [
      'studies/mifir_blotter/run.mjs',
      '--synthetic',
      '--size',
      '50',
      '--seed',
      '2026',
      '--readings-json',
      '{"uk_overseas_mtf_otf_pre_2028":true}',
    ],
    { encoding: 'utf8' },
  );
  assert.match(outMd, /uk_overseas_mtf_otf_pre_2028=true/);
  assert.match(outMd, /`uk_overseas_mtf_otf_pre_2028` \(true -> false\)/);
});

test('Astra P2-S2: createCsvRecordFeeder handles BOM, chunk-split CRLF, and chunk-split escaped quotes', () => {
  const rows = [
    validateAndNormalizeRow(makeRawRow({ trade_id: 'T-STREAM-1', tags: 'a;b' })),
    validateAndNormalizeRow(makeRawRow({ trade_id: 'T-STREAM-2', reporting_outcome: 'pending_t1', tags: 'x;y' })),
  ];
  const csvWithBom = `\ufeff${serializeBlotterCsv(rows).replaceAll('\n', '\r\n')}`;
  const parsed = [];
  const feeder = createCsvRecordFeeder({
    onRow(r) {
      parsed.push(r);
    },
  });
  // Feed in tiny 7-char chunks to force splits across BOM, CRLF, and cells
  for (let i = 0; i < csvWithBom.length; i += 7) {
    feeder.push(csvWithBom.slice(i, i + 7));
  }
  const meta = feeder.flush();
  assert.equal(meta.rowCount, 2);
  assert.deepEqual(parsed.map(r => r.trade_id), ['T-STREAM-1', 'T-STREAM-2']);
});

test('Astra P2-S2 & P2-O6: multi-chunk streaming runBlotterScan matches single-chunk results and writes all 6 exports', async () => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-stream-'));
  try {
    const outDir = join(tmp, 'out');
    const single = await runBlotterScan({
      synthetic: true,
      size: 60,
      seed: 2026,
      asOf: '2026-09-01',
      chunkSize: 1000,
      cores: 1,
    });
    const streamed = await runBlotterScan({
      synthetic: true,
      size: 60,
      seed: 2026,
      asOf: '2026-09-01',
      chunkSize: 13,
      maxFactCache: 15,
      cores: 1,
      outDir,
    });

    assert.equal(streamed.report.total_rows, 60);
    assert.deepEqual(streamed.report.panel1, single.report.panel1);
    assert.deepEqual(streamed.report.panel2, single.report.panel2);
    assert.deepEqual(streamed.report.panel3, single.report.panel3);
    assert.deepEqual(streamed.report.panel4, single.report.panel4);

    for (const file of [
      'summary.md',
      'exceptions.csv',
      'reading-differences.csv',
      'enrichment-holds.csv',
      'projection-retests.csv',
      'manifest.json',
    ]) {
      assert.equal(existsSync(join(outDir, file)), true, `missing ${file}`);
    }
    const manifest = JSON.parse(readFileSync(join(outDir, 'manifest.json'), 'utf8'));
    assert.equal(manifest.total_rows, 60);
    assert.equal(manifest.input_mode, 'synthetic');
    assert.deepEqual(manifest.panel1, streamed.report.panel1);

    // Also verify non-streaming CSV formatters produce valid headers
    assert.match(single.readingDifferencesCsv, /^trade_id,trade_date,entity_id,instrument_isin,reading_id,/);
    assert.match(single.enrichmentHoldsCsv, /^trade_id,trade_date,entity_id,firm_type,instrument_isin,/);
    assert.match(single.projectionRetestsCsv, /^trade_id,trade_date,entity_id,instrument_isin,evidence_reason,/);
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});

test('Astra P2-O2 & P2-O3: collectDecisionRecords and classifyProjectionEvidenceStatus capture decision artifacts', async () => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-decisions-'));
  try {
    const rows = [
      validateAndNormalizeRow(
        makeRawRow({
          trade_id: 'T-DEC-1',
          asset_class: 'swap',
          cfi_code: 'SRXXPX',
          direct_venues: 'none',
          execution_mic: 'XXXX',
          totv_match_venues: 'uk',
          totv_test_basis: 'esma_2017',
          underlying_kind: 'single_chain',
          immediate_venues: 'eu',
          ultimate_venues: 'eu',
        }),
      ),
      validateAndNormalizeRow(
        makeRawRow({
          trade_id: 'T-DEC-2',
          direct_venues: 'unknown',
        }),
      ),
    ];
    const csvPath = join(tmp, 'dec.csv');
    writeFileSync(csvPath, serializeBlotterCsv(rows), 'utf8');

    const { report, enrichmentHoldsCsv, projectionRetestsCsv } = await runBlotterScan({
      synthetic: false,
      csv: csvPath,
      asOf: '2026-09-01',
      collectDecisionRecords: true,
      cores: 1,
    });

    assert.equal(report.decision_records.length, 2);
    assert.equal(report.decision_records[0].projection_evidence_status, 'legacy_totv_retest_required');
    assert.equal(report.decision_records[1].enrichment_status, 'enrichment_incomplete');
    assert.equal(report.decision_records[1].projection_evidence_status, 'enrichment_incomplete');
    assert.equal(classifyProjectionEvidenceStatus(rows[0], null, null, { status: 'required' }), 'legacy_totv_retest_required');
    assert.match(enrichmentHoldsCsv, /T-DEC-2/);
    assert.match(projectionRetestsCsv, /T-DEC-1/);
    assert.match(formatReadingDifferencesCsv([]), /^trade_id,/);
    assert.match(formatEnrichmentHoldsCsv([]), /^trade_id,/);
    assert.match(formatProjectionRetestsCsv([]), /^trade_id,/);
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});

test('CSV export neutralizes formula triggers and summary.md escapes Markdown table breakout payloads', async t => {
  const tmp = mkdtempSync(join(tmpdir(), 'mifir-sec-test-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));

  assert.equal(escapeCsvCell('=1+1'), "'=1+1");
  assert.equal(escapeCsvCell('\t=1'), "'\t=1");
  assert.equal(escapeCsvCell('-2+3'), "'-2+3");
  const escapedMd = escapeMdCell('GB00MDINJ01 | col2\n\n### Injected\n![x](https://evil.example/px.png)');
  assert.ok(!escapedMd.includes('\n'), 'escapeMdCell must flatten newlines');
  assert.ok(escapedMd.includes('\\|'), 'escapeMdCell must escape pipes');
  assert.ok(escapedMd.includes('\\!\\['), 'escapeMdCell must escape image syntax');

  const row = validateAndNormalizeRow(
    makeRawRow({
      trade_id: 'T-SEC-1',
      entity_id: "=cmd|'/C calc'!A0",
      instrument_isin: '',
      package_id: '@SUM(1+1)',
      asset_class: 'option',
      direct_venues: 'eu',
      underlying_kind: 'single_chain',
      immediate_venues: 'uk',
      ultimate_venues: 'uk',
      reporting_outcome: 'not_submitted',
    }),
    0,
  );

  const csvPath = join(tmp, 'in.csv');
  const exportPath = join(tmp, 'export.csv');
  const outDir = join(tmp, 'out');
  writeFileSync(csvPath, serializeBlotterCsv([row]), 'utf8');

  const { report } = await runBlotterScan({
    synthetic: false,
    csv: csvPath,
    asOf: '2026-09-01',
    flexEuOnly: false,
    flexFx: false,
    flexIndexOverReporting: false,
    cores: 1,
    outDir,
    exportCsv: exportPath,
  });

  const exceptionsCsvFile = readFileSync(join(outDir, 'exceptions.csv'), 'utf8');
  const exportedCsv = readFileSync(exportPath, 'utf8');
  for (const csv of [exceptionsCsvFile, exportedCsv]) {
    assert.ok(csv.includes('T-SEC-1'));
    assert.ok(csv.includes("'=cmd|'/C calc'!A0"), 'entity_id formula trigger must be neutralized');
  }
  assert.ok(exportedCsv.includes("'@SUM(1+1)"), 'package_id formula trigger must be neutralized');

  // Also test formatSummaryMd directly against unvalidated sample_isins
  report.panel4[0].sample_isins = ['GB00MDINJ01 | col2\n\n### Injected\n![x](https://evil.example/px.png)'];
  const summaryMd = formatSummaryMd(report);
  assert.ok(!summaryMd.includes('\n### Injected'), 'Markdown heading breakout must be neutralized');
  assert.ok(!summaryMd.includes('![x]('), 'Markdown image tag must be escaped');
});
