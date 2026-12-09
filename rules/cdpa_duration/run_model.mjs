// Runs works through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// A case is {work: {computer_generated, made, available, uk_origin, origin_term},
// authors: [{known_from, died, uk_national}]}: years are whole numbers, null means
// "never" for available and known_from, "still living" for died, and "not fixed" for
// origin_term. The answer is the year at whose end copyright expires, or null.
//
// This file checks what it is given, so it gives the same answer or refusal whether it is
// called through index.mjs or browser.mjs (which check the facts against rule.json first)
// or imported on its own.
//
// Nothing here needs Node until the command-line part at the foot, so the same file runs
// in a browser.
import model from './cdpa_duration.mjs';

const refuse = text => {
  throw new RangeError(text);
};

// The largest year the built module takes. It holds whole numbers up to 2^48 - 1 and adds
// at most 70 to a year, so a year up to 2^48 - 1 - 70 always gives an answer.
export const LARGEST_YEAR = 2 ** 48 - 1 - 70;
// The most authors of one work. The built module walks the list one call deep for each
// author, and a much longer list would run out of call stack.
export const MOST_AUTHORS = 1000;

const WORK = ['computer_generated', 'made', 'available', 'uk_origin', 'origin_term'];
const AUTHOR = ['known_from', 'died', 'uk_national'];

const only = (object, names, what) => {
  if (typeof object !== 'object' || object === null || Array.isArray(object)) refuse(`${what} must be an object`);
  for (const key of Object.keys(object)) {
    if (!names.includes(key)) refuse(`${key} is not one of the facts of ${what}`);
  }
  // A fact left out is not read as null: null says something (never, still living, not fixed).
  for (const name of names) {
    if (!Object.hasOwn(object, name)) refuse(`${what} must give ${name}`);
  }
};

const year = (value, name) => {
  if (!Number.isSafeInteger(value) || value < 0) refuse(`${name} must be a year written as a whole number, 0 or more`);
  if (value > LARGEST_YEAR) refuse(`${name} must be no later than ${LARGEST_YEAR}`);
  return value;
};

const yearOrNull = (value, name) => (value === null ? null : year(value, name));

const yesOrNo = (value, name) => {
  if (typeof value !== 'boolean') refuse(`${name} must be true or false`);
  return value;
};

const maybe = v => (v === null ? { $: 'None' } : { $: 'Some', value: v });
const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });

const author = (a, i) => {
  const at = `authors[${i}]`;
  only(a, AUTHOR, `an author (${at})`);
  const died = yearOrNull(a.died, `${at}.died`);
  return {
    $: 'Author',
    known_from: maybe(yearOrNull(a.known_from, `${at}.known_from`)),
    life: died === null ? { $: 'Living' } : { $: 'Died', year: died },
    uk_national: yesOrNo(a.uk_national, `${at}.uk_national`),
  };
};

export function expiresEndOf(facts) {
  only(facts, ['work', 'authors'], 'a case');
  const { work, authors } = facts;
  only(work, WORK, 'the work');
  if (!Array.isArray(authors)) refuse('authors must be a list');
  if (authors.length > MOST_AUTHORS) refuse(`authors must list no more than ${MOST_AUTHORS} authors`);
  const term = model['duration'](
    {
      $: 'Work',
      computer_generated: yesOrNo(work.computer_generated, 'work.computer_generated'),
      made: year(work.made, 'work.made'),
      available: maybe(yearOrNull(work.available, 'work.available')),
      uk_origin: yesOrNo(work.uk_origin, 'work.uk_origin'),
      origin_term: maybe(yearOrNull(work.origin_term, 'work.origin_term')),
    },
    // Array.from reads a gap in a list as a missing entry, which is then refused.
    list(Array.from(authors, author)),
  );
  return term.$ === 'EndOfYear' ? term.year : null;
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = facts => ({ expires_end_of: expiresEndOf(facts) });

// A worked example also carries its name and expected answer; only the facts go in.
const facts = ({ work, authors }) => ({ work, authors });

if (globalThis.process?.argv?.[1]) {
  const { readFileSync, realpathSync } = await import('node:fs');
  const { fileURLToPath } = await import('node:url');
  // Both paths are resolved, so a link to this file runs it too, even where node keeps the
  // link's path; a first argument that is not a file (as when the module is imported from
  // `node -e`) means it is not being run.
  const real = path => {
    try {
      return realpathSync(path);
    } catch {
      return null;
    }
  };
  const self = real(fileURLToPath(import.meta.url));
  if (self !== null && self === real(process.argv[1])) {
    if (process.argv[2]) {
      for (const c of JSON.parse(readFileSync(process.argv[2], 'utf8')).cases) {
        const year = expiresEndOf(facts(c));
        console.log(`${year === null ? 'not fixed' : `end of ${year}`}\t${c.name}`);
      }
    } else {
      const cases = JSON.parse(readFileSync(0, 'utf8'));
      process.stdout.write(JSON.stringify(cases.map(c => expiresEndOf(facts(c)))));
    }
  }
}
