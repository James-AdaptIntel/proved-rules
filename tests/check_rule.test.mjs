import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { cpSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

const script = fileURLToPath(new URL('../lib/check_rule.mjs', import.meta.url));
const source = fileURLToPath(new URL('../rules/cdpa_duration/', import.meta.url));

// Runs lib/check_rule.mjs on a temporary copy of cdpa_duration, after `change` has altered it.
function checkCopy(change = () => {}) {
  const scratch = mkdtempSync(join(tmpdir(), 'check-rule-'));
  try {
    const copy = join(scratch, 'cdpa_duration');
    cpSync(source, copy, { recursive: true });
    change(copy);
    const done = spawnSync(process.execPath, [script, copy], { encoding: 'utf8' });
    return { status: done.status, output: done.stdout + done.stderr };
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
}

const editJson = (copy, file, edit) => {
  const path = join(copy, file);
  const value = JSON.parse(readFileSync(path, 'utf8'));
  edit(value);
  writeFileSync(path, JSON.stringify(value, null, 2));
};

test('an untouched copy passes and says the worked examples fit', () => {
  const { status, output } = checkCopy();
  assert.equal(status, 0, output);
  assert.match(output.trim().split('\n').at(-1), /worked examples fit the description$/);
});

test('an examples file with no cases is refused', () => {
  const { status, output } = checkCopy(copy => editJson(copy, 'examples.json', v => { v.cases = []; }));
  assert.equal(status, 1);
  assert.match(output, /examples\.json must hold at least one worked example/);
});

test('a rule.json whose name is not the folder name is refused', () => {
  const { status, output } = checkCopy(copy => editJson(copy, 'rule.json', v => { v.name = 'something_else'; }));
  assert.equal(status, 1);
  assert.match(output, /name must be the folder name "cdpa_duration"/);
});

test('an input schema with an unsupported keyword is refused and the keyword is named', () => {
  const { status, output } = checkCopy(copy => editJson(copy, 'rule.json', v => {
    v.input.properties.work.properties.made.pattern = 'x';
  }));
  assert.equal(status, 1);
  assert.match(output, /"pattern"/);
});

test('a rule.json that is not valid JSON is refused', () => {
  const { status, output } = checkCopy(copy => writeFileSync(join(copy, 'rule.json'), '{ not json'));
  assert.equal(status, 1);
  assert.match(output, /rule\.json is not valid JSON/);
});
