# Starter prompt for a new rule

A prompt to give a coding assistant so it can draft a new rule with you. It works best with
an assistant that can read this repository and run commands in your copy of it, because the
proof checker is what keeps the work honest.

Before you start: clone the repository, install the tools listed in
[CONTRIBUTING.md](CONTRIBUTING.md), and have the exact text of your rule to hand, with a
link to where it is published.

Copy everything below the line, fill in the three parts in square brackets, and send it.

---

I want to add a new rule to this repository, which is a library of UK rules written in
Bend 2 with machine-checked proofs. Read `CONTRIBUTING.md` and the whole of
`rules/cdpa_duration/` before you do anything: that folder is the pattern to follow.

The rule: [NAME OF THE RULE, IN A FEW WORDS]

Where it is published: [LINK]

Its exact text:

[PASTE THE SOURCE TEXT HERE]

Bend 2 is a new language and you may not know it. Learn its syntax from the rules in
`rules/` and from what the checker tells you, not from memory. Run `bend PROOF.bend` after
every change and read its output. Do not tell me something passes unless you have run it
and seen it pass.

Work in this order, and stop after step 1 for me to read it.

1. **Readings first, no code.** Create `rules/<name>/README.md` with:
   - the source, quoted exactly, with the link and today's date;
   - the facts the rule needs as inputs;
   - a numbered list of every place where the wording leaves a choice, the reading you
     propose, and what the other reading would change;
   - the facts the rule takes as already decided by someone else;
   - what you propose to leave out of this first version.
   Do not smooth over an ambiguity or fill a gap with a guess. If the text does not say,
   put it on the list. Then stop and show me.

2. **The rule.** Write `MODEL.bend` as a function from the facts to an answer. Keep it
   small and close to the wording.
   Do not write the number and Boolean lemmas, or date functions, again: import them from
   `base/` (`import ../../base/NAT.bend as N`, `../../base/BOOL.bend as B`,
   `../../base/DATE.bend as D`) and read what is there first. Add to `base/` only what a
   second rule needs, with its claim, proof and a planted mistake, and run
   `python3 check.py base` after any change to it. A change to `base/DATE.bend` also means
   rebuilding every rule whose `MODEL.bend` imports it (find them with
   `grep -l "base/DATE.bend" rules/*/MODEL.bend`) and running `python3 check.py` on each. List each base file your `MODEL.bend`
   imports in the `shasum` line of `build.sh`, as `rules/chaps_scam_reimbursement/build.sh`
   does.

3. **The claims.** Write `LAWS.bend`: statements that must hold in every case. Cover the
   edges (exactly the limit, one over), order (the order of a list makes no difference),
   direction (more of one thing never gives less of another), bounds, and one claim for
   each thing the source says in terms. Write the numbers out in the claims; do not borrow
   them from the rule. Add each claim to the README in plain words beside the wording it
   comes from.

4. **The proofs.** Write `PROOF.bend` until both of these pass:

       bend PROOF.bend
       bend PROOF.bend --verdict

   If a claim will not prove, tell me. It may be the rule that is wrong, or the claim. Do
   not weaken a claim to get it through without saying so.

5. **Worked examples.** Write at least 15 cases in `examples.json`, each worked out from
   the wording and not from the rule, with the expected answer and the provision it comes
   from. Aim them at the edges. Use invented facts, never a real person's. Then write
   `run_model.mjs` (exporting `run(facts)`) and `test_model.py`, following the ones in
   `rules/cdpa_duration/`. Also write `rule.json`, describing the inputs and the answer, the
   status, the sources with links and the dates, as in `rules/cdpa_duration/rule.json`.
   Then write `figures.json`, as CONTRIBUTING.md sets out: for every number and comparison
   in `MODEL.bend`, the words of the source it comes from, or why it does not come from
   them, and worked examples at, below and above each line the source draws. If a number or
   a comparison does not match the words, tell me; do not shape the entry to fit the code.

6. **Planted mistakes.** Write `mistakes.py` with at least 10 deliberate errors in the
   rule (a number off by one, a condition swapped, a clause dropped), each naming the claim
   in `LAWS.bend` it should make false, in the shape of `rules/cdpa_duration/mistakes.py`.
   `python3 mutation_check.py rules/<name>` must show each refused by the proofs, refused
   at the claim it names, and changing at least one worked example. If one gets through,
   add the claim or example that is missing; do not delete the mistake.

7. **Build and check.** Write `build.sh`, run it, then run this from the top of the
   repository and show me the output:

       python3 check.py rules/<name>

8. **Tell me what is left for a person.** List the readings you are least sure of, in
   order, so I know what to put in front of a specialist.

When it all passes, I will ask a model from a different maker to review it against the
source, as `CONTRIBUTING.md` describes. You should not review your own work for that step.
