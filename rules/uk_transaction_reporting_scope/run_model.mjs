import m from './uk_transaction_reporting_scope.mjs';

export const DEFAULT_FLEXIBILITY = Object.freeze({
  eu_only: false,
  fx: false,
  index_over_reporting: false,
});

export const DEFAULT_READINGS = Object.freeze({
  gibraltar_in_2026_flexibility: false,
  apply_firds_t7_safe_harbour: true,
  mar14_admission_requested_optional: true,
  uk_overseas_mtf_otf_pre_2028: false,
  pre_2028_fractional_in_scope: false,
  mar14_confirmed_zero_index_optional: false,
  fx_relief_requires_same_txn_emir: true,
  eu_relief_covers_otc_underlyings: false,
  eu_relief_blocked_by_other_uk_limb: true,
});

const VENUE_KEYS = Object.freeze([
  'uk_trading_venue',
  'uk_overseas_mtf_otf',
  'gibraltar_trading_venue',
  'eu_trading_venue',
]);

const FLEX_KEYS = Object.keys(DEFAULT_FLEXIBILITY);
const READING_KEYS = Object.keys(DEFAULT_READINGS);

const INPUT_KEYS = Object.freeze([
  'trade_date',
  'flexibility',
  'subject_to_uk_emir',
  'uk_emir_reported_same_txn',
  'direct',
  'underlying',
  'instrument_flags',
  'firds',
  'readings',
]);

const REGIME_MAP = Object.assign(Object.create(null), {
  UkMiFirStrict: 'uk_mifir_strict',
  UkMiFirWithFlexibility: 'uk_mifir_with_flexibility',
  Mar14: 'mar_14',
});

const STATUS_MAP = Object.assign(Object.create(null), {
  Required: 'required',
  NotRequired: 'not_required',
  ReliefUnderSupervisoryFlexibility: 'relief_under_supervisory_flexibility',
  OptionalVoluntaryReporting: 'optional_voluntary_reporting',
  OptionalUnderFirdsSafeHarbour: 'optional_under_firds_safe_harbour',
  IndeterminateMustConfirm: 'indeterminate_must_confirm',
  IndeterminateConfirmOrVoluntaryReport: 'indeterminate_confirm_or_voluntary_report',
  IndeterminatePre2028Fractional: 'indeterminate_pre2028_fractional',
});

const BASIS_MAP = Object.assign(Object.create(null), {
  LimbADirectVenue: 'limb_a_direct_venue',
  LimbAAdmissionRequested: 'limb_a_admission_requested',
  LimbAOtcTotvMatch: 'limb_a_otc_totv_match',
  LimbBImmediateUnderlying: 'limb_b_immediate_underlying',
  LimbCIndex: 'limb_c_index',
  LimbCBasket: 'limb_c_basket',
  LimbDFractionalRight: 'limb_d_fractional_right',
  ExcludedFxDerivative: 'excluded_fx_derivative',
  OutOfScope: 'out_of_scope',
});

function isPlainObject(v) {
  if (v === null || typeof v !== 'object' || Array.isArray(v)) return false;
  const proto = Object.getPrototypeOf(v);
  return proto === Object.prototype || proto === null;
}

function assertAllowedKeys(obj, allowed, path) {
  for (const k of Object.keys(obj)) {
    if (!allowed.includes(k)) {
      throw new RangeError(`${path}: unexpected property '${k}'`);
    }
  }
}

function assertObject(v, path, requiredKeys, allowedKeys = requiredKeys) {
  if (!isPlainObject(v)) {
    throw new RangeError(`${path}: expected an object`);
  }
  assertAllowedKeys(v, allowedKeys, path);
  for (const k of requiredKeys) {
    if (!Object.hasOwn(v, k)) {
      throw new RangeError(`${path}.${k}: required`);
    }
  }
  return v;
}

function assertBool(v, path) {
  if (typeof v !== 'boolean') {
    throw new RangeError(`${path}: expected a boolean`);
  }
  return v;
}

function parseTradeDate(s) {
  if (typeof s !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(s)) {
    throw new RangeError('trade_date: expected YYYY-MM-DD');
  }
  const year = Number(s.slice(0, 4));
  const month = Number(s.slice(5, 7));
  const day = Number(s.slice(8, 10));
  if (year < 2021 || year > 2199) {
    throw new RangeError('trade_date: year must be between 2021 and 2199');
  }
  if (month < 1 || month > 12) {
    throw new RangeError('trade_date: invalid month');
  }
  const leap = (year % 4 === 0 && year % 100 !== 0) || year % 400 === 0;
  const daysInMonth = [31, leap ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month - 1];
  if (day < 1 || day > daysInMonth) {
    throw new RangeError('trade_date: invalid day for month');
  }
  return { $: 'Date', year, month, day };
}

function toVenues(v, path) {
  assertObject(v, path, VENUE_KEYS);
  return {
    $: 'Venues',
    uk_trading_venue: assertBool(v.uk_trading_venue, `${path}.uk_trading_venue`),
    uk_overseas_mtf_otf: assertBool(v.uk_overseas_mtf_otf, `${path}.uk_overseas_mtf_otf`),
    gibraltar_trading_venue: assertBool(v.gibraltar_trading_venue, `${path}.gibraltar_trading_venue`),
    eu_trading_venue: assertBool(v.eu_trading_venue, `${path}.eu_trading_venue`),
  };
}

function toVenueList(arr, path, maxItems, dedup) {
  if (!Array.isArray(arr)) {
    throw new RangeError(`${path}: expected an array`);
  }
  if (arr.length > maxItems) {
    throw new RangeError(`${path}: at most ${maxItems} items allowed`);
  }
  const nodes = [];
  const seen = new Set();
  for (let i = 0; i < arr.length; i++) {
    const bv = toVenues(arr[i], `${path}[${i}]`);
    if (dedup) {
      const mask =
        (bv.uk_trading_venue ? 1 : 0) |
        (bv.uk_overseas_mtf_otf ? 2 : 0) |
        (bv.gibraltar_trading_venue ? 4 : 0) |
        (bv.eu_trading_venue ? 8 : 0);
      if (seen.has(mask)) continue;
      seen.add(mask);
    }
    nodes.push(bv);
  }
  let list = { $: 'VNil' };
  for (let i = nodes.length - 1; i >= 0; i--) {
    list = { $: 'VCons', head: nodes[i], tail: list };
  }
  return list;
}

function toOptionalBoolMap(raw, defaults, keys, path, isPresent = false) {
  if (!isPresent && raw === undefined) {
    return { ...defaults };
  }
  if (!isPlainObject(raw)) {
    throw new RangeError(`${path}: expected an object`);
  }
  assertAllowedKeys(raw, keys, path);
  const out = { ...defaults };
  for (const k of keys) {
    if (Object.hasOwn(raw, k)) {
      out[k] = assertBool(raw[k], `${path}.${k}`);
    }
  }
  return out;
}

function toUnderlying(u) {
  if (!isPlainObject(u)) {
    throw new RangeError('underlying: expected an object');
  }
  assertAllowedKeys(u, ['kind', 'immediate', 'deeper', 'constituents', 'constituents_confirmed'], 'underlying');
  if (!Object.hasOwn(u, 'kind') || typeof u.kind !== 'string') {
    throw new RangeError('underlying.kind: required string');
  }
  switch (u.kind) {
    case 'none':
      if (
        Object.hasOwn(u, 'immediate') ||
        Object.hasOwn(u, 'deeper') ||
        Object.hasOwn(u, 'constituents') ||
        Object.hasOwn(u, 'constituents_confirmed')
      ) {
        throw new RangeError("underlying: kind 'none' must not set immediate, deeper, constituents, or constituents_confirmed");
      }
      return { $: 'NoUnderlying' };

    case 'single_chain':
      if (!Object.hasOwn(u, 'immediate')) {
        throw new RangeError('underlying.immediate: required for single_chain');
      }
      if (Object.hasOwn(u, 'constituents') || Object.hasOwn(u, 'constituents_confirmed')) {
        throw new RangeError("underlying: kind 'single_chain' must not set constituents or constituents_confirmed");
      }
      return {
        $: 'SingleChain',
        immediate: toVenues(u.immediate, 'underlying.immediate'),
        deeper: Object.hasOwn(u, 'deeper') ? toVenueList(u.deeper, 'underlying.deeper', 20, true) : { $: 'VNil' },
      };

    case 'instrument_index':
      if (!Object.hasOwn(u, 'constituents') || !Object.hasOwn(u, 'constituents_confirmed')) {
        throw new RangeError('underlying: instrument_index requires constituents and constituents_confirmed');
      }
      if (Object.hasOwn(u, 'immediate') || Object.hasOwn(u, 'deeper')) {
        throw new RangeError("underlying: kind 'instrument_index' must not set immediate or deeper");
      }
      return {
        $: 'InstrumentIndex',
        constituents: toVenueList(u.constituents, 'underlying.constituents', 2000, true),
        constituents_confirmed: assertBool(u.constituents_confirmed, 'underlying.constituents_confirmed'),
      };

    case 'basket':
      if (!Object.hasOwn(u, 'constituents')) {
        throw new RangeError('underlying.constituents: required for basket');
      }
      if (Object.hasOwn(u, 'immediate') || Object.hasOwn(u, 'deeper') || Object.hasOwn(u, 'constituents_confirmed')) {
        throw new RangeError("underlying: kind 'basket' must not set immediate, deeper, or constituents_confirmed");
      }
      return {
        $: 'Basket',
        constituents: toVenueList(u.constituents, 'underlying.constituents', 2000, true),
      };

    default:
      throw new RangeError(`underlying.kind: invalid value '${u.kind}'`);
  }
}

function mapTag(table, val, label) {
  if (!val || typeof val.$ !== 'string' || !Object.hasOwn(table, val.$)) {
    throw new RangeError(`internal error: unexpected ${label} tag`);
  }
  return table[val.$];
}

export function decide(facts) {
  assertObject(
    facts,
    'facts',
    ['trade_date', 'subject_to_uk_emir', 'uk_emir_reported_same_txn', 'direct', 'underlying', 'instrument_flags', 'firds'],
    INPUT_KEYS
  );

  const tradeDate = parseTradeDate(facts.trade_date);
  const flex = toOptionalBoolMap(
    facts.flexibility,
    DEFAULT_FLEXIBILITY,
    FLEX_KEYS,
    'flexibility',
    Object.hasOwn(facts, 'flexibility')
  );
  const readings = toOptionalBoolMap(
    facts.readings,
    DEFAULT_READINGS,
    READING_KEYS,
    'readings',
    Object.hasOwn(facts, 'readings')
  );
  const subjectToUkEmir = assertBool(facts.subject_to_uk_emir, 'subject_to_uk_emir');
  const ukEmirSameTxn = assertBool(facts.uk_emir_reported_same_txn, 'uk_emir_reported_same_txn');

  const dir = assertObject(facts.direct, 'direct', ['traded_or_admitted', 'admission_requested', 'totv_match']);
  const flags = assertObject(facts.instrument_flags, 'instrument_flags', [
    'is_fx_derivative',
    'is_crypto_derivative',
    'is_article_89_fractional_right',
    'fractional_ref_venues',
    'fractional_ref_admission_requested',
  ]);
  const firds = assertObject(facts.firds, 'firds', ['instrument_absent_t7', 'underlying_or_ref_absent_t7']);
  const underlying = toUnderlying(facts.underlying);

  const bendCase = {
    $: 'Case',
    context: {
      $: 'Context',
      trade_date: tradeDate,
      flexibility: { $: 'Flexibility', ...flex },
      subject_to_uk_emir: subjectToUkEmir,
      uk_emir_reported_same_txn: ukEmirSameTxn,
      readings: { $: 'Readings', ...readings },
    },
    flags: {
      $: 'InstrumentFlags',
      is_fx_derivative: assertBool(flags.is_fx_derivative, 'instrument_flags.is_fx_derivative'),
      is_crypto_derivative: assertBool(flags.is_crypto_derivative, 'instrument_flags.is_crypto_derivative'),
      is_article_89_fractional_right: assertBool(flags.is_article_89_fractional_right, 'instrument_flags.is_article_89_fractional_right'),
      fractional_ref_venues: toVenues(flags.fractional_ref_venues, 'instrument_flags.fractional_ref_venues'),
      fractional_ref_admission_requested: toVenues(
        flags.fractional_ref_admission_requested,
        'instrument_flags.fractional_ref_admission_requested'
      ),
    },
    direct: {
      $: 'DirectStatus',
      traded_or_admitted: toVenues(dir.traded_or_admitted, 'direct.traded_or_admitted'),
      admission_requested: toVenues(dir.admission_requested, 'direct.admission_requested'),
      totv_match: toVenues(dir.totv_match, 'direct.totv_match'),
    },
    underlying,
    firds: {
      $: 'FirdsAbsence',
      instrument_absent_t7: assertBool(firds.instrument_absent_t7, 'firds.instrument_absent_t7'),
      underlying_or_ref_absent_t7: assertBool(firds.underlying_or_ref_absent_t7, 'firds.underlying_or_ref_absent_t7'),
    },
  };

  const out = m.assess(bendCase);
  return {
    regime: mapTag(REGIME_MAP, out.regime, 'regime'),
    status: mapTag(STATUS_MAP, out.status, 'status'),
    basis: mapTag(BASIS_MAP, out.basis, 'basis'),
    immediate_underlying_only_applied: Boolean(out.immediate_underlying_only_applied),
    uk_emir_fx_gate_triggered: Boolean(out.uk_emir_fx_gate_triggered),
  };
}

export function run(facts) {
  return decide(facts);
}

const DOC_KEYS = new Set(['name', 'source', 'working', 'expect', 'expect_error', 'expect_refusal', 'reason', 'why', 'note', 'error']);

function stripDocKeys(defaults, item) {
  const out = structuredClone(defaults);
  for (const [k, v] of Object.entries(item)) {
    if (DOC_KEYS.has(k)) continue;
    if (isPlainObject(v) && isPlainObject(out[k]) && k !== 'underlying') {
      out[k] = { ...out[k], ...structuredClone(v) };
    } else {
      out[k] = structuredClone(v);
    }
  }
  return out;
}

if (globalThis.process?.argv?.[1]) {
  const { readFileSync, realpathSync } = await import('node:fs');
  const { fileURLToPath } = await import('node:url');
  const real = path => {
    try {
      return realpathSync(path);
    } catch {
      return null;
    }
  };
  const self = real(fileURLToPath(import.meta.url));
  if (self !== null && self === real(process.argv[1])) {
    const file = process.argv[2];
    if (!file) {
      console.error('usage: node run_model.mjs <facts.json | examples.json>');
      process.exit(2);
    }
    const raw = JSON.parse(readFileSync(file, 'utf8'));
    if (isPlainObject(raw) && Array.isArray(raw.cases)) {
      const defaults = isPlainObject(raw.defaults) ? raw.defaults : {};
      let failed = 0;
      for (const item of raw.cases) {
        const merged = stripDocKeys(defaults, item);
        const got = decide(merged);
        const exp = item.expect;
        const ok =
          got.regime === exp.regime &&
          got.status === exp.status &&
          got.basis === exp.basis &&
          got.immediate_underlying_only_applied === exp.immediate_underlying_only_applied &&
          got.uk_emir_fx_gate_triggered === exp.uk_emir_fx_gate_triggered;
        if (!ok) {
          failed++;
          console.error(`FAIL ${item.name ?? item.case ?? 'case'}:`, { got, expected: exp });
        }
        console.log(`${got.status} (${got.basis}, ${got.regime})\t${item.name}`);
      }
      for (const ref of raw.refusals ?? []) {
        const merged = stripDocKeys(defaults, ref);
        let rejected = false;
        try {
          decide(merged);
        } catch (err) {
          if (err instanceof RangeError) rejected = true;
        }
        if (!rejected) {
          failed++;
          console.error(`FAIL refusal ${ref.name ?? 'refusal'}: expected RangeError`);
        }
      }
      if (failed > 0) process.exit(1);
    } else {
      console.log(JSON.stringify(decide(raw), null, 2));
    }
  }
}
