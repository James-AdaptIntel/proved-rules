// Runs records through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for pytest
//
// Nothing here needs Node until the command-line part at the foot, so the same file runs
// in a browser.
import model from './eu_record_disposition.mjs';

const refuse = text => {
  throw new RangeError(text);
};

const deepFreeze = obj => {
  if (obj && typeof obj === 'object') {
    Object.freeze(obj);
    for (const v of Object.values(obj)) deepFreeze(v);
  }
  return obj;
};

// The built module holds whole numbers up to 2^48 - 1 and compares them without addition.
export const LARGEST_YEARS = 2 ** 48 - 1;

export const VERDICTS = Object.freeze([
  'HOLD_SUSPEND_DISPOSAL',
  'RETAIN_ACTIVE',
  'APPRAISAL_REQUIRED',
  'ARCHIVE_RETAIN_INTERNAL',
  'ARCHIVE_REVIEW_REQUIRED',
  'ARCHIVE_WITHHOLD_EXCEPTION',
  'ARCHIVE_PARTIAL_ACCESS_COPY',
  'ARCHIVE_OPEN_DEPOSIT_HAEU',
  'REVIEW_PERIODIC_1725',
  'DELETE_REQUIRED_1725',
  'DISPOSE_STANDARD',
]);

export const APPRAISALS = Object.freeze([
  'unappraised',
  'not_selected',
  'selected',
]);

export const CLEARANCES = Object.freeze([
  'review_pending',
  'blocked_exception',
  'partial_redaction_required',
  'cleared',
]);

// Each open reading switch: its permitted values, default reading first.
export const READING_OPTIONS = deepFreeze({
  holds_block_public_opening: ['suspend_opening', 'allow_opening_except_art20'],
  expiry_requires_erasure: ['mandatory_erasure', 'periodic_review'],
  open_file_blocks_archival_opening: ['require_closure', 'creation_date_clock'],
  archive_wait_for_retention: ['immediate_on_closure', 'after_retention_window'],
});

export const DEFAULT_READINGS = Object.freeze(
  Object.fromEntries(Object.entries(READING_OPTIONS).map(([k, [def]]) => [k, def])),
);

const VERDICT_MAP = Object.assign(Object.create(null), {
  HoldSuspendDisposal: 'HOLD_SUSPEND_DISPOSAL',
  RetainActive: 'RETAIN_ACTIVE',
  AppraisalRequired: 'APPRAISAL_REQUIRED',
  ArchiveRetainInternal: 'ARCHIVE_RETAIN_INTERNAL',
  ArchiveReviewRequired: 'ARCHIVE_REVIEW_REQUIRED',
  ArchiveWithholdException: 'ARCHIVE_WITHHOLD_EXCEPTION',
  ArchivePartialAccessCopy: 'ARCHIVE_PARTIAL_ACCESS_COPY',
  ArchiveOpenDepositHaeu: 'ARCHIVE_OPEN_DEPOSIT_HAEU',
  ReviewPeriodic1725: 'REVIEW_PERIODIC_1725',
  DeleteRequired1725: 'DELETE_REQUIRED_1725',
  DisposeStandard: 'DISPOSE_STANDARD',
});

const APPRAISAL_MAP = Object.assign(Object.create(null), {
  unappraised: { $: 'Unappraised' },
  not_selected: { $: 'NotSelected' },
  selected: { $: 'SelectedArchive' },
});

const CLEARANCE_MAP = Object.assign(Object.create(null), {
  review_pending: { $: 'ReviewPending' },
  blocked_exception: { $: 'BlockedException' },
  partial_redaction_required: { $: 'PartialRedactionRequired' },
  cleared: { $: 'ClearedForOpening' },
});

const KEYS = Object.freeze([
  'contains_personal_data',
  'trigger_closed',
  'retention_years',
  'elapsed_years',
  'hold_eca_audit',
  'hold_olaf_investigation',
  'hold_legal_claim',
  'hold_art20_restriction',
  'appraisal',
  'years_since_archival_origin',
  'clearance',
]);

const OPTIONAL_KEYS = Object.freeze([...KEYS, 'readings']);

const isPlainObject = v => {
  if (typeof v !== 'object' || v === null || Array.isArray(v)) return false;
  const proto = Object.getPrototypeOf(v);
  return proto === Object.prototype || proto === null;
};

const only = (object, requiredNames, allowedNames, what) => {
  if (!isPlainObject(object)) refuse(`${what} must be a plain object`);
  for (const key of Object.keys(object)) {
    if (!allowedNames.includes(key)) refuse(`${key} is not one of the facts of ${what}`);
  }
  for (const name of requiredNames) {
    if (!Object.hasOwn(object, name)) refuse(`${what} must give ${name}`);
  }
};

const yesOrNo = (value, name) => {
  if (typeof value !== 'boolean') refuse(`${name} must be true or false`);
  return value;
};

const years = (value, name) => {
  if (Object.is(value, -0)) refuse(`${name} must be a whole number of years, 0 or more`);
  if (!Number.isSafeInteger(value) || value < 0) refuse(`${name} must be a whole number of years, 0 or more`);
  if (value > LARGEST_YEARS) refuse(`${name} must be no more than ${LARGEST_YEARS}`);
  return value;
};

const oneOf = (value, allowed, map, name) => {
  if (typeof value !== 'string' || !allowed.includes(value)) {
    refuse(`${name} must be one of: ${allowed.join(', ')}`);
  }
  return map[value];
};

const parseReadings = raw => {
  if (raw === undefined) return DEFAULT_READINGS;
  only(raw, [], Object.keys(READING_OPTIONS), 'readings');
  const merged = { ...DEFAULT_READINGS };
  for (const key of Object.keys(raw)) {
    const val = raw[key];
    const allowed = READING_OPTIONS[key];
    if (!allowed.includes(val)) {
      refuse(`readings.${key} must be one of: ${allowed.join(', ')}`);
    }
    merged[key] = val;
  }
  return merged;
};

export function decide(facts) {
  only(facts, KEYS, OPTIONAL_KEYS, 'a record');
  const r = parseReadings(Object.hasOwn(facts, 'readings') ? facts.readings : undefined);
  const containsPersonalData = yesOrNo(facts.contains_personal_data, 'contains_personal_data');
  const holdArt20 = yesOrNo(facts.hold_art20_restriction, 'hold_art20_restriction');
  if (holdArt20 && !containsPersonalData) {
    refuse('hold_art20_restriction requires contains_personal_data to be true (Regulation (EU) 2018/1725 Article 2(1))');
  }

  const verdict = model['disposition_with'](
    {
      $: 'Readings',
      holds_block_public_opening: r.holds_block_public_opening === 'suspend_opening',
      expiry_requires_erasure: r.expiry_requires_erasure === 'mandatory_erasure',
      open_file_blocks_archival_opening: r.open_file_blocks_archival_opening === 'require_closure',
      archive_wait_for_retention: r.archive_wait_for_retention === 'after_retention_window',
    },
    {
      $: 'Record',
      contains_personal_data: containsPersonalData,
      trigger_closed: yesOrNo(facts.trigger_closed, 'trigger_closed'),
      retention_years: years(facts.retention_years, 'retention_years'),
      elapsed_years: years(facts.elapsed_years, 'elapsed_years'),
      holds: {
        $: 'Holds',
        eca_audit: yesOrNo(facts.hold_eca_audit, 'hold_eca_audit'),
        olaf_investigation: yesOrNo(facts.hold_olaf_investigation, 'hold_olaf_investigation'),
        legal_claim: yesOrNo(facts.hold_legal_claim, 'hold_legal_claim'),
        art20_restriction: holdArt20,
      },
      appraisal: oneOf(facts.appraisal, APPRAISALS, APPRAISAL_MAP, 'appraisal'),
      years_since_archival_origin: years(facts.years_since_archival_origin, 'years_since_archival_origin'),
      clearance: oneOf(facts.clearance, CLEARANCES, CLEARANCE_MAP, 'clearance'),
    },
  );
  const tag = verdict?.$;
  const mapped = typeof tag === 'string' && Object.hasOwn(VERDICT_MAP, tag) ? VERDICT_MAP[tag] : undefined;
  if (!mapped) throw new Error(`unexpected verdict tag: ${tag}`);
  return mapped;
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = facts => ({ verdict: decide(facts) });

const extractExampleFacts = c => {
  const out = Object.fromEntries(KEYS.map(k => [k, c[k]]));
  if (Object.hasOwn(c, 'readings')) out.readings = c.readings;
  return out;
};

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
    if (process.argv[2]) {
      for (const c of JSON.parse(readFileSync(process.argv[2], 'utf8')).cases) {
        console.log(`${decide(extractExampleFacts(c))}\t${c.name}`);
      }
    } else {
      const cases = JSON.parse(readFileSync(0, 'utf8'));
      process.stdout.write(JSON.stringify(cases.map(c => decide(c))));
    }
  }
}
