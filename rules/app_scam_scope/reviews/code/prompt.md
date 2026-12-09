You are an independent reviewer with expertise in formal methods and in testing. You are auditing the code of a finished piece of work, to be published openly in a library of rules that people and AI assistants can call: a machine-checked model, written in Bend 2, of whether an authorised push payment scam claim over Faster Payments falls within the reimbursement requirement at all, with a JavaScript wrapper and Python tests. Its 93 claims already pass the proof checker, both the fast one and the strict one whose kernel is proved in Lean, so do not look for proof errors. Look for what the checker cannot show: where the code or the tests do less than they say, where a claim is weaker than it looks, and where an input gets a wrong answer or a wrong refusal. A separate review is checking the reading against the sources. Every finding will be checked by the author by running the code, so be specific and do not soften.

## The packet

All the files are below this brief, each between `===== FILE` and `===== END OF` lines, with line numbers.

1. `README.md`: the plain-words page. "What is proved", "Use it", "Does the check catch mistakes?" and "Files" describe the code.
2. `MODEL.bend`: the model. Sums of money are split into whole millions and what is left over (`Millions{whole, left_over}`), because the checker writes numbers out one step at a time.
3. `LAWS.bend`: the 93 claims. `PROOF.bend` and `BOOL.bend`: the proofs.
4. `run_model.mjs`: the wrapper. It checks the input, splits sums of money, calls the built module (`app_scam_scope.mjs`, built from `MODEL.bend` by `bend`, not in the packet: its functions take and return the model's data as plain objects) and lays out the answer.
5. `test_model.py`: the tests. `_by_hand` writes the rule again in Python.
6. `mistakes.py`: twenty-seven deliberate mistakes, each a text replacement in `MODEL.bend` and the claim it should break. The library's checker counts one caught only when the proofs refuse it, the named claim's proof refuses it on its own, and a worked example changes.
7. `rule.json`, `examples.json`: the description and the worked examples.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); a `for h: {...}` line is a hypothesis; `{a == b : T}` is an equation at type T.

## What to audit

A. **Claims that say less than they seem.** For each law in `LAWS.bend`, is any hypothesis unsatisfiable or so narrow that the law is nearly empty? Are the helpers in `LAWS.bend` (`in_scope_somewhere`, `reimbursable_somewhere`, `followed`, `relisted`, and the fourteen that read the tests by place) written independently of the model, so that a mistake in the model cannot be repeated in the claim? Is anything the README says is proved not in fact claimed?

B. **The wrapper.** Find any input that the wrapper answers wrongly, refuses wrongly, or answers when it should refuse: dates, whole numbers near the limits, the split into millions, enterprise and charity given together or not at all, empty and repeated grounds, grounds on some payments and not others, `[]` as grounds, unknown keys, `null`, arrays with gaps, very long lists. Is the order in which it checks things ever a problem?

C. **The tests.** Does `_by_hand` repeat the model's logic so closely that a shared mistake would pass? Do the random claims reach every outcome, every test and every code? Does the comparison with `app_scam_reimbursement` (the start date) test what it says?

D. **The planted mistakes.** Are they the mistakes a tired person would make? Which plausible mistakes are not planted and would the claims catch them? Name two or three, with the claim that would catch each or the gap that would let it through.

E. **Simplify and delete.** What in the model, the claims, the wrapper or the tests could be removed or made simpler without losing anything?

## How to answer

Numbered findings, most serious first. For each: **Severity** (error: the work says or does something wrong; gap: something material is missing; improvement), **Where** (file and line), **Finding** in one or two sentences, **Evidence** (the code, and a concrete input with what comes back and what should), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually tested). No general praise and no summary of the material. Put the serious findings first and finish every finding you start.

## Files sent

- `rule/README.md`
- `rule/MODEL.bend`
- `rule/LAWS.bend`
- `rule/PROOF.bend`
- `rule/BOOL.bend`
- `rule/run_model.mjs`
- `rule/test_model.py`
- `rule/mistakes.py`
- `rule/rule.json`
- `rule/examples.json`
