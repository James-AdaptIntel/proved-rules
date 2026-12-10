// Each rule's run_model.mjs is a module first and a command second: it runs as a command
// only when it is the file node was asked to run. These tests hold every wrapper to that.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, symlinkSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { list } from '../index.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));
const wrapper = name => join(root, 'rules', name, 'run_model.mjs');
const cases = name => JSON.parse(readFileSync(join(root, 'rules', name, 'examples.json'), 'utf8')).cases;
const node = args => spawnSync(process.execPath, args, { encoding: 'utf8', timeout: 120000 });

for (const name of list()) {
  // From `node -e`, the first argument after the code is in process.argv[1] and is not a
  // file. The wrapper must see that it is not the file being run, and import cleanly.
  test(`${name}: importing the wrapper where node's first argument is not a file does not run it`, () => {
    const code = `import { run } from ${JSON.stringify(pathToFileURL(wrapper(name)).href)}; console.log(process.argv[1], typeof run);`;
    const got = node(['--input-type=module', '-e', code, 'not-a-file']);
    assert.equal(got.status, 0, got.stderr);
    assert.deepEqual(got.stdout.split(/\s+/).filter(Boolean), ['not-a-file', 'function']);
  });

  // Run through a link to the library's folder, with node keeping the link's path (as it
  // does under --preserve-symlinks-main), the wrapper is still the file being run, and
  // lists every worked example.
  test(`${name}: run through a link with the link's path kept, the wrapper lists every worked example`, t => {
    const dir = mkdtempSync(join(tmpdir(), 'wrapper-link-'));
    t.after(() => rmSync(dir, { recursive: true, force: true }));
    const link = join(dir, 'library');
    try {
      symlinkSync(root, link, 'dir');
    } catch {
      t.skip('symbolic links are not available here');
      return;
    }
    const examples = join(root, 'rules', name, 'examples.json');
    const got = node(['--preserve-symlinks-main', join(link, 'rules', name, 'run_model.mjs'), examples]);
    assert.equal(got.status, 0, got.stderr);
    const lines = got.stdout.split('\n').filter(Boolean);
    const named = cases(name).map(c => c.name);
    assert.equal(lines.length, named.length);
    lines.forEach((line, i) => assert.ok(line.endsWith(`\t${named[i]}`), `${name}: ${line}`));
  });
}
