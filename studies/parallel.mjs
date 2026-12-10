// A file of cases through lib/batch.mjs on one core or on several, with the same answers.
//
//   import { runBatch } from '../parallel.mjs';
//   const { seconds, preamble, cores } = await runBatch('app_scam_scope', 'in.jsonl', 'out.jsonl', { cores: 4 });
//
// With one core this is `node lib/batch.mjs <rule> < input > output`, one child process.
// With N cores the input's lines are cut into N runs of lines that follow one another, of
// near-equal length; N child processes of lib/batch.mjs are run at once, one for each run;
// and their outputs are joined in the input's order, each record's "line" renumbered to its
// line in the whole input. The joined file is byte for byte what one process writes.
//
// To keep that so, lines are cut where the batch runner itself sees them end (readline:
// \n, \r\n, a \r alone, U+2028 and U+2029), blank lines are counted though they give no
// record, and no run but the first starts at a line beginning with a byte order mark, which
// the runner takes off the first line of its input only.
//
// Returns { seconds, preamble, cores }: the wall time from the start of the first child to
// the end of the last (cutting the input and joining the outputs are not in it); the batch
// runner's preamble (its error output before the closing count line), which every child
// must give alike; and the number of child processes run, which is fewer than asked where
// the input has fewer lines. Throws if a child stops with any status but 0: lib/batch.mjs
// gives 1 when a line failed in the library and 2 when it could not start.
import { spawn } from 'node:child_process';
import { closeSync, fstatSync, mkdtempSync, openSync, readSync, rmSync, writeSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = fileURLToPath(new URL('../', import.meta.url));
const BATCH = join(ROOT, 'lib', 'batch.mjs');
const CHUNK = 1 << 20;
const COUNT_LINE = /^\d+ answered, \d+ refused, \d+ failed, in [\d.]+ seconds\.$/;

// One child of lib/batch.mjs reading the file `from` and writing the file `to`. Resolves to
// { status, signal, stderr, finished } once it has stopped.
function child(rule, from, to) {
  const input = openSync(from, 'r');
  const output = openSync(to, 'w');
  try {
    const running = spawn(process.execPath, [BATCH, rule], { cwd: ROOT, stdio: [input, output, 'pipe'] });
    const errors = [];
    running.stderr.on('data', data => errors.push(data));
    return new Promise((resolve, reject) => {
      running.on('error', reject);
      running.on('close', (status, signal) => resolve({
        status, signal, stderr: Buffer.concat(errors).toString('utf8'), finished: performance.now(),
      }));
    });
  } finally {
    // The child has its own copies of the two files once spawned.
    closeSync(input);
    closeSync(output);
  }
}

// The error output before the count line the runner writes last.
function preambleOf(stderr) {
  const lines = stderr.split('\n');
  while (lines.length && lines.at(-1) === '') lines.pop();
  if (lines.length && COUNT_LINE.test(lines.at(-1))) lines.pop();
  return lines.join('\n');
}

// Each chunk of a file in turn, as [buffer, offset of its first byte], until the end.
function* chunks(fd) {
  const buffer = Buffer.allocUnsafe(CHUNK);
  let at = 0;
  for (;;) {
    const n = readSync(fd, buffer, 0, CHUNK, at);
    if (n === 0) return;
    yield [buffer.subarray(0, n), at];
    at += n;
  }
}

// The byte offset just past the end of every line of the file, as readline counts lines.
function lineEnds(fd, size) {
  const ends = [];
  let returnAt = -1; // a \r seen, waiting to know whether a \n follows it
  let e2 = -1; // where the bytes E2 80 began, for U+2028 (E2 80 A8) and U+2029 (E2 80 A9)
  let state = 0; // 0: nothing; 1: E2 seen; 2: E2 80 seen
  for (const [buffer, base] of chunks(fd)) {
    for (let i = 0; i < buffer.length; i++) {
      const byte = buffer[i];
      const at = base + i;
      if (returnAt >= 0) {
        if (byte === 0x0a) {
          ends.push(at + 1);
          returnAt = -1;
          state = 0;
          continue;
        }
        ends.push(returnAt + 1);
        returnAt = -1;
      }
      if (byte === 0x0a) {
        ends.push(at + 1);
        state = 0;
      } else if (byte === 0x0d) {
        returnAt = at;
        state = 0;
      } else if (byte === 0xe2) {
        state = 1;
        e2 = at;
      } else if (state === 1 && byte === 0x80) {
        state = 2;
      } else if (state === 2 && (byte === 0xa8 || byte === 0xa9)) {
        ends.push(e2 + 3);
        state = 0;
      } else {
        state = 0;
      }
    }
  }
  if (returnAt >= 0) ends.push(returnAt + 1);
  if ((ends.at(-1) ?? 0) < size) ends.push(size);
  return ends;
}

// Whether the line starting at byte `at` starts with a byte order mark.
function markAt(fd, at) {
  const three = Buffer.alloc(3);
  return readSync(fd, three, 0, 3, at) === 3 && three[0] === 0xef && three[1] === 0xbb && three[2] === 0xbf;
}

// Copies bytes [from, to) of one file into a new file.
function copyRange(fd, from, to, path) {
  const out = openSync(path, 'w');
  try {
    const buffer = Buffer.allocUnsafe(CHUNK);
    for (let at = from; at < to;) {
      const n = readSync(fd, buffer, 0, Math.min(CHUNK, to - at), at);
      if (n === 0) throw new Error(`the input ended early, at byte ${at}`);
      writeSync(out, buffer, 0, n);
      at += n;
    }
  } finally {
    closeSync(out);
  }
}

const PREFIX = Buffer.from('{"line":');

// One record with its line number moved on by `offset`.
function renumbered(record, offset, lines) {
  if (!record.subarray(0, PREFIX.length).equals(PREFIX)) throw new Error(`a record does not begin with its line: ${record.subarray(0, 40)}`);
  let end = PREFIX.length;
  while (record[end] >= 0x30 && record[end] <= 0x39) end += 1;
  const line = Number(record.subarray(PREFIX.length, end).toString('latin1'));
  if (!(line >= 1 && line <= lines)) throw new Error(`a record names line ${line} of a part of ${lines} lines`);
  return Buffer.concat([PREFIX, Buffer.from(String(line + offset), 'latin1'), record.subarray(end)]);
}

// Appends one part's output to the joined file, its records renumbered.
function append(out, path, offset, lines) {
  const fd = openSync(path, 'r');
  try {
    let carry = Buffer.alloc(0);
    for (const [buffer] of chunks(fd)) {
      const data = carry.length ? Buffer.concat([carry, buffer]) : buffer;
      const pieces = [];
      let start = 0;
      for (let end; (end = data.indexOf(0x0a, start)) !== -1; start = end + 1) {
        pieces.push(renumbered(data.subarray(start, end + 1), offset, lines));
      }
      if (pieces.length) writeSync(out, Buffer.concat(pieces));
      carry = Buffer.from(data.subarray(start));
    }
    if (carry.length) throw new Error(`the output of a part does not end with a new line: ${path}`);
  } finally {
    closeSync(fd);
  }
}

function failure(rule, result, part) {
  const how = result.signal ? `was stopped by ${result.signal}` : `stopped with status ${result.status}`;
  return new Error(`lib/batch.mjs ${rule}${part} ${how}: ${result.stderr.trim()}`);
}

export async function runBatch(rule, inputPath, outputPath, { cores = 1 } = {}) {
  if (!Number.isSafeInteger(cores) || cores < 1) throw new RangeError('cores must be a whole number from 1');

  // Where each part starts, as [line index, byte offset], with the end of the file last.
  let starts = [[0, 0]];
  if (cores > 1) {
    const fd = openSync(inputPath, 'r');
    try {
      const size = fstatSync(fd).size;
      const ends = lineEnds(fd, size);
      const lines = ends.length;
      const parts = Math.min(cores, lines);
      starts = [];
      for (let k = 0; k < parts; k++) {
        let line = Math.round((k * lines) / parts);
        if (k > 0) {
          while (line < lines && markAt(fd, ends[line - 1])) line += 1;
          if (line >= lines || line <= starts.at(-1)[0]) continue;
        }
        starts.push([line, line === 0 ? 0 : ends[line - 1]]);
      }
      starts.push([lines, size]);
    } finally {
      closeSync(fd);
    }
  }

  if (starts.length === 1 || starts.length === 2) {
    // One process over the whole file.
    const started = performance.now();
    const result = await child(rule, inputPath, outputPath);
    if (result.status !== 0) throw failure(rule, result, '');
    return { seconds: (result.finished - started) / 1000, preamble: preambleOf(result.stderr), cores: 1 };
  }

  const folder = mkdtempSync(join(tmpdir(), 'batch-parts-'));
  try {
    const parts = starts.slice(0, -1).map(([line, from], k) => ({
      line, from, to: starts[k + 1][1], lines: starts[k + 1][0] - line,
      input: join(folder, `${k}.in.jsonl`), output: join(folder, `${k}.out.jsonl`),
    }));
    const fd = openSync(inputPath, 'r');
    try {
      for (const part of parts) copyRange(fd, part.from, part.to, part.input);
    } finally {
      closeSync(fd);
    }

    const started = performance.now();
    const results = await Promise.all(parts.map(part => child(rule, part.input, part.output)));
    const seconds = (Math.max(...results.map(result => result.finished)) - started) / 1000;
    results.forEach((result, k) => {
      if (result.status !== 0) throw failure(rule, result, ` (part ${k + 1} of ${parts.length}, from line ${parts[k].line + 1})`);
    });
    const preambles = results.map(result => preambleOf(result.stderr));
    if (preambles.some(text => text !== preambles[0])) {
      throw new Error(`the parts of ${rule} gave different preambles:\n${[...new Set(preambles)].join('\n---\n')}`);
    }

    const out = openSync(outputPath, 'w');
    try {
      for (const part of parts) append(out, part.output, part.line, part.lines);
    } finally {
      closeSync(out);
    }
    return { seconds, preamble: preambles[0], cores: parts.length };
  } finally {
    rmSync(folder, { recursive: true, force: true });
  }
}
