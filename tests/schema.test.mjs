import assert from 'node:assert/strict';
import { test } from 'node:test';

import { checkSchema, validate } from '../lib/schema.mjs';

const ok = (schema, value) => assert.deepEqual(validate(schema, value), []);
const no = (schema, value, fragment) => {
  const problems = validate(schema, value);
  assert.ok(problems.length > 0, `expected a problem for ${JSON.stringify(value)}`);
  if (fragment) assert.ok(problems.some(p => p.includes(fragment)), problems.join(' | '));
};

test('type: each type accepts and rejects', () => {
  ok({ type: 'object' }, {});
  no({ type: 'object' }, []);
  ok({ type: 'array' }, []);
  no({ type: 'array' }, {});
  ok({ type: 'string' }, 'a');
  no({ type: 'string' }, 1);
  ok({ type: 'boolean' }, false);
  no({ type: 'boolean' }, 0);
  ok({ type: 'null' }, null);
  no({ type: 'null' }, 0);
  ok({ type: 'number' }, 1.5);
  no({ type: 'number' }, '1.5');
  no({ type: 'number' }, Infinity);
  ok({ type: 'integer' }, 7);
  no({ type: 'integer' }, 7.5);
  no({ type: 'integer' }, 2 ** 53, 'too large');
});

test('type: a list of types accepts any of them', () => {
  ok({ type: ['integer', 'null'] }, null);
  ok({ type: ['integer', 'null'] }, 3);
  no({ type: ['integer', 'null'] }, 'x', 'integer or null');
});

test('properties and required, with paths', () => {
  const schema = { type: 'object', required: ['a'], properties: { a: { type: 'integer' } } };
  ok(schema, { a: 1 });
  no(schema, {}, 'a: is required');
  no(schema, { a: 'x' }, 'a: expected integer');
});

test('additionalProperties false refuses unknown names', () => {
  const schema = { type: 'object', properties: { a: {} }, additionalProperties: false };
  ok(schema, { a: 1 });
  no(schema, { a: 1, b: 2 }, 'b: is not an expected property');
  ok({ type: 'object', properties: { a: {} } }, { a: 1, b: 2 });
});

test('items checks every element and names it', () => {
  const schema = { type: 'object', properties: { pays: { type: 'array', items: { type: 'object', properties: { pence: { type: 'integer' } } } } } };
  ok(schema, { pays: [{ pence: 1 }] });
  no(schema, { pays: [{ pence: 1 }, { pence: 'x' }] }, 'pays[1].pence: expected integer');
});

test('enum', () => {
  ok({ enum: ['a', 1, null] }, null);
  no({ enum: ['a', 1] }, 'b', 'must be one of');
});

test('minimum and maximum', () => {
  ok({ type: 'integer', minimum: 0, maximum: 5 }, 5);
  no({ type: 'integer', minimum: 0 }, -1, 'at least 0');
  no({ type: 'integer', maximum: 5 }, 6, 'at most 5');
});

test('minItems', () => {
  ok({ type: 'array', minItems: 1 }, [1]);
  no({ type: 'array', minItems: 1 }, [], 'at least 1');
});

test('maxItems', () => {
  ok({ type: 'array', maxItems: 2 }, []);
  ok({ type: 'array', maxItems: 2 }, [1, 2]);
  no({ type: 'array', maxItems: 2 }, [1, 2, 3], 'at most 2');
  no({ type: 'array', maxItems: 1 }, [1, 2], 'at most 1 item');
});

test('description, title and default are annotations only', () => {
  ok({ type: 'integer', description: 'x', title: 'y', default: 'not applied' }, 3);
  assert.deepEqual(checkSchema({ type: 'integer', description: 'x', title: 'y', default: 1 }), []);
});

test('the root is called $ in a problem', () => {
  assert.match(validate({ type: 'object' }, 1)[0], /^\$: /);
});

test('checkSchema flags keywords outside the subset', () => {
  assert.match(checkSchema({ type: 'string', minLength: 1 })[0], /"minLength" is not supported/);
  assert.match(checkSchema({ $ref: '#/defs/a' })[0], /"\$ref"/);
  const nested = checkSchema({ type: 'object', properties: { a: { type: 'array', items: { multipleOf: 2 } } } });
  assert.match(nested[0], /^a\[\]: keyword "multipleOf"/);
});

test('checkSchema flags malformed supported keywords', () => {
  assert.ok(checkSchema({ type: 'integr' }).length > 0);
  assert.ok(checkSchema({ type: 'object', additionalProperties: {} }).length > 0);
  assert.ok(checkSchema({ type: 'object', required: ['x'], properties: {} }).length > 0);
  assert.ok(checkSchema('nope').length > 0);
});

test('checkSchema refuses an enum option that is a list or an object', () => {
  for (const schema of [{ enum: [{ a: 1 }] }, { enum: [[1]] }]) {
    const problems = checkSchema(schema);
    assert.ok(problems.some(p => p.includes('"enum"')), problems.join(' | '));
  }
  assert.deepEqual(checkSchema({ enum: ['a', 1, true, null] }), []);
});

test('enum accepts its plain options and nothing else', () => {
  const schema = { enum: ['a', 1, null] };
  for (const value of ['a', 1, null]) ok(schema, value);
  for (const value of ['b', 2, '1', {}]) no(schema, value, 'must be one of');
});

test('pattern, format date, const, and conditional combinators validate and checkSchema', () => {
  const dateSchema = { type: 'string', format: 'date', pattern: '^(?:20(?:2[1-9]|[3-9]\\d)|21\\d{2})-\\d{2}-\\d{2}$' };
  assert.deepEqual(checkSchema(dateSchema), []);
  ok(dateSchema, '2024-02-29');
  ok(dateSchema, '2199-12-31');
  no(dateSchema, '2020-12-31', 'must match pattern');
  no(dateSchema, '2200-01-01', 'must match pattern');
  no(dateSchema, '2025-02-29', 'real calendar date');
  no(dateSchema, '06/07/2026', 'must match pattern');

  assert.ok(checkSchema({ type: 'string', format: 'email' }).some(p => p.includes('"format"')));
  assert.ok(checkSchema({ type: 'string', pattern: '[' }).some(p => p.includes('"pattern"')));
  assert.ok(checkSchema({ then: { type: 'string' } }).some(p => p.includes('"then"')));

  const conditional = {
    type: 'object',
    properties: { kind: { type: 'string' }, a: { type: 'integer' }, b: { type: 'integer' } },
    required: ['kind'],
    allOf: [{
      if: { properties: { kind: { const: 'x' } }, required: ['kind'] },
      then: { required: ['a'], not: { required: ['b'] } },
      else: { required: ['b'] },
    }],
  };
  assert.deepEqual(checkSchema(conditional), []);
  ok(conditional, { kind: 'x', a: 1 });
  ok(conditional, { kind: 'y', b: 2 });
  no(conditional, { kind: 'x' }, 'a: is required');
  no(conditional, { kind: 'x', a: 1, b: 2 }, 'b: is not allowed here');
  no(conditional, { kind: 'y' }, 'b: is required');
});

test('maxItems short-circuits element validation and problems list is bounded', () => {
  const arrSchema = { type: 'array', maxItems: 2, items: { type: 'object', required: ['a', 'b'], properties: { a: { type: 'integer' }, b: { type: 'integer' } } } };
  const hugeBad = Array.from({ length: 5000 }, () => ({}));
  const overMax = validate(arrSchema, hugeBad);
  assert.equal(overMax.length, 1);
  assert.match(overMax[0], /may have at most 2 items/);

  const manySchema = { type: 'array', items: { type: 'integer' } };
  const manyBad = Array.from({ length: 500 }, () => 'x');
  const capped = validate(manySchema, manyBad);
  assert.equal(capped.length, 101);
  assert.match(capped[100], /too many problems/);

  // Sparse array hole is validated as undefined rather than skipped
  const sparse = [];
  sparse.length = 2;
  no(manySchema, sparse, '[0]: expected integer');
});
