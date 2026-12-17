// A small JSON Schema checker with no dependencies. It runs in Node and in a browser.
//
// It understands only the keywords listed in SUPPORTED. `checkSchema` reports anything
// else, so nobody believes a rule is enforced when it is not.
//
//   validate(schema, value)  -> a list of problems; empty means the value fits
//   checkSchema(schema)      -> a list of problems with the schema itself; empty means fine

const TYPES = ['object', 'array', 'string', 'integer', 'number', 'boolean', 'null'];
const FORMATS = ['date'];
const MAX_PROBLEMS = 100;
const MAX_PATTERN_CACHE = 256;
const PATTERN_CACHE = new Map();

function compilePattern(src) {
  let re = PATTERN_CACHE.get(src);
  if (!re) {
    if (PATTERN_CACHE.size >= MAX_PATTERN_CACHE) PATTERN_CACHE.clear();
    re = new RegExp(src);
    PATTERN_CACHE.set(src, re);
  }
  return re;
}

export const SUPPORTED = [
  'type', 'properties', 'required', 'additionalProperties', 'items', 'enum', 'const',
  'minimum', 'maximum', 'minItems', 'maxItems', 'pattern', 'format',
  'allOf', 'anyOf', 'oneOf', 'not', 'if', 'then', 'else',
  'description', 'title', 'default',
];

const isObject = v => typeof v === 'object' && v !== null && !Array.isArray(v);

const isIsoDate = v => {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(v)) return false;
  const [y, m, d] = v.split('-').map(Number);
  const date = new Date(Date.UTC(y, m - 1, d));
  return date.getUTCFullYear() === y && date.getUTCMonth() === m - 1 && date.getUTCDate() === d;
};

const kind = v => {
  if (v === null) return 'null';
  if (Array.isArray(v)) return 'array';
  if (Number.isInteger(v)) return 'integer';
  return typeof v;
};

const is = (type, v) => {
  switch (type) {
    case 'object': return isObject(v);
    case 'array': return Array.isArray(v);
    case 'string': return typeof v === 'string';
    case 'integer': return Number.isSafeInteger(v);
    case 'number': return typeof v === 'number' && Number.isFinite(v);
    case 'boolean': return typeof v === 'boolean';
    case 'null': return v === null;
    default: return false;
  }
};

const at = (path, key) => (typeof key === 'number' ? `${path}[${key}]` : path ? `${path}.${key}` : key);

const where = path => path || '$';

export function validate(schema, value) {
  const problems = [];
  check(schema, value, '', problems);
  if (problems.length > MAX_PROBLEMS) {
    problems.length = MAX_PROBLEMS;
    problems.push('too many problems; remaining checks skipped');
  }
  return problems;
}

function check(schema, value, path, problems) {
  if (problems.length > MAX_PROBLEMS) return;
  const say = text => problems.push(`${where(path)}: ${text}`);
  if (schema.type !== undefined) {
    const wanted = Array.isArray(schema.type) ? schema.type : [schema.type];
    if (!wanted.some(t => is(t, value))) {
      const got = typeof value === 'number' && !Number.isFinite(value) ? 'a non-finite number'
        : typeof value === 'number' && Number.isInteger(value) && !Number.isSafeInteger(value) ? 'an integer too large to be exact'
        : kind(value);
      say(`expected ${wanted.join(' or ')}, got ${got}`);
      return;
    }
  }
  if (schema.enum !== undefined && !schema.enum.includes(value)) {
    say(`must be one of ${schema.enum.map(o => JSON.stringify(o)).join(', ')}`);
  }
  if (Object.hasOwn(schema, 'const') && value !== schema.const) {
    say(`must be ${JSON.stringify(schema.const)}`);
  }
  if (typeof value === 'string') {
    if (schema.pattern !== undefined && !compilePattern(schema.pattern).test(value)) {
      say(`must match pattern ${schema.pattern}`);
    }
    if (schema.format === 'date' && !isIsoDate(value)) {
      say('must be a real calendar date written YYYY-MM-DD');
    }
  }
  if (typeof value === 'number') {
    if (schema.minimum !== undefined && value < schema.minimum) say(`must be at least ${schema.minimum}`);
    if (schema.maximum !== undefined && value > schema.maximum) say(`must be at most ${schema.maximum}`);
  }
  if (Array.isArray(value)) {
    if (schema.minItems !== undefined && value.length < schema.minItems) {
      say(`needs at least ${schema.minItems} item${schema.minItems === 1 ? '' : 's'}`);
    }
    if (schema.maxItems !== undefined && value.length > schema.maxItems) {
      say(`may have at most ${schema.maxItems} item${schema.maxItems === 1 ? '' : 's'}`);
      return;
    }
    if (schema.items !== undefined) {
      for (let i = 0; i < value.length; i += 1) {
        if (problems.length > MAX_PROBLEMS) return;
        check(schema.items, value[i], at(path, i), problems);
      }
    }
  }
  if (isObject(value)) {
    for (const name of schema.required ?? []) {
      if (problems.length > MAX_PROBLEMS) return;
      if (!Object.hasOwn(value, name)) problems.push(`${where(at(path, name))}: is required`);
    }
    const known = schema.properties ?? {};
    for (const [name, item] of Object.entries(value)) {
      if (problems.length > MAX_PROBLEMS) return;
      if (Object.hasOwn(known, name)) check(known[name], item, at(path, name), problems);
      else if (schema.additionalProperties === false) problems.push(`${where(at(path, name))}: is not an expected property`);
    }
  }
  if (Array.isArray(schema.allOf)) {
    for (const sub of schema.allOf) {
      if (problems.length > MAX_PROBLEMS) return;
      check(sub, value, path, problems);
    }
  }
  if (problems.length > MAX_PROBLEMS) return;
  if (Array.isArray(schema.anyOf)) {
    const matched = schema.anyOf.some(sub => {
      const subProblems = [];
      check(sub, value, path, subProblems);
      return subProblems.length === 0;
    });
    if (!matched) say('must match at least one allowed schema');
  }
  if (problems.length > MAX_PROBLEMS) return;
  if (Array.isArray(schema.oneOf)) {
    let matches = 0;
    for (const sub of schema.oneOf) {
      const subProblems = [];
      check(sub, value, path, subProblems);
      if (subProblems.length === 0) {
        matches += 1;
        if (matches > 1) break;
      }
    }
    if (matches !== 1) say(matches === 0 ? 'did not match any allowed schema' : 'matched more than one schema');
  }
  if (problems.length > MAX_PROBLEMS) return;
  if (schema.not !== undefined) {
    const nested = [];
    check(schema.not, value, path, nested);
    if (nested.length === 0) {
      if (isObject(schema.not) && Array.isArray(schema.not.required)
          && Object.keys(schema.not).every(k => k === 'required' || k === 'description' || k === 'title')) {
        for (const name of schema.not.required) {
          if (isObject(value) && Object.hasOwn(value, name)) {
            problems.push(`${where(at(path, name))}: is not allowed here`);
          }
        }
      } else {
        say('must not match disallowed schema');
      }
    }
  }
  if (problems.length > MAX_PROBLEMS) return;
  if (schema.if !== undefined) {
    const cond = [];
    check(schema.if, value, path, cond);
    if (cond.length === 0) {
      if (schema.then !== undefined) check(schema.then, value, path, problems);
    } else if (schema.else !== undefined) {
      check(schema.else, value, path, problems);
    }
  }
}

export function checkSchema(schema, path = '', enclosingProperties = null) {
  const problems = [];
  const say = text => problems.push(`${where(path)}: ${text}`);
  if (!isObject(schema)) {
    say('a schema must be an object');
    return problems;
  }
  for (const key of Object.keys(schema)) {
    if (!SUPPORTED.includes(key)) say(`keyword "${key}" is not supported by lib/schema.mjs, so it would not be enforced`);
  }
  if (schema.type !== undefined) {
    const types = Array.isArray(schema.type) ? schema.type : [schema.type];
    if (types.length === 0 || types.some(t => !TYPES.includes(t))) say(`"type" must be one or more of ${TYPES.join(', ')}`);
  }
  if (schema.properties !== undefined) {
    if (!isObject(schema.properties)) say('"properties" must be an object');
    else {
      for (const [name, sub] of Object.entries(schema.properties)) {
        problems.push(...checkSchema(sub, at(path, name)));
      }
    }
  }
  const knownProps = isObject(schema.properties) ? schema.properties : enclosingProperties;
  if (schema.required !== undefined) {
    if (!Array.isArray(schema.required) || schema.required.some(r => typeof r !== 'string')) {
      say('"required" must be a list of names');
    } else {
      for (const name of schema.required) {
        if (!isObject(knownProps) || !Object.hasOwn(knownProps, name)) {
          say(`"required" names "${name}", which is not under "properties"`);
        }
      }
    }
  }
  if (schema.additionalProperties !== undefined && typeof schema.additionalProperties !== 'boolean') {
    say('"additionalProperties" must be true or false');
  }
  if (schema.items !== undefined) problems.push(...checkSchema(schema.items, `${path}[]`));
  if (schema.enum !== undefined) {
    if (!Array.isArray(schema.enum) || schema.enum.length === 0) say('"enum" must be a non-empty list');
    // Options are compared as plain values, so a list or an object as an option would never match.
    else if (schema.enum.some(option => typeof option === 'object' && option !== null)) {
      say('"enum" options must each be text, a number, true, false or null');
    }
  }
  if (Object.hasOwn(schema, 'const') && typeof schema.const === 'object' && schema.const !== null) {
    say('"const" must be text, a number, true, false or null');
  }
  if (schema.pattern !== undefined) {
    if (typeof schema.pattern !== 'string') say('"pattern" must be text');
    else {
      try {
        new RegExp(schema.pattern);
      } catch {
        say('"pattern" must be a valid regular expression');
      }
    }
  }
  if (schema.format !== undefined && !FORMATS.includes(schema.format)) {
    say(`"format" must be one of ${FORMATS.join(', ')}`);
  }
  for (const key of ['allOf', 'anyOf', 'oneOf']) {
    if (schema[key] !== undefined) {
      if (!Array.isArray(schema[key]) || schema[key].length === 0) say(`"${key}" must be a non-empty list`);
      else {
        schema[key].forEach((sub, i) => problems.push(...checkSchema(sub, `${path}[${key}][${i}]`, knownProps)));
      }
    }
  }
  if (schema.not !== undefined) {
    problems.push(...checkSchema(schema.not, `${path}[not]`, knownProps));
  }
  if ((schema.then !== undefined || schema.else !== undefined) && schema.if === undefined) {
    say('"then" or "else" requires "if"');
  }
  for (const key of ['if', 'then', 'else']) {
    if (schema[key] !== undefined) {
      problems.push(...checkSchema(schema[key], `${path}[${key}]`, knownProps));
    }
  }
  for (const key of ['minimum', 'maximum']) {
    if (schema[key] !== undefined && typeof schema[key] !== 'number') say(`"${key}" must be a number`);
  }
  for (const key of ['minItems', 'maxItems']) {
    if (schema[key] !== undefined && !(Number.isSafeInteger(schema[key]) && schema[key] >= 0)) {
      say(`"${key}" must be a whole number`);
    }
  }
  for (const key of ['description', 'title']) {
    if (schema[key] !== undefined && typeof schema[key] !== 'string') say(`"${key}" must be text`);
  }
  return problems;
}
