You are an independent reviewer with expertise in UK payments regulation, JavaScript, Python test design and formal methods. You are reviewing one change to a finished and previously reviewed piece of work: machine-checked models, written in Bend 2, of how much the sending firm must reimburse the victim of a push payment scam, what each receiving firm owes it, and where money recovered goes, for Faster Payments (`app_scam_reimbursement`) and CHAPS (`chaps_scam_reimbursement`, a layer over the first).

## The change
A caller may give what the sending firm actually paid the victim (`paid_to_victim_pence`) and money recovered from the scam (`recovered_funds`, with when it was recovered). Before the change, a firm that paid the victim £900 of a required £1,000 and then had all £1,000 recovered was answered as for payment in full: nothing to the victim and £500 to each firm. Rule 6.3 applies once the sending firm has paid the Reimbursable Amount, and rule 6.2 where it has not. Now, where the victim was paid less than required: money entered as recovered after the victim was paid is refused; money entered as recovered before goes to the victim while it and what was paid are no more than the reimbursable payments of the claim, and is refused past that. Nothing changes where the victim was paid what is required or more, or where nothing is said of what was paid. A refusal is a RangeError with a message. `CHANGE.diff` in the packet is the change.

Bend 2 is recent and you may not know its syntax well. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); a `for h: {...}` line is a hypothesis; `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction and `Nat.div` rounds down. The proofs all check, on both proof checkers: do not report syntax or proof errors.

## What to check, against the source texts in the packet
A. Is any answer the change gives wrong against the texts: figures given where the texts do not settle them, or a refusal where they do? Look at rules 5.1, 6.1 to 6.5 of both sets of rules, Specific Requirement 1, paragraphs 5.12 to 5.17, and the policy statements.
B. The new readings (Faster Payments 30; CHAPS 8). Is each stated fairly, is the other reading the strongest one, and are its figures right?
C. Is there any text in the packet that settles what the readings say is not settled, including what happens to money recovered when a victim has been paid in part?
D. The sentences in each README's tables of what is proved, and in `rule.json`, about the change: do any say more than the claim or the wrapper does?
E. Recompute every new or changed worked example (`NEW_EXAMPLES`).
F. What would a firm or a victim using the answer need to be told and is not?

## How to answer
Numbered findings, most serious first. For each: **Severity** (error, gap or improvement), **Where** (file and line, or rule and paragraph), **Finding** in one or two sentences, **Evidence** (the exact code or wording and a concrete input, number or sum), **Suggested change**, **Confidence** (high, medium or low).

Then: "Found sound": one line for each of the points above that you traced and found right. Then "Things I could not check". No general praise and no summary of the material. Keep deliberation short. You have about 3,500 words at most: finish every finding you start.

## Packet

[The packet followed here: the change and the files of both payment scam rules named
above, as they stood on 10 December 2026 before the changes these reviews led to,
with the source texts.]
