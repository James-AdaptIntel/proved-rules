/**
 * Offline 4-panel MiFIR transaction-reporting blotter analyzer and synthetic generator.
 * Evaluates trades via the compiled Bend/JS model without reading external network sources.
 */

import {
  DEFAULT_FLEXIBILITY,
  DEFAULT_READINGS,
} from '../../rules/uk_transaction_reporting_scope/run_model.mjs';

export const MAR14_COMMENCEMENT_DATE = '2028-04-03';
export const DEFAULT_AS_OF_DATE = '2026-09-01';
export const FLEX_WINDOW_START = '2026-08-03';
export const FLEX_WINDOW_END = '2028-04-02';
const MIN_TIMESTAMP_UTC_MS = Date.parse('2020-12-31T23:00:00Z');
const MIN_TRADE_DATE = '2021-01-01';
const MAX_TRADE_DATE = '2199-12-31';

export const CSV_COLUMNS = Object.freeze([
  'trade_id',
  'trade_timestamp_utc',
  'entity_id',
  'firm_type',
  'event_in_scope',
  'package_id',
  'instrument_isin',
  'underlying_isin',
  'cfi_code',
  'execution_mic',
  'upcoming_rca',
  'firds_snapshot_date',
  'reporting_outcome',
  'uk_emir_reported_same_txn',
  'asset_class',
  'is_fx_derivative',
  'is_crypto_derivative',
  'is_article_89_fractional_right',
  'direct_venues',
  'direct_admission_requested_venues',
  'totv_match_venues',
  'totv_test_basis',
  'underlying_kind',
  'immediate_venues',
  'ultimate_venues',
  'constituent_venues',
  'index_constituents_confirmed',
  'fractional_ref_venues',
  'fractional_ref_admission_requested_venues',
  'instrument_firds_absent_t7',
  'underlying_or_ref_absent_t7',
]);

export const PANEL_4_READINGS = Object.freeze([
  { id: 'Reading 3', key: 'gibraltar_in_2026_flexibility', baseline: false, alt: true, label: 'Gibraltar included in 2026 EU-only flexibility' },
  { id: 'Reading 5', key: 'apply_firds_t7_safe_harbour', baseline: true, alt: false, label: 'FIRDS T+7 safe harbour applied in MAR 14' },
  { id: 'Reading 6', key: 'mar14_admission_requested_optional', baseline: true, alt: false, label: 'MAR 14 admission-requested FIRDS absence voluntary' },
  { id: 'Reading 7', key: 'uk_overseas_mtf_otf_pre_2028', baseline: false, alt: true, label: 'MTFs/OTFs operated by overseas firms from a UK establishment treated as UK venue pre-2028' },
  { id: 'Reading 9', key: 'pre_2028_fractional_in_scope', baseline: false, alt: true, label: 'Art. 89 fractional rights in scope pre-2028' },
  { id: 'Reading 10', key: 'mar14_confirmed_zero_index_optional', baseline: false, alt: true, label: 'Confirmed-zero MAR 14 index treated as voluntary optional' },
  { id: 'Reading 11', key: 'fx_relief_requires_same_txn_emir', baseline: true, alt: false, label: 'FX flexibility requires same-transaction UK EMIR report' },
  { id: 'Reading 12', key: 'eu_relief_covers_otc_underlyings', baseline: false, alt: true, label: 'EU-only flexibility covers OTC derivatives' },
  { id: 'Reading 13', key: 'eu_relief_blocked_by_other_uk_limb', baseline: true, alt: false, label: 'Other UK limb blocks EU-only flexibility' },
]);

const VALID_FIRM_TYPES = new Set(['uk_mifid_emir', 'uk_branch_non_emir']);
const VALID_OUTCOMES = new Set(['accepted', 'rejected', 'not_submitted', 'pending_t1']);
const OUTCOME_ALIASES = Object.freeze({
  no_report_found: 'not_submitted',
  pending: 'pending_t1',
});
const CORE_VENUE_COLUMNS = Object.freeze([
  'direct_venues',
  'immediate_venues',
  'ultimate_venues',
  'totv_match_venues',
  'constituent_venues',
]);
const REQUIRED_CSV_COLUMNS = Object.freeze([
  'trade_id',
  'trade_timestamp_utc',
  'entity_id',
  'firm_type',
  'event_in_scope',
  'reporting_outcome',
  'uk_emir_reported_same_txn',
  'is_fx_derivative',
  'is_crypto_derivative',
  'underlying_kind',
  ...CORE_VENUE_COLUMNS,
]);
const ISIN_RE = /^[A-Z]{2}[A-Z0-9]{9}[0-9]$/;
const VALID_ASSET_CLASSES = new Set([
  'equity', 'bond', 'adr_gdr', 'convertible', 'cfd', 'option', 'future',
  'swap', 'fx_deriv', 'crypto_deriv', 'fractional', 'rate_benchmark', 'other',
]);
const VALID_TOTV_BASIS = new Set(['esma_2017', 'mar_14_5_4g', 'none']);
const VALID_UNDERLYING_KINDS = new Set(['none', 'single_chain', 'instrument_index', 'basket']);
const VENUE_TOKENS = new Set(['uk', 'uk_overseas_mtf_otf', 'gibraltar', 'eu', 'none']);
const READING_KEYS_BY_ORDER = Object.freeze([
  'gibraltar_in_2026_flexibility',
  'apply_firds_t7_safe_harbour',
  'mar14_admission_requested_optional',
  'uk_overseas_mtf_otf_pre_2028',
  'pre_2028_fractional_in_scope',
  'mar14_confirmed_zero_index_optional',
  'fx_relief_requires_same_txn_emir',
  'eu_relief_covers_otc_underlyings',
  'eu_relief_blocked_by_other_uk_limb',
]);
const MAR14_ONLY_READINGS = new Set([
  'apply_firds_t7_safe_harbour',
  'mar14_admission_requested_optional',
  'mar14_confirmed_zero_index_optional',
]);
const PRE2028_ONLY_READINGS = new Set([
  'gibraltar_in_2026_flexibility',
  'uk_overseas_mtf_otf_pre_2028',
  'pre_2028_fractional_in_scope',
  'fx_relief_requires_same_txn_emir',
  'eu_relief_covers_otc_underlyings',
  'eu_relief_blocked_by_other_uk_limb',
]);

export function emptyVenues() {
  return {
    uk_trading_venue: false,
    uk_overseas_mtf_otf: false,
    gibraltar_trading_venue: false,
    eu_trading_venue: false,
  };
}

function hasAnyVenue(v) {
  return Boolean(
    v && (v.uk_trading_venue || v.uk_overseas_mtf_otf || v.gibraltar_trading_venue || v.eu_trading_venue),
  );
}

function venuesMask(v) {
  return (
    (v.uk_trading_venue ? 1 : 0) |
    (v.uk_overseas_mtf_otf ? 2 : 0) |
    (v.gibraltar_trading_venue ? 4 : 0) |
    (v.eu_trading_venue ? 8 : 0)
  );
}

export function formatVenues(v) {
  if (!v) return 'none';
  const parts = [];
  if (v.uk_trading_venue) parts.push('uk');
  if (v.uk_overseas_mtf_otf) parts.push('uk_overseas_mtf_otf');
  if (v.gibraltar_trading_venue) parts.push('gibraltar');
  if (v.eu_trading_venue) parts.push('eu');
  return parts.length > 0 ? parts.join(';') : 'none';
}

function parseTriVenueSet(raw, fieldName) {
  const s = (raw ?? '').trim().toLowerCase();
  if (s === 'unknown') return { venues: emptyVenues(), unknown: true };
  if (!s || s === 'none') return { venues: emptyVenues(), unknown: false };
  const tokens = s.split(';').map(t => t.trim()).filter(Boolean);
  if (tokens.includes('unknown')) {
    throw new RangeError(`${fieldName}: "unknown" cannot be combined with venue tokens ("${raw}")`);
  }
  return { venues: parseVenueSet(raw, fieldName), unknown: false };
}

export function parseVenueSet(raw, fieldName) {
  const s = (raw ?? '').trim().toLowerCase();
  if (!s || s === 'none') return emptyVenues();
  const out = emptyVenues();
  for (const token of s.split(';').map(t => t.trim()).filter(Boolean)) {
    if (!VENUE_TOKENS.has(token)) {
      throw new RangeError(`${fieldName}: invalid venue token "${token}"`);
    }
    if (token === 'uk') out.uk_trading_venue = true;
    else if (token === 'uk_overseas_mtf_otf') out.uk_overseas_mtf_otf = true;
    else if (token === 'gibraltar') out.gibraltar_trading_venue = true;
    else if (token === 'eu') out.eu_trading_venue = true;
  }
  return out;
}

function parseBoolString(raw, fieldName, { defaultVal = null } = {}) {
  const s = (raw ?? '').trim().toLowerCase();
  if (!s && defaultVal !== null) return defaultVal;
  if (s === 'true') return true;
  if (s === 'false') return false;
  throw new RangeError(`${fieldName}: expected true/false, got "${raw}"`);
}

function parseTriBoolString(raw, fieldName) {
  const s = (raw ?? '').trim().toLowerCase();
  if (s === 'true') return { value: true, unknown: false };
  if (s === 'false') return { value: false, unknown: false };
  if (s === 'unknown') return { value: false, unknown: true };
  throw new RangeError(`${fieldName}: expected true/false/unknown, got "${raw}"`);
}

function parseFirdsFlag(raw, fieldName) {
  const s = (raw ?? '').trim().toLowerCase();
  if (!s || s === 'false') return { absent: false, pending: false };
  if (s === 'true') return { absent: true, pending: false };
  if (s === 'unknown') return { absent: false, pending: true };
  throw new RangeError(`${fieldName}: expected true/false/unknown, got "${raw}"`);
}

function extractTradeDate(isoUtc) {
  const s = (isoUtc ?? '').trim();
  if (!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z$/.test(s)) {
    throw new RangeError(`trade_timestamp_utc must be ISO-8601 UTC YYYY-MM-DDTHH:MM:SSZ, got "${isoUtc}"`);
  }
  const ms = Date.parse(s);
  if (!Number.isFinite(ms)) {
    throw new RangeError(`trade_timestamp_utc invalid timestamp: "${isoUtc}"`);
  }
  if (ms < MIN_TIMESTAMP_UTC_MS) {
    throw new RangeError(`trade_timestamp_utc rejected before 2020-12-31T23:00:00Z: "${isoUtc}"`);
  }
  const tradeDate = new Date(ms).toISOString().slice(0, 10);
  if (tradeDate !== s.slice(0, 10)) {
    throw new RangeError(`trade_timestamp_utc invalid calendar date: "${isoUtc}"`);
  }
  if (tradeDate < MIN_TRADE_DATE || tradeDate > MAX_TRADE_DATE) {
    throw new RangeError(`Extracted UTC trade_date ${tradeDate} outside ${MIN_TRADE_DATE}..${MAX_TRADE_DATE}`);
  }
  return tradeDate;
}

function parseTriConstituents(raw, fieldName) {
  const s = (raw ?? '').trim().toLowerCase();
  if (s === 'unknown') return { list: [], unknown: true };
  const segs = s.split('|').map(t => t.trim());
  if (segs.includes('unknown')) {
    throw new RangeError(`${fieldName}: "unknown" cannot be combined with constituent segments ("${raw}")`);
  }
  return { list: parseConstituents(raw, fieldName), unknown: false };
}

export function parseConstituents(raw, fieldName) {
  const s = (raw ?? '').trim();
  if (!s || s.toLowerCase() === 'none') return [];
  const deduped = [];
  const seen = new Set();
  for (const seg of s.split('|')) {
    if (!seg.trim()) {
      throw new RangeError(`${fieldName}: empty pipe segment in "${raw}"`);
    }
    const v = parseVenueSet(seg, fieldName);
    const mask = venuesMask(v);
    if (!seen.has(mask)) {
      seen.add(mask);
      deduped.push(v);
    }
  }
  return deduped;
}

function formatConstituents(list) {
  if (!list || list.length === 0) return 'none';
  return list.map(formatVenues).join('|');
}

function validateCsvHeader(rawHeader) {
  const header = rawHeader.map(h => h.trim());
  const seenHeaders = new Set();
  const duplicateHeaders = [];
  const unknownHeaders = [];
  const allowedHeaders = new Set(CSV_COLUMNS);
  for (const h of header) {
    if (seenHeaders.has(h)) duplicateHeaders.push(h);
    seenHeaders.add(h);
    if (!allowedHeaders.has(h)) unknownHeaders.push(h);
  }
  if (duplicateHeaders.length > 0) {
    throw new RangeError(`Duplicate CSV header column(s): ${duplicateHeaders.join(', ')}`);
  }
  if (unknownHeaders.length > 0) {
    throw new RangeError(`Unrecognized CSV header column(s): ${unknownHeaders.join(', ')}`);
  }
  const missingCols = REQUIRED_CSV_COLUMNS.filter(col => !seenHeaders.has(col));
  if (missingCols.length > 0) {
    throw new RangeError(`Missing required CSV columns: ${missingCols.join(', ')}`);
  }
  return header;
}

export function createCsvRecordFeeder({ onHeader = null, onRow = null } = {}) {
  let started = false;
  let row = [];
  let cell = '';
  let inQuotes = false;
  let pendingQuote = false;
  let pendingCr = false;
  let header = null;
  let rowIndex = 0;

  function emitRow(cells) {
    if (!header) {
      header = validateCsvHeader(cells);
      if (onHeader) onHeader(header);
      return;
    }
    rowIndex++;
    if (cells.length !== header.length) {
      throw new RangeError(`CSV row ${rowIndex} has ${cells.length} columns; expected ${header.length}`);
    }
    const obj = {};
    for (let c = 0; c < header.length; c++) {
      obj[header[c]] = cells[c];
    }
    const normalized = validateAndNormalizeRow(obj, rowIndex);
    if (onRow) onRow(normalized, rowIndex);
  }

  function finishRow() {
    row.push(cell);
    if (row.some(x => x !== '')) emitRow(row);
    row = [];
    cell = '';
  }

  return {
    push(chunk) {
      if (!chunk || chunk.length === 0) return;
      let src = chunk;
      if (!started) {
        started = true;
        if (src.charCodeAt(0) === 0xfeff) src = src.slice(1);
      }
      for (let i = 0; i < src.length; i++) {
        const ch = src[i];
        if (pendingCr) {
          pendingCr = false;
          if (ch === '\n') continue;
        }
        if (pendingQuote) {
          pendingQuote = false;
          if (ch === '"') {
            cell += '"';
            continue;
          }
          inQuotes = false;
        }
        if (inQuotes) {
          if (ch === '"') {
            pendingQuote = true;
          } else {
            cell += ch;
          }
        } else if (ch === '"') {
          inQuotes = true;
        } else if (ch === ',') {
          row.push(cell);
          cell = '';
        } else if (ch === '\r') {
          pendingCr = true;
          finishRow();
        } else if (ch === '\n') {
          finishRow();
        } else {
          cell += ch;
        }
      }
    },
    flush() {
      if (pendingQuote) {
        pendingQuote = false;
        inQuotes = false;
      }
      if (inQuotes) throw new RangeError('Unterminated quoted string in CSV');
      finishRow();
      if (!header) throw new RangeError('Empty CSV blotter');
      return { header, rowCount: rowIndex };
    },
  };
}

export function escapeCsvCell(value) {
  const s = value === null || value === undefined ? '' : String(value);
  return /^[\t\r ]*[=+\-@]|^[\t\r]/.test(s)
    ? (() => {
        const safe = `'${s}`;
        return /[",\r\n]/.test(safe) ? `"${safe.replaceAll('"', '""')}"` : safe;
      })()
    : (/[",\r\n]/.test(s) ? `"${s.replaceAll('"', '""')}"` : s);
}

export function validateAndNormalizeRow(rawObj, rowIndex = 0) {
  const prefix = `row[${rowIndex}]`;
  const reqStr = key => {
    const val = (rawObj[key] ?? '').trim();
    if (!val) throw new RangeError(`${prefix}.${key} is required`);
    return val;
  };

  const trade_id = reqStr('trade_id');
  if (!/^[\w.:/-]{1,64}$/.test(trade_id)) {
    throw new RangeError(`${prefix}.trade_id invalid format: "${trade_id}"`);
  }
  const trade_timestamp_utc = reqStr('trade_timestamp_utc');
  const trade_date = extractTradeDate(trade_timestamp_utc);
  const entity_id = reqStr('entity_id');
  const firm_type = reqStr('firm_type').toLowerCase();
  if (!VALID_FIRM_TYPES.has(firm_type)) {
    throw new RangeError(`${prefix}.firm_type invalid: "${firm_type}"`);
  }

  const event_in_scope = parseBoolString(rawObj.event_in_scope, `${prefix}.event_in_scope`);
  const rawOutcome = reqStr('reporting_outcome').toLowerCase();
  const reporting_outcome = OUTCOME_ALIASES[rawOutcome] ?? rawOutcome;
  if (!VALID_OUTCOMES.has(reporting_outcome)) {
    throw new RangeError(`${prefix}.reporting_outcome invalid: "${rawOutcome}"`);
  }

  const ukEmirTri = parseTriBoolString(
    rawObj.uk_emir_reported_same_txn,
    `${prefix}.uk_emir_reported_same_txn`,
  );
  const uk_emir_reported_same_txn = ukEmirTri.value;

  const instrument_isin = (rawObj.instrument_isin ?? '').trim().toUpperCase();
  if (instrument_isin && !ISIN_RE.test(instrument_isin)) {
    throw new RangeError(`${prefix}.instrument_isin invalid ISIN: "${rawObj.instrument_isin}"`);
  }
  const rawUnderlyingIsin = (rawObj.underlying_isin ?? '').trim();
  const underlying_isin =
    rawUnderlyingIsin && rawUnderlyingIsin.toLowerCase() !== 'none'
      ? rawUnderlyingIsin.toUpperCase()
      : rawUnderlyingIsin.toLowerCase() === 'none'
        ? 'none'
        : '';
  if (underlying_isin && underlying_isin !== 'none' && !ISIN_RE.test(underlying_isin)) {
    throw new RangeError(`${prefix}.underlying_isin invalid ISIN: "${rawObj.underlying_isin}"`);
  }

  const rawAsset = (rawObj.asset_class ?? '').trim().toLowerCase();
  const asset_class = rawAsset || 'other';
  if (!VALID_ASSET_CLASSES.has(asset_class)) {
    throw new RangeError(`${prefix}.asset_class invalid: "${asset_class}"`);
  }

  const is_fx_derivative = parseBoolString(rawObj.is_fx_derivative, `${prefix}.is_fx_derivative`);
  const is_crypto_derivative = parseBoolString(rawObj.is_crypto_derivative, `${prefix}.is_crypto_derivative`);
  const is_article_89_fractional_right = parseBoolString(
    rawObj.is_article_89_fractional_right,
    `${prefix}.is_article_89_fractional_right`,
    { defaultVal: false },
  );

  let underlying_kind = reqStr('underlying_kind').toLowerCase();
  if (!VALID_UNDERLYING_KINDS.has(underlying_kind)) {
    throw new RangeError(`${prefix}.underlying_kind invalid: "${underlying_kind}"`);
  }
  if ((asset_class === 'adr_gdr' || asset_class === 'convertible') && underlying_kind === 'none') {
    throw new RangeError(`${prefix}: asset_class=${asset_class} cannot have underlying_kind=none`);
  }
  if (asset_class === 'rate_benchmark') {
    underlying_kind = 'none';
  }

  const totv_test_basis = ((rawObj.totv_test_basis ?? '').trim().toLowerCase()) || 'none';
  if (!VALID_TOTV_BASIS.has(totv_test_basis)) {
    throw new RangeError(`${prefix}.totv_test_basis invalid: "${totv_test_basis}"`);
  }

  for (const col of CORE_VENUE_COLUMNS) {
    const val = (rawObj[col] ?? '').trim();
    if (!val) {
      throw new RangeError(`${prefix}.${col} cannot be blank (use "none", venue tokens, or "unknown")`);
    }
  }

  const directTri = parseTriVenueSet(rawObj.direct_venues ?? '', `${prefix}.direct_venues`);
  const directReqTri = parseTriVenueSet(
    rawObj.direct_admission_requested_venues ?? '',
    `${prefix}.direct_admission_requested_venues`,
  );
  const totvTri = parseTriVenueSet(rawObj.totv_match_venues ?? '', `${prefix}.totv_match_venues`);

  const immediateTri = parseTriVenueSet(rawObj.immediate_venues ?? '', `${prefix}.immediate_venues`);
  const ultRaw = (rawObj.ultimate_venues ?? '').trim().toLowerCase();
  const ultimate_unknown = !ultRaw || ultRaw === 'unknown';
  const ultimate_venues = ultimate_unknown
    ? emptyVenues()
    : parseVenueSet(ultRaw, `${prefix}.ultimate_venues`);

  const constituentTri = parseTriConstituents(rawObj.constituent_venues ?? '', `${prefix}.constituent_venues`);
  const idxConfirmedTri =
    underlying_kind === 'instrument_index'
      ? parseTriBoolString(rawObj.index_constituents_confirmed, `${prefix}.index_constituents_confirmed`)
      : { value: false, unknown: false };

  const fracRefTri = parseTriVenueSet(
    rawObj.fractional_ref_venues ?? '',
    `${prefix}.fractional_ref_venues`,
  );
  const fracRefReqTri = parseTriVenueSet(
    rawObj.fractional_ref_admission_requested_venues ?? '',
    `${prefix}.fractional_ref_admission_requested_venues`,
  );

  const enrichment_unknown_fields = [];
  if (ukEmirTri.unknown) enrichment_unknown_fields.push('uk_emir_reported_same_txn');
  if (directTri.unknown) enrichment_unknown_fields.push('direct_venues');
  if (directReqTri.unknown) enrichment_unknown_fields.push('direct_admission_requested_venues');
  if (totvTri.unknown) enrichment_unknown_fields.push('totv_match_venues');
  if (immediateTri.unknown) enrichment_unknown_fields.push('immediate_venues');
  if (constituentTri.unknown) enrichment_unknown_fields.push('constituent_venues');
  if (idxConfirmedTri.unknown) enrichment_unknown_fields.push('index_constituents_confirmed');
  if (fracRefTri.unknown) enrichment_unknown_fields.push('fractional_ref_venues');
  if (fracRefReqTri.unknown) enrichment_unknown_fields.push('fractional_ref_admission_requested_venues');

  const instFirds = parseFirdsFlag(rawObj.instrument_firds_absent_t7, `${prefix}.instrument_firds_absent_t7`);
  const refFirds = parseFirdsFlag(rawObj.underlying_or_ref_absent_t7, `${prefix}.underlying_or_ref_absent_t7`);
  const tags = [];
  if (instFirds.pending || refFirds.pending) tags.push('firds_t7_pending');

  return {
    trade_id,
    trade_timestamp_utc,
    trade_date,
    entity_id,
    firm_type,
    subject_to_uk_emir: firm_type === 'uk_mifid_emir',
    event_in_scope,
    package_id: (rawObj.package_id ?? '').trim(),
    instrument_isin,
    underlying_isin,
    cfi_code: (rawObj.cfi_code ?? '').trim(),
    execution_mic: (rawObj.execution_mic ?? '').trim(),
    upcoming_rca: (rawObj.upcoming_rca ?? '').trim().toUpperCase(),
    firds_snapshot_date: (rawObj.firds_snapshot_date ?? '').trim(),
    reporting_outcome,
    uk_emir_reported_same_txn,
    uk_emir_unknown: ukEmirTri.unknown,
    asset_class,
    is_fx_derivative,
    is_crypto_derivative,
    is_article_89_fractional_right,
    direct_venues: directTri.venues,
    direct_venues_unknown: directTri.unknown,
    direct_admission_requested_venues: directReqTri.venues,
    direct_admission_requested_unknown: directReqTri.unknown,
    totv_match_venues: totvTri.venues,
    totv_match_unknown: totvTri.unknown,
    totv_test_basis,
    underlying_kind,
    immediate_venues: immediateTri.venues,
    immediate_venues_unknown: immediateTri.unknown,
    ultimate_unknown,
    ultimate_venues,
    constituent_venues: constituentTri.list,
    constituent_venues_unknown: constituentTri.unknown,
    index_constituents_confirmed: idxConfirmedTri.value,
    index_constituents_confirmed_unknown: idxConfirmedTri.unknown,
    fractional_ref_venues: fracRefTri.venues,
    fractional_ref_venues_unknown: fracRefTri.unknown,
    fractional_ref_admission_requested_venues: fracRefReqTri.venues,
    fractional_ref_admission_requested_unknown: fracRefReqTri.unknown,
    enrichment_unknown_fields,
    enrichment_incomplete: enrichment_unknown_fields.length > 0,
    instrument_firds_absent_t7: instFirds.absent,
    underlying_or_ref_absent_t7: refFirds.absent,
    instrument_firds_raw: instFirds.pending ? 'unknown' : String(instFirds.absent),
    underlying_firds_raw: refFirds.pending ? 'unknown' : String(refFirds.absent),
    tags,
  };
}

export function parseBlotterCsv(csvText) {
  const out = [];
  const feeder = createCsvRecordFeeder({
    onRow(normalized) {
      out.push(normalized);
    },
  });
  feeder.push(csvText);
  feeder.flush();
  return out;
}

export function serializeBlotterCsv(rows) {
  const lines = [CSV_COLUMNS.join(',')];
  for (const r of rows) {
    const record = {
      trade_id: r.trade_id,
      trade_timestamp_utc: r.trade_timestamp_utc,
      entity_id: r.entity_id,
      firm_type: r.firm_type,
      event_in_scope: r.event_in_scope,
      package_id: r.package_id ?? '',
      instrument_isin: r.instrument_isin ?? '',
      underlying_isin: r.underlying_isin ?? '',
      cfi_code: r.cfi_code ?? '',
      execution_mic: r.execution_mic ?? '',
      upcoming_rca: r.upcoming_rca ?? '',
      firds_snapshot_date: r.firds_snapshot_date ?? '',
      reporting_outcome: r.reporting_outcome,
      uk_emir_reported_same_txn: r.uk_emir_unknown ? 'unknown' : r.uk_emir_reported_same_txn,
      asset_class: r.asset_class ?? 'other',
      is_fx_derivative: r.is_fx_derivative,
      is_crypto_derivative: r.is_crypto_derivative,
      is_article_89_fractional_right: r.is_article_89_fractional_right,
      direct_venues: r.direct_venues_unknown ? 'unknown' : formatVenues(r.direct_venues),
      direct_admission_requested_venues: r.direct_admission_requested_unknown ? 'unknown' : formatVenues(r.direct_admission_requested_venues),
      totv_match_venues: r.totv_match_unknown ? 'unknown' : formatVenues(r.totv_match_venues),
      totv_test_basis: r.totv_test_basis ?? 'none',
      underlying_kind: r.underlying_kind,
      immediate_venues: r.immediate_venues_unknown ? 'unknown' : formatVenues(r.immediate_venues),
      ultimate_venues: r.ultimate_unknown ? 'unknown' : formatVenues(r.ultimate_venues),
      constituent_venues: r.constituent_venues_unknown ? 'unknown' : formatConstituents(r.constituent_venues),
      index_constituents_confirmed:
        r.underlying_kind === 'instrument_index'
          ? r.index_constituents_confirmed_unknown
            ? 'unknown'
            : String(r.index_constituents_confirmed)
          : '',
      fractional_ref_venues: r.fractional_ref_venues_unknown ? 'unknown' : formatVenues(r.fractional_ref_venues),
      fractional_ref_admission_requested_venues: r.fractional_ref_admission_requested_unknown
        ? 'unknown'
        : formatVenues(r.fractional_ref_admission_requested_venues),
      instrument_firds_absent_t7: r.instrument_firds_raw ?? String(r.instrument_firds_absent_t7),
      underlying_or_ref_absent_t7: r.underlying_firds_raw ?? String(r.underlying_or_ref_absent_t7),
    };
    lines.push(CSV_COLUMNS.map(col => escapeCsvCell(record[col])).join(','));
  }
  return `${lines.join('\n')}\n`;
}

export function rowToFacts(row, { tradeDate = null, flexibility = null, readings = null } = {}) {
  let underlying;
  if (row.underlying_kind === 'none') {
    underlying = { kind: 'none' };
  } else if (row.underlying_kind === 'single_chain') {
    underlying = {
      kind: 'single_chain',
      immediate: row.immediate_venues,
      deeper: row.ultimate_unknown ? [] : [row.ultimate_venues],
    };
  } else if (row.underlying_kind === 'instrument_index') {
    underlying = {
      kind: 'instrument_index',
      constituents: row.constituent_venues,
      constituents_confirmed: row.index_constituents_confirmed,
    };
  } else {
    underlying = {
      kind: 'basket',
      constituents: row.constituent_venues,
    };
  }

  return {
    trade_date: tradeDate ?? row.trade_date,
    flexibility: { ...DEFAULT_FLEXIBILITY, ...(flexibility ?? {}) },
    readings: { ...DEFAULT_READINGS, ...(readings ?? {}) },
    subject_to_uk_emir: row.subject_to_uk_emir,
    uk_emir_reported_same_txn: row.uk_emir_reported_same_txn,
    direct: {
      traded_or_admitted: row.direct_venues,
      admission_requested: row.direct_admission_requested_venues,
      totv_match: row.totv_match_venues,
    },
    underlying,
    instrument_flags: {
      is_fx_derivative: row.is_fx_derivative,
      is_crypto_derivative: row.is_crypto_derivative,
      is_article_89_fractional_right: row.is_article_89_fractional_right,
      fractional_ref_venues: row.fractional_ref_venues,
      fractional_ref_admission_requested: row.fractional_ref_admission_requested_venues,
    },
    firds: {
      instrument_absent_t7: row.instrument_firds_absent_t7,
      underlying_or_ref_absent_t7: row.underlying_or_ref_absent_t7,
    },
  };
}

// Deterministic 32-bit PRNG (mulberry32) matching repo study convention.
function makeRng(seed) {
  let state = seed >>> 0;
  return () => {
    state = (state + 0x6d2b79f5) >>> 0;
    let t = Math.imul(state ^ (state >>> 15), 1 | state);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function makeSyntheticRawRow(i, rng) {
  const trade_id = `TRD-${String(i + 1).padStart(6, '0')}`;
  const isin = `GB00SYN${String(10000 + (i % 90000)).padStart(5, '0')}`;
  const uIsin = `US00SYN${String(10000 + ((i * 7) % 90000)).padStart(5, '0')}`;
  const datePool = [
    '2025-11-14T10:15:00Z',
    '2026-07-06T14:22:10Z',
    '2026-08-03T09:05:00Z',
    '2026-09-15T11:30:00Z',
    '2027-02-19T16:40:00Z',
    '2028-03-31T15:55:00Z',
  ];
  const trade_timestamp_utc = datePool[Math.floor(rng() * datePool.length)];
  const entity_id = i % 9 === 0 ? 'UKBR-02' : 'UKLE-01';
  const firm_type = i % 9 === 0 ? 'uk_branch_non_emir' : 'uk_mifid_emir';
  const u = rng();

  const row = {
    trade_id,
    trade_timestamp_utc,
    entity_id,
    firm_type,
    event_in_scope: 'true',
    package_id: i % 15 === 0 ? `PKG-${Math.floor(i / 2)}` : '',
    instrument_isin: isin,
    underlying_isin: uIsin,
    cfi_code: 'ESVUFR',
    execution_mic: 'XLON',
    upcoming_rca: 'GB',
    firds_snapshot_date: trade_timestamp_utc.slice(0, 10),
    reporting_outcome: 'accepted',
    uk_emir_reported_same_txn: firm_type === 'uk_mifid_emir' ? 'true' : 'false',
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
    ultimate_venues: 'none',
    constituent_venues: 'none',
    index_constituents_confirmed: '',
    fractional_ref_venues: 'none',
    fractional_ref_admission_requested_venues: 'none',
    instrument_firds_absent_t7: 'false',
    underlying_or_ref_absent_t7: 'false',
  };

  if (u < 0.04) {
    // Non-reportable lifecycle event (custody/SFT/CSSR).
    row.event_in_scope = 'false';
    row.reporting_outcome = rng() < 0.25 ? 'accepted' : 'not_submitted';
  } else if (u < 0.14) {
    // MW65 blind spot: off-venue CFD on EU equity option over US share (not submitted / rejected).
    row.asset_class = 'cfd';
    row.cfi_code = 'JCEIXS';
    row.execution_mic = 'XXXX';
    row.direct_venues = 'none';
    row.underlying_kind = 'single_chain';
    row.immediate_venues = 'eu';
    row.ultimate_venues = 'none';
    row.reporting_outcome = rng() < 0.8 ? 'not_submitted' : 'rejected';
    row.upcoming_rca = '';
  } else if (u < 0.22) {
    // MW65 inverse trap: off-venue CFD on US option over UK share (wrongly reported & accepted).
    row.asset_class = 'cfd';
    row.cfi_code = 'JCEIXS';
    row.execution_mic = 'XXXX';
    row.direct_venues = 'none';
    row.underlying_kind = 'single_chain';
    row.immediate_venues = 'none';
    row.ultimate_venues = 'uk';
    row.reporting_outcome = 'accepted';
    row.upcoming_rca = '';
  } else if (u < 0.32) {
    // EU-only equity / bond (dropping out under EU flexibility & MAR 14).
    row.execution_mic = 'XETR';
    row.direct_venues = 'eu';
    row.upcoming_rca = 'DE';
    row.reporting_outcome = rng() < 0.9 ? 'accepted' : 'pending_t1';
    if (rng() < 0.25) {
      row.totv_match_venues = 'eu';
      row.totv_test_basis = 'esma_2017';
    }
  } else if (u < 0.37) {
    // Gibraltar-only instrument.
    row.execution_mic = 'GSXL';
    row.direct_venues = 'gibraltar';
    row.upcoming_rca = 'GI';
  } else if (u < 0.45) {
    // EU-listed option on UK share (triggers Reading 13 basis vs relief split).
    row.asset_class = 'option';
    row.cfi_code = 'OCASPS';
    row.execution_mic = 'XEUR';
    row.direct_venues = 'eu';
    row.underlying_kind = 'single_chain';
    row.immediate_venues = 'uk';
    row.ultimate_venues = 'uk';
    row.upcoming_rca = 'DE';
  } else if (u < 0.56) {
    // FX derivative (split between UK EMIR relieved vs UK-branch / non-EMIR red flag).
    row.asset_class = 'fx_deriv';
    row.cfi_code = 'JFEFFP';
    row.execution_mic = 'XUKM';
    row.is_fx_derivative = 'true';
    row.direct_venues = 'uk';
    if (rng() < 0.3) row.uk_emir_reported_same_txn = 'false';
  } else if (u < 0.61) {
    // Cryptoasset derivative (never FX-relieved).
    row.asset_class = 'crypto_deriv';
    row.cfi_code = 'SFAXXP';
    row.is_fx_derivative = 'false';
    row.is_crypto_derivative = 'true';
    row.direct_venues = 'uk';
  } else if (u < 0.67) {
    // Art. 89 fractional right on UK share (indeterminate pre-2028 -> Limb D post-2028).
    row.asset_class = 'fractional';
    row.is_article_89_fractional_right = 'true';
    row.direct_venues = 'none';
    row.execution_mic = 'XXXX';
    row.upcoming_rca = '';
    row.fractional_ref_venues = 'uk';
    row.reporting_outcome = rng() < 0.5 ? 'not_submitted' : 'accepted';
  } else if (u < 0.72) {
    // UK overseas MTF/OTF trade (Reading 7).
    row.execution_mic = 'XOVM';
    row.direct_venues = 'uk_overseas_mtf_otf';
    row.upcoming_rca = '';
  } else if (u < 0.78) {
    // Index / basket derivatives (confirmed, confirmed-zero, unconfirmed, ESMA TOTV).
    row.asset_class = 'future';
    row.cfi_code = 'FFICSX';
    row.underlying_kind = 'instrument_index';
    row.direct_venues = 'none';
    row.execution_mic = 'XXXX';
    row.upcoming_rca = '';
    const sub = rng();
    if (sub < 0.4) {
      row.constituent_venues = 'uk;eu|eu';
      row.index_constituents_confirmed = 'true';
    } else if (sub < 0.75) {
      row.constituent_venues = 'none';
      row.index_constituents_confirmed = 'true';
    } else {
      row.constituent_venues = 'none';
      row.index_constituents_confirmed = 'false';
    }
    if (rng() < 0.25) row.instrument_firds_absent_t7 = 'unknown';
  } else if (u < 0.84) {
    // OTC derivative on EU share (Reading 12) + legacy esma_2017 TOTV match on UK.
    row.asset_class = 'swap';
    row.cfi_code = 'SRXXPX';
    row.direct_venues = 'none';
    row.execution_mic = 'XXXX';
    row.upcoming_rca = '';
    row.totv_match_venues = 'uk';
    row.totv_test_basis = 'esma_2017';
    row.underlying_kind = 'single_chain';
    row.immediate_venues = 'eu';
    row.ultimate_venues = 'eu';
    if (rng() < 0.2) row.underlying_or_ref_absent_t7 = 'true';
  } else if (u < 0.89) {
    // FIRDS T+7 absence cases exercising Readings 5 & 6.
    row.direct_venues = 'none';
    if (rng() < 0.5) {
      row.direct_admission_requested_venues = 'uk';
      row.instrument_firds_absent_t7 = 'true';
      row.upcoming_rca = '';
    } else {
      row.asset_class = 'cfd';
      row.cfi_code = 'JCEIXS';
      row.execution_mic = 'XXXX';
      row.upcoming_rca = '';
      row.underlying_kind = 'single_chain';
      row.immediate_venues = 'uk';
      row.ultimate_venues = 'uk';
      row.underlying_or_ref_absent_t7 = 'true';
    }
  } else {
    // Standard UK regulated market equity.
    row.direct_venues = 'uk';
    row.reporting_outcome = rng() < 0.985 ? 'accepted' : 'pending_t1';
  }

  return row;
}

export function createSyntheticBlotterStream(size = 1000, seed = 2026) {
  const rng = makeRng(seed);
  let i = 0;
  return {
    nextChunk(limit = 2000) {
      const rows = [];
      const end = Math.min(size, i + limit);
      for (; i < end; i++) {
        rows.push(validateAndNormalizeRow(makeSyntheticRawRow(i, rng), i));
      }
      return rows;
    },
  };
}

export function generateSyntheticBlotter(size = 1000, seed = 2026) {
  return createSyntheticBlotterStream(size, seed).nextChunk(size);
}

function isPre2028StrictQualifying(venues, tradeDate, readings = DEFAULT_READINGS) {
  if (!hasAnyVenue(venues)) return false;
  if (tradeDate >= MAR14_COMMENCEMENT_DATE) {
    return venues.uk_trading_venue || venues.uk_overseas_mtf_otf;
  }
  return (
    venues.uk_trading_venue ||
    venues.gibraltar_trading_venue ||
    venues.eu_trading_venue ||
    (Boolean(readings?.uk_overseas_mtf_otf_pre_2028) && venues.uk_overseas_mtf_otf)
  );
}

export function factCacheKey(facts) {
  const flex = facts.flexibility ?? DEFAULT_FLEXIBILITY;
  const flexMask =
    (flex.eu_only ? 1 : 0) |
    (flex.fx ? 2 : 0) |
    (flex.index_over_reporting ? 4 : 0);

  const readings = facts.readings ?? DEFAULT_READINGS;
  let readingsMask = 0;
  for (let i = 0; i < READING_KEYS_BY_ORDER.length; i++) {
    const k = READING_KEYS_BY_ORDER[i];
    const val = Object.hasOwn(readings, k) ? Boolean(readings[k]) : Boolean(DEFAULT_READINGS[k]);
    if (val) readingsMask |= 1 << i;
  }

  const flags = facts.instrument_flags ?? {};
  const firds = facts.firds ?? {};
  const flagsMask =
    (facts.subject_to_uk_emir ? 1 : 0) |
    (facts.uk_emir_reported_same_txn ? 2 : 0) |
    (flags.is_fx_derivative ? 4 : 0) |
    (flags.is_crypto_derivative ? 8 : 0) |
    (flags.is_article_89_fractional_right ? 16 : 0) |
    (firds.instrument_absent_t7 ? 32 : 0) |
    (firds.underlying_or_ref_absent_t7 ? 64 : 0);

  const direct = facts.direct ?? {};
  const vKey =
    `${venuesMask(direct.traded_or_admitted ?? emptyVenues())},` +
    `${venuesMask(direct.admission_requested ?? emptyVenues())},` +
    `${venuesMask(direct.totv_match ?? emptyVenues())},` +
    `${venuesMask(flags.fractional_ref_venues ?? emptyVenues())},` +
    `${venuesMask(flags.fractional_ref_admission_requested ?? emptyVenues())}`;

  const u = facts.underlying ?? { kind: 'none' };
  let uKey;
  if (u.kind === 'none') {
    uKey = 'N';
  } else if (u.kind === 'single_chain') {
    const deeper = Array.isArray(u.deeper) ? u.deeper.map(venuesMask).join('.') : '';
    uKey = `S:${venuesMask(u.immediate ?? emptyVenues())}:${deeper}`;
  } else if (u.kind === 'instrument_index') {
    const cList = Array.isArray(u.constituents) ? u.constituents.map(venuesMask).join('.') : '';
    uKey = `I:${u.constituents_confirmed ? 1 : 0}:${cList}`;
  } else {
    const cList = Array.isArray(u.constituents) ? u.constituents.map(venuesMask).join('.') : '';
    uKey = `B:${cList}`;
  }

  return `${facts.trade_date}|${flexMask}|${readingsMask}|${flagsMask}|${vKey}|${uKey}`;
}

export function isReadingRelevantForRegime(readingKey, tradeDate) {
  if (tradeDate >= MAR14_COMMENCEMENT_DATE) {
    return !PRE2028_ONLY_READINGS.has(readingKey);
  }
  return !MAR14_ONLY_READINGS.has(readingKey);
}

export function collectFactualUkNexus(row, readings = DEFAULT_READINGS) {
  const allowOverseas =
    row.trade_date >= MAR14_COMMENCEMENT_DATE || Boolean(readings?.uk_overseas_mtf_otf_pre_2028);
  const venueHasUk = v => Boolean(v && (v.uk_trading_venue || (allowOverseas && v.uk_overseas_mtf_otf)));
  if (venueHasUk(row.direct_venues)) return true;
  if (venueHasUk(row.direct_admission_requested_venues)) return true;
  if (venueHasUk(row.totv_match_venues)) return true;
  if (row.underlying_kind === 'single_chain' && venueHasUk(row.immediate_venues)) return true;
  if (
    (row.underlying_kind === 'instrument_index' || row.underlying_kind === 'basket') &&
    Array.isArray(row.constituent_venues) &&
    row.constituent_venues.some(venueHasUk)
  ) {
    return true;
  }
  if (
    row.is_article_89_fractional_right &&
    (venueHasUk(row.fractional_ref_venues) || venueHasUk(row.fractional_ref_admission_requested_venues))
  ) {
    return true;
  }
  return false;
}

export function buildEvaluationRequests(
  rows,
  {
    asOfDate = DEFAULT_AS_OF_DATE,
    panel1Flexibility = { ...DEFAULT_FLEXIBILITY },
    panel2Flexibility = { eu_only: true, fx: true, index_over_reporting: true },
    readings = DEFAULT_READINGS,
    prunePanel4 = true,
  } = {},
) {
  const effectiveReadings = { ...DEFAULT_READINGS, ...(readings ?? {}) };
  const uniqueFacts = new Map(); // canonical key -> facts
  const register = facts => {
    const key = factCacheKey(facts);
    if (!uniqueFacts.has(key)) uniqueFacts.set(key, facts);
    return key;
  };

  const rowSpecs = [];
  for (let idx = 0; idx < rows.length; idx++) {
    const row = rows[idx];
    if (!row.event_in_scope) {
      rowSpecs.push({ idx, inScope: false, enrichmentIncomplete: false });
      continue;
    }
    if (row.enrichment_incomplete) {
      rowSpecs.push({ idx, inScope: true, enrichmentIncomplete: true });
      continue;
    }
    const p1Key = register(rowToFacts(row, { flexibility: panel1Flexibility, readings: effectiveReadings }));
    const p1FlexCheckKey =
      row.trade_date >= FLEX_WINDOW_START && row.trade_date <= FLEX_WINDOW_END
        ? register(
            rowToFacts(row, {
              flexibility: { eu_only: true, fx: true, index_over_reporting: true },
              readings: effectiveReadings,
            }),
          )
        : null;
    const p2Key = register(rowToFacts(row, { tradeDate: asOfDate, flexibility: panel2Flexibility, readings: effectiveReadings }));
    const p2StrictKey = register(rowToFacts(row, { tradeDate: asOfDate, flexibility: DEFAULT_FLEXIBILITY, readings: effectiveReadings }));
    const p3Key = register(
      rowToFacts(row, { tradeDate: MAR14_COMMENCEMENT_DATE, flexibility: DEFAULT_FLEXIBILITY, readings: effectiveReadings }),
    );

    const p4Keys = {};
    for (const r of PANEL_4_READINGS) {
      const altVal = !effectiveReadings[r.key];
      const toggledReadings = { ...effectiveReadings, [r.key]: altVal };
      const asOfKey =
        prunePanel4 && !isReadingRelevantForRegime(r.key, asOfDate)
          ? p2Key
          : register(rowToFacts(row, { tradeDate: asOfDate, flexibility: panel2Flexibility, readings: toggledReadings }));
      const mar14Key =
        prunePanel4 && !isReadingRelevantForRegime(r.key, MAR14_COMMENCEMENT_DATE)
          ? p3Key
          : register(rowToFacts(row, { tradeDate: MAR14_COMMENCEMENT_DATE, flexibility: DEFAULT_FLEXIBILITY, readings: toggledReadings }));
      p4Keys[r.key] = { asOf: asOfKey, mar14: mar14Key };
    }

    rowSpecs.push({ idx, inScope: true, enrichmentIncomplete: false, p1Key, p1FlexCheckKey, p2Key, p2StrictKey, p3Key, p4Keys });
  }

  return { uniqueFacts, rowSpecs };
}

export function classifyProjectionEvidenceStatus(row, a1, a2, a3) {
  if (row.enrichment_incomplete) return 'enrichment_incomplete';
  if (!row.event_in_scope) return 'excluded_event';
  if (row.totv_test_basis === 'esma_2017' && (a3?.status === 'required' || hasAnyVenue(row.totv_match_venues))) {
    return 'legacy_totv_retest_required';
  }
  if (row.tags.includes('firds_t7_pending')) return 'firds_t7_pending';
  return 'constant_facts_replay';
}

export function createOnlineAggregator({
  asOfDate = DEFAULT_AS_OF_DATE,
  readings = DEFAULT_READINGS,
  panel1Flexibility = { ...DEFAULT_FLEXIBILITY },
  collectDecisionRecords = false,
  streamExports = false,
} = {}) {
  const effectiveReadings = { ...DEFAULT_READINGS, ...(readings ?? {}) };
  let totalRows = 0;

  const panel1 = {
    in_scope_events: 0,
    excluded_non_reportable_events: 0,
    excluded_event_over_reports: 0,
    enrichment_incomplete: 0,
    outcome_counts: { accepted: 0, rejected: 0, not_submitted: 0, pending_t1: 0 },
    firds_t7_pending: 0,
    flex_window_ps26_15_eligible: 0,
    under_reporting_blind_spots: 0,
    unrelieved_candidate_missed_reports: 0,
    mw65_blind_spots: 0,
    over_reporting_waste: 0,
    mw65_inverse_traps: 0,
    upcoming_rca_discrepancies: 0,
    upcoming_rca_gb_not_required: 0,
    optional_or_indeterminate: 0,
    esma_totv_retest_pending: 0,
  };

  const panel2 = {
    as_of_date: asOfDate,
    relieved_total: 0,
    relieved_eu_only: 0,
    relieved_fx: 0,
    relieved_index_voluntary: 0,
    red_flag_non_emir_fx: 0,
    red_flag_non_emir_branch_fx: 0,
    red_flag_emir_unreported_fx: 0,
    red_flag_crypto_in_scope: 0,
    still_required_total: 0,
  };

  const panel3 = {
    baseline_date: asOfDate,
    target_date: MAR14_COMMENCEMENT_DATE,
    dropping_out_total: 0,
    dropping_out_eu_only: 0,
    dropping_out_otc_on_eu: 0,
    dropping_out_gibraltar: 0,
    dropping_out_fx: 0,
    dropping_out_mixed_other: 0,
    fractional_clarified: 0,
    overseas_mtf_entered: 0,
    eu_opt_uk_share_basis_shift: 0,
    direct_to_immediate_basis_shift: 0,
    eu_opt_uk_share_relief_to_req: 0,
    esma_2017_mar14_warnings: 0,
  };

  const panel4 = PANEL_4_READINGS.map(r => ({
    ...r,
    from_val: Boolean(effectiveReadings[r.key]),
    to_val: !effectiveReadings[r.key],
    changed_as_of: 0,
    changed_mar14: 0,
    status_changed_as_of: 0,
    status_changed_mar14: 0,
    basis_only_changed_as_of: 0,
    basis_only_changed_mar14: 0,
    sample_isins: new Set(),
  }));

  const exceptions = [];
  const readingDifferences = [];
  const enrichmentHolds = [];
  const projectionRetests = [];
  const decisionRecords = [];

  function ingestChunk(chunkRows, chunkSpecs, answerByKey) {
    const chunkExceptions = [];
    const chunkReadingDiffs = [];
    const chunkEnrichmentHolds = [];
    const chunkProjectionRetests = [];
    totalRows += chunkRows.length;

    for (const spec of chunkSpecs) {
      const row = chunkRows[spec.idx];
      if (!spec.inScope) {
        panel1.excluded_non_reportable_events += 1;
        if (row.reporting_outcome === 'accepted' || row.reporting_outcome === 'pending_t1') {
          panel1.excluded_event_over_reports += 1;
          const ex = {
            trade_id: row.trade_id,
            trade_date: row.trade_date,
            entity_id: row.entity_id,
            firm_type: row.firm_type,
            instrument_isin: row.instrument_isin,
            asset_class: row.asset_class,
            reporting_outcome: row.reporting_outcome,
            p1_status: 'excluded_event',
            p1_basis: 'non_reportable_event',
            p2_status: 'excluded_event',
            p3_status: 'excluded_event',
            p3_basis: 'non_reportable_event',
            trade_date_flex_status: 'not_applicable',
            exception_types: 'excluded_event_over_report',
            tags: row.tags.join(';'),
          };
          chunkExceptions.push(ex);
          if (!streamExports) exceptions.push(ex);
        }
        if (collectDecisionRecords) {
          decisionRecords.push({
            trade_id: row.trade_id,
            enrichment_status: 'complete',
            unknown_fields: [],
            event_decision: 'excluded_event',
            execution_strict: null,
            execution_flexible: null,
            projection_as_of: null,
            projection_mar14: null,
            projection_evidence_status: 'excluded_event',
            relief_route: 'none',
            reconciliation_status:
              row.reporting_outcome === 'accepted' || row.reporting_outcome === 'pending_t1'
                ? 'excluded_event_over_report'
                : 'aligned',
            exception_codes:
              row.reporting_outcome === 'accepted' || row.reporting_outcome === 'pending_t1'
                ? ['excluded_event_over_report']
                : [],
            active_readings: effectiveReadings,
          });
        }
        continue;
      }

      panel1.in_scope_events += 1;

      if (spec.enrichmentIncomplete) {
        panel1.enrichment_incomplete += 1;
        const ex = {
          trade_id: row.trade_id,
          trade_date: row.trade_date,
          entity_id: row.entity_id,
          firm_type: row.firm_type,
          instrument_isin: row.instrument_isin,
          asset_class: row.asset_class,
          reporting_outcome: row.reporting_outcome,
          p1_status: 'enrichment_incomplete',
          p1_basis: 'enrichment_incomplete',
          p2_status: 'enrichment_incomplete',
          p3_status: 'enrichment_incomplete',
          p3_basis: 'enrichment_incomplete',
          trade_date_flex_status: 'not_applicable',
          exception_types: 'enrichment_incomplete',
          tags: [...row.tags, ...(row.enrichment_unknown_fields ?? []).map(f => `unknown:${f}`)].join(';'),
        };
        const hold = {
          trade_id: row.trade_id,
          trade_date: row.trade_date,
          entity_id: row.entity_id,
          firm_type: row.firm_type,
          instrument_isin: row.instrument_isin,
          asset_class: row.asset_class,
          reporting_outcome: row.reporting_outcome,
          unknown_fields: (row.enrichment_unknown_fields ?? []).join(';'),
        };
        chunkExceptions.push(ex);
        chunkEnrichmentHolds.push(hold);
        if (!streamExports) {
          exceptions.push(ex);
          enrichmentHolds.push(hold);
        }
        if (collectDecisionRecords) {
          decisionRecords.push({
            trade_id: row.trade_id,
            enrichment_status: 'enrichment_incomplete',
            unknown_fields: [...(row.enrichment_unknown_fields ?? [])],
            event_decision: 'held_enrichment_incomplete',
            execution_strict: null,
            execution_flexible: null,
            projection_as_of: null,
            projection_mar14: null,
            projection_evidence_status: 'enrichment_incomplete',
            relief_route: 'none',
            reconciliation_status: 'hold_enrichment_incomplete',
            exception_codes: ['enrichment_incomplete'],
            active_readings: effectiveReadings,
          });
        }
        continue;
      }

      const a1 = answerByKey.get(spec.p1Key);
      const a1Flex = spec.p1FlexCheckKey ? answerByKey.get(spec.p1FlexCheckKey) : null;
      const a2 = answerByKey.get(spec.p2Key);
      const a2Strict = answerByKey.get(spec.p2StrictKey);
      const a3 = answerByKey.get(spec.p3Key);

      panel1.outcome_counts[row.reporting_outcome] += 1;
      if (row.tags.includes('firds_t7_pending')) panel1.firds_t7_pending += 1;
      const isFlexWindowEligible = Boolean(
        a1Flex && a1.status === 'required' && a1Flex.status === 'relief_under_supervisory_flexibility',
      );
      if (isFlexWindowEligible) {
        panel1.flex_window_ps26_15_eligible += 1;
      }
      if (a1.status.startsWith('optional') || a1.status.startsWith('indeterminate')) {
        panel1.optional_or_indeterminate += 1;
      }

      const tradeDateFlexStatus =
        row.trade_date >= FLEX_WINDOW_START && row.trade_date <= FLEX_WINDOW_END && isFlexWindowEligible
          ? 'eligible_flex_window'
          : 'not_applicable';

      const rowExceptions = [];

      if (a1.status === 'required' && (row.reporting_outcome === 'not_submitted' || row.reporting_outcome === 'rejected')) {
        panel1.under_reporting_blind_spots += 1;
        if (!isFlexWindowEligible) {
          panel1.unrelieved_candidate_missed_reports += 1;
        }
        const isMw65Chain =
          row.underlying_kind === 'single_chain' &&
          a1.basis === 'limb_b_immediate_underlying' &&
          !row.ultimate_unknown &&
          !isPre2028StrictQualifying(row.ultimate_venues, row.trade_date, effectiveReadings);
        if (isMw65Chain) panel1.mw65_blind_spots += 1;
        rowExceptions.push(isMw65Chain ? 'mw65_under_reporting_blind_spot' : 'under_reporting_blind_spot');
      }

      if (a1.status === 'not_required' && row.reporting_outcome === 'accepted') {
        panel1.over_reporting_waste += 1;
        const isMw65Inverse =
          a1.basis === 'out_of_scope' &&
          a1.immediate_underlying_only_applied &&
          row.underlying_kind === 'single_chain' &&
          !row.ultimate_unknown &&
          isPre2028StrictQualifying(row.ultimate_venues, row.trade_date, effectiveReadings);
        if (isMw65Inverse) panel1.mw65_inverse_traps += 1;
        rowExceptions.push(isMw65Inverse ? 'mw65_inverse_over_reporting' : 'over_reporting_waste');
      }

      if (row.upcoming_rca) {
        const hasUkNexus = collectFactualUkNexus(row, effectiveReadings);
        if (a1.status === 'required' && row.upcoming_rca !== 'GB' && hasUkNexus) {
          panel1.upcoming_rca_discrepancies += 1;
          rowExceptions.push('upcoming_rca_non_gb_uk_nexus');
        } else if (a1.status === 'not_required' && row.upcoming_rca === 'GB') {
          panel1.upcoming_rca_gb_not_required += 1;
          rowExceptions.push('upcoming_rca_gb_not_required');
        }
      }

      // Panel 2
      let reliefRoute = 'none';
      if (a2.status === 'required') {
        panel2.still_required_total += 1;
      }
      if (a2.status === 'relief_under_supervisory_flexibility') {
        panel2.relieved_total += 1;
        if (a2.uk_emir_fx_gate_triggered) {
          panel2.relieved_fx += 1;
          reliefRoute = 'fx_emir';
        } else {
          panel2.relieved_eu_only += 1;
          reliefRoute = 'eu_only';
        }
      } else if (a2.status === 'optional_voluntary_reporting' && a2Strict.status === 'not_required') {
        panel2.relieved_index_voluntary += 1;
        reliefRoute = 'index_voluntary';
      }
      if (a2.uk_emir_fx_gate_triggered && a2.status === 'required') {
        panel2.red_flag_non_emir_fx += 1;
        if (!row.subject_to_uk_emir) {
          panel2.red_flag_non_emir_branch_fx += 1;
        } else if (!row.uk_emir_reported_same_txn) {
          panel2.red_flag_emir_unreported_fx += 1;
        }
        rowExceptions.push('fx_emir_gate_red_flag');
      }
      if (row.is_crypto_derivative && a2.status === 'required') {
        panel2.red_flag_crypto_in_scope += 1;
      }

      // Panel 3
      const p2InScope = a2.status === 'required' || a2.status === 'relief_under_supervisory_flexibility';
      if (p2InScope && a3.status === 'not_required') {
        panel3.dropping_out_total += 1;
        const hasDirectMain = hasAnyVenue(row.direct_venues);
        const hasDirectAny =
          hasDirectMain ||
          hasAnyVenue(row.direct_admission_requested_venues) ||
          hasAnyVenue(row.totv_match_venues);
        if (row.is_fx_derivative && !row.is_crypto_derivative && a3.basis === 'excluded_fx_derivative') {
          panel3.dropping_out_fx += 1;
        } else if (
          hasDirectMain &&
          row.direct_venues.gibraltar_trading_venue &&
          !row.direct_venues.uk_trading_venue &&
          !row.direct_venues.eu_trading_venue &&
          !row.direct_venues.uk_overseas_mtf_otf
        ) {
          panel3.dropping_out_gibraltar += 1;
        } else if (!hasDirectAny) {
          panel3.dropping_out_otc_on_eu += 1;
        } else if (
          row.direct_venues.eu_trading_venue &&
          !row.direct_venues.uk_trading_venue &&
          !row.direct_venues.uk_overseas_mtf_otf &&
          !row.direct_venues.gibraltar_trading_venue
        ) {
          panel3.dropping_out_eu_only += 1;
        } else {
          panel3.dropping_out_mixed_other += 1;
        }
      }
      if (a2.status === 'indeterminate_pre2028_fractional' && a3.status === 'required' && a3.basis === 'limb_d_fractional_right') {
        panel3.fractional_clarified += 1;
      }
      if (a2.status === 'not_required' && a3.status === 'required' && row.direct_venues.uk_overseas_mtf_otf) {
        panel3.overseas_mtf_entered += 1;
        rowExceptions.push('mar14_uk_overseas_mtf_enters_scope');
      }
      if (
        a2.status === 'required' &&
        a2.basis === 'limb_a_direct_venue' &&
        a3.status === 'required' &&
        a3.basis === 'limb_b_immediate_underlying'
      ) {
        panel3.direct_to_immediate_basis_shift += 1;
        if (
          row.asset_class === 'option' &&
          row.direct_venues.eu_trading_venue &&
          !row.direct_venues.uk_trading_venue &&
          row.immediate_venues.uk_trading_venue
        ) {
          panel3.eu_opt_uk_share_basis_shift += 1;
        }
      }
      if (a2.status === 'relief_under_supervisory_flexibility' && a3.status === 'required' && a3.basis === 'limb_b_immediate_underlying') {
        panel3.eu_opt_uk_share_relief_to_req += 1;
        rowExceptions.push('mar14_eu_opt_uk_share_relief_resurrects');
      }
      if (row.totv_test_basis === 'esma_2017' && (a1.status === 'required' || a3.status === 'required' || hasAnyVenue(row.totv_match_venues))) {
        panel1.esma_totv_retest_pending += 1;
      }
      const needsTotvRetest = row.totv_test_basis === 'esma_2017' && (a3.status === 'required' || hasAnyVenue(row.totv_match_venues));
      if (needsTotvRetest) {
        panel3.esma_2017_mar14_warnings += 1;
        rowExceptions.push('esma_2017_totv_retest_needed_for_mar14');
      }

      const projectionEvidenceStatus = classifyProjectionEvidenceStatus(row, a1, a2, a3);
      if (needsTotvRetest || row.tags.includes('firds_t7_pending')) {
        const retestRec = {
          trade_id: row.trade_id,
          trade_date: row.trade_date,
          entity_id: row.entity_id,
          instrument_isin: row.instrument_isin,
          evidence_reason: projectionEvidenceStatus,
          totv_test_basis: row.totv_test_basis,
          p1_status: a1.status,
          p3_status: a3.status,
          p3_basis: a3.basis,
        };
        chunkProjectionRetests.push(retestRec);
        if (!streamExports) projectionRetests.push(retestRec);
      }

      // Panel 4
      for (let i = 0; i < PANEL_4_READINGS.length; i++) {
        const rDef = PANEL_4_READINGS[i];
        const altAsOf = answerByKey.get(spec.p4Keys[rDef.key].asOf);
        const altMar14 = answerByKey.get(spec.p4Keys[rDef.key].mar14);
        const statusChAsOf = altAsOf.status !== a2.status;
        const basisOnlyChAsOf = !statusChAsOf && altAsOf.basis !== a2.basis;
        const statusChMar14 = altMar14.status !== a3.status;
        const basisOnlyChMar14 = !statusChMar14 && altMar14.basis !== a3.basis;
        if (statusChAsOf) panel4[i].status_changed_as_of += 1;
        if (basisOnlyChAsOf) panel4[i].basis_only_changed_as_of += 1;
        if (statusChMar14) panel4[i].status_changed_mar14 += 1;
        if (basisOnlyChMar14) panel4[i].basis_only_changed_mar14 += 1;
        const chAsOf = statusChAsOf || basisOnlyChAsOf;
        const chMar14 = statusChMar14 || basisOnlyChMar14;
        if (chAsOf) panel4[i].changed_as_of += 1;
        if (chMar14) panel4[i].changed_mar14 += 1;
        if ((chAsOf || chMar14) && panel4[i].sample_isins.size < 5) {
          panel4[i].sample_isins.add(row.instrument_isin || row.trade_id);
        }
        if (chAsOf || chMar14) {
          const diffRec = {
            trade_id: row.trade_id,
            trade_date: row.trade_date,
            entity_id: row.entity_id,
            instrument_isin: row.instrument_isin,
            reading_id: rDef.id,
            reading_key: rDef.key,
            from_val: Boolean(effectiveReadings[rDef.key]),
            to_val: !effectiveReadings[rDef.key],
            as_of_from_status: a2.status,
            as_of_to_status: altAsOf.status,
            as_of_from_basis: a2.basis,
            as_of_to_basis: altAsOf.basis,
            mar14_from_status: a3.status,
            mar14_to_status: altMar14.status,
            mar14_from_basis: a3.basis,
            mar14_to_basis: altMar14.basis,
          };
          chunkReadingDiffs.push(diffRec);
          if (!streamExports) readingDifferences.push(diffRec);
        }
      }

      if (rowExceptions.length > 0) {
        const ex = {
          trade_id: row.trade_id,
          trade_date: row.trade_date,
          entity_id: row.entity_id,
          firm_type: row.firm_type,
          instrument_isin: row.instrument_isin,
          asset_class: row.asset_class,
          reporting_outcome: row.reporting_outcome,
          p1_status: a1.status,
          p1_basis: a1.basis,
          p2_status: a2.status,
          p3_status: a3.status,
          p3_basis: a3.basis,
          trade_date_flex_status: tradeDateFlexStatus,
          exception_types: rowExceptions.join(';'),
          tags: row.tags.join(';'),
        };
        chunkExceptions.push(ex);
        if (!streamExports) exceptions.push(ex);
      }

      if (collectDecisionRecords) {
        decisionRecords.push({
          trade_id: row.trade_id,
          enrichment_status: 'complete',
          unknown_fields: [],
          event_decision: 'in_scope',
          execution_strict: a1,
          execution_flexible: a1Flex,
          projection_as_of: a2,
          projection_mar14: a3,
          projection_evidence_status: projectionEvidenceStatus,
          relief_route: reliefRoute,
          reconciliation_status: rowExceptions[0] ?? 'aligned',
          exception_codes: rowExceptions,
          active_readings: effectiveReadings,
        });
      }
    }

    return {
      chunkExceptions,
      chunkReadingDiffs,
      chunkEnrichmentHolds,
      chunkProjectionRetests,
    };
  }

  function finalize() {
    return {
      total_rows: totalRows,
      readings: effectiveReadings,
      panel1_flexibility: { ...DEFAULT_FLEXIBILITY, ...(panel1Flexibility ?? {}) },
      panel1,
      panel2,
      panel3,
      panel4: panel4.map(entry => ({ ...entry, sample_isins: [...entry.sample_isins] })),
      exceptions,
      reading_differences: readingDifferences,
      enrichment_holds: enrichmentHolds,
      projection_retests: projectionRetests,
      ...(collectDecisionRecords ? { decision_records: decisionRecords } : {}),
    };
  }

  return { ingestChunk, finalize };
}

export function analyzeEvaluatedRows(rows, rowSpecs, answerByKey, opts = {}) {
  const agg = createOnlineAggregator(opts);
  agg.ingestChunk(rows, rowSpecs, answerByKey);
  return agg.finalize();
}

export function escapeMdCell(value) {
  const s = value === null || value === undefined ? '' : String(value);
  return s
    .replace(/[\r\n\t]+/g, ' ')
    .replace(/[\x00-\x1f\x7f]/g, '')
    .replace(/[\\|`[\]()<>*_#!]/g, '\\$&');
}

export function formatSummaryMd(report, meta = {}) {
  const { panel1, panel2, panel3, panel4 } = report;
  const readingOverrides = PANEL_4_READINGS.filter(
    r => report.readings && report.readings[r.key] !== r.baseline,
  ).map(r => `${r.key}=${report.readings[r.key]}`);
  const p1Flex = report.panel1_flexibility ?? DEFAULT_FLEXIBILITY;
  const lines = [
    '# UK MiFIR Transaction Reporting Blotter Audit',
    '',
    '- **Governance & status:** `reviewed_by: null` — open MIT rule; not lawyer-reviewed, not legal advice, and not a regulatory attestation or Skilled Person report.',
    `- **Total rows scanned:** ${report.total_rows} (in-scope events: ${panel1.in_scope_events}; excluded non-reportable events: ${panel1.excluded_non_reportable_events}; held for incomplete enrichment: ${panel1.enrichment_incomplete})`,
    `- **Projection as-of date:** ${panel2.as_of_date} | **MAR 14 target date:** ${panel3.target_date}`,
    `- **Panel 1 flexibility switches:** eu_only=${p1Flex.eu_only}, fx=${p1Flex.fx}, index_over_reporting=${p1Flex.index_over_reporting} | **Reading overrides:** ${readingOverrides.length > 0 ? readingOverrides.join(', ') : 'none (all defaults)'}`,
    ...(meta.seconds !== undefined ? [`- **Parallel evaluation:** ${meta.cores} worker(s), ${meta.seconds.toFixed(2)}s`] : []),
    '',
    '## Panel 1 — Live Reconciliation (UTC Execution Date)',
    `- Outcomes (in-scope & enrichment-complete): accepted=${panel1.outcome_counts.accepted}, rejected=${panel1.outcome_counts.rejected}, not_submitted=${panel1.outcome_counts.not_submitted}, pending_t1=${panel1.outcome_counts.pending_t1}`,
    `- Held for incomplete enrichment (` + '`enrichment_incomplete`' + `): **${panel1.enrichment_incomplete}** (unknown tri-state inputs not sent to kernel)`,
    `- Candidate missed reports (required & not_submitted/rejected): **${panel1.under_reporting_blind_spots}** (unrelieved on trade date: **${panel1.unrelieved_candidate_missed_reports}**, MW65 chain blind spots: ${panel1.mw65_blind_spots})`,
    `- Candidate over-reports (not_required & accepted): **${panel1.over_reporting_waste}** (MW65 inverse traps: ${panel1.mw65_inverse_traps})`,
    `- Excluded non-reportable events with accepted/pending report (excluded_event_over_reports): **${panel1.excluded_event_over_reports}**`,
    `- FIRDS Upcoming RCA != GB with UK nexus (informational): **${panel1.upcoming_rca_discrepancies}** | FIRDS Upcoming RCA = GB when not required (upcoming_rca_gb_not_required): **${panel1.upcoming_rca_gb_not_required}**`,
    `- Optional or indeterminate verdicts (optional_or_indeterminate): **${panel1.optional_or_indeterminate}**`,
    `- Post-3 Aug 2026 rows eligible for supervisory flexibility (PS26/15 para 6.13 non-correction for pre-3 Aug 2026 periods is not modelled): ${panel1.flex_window_ps26_15_eligible}`,
    `- FIRDS T+7 unknown inputs mapped conservatively (firds_t7_pending): ${panel1.firds_t7_pending} | Legacy ESMA 2017 TOTV rows needing MAR 14.5.4G re-test: ${panel1.esma_totv_retest_pending}`,
    '',
    `## Panel 2 — Constant-Facts Rule Replay: Supervisory Flexibility Window (${panel2.as_of_date})`,
    `- *Methodology note:* Constant-facts rule replay projecting each row at \`${panel2.as_of_date}\` without modelling instrument maturity/delisting or mid-life FIRDS updates.`,
    `- Switchable off (relief_under_supervisory_flexibility): **${panel2.relieved_total}** (EU-only: ${panel2.relieved_eu_only}, UK EMIR FX: ${panel2.relieved_fx})`,
    `- Confirmed-zero index voluntary over-reporting switch active: ${panel2.relieved_index_voluntary}`,
    `- Red flags — non-EMIR / missing-EMIR FX staying required: **${panel2.red_flag_non_emir_fx}** (non-EMIR branch: ${panel2.red_flag_non_emir_branch_fx}, EMIR same-txn unreported: ${panel2.red_flag_emir_unreported_fx})`,
    `- Red flags — cryptoasset derivatives staying required: **${panel2.red_flag_crypto_in_scope}**`,
    `- Remaining required under flexibility: ${panel2.still_required_total}`,
    '',
    `## Panel 3 — Constant-Facts Rule Replay: 3 April 2028 MAR 14 Transition Delta (${panel2.as_of_date} -> ${panel3.target_date})`,
    `- *Methodology note:* Constant-facts rule replay at \`${panel3.target_date}\`; does not model contract expiry before cutover.`,
    `- Dropping out of scope: **${panel3.dropping_out_total}** (Direct EU-only: ${panel3.dropping_out_eu_only}, OTC on EU underlyings: ${panel3.dropping_out_otc_on_eu}, Gibraltar-only: ${panel3.dropping_out_gibraltar}, FX derivatives (not cryptoasset derivatives): ${panel3.dropping_out_fx}, Mixed/other: ${panel3.dropping_out_mixed_other})`,
    `- Art. 89 fractional rights clarified to Limb D required: ${panel3.fractional_clarified}`,
    `- UK overseas MTF/OTF entering scope: ${panel3.overseas_mtf_entered}`,
    `- EU-listed option on UK share basis shift (Limb A -> Limb B): ${panel3.eu_opt_uk_share_basis_shift} (all Limb A -> Limb B shifts: ${panel3.direct_to_immediate_basis_shift})`,
    `- EU-listed option on UK share Relief -> Required resurrection (Reading 13=false): ${panel3.eu_opt_uk_share_relief_to_req}`,
    `- Legacy ESMA 2017 TOTV rows requiring MAR 14.5.4G re-test: **${panel3.esma_2017_mar14_warnings}**`,
    '',
    `## Panel 4 — Open-Reading Sensitivity Matrix (${panel2.as_of_date} and ${panel3.target_date})`,
    '| Reading | Switch | Changed As-Of (Status / Basis-Only) | Changed MAR 14 (Status / Basis-Only) | Sample ISINs |',
    '|---|---|---:|---:|---|',
    ...panel4.map(
      r =>
        `| ${r.id} | \`${r.key}\` (${r.from_val} -> ${r.to_val}) | ${r.changed_as_of} (${r.status_changed_as_of} / ${r.basis_only_changed_as_of}) | ${r.changed_mar14} (${r.status_changed_mar14} / ${r.basis_only_changed_mar14}) | ${r.sample_isins.map(escapeMdCell).join(', ') || '-'} |`,
    ),
    '',
  ];
  return `${lines.join('\n')}\n`;
}

export const EXCEPTIONS_CSV_COLS = Object.freeze([
  'trade_id',
  'trade_date',
  'entity_id',
  'firm_type',
  'instrument_isin',
  'asset_class',
  'reporting_outcome',
  'p1_status',
  'p1_basis',
  'p2_status',
  'p3_status',
  'p3_basis',
  'trade_date_flex_status',
  'exception_types',
  'tags',
]);

export const READING_DIFFERENCES_CSV_COLS = Object.freeze([
  'trade_id',
  'trade_date',
  'entity_id',
  'instrument_isin',
  'reading_id',
  'reading_key',
  'from_val',
  'to_val',
  'as_of_from_status',
  'as_of_to_status',
  'as_of_from_basis',
  'as_of_to_basis',
  'mar14_from_status',
  'mar14_to_status',
  'mar14_from_basis',
  'mar14_to_basis',
]);

export const ENRICHMENT_HOLDS_CSV_COLS = Object.freeze([
  'trade_id',
  'trade_date',
  'entity_id',
  'firm_type',
  'instrument_isin',
  'asset_class',
  'reporting_outcome',
  'unknown_fields',
]);

export const PROJECTION_RETESTS_CSV_COLS = Object.freeze([
  'trade_id',
  'trade_date',
  'entity_id',
  'instrument_isin',
  'evidence_reason',
  'totv_test_basis',
  'p1_status',
  'p3_status',
  'p3_basis',
]);

export function formatCsvRows(records, cols, { includeHeader = true } = {}) {
  const lines = includeHeader ? [cols.join(',')] : [];
  for (const r of records) {
    lines.push(cols.map(c => escapeCsvCell(r[c])).join(','));
  }
  return lines.length > 0 ? `${lines.join('\n')}\n` : '';
}

export function formatExceptionsCsv(exceptions) {
  return formatCsvRows(exceptions, EXCEPTIONS_CSV_COLS);
}

export function formatReadingDifferencesCsv(diffs) {
  return formatCsvRows(diffs, READING_DIFFERENCES_CSV_COLS);
}

export function formatEnrichmentHoldsCsv(holds) {
  return formatCsvRows(holds, ENRICHMENT_HOLDS_CSV_COLS);
}

export function formatProjectionRetestsCsv(retests) {
  return formatCsvRows(retests, PROJECTION_RETESTS_CSV_COLS);
}
