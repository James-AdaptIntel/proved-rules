import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

import { list, run } from '../index.mjs';
import { workedExamples } from '../lib/examples.mjs';
import { SCHEME, resourcesFor, section } from '../mcp/resources.mjs';

const server = fileURLToPath(new URL('../mcp/server.mjs', import.meta.url));
const MODERN = '2026-07-28';
const meta = (extra = {}) => ({
  'io.modelcontextprotocol/protocolVersion': MODERN,
  'io.modelcontextprotocol/clientCapabilities': {},
  'io.modelcontextprotocol/clientInfo': { name: 'test', version: '0' },
  ...extra,
});

// Starts the server, sends lines, returns every line it wrote (raw) once it has exited.
function session(lines) {
  const child = spawn('node', [server], { stdio: ['pipe', 'pipe', 'pipe'] });
  let out = '';
  child.stdout.on('data', d => (out += d));
  child.stdin.end(lines.map(l => (typeof l === 'string' ? l : JSON.stringify(l))).join('\n') + '\n');
  return once(child, 'close').then(([code]) => ({ code, raw: out, replies: out.split('\n').filter(Boolean).map(l => JSON.parse(l)) }));
}

const byId = (replies, id) => replies.find(r => r.id === id);

test('legacy flow: initialize, initialized, list, call, ping', async () => {
  const [{ facts, name }] = await workedExamples(fileURLToPath(new URL('../rules/cdpa_duration/', import.meta.url))).then(e => e);
  const { code, replies } = await session([
    { jsonrpc: '2.0', id: 0, method: 'initialize', params: { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 't', version: '0' } } },
    { jsonrpc: '2.0', method: 'notifications/initialized' },
    { jsonrpc: '2.0', id: 1, method: 'ping' },
    { jsonrpc: '2.0', id: 2, method: 'tools/list' },
    { jsonrpc: '2.0', id: 3, method: 'tools/call', params: { name: 'cdpa_duration', arguments: facts } },
  ]);
  assert.equal(code, 0);
  assert.equal(replies.length, 4, 'the notification gets no reply');
  const init = byId(replies, 0).result; // id 0 must be answered
  assert.equal(init.protocolVersion, '2025-06-18');
  assert.deepEqual(init.capabilities, { tools: {}, resources: {} });
  assert.equal(init.serverInfo.name, 'uk-proved-rules');
  assert.match(init.instructions, /not legal or other advice/);
  assert.deepEqual(byId(replies, 1).result, {});
  const tools = byId(replies, 2).result;
  assert.equal('resultType' in tools, false);
  assert.deepEqual(tools.tools.map(t => t.name), list());
  assert.deepEqual(tools.tools[0].annotations, { readOnlyHint: true, idempotentHint: true, openWorldHint: false });
  assert.ok(tools.tools.every(t => !('outputSchema' in t) && t.inputSchema.type === 'object'));
  const call = byId(replies, 3).result;
  assert.equal('resultType' in call, false);
  assert.equal(call.isError, false);
  assert.deepEqual(call.structuredContent.answer, (await run('cdpa_duration', facts)).answer, name);
  assert.deepEqual(JSON.parse(call.content[0].text), call.structuredContent);
});

test('a tool says which figures on file it fills in and which are for reference only', async () => {
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'tools/list' }]);
  const described = Object.fromEntries(byId(replies, 1).result.tools.map(t => [t.name, t.description]));
  const rules = list().map(name => [name, JSON.parse(readFileSync(new URL(`../rules/${name}/rule.json`, import.meta.url), 'utf8'))]);
  for (const [name, rule] of rules) {
    const onFile = rule.figures_on_file ?? [];
    const used = onFile.filter(f => f.used_when_left_out === true);
    const reference = onFile.filter(f => f.used_when_left_out !== true);
    assert.equal(/used when you leave that input out/.test(described[name]), used.length > 0, name);
    assert.equal(/for reference only \(you must still supply them\)/.test(described[name]), reference.length > 0, name);
    for (const f of onFile) assert.ok(described[name].includes(`${f.name} = ${f.value} (${f.period})`), `${name}: ${f.name}`);
  }
  // At least one rule of each kind, so neither branch goes untested.
  assert.ok(rules.some(([, r]) => (r.figures_on_file ?? []).some(f => f.used_when_left_out === true)));
  assert.ok(rules.some(([, r]) => (r.figures_on_file ?? []).some(f => f.used_when_left_out !== true)));
});

test('legacy: an unsupported protocolVersion gets a supported one back', async () => {
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: '1999-01-01', capabilities: {} } }]);
  assert.equal(replies[0].result.protocolVersion, '2025-11-25');
});

test('legacy: tools work even if initialize was never sent', async () => {
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'tools/list' }]);
  assert.ok(replies[0].result.tools.length >= 2);
});

for (const rule of list()) {
  test(`${rule}: first worked example, legacy and modern, equals a direct call`, async () => {
    const [{ facts }] = await workedExamples(fileURLToPath(new URL(`../rules/${rule}/`, import.meta.url)));
    const direct = await run(rule, facts);
    const { replies } = await session([
      { jsonrpc: '2.0', id: 1, method: 'tools/call', params: { name: rule, arguments: facts } },
      { jsonrpc: '2.0', id: 2, method: 'tools/call', params: { name: rule, arguments: facts, _meta: meta() } },
    ]);
    assert.deepEqual(byId(replies, 1).result.structuredContent.answer, direct.answer);
    const modern = byId(replies, 2).result;
    assert.deepEqual(modern.structuredContent.answer, direct.answer);
    assert.equal(modern.structuredContent.caution, direct.caution);
  });
}

test('modern flow: discover, list, call, each stateless and fully described', async () => {
  const [{ facts }] = await workedExamples(fileURLToPath(new URL('../rules/cdpa_duration/', import.meta.url)));
  const { replies } = await session([
    { jsonrpc: '2.0', id: 'd', method: 'server/discover', params: { _meta: meta() } },
    { jsonrpc: '2.0', id: 'l', method: 'tools/list', params: { _meta: meta() } },
    { jsonrpc: '2.0', id: 'c', method: 'tools/call', params: { name: 'cdpa_duration', arguments: facts, _meta: meta() } },
  ]);
  const discover = byId(replies, 'd').result;
  assert.equal(discover.resultType, 'complete');
  assert.deepEqual(discover.supportedVersions, [MODERN]);
  assert.deepEqual(discover.capabilities, { tools: {}, resources: {} });
  assert.equal(discover.ttlMs >= 0, true);
  assert.equal(discover.cacheScope, 'public');
  assert.match(discover.instructions, /status and a caution/);
  const listed = byId(replies, 'l').result;
  assert.deepEqual(listed.tools.map(t => t.name), [...list()].sort());
  assert.equal(listed.resultType, 'complete');
  assert.equal(listed.ttlMs >= 0, true);
  assert.equal(listed.cacheScope, 'public');
  assert.equal(listed.nextCursor, undefined);
  const call = byId(replies, 'c').result;
  assert.equal(call.resultType, 'complete');
  assert.equal(call.isError, false);
  for (const result of [discover, listed, call]) {
    assert.deepEqual(result._meta['io.modelcontextprotocol/serverInfo'].name, 'uk-proved-rules');
  }
});

test('modern: tools/call works on a fresh process with no earlier request', async () => {
  const [{ facts }] = await workedExamples(fileURLToPath(new URL('../rules/cdpa_duration/', import.meta.url)));
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'tools/call', params: { name: 'cdpa_duration', arguments: facts, _meta: meta() } }]);
  assert.equal(replies[0].result.resultType, 'complete');
});

test('modern: an unsupported version gets -32022 with supported and requested', async () => {
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'tools/list', params: { _meta: meta({ 'io.modelcontextprotocol/protocolVersion': '1900-01-01' }) } }]);
  assert.equal(replies[0].error.code, -32022);
  assert.equal(replies[0].error.data.requested, '1900-01-01');
  assert.equal(replies[0].error.data.supported[0], MODERN);
  assert.ok(replies[0].error.data.supported.includes('2025-11-25'));
});

test('modern: missing clientCapabilities gets -32602', async () => {
  const bad = { 'io.modelcontextprotocol/protocolVersion': MODERN };
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'tools/list', params: { _meta: bad } }]);
  assert.equal(replies[0].error.code, -32602);
});

test('server/discover without a modern version is -32602', async () => {
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'server/discover' }]);
  assert.equal(replies[0].error.code, -32602);
});

test('invalid arguments are a tool error that lists the problems, in both eras', async () => {
  const { replies } = await session([
    { jsonrpc: '2.0', id: 1, method: 'tools/call', params: { name: 'cdpa_duration', arguments: { work: {} } } },
    { jsonrpc: '2.0', id: 2, method: 'tools/call', params: { name: 'cdpa_duration', arguments: { work: {} }, _meta: meta() } },
  ]);
  for (const id of [1, 2]) {
    const result = byId(replies, id).result;
    assert.equal(result.isError, true);
    assert.match(result.content[0].text, /work\.made: is required/);
  }
  assert.equal(byId(replies, 2).result.resultType, 'complete');
});

test('errors: unknown tool, unknown method, ping in the modern era', async () => {
  const { replies } = await session([
    { jsonrpc: '2.0', id: 1, method: 'tools/call', params: { name: 'nope', arguments: {} } },
    { jsonrpc: '2.0', id: 2, method: 'tools/call', params: { name: 'nope', arguments: {}, _meta: meta() } },
    { jsonrpc: '2.0', id: 3, method: 'prompts/list' },
    { jsonrpc: '2.0', id: 4, method: 'ping', params: { _meta: meta() } },
  ]);
  assert.equal(byId(replies, 1).error.code, -32602);
  assert.equal(byId(replies, 2).error.code, -32602);
  assert.equal(byId(replies, 3).error.code, -32601);
  assert.equal(byId(replies, 4).error.code, -32601);
});

test('a garbage line gets -32700 and the server keeps working', async () => {
  const { replies } = await session(['this is not json', { jsonrpc: '2.0', id: 5, method: 'ping' }]);
  assert.equal(replies[0].error.code, -32700);
  assert.equal('id' in replies[0], false);
  assert.deepEqual(byId(replies, 5).result, {});
});

test('requests with a bad id are refused without an id; notifications get nothing', async () => {
  const { replies } = await session([
    { jsonrpc: '2.0', id: null, method: 'ping' },
    { jsonrpc: '2.0', method: 'notifications/anything' },
    { jsonrpc: '2.0', method: 'tools/list' },
  ]);
  assert.equal(replies.length, 1);
  assert.equal(replies[0].error.code, -32600);
  assert.equal('id' in replies[0], false);
});

test('one process serves a legacy client and then a modern request', async () => {
  const { replies } = await session([
    { jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: '2025-11-25', capabilities: {} } },
    { jsonrpc: '2.0', method: 'notifications/initialized' },
    { jsonrpc: '2.0', id: 2, method: 'tools/list' },
    { jsonrpc: '2.0', id: 3, method: 'tools/list', params: { _meta: meta() } },
    { jsonrpc: '2.0', id: 4, method: 'tools/list' },
  ]);
  assert.equal('resultType' in byId(replies, 2).result, false);
  assert.equal(byId(replies, 3).result.resultType, 'complete');
  assert.equal('resultType' in byId(replies, 4).result, false);
});

test('stdout holds only JSON lines, and the process exits when stdin closes', async () => {
  const { code, raw } = await session([
    { jsonrpc: '2.0', id: 1, method: 'tools/list' },
    'garbage',
    { jsonrpc: '2.0', id: 2, method: 'server/discover', params: { _meta: meta() } },
  ]);
  assert.equal(code, 0);
  assert.ok(raw.endsWith('\n'));
  for (const line of raw.split('\n').filter(Boolean)) {
    const message = JSON.parse(line);
    assert.equal(message.jsonrpc, '2.0');
    assert.ok('result' in message || 'error' in message);
  }
});

test('a request whose jsonrpc is not "2.0", or is missing, gets -32600 with its id', async () => {
  const { replies } = await session([
    { jsonrpc: '1.0', id: 7, method: 'ping' },
    { id: 8, method: 'ping' },
    { jsonrpc: '2.0', id: 9, method: 'ping' },
  ]);
  for (const id of [7, 8]) {
    assert.equal(byId(replies, id).error.code, -32600);
    assert.equal(byId(replies, id).id, id);
  }
  assert.deepEqual(byId(replies, 9).result, {});
});

test('a batch (a JSON array) gets -32600 and the reply has no id', async () => {
  const { replies } = await session([[{ jsonrpc: '2.0', id: 1, method: 'ping' }]]);
  assert.equal(replies.length, 1);
  assert.equal(replies[0].error.code, -32600);
  assert.equal('id' in replies[0], false);
});

test('params that are not an object, and arguments that are an array, get -32602', async () => {
  const { replies } = await session([
    { jsonrpc: '2.0', id: 1, method: 'tools/list', params: 'text' },
    { jsonrpc: '2.0', id: 2, method: 'tools/call', params: { name: 'cdpa_duration', arguments: [] } },
  ]);
  assert.equal(byId(replies, 1).error.code, -32602);
  assert.equal(byId(replies, 1).id, 1);
  assert.equal(byId(replies, 2).error.code, -32602);
});

test('arguments sent as JSON text holding an object are read as that object, in both eras', async () => {
  const [{ facts }] = await workedExamples(fileURLToPath(new URL('../rules/cdpa_duration/', import.meta.url)));
  const text = JSON.stringify(facts);
  const { replies } = await session([
    { jsonrpc: '2.0', id: 1, method: 'tools/call', params: { name: 'cdpa_duration', arguments: text } },
    { jsonrpc: '2.0', id: 2, method: 'tools/call', params: { name: 'cdpa_duration', arguments: text, _meta: meta() } },
    { jsonrpc: '2.0', id: 3, method: 'tools/call', params: { name: 'cdpa_duration', arguments: '[1]' } },
    { jsonrpc: '2.0', id: 4, method: 'tools/call', params: { name: 'cdpa_duration', arguments: 'not json' } },
  ]);
  const direct = await run('cdpa_duration', facts);
  for (const id of [1, 2]) {
    assert.equal(byId(replies, id).result.isError, false);
    assert.deepEqual(byId(replies, id).result.structuredContent, direct);
  }
  for (const id of [3, 4]) assert.equal(byId(replies, id).error.code, -32602);
});

// Every place in a schema whose type allows null, as a path of property names ('[]' for items).
function nullableFields(schema, path = []) {
  const types = Array.isArray(schema.type) ? schema.type : [schema.type];
  const here = types.includes('null') ? [path] : [];
  const below = Object.entries(schema.properties ?? {}).flatMap(([k, s]) => nullableFields(s, [...path, k]));
  return [...here, ...below, ...(schema.items ? nullableFields(schema.items, [...path, '[]']) : [])];
}

// A copy of facts with the value at path replaced, through every element of an array.
function replaced(facts, path, f) {
  if (path.length === 0) return f(facts);
  const [head, ...rest] = path;
  if (head === '[]') return Array.isArray(facts) ? facts.map(v => replaced(v, rest, f)) : facts;
  if (facts === null || typeof facts !== 'object' || !(head in facts)) return facts;
  return { ...facts, [head]: replaced(facts[head], rest, f) };
}

test('the text "null" in a field that allows null is read as null; every worked example, every such field', async () => {
  const calls = [];
  const expected = [];
  for (const rule of list()) {
    const fields = nullableFields(JSON.parse(readFileSync(new URL(`../rules/${rule}/rule.json`, import.meta.url), 'utf8')).input)
      .filter(path => path.length > 0);
    for (const { facts, name } of await workedExamples(fileURLToPath(new URL(`../rules/${rule}/`, import.meta.url)))) {
      for (const path of fields) {
        let touched = false;
        const asText = replaced(facts, path, v => (v === null ? ((touched = true), 'null') : v));
        if (!touched) continue;
        calls.push({ jsonrpc: '2.0', id: calls.length, method: 'tools/call', params: { name: rule, arguments: asText } });
        expected.push([`${rule} ${name} ${path.join('.')}`, await run(rule, facts)]);
      }
    }
  }
  assert.ok(calls.length > 0, 'some worked example has a null to send as text');
  const { replies } = await session(calls);
  expected.forEach(([label, direct], id) => {
    assert.equal(byId(replies, id).result.isError, false, label);
    assert.deepEqual(byId(replies, id).result.structuredContent, direct, label);
  });
});

test('the text "null" is still refused where null is not allowed, and run() itself is unchanged', async () => {
  const [{ facts }] = await workedExamples(fileURLToPath(new URL('../rules/cdpa_duration/', import.meta.url)));
  const bad = { ...facts, work: { ...facts.work, made: 'null' } };
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'tools/call', params: { name: 'cdpa_duration', arguments: bad } }]);
  assert.equal(byId(replies, 1).result.isError, true);
  assert.match(byId(replies, 1).result.content[0].text, /work\.made/);
  const nullable = nullableFields(JSON.parse(readFileSync(new URL('../rules/cdpa_duration/rule.json', import.meta.url), 'utf8')).input)
    .find(path => path.length === 2 && path[0] === 'work');
  await assert.rejects(run('cdpa_duration', replaced(facts, nullable, () => 'null')));
});

const resourceUris = () => list().flatMap(name => ['page', 'readings', 'left-out'].map(part => `${SCHEME}${name}/${part}`));

test('resources/list, legacy: three parts per rule, no text, no resultType', async () => {
  const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'resources/list' }]);
  const result = byId(replies, 1).result;
  assert.equal('resultType' in result, false);
  assert.equal(result.nextCursor, undefined);
  assert.deepEqual(result.resources.map(r => r.uri), resourceUris());
  for (const resource of result.resources) {
    assert.deepEqual(Object.keys(resource).sort(), ['description', 'mimeType', 'name', 'title', 'uri']);
    assert.equal(resource.mimeType, 'text/markdown');
    assert.equal('text' in resource, false);
  }
});

test('resources/list, modern: wrapped and cached, same uris as legacy', async () => {
  const { replies } = await session([
    { jsonrpc: '2.0', id: 'l', method: 'resources/list' },
    { jsonrpc: '2.0', id: 'm', method: 'resources/list', params: { _meta: meta() } },
  ]);
  const legacy = byId(replies, 'l').result;
  const modern = byId(replies, 'm').result;
  assert.equal(modern.resultType, 'complete');
  assert.equal(modern.ttlMs >= 0, true);
  assert.equal(modern.cacheScope, 'public');
  assert.equal(modern.nextCursor, undefined);
  assert.deepEqual(modern._meta['io.modelcontextprotocol/serverInfo'].name, 'uk-proved-rules');
  assert.deepEqual(modern.resources.map(r => r.uri), legacy.resources.map(r => r.uri));
});

test('resources/read serves each part of a rule in both eras', async () => {
  const parts = ['page', 'readings', 'left-out'];
  const requests = [];
  for (const part of parts) {
    requests.push({ jsonrpc: '2.0', id: `l-${part}`, method: 'resources/read', params: { uri: `${SCHEME}cdpa_duration/${part}` } });
    requests.push({ jsonrpc: '2.0', id: `m-${part}`, method: 'resources/read', params: { uri: `${SCHEME}cdpa_duration/${part}`, _meta: meta() } });
  }
  const { replies } = await session(requests);
  const page = readFileSync(fileURLToPath(new URL('../rules/cdpa_duration/README.md', import.meta.url)), 'utf8');
  for (const part of parts) {
    for (const era of ['l', 'm']) {
      const result = byId(replies, `${era}-${part}`).result;
      assert.equal(result.contents.length, 1);
      assert.equal(result.contents[0].uri, `${SCHEME}cdpa_duration/${part}`);
      assert.equal(result.contents[0].mimeType, 'text/markdown');
      if (era === 'm') {
        assert.equal(result.resultType, 'complete');
        assert.equal(result.ttlMs >= 0, true);
        assert.equal(result.cacheScope, 'public');
      }
    }
    const text = byId(replies, `l-${part}`).result.contents[0].text;
    if (part === 'page') assert.equal(text, page);
    if (part === 'readings') {
      assert.ok(text.startsWith('## Which reading this takes'));
      assert.equal(text.split('\n').filter(l => l.startsWith('## ')).length, 1);
    }
    if (part === 'left-out') assert.ok(text.startsWith('## What is left out'));
  }
  const carers = await session([{ jsonrpc: '2.0', id: 1, method: 'resources/read', params: { uri: `${SCHEME}carers_allowance_earnings/readings` } }]);
  assert.ok(byId(carers.replies, 1).result.contents[0].text.startsWith('## Readings taken'));
});

test('resources/read: an unknown address is not found, by the code of its era', async () => {
  const unknown = [
    `${SCHEME}nope/page`,
    `${SCHEME}cdpa_duration/nope`,
    `${SCHEME}cdpa_duration/../../package.json`,
    'file:///etc/passwd',
  ];
  const requests = [];
  let id = 0;
  for (const uri of unknown) {
    requests.push({ jsonrpc: '2.0', id: id++, method: 'resources/read', params: { uri } });
    requests.push({ jsonrpc: '2.0', id: id++, method: 'resources/read', params: { uri, _meta: meta() } });
  }
  const { replies } = await session(requests);
  for (let i = 0; i < id; i++) {
    const error = byId(replies, i).error;
    assert.equal(error.message, 'Resource not found');
    assert.equal(error.code, i % 2 === 0 ? -32002 : -32602);
    assert.equal(error.data.uri, unknown[Math.floor(i / 2)]);
  }
});

test('resources/read: a missing uri or one that is not a string is -32602 in both eras', async () => {
  const { replies } = await session([
    { jsonrpc: '2.0', id: 1, method: 'resources/read' },
    { jsonrpc: '2.0', id: 2, method: 'resources/read', params: { _meta: meta() } },
    { jsonrpc: '2.0', id: 3, method: 'resources/read', params: { uri: 7 } },
    { jsonrpc: '2.0', id: 4, method: 'resources/read', params: { uri: 7, _meta: meta() } },
  ]);
  for (const id of [1, 2, 3, 4]) assert.equal(byId(replies, id).error.code, -32602);
});

test('resources/templates/list is an empty list in both eras', async () => {
  const { replies } = await session([
    { jsonrpc: '2.0', id: 1, method: 'resources/templates/list' },
    { jsonrpc: '2.0', id: 2, method: 'resources/templates/list', params: { _meta: meta() } },
  ]);
  assert.deepEqual(byId(replies, 1).result, { resourceTemplates: [] });
  const modern = byId(replies, 2).result;
  assert.equal(modern.resultType, 'complete');
  assert.deepEqual(modern.resourceTemplates, []);
});

for (const revision of ['2025-11-25', '2025-06-18', '2025-03-26', '2024-11-05']) {
  test(`initialize at ${revision} declares resources`, async () => {
    const { replies } = await session([{ jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: revision, capabilities: {} } }]);
    assert.deepEqual(byId(replies, 1).result.capabilities.resources, {});
  });
}

test('resources.mjs: a page without the headings offers only its whole page', () => {
  const page = '# A rule\n\nSome words.\n';
  assert.equal(section(page, ['Readings taken', 'Which reading']), null);
  assert.equal(section(page, ['What is left out']), null);
  assert.deepEqual(resourcesFor('x', 'X', page).map(r => r.uri), [`${SCHEME}x/page`]);
  assert.equal(resourcesFor('x', 'X', page)[0].text, page);
});

test('resources.mjs: a ## line inside a code fence is not a heading', () => {
  const page = '## Readings taken\n\n```\n## What is left out\n```\n\nStill the readings section.\n';
  assert.equal(section(page, ['What is left out']), null);
  assert.ok(section(page, ['Readings taken']).includes('## What is left out'));
});

test('resources.mjs: a section ends at the next ## heading and keeps its ### parts', () => {
  const page = '## Readings taken\n\n### One reading\n\nWords.\n\n## Next section\n\nMore.\n';
  assert.equal(section(page, ['Readings taken']), '## Readings taken\n\n### One reading\n\nWords.\n');
});

test('resources.mjs: the heading match ignores case, and the last section runs to the end', () => {
  const page = '## First\n\nWords.\n\n## what is LEFT OUT\n\nEnds here.\n\n\n';
  assert.equal(section(page, ['WHAT IS LEFT OUT']), '## what is LEFT OUT\n\nEnds here.\n');
});
