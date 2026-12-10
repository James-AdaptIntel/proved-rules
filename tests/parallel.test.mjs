// studies/parallel.mjs: a file of cases split across several cores gives, byte for byte,
// the answers one core gives, with each record's line renumbered to its line in the whole file.
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';

import { runBatch } from '../studies/parallel.mjs';
import { makeCases } from '../studies/speed/cases/app_scam_scope.mjs';
import { makeCases as makeMotor } from '../studies/speed/cases/motor_finance_redress.mjs';

const jsonl = cases => cases.map(c => `${JSON.stringify(c)}\n`).join('');

async function sameOnOneAndFourCores(rule, text) {
  const folder = mkdtempSync(join(tmpdir(), 'parallel-test-'));
  try {
    const input = join(folder, 'in.jsonl');
    writeFileSync(input, text);
    const one = await runBatch(rule, input, join(folder, 'one.jsonl'), { cores: 1 });
    const four = await runBatch(rule, input, join(folder, 'four.jsonl'), { cores: 4 });
    assert.equal(one.cores, 1);
    assert.ok(four.cores > 1 && four.cores <= 4, `${four.cores} parts`);
    assert.equal(four.preamble, one.preamble);
    const a = readFileSync(join(folder, 'one.jsonl'));
    const b = readFileSync(join(folder, 'four.jsonl'));
    assert.ok(a.length > 0);
    assert.ok(a.equals(b), `${rule}: the answers on four cores are not those on one`);
    return a.toString('utf8').split('\n').filter(Boolean).map(line => JSON.parse(line));
  } finally {
    rmSync(folder, { recursive: true, force: true });
  }
}

test('the motor finance book at size 120: four cores, the same bytes as one', async () => {
  const records = await sameOnOneAndFourCores('motor_finance_redress', jsonl(makeMotor(2026, 120)));
  assert.equal(records.length, 120);
  records.forEach((record, i) => assert.equal(record.line, i + 1));
});

test('push payment scope claims at size 300: four cores, the same bytes as one', async () => {
  const records = await sameOnOneAndFourCores('app_scam_scope', jsonl(makeCases(2026, 300)));
  assert.equal(records.length, 300);
  records.forEach((record, i) => assert.equal(record.line, i + 1));
});

test('blank lines are counted, and fewer lines than cores is fine', async () => {
  const cases = makeCases(7, 6).map(c => JSON.stringify(c));
  const text = `${cases[0]}\n\n${cases.slice(1, 4).join('\n')}\n\n\n${cases.slice(4).join('\n')}\n`;
  const records = await sameOnOneAndFourCores('app_scam_scope', text);
  assert.equal(records.length, 6);
  const tiny = await sameOnOneAndFourCores('app_scam_scope', `${cases[0]}\n${cases[1]}\n`);
  assert.deepEqual(tiny.map(r => r.line), [1, 2]);
});

test('a part that fails stops the run', async () => {
  const folder = mkdtempSync(join(tmpdir(), 'parallel-test-'));
  try {
    const input = join(folder, 'in.jsonl');
    writeFileSync(input, '{"id":1}\n'.repeat(8));
    await assert.rejects(runBatch('no_such_rule', input, join(folder, 'out.jsonl'), { cores: 4 }));
    await assert.rejects(runBatch('app_scam_scope', input, join(folder, 'out.jsonl'), { cores: 0 }), RangeError);
  } finally {
    rmSync(folder, { recursive: true, force: true });
  }
});
