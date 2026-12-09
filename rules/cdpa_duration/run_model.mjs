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
// Nothing here needs Node until the command-line part at the foot, so the same file runs
// in a browser.
import model from './cdpa_duration.mjs';

const maybe = v => (v === null ? { $: 'None' } : { $: 'Some', value: v });
const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });

const author = a => ({
  $: 'Author',
  known_from: maybe(a.known_from),
  life: a.died === null ? { $: 'Living' } : { $: 'Died', year: a.died },
  uk_national: a.uk_national,
});

export function expiresEndOf({ work, authors }) {
  let term;
  try {
    term = model['duration'](
      { $: 'Work', ...work, available: maybe(work.available), origin_term: maybe(work.origin_term) },
      list(authors.map(author)),
    );
  } catch (error) {
    // The module throws a string when a year, or a year plus the term, is past the largest
    // number it holds (2^48 - 1). That is a refusal of the facts, said as one.
    if (typeof error === 'string') throw new RangeError(`a year too large to work out (${error})`);
    throw error;
  }
  return term.$ === 'EndOfYear' ? term.year : null;
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = facts => ({ expires_end_of: expiresEndOf(facts) });

if (globalThis.process?.argv?.[1]) {
  const { readFileSync, realpathSync } = await import('node:fs');
  const { fileURLToPath } = await import('node:url');
  if (fileURLToPath(import.meta.url) === realpathSync(process.argv[1])) {
    if (process.argv[2]) {
      for (const c of JSON.parse(readFileSync(process.argv[2], 'utf8')).cases) {
        const year = expiresEndOf(c);
        console.log(`${year === null ? 'not fixed' : `end of ${year}`}\t${c.name}`);
      }
    } else {
      const cases = JSON.parse(readFileSync(0, 'utf8'));
      process.stdout.write(JSON.stringify(cases.map(expiresEndOf)));
    }
  }
}
