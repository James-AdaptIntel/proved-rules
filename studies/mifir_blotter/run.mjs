/**
 * CLI runner for offline 4-panel MiFIR transaction-reporting blotter analysis.
 * Evaluates unique blotter fact vectors via ../parallel.mjs (`runBatch`).
 */

import { mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { availableParallelism, cpus, tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { runBatch } from '../parallel.mjs';
import { DEFAULT_READINGS } from '../../rules/uk_transaction_reporting_scope/run_model.mjs';
import {
  DEFAULT_AS_OF_DATE,
  analyzeEvaluatedRows,
  buildEvaluationRequests,
  formatExceptionsCsv,
  formatSummaryMd,
  generateSyntheticBlotter,
  parseBlotterCsv,
  serializeBlotterCsv,
} from './blotter.mjs';

function parseBoolArg(val, flag) {
  if (val === undefined || val === 'true') return true;
  if (val === 'false') return false;
  throw new RangeError(`${flag}: expected true/false, got "${val}"`);
}

function parseStrictIntArg(raw, flag, { allowNegative = false, min = Number.MIN_SAFE_INTEGER } = {}) {
  const s = String(raw ?? '').trim();
  const re = allowNegative ? /^-?\d+$/ : /^\d+$/;
  if (!re.test(s)) {
    throw new RangeError(`${flag}: expected integer, got "${raw}"`);
  }
  const n = Number(s);
  if (!Number.isSafeInteger(n) || n < min) {
    throw new RangeError(`${flag}: expected integer >= ${min}, got "${raw}"`);
  }
  return n;
}

export function validateCalendarDate(isoDate, flag = 'date') {
  const s = String(isoDate ?? '').trim();
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(s);
  if (!m) {
    throw new RangeError(`${flag} must be YYYY-MM-DD, got "${isoDate}"`);
  }
  const y = Number(m[1]);
  const mo = Number(m[2]);
  const d = Number(m[3]);
  const utc = new Date(Date.UTC(y, mo - 1, d));
  if (
    !Number.isFinite(utc.getTime()) ||
    utc.toISOString().slice(0, 10) !== s
  ) {
    throw new RangeError(`${flag} is not a valid calendar date: "${isoDate}"`);
  }
  if (s < '2021-01-01' || s > '2199-12-31') {
    throw new RangeError(`${flag} must be within 2021-01-01..2199-12-31, got "${s}"`);
  }
  return s;
}

function normalizeReadingsOverrides(rawObj) {
  if (rawObj === null || typeof rawObj !== 'object' || Array.isArray(rawObj)) {
    throw new RangeError('--readings-json must decode to a JSON object mapping reading keys to booleans');
  }
  const out = { ...DEFAULT_READINGS };
  for (const [k, v] of Object.entries(rawObj)) {
    if (!Object.hasOwn(DEFAULT_READINGS, k)) {
      throw new RangeError(`--readings-json: unknown reading key "${k}"`);
    }
    if (typeof v !== 'boolean') {
      throw new RangeError(`--readings-json: "${k}" must be a boolean, got ${typeof v}`);
    }
    out[k] = v;
  }
  return out;
}

function parseReadingsJsonArg(raw) {
  const s = String(raw ?? '').trim();
  let parsed;
  if (s.startsWith('{')) {
    try {
      parsed = JSON.parse(s);
    } catch (err) {
      throw new RangeError(`--readings-json: invalid JSON string (${err.message})`);
    }
  } else {
    let text;
    try {
      text = readFileSync(resolve(s), 'utf8');
    } catch (err) {
      throw new RangeError(`--readings-json: failed to read "${s}" (${err.message})`);
    }
    try {
      parsed = JSON.parse(text);
    } catch (err) {
      throw new RangeError(`--readings-json: invalid JSON in "${s}" (${err.message})`);
    }
  }
  return normalizeReadingsOverrides(parsed);
}

export function parseArgs(argv) {
  const opts = {
    synthetic: false,
    size: 1000,
    seed: 2026,
    csv: null,
    exportCsv: null,
    asOf: DEFAULT_AS_OF_DATE,
    flexEuOnly: false,
    flexFx: false,
    flexIndexOverReporting: false,
    readings: { ...DEFAULT_READINGS },
    cores: 1,
    outDir: null,
  };

  for (let i = 2; i < argv.length; i++) {
    const arg = argv[i];
    const next = () => {
      if (i + 1 >= argv.length) throw new RangeError(`Missing value for ${arg}`);
      i += 1;
      return argv[i];
    };
    if (arg === '--synthetic') {
      opts.synthetic = true;
    } else if (arg === '--size') {
      opts.size = parseStrictIntArg(next(), '--size', { min: 1 });
    } else if (arg === '--seed') {
      opts.seed = parseStrictIntArg(next(), '--seed', { allowNegative: true });
    } else if (arg === '--csv') {
      opts.csv = next();
    } else if (arg === '--export-csv') {
      opts.exportCsv = next();
    } else if (arg === '--as-of') {
      opts.asOf = validateCalendarDate(next(), '--as-of');
    } else if (arg === '--flex-eu-only') {
      const val = argv[i + 1] && !argv[i + 1].startsWith('--') ? next() : 'true';
      opts.flexEuOnly = parseBoolArg(val, arg);
    } else if (arg === '--flex-fx') {
      const val = argv[i + 1] && !argv[i + 1].startsWith('--') ? next() : 'true';
      opts.flexFx = parseBoolArg(val, arg);
    } else if (arg === '--flex-index-over-reporting') {
      const val = argv[i + 1] && !argv[i + 1].startsWith('--') ? next() : 'true';
      opts.flexIndexOverReporting = parseBoolArg(val, arg);
    } else if (arg === '--readings-json') {
      opts.readings = parseReadingsJsonArg(next());
    } else if (arg === '--cores') {
      const rawCores = next();
      if (rawCores === 'all') {
        opts.cores = Math.max(1, availableParallelism ? availableParallelism() : cpus().length);
      } else {
        opts.cores = parseStrictIntArg(rawCores, '--cores', { min: 1 });
      }
    } else if (arg === '--out') {
      opts.outDir = next();
    } else {
      throw new RangeError(`Unknown option: ${arg}`);
    }
  }

  if (opts.synthetic && opts.csv) {
    throw new RangeError('Pass either --synthetic or --csv <path>, not both');
  }
  if (!opts.synthetic && !opts.csv) {
    throw new RangeError('Pass either --synthetic or --csv <path>');
  }
  return opts;
}

export async function runBlotterScan(opts) {
  const asOfDate = validateCalendarDate(opts.asOf ?? DEFAULT_AS_OF_DATE, '--as-of');
  const effectiveReadings = opts.readings
    ? normalizeReadingsOverrides(opts.readings)
    : { ...DEFAULT_READINGS };

  const rows = opts.synthetic
    ? generateSyntheticBlotter(opts.size, opts.seed)
    : parseBlotterCsv(readFileSync(resolve(opts.csv), 'utf8'));

  if (opts.exportCsv) {
    writeFileSync(resolve(opts.exportCsv), serializeBlotterCsv(rows), 'utf8');
  }

  const panel1Flexibility = {
    eu_only: Boolean(opts.flexEuOnly),
    fx: Boolean(opts.flexFx),
    index_over_reporting: Boolean(opts.flexIndexOverReporting),
  };

  const { uniqueFacts, rowSpecs } = buildEvaluationRequests(rows, {
    asOfDate,
    panel1Flexibility,
    readings: effectiveReadings,
  });

  const keys = [...uniqueFacts.keys()];
  const answerByKey = new Map();
  let batchMeta = { seconds: 0, cores: opts.cores ?? 1 };

  if (keys.length > 0) {
    const scratch = mkdtempSync(join(tmpdir(), 'mifir-blotter-'));
    try {
      const inJsonl = join(scratch, 'in.jsonl');
      const outJsonl = join(scratch, 'out.jsonl');
      const payload = keys
        .map((k, idx) => JSON.stringify({ ...uniqueFacts.get(k), id: String(idx) }))
        .join('\n');
      writeFileSync(inJsonl, `${payload}\n`, 'utf8');

      batchMeta = await runBatch('uk_transaction_reporting_scope', inJsonl, outJsonl, {
        cores: opts.cores,
      });

      const outLines = readFileSync(outJsonl, 'utf8').split('\n').filter(Boolean);
      if (outLines.length !== keys.length) {
        throw new Error(`Expected ${keys.length} batch results, got ${outLines.length}`);
      }
      for (const line of outLines) {
        const rec = JSON.parse(line);
        if (!rec.answer) {
          throw new Error(`Batch refused/errored on record ${rec.id}: ${JSON.stringify(rec)}`);
        }
        const keyIdx = Number.parseInt(rec.id, 10);
        answerByKey.set(keys[keyIdx], rec.answer);
      }
    } finally {
      rmSync(scratch, { recursive: true, force: true });
    }
  }

  const report = analyzeEvaluatedRows(rows, rowSpecs, answerByKey, {
    asOfDate,
    readings: effectiveReadings,
    panel1Flexibility,
  });
  const summaryMd = formatSummaryMd(report, batchMeta);
  const exceptionsCsv = formatExceptionsCsv(report.exceptions);

  if (opts.outDir) {
    const out = resolve(opts.outDir);
    mkdirSync(out, { recursive: true });
    writeFileSync(join(out, 'summary.md'), summaryMd, 'utf8');
    writeFileSync(join(out, 'exceptions.csv'), exceptionsCsv, 'utf8');
  }

  return { report, summaryMd, exceptionsCsv, batchMeta };
}

const isMain = (() => {
  if (!globalThis.process?.argv?.[1]) return false;
  try {
    return realpathSync(process.argv[1]) === realpathSync(fileURLToPath(import.meta.url));
  } catch {
    return false;
  }
})();
if (isMain) {
  const opts = parseArgs(process.argv);
  const { summaryMd } = await runBlotterScan(opts);
  process.stdout.write(summaryMd);
}
