/**
 * CLI runner for offline 4-panel MiFIR transaction-reporting blotter analysis.
 * Evaluates unique blotter fact vectors via ../parallel.mjs (`runBatch`).
 */

import { once } from 'node:events';
import {
  createReadStream,
  createWriteStream,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  realpathSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { availableParallelism, cpus, tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { runBatch } from '../parallel.mjs';
import { DEFAULT_READINGS } from '../../rules/uk_transaction_reporting_scope/run_model.mjs';
import {
  CSV_COLUMNS,
  DEFAULT_AS_OF_DATE,
  ENRICHMENT_HOLDS_CSV_COLS,
  EXCEPTIONS_CSV_COLS,
  MAR14_COMMENCEMENT_DATE,
  PROJECTION_RETESTS_CSV_COLS,
  READING_DIFFERENCES_CSV_COLS,
  buildEvaluationRequests,
  createCsvRecordFeeder,
  createOnlineAggregator,
  createSyntheticBlotterStream,
  formatCsvRows,
  formatEnrichmentHoldsCsv,
  formatExceptionsCsv,
  formatProjectionRetestsCsv,
  formatReadingDifferencesCsv,
  formatSummaryMd,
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

const DEFAULT_CHUNK_SIZE = 2000;
const DEFAULT_MAX_FACT_CACHE = 50000;

function setBoundedCache(cache, key, value, maxSize) {
  if (cache.has(key)) {
    cache.delete(key);
  } else if (cache.size >= maxSize) {
    const oldestKey = cache.keys().next().value;
    if (oldestKey !== undefined) cache.delete(oldestKey);
  }
  cache.set(key, value);
}

async function writeChunk(stream, text) {
  if (!text) return;
  if (!stream.write(text)) {
    await once(stream, 'drain');
  }
}

function closeStream(stream) {
  return new Promise((resolveStream, rejectStream) => {
    stream.on('error', rejectStream);
    stream.end(resolveStream);
  });
}

export async function runBlotterScan(opts) {
  const asOfDate = validateCalendarDate(opts.asOf ?? DEFAULT_AS_OF_DATE, '--as-of');
  const effectiveReadings = opts.readings
    ? normalizeReadingsOverrides(opts.readings)
    : { ...DEFAULT_READINGS };
  const chunkSize = Math.max(1, opts.chunkSize ?? DEFAULT_CHUNK_SIZE);
  const maxFactCache = Math.max(1, opts.maxFactCache ?? DEFAULT_MAX_FACT_CACHE);

  const panel1Flexibility = {
    eu_only: Boolean(opts.flexEuOnly),
    fx: Boolean(opts.flexFx),
    index_over_reporting: Boolean(opts.flexIndexOverReporting),
  };

  const streamExports = Boolean(opts.outDir) && opts.streamExports !== false;
  const aggregator = createOnlineAggregator({
    asOfDate,
    readings: effectiveReadings,
    panel1Flexibility,
    collectDecisionRecords: Boolean(opts.collectDecisionRecords),
    streamExports,
  });

  const answerByKey = new Map();
  let totalSeconds = 0;
  let exportStream = null;
  let exportHeaderWritten = false;
  let outStreams = null;
  const outDirResolved = opts.outDir ? resolve(opts.outDir) : null;

  if (opts.exportCsv) {
    exportStream = createWriteStream(resolve(opts.exportCsv), { encoding: 'utf8' });
    await writeChunk(exportStream, `${CSV_COLUMNS.join(',')}\n`);
    exportHeaderWritten = true;
  }

  if (outDirResolved) {
    mkdirSync(outDirResolved, { recursive: true });
    outStreams = {
      exceptions: createWriteStream(join(outDirResolved, 'exceptions.csv'), { encoding: 'utf8' }),
      readingDifferences: createWriteStream(join(outDirResolved, 'reading-differences.csv'), { encoding: 'utf8' }),
      enrichmentHolds: createWriteStream(join(outDirResolved, 'enrichment-holds.csv'), { encoding: 'utf8' }),
      projectionRetests: createWriteStream(join(outDirResolved, 'projection-retests.csv'), { encoding: 'utf8' }),
    };
    await writeChunk(outStreams.exceptions, `${EXCEPTIONS_CSV_COLS.join(',')}\n`);
    await writeChunk(outStreams.readingDifferences, `${READING_DIFFERENCES_CSV_COLS.join(',')}\n`);
    await writeChunk(outStreams.enrichmentHolds, `${ENRICHMENT_HOLDS_CSV_COLS.join(',')}\n`);
    await writeChunk(outStreams.projectionRetests, `${PROJECTION_RETESTS_CSV_COLS.join(',')}\n`);
  }

  const scratch = mkdtempSync(join(tmpdir(), 'mifir-blotter-'));
  let chunkIndex = 0;

  async function processChunk(chunkRows) {
    if (chunkRows.length === 0) return;
    if (exportStream) {
      const fullCsv = serializeBlotterCsv(chunkRows);
      const bodyStart = fullCsv.indexOf('\n');
      if (bodyStart !== -1 && bodyStart + 1 < fullCsv.length) {
        await writeChunk(exportStream, fullCsv.slice(bodyStart + 1));
      } else if (!exportHeaderWritten) {
        await writeChunk(exportStream, fullCsv);
        exportHeaderWritten = true;
      }
    }

    const { uniqueFacts, rowSpecs } = buildEvaluationRequests(chunkRows, {
      asOfDate,
      panel1Flexibility,
      readings: effectiveReadings,
    });

    const missingKeys = [];
    const chunkAnswers = new Map();
    for (const k of uniqueFacts.keys()) {
      const cached = answerByKey.get(k);
      if (cached !== undefined) {
        chunkAnswers.set(k, cached);
      } else {
        missingKeys.push(k);
      }
    }

    if (missingKeys.length > 0) {
      const inJsonl = join(scratch, `in-${chunkIndex}.jsonl`);
      const outJsonl = join(scratch, `out-${chunkIndex}.jsonl`);
      chunkIndex += 1;
      const payload = missingKeys
        .map((k, idx) => JSON.stringify({ ...uniqueFacts.get(k), id: String(idx) }))
        .join('\n');
      writeFileSync(inJsonl, `${payload}\n`, 'utf8');

      const chunkMeta = await runBatch('uk_transaction_reporting_scope', inJsonl, outJsonl, {
        cores: opts.cores,
      });
      totalSeconds += chunkMeta.seconds;

      const outLines = readFileSync(outJsonl, 'utf8').split('\n').filter(Boolean);
      if (outLines.length !== missingKeys.length) {
        throw new Error(`Expected ${missingKeys.length} batch results, got ${outLines.length}`);
      }
      for (const line of outLines) {
        const rec = JSON.parse(line);
        if (!rec.answer) {
          throw new Error(`Batch refused/errored on record ${rec.id}: ${JSON.stringify(rec)}`);
        }
        const keyIdx = Number.parseInt(rec.id, 10);
        const key = missingKeys[keyIdx];
        chunkAnswers.set(key, rec.answer);
        setBoundedCache(answerByKey, key, rec.answer, maxFactCache);
      }
    }

    const chunkExports = aggregator.ingestChunk(chunkRows, rowSpecs, chunkAnswers);
    if (outStreams) {
      await writeChunk(
        outStreams.exceptions,
        formatCsvRows(chunkExports.chunkExceptions, EXCEPTIONS_CSV_COLS, { includeHeader: false }),
      );
      await writeChunk(
        outStreams.readingDifferences,
        formatCsvRows(chunkExports.chunkReadingDiffs, READING_DIFFERENCES_CSV_COLS, { includeHeader: false }),
      );
      await writeChunk(
        outStreams.enrichmentHolds,
        formatCsvRows(chunkExports.chunkEnrichmentHolds, ENRICHMENT_HOLDS_CSV_COLS, { includeHeader: false }),
      );
      await writeChunk(
        outStreams.projectionRetests,
        formatCsvRows(chunkExports.chunkProjectionRetests, PROJECTION_RETESTS_CSV_COLS, { includeHeader: false }),
      );
    }
  }

  try {
    if (opts.synthetic) {
      const stream = createSyntheticBlotterStream(opts.size, opts.seed);
      while (true) {
        const chunk = stream.nextChunk(chunkSize);
        if (chunk.length === 0) break;
        await processChunk(chunk);
      }
    } else {
      let pendingRows = [];
      const feeder = createCsvRecordFeeder({
        onRow(normalized) {
          pendingRows.push(normalized);
        },
      });
      const readStream = createReadStream(resolve(opts.csv), {
        encoding: 'utf8',
        highWaterMark: 64 * 1024,
      });
      for await (const textChunk of readStream) {
        feeder.push(textChunk);
        if (pendingRows.length >= chunkSize) {
          const toProcess = pendingRows;
          pendingRows = [];
          await processChunk(toProcess);
        }
      }
      feeder.flush();
      if (pendingRows.length > 0) {
        await processChunk(pendingRows);
      }
    }
  } finally {
    rmSync(scratch, { recursive: true, force: true });
    if (exportStream) await closeStream(exportStream);
    if (outStreams) {
      await Promise.all([
        closeStream(outStreams.exceptions),
        closeStream(outStreams.readingDifferences),
        closeStream(outStreams.enrichmentHolds),
        closeStream(outStreams.projectionRetests),
      ]);
    }
  }

  const batchMeta = { seconds: totalSeconds, cores: opts.cores ?? 1 };
  const report = aggregator.finalize();
  const summaryMd = formatSummaryMd(report, batchMeta);
  const exceptionsCsv = streamExports ? null : formatExceptionsCsv(report.exceptions);
  const readingDifferencesCsv = streamExports ? null : formatReadingDifferencesCsv(report.reading_differences);
  const enrichmentHoldsCsv = streamExports ? null : formatEnrichmentHoldsCsv(report.enrichment_holds);
  const projectionRetestsCsv = streamExports ? null : formatProjectionRetestsCsv(report.projection_retests);

  const generatedAt = new Date().toISOString();
  const manifestJson = {
    schema_version: '1.0',
    run_id: `blotter-${generatedAt.replace(/[:.]/g, '-')}`,
    generated_at_utc: generatedAt,
    input_mode: opts.synthetic ? 'synthetic' : 'csv',
    ...(opts.synthetic ? { size: opts.size, seed: opts.seed } : { csv: resolve(opts.csv) }),
    as_of_date: asOfDate,
    target_date: MAR14_COMMENCEMENT_DATE,
    panel1_flexibility: panel1Flexibility,
    readings: effectiveReadings,
    total_rows: report.total_rows,
    panel1: report.panel1,
    panel2: report.panel2,
    panel3: report.panel3,
    exports: [
      'summary.md',
      'exceptions.csv',
      'reading-differences.csv',
      'enrichment-holds.csv',
      'projection-retests.csv',
      'manifest.json',
    ],
  };

  if (outDirResolved) {
    writeFileSync(join(outDirResolved, 'summary.md'), summaryMd, 'utf8');
    writeFileSync(join(outDirResolved, 'manifest.json'), `${JSON.stringify(manifestJson, null, 2)}\n`, 'utf8');
  }

  return {
    report,
    summaryMd,
    exceptionsCsv,
    readingDifferencesCsv,
    enrichmentHoldsCsv,
    projectionRetestsCsv,
    manifestJson,
    batchMeta,
  };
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
