# Reimbursing the victim of a push payment scam sent by CHAPS, written down and proved

Since 7 October 2024, a person tricked into sending money by CHAPS (an authorised push
payment, or APP, scam) must, in most cases, be reimbursed by their own bank or payment
firm (the **sending firm**), which can then ask the firm that received the money (the
**receiving firm**) for a share. For CHAPS the rules are the Bank of England's CHAPS
reimbursement rules, made under the Payment Systems Regulator's Specific Direction 21.
They follow the Faster Payments rules almost word for word.

This folder does not write the arithmetic out a second time. It uses the model of
[`app_scam_reimbursement`](../app_scam_reimbursement/), the Faster Payments rule in this
library, and adds the one place where the CHAPS wording differs. The two answers also
differ on a sum claimed while the victim has been paid short, where only Faster Payments
has a requirement that gives a cap (reading 7). It then proves how the two rules stand
beside each other: where they agree, where they part, and which way.

**This is not advice about anyone's claim.** Whether a payment was a scam, whether the
victim was vulnerable, whether that had a material impact and whether they were grossly
negligent are judgements the sending firm makes. This rule does not make them: you tell it
what the firm found about each payment, and it works out what follows. No payments lawyer
or other specialist has checked the reading. Where the wording can be read more than one
way, the reading taken is listed below, and that list is what a specialist would need to
review.

**It answers only claims made wholly of CHAPS payments.** A claim that mixes CHAPS and
Faster Payments payments is left out, for the reasons given under
[What is left out](#what-is-left-out).

## Sources

Read on 9 December 2026. [`sources.json`](sources.json) records the day each was read and
the SHA-256 of what was read. Every passage in double quotation marks on this page, in
[`rule.json`](rule.json), in [`examples.json`](examples.json) and in the comments of the
`.bend` files is a quotation from one of these sources, and
[`check_quotations.py`](../../check_quotations.py) checks each of them against the source
texts word for word. The sources themselves are not copied here; read them at the links.

- [Bank of England, Annex A to the CHAPS Reference Manual: CHAPS reimbursement rules](https://www.bankofengland.co.uk/-/media/boe/files/payments/chaps/chaps-reimbursement--rules-annex-1.pdf)
  (**CHAPS rule** below). "From 7 October 2024 all Directed PSPs must comply with the
  CHAPS reimbursement rules".
- [Bank of England, Explanatory notes to support the CHAPS reimbursement rules](https://www.bankofengland.co.uk/-/media/boe/files/payments/chaps/chaps-reimbursement-rules-explanatory-notes.pdf),
  which say the rules "are aligned with the latest available FPS reimbursement rules
  (v2.5, dated 3 September 2024)" and list where they diverge.
- [Payment Systems Regulator, Specific Direction 21](https://www.psr.org.uk/media/yxbh4dvt/specific-direction-21-chaps-reimbursement-september-2024.pdf)
  (September 2024), the legal instrument the CHAPS rules carry out.
- [Payment Systems Regulator, policy statement PS24/5](https://www.psr.org.uk/media/th4jea5a/ps24-5-app-scams-chaps-reimbursement-sept-2024.pdf)
  (September 2024). Policy, not a legal instrument. It says the Bank will "endeavour to
  keep them aligned to the Faster Payments reimbursement rules, to the extent possible",
  and that this "includes in respect of the excess and the maximum level of reimbursement
  which the Bank is responsible for setting".
- [Pay.UK, Faster Payments Scheme rules, Schedule 4: FPS reimbursement rules](https://www.wearepay.uk/wp-content/uploads/2024/12/FPS-Reimbursement-Rules-Schedule-4-v4.0.pdf),
  version 4.0, dated 1 May 2026 (**FPS rule** below), read here only to set the two texts
  side by side. © Pay.UK; quoted here only in short passages.

The explanatory notes say the CHAPS rules were aligned with version 2.5 of the Faster
Payments rules. The comparison on this page is with version 4.0, the version the Faster
Payments rule in this library was written from. We have not compared version 2.5.

## The two texts side by side

The clause numbers are the same in both. In each row the working is the Faster Payments
model's, used here unchanged, except where the last column says otherwise.

| Step | FPS rule | CHAPS rule | The working |
|---|---|---|---|
| Payments before 7 October 2024 are not reimbursable | 3.2, 3.8, 3.11(6) | 3.2, 3.8.2, 3.11(7) | The same |
| A claim reported more than 13 months after its final payment | 3.8, 3.11(6) | 3.8.1, 3.11(6) | The same |
| The caution exception, and when it is lifted from the whole claim | 3.6 | 3.6 | The same |
| **Whether vulnerability at one payment saves that payment** | 3.11(1) | 3.11(1) | **The difference** |
| Party to the fraud, dishonest claim, private civil dispute, unlawful purpose | 3.11(2) to (5) | 3.11(2) to (5) | The same |
| The maximum | 3.7, 4.15 | 3.7, 4.15 | The same; the CHAPS figure is written into the rules |
| The excess, and when none may be taken | 4.15(i), 4.15(iii) | 4.15(i), 4.15(iii) | The same; the CHAPS figure is written into the rules |
| Linked claims: no new excess, one maximum | 4.4, 4.15(ii) | 4.4, 4.15(ii) | The same |
| What each receiving firm owes | 5.5, 5.6 | 5.5, 5.6(a)(i) | The same |
| A sum claimed while the victim is paid short | 5.1; SR1 5.12 | 5.1 | In both it does not agree; only Faster Payments gives a cap (reading 7) |
| Money recovered before the victim is paid | 6.2 | 6.2 | The same |
| Money recovered after the victim is paid | 6.3 | 6.3 | Answered here only once all that was paid has been recovered |
| Money recovered while the victim is paid short | 6.2, 6.3 | 6.2, 6.3 | The same (reading 8) |

### The one difference

FPS rule 3.11(1) makes a payment reimbursable where "the Consumer Standard of Caution
Exception does not apply, or the Victim was a Vulnerable Consumer at the time when the APP
scam payment was authorised". CHAPS rule 3.11(1) has the same words and then adds: "and
this had a material impact on their ability to protect themselves from the scam".

So take a payment where the firm can show gross negligence, made while the victim was
vulnerable, where the vulnerability had no material impact on their ability to protect
themselves:

- under the Faster Payments wording, as the Faster Payments rule in this library reads it,
  the vulnerability saves that payment from the caution exception;
- under the CHAPS wording it does not, and the payment is not reimbursable.

Both texts also say, in rule 3.6, that the exception does not apply to the claim at all
where the victim was vulnerable when making at least one of its payments "and this had a
material impact on their ability to protect themselves from the scam". Under the CHAPS
wording that leaves the second half of rule 3.11(1) with nothing further to do in this
model: a payment it would save is one that lifts the exception from the whole claim.

### The figures

The Faster Payments rules leave the maximum and the maximum excess to the regulator's
notices. The CHAPS rules write them in: the maximum reimbursement amount is, "for a CHAPS
APP scam claim and any linked claim(s), £85,000", and the maximum claim excess is, "for a
CHAPS APP Scam Claim, £100". The rule holds those two figures on file for claims reported
on or after 7 October 2024, the effective date of Annex A, and uses them when you leave
the maximum or the maximum excess out. You may still give either: a figure given is used
in place of the one on file, so that a claim can be worked at other figures if the Bank
changes them. The answer's `figures_used` says which figure was used for each, whether you
gave it or it was on file, and the day the figures on file begin. A claim reported before
7 October 2024 that leaves a figure out is refused, as none is on file; give the figure and
it is answered. [`rule.json`](rule.json) holds the two figures on file, and reading 6 below
says why the day of the report decides.

## What to enter

The same facts as the Faster Payments rule, described in full in [`rule.json`](rule.json):
the day the claim was reported, the excess the firm chose, optionally the maximum and the
maximum excess (left out, the figures on file are used), and each payment with its date, amount, receiving firm and the firm's eight
findings. Optionally: what the firm actually paid and claimed, the figures of earlier
linked claims, and money recovered.

Three of the findings are about vulnerability, and under the CHAPS wording they do this:

| Finding | What it does here |
|---|---|
| `vulnerable_when_made` | Nothing on its own. The other two cannot be true without it. |
| `vulnerability_material_impact` | One such payment lifts the caution exception from every payment of the claim (rules 3.6 and 3.11(1)). |
| `vulnerability_affected_ability` | One such payment bars any excess on the claim (rule 4.15(iii)). |

## What is proved

`bend PROOF.bend` checks 79 claims, written in [`LAWS.bend`](LAWS.bend). 62 hold for every
claim, whatever its payments, dates, findings and figures; 17 are particular claims worked
through. The general ones, in plain words:

### The difference, and only the difference

- Under the CHAPS rule, the caution ground refuses a payment exactly when gross negligence
  is shown and the exception is not lifted from the claim. Whether the victim was
  vulnerable when making that payment does not enter into it.
- The two rules refuse a payment on the same grounds whenever the exception is lifted from
  the claim, or the victim was not vulnerable when making the payment, or gross negligence
  is not shown at it.
- In the one case left, the CHAPS rule refuses the payment on the caution ground and the
  Faster Payments rule does not refuse it on that ground.

### The two rules on a whole claim

- Where the victim was vulnerable at none of the payments, every figure is the Faster
  Payments figure: what each firm was sent in reimbursable payments, what the victim must
  be paid, what each receiving firm owes, and what is not reimbursable.
- The same holds, for the same four figures, where the exception is lifted from the claim.
- On every claim, whatever was found, the CHAPS rule never counts more as reimbursable
  than the Faster Payments rule does on the same findings, and never requires the victim
  to be paid more.

### The amount, the contributions and linked claims

These are the Faster Payments rule's statements, proved again for this rule's answers:

- The victim is never paid more than the maximum, nor more than the reimbursable
  payments. The excess is never more than the maximum excess, and none is taken where it
  is barred.
- Every penny of the reimbursable payments is paid to the victim, taken as the excess, or
  above the maximum; and every penny claimed is reimbursable or not.
- The receiving firms together owe no more than half of what the victim must be paid, and
  what they owe and what the sending firm bears make that payment.
- A linked claim is paid up to what is left of the maximum with no new excess, and if the
  earlier claims were within the maximum, then with this claim they still are.
- Every penny of a linked claim's reimbursable payments is paid to the victim or is above
  what is left of the maximum. The receiving firms share what is paid on it, with nothing
  deducted for an excess; the sending firm still bears at least half; and what the firms
  owe and what it bears make the payment.

### A claim on a receiving firm

- While the victim has been paid less than the rules require, no claim on a receiving
  firm agrees, whatever its size (rule 5.1; reading 7).
- With the victim paid what the rules require or more, or with nothing said of what was
  paid, a claim agrees exactly when it is the contribution.

### The figures on file

The figures are written as pounds times the pence in a pound, and each claim is stated for
any number of pence in a pound, so none depends on the figure 100 being right in the model.

- The figures on file cover a claim reported on 7 October 2024 or any later day of that
  October, any day of November or December 2024, and any day of a later year. No figure is
  on file for a claim reported in a year before 2024, in 2024 before October, or in October
  2024 before the 7th (Annex A: "7 October 2024 is the effective date for this Annex A";
  rule 3.4: "is deemed to be made when the Victim reports").
- The first day the figures on file cover is 7 October 2024, and a pound is 100 pence.
- Where the figures cover the day, the Maximum Reimbursement Amount on file is 85,000
  pounds and the Maximum Claim Excess on file is 100 pounds.
- A maximum or a maximum excess given is the one used, whatever is on file, and is never
  refused for want of one on file.
- Leaving a figure out gives exactly the answer that giving the figure on file would give:
  the same amount paid to the victim and the same owed by each receiving firm.
- A figure left out has none to use, and is refused, where none is on file: 6 October 2024
  is refused and 7 October 2024 is not.

### Money recovered

- Once at least what the sending firm had to pay the victim has been recovered: the
  receiving firm gets back its contribution, the sending firm what it paid less that
  contribution, and the victim the rest, and the three make up all that was recovered.
- In that case the Faster Payments rule's working, which shares recovered money half and
  half until each firm has its money back, gives the same three figures.
- While the victim has been paid less than the rules require, rule 6.3 does not apply.
  Paid that or more, or with nothing said of what was paid, it does.
- With a victim paid in part, money going back to them is answered exactly while it and
  what was paid are no more than the reimbursable payments. Paid in full or more, or with
  nothing said, what was paid changes nothing about it.

Proved means each claim follows from the model for every case it covers. It does not
show that the model reads the CHAPS rules correctly; that is what the readings below and a
specialist's review are for.

## What writing it down brought out

- **A receiving firm can owe more under the CHAPS wording than under the Faster Payments
  wording on the same findings.** The victim is never paid more (proved above), but a
  payment refused under rule 3.11(1) drops out of the shares in rule 5.5. Take £150,000
  to Firm A at which gross negligence is shown, made while the victim was vulnerable with
  no material impact, and £50,000 to Firm B with nothing found against it, with the £100
  excess. This rule gives Firm B £24,950 to pay, half of the £49,900 the victim is paid.
  The Faster Payments rule in this library, on the same findings, pays the victim
  £84,900 and gives Firm B £10,612.50. This is why no claim here says a receiving firm
  never owes more.
- **Rule 4.15 of the CHAPS rules speaks of "the full value of the CHAPS APP scam payments
  up to the Maximum Reimbursement Amount, less any claim excess imposed"**, where the
  Faster Payments text has "all Reimbursable FPS APP scam payments". We read the CHAPS
  sentence as the reimbursable payments: rule 5.5 shares the contribution over the
  "Reimbursable CHAPS APP scam payments", and read literally rule 4.15 would pay for
  payments the rules have just said are not reimbursable.
- **Rule 4.15(i) is "subject to clause 4.4.ii where no new excess is to be applied to
  linked claims"**. Clause 4.4 of the CHAPS rules has no part ii. We read it as clause
  4.4, which is where the words about linked claims are.

Both are small points of drafting and neither changes a figure on the reading taken.

## Readings taken, and the other readings

1. **Everything the two texts share is read as the Faster Payments rule reads it.** That
   page lists its readings (the order of the maximum and the excess, the 13 months, the
   fractions of a penny in a contribution, what a linked claim has left, and the rest),
   and each applies here to the same words. That includes the places where linked claims
   are not paid between them what one claim holding all their payments would be: its
   table, [Linked claims and one claim](../app_scam_reimbursement/README.md#linked-claims-and-one-claim),
   gives the same figures here, and [`test_model.py`](test_model.py) checks each row
   against this rule.
2. **Material impact in rule 3.11(1) is the same finding as in rule 3.6.** One fact,
   `vulnerability_material_impact`, serves both. *Other reading:* that 3.11(1) asks about
   the one payment and 3.6 about the scam as a whole, so that they could differ. Each
   speaks, in the same words, of the victim's "ability to protect themselves from the
   scam", and we have taken the same words to ask for the same finding.
3. **Money recovered after the victim was paid is answered only once at least the required
   reimbursement has been recovered.** Rule 6.3 gives the sending firm what it paid less
   the contribution, the receiving firm its contribution and "any remainder to the
   Victim", and adds: "No party should receive back more funds than they paid out." Once
   all that was paid has been recovered, those words settle every figure. For a smaller
   sum they do not say how it is divided between the two firms, and a footnote sends the
   reader to guidance we have not read. The Faster Payments rule in this library shares a
   smaller sum half and half, on the strength of a policy statement about Faster Payments;
   we have not carried that over to CHAPS. A smaller sum is refused with a message.
4. **The contribution has been paid.** CHAPS rule 6.3 begins "If the Sending PSP has paid
   the Reimbursable Amount to the Victim"; the Faster Payments text adds that the
   receiving firm has paid its contribution. This rule gives the receiving firm its
   contribution back, which supposes it was paid, so the fact entered says both were.
5. **The maximum and the excess may be given, or left to the figures on file.** See
   [The figures](#the-figures) and reading 6.
6. **The day the claim was reported decides which figures are on file for it.** The figures
   are written into Annex A's definitions: the Maximum Reimbursement Amount is "for a CHAPS
   APP scam claim and any linked claim(s), £85,000." and the Maximum Claim Excess is "for a
   CHAPS APP Scam Claim, £100." Annex A says "7 October 2024 is the effective date for this
   Annex A". Rule 3.4 says a claim "is deemed to be made when the Victim reports", as the
   Faster Payments rule does, and the duty to pay arises then. So a figure left out is the
   figure on file for the day of the report: £85,000 and £100 for a claim reported on or
   after 7 October 2024. *Other reading:* the figure in force when a payment was made. It
   is set aside because a claim can hold payments made over many months, the Maximum
   Reimbursement Amount is one figure for the claim and any linked claims, and the text
   gives no way to choose between the payments' figures. The two readings differ only for
   a claim reported before 7 October 2024, whose payments were all made before that day and
   are not reimbursable anyway (rule 3.8). For such a claim the rule refuses when a figure
   is left out, as none is on file, and answers when the figures are given. A change to a
   figure would come as a new version of Annex A, which says from when and is read then;
   claims linked to each other (rule 4.4) that are reported either side of a change would
   need reading then, and are not covered.
7. **No contribution is due while the victim has been paid less than the rules require,
   and no figure is given.** Under rule 5.1, once the sending firm has "paid the CHAPS
   Reimbursable Amount" the contribution "shall become payable". So where
   `paid_to_victim_pence` is less than what is required, no entry of
   `claimed_from_receiving_firms` agrees: each says `not_yet_payable` and why. A firm that
   paid the victim £900 of a required £1,000 and claimed £500 is shown as not agreeing.
   On such a claim the two rules part: the Faster Payments rule also gives a cap, from the
   requirement the regulator placed on Faster Payments (its readings 28 and 29), which
   neither Annex A nor Specific Direction 21 repeats. *Other reading:* the regulator's
   consolidated policy statement (PS25/5, among the Faster Payments rule's sources) says
   in paragraph 1.4 that it applies to CHAPS too, and in paragraph 3.22 repeats the
   Faster Payments figure, which would cap that claim at £450. It is set aside because
   paragraph 3.22 rests on paragraph 5.12 of Specific Requirement 1, which is a
   requirement on Faster Payments, and neither Annex A nor Specific Direction 21 gives the
   figure.

8. **While the victim is short, nothing recovered is shared between the firms.** Rule 6.2
   applies "If the Sending PSP has not paid the Reimbursable Amount to the Victim" and
   rule 6.3 "If the Sending PSP has paid the Reimbursable Amount to the Victim". A firm
   that paid £900 of a required £1,000 has not paid it. The working is the Faster Payments
   rule's (its reading 30): where `paid_to_victim_pence` is less than what is required,
   money entered as recovered after the victim was paid is refused, and money entered as
   `before_the_victim_was_paid` goes to the victim while it and what was paid are no more
   than the reimbursable payments, and is refused past that. Rule 6.2 sends the money back
   "to reimburse" the victim, which we read as making those payments good and no more. The
   sum is asked only of a victim paid short, for the reason the Faster Payments page gives. If
   the figure for what was paid already counts money passed on from this recovery, leave
   it out. *Other readings:* work from what was paid, so that no party has back more than
   it paid out (rule 6.3: "No party should receive back more funds than they paid out").
   With the excess barred, £900 paid and all £1,000 recovered, the victim would get the
   £100 still owing and, if the receiving firm had paid its £500 contribution, it would
   have £500 back and the sending firm £400. Or take rule 6.2 word for word and send all
   £1,000 to a victim who has already had £900. The first is set aside because rule 6.3
   does not apply until the victim is paid and the rule is not told what the receiving firm
   paid; the second because the victim would end with £900 more than they lost.

## What is left out

- **Hybrid claims**: a claim with both CHAPS and Faster Payments payments. The CHAPS rules
  provide for one. Its maximum is "£85,000, less the amount of any Reimbursable FPS APP
  scam payment(s) included in the claim(s) and which is subject to reimbursement in
  accordance with the FPS reimbursement rules", and its maximum excess is "£100, less the
  amount of any claim excess applied under the FPS reimbursement rules". Both depend on
  what was done on the Faster Payments side, and the Faster Payments rules do not mention
  hybrid claims: the Bank's explanatory notes say the case "has not been covered in the
  PSR’s legal instruments and therefore Pay.UK have not covered in the FPS reimbursement
  rules", and the regulator wrote: "We have not made any specific provision in respect of
  hybrid claims in SD21". A sound model would need both parts of the claim and a reading
  of how the Faster Payments side treats them, which the sources do not give. So this rule
  takes claims made wholly of CHAPS payments, and says so wherever it describes itself.
  For the Faster Payments part of a claim on its own, see
  [`app_scam_reimbursement`](../app_scam_reimbursement/).
- **Less than the required reimbursement recovered after the victim was paid** (reading 3),
  a claim with more than one receiving firm once the victim has been paid, and the other
  recovery cases the Faster Payments rule also leaves out.
- **A change to the figures.** The figures on file are for claims reported on or after 7
  October 2024, read for the day of the report (reading 6). A change would come as a new
  version of Annex A, read when it is made. Claims linked to each other (rule 4.4) that
  are reported either side of a change would need reading then, and are not covered: give
  the figures you hold to be right.
- **The deadlines.** The CHAPS rules set the same periods in the same clauses as the
  Faster Payments rules. [`app_scam_deadlines`](../app_scam_deadlines/) counts them from
  the Faster Payments wording.
- **Deciding the facts**, whether the rules apply at all, voluntary reimbursement, which
  payment system the contribution is paid through, and what is reported to the Bank.

[`rule.json`](rule.json) has the full list.

## What may change

The Bank maintains the CHAPS rules and has said it will try to keep them aligned with the
Faster Payments rules, so a change there may be followed here. The regulator's
[APP scams policy roadmap](https://www.psr.org.uk/our-work/app-scams/app-scams-policy-roadmap/)
plans a consultation for December 2026; the roadmap page does not mention CHAPS. The
explanatory notes compare
the CHAPS rules with an earlier version of the Faster Payments rules than the one read
here. `review_by` in [`rule.json`](rule.json) is 31 May 2027.

## Use it

`run_model.mjs` exports `assess` (and the same function as `run`), which a web page can
import with `chaps_scam_reimbursement.mjs` beside it.

```js
const found = {
  gross_negligence_shown: false, victim_party_to_fraud: false, claiming_dishonestly: false,
  private_civil_dispute: false, unlawful_purpose: false, vulnerable_when_made: false,
  vulnerability_material_impact: false, vulnerability_affected_ability: false,
};
assess({
  reported_on: '2025-04-03', excess_chosen_pence: 10000,
  payments: [
    { made_on: '2025-03-10', amount_pence: 6000000, receiving_firm: 'Firm A', ...found },
    { made_on: '2025-03-11', amount_pence: 2000000, receiving_firm: 'Firm B', ...found,
      gross_negligence_shown: true, vulnerable_when_made: true },
  ],
})
// { figures_used: {
//     maximum_reimbursement: { pence: 8500000, source: 'on_file', period_from: '2024-10-07' },
//     maximum_excess: { pence: 10000, source: 'on_file', period_from: '2024-10-07' } },
//   claim_reported_in_time: true, caution_exception_lifted: false, excess_barred: false,
//   payments: [ { reimbursable: true, grounds_for_refusal: [] },
//               { reimbursable: false, grounds_for_refusal: ['consumer_standard_of_caution'] } ],
//   claimed_pence: 8000000, not_reimbursable_pence: 2000000, reimbursable_pence: 6000000,
//   required_reimbursement_pence: 5990000, excess_allowed_pence: 10000,
//   excess_not_allowed_pence: 0, excess_above_the_maximum_excess: false,
//   excess_entered_where_none_is_allowed: false, excess_entered_on_a_linked_claim: false,
//   excess_taken_pence: 10000, above_maximum_pence: 0,
//   receiving_firms: [
//     { receiving_firm: 'Firm A', reimbursable_sent_pence: 6000000, owes_pence: 2995000 },
//     { receiving_firm: 'Firm B', reimbursable_sent_pence: 0, owes_pence: 0 } ],
//   receiving_firms_owe_total_pence: 2995000, sending_firm_bears_pence: 2995000 }
```

The two figures were left out, so the rule used the ones on file, and `figures_used` says
so. The second payment is the case where the two rules part: the Faster Payments rule in this
library would count it as reimbursable on the same findings.

`assess` refuses, with a message, anything it cannot answer: a fact missing or of the
wrong kind, an amount above the largest the rule takes, more than 1,000 payments, a figure left out for a claim reported before 7 October 2024, a date
that is not a day of the calendar, a payment dated after the report, a
vulnerability finding without `vulnerable_when_made`, more money recovered than the
reimbursable payments of the claim, money recovered after the victim was paid that is less
than the required reimbursement or on a claim with more than one receiving firm, money
recovered after the victim was paid while `paid_to_victim_pence` is less than required,
money that with what was already paid would give the victim more than the reimbursable
payments, or a claim too large to work out to the penny. These refusals are the runner's own checks, not
proved claims.

## Run it

Needs [Bend](https://bend-lang.com) 2.0.40, Node, and for `--verdict`, Lean 4. The folder
[`../app_scam_reimbursement`](../app_scam_reimbursement/) must sit beside this one: the
model, the claims and the proofs import it.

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
Lean, the third prints the worked examples. After changing `MODEL.bend` here or in the
Faster Payments folder, run `./build.sh`.

## Worked examples

[`examples.json`](examples.json) has 35 cases with the working written out by hand. We
found no worked example with figures in the CHAPS sources listed above, so all 35 are
invented claims, each citing the clauses it turns on. They leave the two figures out unless
a case gives its own. A few, at £85,000 and £100:

| Case | Paid to the victim | Receiving firms owe | Sending firm bears |
|---|---|---|---|
| £1,000, no excess | £1,000.00 | £450.00 | £550.00 |
| £1,000, £100 excess | £900.00 | £450.00 | £450.00 |
| £250,000, £100 excess | £84,900.00 | £42,450.00 | £42,450.00 |
| £250,000, no excess | £85,000.00 | £42,450.00 | £42,550.00 |
| £20,000, gross negligence shown, made while vulnerable, no material impact | £0.00 | £0.00 | £0.00 |
| The same with a material impact | £20,000.00 | £10,000.00 | £10,000.00 |
| £150,000 refused under rule 3.11(1) and £50,000 to a second firm, £100 excess | £49,900.00 | £0.00 and £24,950.00 | £24,950.00 |

Money recovered after the victim and the contribution were paid, on claims with one
receiving firm and the £100 excess:

| Case | To the victim | To the sending firm | To the receiving firm |
|---|---|---|---|
| £20,000 claim (£19,900 paid), £19,900 recovered | £0.00 | £9,950.00 | £9,950.00 |
| £20,000 claim (£19,900 paid), £20,000 recovered | £100.00 | £9,950.00 | £9,950.00 |
| £250,000 claim (£84,900 paid), £90,000 recovered | £5,100.00 | £42,450.00 | £42,450.00 |

On the first of these, £19,899.99 recovered is refused: it is less than what was paid.

## Does the check catch mistakes?

```bash
python3 mutation_check.py rules/chaps_scam_reimbursement
```

Run from the top of the library. The mistakes are listed in [`mistakes.py`](mistakes.py).

Puts 31 deliberate mistakes into copies of this rule's layer (vulnerability at a payment
left to save it, the exception looked for after the findings are set aside, an excess
taken where it is barred, a linked claim given the whole maximum again, the victim given
all that is recovered, the figures on file beginning a day late, the Maximum Reimbursement
Amount read as £84,000, the Maximum Claim Excess read as £50, and so on). All 31 are refused by the proofs **and** change at
least one worked example. Refused means a proof as written no longer checks against the
changed model, at a place the checker names. Each mistake also names the claim it is said to make false, and the check shows that
this claim's proof, checked on its own with only the proofs it rests on, is refused. That
shows the proof written for the claim no longer checks; that the claim is false, and not
only that its proof stopped fitting, is still a person's reading. Mistakes in the shared
arithmetic are planted and caught in the Faster Payments folder's own check, not here.
This tests the claims and examples against the model, not the reading of the rules.

The proofs are about the functions in [`MODEL.bend`](MODEL.bend) and in the Faster
Payments model beneath it. [`run_model.mjs`](run_model.mjs) is outside them. It uses the
Faster Payments rule's wrapper, with this rule's model, its own sharing of money
recovered after the victim was paid and its own answer on a claim made while the victim
was paid short. It checks
what you enter, refuses what the rule cannot answer, and for each figure calls the model's
function for a single claim or its function for a linked claim, by whether earlier claims
are given. No part of the rule is decided there, but that choice of function is tested,
not proved: the worked examples and the made-up claims below include linked claims and
claims that are not.

[`test_model.py`](test_model.py) checks the built module against plain arithmetic written
out again in Python on 4,000 made-up claims, on 2,000 more with the victim paid short, on
2,000 more with the victim paid short and money recovered, on 2,000 more with money
recovered after the victim was paid, and on 300 chains of linked claims; runs 2,000 claims
through this rule and the Faster Payments rule and checks that they agree and differ exactly where the
claims above say; and checks the refusals.

## Files

| File | What it is |
|---|---|
| `MODEL.bend` | The CHAPS layer over the Faster Payments model |
| `LAWS.bend` | What is claimed |
| `PROOF.bend` | The proofs; they use the Faster Payments folder's proofs and arithmetic |
| `chaps_scam_reimbursement.mjs` (+ `.sha256`) | The model as JavaScript, built by `bend`, tied by hash to its source and to the Faster Payments model it was built with |
| `run_model.mjs` | The input and output shape |
| `rule.json` | What the rule answers, its sources, the figures on file and what it leaves out, for programs to read |
| `sources.json` | The day each source was read and its SHA-256 |
| `examples.json` | Hand-worked cases |
| `test_model.py`, `mistakes.py`, `build.sh` | The tests; the planted mistakes, which the library's `mutation_check.py` runs; rebuild |
| [`reviews/`](reviews/) | An outside review of the rule against its sources and an audit of the code, and a check of the commercial plan, with what was done about each finding |

## Challenges

[`challenges.json`](challenges.json) records every attempt to find fault with this rule and
what came of it: 29 challenges: 27 changed, 2 held. To make one, see
[CHALLENGE_PROMPT.md](../../CHALLENGE_PROMPT.md). A challenge needs a concrete case: the
facts, the answer this rule gives, the answer the source gives, and the words that say so.
