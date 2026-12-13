# The tool server

A small program that offers each rule in this library to an AI assistant as a tool, over
the Model Context Protocol (MCP). It has no dependencies. It runs on your own machine,
reads the rule files in this repository, and sends nothing anywhere.

Every folder under `rules/` that has a `rule.json` becomes one tool, named after the folder.
A new rule needs no change here.

## Connect it

From a clone of this repository, with Node 18 or later:

```bash
node mcp/server.mjs
```

Or from npm:

```bash
npx -y proved-rules
```

Most assistants that support MCP take a configuration like this. The exact place to put it
depends on the assistant:

```json
{
  "mcpServers": {
    "proved-rules": {
      "command": "npx",
      "args": ["-y", "proved-rules"]
    }
  }
}
```

For a clone, use `"command": "node"` and `"args": ["/full/path/to/mcp/server.mjs"]`.

The server talks over standard input and output, one JSON message per line, and exits when
the input closes. It speaks MCP revision 2026-07-28 (no opening handshake; each request
carries its own version) and the earlier revisions 2025-11-25, 2025-06-18, 2025-03-26 and
2024-11-05 (with the `initialize` handshake). It has been tested here only by this
repository's own tests, which play a client's side of both. It has not been tested with any
particular assistant product.

## What an answer looks like

A tool call returns the rule's answer inside an envelope that also carries its status, its
caution and its sources. This is a real result for `cdpa_duration`, called with a work made
in 1990 whose one UK author died in 2000:

```json
{
  "rule": "cdpa_duration",
  "title": "How long copyright lasts (section 12, Copyright, Designs and Patents Act 1988)",
  "answer": {
    "expires_end_of": 2070
  },
  "status": "proved",
  "reviewed_by": null,
  "caution": "Proved by machine to keep its own stated claims. That does not show the reading of the source is right. No lawyer has checked this reading of section 12. This is not legal advice, and it cannot tell you whether a real older work is in copyright, because the transitional provisions are not included.",
  "sources": [
    {
      "title": "Copyright, Designs and Patents Act 1988, section 12",
      "url": "https://www.legislation.gov.uk/ukpga/1988/48/section/12"
    },
    {
      "title": "Copyright, Designs and Patents Act 1988, section 9",
      "url": "https://www.legislation.gov.uk/ukpga/1988/48/section/9"
    },
    {
      "title": "Copyright, Designs and Patents Act 1988, section 178",
      "url": "https://www.legislation.gov.uk/ukpga/1988/48/section/178"
    }
  ],
  "applies_in": null,
  "checked_on": "2026-12-08",
  "review_by": "2027-12-08",
  "past_review_date": false,
  "not_covered": [
    "Transitional provisions: the current section 12 took effect on 1 January 1996, and older works follow further rules, so do not use this to date a real work.",
    "Crown copyright, Parliamentary copyright and certain international organisations (subsection (9)).",
    "Sound recordings, films, broadcasts and typographical arrangements, which have their own sections.",
    "Whether copyright exists at all, who owns it, moral rights and performers' rights.",
    "Whether an author's identity could be found by reasonable inquiry (section 9(5)); you supply the answer.",
    "Whether a work was made available by an authorised act; you supply the year, or null.",
    "Whether a work is computer-generated (section 178); you supply the answer.",
    "An author's nationality, the work's country of origin (section 15A) and the term that country gives; you supply them.",
    "Whether the years you give are consistent with each other; the model does not check."
  ],
  "module_sha256": "886f357623f1fcd2c3d16df0059d937fdebd24dc0f16bd69078e048ff2c018d6",
  "wrapper_sha256": "3c39d28a63f513ca549048fb31f5320cd2727518c8600854fe92a7d5bc3fb159",
  "rule_json_sha256": "eb3366f88adb642d2e3cad4d9680a61cb3434dc58e258091a8930e7db04c4500"
}
```

These three digests define the exact per-rule verification boundary on the machine answering:

- `module_sha256` is the SHA-256 of the Bend-compiled kernel (`<rule>.mjs`). Before executing, `index.mjs` hashes `<rule>.mjs` on disk and refuses the call if it does not match the digest recorded in `<rule>.mjs.sha256`.
- `wrapper_sha256` is the SHA-256 of the rule's JS wrapper (`run_model.mjs`), and `rule_json_sha256` is the SHA-256 of `rule.json`, both hashed live from disk in Node (`index.mjs`) and pinned at build time inside `browser.mjs` (verified by `check.py` via `node lib/build_browser.mjs --check`).
- Shared runtime files (`index.mjs`, `lib/envelope.mjs`, `lib/schema.mjs`, and `mcp/server.mjs`) are outside these per-rule digests and belong to the package/commit as a whole.

The assistant is told, in the server's instructions and in each tool's description, to pass
the status and caution on to the person. If the facts do not fit what the rule asks for, the
call comes back as an error result that lists each problem, so the assistant can correct it
and try again.

Two slips some models make are mended rather than refused, because what was meant is plain:
arguments sent as JSON text holding an object are read as that object, and the text `"null"`
in a field whose type allows null (and does not allow text) is read as null. Only the server
does this; a program calling the library directly must send the values themselves.

## If you build an assistant on these tools

The rule decides only if it is called, and only if its answer reaches the person. A model
offered a tool does not always call it: some answer from memory instead, and some call it
and then give a different answer of their own. Where your assistant answers questions a rule
covers:

- **Make the call yourself.** Where your model's interface lets you require a tool call
  (`tool_choice` in many of them), require this one for those questions, rather than leaving
  the choice to the model.
- **Show the tool's answer, not only the model's account of it.** Put the rule's answer, its
  status and its caution in front of the person as the tool returned them, and let the model
  explain around them. If the model's own answer differs from the rule's, the person should
  see both.
- **Let the model collect the facts.** Turning someone's description into the facts a rule
  asks for is the part a language model is for. The rule's error result names each fact that
  is missing or wrong, so the model can ask and call again.

## Resources: the readings and what is left out

Each rule also offers three resources: the readings it takes where its source leaves room,
what it leaves out, and its whole page. Their addresses are
`proved-rules://rules/<rule>/readings`, `proved-rules://rules/<rule>/left-out` and
`proved-rules://rules/<rule>/page`. An assistant lists them with `resources/list` and
fetches one with `resources/read`, which hands back the text as markdown. They are the
rule's own page (`rules/<rule>/README.md`) read from the disk beside the server, and
nothing else: no other file, no web page. A part is offered only if the page has that
heading, so a page without a readings section simply does not list one. An address that is
not one of the listed ones gets the protocol's own "Resource not found" error: code -32602
in revision 2026-07-28, and -32002 in the earlier revisions.

## Limits

- There are ten rules: how long copyright lasts (section 12 of the Copyright, Designs and
  Patents Act 1988), the Carer's Allowance weekly earnings limit, whether a lender is liable
  with a supplier (sections 75 and 75A of the Consumer Credit Act 1974), four on
  reimbursing the victim of a push payment scam (Faster Payments scope, Faster Payments
  amounts, CHAPS amounts, and Faster Payments time limits), FCA motor finance commission
  redress (CONRED 5 and 6), EU and EIB record disposition and hold gating (Regulation (EU)
  2018/1725 and Regulation 354/83), and UK transaction reporting instrument scope (UK MiFIR
  Art. 26(2), PS26/15 flexibility, and FCA MAR 14).
- None has been checked by a specialist. "Proved" means the program keeps the claims
  written about it. It does not show the rule reads the source correctly.
- A rule fills in a figure only where it holds that figure on file for the case's period
  and its description says so: the two scam reimbursement rules hold the regulator's
  maximum and maximum excess (`figures_on_file`, marked `used_when_left_out`), and the scam
  time limits hold the published bank holidays. Left out, the figure on file is used, the
  answer says which figure it used and whether it was given or on file, and a case outside
  the period the figure covers is refused rather than guessed. A figure given is used in
  its place. Any other rate or limit that can change without the rule the caller must
  give; the figures on file of the other rules are for reference, not defaults. Where a
  figure is written into the Act itself, as the price limits of section 75 are, it is part
  of the rule and the caller does not give it.
- Each rule leaves things out, listed in its `not_covered`. None of this is legal or other
  advice, and it does not decide anyone's case.
