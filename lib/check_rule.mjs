// Checks that a rule describes itself properly. Used by check.py:
//
//   node lib/check_rule.mjs rules/cdpa_duration
//
// Prints one line per problem and exits 1 if there are any. A review date that has passed
// prints a WARNING and does not fail: a calendar date must not turn the build red on its own.
import { existsSync, readFileSync } from 'node:fs';
import { basename, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

import { workedExamples } from './examples.mjs';
import { checkSchema, validate } from './schema.mjs';

const folder = resolve(process.argv[2] ?? '.');
const problems = [];
const bad = text => problems.push(text);
const text = v => typeof v === 'string' && v.trim() !== '';
const isoDate = v => {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(v ?? '')) return false;
  const date = new Date(`${v}T00:00:00Z`);
  return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === v;
};

const file = `${folder}/rule.json`;
let rule;
if (!existsSync(file)) {
  console.log('rule.json is missing');
  process.exit(1);
}
try {
  rule = JSON.parse(readFileSync(file, 'utf8'));
} catch (error) {
  console.log(`rule.json is not valid JSON: ${error.message}`);
  process.exit(1);
}
if (rule === null || typeof rule !== 'object' || Array.isArray(rule)) {
  console.log('rule.json must hold one JSON object');
  process.exit(1);
}

const folderName = basename(folder);
if (rule.name !== folderName) bad(`name must be the folder name "${folderName}"`);
for (const field of ['title', 'question', 'caution']) {
  if (!text(rule[field])) bad(`${field} is missing or not text`);
}
if (!['proved', 'reviewed'].includes(rule.status)) bad('status must be "proved" or "reviewed"');
if (!('reviewed_by' in rule)) bad('reviewed_by is missing (null unless the rule has been reviewed)');
else if (rule.status === 'reviewed') {
  const by = rule.reviewed_by;
  if (by === null || typeof by !== 'object' || ['name', 'role', 'date', 'commit'].some(k => !text(by[k]))) {
    bad('status is "reviewed", so reviewed_by must be {name, role, date, commit}, each text');
  }
} else if (rule.reviewed_by !== null) bad('reviewed_by must be null unless status is "reviewed"');
if (!('applies_in' in rule) || !(rule.applies_in === null || text(rule.applies_in))) {
  bad('applies_in is missing (text, or null if the README does not say)');
}
if (!Array.isArray(rule.sources) || rule.sources.length === 0) bad('sources must be a list with at least one source');
else {
  rule.sources.forEach((s, i) => {
    if (!text(s?.title) || !/^https?:\/\//.test(s?.url ?? '')) bad(`sources[${i}] needs a title and an http(s) url`);
  });
}
for (const field of ['checked_on', 'review_by']) {
  if (!isoDate(rule[field])) bad(`${field} must be a date written YYYY-MM-DD`);
}
// Optional, for a rule whose source has been replaced by a later version, and for the rule
// written for that version: see "When a source changes" in CONTRIBUTING.md.
for (const field of ['in_force_from', 'in_force_to']) {
  if (field in rule && !isoDate(rule[field])) bad(`${field} must be a date written YYYY-MM-DD`);
}
if (isoDate(rule.in_force_from) && isoDate(rule.in_force_to) && rule.in_force_from > rule.in_force_to) {
  bad('in_force_from must not be later than in_force_to');
}
if ('superseded_by' in rule) {
  const next = rule.superseded_by;
  if (!text(next) || !/^[a-z][a-z0-9_]*$/.test(next)) bad('superseded_by must be the name of a rule');
  else if (next === folderName) bad('superseded_by must name another rule, not this one');
  else if (!existsSync(`${folder}/../${next}/rule.json`)) bad(`superseded_by names "${next}", and there is no rule of that name in the library`);
  if (!('in_force_to' in rule)) bad('superseded_by needs in_force_to, the last day the source this rule follows was in force');
}
if (!Array.isArray(rule.not_covered) || rule.not_covered.some(t => !text(t))) bad('not_covered must be a list of text');
if ('figures_on_file' in rule) {
  const f = rule.figures_on_file;
  if (!Array.isArray(f) || f.some(x => !text(x?.name) || !Number.isFinite(x?.value) || !text(x?.period))) {
    bad('figures_on_file must be a list of {name, value, period}');
  } else {
    // A figure the rule fills in when its input is left out must name an input the caller
    // may leave out. Any other figure on file is there for reference only.
    for (const x of f) {
      if (!('used_when_left_out' in x)) continue;
      if (typeof x.used_when_left_out !== 'boolean') {
        bad(`figures_on_file: used_when_left_out of ${x.name} must be true or false`);
      } else if (x.used_when_left_out) {
        if (!rule.input?.properties || !(x.name in rule.input.properties)) {
          bad(`figures_on_file: ${x.name} is used when left out, so it must be an input of the rule`);
        } else if ((rule.input.required ?? []).includes(x.name)) {
          bad(`figures_on_file: ${x.name} is used when left out, so it must not be a required input`);
        }
      }
    }
  }
}
for (const part of ['input', 'output']) {
  if (rule[part] === null || typeof rule[part] !== 'object') bad(`${part} must be a schema object`);
  else checkSchema(rule[part], part).forEach(bad);
}
if (rule.input?.type !== 'object') bad('input must describe an object (type "object")');

let entry;
let summary = '';
const wanted = rule.entry;
if (!text(wanted?.module) || !text(wanted?.export)) bad('entry must be {module, export}');
else if (!existsSync(`${folder}/${wanted.module}`)) bad(`entry module ${wanted.module} does not exist`);
else {
  try {
    entry = (await import(pathToFileURL(`${folder}/${wanted.module}`).href))[wanted.export];
    if (typeof entry !== 'function') bad(`entry export "${wanted.export}" is not a function in ${wanted.module}`);
  } catch (error) {
    bad(`entry module ${wanted.module} would not load: ${error.message}`);
  }
}

if (problems.length === 0 && typeof entry === 'function') {
  let examples = [];
  try {
    examples = await workedExamples(folder);
  } catch (error) {
    bad(`worked examples would not load: ${error.message}`);
  }
  if (problems.length === 0 && examples.length === 0) bad('examples.json must hold at least one worked example');
  for (const { name, facts } of examples) {
    const label = `example "${name}"`;
    const fit = validate(rule.input, facts);
    if (fit.length > 0) {
      bad(`${label} does not fit input: ${fit.join('; ')}`);
      continue;
    }
    try {
      const answer = entry(facts);
      validate(rule.output, answer).forEach(p => bad(`${label}: the answer does not fit output: ${p}`));
    } catch (error) {
      bad(`${label}: the rule refused it: ${error.message}`);
    }
  }
  if (problems.length === 0) summary = `${examples.length} worked examples fit the description`;
}

if (isoDate(rule.review_by) && new Date().toISOString().slice(0, 10) > rule.review_by) {
  console.log(`WARNING: review_by ${rule.review_by} has passed: read the source again and update rule.json`);
}
problems.forEach(p => console.log(p));
if (summary) console.log(summary);
process.exit(problems.length > 0 ? 1 : 0);
