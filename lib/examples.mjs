// The worked examples of a rule, turned into facts the rule's own input description accepts.
// Cases carry other keys too (name, working, expected answers); only the keys the input
// schema names at its top level are kept. A wrapper that exports `expand` (the carers rule
// writes a repeated payment once) has it applied, with the file's `defaults` beneath each case.
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

export async function workedExamples(folder) {
  const dir = folder.endsWith('/') ? folder : `${folder}/`;
  const rule = JSON.parse(readFileSync(`${dir}rule.json`, 'utf8'));
  const file = JSON.parse(readFileSync(`${dir}examples.json`, 'utf8'));
  const wrapper = await import(pathToFileURL(`${dir}${rule.entry.module}`).href);
  const keys = Object.keys(rule.input.properties ?? {});
  return file.cases.map((c, i) => {
    const whole = { ...(file.defaults ?? {}), ...c };
    const expanded = typeof wrapper.expand === 'function' ? wrapper.expand(whole) : whole;
    return {
      name: c.name ?? `case ${i + 1}`,
      facts: Object.fromEntries(keys.filter(k => k in expanded).map(k => [k, expanded[k]])),
    };
  });
}
