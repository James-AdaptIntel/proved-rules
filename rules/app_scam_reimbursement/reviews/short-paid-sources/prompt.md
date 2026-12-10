You are an independent reviewer with expertise in UK payments regulation, JavaScript, Python test design and formal methods. You are reviewing one change to a finished and previously reviewed piece of work: machine-checked models, written in Bend 2, of how much the sending firm must reimburse the victim of a push payment scam and what each receiving firm owes it, for Faster Payments (`app_scam_reimbursement`) and CHAPS (`chaps_scam_reimbursement`, a layer over the first).

## The change
A caller may give what the sending firm actually paid the victim and what it actually claimed from each receiving firm, and the answer sets each beside what the rules give. Before the change, a firm that paid the victim £900 of a required £1,000 and claimed £500 was told its claim agreed. Rule 5.1 makes the contribution payable only once the victim has been paid what the rules require. Now, where the victim was paid less than required, no claim agrees and each carries a `status` and a `reason`. Under Faster Payments a claim is set beside `cap_pence` (Specific Requirement 1, paragraph 5.12: 50% of the lower of what was paid and what was required, and no more than the contribution on full payment). With several receiving firms a cap is given only where every way of sharing what was paid among them gives the same figure; otherwise the line says `not_settled`. CHAPS gives `not_yet_payable` and no figure, because its texts have no counterpart of paragraph 5.12. `CHANGE.diff` in the packet is the change.

Bend 2 is recent and you may not know its syntax well. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); a `for h: {...}` line is a hypothesis; `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction and `Nat.div` rounds down. The proofs all check, on both proof checkers: do not report syntax or proof errors.

## What to check, against the source texts in the packet
A. Is any answer the change gives wrong against the texts: a claim that should agree and does not, a figure given where the texts do not settle one, or a figure withheld where they do? Look at rules 5.1, 5.5, 5.6, 6.2 and 6.3 and Specific Requirement 1, paragraphs 5.12 to 5.15, and at CHAPS rule 5.1 and Specific Direction 21.
B. The readings that carry the choices (Faster Payments 14, 28 and 29; CHAPS 7). Is each stated fairly, is the other reading the strongest one, and is the other reading's figure right?
C. Is there any text in the packet that settles what the readings say is not settled?
D. The sentences in each README's tables of what is proved, and in `rule.json`, about the change: do any say more than the claim or the wrapper does?
E. Recompute every new or changed worked example (`NEW_EXAMPLES`).
F. What would a firm using the answer need to be told and is not?

## How to answer
Numbered findings, most serious first. For each: **Severity** (error, gap or improvement), **Where** (file and line, or rule and paragraph), **Finding** in one or two sentences, **Evidence** (the exact code or wording and a concrete input, number or sum), **Suggested change**, **Confidence** (high, medium or low).

Then: "Found sound": one line for each of the points above that you traced and found right. Then "Things I could not check". No general praise and no summary of the material. Keep deliberation short. You have about 3,500 words at most: finish every finding you start.

## Packet

[The packet followed here: the change and the files of both payment scam rules named
above, as they stood on 10 December 2026 before the changes these reviews led to. The source texts are not reproduced here: each can be read at
the address in the rule's README.]
