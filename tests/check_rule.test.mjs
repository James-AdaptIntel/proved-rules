import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { cpSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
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
    v.input.properties.work.properties.made.multipleOf = 2;
  }));
  assert.equal(status, 1);
  assert.match(output, /"multipleOf"/);
});

test('a rule.json that is not valid JSON is refused', () => {
  const { status, output } = checkCopy(copy => writeFileSync(join(copy, 'rule.json'), '{ not json'));
  assert.equal(status, 1);
  assert.match(output, /rule\.json is not valid JSON/);
});

// The optional fields for a rule whose source has been replaced ("When a source changes"
// in CONTRIBUTING.md). The successor here is made up: a folder beside the copy with a
// rule.json in it.
const withSuccessor = copy => {
  mkdirSync(join(copy, '..', 'made_up_2030'));
  writeFileSync(join(copy, '..', 'made_up_2030', 'rule.json'), '{}');
};

// cdpa_duration holds no figures; these give it one, so the checks on figures_on_file can be seen.
const withFigure = (copy, figure, optional = true) => editJson(copy, 'rule.json', v => {
  v.input.properties.a_limit_pence = { type: 'integer', minimum: 0, description: 'A made-up limit.' };
  if (!optional) v.input.required.push('a_limit_pence');
  v.figures_on_file = [{ name: 'a_limit_pence', value: 100, period: 'from 2030', ...figure }];
});

test('a figure on file used when its input is left out is accepted for an input that may be left out', () => {
  const { status, output } = checkCopy(copy => withFigure(copy, { used_when_left_out: true }));
  assert.equal(status, 0, output);
});

test('a figure on file used when left out must name an input the caller may leave out', () => {
  for (const [change, optional, said] of [
    [{ used_when_left_out: 'yes' }, true, /used_when_left_out of a_limit_pence must be true or false/],
    [{ used_when_left_out: true, name: 'no_such_input' }, true, /no_such_input is used when left out, so it must be an input of the rule/],
    [{ used_when_left_out: true }, false, /a_limit_pence is used when left out, so it must not be a required input/],
  ]) {
    const { status, output } = checkCopy(copy => withFigure(copy, change, optional));
    assert.equal(status, 1, JSON.stringify(change));
    assert.match(output, said);
  }
});

test('a figure on file marked as not used when left out is accepted', () => {
  const { status, output } = checkCopy(copy => withFigure(copy, { used_when_left_out: false }));
  assert.equal(status, 0, output);
});

test('a rule that names its successor and its last day in force is accepted', () => {
  const { status, output } = checkCopy(copy => {
    withSuccessor(copy);
    editJson(copy, 'rule.json', v => {
      v.in_force_from = '1996-01-01';
      v.in_force_to = '2029-12-31';
      v.superseded_by = 'made_up_2030';
    });
  });
  assert.equal(status, 0, output);
});

test('a rule with only its first day in force is accepted', () => {
  const { status, output } = checkCopy(copy => editJson(copy, 'rule.json', v => { v.in_force_from = '2030-01-01'; }));
  assert.equal(status, 0, output);
});

test('the days a version was in force must be real dates, the right way round', () => {
  for (const [from, to, said] of [
    ['2030-02-30', undefined, /in_force_from must be a date written YYYY-MM-DD/],
    [undefined, 'next April', /in_force_to must be a date written YYYY-MM-DD/],
    [undefined, 20291231, /in_force_to must be a date written YYYY-MM-DD/],
    ['2030-01-01', '2029-12-31', /in_force_from must not be later than in_force_to/],
  ]) {
    const { status, output } = checkCopy(copy => editJson(copy, 'rule.json', v => {
      if (from !== undefined) v.in_force_from = from;
      if (to !== undefined) v.in_force_to = to;
    }));
    assert.equal(status, 1, `${from} to ${to}`);
    assert.match(output, said);
  }
});

test('a successor must be another rule that is in the library, and needs the last day in force', () => {
  for (const [next, to, said] of [
    ['cdpa_duration', '2029-12-31', /superseded_by must name another rule, not this one/],
    ['no_such_rule', '2029-12-31', /superseded_by names "no_such_rule", and there is no rule of that name in the library/],
    ['../made_up_2030', '2029-12-31', /superseded_by must be the name of a rule/],
    [7, '2029-12-31', /superseded_by must be the name of a rule/],
    ['made_up_2030', undefined, /superseded_by needs in_force_to/],
  ]) {
    const { status, output } = checkCopy(copy => {
      withSuccessor(copy);
      editJson(copy, 'rule.json', v => {
        v.superseded_by = next;
        if (to !== undefined) v.in_force_to = to;
      });
    });
    assert.equal(status, 1, String(next));
    assert.match(output, said);
  }
});
