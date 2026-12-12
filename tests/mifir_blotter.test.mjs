import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';

import {
  CSV_COLUMNS,
  PANEL_4_READINGS,
  generateSyntheticBlotter,
  parseBlotterCsv,
  parseConstituents,
  rowToFacts,
  serializeBlotterCsv,
  validateAndNormalizeRow,
} from '../studies/mifir_blotter/blotter.mjs';
import { runBlotterScan } from '../studies/mifir_blotter/run.mjs';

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
    constituent_venues: '',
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
  assert.ok(summaryMd.includes('FIRDS Upcoming RCA != GB with UK nexus'));
  assert.ok(summaryMd.includes('upcoming_rca_gb_not_required'));
});
