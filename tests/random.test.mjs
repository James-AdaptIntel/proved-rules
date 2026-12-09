// Random tests of the ordinary JavaScript layer around the proved modules: each rule's
// run_model.mjs wrapper and lib/schema.mjs. The one property, for every rule and every
// generated case:
//
//   await run(name, facts) either resolves to an envelope with envelope.rule === name and
//   validate(rule.output, envelope.answer) empty, or rejects with a RuleInputError whose
//   problems is a non-empty list of non-empty strings.
//
// Anything else is a finding: another kind of error (a TypeError, a plain Error, a thrown
// string), a case over two seconds, a case that never finishes, or an answer that does not
// fit rule.output. Findings are expected; they are reported, not hidden.
//
// This file is both the test and its worker. A worker is used because synchronous code
// cannot be interrupted from inside its own thread: if a case never finishes, the main
// thread terminates the worker and fails the test. The worker builds its cases itself,
// deterministically, from the rule name alone, so that values that cannot cross threads
// (functions, symbols) never have to.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';
import { inspect } from 'node:util';
import { fileURLToPath } from 'node:url';

import { RuleInputError, describe, list, run } from '../index.mjs';
import { workedExamples } from '../lib/examples.mjs';
import { validate } from '../lib/schema.mjs';

// Fixed seeds and counts, so a failure can be reproduced by hand. Each rule's generator is
// seeded from SEED and a hash of the rule's name, so adding a rule does not change the
// others' cases. Nothing here reads Math.random() or the clock.
const SEED = 20261209;
const WELL_FORMED = 2000;
const MALFORMED = 2000;
const EDGE_CAP = 150;
const CASE_LIMIT_MS = 2000;
const WATCHDOG_MS = 10000;
const FACTS_TEXT_MAX = 1500;

// A small seeded generator of our own: mulberry32.
const mulberry32 = seed => {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
};

// The FNV-1a hash of the rule's name, so each rule's seed is its own.
const hashName = name => {
  let h = 0x811c9dc5;
  for (const ch of name) {
    h ^= ch.codePointAt(0);
    h = Math.imul(h, 0x01000193);
  }
  return h >>> 0;
};

const seedFor = name => (SEED ^ hashName(name)) >>> 0;

const typesOf = schema => (Array.isArray(schema.type) ? schema.type : schema.type ? [schema.type] : []);

const deepCopy = value => structuredClone(value);

const printFacts = facts => inspect(facts, { depth: 8, breakLength: Infinity }).slice(0, FACTS_TEXT_MAX);

if (isMainThread) {
  // One test per rule: start a worker on this same file and watch its messages.
  for (const rule of list()) {
    test(`${rule}: random cases through the wrapper all answer or refuse`, { timeout: 120000 }, async t => {
      const worker = new Worker(fileURLToPath(import.meta.url), { workerData: { rule } });
      const findings = [];
      const counts = {};
      let finished = false;
      let timedOut = false;
      let workerError = null;
      let current = null;
      let watchdog = null;
      const arm = () => {
        clearTimeout(watchdog);
        watchdog = setTimeout(() => {
          timedOut = true;
          worker.terminate().catch(() => {});
        }, WATCHDOG_MS);
      };
      await new Promise(resolve => {
        worker.on('message', message => {
          if ('start' in message) {
            current = message;
            arm();
          } else if ('done' in message) {
            clearTimeout(watchdog);
            if (message.outcome === 'finding') {
              findings.push({ kind: current.kind, label: current.label, at: current.start,
                detail: message.detail, facts: current.facts });
            }
          } else if (message.finished) {
            clearTimeout(watchdog);
            Object.assign(counts, message.counts);
            finished = true;
          }
        });
        worker.on('error', error => { workerError = error; });
        worker.on('exit', resolve);
      });

      t.diagnostic(`${rule}: ${JSON.stringify(counts)}`);
      if (timedOut) {
        assert.fail(`${rule} (seed ${seedFor(rule)}): case ${current.start} (${current.kind}, ${current.label}) never finished. Facts: ${current.facts}`);
      }
      if (workerError) {
        assert.fail(`${rule}: the worker itself failed: ${workerError.stack ?? workerError.message}`);
      }
      assert.ok(finished, `${rule}: the worker ended before it finished`);

      // The generator must be reaching the model, not only the checks that refuse.
      const wellFormed = counts['well-formed'] ?? { answered: 0 };
      assert.ok(wellFormed.answered * 20 >= WELL_FORMED,
        `${rule}: only ${wellFormed.answered} of ${WELL_FORMED} well-formed cases were answered (at least 5% needed)`);

      if (findings.length > 0) {
        const listed = findings.slice(0, 10).map(f =>
          `${rule} ${f.kind} case ${f.at} (${f.label}): ${f.detail} Facts: ${f.facts}`);
        assert.fail(`${findings.length} finding(s), showing ${Math.min(findings.length, 10)} of them:\n` +
          listed.join('\n') + '\n');
      }
    });
  }
} else {
  // The worker: build the cases for workerData.rule and work through them.
  const name = workerData.rule;
  const rule = describe(name); // once: this reads and hashes files on each call
  const rootSchema = rule.input;
  const examples = await workedExamples(fileURLToPath(new URL(`../rules/${name}/`, import.meta.url)));
  const rand = mulberry32(seedFor(name));

  // The pool: every value seen at each schema path in the worked examples. The schemas have
  // no "format", so this is where realistic dates and firm names come from.
  const pool = {};
  const collect = (schema, value, path, into) => {
    const types = typesOf(schema);
    if (types.includes('array') && Array.isArray(value)) {
      value.forEach(item => collect(schema.items, item, `${path}[]`, into));
    } else if (types.includes('object') && value !== null && !Array.isArray(value)) {
      for (const [key, item] of Object.entries(value)) {
        if (schema.properties?.[key]) collect(schema.properties[key], item, path ? `${path}.${key}` : key, into);
      }
    } else if (value !== undefined) {
      (into[path] ??= []).push(value);
    }
  };
  for (const { facts } of examples) collect(rootSchema, facts, '', pool);

  // A date moved by whole days, UTC arithmetic, written back as YYYY-MM-DD.
  const shiftDate = (text, days) => {
    const moved = new Date(new Date(`${text}T00:00:00Z`).getTime() + days * 86400000)
      .toISOString().slice(0, 10);
    return /^\d{4}-\d{2}-\d{2}$/.test(moved) ? moved : text;
  };

  // A random value the schema accepts.
  const wellFormed = (schema, path) => {
    const types = typesOf(schema);
    const type = types.length > 0 ? types[Math.floor(rand() * types.length)] : null;
    if (type === 'object' || (!types.length && schema.properties)) {
      const required = schema.required ?? [];
      const out = {};
      for (const [key, sub] of Object.entries(schema.properties ?? {})) {
        if (required.includes(key) || rand() < 0.5) out[key] = wellFormed(sub, path ? `${path}.${key}` : key);
      }
      return out;
    }
    if (type === 'array' || (!types.length && schema.items)) {
      const lengths = [0, 1, 2, 3, 5]
        .filter(n => n >= (schema.minItems ?? 0) && n <= (schema.maxItems ?? Infinity));
      const length = lengths.length > 0
        ? lengths[Math.floor(rand() * lengths.length)]
        : (schema.minItems ?? 0);
      return Array.from({ length }, () => wellFormed(schema.items, `${path}[]`));
    }
    if (type === 'integer') {
      const min = schema.minimum ?? 0;
      const max = schema.maximum ?? Infinity;
      const seen = (pool[path] ?? []).filter(v => Number.isSafeInteger(v));
      const options = [min, min + 1, min + Math.floor(rand() * 61)];
      if (seen.length > 0) {
        const one = seen[Math.floor(rand() * seen.length)];
        options.push(one, one + (rand() < 0.5 ? -1 : 1));
      }
      const value = options[Math.floor(rand() * options.length)];
      return Math.max(min, Math.min(value, max));
    }
    if (type === 'string') {
      if (schema.enum) return schema.enum[Math.floor(rand() * schema.enum.length)];
      const seen = (pool[path] ?? []).filter(v => typeof v === 'string');
      if (seen.length > 0) {
        const one = seen[Math.floor(rand() * seen.length)];
        if (/^\d{4}-\d{2}-\d{2}$/.test(one) && rand() < 0.5) {
          return shiftDate(one, Math.floor(rand() * 91) - 30);
        }
        return one;
      }
      return 'A';
    }
    if (type === 'boolean') return rand() < 0.5;
    if (type === 'null') return null;
    return schema.enum ? schema.enum[Math.floor(rand() * schema.enum.length)] : null;
  };

  await workerLoop(name, rule, examples, rand, wellFormed);
}

// Build the rule's cases and work through them, posting start and done for each.
async function workerLoop(name, rule, examples, rand, wellFormed) {
  const rootSchema = rule.input;
  // The places the schema describes, as steps to walk from the root: a property name, or 0
  // for the first item of an array. `schema` and `path` describe the place a step reaches,
  // so the same strings name the pool's paths.
  const places = [];
  const visit = (schema, steps, path, optional) => {
    places.push({ steps, schema, path, optional });
    const required = schema.required ?? [];
    for (const [key, sub] of Object.entries(schema.properties ?? {})) {
      const at = path === '$' ? key : `${path}.${key}`;
      visit(sub, [...steps, { key, schema: sub, path: at }], at, !required.includes(key));
    }
    if (schema.items) {
      visit(schema.items, [...steps, { key: 0, schema: schema.items, path: `${path}[]` }], `${path}[]`);
    }
  };
  visit(rootSchema, [], '$', false);

  // The container that holds a place, and the key it is held under, putting in a
  // well-formed stand-in for any container that is missing, or any array that is empty.
  const parentAt = (facts, steps) => {
    let value = facts;
    let sub = rootSchema;
    for (let i = 0; i < steps.length; i += 1) {
      const { key, schema, path } = steps[i];
      if (i === steps.length - 1) return { parent: value, key };
      if (typeof key === 'number') {
        if (value.length === 0) value.push(wellFormed(sub.items, path));
        value = value[0];
      } else {
        if (value[key] === undefined) value[key] = wellFormed(sub.properties[key], path);
        value = value[key];
      }
      sub = schema;
    }
  };

  // The edge cases: every worked example unchanged, and the first worked example's facts
  // with one thing changed (a list at its shortest and longest, a number at its least, its
  // most and a million, an optional property left out). Like every other case, each must be
  // answered or refused.
  const base = () => deepCopy(examples[0].facts);
  const edges = [];
  const addEdge = (label, make) => edges.push({ kind: 'edge', label, make });
  const setAt = (label, steps, makeValue) => addEdge(label, () => {
    const facts = base();
    const { parent, key } = parentAt(facts, steps);
    parent[key] = makeValue();
    return facts;
  });
  for (const example of examples) {
    addEdge(`worked example ${example.name} unchanged`, () => deepCopy(example.facts));
  }
  for (const place of places) {
    const types = typesOf(place.schema);
    if (place.optional) {
      addEdge(`${place.path}: absent`, () => {
        const facts = base();
        delete parentAt(facts, place.steps).parent[place.steps[place.steps.length - 1].key];
        return facts;
      });
    }
    if (types.includes('array')) {
      const items = place.schema.items;
      const least = place.schema.minItems ?? 0;
      setAt(`${place.path}: ${least} item${least === 1 ? '' : 's'}`, place.steps, () =>
        Array.from({ length: least }, () => deepCopy(wellFormed(items, `${place.path}[]`))));
      if (place.schema.maxItems !== undefined) {
        setAt(`${place.path}: ${place.schema.maxItems} items, the most allowed`, place.steps, () => {
          const one = deepCopy(wellFormed(items, `${place.path}[]`));
          return Array.from({ length: place.schema.maxItems }, () => deepCopy(one));
        });
      }
    }
    if (types.includes('integer')) {
      for (const value of [place.schema.minimum ?? 0, place.schema.maximum ?? Number.MAX_SAFE_INTEGER,
        1000000]) {
        setAt(`${place.path}: ${value}`, place.steps, () => value);
      }
    }
  }
  const optionalTop = Object.entries(rootSchema.properties ?? {})
    .filter(([key]) => !(rootSchema.required ?? []).includes(key));
  if (optionalTop.length > 0) {
    addEdge('every optional property present', () => {
      const facts = base();
      for (const [key, sub] of optionalTop) {
        if (!(key in facts)) facts[key] = wellFormed(sub, key);
      }
      return facts;
    });
    addEdge('no optional property present', () => {
      const facts = base();
      for (const [key] of optionalTop) delete facts[key];
      return facts;
    });
  }

  // The well-formed cases: a fresh value the schema accepts.
  const wellFormedList = Array.from({ length: WELL_FORMED }, () => ({
    kind: 'well-formed', label: 'a random value the schema accepts',
    make: () => wellFormed(rootSchema, ''),
  }));

  // The malformed cases: a fresh well-formed value with one random change at a random
  // place (the root included): a replaced value, a deleted key, or an unknown key added.
  const awkward = [null, undefined, true, 0, -1, 1.5, NaN, Infinity, -Infinity, 2 ** 53, -(2 ** 53),
    1e308, '', 'x', '2025-02-30', '2025-13-01', '0000-00-00', '9999-12-31', '__proto__', [], {}, [[]],
    { a: 1 }, [null], [, 1], 10n, new Date(0), Symbol('s'), () => {}, 'x'.repeat(5000)];
  const placesIn = value => {
    const out = [];
    const walkIn = v => {
      if (Array.isArray(v)) v.forEach((item, i) => { out.push({ parent: v, key: i }); walkIn(item); });
      else if (v !== null && typeof v === 'object') {
        for (const [key, item] of Object.entries(v)) { out.push({ parent: v, key }); walkIn(item); }
      }
    };
    walkIn(value);
    return out;
  };
  const isPlainObject = v => v !== null && typeof v === 'object' && !Array.isArray(v);
  const malformedList = Array.from({ length: MALFORMED }, () => ({
    kind: 'malformed', label: 'a fresh well-formed value with one random change',
    make: () => {
      const facts = wellFormed(rootSchema, '');
      const pick = arr => arr[Math.floor(rand() * arr.length)];
      const spots = [null, ...placesIn(facts)]; // null stands for the root itself
      const change = rand();
      if (change < 1 / 3) {
        const spot = pick(spots);
        const value = pick(awkward);
        if (spot === null) return value;
        spot.parent[spot.key] = value;
      } else if (change < 2 / 3) {
        const spot = pick(spots.filter(each => each !== null));
        if (Array.isArray(spot.parent)) spot.parent.splice(spot.key, 1);
        else delete spot.parent[spot.key];
      } else {
        const targets = [facts, ...spots.filter(each => each !== null && isPlainObject(each.parent[each.key]))];
        const name = pick(['zzz', 'constructor', '__proto__']);
        Object.defineProperty(pick(targets), name,
          { value: pick(awkward), enumerable: true, writable: true, configurable: true });
      }
      return facts;
    },
  }));

  const cases = [...edges.slice(0, EDGE_CAP), ...wellFormedList, ...malformedList];
  const counts = { 'well-formed': { answered: 0, refused: 0, finding: 0 },
    edge: { answered: 0, refused: 0, finding: 0 }, malformed: { answered: 0, refused: 0, finding: 0 } };
  for (let i = 0; i < cases.length; i += 1) {
    const { kind, label, make } = cases[i];
    let facts;
    let text;
    try {
      facts = make();
      text = printFacts(facts);
    } catch (error) {
      // A fault in the generator itself, which is ours to fix, not a finding in the library.
      parentPort.postMessage({ start: i, kind, label, facts: 'generator fault' });
      parentPort.postMessage({ done: i, outcome: 'finding',
        detail: `the generator threw while building this case: ${error.stack ?? error}`, ms: 0 });
      counts[kind].finding += 1;
      continue;
    }
    parentPort.postMessage({ start: i, kind, label, facts: text });
    const started = performance.now();
    let outcome;
    let detail = '';
    try {
      const envelope = await run(name, facts);
      const wrong = validate(rule.output, envelope.answer);
      if (envelope.rule !== name) {
        outcome = 'finding';
        detail = `the envelope names rule ${JSON.stringify(envelope.rule)}`;
      } else if (wrong.length > 0) {
        outcome = 'finding';
        detail = `the answer does not fit rule.output: ${wrong.join('; ')}`;
      } else {
        outcome = 'answered';
      }
    } catch (error) {
      if (error instanceof RuleInputError && Array.isArray(error.problems) && error.problems.length > 0
        && error.problems.every(p => typeof p === 'string' && p.length > 0)) {
        outcome = 'refused';
      } else {
        outcome = 'finding';
        detail = typeof error === 'string' ? `it threw a string: ${error}`
          : `it threw ${error?.name ?? 'an error'}: ${error?.message ?? inspect(error)}`;
      }
    }
    const ms = performance.now() - started;
    if (outcome !== 'finding' && ms > CASE_LIMIT_MS) {
      outcome = 'finding';
      detail = `it took ${ms.toFixed(0)} ms, over the ${CASE_LIMIT_MS / 1000} second limit`;
    }
    counts[kind][outcome] += 1;
    parentPort.postMessage({ done: i, outcome, detail, ms });
  }
  parentPort.postMessage({ finished: true, counts });
}
