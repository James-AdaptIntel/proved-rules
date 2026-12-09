import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

import { list, run } from '../index.mjs';
import { workedExamples } from '../lib/examples.mjs';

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
  assert.deepEqual(init.capabilities, { tools: {} });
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
  assert.deepEqual(discover.capabilities, { tools: {} });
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
    { jsonrpc: '2.0', id: 3, method: 'resources/list' },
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
