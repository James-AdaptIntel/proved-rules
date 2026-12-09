# Reimbursing the victim of a push payment scam, written down and proved

Since 7 October 2024, a person tricked into sending money by Faster Payments (an
"authorised push payment" or APP scam) must, in most cases, be reimbursed by their own
bank or payment firm (the **sending firm**). The sending firm can then ask the firm that
received the money (the **receiving firm**) for a share. How much the victim is paid and
how much each firm bears is set by the Payment Systems Regulator's requirement and by
Pay.UK's reimbursement rules. This folder writes that arithmetic down as a small program
and proves statements about it.

**This is not advice about anyone's claim.** Whether a payment was a scam, whether the
victim was vulnerable and whether they were grossly negligent are judgements the sending
firm makes. This rule does not make them: you tell it what the firm found, and it works out
what follows. No payments lawyer or other specialist has checked the reading. Where the
wording can be read more than one way, the reading taken is listed below.

Sources, read 8 December 2026:

- [Pay.UK, Faster Payments Scheme rules, Schedule 4: FPS reimbursement rules](https://www.wearepay.uk/wp-content/uploads/2024/12/FPS-Reimbursement-Rules-Schedule-4-v4.0.pdf),
  version 4.0, dated 1 May 2026 ("rule" below). © Pay.UK; quoted here only in short
  passages. Read the rules themselves at the link.
- [Payment Systems Regulator, Specific Requirement 1](https://www.psr.org.uk/media/xenefhgp/amended-specific-requirement-1-july-2024-corrected.pdf)
  (July 2024, corrected; "SR1"), the legal instrument the Pay.UK rules carry out, and
  [Specific Direction 20](https://www.psr.org.uk/media/rqrpnb0w/amended-specific-direction-20-july-2024.pdf)
  (amended July 2024), which requires firms "to comply with the FPS reimbursement
  requirement, the FPS reimbursement rules" and the reporting standards: with both texts.
- The regulator's notice,
  [The Consumer Standard of Caution Exception](https://www.psr.org.uk/media/tbbdhkcx/sr1-consumer-standard-of-caution-exception-dec-2023.pdf)
  (December 2023), which defines the exception that SR1 and rule 3.6 refer to.
- The regulator's two notices of value, both in force from 7 October 2024: the
  [maximum claim excess](https://www.psr.org.uk/media/maslkvyo/sr1-excess-value-supplementary-dec-2023.pdf),
  £100, and the
  [maximum level of reimbursement](https://www.psr.org.uk/media/0w1fmnr5/sr1-max-limit-value-supplementary-sept-2024-publication-version.pdf),
  £85,000.
- [Policy statement PS23/4](https://www.psr.org.uk/media/kwlgyzti/ps23-4-app-scams-policy-statement-dec-2023.pdf)
  (December 2023), Table 5, the regulator's worked example; the
  [consolidated policy statement PS25/5](https://www.psr.org.uk/media/rhelv4op/ps25-5-app-scams-reimbursement-consolidated-policy-statement-may-2025.pdf)
  (May 2025); and the regulator's
  [policy clarifications](https://www.psr.org.uk/our-work/app-scams/policy-clarifications/).
  These are policy and guidance, not legal instruments. PS25/5 says that where it differs
  from the legal instruments or the Faster Payments rules, those prevail.

## The rule in four steps

1. **Must the claim be reimbursed?** (rules 3.6, 3.8 and 3.11) Not if the sending firm has
   found a ground for refusing it. Rule 3.11 sets six tests; two of them (the victim was
   party to the fraud; the victim is claiming fraudulently or dishonestly) are one yes or
   no here, which leaves five grounds. One of them, gross negligence, does not count
   against a vulnerable victim.
2. **How much must the sending firm pay the victim?** (rule 4.15) The loss, up to the
   maximum, less any excess the firm chooses to take. No excess from a vulnerable victim.
3. **How much does each receiving firm owe the sending firm?** (rules 5.5 and 5.6) Its
   proportion of half, worked out as if the full excess had been taken.
4. **What is left with the sending firm?** What it paid, less what it can ask for.

## What to enter

Money is whole pence. All of these must be given; none is assumed.

| Input | Meaning |
|---|---|
| `maximum_reimbursement_pence` | The maximum for one claim, as the regulator has set it. `8500000` (£85,000) since 7 October 2024 |
| `maximum_excess_pence` | The maximum claim excess. `10000` (£100) since 7 October 2024 |
| `excess_chosen_pence` | The excess the sending firm chose to take from this claim; `0` if none |
| `sent_to_receiving_firms_pence` | One figure for each receiving firm: the total of the claim's reimbursable scam payments sent to accounts at that firm |
| `vulnerable` | The victim was a vulnerable consumer when making at least one of the payments, and this had a material impact on their ability to protect themselves from the scam |
| `gross_negligence_shown` | The sending firm has shown that the victim, through gross negligence, did not meet the consumer standard of caution |
| `victim_party_to_fraud_or_dishonest` | The victim was party to the fraud, or is claiming fraudulently or dishonestly |
| `private_civil_dispute` | The claim is for an amount that is the subject of a private civil dispute |
| `unlawful_purpose` | The claim is for an amount paid for an unlawful purpose |
| `reported_late` | The claim was reported more than 13 months after its final payment |

The two figures are the regulator's to change, by notice, so they are inputs and not
numbers written into the rule. [`rule.json`](rule.json) keeps the figures on file.

List only payments that are reimbursable Faster Payments scam payments made on or after
7 October 2024. If the firm found that some payments in a claim are not, leave them out.
Give one total for each receiving firm. Listing a firm's payments one by one can change
its figure by a penny or two, because a fraction of a penny is dropped from each entry.

It is for you to know that the rules apply at all: that the payer and the account are ones
the rules cover (the definitions are in section 10 of the rules). And the rule takes it
that nothing was recovered from the fraudster before the sending firm paid.

## What is proved

"Proved" means checked by machine for **every** amount, maximum, excess and set of
findings the statement allows, not tested on samples. The last eleven statements are about
one particular claim each and say so. [`LAWS.bend`](LAWS.bend) has the exact statements.
A proof shows that the program does what the statement says. It does not show that the
reading of the rules is right.

### Whether the claim must be reimbursed

| What follows | The wording |
|---|---|
| With none of the grounds found, the claim is reimbursable. | rule 3.11 |
| Gross negligence refuses a victim who was not vulnerable. | rule 3.6: the exception "applies where a Sending PSP can demonstrate that a Consumer ... has, as a result of gross negligence, not complied with" the standard of caution |
| A vulnerable victim is never refused for lack of caution, whatever was shown. | rule 3.6: it "does not apply if the Victim was a Vulnerable Consumer" |
| Fraud by the victim refuses the claim even for a vulnerable victim. So do a private civil dispute, an unlawful purpose and a report after 13 months. | rule 3.11(2) to (6); rule 3.8: "irrespective of whether the Consumer was assessed as Vulnerable" |
| A refused claim requires nothing to be paid, takes no excess, draws no contribution from any receiving firm and counts nothing as above the maximum. | rule 3.1 covers only a "Reimbursable FPS APP scam payment" |

### How much the victim is paid

| What follows | The wording |
|---|---|
| Never more than the maximum, and never more than the loss. | rule 3.7: "not required to reimburse APP scam Victims above the maximum level of reimbursement"; rule 4.15: "the full value ... up to the maximum" |
| The excess taken is never more than the maximum excess, whatever the firm chose. | rule 4.15(i): "up to the maximum claim excess value set by the PSR" |
| A vulnerable victim pays no excess. One whose claim is refused on none of the other grounds is paid the loss up to the maximum. | rule 4.15(iii): "may not apply a claim excess if the Victim was a Vulnerable Consumer"; rule 3.7: the maximum applies "irrespective of whether the Consumer was assessed as Vulnerable" |
| On a reimbursable claim, what is paid and the excess taken add up to the loss, or to the maximum if the loss is more. | rule 4.15: "up to the maximum level of reimbursement and less any claim excess imposed" |
| The part up to the maximum and the part above it add up to the loss. So on a reimbursable claim every penny lost is in one of three places: paid to the victim, taken as the excess, or above the maximum. | |
| When the loss is at or above the maximum, the excess comes off the maximum. | the same; see the readings |
| Within the maximum and with no excess, the whole loss is paid. | rule 3.1: "must reimburse the Victim in full" |
| A bigger loss never means a smaller payment, however each loss is spread over the receiving firms. A bigger excess never means a bigger payment. | |

### What each receiving firm owes

| What follows | The wording |
|---|---|
| For a victim who is not vulnerable, what is shared is the lower of the loss and the maximum, each less the maximum excess, whatever excess the sending firm chose. | rule 5.6: "half of the lower of: a. the maximum Reimbursable Amount, reduced by the maximum claim excess value; b. the total of all Reimbursable FPS APP scam payments in the FPS APP scam claim, reduced by the maximum claim excess value" |
| For a vulnerable victim, what is shared is what was paid: no deduction. | rule 5.6 applies only "where the Victim is not assessed as a Vulnerable Consumer"; the regulator's clarification: "the receiving PSP is not permitted to make such a deduction" |
| What the receiving firms owe is that amount shared out and nothing else: for a vulnerable victim whose claim is reimbursable, the loss up to the maximum; for any other reimbursable claim, that less the maximum excess. Each firm's figure is its own contribution, wherever it comes in the list. | rules 5.5 and 5.6 |
| No receiving firm is asked for more than its proportion of half of what is shared, nor for a whole penny less. | rule 5.5: "a proportion of half the Reimbursable Amount", the proportion being what was sent to that firm "divided by the total value" of the claim |
| A receiving firm that was sent the whole claim owes exactly half of what is shared, an odd penny dropped. | the same |
| The sending firm always bears at least half of what it must pay, however many receiving firms there are. | the two together |
| What the receiving firms owe and what is left with the sending firm add up to what the sending firm must pay. | |
| Turn any two neighbours in the list of receiving firms round, and their two figures turn round with them; every other figure, and the payment to the victim, stays as it was. | |

Any reordering of the firms is a run of such turns. That last step is ordinary reasoning
and is not itself machine-checked.

Two things in the answer are put together outside the proved model, in
[`run_model.mjs`](run_model.mjs): the names in `grounds_for_refusal`, and the total of the
receiving firms' figures. They are tested, not proved. Every other figure comes straight
from the model.

### Particular claims

With the £85,000 maximum and £100 maximum excess (the proofs count in units of £50, which
is exact for these claims):

| Claim | Proved answer |
|---|---|
| £1,000 lost, no excess taken (the regulator's Table 5) | £1,000 paid |
| £1,000 lost, £50 excess (Table 5) | £950 paid |
| £1,000 lost, £100 excess (Table 5) | £900 paid |
| £1,000 lost to one receiving firm (Table 5) | the receiving firm owes £450 |
| The same, with a vulnerable victim | the receiving firm owes £500 |
| £3,000 and £1,000 lost to two firms, vulnerable victim | they owe £1,500 and £500 |
| £550 lost to each of two firms | each owes £250 |
| £100,000 lost, gross negligence shown, not vulnerable | nothing counted as above the maximum |
| £85,050 lost, £100 excess | £84,900 paid |
| £50 lost, £100 excess | nothing paid |
| £50 lost, vulnerable victim | £50 paid |

## What writing it down brought out

1. **The receiving firm's share does not depend on the excess the sending firm chooses.**
   On a £1,000 scam the receiving firm owes £450 whether the sending firm takes £0, £50 or
   £100 from the victim. A sending firm that takes less than the full excess bears the
   difference alone. This is the regulator's own table, and here it is proved for every
   amount: the sending firm always bears at least half.
2. **Two texts, one figure only if read together.** Pay.UK's rule 5.6 says the share is
   half of the loss "reduced by the maximum claim excess value". SR1 puts it another way:
   the receiving firm pays 50% of the lower of what the sending firm paid and what it was
   required to pay (paragraph 5.12), and "may deduct 50% of the maximum claim excess
   amount" if the sending firm "chooses not to apply the maximum claim excess value"
   (paragraph 5.15). For no excess and for the full excess the two agree: £450 on £1,000.
   For a £50 excess, taking paragraph 5.15 word for word gives 50% of £950, less £50:
   £425. Rule 5.6, the regulator's Table 5 and its consolidated statement ("All 50-50
   liability splits must be calculated on the assumption that a £100 claim excess has been
   applied", PS25/5 paragraph 3.34) all give £450. This rule gives £450.
3. **The order matters just above the maximum.** £85,050 lost with a £100 excess is
   £84,900: the maximum first, then the excess. Taking the excess first would give
   £84,950.
4. **A loss smaller than the excess leaves nothing to pay.** With the full excess, a loss
   of £100 or less is reimbursable and the payment is £0. The regulator said as much when
   it set the excess (PS23/4, paragraph 6.20).
5. **On a small loss with no excess taken, the sending firm bears it all.** £60 lost, no
   excess: the victim is paid £60. What is shared is £60 "reduced by the maximum claim
   excess value", which leaves nothing, so the receiving firm owes nothing.
6. **Being vulnerable changes three things and leaves three alone.** No refusal for lack
   of caution, no excess, no deduction from the receiving firm's share. The maximum, the
   13 months and the other grounds apply all the same.
7. **Odd pennies.** Half of £100.01 is not a whole number of pence, and three firms'
   proportions of £500 can come to £166.665 each. Neither text says what happens to the
   fraction. See the readings.
8. **Three wordings for "vulnerable".** Rule 3.6 lifts the caution exception where the
   victim was vulnerable "at the time they made at least one of the FPS APP scam
   payment(s)" and "this had a material impact on their ability to protect themselves".
   Rule 4.15(iii) bars the excess where "vulnerability affected their ability to protect
   themselves", without the word "material". Rule 3.11(1) says only "at the time when the
   APP scam payment was authorised". You supply one yes or no; see the readings.

## Readings taken, and the other readings

- **The maximum first, then the excess.** Rule 4.15: "the full value of all Reimbursable
  FPS APP scam payments, up to the maximum level of reimbursement and less any claim excess
  imposed"; SR1 paragraph 5.2 has the same order, and rule 5.6(i)(a) speaks of "the maximum
  Reimbursable Amount, reduced by the maximum claim excess value". The other reading takes
  the excess from the loss before the maximum; it differs only for a loss above the
  maximum (by the excess, so by up to £100).
- **Fractions of a penny are dropped from each receiving firm's share.** The texts do not
  say. Dropping them means no receiving firm is asked for more than its proportion, and
  the sending firm bears the odd penny or pennies. Rounding to the nearest penny, or giving
  the odd penny to one receiving firm, are other readings; each changes a firm's share by
  less than a penny.
- **Rule 5.6 over SR1 paragraph 5.15 taken word for word**, for an excess between nothing
  and the maximum: see point 2 above. SR1 is the requirement the regulator placed on the
  operator of Faster Payments; rule 5.6 is how the operator has written it into its rules.
  Specific Direction 20 requires firms to comply with both, and the regulator's table and
  statement agree with rule 5.6.
- **"Vulnerable" is one fact for the whole claim and for all three purposes**: the caution
  exception, the excess and the receiving firms' deduction. It is taken in the words of
  rule 3.6 and SR1 paragraphs 4.2 and 5.21: vulnerable when making at least one of the
  payments, with a "material impact" on their ability to protect themselves. Rule
  4.15(iii) says "affected" without "material". A firm that found a victim's vulnerability
  affected them, but not materially, would on the words alone take no excess and still
  apply the caution exception; one yes or no cannot say that. Nor can this rule split a
  claim where the firm found the victim vulnerable for some payments only.
- **The grounds are facts about the whole claim.** Rule 3.11 tests each payment. A claim
  where some payments pass and some fail is not modelled: list only the payments that
  pass.
- **The sending firm is taken to have paid what was required.** SR1 paragraph 5.12 shares
  "the lower of" what was paid and what was required. A firm that paid less is not
  modelled; a firm that paid more made a voluntary reimbursement, which is not shared
  (rule 5.2).
- **An excess chosen above the maximum excess is cut down to it**, and an excess chosen for
  a vulnerable victim is ignored. The answer shows the excess the rules allow, not the one
  entered, and gives no warning. To check a deduction a firm actually made, compare what
  you entered with `excess_taken_pence`. Refusing such input would be the other choice.
- **The excess taken is never more than there is to take it from.** On a £60 loss with a
  £100 excess the answer shows £60 taken and nothing paid.
- **A refused claim draws no contribution, and nothing is counted as above the maximum.**
  The contribution is a share of a reimbursable amount, and there is none; the maximum
  limits what must be reimbursed, and nothing must be. Anything the sending firm pays
  anyway is voluntary.
- **A claim with nothing lost** is reimbursable with nothing to pay and nothing to share.

## What is left out

- **Deciding the facts.** Whether a payment was an APP scam at all, vulnerability, gross
  negligence, a private civil dispute: these are for the sending firm, and after it the
  Financial Ombudsman Service or a court. The regulator's
  [guidance](https://www.psr.org.uk/media/as3a0xan/sr1-consumer-standard-of-caution-guidance-dec-2023.pdf)
  on the standard of caution says the burden of showing gross negligence is on the firm.
- **CHAPS payments**, which have their own reimbursement rules from the Bank of England,
  and claims that mix CHAPS and Faster Payments.
- **Time limits.** The five business days to pay, "stop the clock" and the limit of 35
  business days (rules 3.3 and 4.5 to 4.9), and counting the 13 months. A business day
  depends on bank holidays "in any part of the United Kingdom", and no calendar of those
  is built in. You say whether the report was late.
- **Linked claims** (rule 4.4): a later claim for the same scam, with no new excess and
  one maximum across them.
- **Money recovered from the fraudster** (repatriation, section 6) and how it is shared,
  whether it comes back before the sending firm pays (rule 6.2) or after (rule 6.3). The
  rules point to Pay.UK's Best Practice Guide for worked examples; we did not find a
  public copy.
- **Voluntary reimbursement**: anything a firm pays beyond what the rules require.
- **Cases with a "victim beneficiary"**: a second victim whose account the money passed
  through. Footnotes to rules 4.11.1 and 5.5, added in version 4.0, say the Proceeds of
  Crime Act 2002 or the money laundering regulations "may restrict the value" both of what
  the victim is paid and of the receiving firm's contribution.
- **Payments made before 7 October 2024.**
- **Some very large claims spread over several firms.** The built program holds whole
  numbers exactly up to 281,474,976,710,655 and refuses, with no answer at all, when a
  step would pass that. A claim sent to one receiving firm is answered at any size up to
  that number of pence. A claim spread over two or more firms is refused when what is
  shared multiplied by the amount sent to one of them passes it: with the figures on
  file, when one of several firms was sent more than £331,147.03 (£331,537.07 if the
  victim is not vulnerable). Twice the value of such a claim must fit as well, so one
  worth 140,737,488,355,328 pence or more is refused whatever was found. The payment to the victim in such a case would be the
  maximum less any excess; this program does not say so, because it gives every figure or
  none.

## What may change

The regulator's
[APP scams policy roadmap](https://www.psr.org.uk/our-work/app-scams/app-scams-policy-roadmap/)
says it will hold a formal consultation in December 2026, including on "the treatment of
claims that cannot be resolved within 35 business days and the treatment of 'returns from
investment'", and will publish its decision and revised legal directions in May 2027,
with changes taking effect within six months of that. When we read the regulator's
consultations page on 8 December 2026 the consultation had not yet been published. This
rule is the position in force on that date. It is due to be read again by 31 May 2027.

## Use it

`run_model.mjs` exports `assess` (and the same function as `run`), which a web page can
import with `app_scam_reimbursement.mjs` beside it.

```js
assess({
  maximum_reimbursement_pence: 8500000, maximum_excess_pence: 10000,
  excess_chosen_pence: 5000, sent_to_receiving_firms_pence: [300000, 100000],
  vulnerable: false, gross_negligence_shown: false,
  victim_party_to_fraud_or_dishonest: false, private_civil_dispute: false,
  unlawful_purpose: false, reported_late: false,
})
// { reimbursable: true, grounds_for_refusal: [], loss_pence: 400000,
//   required_reimbursement_pence: 395000, excess_taken_pence: 5000,
//   above_maximum_pence: 0, receiving_firms_owe_pence: [146250, 48750],
//   receiving_firms_owe_total_pence: 195000, sending_firm_bears_pence: 200000 }
```

`receiving_firms_owe_pence` is in the order the firms were given.
`grounds_for_refusal` names each ground that applies: `consumer_standard_of_caution`,
`victim_party_to_fraud_or_dishonest`, `private_civil_dispute`, `unlawful_purpose`,
`reported_late`. `above_maximum_pence` is, on a reimbursable claim, the part of the loss
above the maximum, which the rules do not require anyone to reimburse; on a refused claim
it is 0. Bad input throws `RangeError`: an amount that is missing, negative or
not a whole number, an empty list of firms or one with a gap in it, a yes-or-no fact that
is not `true` or `false`, a fact that is not one of the ten, something that is not an
object, or a sum too large to work out exactly. These refusals are the runner's own
checks, not proved claims.

## Run it

Needs [Bend](https://bend-lang.com) 2.0.40, Node, and for `--verdict`, Lean 4.

```bash
bend PROOF.bend
```

```bash
bend PROOF.bend --verdict
```

```bash
node run_model.mjs examples.json
```

The first checks every claim, the second re-checks with a kernel itself proved correct in
Lean, the third prints the worked examples. After changing `MODEL.bend`, run `./build.sh`.

## Worked examples

[`examples.json`](examples.json) has 30 cases with answers worked out by hand: the
regulator's table, the boundaries, each ground for refusal and each reading above. Only
the first three come from a published example; the rest are invented claims. A few, at
£85,000 and £100:

| Case | Paid to the victim | Receiving firms owe | Sending firm bears |
|---|---|---|---|
| £1,000 lost, no excess (Table 5) | £1,000.00 | £450.00 | £550.00 |
| £1,000 lost, £50 excess (Table 5) | £950.00 | £450.00 | £500.00 |
| £1,000 lost, £100 excess (Table 5) | £900.00 | £450.00 | £450.00 |
| £1,000 lost, vulnerable victim | £1,000.00 | £500.00 | £500.00 |
| £85,050 lost, £100 excess | £84,900.00 | £42,450.00 | £42,450.00 |
| £200,000 lost, vulnerable victim | £85,000.00 | £42,500.00 | £42,500.00 |
| £400,000 lost, £100 excess | £84,900.00 | £42,450.00 | £42,450.00 |
| £60 lost, no excess | £60.00 | £0.00 | £60.00 |
| £4,000 lost, £3,000 and £1,000 to two firms, £100 excess | £3,900.00 | £1,462.50 and £487.50 | £1,950.00 |
| £1,000 lost, gross negligence shown, not vulnerable | £0.00 | £0.00 | £0.00 |

## Does the check catch mistakes?

```bash
python3 mutation_check.py
```

Puts 22 deliberate mistakes into copies of the model (the excess taken before
the maximum, a third for a half, a vulnerable victim charged an excess, a late report
still paid, and so on). All 22 are refused by the proofs **and** change at
least one worked example. "Refused" means the proofs as written no longer check against
the changed model. On its own that could mean only that a proof's wording stopped
fitting, so each mistake in the list also names a claim it makes false; that naming is a
person's reading, not a machine's. This tests the claims and examples against the model,
not the reading of the rules.

Division in the proofs is Bend's own definition; the built module uses the machine's
whole-number division. [`test_model.py`](test_model.py) checks the built module against
exact arithmetic in Python on some thousands of made-up claims.

## Files

| File | What it is |
|---|---|
| `MODEL.bend` | The rules |
| `LAWS.bend` | What is claimed |
| `PROOF.bend`, `NAT.bend` | The proofs, and the arithmetic they use |
| `app_scam_reimbursement.mjs` (+ `.sha256`) | The model as JavaScript, built by `bend`, tied to its source by hash |
| `run_model.mjs` | The input and output shape above |
| `rule.json` | What the rule answers, its sources, the figures on file and what it leaves out, for programs to read |
| `examples.json` | Hand-worked cases |
| `test_model.py`, `mutation_check.py`, `build.sh` | The tests; the mistake check; rebuild |
| [`reviews/`](reviews/) | An outside review of the rule against its sources and an audit of the code, with what was done about each finding |

## Challenges

[`challenges.json`](challenges.json) records every attempt to find fault with this rule and
what came of it: 19 challenges: 17 changed, 2 held. To make one, see
[CHALLENGE_PROMPT.md](../../CHALLENGE_PROMPT.md). A challenge needs a concrete case: the
facts, the answer this rule gives, the answer the source gives, and the words that say so.
