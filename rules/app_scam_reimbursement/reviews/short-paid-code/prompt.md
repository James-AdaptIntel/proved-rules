You are an independent reviewer with expertise in UK payments regulation, JavaScript, Python test design and formal methods. You are reviewing one change to a finished and previously reviewed piece of work: machine-checked models, written in Bend 2, of how much the sending firm must reimburse the victim of a push payment scam and what each receiving firm owes it, for Faster Payments (`app_scam_reimbursement`) and CHAPS (`chaps_scam_reimbursement`, a layer over the first).

## The change
A caller may give what the sending firm actually paid the victim and what it actually claimed from each receiving firm, and the answer sets each beside what the rules give. Before the change, a firm that paid the victim £900 of a required £1,000 and claimed £500 was told its claim agreed. Rule 5.1 makes the contribution payable only once the victim has been paid what the rules require. Now, where the victim was paid less than required, no claim agrees and each carries a `status` and a `reason`. Under Faster Payments a claim is set beside `cap_pence` (Specific Requirement 1, paragraph 5.12: 50% of the lower of what was paid and what was required, and no more than the contribution on full payment). With several receiving firms a cap is given only where every way of sharing what was paid among them gives the same figure; otherwise the line says `not_settled`. CHAPS gives `not_yet_payable` and no figure, because its texts have no counterpart of paragraph 5.12. `CHANGE.diff` in the packet is the change.

Bend 2 is recent and you may not know its syntax well. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); a `for h: {...}` line is a hypothesis; `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction and `Nat.div` rounds down. The proofs all check, on both proof checkers: do not report syntax or proof errors.

## What to check, as a code audit
A. `run_model.mjs` of both rules: any input, including linked claims, the maximum, several payments to one firm, a firm sent only payments that are not reimbursable, and an unnamed or repeated firm, that gives a wrong, contradictory or missing answer about a claim on a receiving firm.
B. The test of whether a cap is settled (`settled_from`, `cap_on`, `cap_settled`): is it right for every input the wrapper can send, including where the maximum makes the required sum less than the reimbursable payments and where there are three or more firms? Give a counter-example sharing if a cap is ever called settled and is not.
C. The new laws: any vacuous, trivially true of any model, with hypotheses that cannot hold together, or weaker than its sentence.
D. The new planted mistakes in `mistakes.py`: does each make the claim it names false? Name a plausible mistake in the new code that no claim, example or test would catch.
E. The tests: do they recompute the answers independently or repeat the model's own logic, and what about the change do they not exercise?
F. Recompute every new or changed worked example.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error, gap or improvement), **Where** (file and line, or rule and paragraph), **Finding** in one or two sentences, **Evidence** (the exact code or wording and a concrete input, number or sum), **Suggested change**, **Confidence** (high, medium or low).

Then: "Found sound": one line for each of the points above that you traced and found right. Then "Things I could not check". No general praise and no summary of the material. Keep deliberation short. You have about 3,500 words at most: finish every finding you start.

## Packet

[The packet followed here: the change and the files of both payment scam rules named
above, as they stood on 10 December 2026 before the changes these reviews led to.]
