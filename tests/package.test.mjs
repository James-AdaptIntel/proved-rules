// The package as npm would ship it: packed, installed into an empty project, and used only
// through what it exports and its command. A file the package needs but leaves out of
// "files" in package.json makes these tests fail.
import assert from 'node:assert/strict';
import { spawn, spawnSync } from 'node:child_process';
import { once } from 'node:events';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, before, test } from 'node:test';
import { fileURLToPath } from 'node:url';

import { describe, list, run } from '../index.mjs';
import { workedExamples } from '../lib/examples.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));
const pkg = JSON.parse(readFileSync(join(root, 'package.json'), 'utf8'));
const today = '2026-12-09';
let dir;
let packed;

before(() => {
  dir = mkdtempSync(join(tmpdir(), 'uk-proved-rules-package-'));
  const pack = spawnSync('npm', ['pack', '--json', '--pack-destination', dir, root], { encoding: 'utf8' });
  assert.equal(pack.status, 0, pack.stderr);
  [packed] = JSON.parse(pack.stdout);
  writeFileSync(join(dir, 'package.json'), JSON.stringify({ name: 'consumer', private: true, type: 'module' }));
  const install = spawnSync('npm', ['install', '--offline', '--no-audit', '--no-fund', join(dir, packed.filename)], { cwd: dir, encoding: 'utf8' });
  assert.equal(install.status, 0, install.stderr);
});

after(() => rmSync(dir, { recursive: true, force: true }));

test('the package holds what each rule needs and none of the tests or reviews', () => {
  const files = packed.files.map(f => f.path);
  for (const name of list()) {
    for (const file of ['rule.json', 'run_model.mjs', 'README.md', `${name}.mjs`, `${name}.mjs.sha256`]) {
      assert.ok(files.includes(`rules/${name}/${file}`), `${name}/${file}`);
    }
  }
  for (const file of ['index.mjs', 'browser.mjs', 'mcp/server.mjs', 'LICENSE', 'NOTICE']) assert.ok(files.includes(file), file);
  assert.deepEqual(files.filter(f => /^(tests|reviews)\//.test(f) || f.endsWith('.py')), []);
});

test('installed, it lists, describes and answers exactly as the library here does', async () => {
  const cases = await Promise.all(list().map(async name => ({ name, facts: (await workedExamples(join(root, 'rules', name) + '/'))[0].facts })));
  const code = `
    import { describe, list, run } from 'uk-proved-rules';
    let input = '';
    for await (const chunk of process.stdin) input += chunk;
    const out = { list: list(), rules: {} };
    for (const { name, facts } of JSON.parse(input)) {
      out.rules[name] = { rule: describe(name), envelope: await run(name, facts, { today: '${today}' }) };
    }
    process.stdout.write(JSON.stringify(out));`;
  const result = spawnSync('node', ['--input-type=module', '-e', code], { cwd: dir, input: JSON.stringify(cases), encoding: 'utf8' });
  assert.equal(result.status, 0, result.stderr);
  const got = JSON.parse(result.stdout);
  assert.deepEqual(got.list, list());
  for (const { name, facts } of cases) {
    assert.deepEqual(got.rules[name].rule, describe(name), name);
    assert.deepEqual(got.rules[name].envelope, await run(name, facts, { today }), name);
  }
});

test('installed, its command starts the tool server with every rule as a tool', async () => {
  const child = spawn(join(dir, 'node_modules', '.bin', 'uk-proved-rules-mcp'), [], { cwd: dir, stdio: ['pipe', 'pipe', 'pipe'] });
  let out = '';
  child.stdout.on('data', d => (out += d));
  child.stdin.end(
    [
      { jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 't', version: '0' } } },
      { jsonrpc: '2.0', id: 2, method: 'tools/list' },
    ]
      .map(l => JSON.stringify(l))
      .join('\n') + '\n',
  );
  const [code] = await once(child, 'close');
  assert.equal(code, 0);
  const replies = out.split('\n').filter(Boolean).map(l => JSON.parse(l));
  assert.equal(replies.find(r => r.id === 1).result.serverInfo.version, pkg.version);
  assert.deepEqual(replies.find(r => r.id === 2).result.tools.map(t => t.name), list());
});
