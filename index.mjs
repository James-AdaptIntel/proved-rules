// One way to call any rule in this library.
//
//   import { list, describe, run } from 'uk-proved-rules';
//   const answer = await run('cdpa_duration', facts);
//
// This file is for Node: it reads each rule's rule.json and recorded hash from disk, and
// hashes each built module before it is run. browser.mjs is the same three calls for a
// browser, generated from the same files, without that last check. Both wrap an answer
// with lib/envelope.mjs, so the same rule and facts get the same answer from either.
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { answerFrom, dayOf } from './lib/envelope.mjs';

export { RuleInputError, statusSentence } from './lib/envelope.mjs';

const RULES = fileURLToPath(new URL('./rules/', import.meta.url));

export function list() {
  return readdirSync(RULES, { withFileTypes: true })
    .filter(entry => entry.isDirectory() && existsSync(`${RULES}${entry.name}/rule.json`))
    .map(entry => entry.name)
    .sort();
}

function known(name) {
  const names = list();
  if (typeof name !== 'string' || !names.includes(name)) {
    throw new Error(`Unknown rule ${JSON.stringify(name)}. The rules are: ${names.join(', ')}`);
  }
  return `${RULES}${name}/`;
}

// The hash of the built module as it is on disk, which must be the one recorded for it (the
// value check.py's module_is_current reads). A module that has been changed since it was
// checked is refused here. The hash covers the module built from MODEL.bend and nothing
// else: not run_model.mjs and not rule.json.
function moduleHash(folder, name) {
  const module = `${name}.mjs`;
  const lines = readFileSync(`${folder}${module}.sha256`, 'utf8').split('\n').map(line => line.trimEnd());
  const line = lines.find(each => each.slice(66) === module);
  if (line === undefined) throw new Error(`${module}.sha256 has no line for ${module}`);
  const recorded = line.slice(0, 64);
  const onDisk = createHash('sha256').update(readFileSync(`${folder}${module}`)).digest('hex');
  if (onDisk !== recorded) {
    throw new Error(`${module} is not the file its recorded hash names (${module}.sha256), so it is not the module that was checked. Restore it, or rebuild it with rules/${name}/build.sh.`);
  }
  return recorded;
}

export function describe(name) {
  const folder = known(name);
  const rule = JSON.parse(readFileSync(`${folder}rule.json`, 'utf8'));
  return { ...rule, module_sha256: moduleHash(folder, name) };
}

export async function run(name, facts, { today } = {}) {
  const now = dayOf(today);
  const rule = describe(name);
  const folder = known(name);
  return answerFrom(name, rule, facts, now, async () => {
    const module = await import(pathToFileURL(`${folder}${rule.entry.module}`).href);
    return input => module[rule.entry.export](input);
  });
}
