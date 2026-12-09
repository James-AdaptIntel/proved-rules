// A small JSON Schema checker with no dependencies. It runs in Node and in a browser.
//
// It understands only the keywords listed in SUPPORTED. `checkSchema` reports anything
// else, so nobody believes a rule is enforced when it is not.
//
//   validate(schema, value)  -> a list of problems; empty means the value fits
//   checkSchema(schema)      -> a list of problems with the schema itself; empty means fine

const TYPES = ['object', 'array', 'string', 'integer', 'number', 'boolean', 'null'];

export const SUPPORTED = [
  'type', 'properties', 'required', 'additionalProperties', 'items', 'enum',
  'minimum', 'maximum', 'minItems', 'maxItems', 'description', 'title', 'default',
];

const isObject = v => typeof v === 'object' && v !== null && !Array.isArray(v);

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
  return problems;
}

function check(schema, value, path, problems) {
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
    }
    if (schema.items !== undefined) value.forEach((item, i) => check(schema.items, item, at(path, i), problems));
  }
  if (isObject(value)) {
    for (const name of schema.required ?? []) {
      if (!Object.hasOwn(value, name)) problems.push(`${where(at(path, name))}: is required`);
    }
    const known = schema.properties ?? {};
    for (const [name, item] of Object.entries(value)) {
      if (Object.hasOwn(known, name)) check(known[name], item, at(path, name), problems);
      else if (schema.additionalProperties === false) problems.push(`${where(at(path, name))}: is not an expected property`);
    }
  }
}

export function checkSchema(schema, path = '') {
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
  if (schema.required !== undefined) {
    if (!Array.isArray(schema.required) || schema.required.some(r => typeof r !== 'string')) {
      say('"required" must be a list of names');
    } else {
      for (const name of schema.required) {
        if (!isObject(schema.properties) || !Object.hasOwn(schema.properties, name)) {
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
