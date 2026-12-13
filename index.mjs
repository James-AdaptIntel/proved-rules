// One way to call any rule in this library.
//
//   import { list, describe, run } from 'proved-rules';
//   const answer = await run('cdpa_duration', facts);
//
// This file is for Node: it reads each rule's rule.json, entry wrapper and recorded module hash
// from disk, verifies the built module against its recorded hash before running it, and attaches
// SHA-256 digests for the built module (module_sha256), entry wrapper (wrapper_sha256), and
// rule.json (rule_json_sha256). browser.mjs is the same three calls for a browser, generated from
// the same files with build-time digests embedded, without runtime disk hashing. Both wrap an
// answer with lib/envelope.mjs, so the same rule and facts get the same answer from either.
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { answerFrom, dayOf } from './lib/envelope.mjs';

export { RuleInputError, statusSentence } from './lib/envelope.mjs';

const RULES = fileURLToPath(new URL('./rules/', import.meta.url));
const sha256 = bytes => createHash('sha256').update(bytes).digest('hex');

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
// checked is refused here. The .sha256 file pins the Bend-built module and its .bend sources;
// wrapper_sha256 and rule_json_sha256 in describe() expose the live wrapper and rule.json hashes.
function moduleHash(folder, name) {
  const module = `${name}.mjs`;
  const lines = readFileSync(`${folder}${module}.sha256`, 'utf8').split('\n').map(line => line.trimEnd());
  const line = lines.find(each => each.slice(66) === module);
  if (line === undefined) throw new Error(`${module}.sha256 has no line for ${module}`);
  const recorded = line.slice(0, 64);
  const onDisk = sha256(readFileSync(`${folder}${module}`));
  if (onDisk !== recorded) {
    throw new Error(`${module} is not the file its recorded hash names (${module}.sha256), so it is not the module that was checked. Restore it, or rebuild it with rules/${name}/build.sh.`);
  }
  return recorded;
}

export function assertSafeEntryModule(modName) {
  if (typeof modName !== 'string' || !/^[a-z][a-z0-9_]*\.mjs$/.test(modName)) {
    throw new Error(`Unsafe rule.entry.module ${JSON.stringify(modName)}`);
  }
  return modName;
}

export function describe(name) {
  const folder = known(name);
  const ruleBytes = readFileSync(`${folder}rule.json`);
  const rule = JSON.parse(ruleBytes.toString('utf8'));
  const entryModule = assertSafeEntryModule(rule?.entry?.module);
  return {
    ...rule,
    module_sha256: moduleHash(folder, name),
    wrapper_sha256: sha256(readFileSync(`${folder}${entryModule}`)),
    rule_json_sha256: sha256(ruleBytes),
  };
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
