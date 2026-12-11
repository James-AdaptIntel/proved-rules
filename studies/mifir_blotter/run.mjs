/**
 * CLI runner for offline 4-panel MiFIR transaction-reporting blotter analysis.
 * Evaluates unique blotter fact vectors via ../parallel.mjs (`runBatch`).
 */

import { mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { availableParallelism, cpus, tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { runBatch } from '../parallel.mjs';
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

function parseArgs(argv) {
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
      opts.size = Number.parseInt(next(), 10);
      if (!Number.isSafeInteger(opts.size) || opts.size < 1) throw new RangeError('--size must be >= 1');
    } else if (arg === '--seed') {
      opts.seed = Number.parseInt(next(), 10);
      if (!Number.isSafeInteger(opts.seed)) throw new RangeError('--seed must be an integer');
    } else if (arg === '--csv') {
      opts.csv = next();
    } else if (arg === '--export-csv') {
      opts.exportCsv = next();
    } else if (arg === '--as-of') {
      opts.asOf = next();
      if (!/^\d{4}-\d{2}-\d{2}$/.test(opts.asOf)) throw new RangeError('--as-of must be YYYY-MM-DD');
    } else if (arg === '--flex-eu-only') {
      const val = argv[i + 1] && !argv[i + 1].startsWith('--') ? next() : 'true';
      opts.flexEuOnly = parseBoolArg(val, arg);
    } else if (arg === '--flex-fx') {
      const val = argv[i + 1] && !argv[i + 1].startsWith('--') ? next() : 'true';
      opts.flexFx = parseBoolArg(val, arg);
    } else if (arg === '--flex-index-over-reporting') {
      const val = argv[i + 1] && !argv[i + 1].startsWith('--') ? next() : 'true';
      opts.flexIndexOverReporting = parseBoolArg(val, arg);
    } else if (arg === '--cores') {
      const rawCores = next();
      if (rawCores === 'all') {
        opts.cores = Math.max(1, availableParallelism ? availableParallelism() : cpus().length);
      } else {
        opts.cores = Number.parseInt(rawCores, 10);
        if (!Number.isSafeInteger(opts.cores) || opts.cores < 1) throw new RangeError('--cores must be >= 1 or all');
      }
    } else if (arg === '--out') {
      opts.outDir = next();
    } else {
      throw new RangeError(`Unknown option: ${arg}`);
    }
  }

  if (!opts.synthetic && !opts.csv) {
    throw new RangeError('Pass either --synthetic or --csv <path>');
  }
  return opts;
}

export async function runBlotterScan(opts) {
  const rows = opts.synthetic
    ? generateSyntheticBlotter(opts.size, opts.seed)
    : parseBlotterCsv(readFileSync(resolve(opts.csv), 'utf8'));

  if (opts.exportCsv) {
    writeFileSync(resolve(opts.exportCsv), serializeBlotterCsv(rows), 'utf8');
  }

  const panel1Flexibility = {
    eu_only: opts.flexEuOnly,
    fx: opts.flexFx,
    index_over_reporting: opts.flexIndexOverReporting,
  };

  const { uniqueFacts, rowSpecs } = buildEvaluationRequests(rows, {
    asOfDate: opts.asOf,
    panel1Flexibility,
  });

  const keys = [...uniqueFacts.keys()];
  const answerByKey = new Map();
  let batchMeta = { seconds: 0, cores: opts.cores };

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

  const report = analyzeEvaluatedRows(rows, rowSpecs, answerByKey, { asOfDate: opts.asOf });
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
