#!/usr/bin/env node
// A Model Context Protocol server over stdio, with no dependencies. It offers every rule
// that has a rule.json as one tool, and each rule's own page as resources (its readings,
// what it leaves out and the whole page), so a new rule needs no change here.
//
// It speaks two eras of the protocol (https://modelcontextprotocol.io/specification):
//   modern  2026-07-28: no handshake; every request carries params._meta with the protocol
//           version and client capabilities; results carry resultType; server/discover.
//   legacy  2025-11-25, 2025-06-18, 2025-03-26, 2024-11-05: the initialize handshake.
// A request with params._meta["io.modelcontextprotocol/protocolVersion"] is modern. Any
// other request is served the legacy way, even if initialize was never sent.
//
// Messages are one JSON object per line. Only protocol messages go to stdout; anything
// else goes to stderr. The server exits when stdin closes.
import { readFileSync } from 'node:fs';
import { createInterface } from 'node:readline';

import { RuleInputError, describe, list, run, statusSentence } from '../index.mjs';
import { supersededSentence } from '../lib/envelope.mjs';
import { resourcesFor } from './resources.mjs';

const MODERN = '2026-07-28';
const LEGACY = ['2025-11-25', '2025-06-18', '2025-03-26', '2024-11-05'];
const PV = 'io.modelcontextprotocol/protocolVersion';
const CAPS = 'io.modelcontextprotocol/clientCapabilities';
const SERVER_INFO = 'io.modelcontextprotocol/serverInfo';

const { version } = JSON.parse(readFileSync(new URL('../package.json', import.meta.url), 'utf8'));
const serverInfo = { name: 'proved-rules', version };

const INSTRUCTIONS =
  'These tools work out UK rules from facts the caller supplies. Every answer carries a status and a caution: ' +
  'pass both on to the person, in your own words if you like, but do not drop them. ' +
  'Each rule also offers resources: the readings it takes, what it leaves out and its whole page. Read them when a ' +
  'case turns on how the source is read or may fall outside the rule. ' +
  'A rule fills in a figure such as a rate, a limit or a list of bank holidays only where its description says it ' +
  'holds that figure on file and uses it when the input is left out. The answer then says which figure it used and ' +
  'whether it was given or on file, and a case outside the period the figure on file covers is refused, not guessed. ' +
  'Ask the person for any other figure. This is not legal or other advice.';

// How long a client may reuse tools/list, server/discover and the resources listings (one
// hour). The tools and the rule pages do not change while the process runs.
const CACHE = { ttlMs: 3600000, cacheScope: 'public' };

class ProtocolError extends Error {
  constructor(code, message, data) {
    super(message);
    this.code = code;
    this.data = data;
  }
}

const isObject = v => typeof v === 'object' && v !== null && !Array.isArray(v);

function tools() {
  return list().map(name => {
    const rule = describe(name);
    const status = statusSentence(rule);
    // For a rule whose source has since been replaced: which rule follows it now.
    const superseded = supersededSentence(rule) ? ` ${supersededSentence(rule)}` : '';
    // Figures the rule fills in when their input is left out, and figures kept for reference
    // only, which the caller must still supply.
    const shown = list => list.map(f => `${f.name} = ${f.value} (${f.period})`).join('; ');
    const onFile = rule.figures_on_file ?? [];
    const used = onFile.filter(f => f.used_when_left_out === true);
    const reference = onFile.filter(f => f.used_when_left_out !== true);
    const figures = (used.length ? ` Figures on file, used when you leave that input out (the answer says which it used): ${shown(used)}.` : '')
      + (reference.length ? ` Figures on file for reference only (you must still supply them): ${shown(reference)}.` : '');
    return {
      name: rule.name,
      title: rule.title,
      description: `${rule.question} ${status} ${rule.caution}${superseded} Not covered: ${rule.not_covered.join(' ')}${figures}`,
      inputSchema: rule.input,
      annotations: { readOnlyHint: true, idempotentHint: true, openWorldHint: false },
    };
  });
}

// The resources of every rule that has a page, read from disk on each call the way tools()
// is. A rule folder with no README.md has no resources. The list holds the text too; the
// list method strips it, so listing and reading see the same set.
function resources() {
  const out = [];
  for (const name of list()) {
    let markdown;
    try {
      markdown = readFileSync(new URL(`../rules/${name}/README.md`, import.meta.url), 'utf8');
    } catch {
      continue;
    }
    out.push(...resourcesFor(name, describe(name).title, markdown));
  }
  return out;
}

function listResources() {
  return resources().map(({ text, ...rest }) => rest);
}

// The not-found code is the protocol's own rule: -32002 up to revision 2025-11-25,
// -32602 from revision 2026-07-28. A uri is found only by exact match against the list;
// the uri never becomes a file path.
function readResource(params, notFoundCode) {
  if (typeof params.uri !== 'string') throw new ProtocolError(-32602, 'resources/read needs a uri');
  const found = resources().find(resource => resource.uri === params.uri);
  if (!found) throw new ProtocolError(notFoundCode, 'Resource not found', { uri: params.uri });
  return { contents: [{ uri: found.uri, mimeType: 'text/markdown', text: found.text }] };
}

// Two slips some models make when they call a tool, mended here rather than refused, since
// what was meant is plain. Both happen only in the server; a program calling run() directly
// gets no such help.
//   - The arguments sent as JSON text holding an object, rather than as the object.
//   - The text "null" in a field whose type allows null and does not allow text: the field
//     cannot hold that text, so it can only mean null.
function parseArguments(raw) {
  if (typeof raw !== 'string') return raw;
  try {
    const parsed = JSON.parse(raw);
    return isObject(parsed) ? parsed : raw;
  } catch {
    return raw;
  }
}

function nullText(value, schema) {
  if (!isObject(schema)) return value;
  const types = Array.isArray(schema.type) ? schema.type : [schema.type];
  if (value === 'null' && types.includes('null') && !types.includes('string')) return null;
  if (isObject(value) && isObject(schema.properties)) {
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, nullText(v, Object.hasOwn(schema.properties, k) ? schema.properties[k] : undefined)]));
  }
  if (Array.isArray(value) && isObject(schema.items)) {
    if (schema.maxItems !== undefined && value.length > schema.maxItems) return value;
    return value.map(v => nullText(v, schema.items));
  }
  return value;
}

async function callTool(params) {
  if (!isObject(params) || typeof params.name !== 'string') throw new ProtocolError(-32602, 'tools/call needs a tool name');
  if (!list().includes(params.name)) throw new ProtocolError(-32602, `Unknown tool: ${params.name}`);
  const raw = parseArguments(params.arguments ?? {});
  if (!isObject(raw)) throw new ProtocolError(-32602, 'arguments must be an object');
  const args = nullText(raw, describe(params.name).input);
  try {
    const envelope = await run(params.name, args);
    return {
      content: [{ type: 'text', text: JSON.stringify(envelope, null, 2) }],
      structuredContent: envelope,
      isError: false,
    };
  } catch (error) {
    if (error instanceof RuleInputError) {
      const MAX_SHOWN = 50;
      const shown = error.problems.slice(0, MAX_SHOWN).map(p => `- ${p}`);
      if (error.problems.length > MAX_SHOWN) {
        shown.push(`- ... and ${error.problems.length - MAX_SHOWN} more`);
      }
      const text = `These facts were not accepted, so nothing was worked out. Correct them and call again:\n${shown.join('\n')}`;
      return { content: [{ type: 'text', text }], isError: true };
    }
    throw error;
  }
}

async function modern(method, params) {
  const meta = params._meta;
  if (meta[PV] !== MODERN) {
    throw new ProtocolError(-32022, 'Unsupported protocol version', { supported: [MODERN, ...LEGACY], requested: meta[PV] });
  }
  if (!isObject(meta[CAPS])) {
    throw new ProtocolError(-32602, `Invalid params: _meta["${CAPS}"] is required`);
  }
  const wrap = result => ({ resultType: 'complete', ...result, _meta: { [SERVER_INFO]: serverInfo } });
  switch (method) {
    case 'server/discover':
      return wrap({ supportedVersions: [MODERN], capabilities: { tools: {}, resources: {} }, instructions: INSTRUCTIONS, ...CACHE });
    case 'tools/list':
      return wrap({ tools: tools(), ...CACHE });
    case 'tools/call':
      return wrap(await callTool(params));
    case 'resources/list':
      return wrap({ resources: listResources(), ...CACHE });
    case 'resources/read':
      return wrap({ ...readResource(params, -32602), ...CACHE });
    case 'resources/templates/list':
      return wrap({ resourceTemplates: [], ...CACHE });
    default:
      throw new ProtocolError(-32601, `Method not found: ${method}`);
  }
}

async function legacy(method, params) {
  switch (method) {
    case 'initialize': {
      if (typeof params.protocolVersion !== 'string') throw new ProtocolError(-32602, 'initialize needs a protocolVersion');
      return {
        protocolVersion: LEGACY.includes(params.protocolVersion) ? params.protocolVersion : LEGACY[0],
        capabilities: { tools: {}, resources: {} },
        serverInfo,
        instructions: INSTRUCTIONS,
      };
    }
    case 'ping':
      return {};
    case 'tools/list':
      return { tools: tools() };
    case 'tools/call':
      return callTool(params);
    case 'resources/list':
      return { resources: listResources() };
    case 'resources/read':
      return readResource(params, -32002);
    case 'resources/templates/list':
      return { resourceTemplates: [] };
    case 'server/discover':
      throw new ProtocolError(-32602, `Invalid params: server/discover needs _meta["${PV}"]`);
    default:
      throw new ProtocolError(-32601, `Method not found: ${method}`);
  }
}

// Returns the message to send back, or null when none is due.
async function handle(message) {
  if (!isObject(message) || Array.isArray(message)) {
    return { jsonrpc: '2.0', error: { code: -32600, message: 'Invalid request: expected one JSON object' } };
  }
  if (typeof message.method !== 'string') return null; // a response from the client: nothing to answer
  if (!('id' in message)) return null; // a notification: never answered
  const { id } = message;
  if (typeof id !== 'string' && typeof id !== 'number') {
    return { jsonrpc: '2.0', error: { code: -32600, message: 'Invalid request: id must be a string or a number' } };
  }
  if (message.jsonrpc !== '2.0') {
    return { jsonrpc: '2.0', id, error: { code: -32600, message: 'Invalid request: "jsonrpc" must be "2.0"' } };
  }
  const params = message.params ?? {};
  try {
    if (!isObject(params)) throw new ProtocolError(-32602, 'params must be an object');
    const isModern = isObject(params._meta) && params._meta[PV] !== undefined;
    const result = isModern ? await modern(message.method, params) : await legacy(message.method, params);
    return { jsonrpc: '2.0', id, result };
  } catch (error) {
    if (error instanceof ProtocolError) {
      return { jsonrpc: '2.0', id, error: { code: error.code, message: error.message, ...(error.data ? { data: error.data } : {}) } };
    }
    console.error(error);
    return { jsonrpc: '2.0', id, error: { code: -32603, message: `Internal error: ${error?.message ?? String(error)}` } };
  }
}

const send = message => process.stdout.write(`${JSON.stringify(message)}\n`);
process.stdout.on('error', () => {}); // the client went away

const pending = new Set();
const lines = createInterface({ input: process.stdin, crlfDelay: Infinity });
lines.on('line', line => {
  if (line.trim() === '') return;
  let message;
  try {
    message = JSON.parse(line);
  } catch {
    send({ jsonrpc: '2.0', error: { code: -32700, message: 'Parse error' } });
    return;
  }
  const job = handle(message).then(reply => reply && send(reply));
  pending.add(job);
  job.finally(() => pending.delete(job));
});
lines.on('close', async () => {
  await Promise.allSettled([...pending]);
});
