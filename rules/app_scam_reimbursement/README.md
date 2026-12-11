# Reimbursing the victim of a push payment scam, written down and proved

Since 7 October 2024, a person tricked into sending money by Faster Payments (an
authorised push payment, or APP, scam) must, in most cases, be reimbursed by their own
bank or payment firm (the **sending firm**). The sending firm can then ask the firm that
received the money (the **receiving firm**) for a share. Which payments must be
reimbursed, how much the victim is paid and how much each firm bears is set by the Payment
Systems Regulator's requirement and by Pay.UK's reimbursement rules. This folder writes
that down as a small program and proves statements about it.

**This is not advice about anyone's claim.** Whether a payment was a scam, whether the
victim was vulnerable and whether they were grossly negligent are judgements the sending
firm makes. This rule does not make them: you tell it what the firm found about each
payment, and it works out what follows. No payments lawyer or other specialist has checked
the reading. Where the wording can be read more than one way, the reading taken is listed
below, and that list is what a specialist would need to review.

## Sources

First read on 8 December 2026 and fetched again on 9 December 2026, unchanged.
[`sources.json`](sources.json) records the day each was last read and the SHA-256 of what
was read. Every passage in double quotation marks on this page, in
[`rule.json`](rule.json), in [`examples.json`](examples.json) and in the comments of the
`.bend` files is a quotation from one of these sources, and
[`check_quotations.py`](../../check_quotations.py) checks each of them against the source
texts word for word. The sources themselves are not copied here; read them at the links.

- [Pay.UK, Faster Payments Scheme rules, Schedule 4: FPS reimbursement rules](https://www.wearepay.uk/wp-content/uploads/2024/12/FPS-Reimbursement-Rules-Schedule-4-v4.0.pdf),
  version 4.0, dated 1 May 2026 (**rule** below). © Pay.UK; quoted here only in short
  passages.
- [Payment Systems Regulator, Specific Requirement 1](https://www.psr.org.uk/media/xenefhgp/amended-specific-requirement-1-july-2024-corrected.pdf)
  (July 2024, corrected; **SR1** below), the legal instrument the Pay.UK rules carry out,
  and
  [Specific Direction 20](https://www.psr.org.uk/media/rqrpnb0w/amended-specific-direction-20-july-2024.pdf)
  (amended July 2024), which requires firms "to comply with the FPS reimbursement
  requirement, the FPS reimbursement rules" and the reporting standards: with both texts.
- The regulator's notice,
  [The Consumer Standard of Caution Exception](https://www.psr.org.uk/media/tbbdhkcx/sr1-consumer-standard-of-caution-exception-dec-2023.pdf)
  (December 2023), which defines the exception that SR1 and rule 3.6 refer to, and its
  [guidance](https://www.psr.org.uk/media/as3a0xan/sr1-consumer-standard-of-caution-guidance-dec-2023.pdf)
  on it.
- The regulator's two notices of value, both in force from 7 October 2024: the
  [maximum claim excess](https://www.psr.org.uk/media/maslkvyo/sr1-excess-value-supplementary-dec-2023.pdf),
  £100, and the
  [maximum level of reimbursement](https://www.psr.org.uk/media/0w1fmnr5/sr1-max-limit-value-supplementary-sept-2024-publication-version.pdf),
  £85,000.
- [Policy statement PS23/3](https://www.psr.org.uk/media/iolpbw0u/ps23-3-app-fraud-reimbursement-policy-statement-final-june-2023.pdf)
  (June 2023), paragraphs 5.41 to 5.44 on money recovered;
  [policy statement PS23/4](https://www.psr.org.uk/media/kwlgyzti/ps23-4-app-scams-policy-statement-dec-2023.pdf)
  (December 2023), Table 5, the regulator's worked example; the
  [consolidated policy statement PS25/5](https://www.psr.org.uk/media/rhelv4op/ps25-5-app-scams-reimbursement-consolidated-policy-statement-may-2025.pdf)
  (May 2025); the regulator's
  [policy clarifications](https://www.psr.org.uk/our-work/app-scams/policy-clarifications/);
  and its
  [APP scams policy roadmap](https://www.psr.org.uk/our-work/app-scams/app-scams-policy-roadmap/).
  These are policy and guidance, not legal instruments. PS25/5 says that where it differs
  from the legal instruments or the Faster Payments rules, those prevail.

## The rule in seven steps

1. **Which payments are reimbursable?** (rules 3.2, 3.6, 3.8 and 3.11) Rule 3.11 tests each
   payment. A payment is not reimbursable if the sending firm found a ground for refusing
   it, if it was made before 7 October 2024, or if the claim was reported more than 13
   months after its final payment. One ground, gross negligence, does not count against a
   payment made while the victim was vulnerable, and counts against no payment of a claim
   where vulnerability had a material impact at one of them.
2. **How much must the sending firm pay the victim?** (rule 4.15) The reimbursable
   payments, up to the maximum, less any excess the firm chooses to take. No excess where
   the victim was vulnerable at one of the payments and that affected their ability to
   protect themselves.
3. **How much does each receiving firm owe the sending firm?** (rules 5.5 and 5.6) Its
   proportion of half, the proportion being the reimbursable payments sent to it over all
   the reimbursable payments, and worked out as if the full excess had been taken.
4. **What is left with the sending firm?** What it must pay, less what it can ask for.
5. **Do the firm's own figures match?** If you give the excess the firm entered, what it
   actually paid the victim and what it actually claimed from each receiving firm, the
   answer says where each differs from what the rules give, and by how much. Where the
   victim was paid less than required, no claim on a receiving firm agrees (rule 5.1).
6. **Is the claim linked to earlier claims for the same scam?** (rules 4.4 and 4.15) Then
   it takes no new excess, and it has only what is left of the one maximum.
7. **Did money come back?** (rules 6.2 and 6.3) Before the victim is paid, it all goes to
   the victim. After the victim and the contribution are paid, it goes first to the two
   firms, each up to what it paid, and any remainder to the victim. A victim paid less
   than required has not been paid, so nothing is then shared with the firms.

## What to enter

Money is whole pence. Dates are written `YYYY-MM-DD`. For the claim:

| Input | Meaning |
|---|---|
| `reported_on` | The day the victim reported the claim to the sending firm |
| `payments` | Every payment reported in the claim, reimbursable or not (below) |
| `excess_chosen_pence` | The excess the sending firm chose to take from this claim; `0` if none |
| `maximum_reimbursement_pence` | Optional: the maximum for one claim. Left out, the rule uses the figure it holds on file for the day the claim was reported: `8500000` (£85,000) for a claim reported on or after 7 October 2024. A figure given is used in place of it |
| `maximum_excess_pence` | Optional: the maximum claim excess. Left out, the rule uses `10000` (£100) on the same terms. A figure given is used in place of it |
| `paid_to_victim_pence` | Optional: what the sending firm actually paid the victim |
| `claimed_from_receiving_firms_pence` | Optional: what it actually claimed from each receiving firm, as a list of `{receiving_firm, claimed_pence}` naming every receiving firm once |
| `earlier_linked_claims` | Optional: give it when the claim is linked to earlier claims for the same scam. `{required_reimbursement_pence, excess_taken_pence}`: what the sending firm had to pay the victim on the earlier claims, and the excess taken on them |
| `recovered_funds` | Optional: money recovered from the reimbursable payments of this claim. `{amount_pence, when}`, where `when` is `before_the_victim_was_paid` or `after_the_victim_and_the_contribution_were_paid` |

For each payment, all of these; none is assumed:

| Input | Meaning |
|---|---|
| `made_on` | The day the payment was made |
| `amount_pence` | Its amount |
| `receiving_firm` | A label for the firm it went to. The same label means the same firm |
| `gross_negligence_shown` | The sending firm can show that the victim, through gross negligence, did not meet the consumer standard of caution (rule 3.6) |
| `victim_party_to_fraud` | The victim is party to the fraud (rule 3.11(2)) |
| `claiming_dishonestly` | The victim is claiming fraudulently or dishonestly (rule 3.11(3)) |
| `private_civil_dispute` | The amount is the subject of a private civil dispute (rule 3.11(4)) |
| `unlawful_purpose` | The victim paid the amount for an unlawful purpose (rule 3.11(5)) |
| `vulnerable_when_made` | The victim was a vulnerable consumer when this payment was authorised (rule 3.11(1)) |
| `vulnerability_material_impact` | ... and this had a material impact on their ability to protect themselves from the scam (rule 3.6) |
| `vulnerability_affected_ability` | ... and vulnerability affected their ability to protect themselves from the scam (rule 4.15(iii)) |

**The figures.** You supply the facts of the claim; the rule supplies the published
figures and does the arithmetic. The regulator's notices set the maximum at £85,000 and the
maximum excess at £100 for claims reported on or after 7 October 2024, and the rule holds
those two figures on file (they are also in [`rule.json`](rule.json)). Leave a figure out
and the rule uses the figure on file for the day the claim was reported; the answer says
which figure it used, whether you gave it or it was on file, and the day the figures on
file begin (`figures_used`). Give a figure and it is used in place of the one on file, for
any day: the regulator can change a figure, and you may know it before the rule does. If you
leave a figure out for a claim reported before 7 October 2024 there is no figure on file,
and the claim is refused with a message that says so; give the figure and the claim is
answered. Reading 27 sets out why the day of the report decides.

Dates are never guessed. A date that is not a real day of the calendar (`2025-02-30`, or
any day of the year 0000, which the calendar does not have) is refused, and so is a report
dated before one of its payments: a claim reports payments already made. The last two vulnerability facts cannot be true of a payment made while the
victim was not vulnerable, and such input is refused too.

It is for you to know that the rules apply at all: that the payer, the accounts and the
payments are ones the rules cover (rule 3.10 and the definitions in section 10).

**Linked claims.** Rule 4.4 says that payments found to be part of the same scam after
the first claim was reported are raised as a new claim, linked to the first. Whether
claims are linked is for you to say. Work the first claim out as usual. Give the next one
`earlier_linked_claims` with the first claim's `required_reimbursement_pence` and
`excess_taken_pence`. Its answer then carries a `linked_claims` part with the two figures
to give the claim after it: `reimbursed_across_linked_claims_pence` and
`excess_across_linked_claims_pence`. The figures are what the rules required, not anything
more a firm chose to pay. Figures that are themselves beyond the maximum or the maximum
excess are answered, with a warning.

**Money recovered.** Give the amount and when it came back. It may not be more than the
reimbursable payments of the claim. Once the victim has been paid, the sharing is worked
out only for a claim whose payments name one receiving firm; with more than one it is
refused in plain words, for the reason given under what is left out. A firm that was sent
only payments that are not reimbursable counts as one. Without `recovered_funds`, the answer
takes it that nothing was recovered.

Where `paid_to_victim_pence` is less than what is required, enter the money as recovered
`before_the_victim_was_paid`: the victim has not been paid in rule 6.3's sense. It is
answered while it and what was paid are no more than the reimbursable payments, and
`after_the_victim_and_the_contribution_were_paid` is refused (reading 30).

## What is proved

**Proved** means checked by machine for **every** claim the statement allows: any number
of payments, any dates, amounts, firms and findings, any maximum and any excess. It is not
tested on samples. There are 205 claims in [`LAWS.bend`](LAWS.bend): 153 that hold for
every case, set out below, and 52 about a single case each (51 about one particular claim,
which say so, and one about a linked claim with no excess entered). A proof shows that the
program does what the statement says. It does not show that the reading of the rules is
right.

### Dates, the 13 months and 7 October 2024

| What follows | The wording |
|---|---|
| The model counts months across years in calendar order, and 13 months after a month is the month after it a year on (after December, the January after next). | |
| In the thirteenth month the day of the month decides: a report is in time on or before the day with the same number as the payment's. Any day of an earlier month is in time; any day of a later month is late. | rule 3.11(6): "the FPS APP scam claim was reported no more than 13 months after the date of the final FPS APP scam payment of the claim" |
| Time runs from the final payment: a claim is in time exactly when it is within 13 months of at least one of its payments. So a claim reported more than 13 months after every one of its payments has nothing reimbursable in it. | rule 3.8: "reported more than 13 months after the date of the final FPS APP scam payment of the claim" |
| A day in an earlier year, a day in 2024 before October and a day in October 2024 before the 7th are before the start. The 7th of October 2024 and every later day are not. | rule 3.2: "The implementation date is 7 October 2024." |

### The figures on file

The figures are written as pounds times the pence in a pound, and each claim is stated for
any number of pence in a pound, so none depends on the figure 100 being right in the
model; the rows on the pound and on the two figures are what pin them down.

| What follows | The wording |
|---|---|
| The figures on file cover a claim reported on 7 October 2024 or any later day of that October, any day of November or December 2024, and any day of a later year. | notices "comes into force on 7 October 2024"; rule 3.4: "is deemed to be made when the Victim reports" (reading 27) |
| No figure is on file for a claim reported in a year before 2024, in 2024 before October, or in October 2024 before the 7th. | the same |
| The first day the figures on file cover is 7 October 2024, and a pound is 100 pence. | |
| Where the figures cover the day, the maximum on file is 85,000 pounds and the maximum excess on file is 100 pounds. | "The maximum level of reimbursement is set at £85,000."; "Sending PSPs may apply an excess up to a maximum of £100 per claim." |
| A maximum or a maximum excess given is the one used, whatever is on file, and is never refused for want of one on file. | reading 27 |
| Leaving a figure out gives exactly the answer that giving the figure on file would give: the same maximum used, and so the same amount paid to the victim and the same owed by each receiving firm. | |
| A figure left out has none to use, and is refused, where none is on file: 6 October 2024 is refused and 7 October 2024 is not. | reading 27 |

### Each payment

| What follows | The wording |
|---|---|
| With no ground found, a payment made on or after the start, in a claim reported in time, is reimbursable. | rule 3.11 |
| Gross negligence refuses a payment made while the victim was not vulnerable, in a claim where the exception is not lifted. | rule 3.6: the exception "applies where a Sending PSP can demonstrate that a Consumer who has made an FPS APP scam claim has, as a result of gross negligence, not complied with one or more of the following standards" |
| It does not refuse a payment made while the victim was vulnerable. | rule 3.11(1): "the Consumer Standard of Caution Exception does not apply, or the Victim was a Vulnerable Consumer at the time when the APP scam payment was authorised" |
| Nor any payment once the exception is lifted. One payment made while vulnerable, with a material impact, lifts it; a payment without material impact, or made while not vulnerable, lifts nothing. | rule 3.6: it "does not apply if the Victim was a Vulnerable Consumer at the time they made at least one of the FPS APP scam payment(s) in the FPS APP scam claim, and this had a material impact on their ability to protect themselves from the scam" |
| Being party to the fraud, claiming dishonestly, a private civil dispute and an unlawful purpose each refuse a payment, whatever the victim's vulnerability. | rule 3.11(2) to (5) |
| No payment of a claim reported late is reimbursable, and no payment made before the start is. | rule 3.8: "irrespective of whether the Consumer was assessed as Vulnerable"; "FPS APP scam payments that occurred before 7 October 2024" |
| Each ground in the answer is named for its own test: the names come from the proved model. | |
| A reimbursable payment counts in full; one that is not counts for nothing. | rule 4.15: "all Reimbursable FPS APP scam payments" |

### What each receiving firm was sent, and the order of the payments

| What follows | The wording |
|---|---|
| Each firm's figure is the reimbursable payments sent to it, added up, and the firms' figures add up to the reimbursable payments of the claim. | rule 5.5: "the total value of Reimbursable FPS APP scam payments sent to that Receiving PSP" |
| Every penny claimed is either reimbursable or not: the two totals make the total claimed. | |
| However the payments are listed, the claim is in time or not as before, the exception is lifted or not as before, the excess is barred or not as before, each firm was sent the same, and the same totals are claimed and not reimbursable. This is proved for any relisting, not only for two payments changing places. | |

### How much the victim is paid

| What follows | The wording |
|---|---|
| Never more than the maximum, and never more than the reimbursable payments. | rule 3.7: "not required to reimburse APP scam Victims above the maximum level of reimbursement, irrespective of whether the Consumer was assessed as Vulnerable" |
| The excess allowed is never more than the maximum excess, whatever the firm entered. | rule 4.15(i): "up to the maximum claim excess value set by the PSR" |
| One payment made while vulnerable, where vulnerability affected the victim, bars the excess. A payment where it did not, or one made while not vulnerable, bars nothing. Where the excess is barred none is taken, and the reimbursable payments are paid up to the maximum. | rule 4.15(iii): "may not apply a claim excess if the Victim was a Vulnerable Consumer at the time they made at least one of the FPS APP scam payment(s) within the FPS APP scam claim and vulnerability affected their ability to protect themselves from the scam" |
| What is paid, the excess taken and the part above the maximum add up to the reimbursable payments. So every penny claimed is in one of four places: paid to the victim, taken as the excess, above the maximum, or not reimbursable. | rule 4.15: "the full value of all Reimbursable FPS APP scam payments, up to the maximum level of reimbursement and less any claim excess imposed" |
| At or above the maximum, the excess comes off the maximum. Within the maximum and with no excess, the whole of the reimbursable payments is paid. | the same; rule 3.1: "must reimburse the Victim in full" |
| More in reimbursable payments never means a smaller payment. A bigger excess never means a bigger payment. | |
| With nothing reimbursable, nothing is paid, no excess is taken, no firm owes anything and nothing is counted as above the maximum. | |

### The firm's own figures

| What follows | The wording |
|---|---|
| The excess entered is the part the rules allow and the part they do not, added together. With neither warning, it is allowed in full. | |
| Where the answer warns that the excess is above the maximum excess, the excess allowed is the maximum excess. That warning is never given on a linked claim, where no excess at all may be taken; on any other claim it is given exactly when the excess entered is above the maximum excess and the excess is not barred. | rule 4.15(i); rule 4.4 |
| Where it warns that an excess was entered where none is allowed, none of it is allowed. | rule 4.15(iii) |
| A figure the firm used, with the amount it falls short by, is the rules' figure with the amount it goes over by. A figure said to agree is the rules' figure; one said not to agree is over or short by at least a penny. | |
| While the victim has been paid less than the rules require, no claim on a receiving firm agrees, whatever its size. | rule 5.1: "paid the Reimbursable Amount"; "shall become payable" |
| With the victim paid what the rules require or more, or with nothing said of what was paid, a claim agrees exactly when it is the contribution. | the same; reading 14 |
| The cap on a claim is never more than half of what was paid, half of what was required, or the contribution on full payment. While the victim is short it is half of what was paid, or the contribution on full payment if that is lower. | SR1 paragraph 5.12: "50% of the lower of"; reading 28 |
| A cap is settled for a firm sent all of the reimbursable payments, for a firm that owes nothing on full payment, and for every firm where nothing was paid. | reading 29 |
| Where a cap is settled, every sum that could be attributed to the firm's payments gives that same figure, and it is the cap the answer gives. Where the least that could be attributed gives less, none is settled. | SR1 paragraph 5.12: "attributable to"; reading 29 |

### What each receiving firm owes

| What follows | The wording |
|---|---|
| Where an excess is open to the sending firm, what is shared is the lower of the reimbursable payments and the maximum, each less the maximum excess, whatever excess the firm chose. | rule 5.6: "half of the lower of: a. the maximum Reimbursable Amount, reduced by the maximum claim excess value; b. the total of all Reimbursable FPS APP scam payments in the FPS APP scam claim, reduced by the maximum claim excess value" |
| Where the excess is barred, what is shared is what is paid: no deduction. | the regulator's clarification: "no such choice is open to the sending PSP"; "the receiving PSP is not permitted to make such a deduction" |
| Each firm's figure is its own contribution, wherever it comes in the list. | rules 5.5 and 5.6 |
| The contribution is worked out a step at a time, so that no number on the way is much larger than the claim. Step by step or in one sum, the answer is the same, for every claim. | |
| No receiving firm is asked for more than its proportion of half of what is shared, nor for a whole penny less. | rule 5.5: "a proportion of half the Reimbursable Amount"; "divided by the total value of Reimbursable FPS APP scam payments in the FPS APP scam claim" |
| A receiving firm that was sent the whole claim owes exactly half of what is shared, an odd penny dropped. | the same |
| The sending firm always bears at least half of what it must pay, however many receiving firms there are. | the two together |
| What the receiving firms owe and what is left with the sending firm add up to what the sending firm must pay. | |
| However the firms are ordered, each keeps its contribution and the payment to the victim is the same. This is proved for any reordering. | |

### Linked claims

| What follows | The wording |
|---|---|
| On any first claim, what the victim is paid and the excess taken add up to the reimbursable payments, or to the maximum if that is lower. That sum is what a claim uses of the maximum. | rule 4.15 |
| A linked claim is paid its reimbursable payments, up to what is left of the maximum: the maximum less what the earlier claims required and the excess taken on them. | rule 4.4: "the maximum level of reimbursement will also apply across all linked claims" |
| No excess is allowed on a linked claim and none is taken, whatever was entered and whoever the victim is. Any excess entered is shown as not allowed, with a warning; with none entered, or on a claim that is not linked, there is no such warning. | rule 4.4: "must not involve any additional or new excess being applied to the Victim" |
| If the earlier claims were within the maximum, then with this claim they still are. Exactly: what the claims have used, this one included, is what the earlier ones used and this claim's reimbursable payments, up to the one maximum. So across linked claims the one maximum is used as one claim holding all their reimbursable payments would use it, and the victim is paid that much less the one excess taken on the first claim. That is not always what one claim holding all the payments would be paid: see [Linked claims and one claim](#linked-claims-and-one-claim). | rule 4.15(ii) |
| **However many claims are linked**, one after another, each working from the figures left by those before it: what the victim is paid across them, with the excess, never passes the one maximum. And from any first claim on: the only excess across them is the one taken on the first claim, and with it the payments stay within the maximum. | rules 4.4 and 4.15 |
| Every penny of a linked claim's reimbursable payments is paid to the victim or is above what is left of the maximum. | |
| On a linked claim the receiving firms share what the victim is paid on it, with nothing deducted for an excess. The sending firm still bears at least half, and what the firms owe and what it bears add up to the payment. | rule 5.5; see the readings |
| Earlier figures within the maximum are not warned about, and figures beyond it are; the same for the earlier excess against the maximum excess. | |

### Money recovered

| What follows | The wording |
|---|---|
| Before the victim is paid, all that is recovered goes to the victim and none to either firm. | rule 6.2: "all repatriated funds must be transferred by the Receiving PSP back to the Sending PSP" |
| Whenever it comes back, every penny goes to the victim, the sending firm or the receiving firm, and no more than was recovered. | |
| The receiving firm never gets back more than its contribution, nor the sending firm more than it bore: what it had to pay the victim less the contribution. | rule 6.3: "No party should receive back more funds than they paid out" |
| After the victim and the contribution are paid: while what is recovered is no more than twice the contribution, the receiving firm gets half of it, an odd penny dropped. From there on it has its contribution back in full. | SR1 paragraph 5.17: "50% each to the sending and receiving PSPs, subject to the following maximum amounts" |
| Until all that the sending firm had to pay the victim has been recovered, the sending firm gets the rest and nothing goes to the victim. | see the readings |
| Once that much has been recovered, the sending firm has back what it bore, the receiving firm its contribution, and the remainder goes to the victim. | rule 6.3: "any remainder to the Victim" |
| On any claim, linked to earlier claims or not, with what comes back the victim never has more than the reimbursable payments, so long as no more than those was recovered. | PS23/3 paragraph 5.43: "There should not be any cases where victims receive more than 100% of their original claim." |
| While the victim has been paid less than the rules require, rule 6.3 does not apply. Paid that or more, or with nothing said of what was paid, it does. | rule 6.3: "If the Sending PSP has paid the Reimbursable Amount to the Victim"; reading 30 |
| With a victim paid in part, money going back to them is answered exactly while it and what was paid are no more than the reimbursable payments. With nothing paid, any sum that can be entered is answered. | rule 6.2: "If the Sending PSP has not paid the Reimbursable Amount to the Victim"; reading 30 |
| Paid in full or more, or with nothing said, what was paid changes nothing about money entered as recovered before payment. | reading 30 |

### Particular claims

With the £85,000 maximum and £100 maximum excess (the proofs count in units of £50, which
is exact for these claims), and real dates:

| Claim | Proved answer |
|---|---|
| £1,000 scam, no excess, £50 excess, £100 excess (the regulator's Table 5) | £1,000, £950 and £900 paid; the receiving firm owes £450 each time |
| The same, excess barred | £1,000 paid; the receiving firm owes £500 |
| £3,000 and £1,000 to two firms, excess barred | they owe £1,500 and £500 |
| £550 to each of two firms | each owes £250 |
| £1,000 with the excess barred, £900 paid to the victim, £500 claimed from the one receiving firm | the claim does not agree; it is capped at £450 |
| £85,050 with a £100 excess | £84,900 paid; £50 above the maximum |
| £50 with a £100 excess | nothing paid, £50 taken as the excess; with the excess barred, £50 paid |
| £550 to each of two firms and £350 to a third that is the subject of a private civil dispute | the third payment is not reimbursable; £1,000 paid with the full excess; the firms owe £250, £250 and nothing |
| Last payment 30 January 2025 | in time on 28 February 2026, late on 1 March 2026 |
| Last payment 31 December 2024 | in time on 31 January 2026, late on 1 February 2026 |
| Payments on 10 January and 20 June 2025 | in time on 20 July 2026, late on 21 July 2026 |
| £100,000 reported late | nothing paid, nothing counted as above the maximum |
| £500 on 6 October 2024 and £500 on 7 October 2024 | only the second is reimbursable; £500 paid |
| Gross negligence on two payments of £1,000, vulnerable at the second only, no material impact | the first is refused, the second is not; with the £100 excess, £900 paid |
| The same with a material impact at the second | both are reimbursable |
| A payment on 6 October 2024, the subject of a private civil dispute, reported late | refused on those three grounds, by name, and no other |
| £2,000 linked to earlier claims that paid £83,900 and took £100 | £1,000 paid, the rest of the maximum; the receiving firm owes £500 |
| £1,000 linked to a first claim of £50 that went wholly to the excess | £1,000 paid in full |
| £50,000 with the £100 excess, then two linked claims of £20,000 each | £49,900, then £20,000, then the £15,000 left: £84,900 across the three |
| £1,000 with the £100 excess, all recovered afterwards (the example in PS23/3 paragraph 5.43) | £100 to the victim, £450 to each firm |
| The same, £500 recovered; £350 recovered | £250 to each firm; £200 to the sending firm and £150 to the receiving firm |
| £1,000 with no excess taken, £950 recovered; all recovered | £500 and £450; £550 and £450; nothing to the victim |
| £1,000 recovered before the victim is paid | all of it to the victim |
| £1,000 with the excess barred and £900 paid, money then recovered | rule 6.3 does not apply; £100 recovered is answered, and goes to the victim as any money recovered before payment does; all £1,000 is not answered |

## What writing it down brought out

1. **The receiving firm's share does not depend on the excess the sending firm chooses.**
   On a £1,000 scam the receiving firm owes £450 whether the sending firm takes £0, £50 or
   £100 from the victim. A sending firm that takes less than the full excess bears the
   difference alone. This is the regulator's own table, and here it is proved for every
   claim: the sending firm always bears at least half.
2. **Two texts, one figure only if read together.** Pay.UK's rule 5.6 says the share is
   half of the reimbursable payments "reduced by the maximum claim excess value". SR1 puts
   it another way: the receiving firm pays 50% of the lower of what the sending firm paid
   and what it was required to pay (paragraph 5.12), and "may deduct 50% of the maximum
   claim excess amount" if the sending firm "chooses not to apply the maximum claim excess
   value" (paragraph 5.15). For no excess and for the full excess the two agree: £450 on
   £1,000. For a £50 excess, taking paragraph 5.15 word for word gives 50% of £950, less
   £50: £425. Rule 5.6, the regulator's Table 5 and its consolidated statement ("All 50-50
   liability splits must be calculated on the assumption that a £100 claim excess has been
   applied", PS25/5 paragraph 3.34) all give £450. This rule gives £450. It is a
   difference of drafting between two texts, and the regulator's table and statement
   settle the figure.
3. **The order matters just above the maximum.** £85,050 with a £100 excess is £84,900:
   the maximum first, then the excess. Taking the excess first would give £84,950.
4. **A claim smaller than the excess leaves nothing to pay.** With the full excess,
   reimbursable payments of £100 or less are reimbursable and the payment is £0. The
   regulator said as much when it set the excess (PS23/4, paragraph 6.20).
5. **On a small claim with no excess taken, the sending firm bears it all.** £60, no
   excess: the victim is paid £60. What is shared is £60 "reduced by the maximum claim
   excess value", which leaves nothing, so the receiving firm owes nothing.
6. **Three wordings for vulnerability, and they do three different things.** Rule 3.11(1)
   saves one payment from the caution exception if the victim was vulnerable "at the time
   when the APP scam payment was authorised". Rule 3.6 lifts the exception from the whole
   claim if that was so for at least one payment "and this had a material impact on their
   ability to protect themselves from the scam". Rule 4.15(iii) bars the excess if
   "vulnerability affected their ability to protect themselves from the scam", without
   the word material. So a victim can be vulnerable at one payment only, with no material
   impact: that payment is saved, the others are not, and an excess may still be taken.
   The maximum, the 13 months and the other grounds apply to a vulnerable victim all the
   same.
7. **A claim can be part reimbursable, and only that part is shared.** A payment that
   fails a test drops out of the total, out of the maximum and out of the proportions: a
   receiving firm that was sent only such a payment owes nothing.
8. **Thirteen months needs a rule for the ends of months.** Thirteen months after 30
   January 2025 would be 30 February 2026. The texts do not say what then; see the
   readings.
9. **Odd pennies.** Half of £100.01 is not a whole number of pence, and three firms'
   proportions of £500 can come to £166.665 each. Neither text says what happens to the
   fraction. See the readings.
10. **Linked claims share one maximum and one excess, and are not always paid as one
    claim would be.** Because a claim's payment and its excess together are its
    reimbursable payments up to the maximum, carrying those two figures forward is enough:
    across any number of linked claims, what the victim is paid and the one excess taken
    on the first claim come to the claims' reimbursable payments together, up to the one
    maximum. That is proved for any number of claims. It is not the same as being paid
    what one claim holding all the payments would be paid. Each linked claim is its own
    claim for the time limit, the caution exception, the excess and the deduction from
    the receiving firms' shares, so the two can differ. See
    [Linked claims and one claim](#linked-claims-and-one-claim), below.
11. **Halves of recovered money do not always fit.** A sending firm that took less than
    the full excess bore more than the receiving firm did. On £1,000 with no excess it
    bore £550 and the receiving firm £450. If £950 comes back, half each would be £475,
    which is more than the receiving firm paid. The texts cap each firm at what it paid;
    where the other firm's share then goes is a reading, below.

### Linked claims and one claim

Linked claims are paid between them what one claim holding all their payments would be
paid when two things hold: the first claim took the whole excess that one claim would
take, and each payment is reimbursable on its own claim exactly when it would be on one
claim. Where either fails they can differ, as in each row below. Every row is the rule's
own answer, and [`test_model.py`](test_model.py) checks each figure. Each difference comes
from one of the [readings](#readings-taken-and-the-other-readings), named in the last
column; on the other reading, that difference would close. With the £85,000 maximum and
the £100 maximum excess:

| Payments | As one claim | As a first claim, then a linked claim | Why |
|---|---|---|---|
| £40, then £1,000 found later; the firm chooses the £100 excess | £940 paid; the receiving firm owes £470 | £0, then £1,000: £1,000 paid. The receiving firm owes nothing, then £500 | The first claim takes its £40 as the excess, and a linked claim takes none (*a linked claim takes no excess at all*) |
| £500 refused as a private civil dispute, then £1,000; the firm chooses the £100 excess | £900 paid; the receiving firm owes £450 | £0, then £1,000. The receiving firm owes nothing, then £500 | No excess was taken on the first claim, and still a linked claim takes none (the same reading) |
| £60, then £1,000; no excess | £1,060 paid; the receiving firm owes £480 | £60, then £1,000. The receiving firm owes nothing, then £500 | Rule 5.6 deducts the maximum excess from what is shared on the first claim, where £60 leaves nothing to share (*nothing is deducted on a linked claim*) |
| £1,000 where gross negligence is shown and the victim was not vulnerable; then £1,000 made while vulnerable, with a material impact on their ability to protect themselves | £2,000 paid: the caution exception is lifted from the whole claim (rule 3.6) | £0, then £1,000 | *Each linked claim is its own claim for the time limit and the caution exception* |
| £1,000 with the £100 excess; then £1,000 made while vulnerable, which affected the victim's ability to protect themselves | £2,000 paid: no excess may be taken (rule 4.15(iii)) | £900, then £1,000: £1,900 | The excess taken on the first claim stays taken (*vulnerability on a linked claim does not give back an earlier excess*) |
| £50,000 with the £100 excess; then £40,000 made while vulnerable, which affected the victim's ability to protect themselves | £85,000 paid, the maximum | £49,900, then £35,000: £84,900 | The same: the earlier excess still counts against the one maximum |
| £1,000 on 10 January 2025, reported on 1 March 2026; then £500 on 20 December 2025, found and linked on 5 March 2026 | £1,500 paid: the final payment was within the 13 months | £0, reported late; then £500 | Each linked claim has its own final payment (*each linked claim is its own claim for the time limit and the caution exception*) |

## Readings taken, and the other readings

1. **Every test of rule 3.11 is taken payment by payment**, as its opening words say: "An
  FPS APP scam payment is a Reimbursable FPS APP scam payment if the Sending PSP, having
  conducted an assessment, determines that". You give the findings for each payment. Two
  things are facts about the whole claim and are worked out: whether it was reported in
  time, and whether the caution exception is lifted.
2. **The 13 months run from the latest payment listed, whether or not that payment is
  itself reimbursable.** Rules 3.8 and 3.11(6) and SR1 paragraph 4.7 all say "the final FPS
  APP scam payment of the claim". Rule 3.4 says the victim should report "within a maximum
  of 13 months of the FPS APP scam payment(s) being made", which could be read as a limit
  for each payment; rules 3.8 and 3.11(6) are the ones that say what need not be
  reimbursed, and they speak of the final payment. Another reading would count from the
  final reimbursable payment. The two part where the final payment is itself refused:
  £1,000 sent in November 2024 and £500 in December 2025 that is the subject of a private
  civil dispute, reported in February 2026. Here the December payment is refused but
  still sets the limit, so the November payment is reimbursable fifteen months after it
  was made; on the other reading the claim would be late and nothing would be. Rule 3.11
  calls a payment an FPS APP scam payment before it applies any of its tests, and rule
  4.15 says "all Reimbursable FPS APP scam payments" where it means those that passed
  them, which is why the reading here is kept. A specialist should look at this
  consequence. The case is among the worked examples.
3. **Thirteen months are calendar months, to the day with the same number, or the end of
  the month where it has no such day.** A last payment on 30 January 2025 can be reported
  up to 28 February 2026; one on 31 December 2024, up to 31 January 2026. The texts do not
  define a month. Counting days, or stopping the day before, are other readings; they
  differ by a day or two at the limit.
4. **7 October 2024 is a test of the day each payment was made.** Rule 3.2 applies the
  requirement to payments "executed from the implementation date", and rule 3.8 excepts
  "FPS APP scam payments that occurred before 7 October 2024". Rule 3.11(6) ends "and not
  before 7 October 2024", which can also be read as a test of the day the claim was
  reported. Because a report dated before one of its payments is refused here, a claim
  reported before 7 October 2024 has only payments made before it, so both readings give
  the same answers.
5. **Three vulnerability facts, each doing what its own rule says** (point 6 above). The
  caution exception is governed by rule 3.6 and rule 3.11(1); the excess by rule
  4.15(iii). SR1 uses the words "material impact" for both (paragraphs 4.2 and 5.21). A
  firm that applies SR1's wording to the excess enters the same answer for
  `vulnerability_material_impact` and `vulnerability_affected_ability`.
6. **Any payment of the claim can lift the exception or bar the excess**, even one that is
  itself not reimbursable on another ground. Rule 3.6 says "at least one of the FPS APP
  scam payment(s) in the FPS APP scam claim" and rule 4.15(iii) "within the FPS APP scam
  claim". SR1 paragraph 5.21 bars the excess where the victim was "a vulnerable consumer
  when they made a reimbursable FPS APP scam payment, and this had a material impact",
  which is narrower in both respects.
7. **The receiving firms' deduction follows the excess.** Rule 5.6 applies "If the Sending
  PSP chooses not to apply the maximum claim excess value, and where the Victim is not
  assessed as a Vulnerable Consumer". The deduction exists because the sending firm had a
  choice, and the regulator's clarification says that where the excess is barred "no such
  choice is open to the sending PSP" and "the receiving PSP is not permitted to make such
  a deduction". So the deduction is made unless the excess is barred, and the fact that
  governs it is `vulnerability_affected_ability`. The other reading takes rule 5.6's words
  alone: any finding that the victim was vulnerable, even one that did not affect them,
  would take the claim out of rule 5.6, and the receiving firms would share what was
  actually paid.
8. **The maximum first, then the excess.** Rule 4.15: "the full value of all Reimbursable
  FPS APP scam payments, up to the maximum level of reimbursement and less any claim excess
  imposed"; SR1 paragraph 5.2 has the same order, and rule 5.6(i)(a) speaks of "the maximum
  Reimbursable Amount, reduced by the maximum claim excess value". The other reading takes
  the excess from the payments before the maximum; it differs only above the maximum (by
  the excess, so by up to £100).
9. **The maximum is measured against the reimbursable payments**, not against everything
  claimed.
10. **Fractions of a penny are dropped from each receiving firm's share.** The texts do not
  say. Dropping them means no receiving firm is asked for more than its proportion, and
  the sending firm bears the odd penny or pennies. Rounding to the nearest penny, or giving
  the odd penny to one receiving firm, are other readings; each changes a firm's share by
  less than a penny.
11. **Rule 5.6 over SR1 paragraph 5.15 taken word for word**, for an excess between nothing
  and the maximum: see point 2 above. SR1 is the requirement the regulator placed on the
  operator of Faster Payments; rule 5.6 is how the operator has written it into its rules.
  Specific Direction 20 requires firms to comply with both, and the regulator's table and
  statement agree with rule 5.6.
12. **Reduced by the maximum excess never goes below nothing**, and the excess taken is
  never more than there is to take it from. On a £60 claim with a £100 excess the answer
  shows £60 taken and nothing paid.
13. **An excess entered beyond what the rules allow is cut down, and the answer says so.**
  It shows the part allowed and the part not, with a warning for an excess above the
  maximum excess and another for an excess entered where none is allowed. Every other
  figure is worked out with the excess the rules allow.
14. **The contributions are worked out on what the rules require the sending firm to pay,
  and none is due while the victim has been paid less.** SR1 paragraph 5.12 shares
  "50% of the lower of" what was paid and what was required. If you give what the firm
  actually paid, the answer shows how far it is over or short. A firm that paid more
  made a voluntary reimbursement, which is allowed and is not shared (rule 5.2: "any
  Voluntary reimbursement"). The contributions in `receiving_firms` are those on payment
  in full. Rule 5.1 makes a contribution payable only once the sending firm has "paid
  the Reimbursable Amount", and SR1 paragraph 5.13 lets it be claimed only "after the
  sending PSP has reimbursed the victim". So where `paid_to_victim_pence` is less than
  what is required, no entry of `claimed_from_receiving_firms` agrees: each says
  `not_yet_payable` or `not_settled`, and why (readings 28 and 29). A firm that paid the
  victim £900 of a required £1,000 and claimed £500 from the one receiving firm is shown
  as not agreeing, £50 above a cap of £450. Without `paid_to_victim_pence` a claim is
  compared with the contribution on full payment. *Other reading:* paragraph 5.12 on its
  own gives a contribution on a part payment as soon as it is made, so that a claim of
  £450 would be due. It is set aside because rule 5.1 and paragraph 5.13 say when a
  contribution may be claimed.
15. **A claim with nothing reimbursable** draws no contribution, takes no excess and counts
  nothing as above the maximum. Anything the sending firm pays on it is voluntary, which
  rule 3.9 puts "outside of the scope of the FPS reimbursement requirement".
16. **A linked claim takes no excess at all.** Rule 4.4 says it "must not involve any
  additional or new excess being applied to the Victim". That is taken word for word, even
  where the first claim was smaller than the excess, so that less than the full excess was
  taken on it, and where nothing on the first claim was reimbursable, so that no excess
  was taken on it at all. A £1,000 claim linked to a first claim whose only payment was
  refused is paid £1,000, and its receiving firm owes £500; the same claim, not linked,
  would be paid £900 with the £100 excess, and the firm would owe £450. Another reading
  would let the firm take the unused part of its one excess from the linked claim, or all
  of it where none was taken before. Whether claims are linked at all is for you to say:
  give no earlier claims and the rule works the claim as a first claim.
17. **What earlier claims used of the maximum is what they required the victim to be paid,
  and the excess taken on them.** Rule 4.15 takes the excess off after the maximum, so a
  first claim of £85,000 with a £100 excess has used the whole maximum though only £84,900
  was paid. Another reading would count only what was paid, and leave £100 of the maximum
  for a linked claim. With the reading taken, linked claims use the one maximum as one
  claim holding all their reimbursable payments would use it.
18. **Nothing is deducted from the receiving firms' shares on a linked claim.** Rule 5.6
  reduces what is shared by the maximum excess, and its words do not except linked claims.
  The regulator's clarification on vulnerable consumers ties that deduction to the
  sending firm having a choice about the excess: "no such choice is open to the sending
  PSP". Rule 4.4 leaves no choice on a linked claim either, so the firms share what is
  paid on it. Read by its words alone, rule 5.6 would deduct the maximum excess again on
  each linked claim, and the receiving firms would owe up to £50 less on each.
19. **Each linked claim is its own claim for the time limit and the caution exception.**
  It has its own report date and its own payments; the 13 months run from its own final
  payment, and vulnerability at one of its payments lifts the exception for its payments.
  Rule 4.4 calls it "a new claim". Another reading would take the linked claims as one
  for these purposes too.
20. **Vulnerability on a linked claim does not give back an excess taken on an earlier
  one.** Rule 4.15(iii) bars the excess where the victim was vulnerable at one of the
  payments "within the FPS APP scam claim" and that affected their ability to protect
  themselves. Each claim is assessed on its own payments. So vulnerability at a payment
  of a linked claim bars an excess on that claim, which takes none anyway, and the excess
  taken on the first claim stays taken and still counts against the one maximum: £50,000
  with the £100 excess and then a linked claim of £40,000 made while vulnerable come to
  £84,900, where one claim would pay £85,000. Another reading would let vulnerability on
  any linked claim bar the excess across them all, so that the earlier excess is paid
  back. The rules say nothing about paying back an excess already taken.
21. **The earlier figures are what the rules required.** Rule 4.15(ii) says "Any
  reimbursement to the Victim over the maximum level of reimbursement will be treated as
  a Voluntary reimbursement", so a firm that chose to pay more on an earlier claim has not
  used up more of the maximum.
22. **Money recovered in part goes to the two firms first.** Rule 6.3 lists the sending
  firm's part, the receiving firm's part and then "any remainder to the Victim", and a
  footnote sends the reader to Pay.UK's Best Practice Guide for part recoveries. SR1
  paragraph 5.17 says "50% each to the sending and receiving PSPs, subject to the following
  maximum amounts", and then "Any remainder to the victim". The reading taken: the
  receiving firm gets half, up to its contribution; the sending firm gets the rest, up to
  what it bore; and the victim gets what is left once both are covered. So where the
  receiving firm's half is more than it paid, the surplus goes to the sending firm if it
  is still out of pocket. This follows PS23/3 paragraph 5.43, "Any repatriated funds
  remaining after the PSPs have fully covered their reimbursement costs must go to the
  victim". Read word for word, SR1 paragraph 5.17 could instead send that surplus to the
  victim while the sending firm is still out of pocket: on £1,000 with no excess and £950
  recovered, £25 to the victim and £475 to the sending firm, where this rule gives the
  sending firm £500.
23. **The receiving firm's limit is what it actually contributed**, after the deduction of
  rule 5.6. SR1 paragraph 5.17 says "not including any amount deducted under paragraph
  5.15". Rule 6.3 itself names, for both firms, the contribution "calculated under clause
  5.5", and does not mention rule 5.6, which replaces that figure when the sending firm
  takes less than the full excess. The Bank of England's CHAPS rules, at the same place
  in their own clause 6.3, name clause 5.6 as well. Read word for word, rule 6.3 would
  give the receiving firm back its share of half of what the victim was paid (rule 5.5).
  Wherever rule 5.6 applies that is more than the firm contributed: on £1,000 with no
  excess, £500 where it paid £450. Rule 6.3's own last words forbid that: "No party
  should receive back more funds than they paid out". So the figure is the one after rule
  5.6, as SR1 and the CHAPS wording give it.
24. **The odd penny of recovered money goes to the sending firm.** The receiving firm's half
  drops the fraction, as its contribution does.
25. **Money the sending firm itself recovers is shared in the same way.** The rules speak
  only of money the receiving firm sends back. The regulator's clarification says "we
  would expect the same principle to apply to funds repatriated by the sending PSP". That
  is policy, not a rule.
26. **A court, a regulator, the police or a disputes body can direct otherwise.** Rule 6.1
  applies the sharing "subject to any alternative instructions received from a court,
  regulator, law enforcement or disputes body". This rule gives the sharing where there
  is no such instruction.
27. **The day the claim was reported decides which figures are on file for it.** The
   regulator's two notices set the figures: "The maximum level of reimbursement is set at
   £85,000." and "Sending PSPs may apply an excess up to a maximum of £100 per claim."
   Each says it "comes into force on 7 October 2024" and continues "until such time as it
   is varied or revoked", and neither has been varied. The figures are for a claim, not
   for a payment: rule 3.7 says the maximum "applies to each FPS APP scam claim and is set
   by the PSR and published on its website", rule 4.15(i) lets firms apply "a single claim
   excess to each FPS APP scam claim", and SR1 paragraph 4.4 says "The maximum level of
   reimbursement applies to each FPS APP scam claim." Rule 3.4 says a claim "is deemed to
   be made when the Victim reports", the duty to pay arises then (rule 3.1) and is met
   within five business days of the report (rule 3.3). So a figure left out is the figure
   on file for the day of the report: £85,000 and £100 for a claim reported on or after 7
   October 2024. *Other reading:* the figure in force when a payment was made. It is set
   aside because a claim can hold payments made over many months, the maximum is one figure
   for the claim, and the texts give no way to choose between the payments' figures. The
   two readings differ only for a claim reported before 7 October 2024, whose payments
   were all made before that day and are not reimbursable anyway (rule 3.8). For such a
   claim the rule refuses when a figure is left out, as none is on file, and answers when
   the figures are given. If a figure is varied, the new notice says from when, and is read
   then; claims linked to each other (rule 4.4) that are reported either side of a change
   would need reading then, and are not covered.
28. **Where the victim was paid short, a claim is capped at the lower of two figures:**
   50% of the lower of what was paid and what was required (SR1 paragraph 5.12), and the
   contribution on full payment (rules 5.5 and 5.6). On £1,000 with no excess taken, £900
   paid caps the claim of the one receiving firm at £450, and £800 paid at £400. Reading
   29 says when a figure is given where there are several receiving firms. *Other
   reading:* SR1 paragraph 5.15 taken word for word, which says the receiving firm "may
   deduct 50% of the maximum claim excess amount" from the paragraph 5.12 figure where
   the excess was not applied: £400 on £900 paid, and £350 on £800. It is set aside for
   the reason given in reading 11.
29. **How a shortfall is shared among receiving firms is not settled, and a figure is
   given only where it makes no difference.** Paragraph 5.12 takes what was paid that is
   "attributable to" the payments made to each receiving firm, and does not say how a
   part payment is attributed among them. However it is, a firm's payments are attributed
   at least what the other firms' payments cannot take up. Where that least already gives
   the figure the whole payment would, that is the cap: for a firm sent all the
   reimbursable payments, for a firm that owes nothing on full payment, where nothing was
   paid, and where the shortfall is too small to matter. With £600 sent to one firm and
   £400 to another, no excess taken and £990 paid, the caps are £270 and £180. Otherwise
   the entry says `not_settled` and gives no figure. *Other reading:* in proportion to
   what each firm was sent, as rule 5.5 shares the contribution. With the same two firms,
   the excess barred and £900 paid, the caps would then be £270 and £180. The texts do
   not say so, and a part payment could as well be put against the payments in the order
   they were made. [Challenge 62](challenges.json) stays open for this.

30. **While the victim is short, nothing recovered is shared between the firms.** Rule 6.2
   applies "If the Sending PSP has not paid the Reimbursable Amount to the Victim", and
   rule 6.3 "If the Sending PSP has paid the Reimbursable Amount to the Victim" (and the
   receiving firm its contribution). A firm that paid £900 of a required £1,000 has not
   paid it. So where `paid_to_victim_pence` is less than what is required, money entered as
   recovered `after_the_victim_and_the_contribution_were_paid` is refused: the two facts
   cannot both be so. Money entered as `before_the_victim_was_paid` falls under rule 6.2
   and goes to the victim, so long as it and what was paid are no more than the
   reimbursable payments of the claim. Past that it is refused too: it would give the
   victim more than those payments (PS23/3 paragraph 5.43: "There should not be any cases where
   victims receive more than 100% of their original claim."), and the rules do not say who
   has the rest. If the figure for what was paid already counts money passed on from this
   recovery, leave it out. The sum is asked only of a victim paid short, because for them
   "before" takes in money that came back after a part payment. For a victim paid what is
   required or more it means money that came back first: the answer is as it was, and what
   should then have been paid is among the things left out. *Other readings:* work from what was paid, so that no party has
   back more than it paid out (rule 6.3: "No party should receive back more funds than they
   paid out"). With the excess barred, £900 paid and all £1,000 recovered, the victim would
   get the £100 still owing and the firms £900 between them: £500 to the receiving firm and
   £400 to the sending firm if the receiving firm paid the full contribution, £450 each if
   it paid the cap of reading 28. Or take rule 6.2 word for word and send all £1,000 to a
   victim who has already had £900. The first is set aside because rule 6.3 does not apply
   until the victim is paid and the rule is not told what the receiving firm paid; the
   second because the victim would end with £900 more than they lost.

## What is left out

- **Deciding the facts.** Whether a payment was an APP scam at all, vulnerability, gross
  negligence, a private civil dispute: these are for the sending firm, and after it the
  Financial Ombudsman Service or a court. The regulator's guidance on the standard of
  caution says "The burden of proof falls exclusively upon the PSP".
- **CHAPS payments**, which have their own reimbursement rules from the Bank of England,
  and claims that mix CHAPS and Faster Payments.
- **The deadlines.** The five business days to pay, stopping the clock and the limit of 35
  business days (rules 3.3 and 4.5 to 4.9), and the receiving firm's five business days
  (rule 5.7).
- **Whether claims are linked** (rule 4.4): whether later payments are part of the same
  scam as an earlier claim. You say so by giving the earlier claims' figures.
- **Money recovered, where the text read here does not settle it.** A footnote to rule
  6.3 says "Further advice and examples on repatriation, including partial repatriation, is
  included in the APP Fraud Reimbursement Best Practice Guide." That guide is Pay.UK's. We
  have not read it and did not find it published. It is the document that would settle
  the points below, and the reading of part recoveries above.
  - *More than one receiving firm, once the victim has been paid.* The texts speak of one
    receiving firm that sends money back. They do not say whether money traced to one
    firm is shared with that firm alone or with all of them. It is refused, in plain
    words.
  - *Money that comes back after the victim is paid but before the receiving firm has
    paid its contribution.* Rule 6.3 covers only the case where both have been paid.
  - *What the sending firm must still pay a victim who had money back first.* Rule 6.2
    sends all of it "to reimburse the Relevant account of the Victim". Whether the firm
    then owes the rest of what it had to pay, and what the receiving firm then
    contributes, is not said. The answer gives where the recovered money goes; its other
    figures are as they stand without the recovery.
  - *Money recovered across linked claims.* On a claim linked to earlier claims,
    `recovered_funds` is money recovered from this claim's own payments, and is worked
    out against what this claim requires and what its receiving firms owe. Money
    recovered from an earlier claim's payments, or shared across the claims, is not
    worked out.
  - *A victim paid short.* Nothing is shared with the firms while the victim has been paid
    less than required, and money that would take the victim past the reimbursable payments
    is not answered (reading 30).
  - *Money recovered from payments that are not reimbursable.* PS25/5 says "Our policy
    does not affect how PSPs should account for any out-of-scope APP scam payments that
    are successfully repatriated."
  - *The timing*: the three business days of rule 6.4 and the 13 months of rule 6.5.
  - *A claim later found not to be covered*, which PS23/3 paragraph 5.44 touches on.
- **A change to the figures.** The figures on file are for claims reported on or after 7
  October 2024, read for the day of the report (reading 27). If the regulator varies one,
  the new notice says from when, and is read then. Claims linked to each other (rule 4.4)
  that are reported either side of a change would need reading then, and are not covered:
  give the figures you hold to be right.
- **Voluntary reimbursement**: anything a firm pays beyond what the rules require, except
  that the answer can show how much more a firm paid.
- **Cases with a victim beneficiary**: a second victim whose account the money passed
  through. Footnotes to rules 4.11.1 and 5.5, added in version 4.0, say the Proceeds of
  Crime Act 2002 or the money laundering regulations "may restrict the value" both of what
  the victim is paid and of the receiving firm's contribution.
- **Claims of an unreal size.** Every claim whose payments come to £562,949,953,421.31
  or less in all is answered to the penny, however it is spread over receiving firms.
  That counts the payments that are not reimbursable as well as those that are and, on a
  claim linked to earlier claims, adds the earlier claims' required reimbursement and
  excess taken. Beyond that a claim may be refused with no answer at all, in plain words;
  it is never answered wrongly. No single amount may be
  above £2,814,749,767,106.55, and a claim may list no more than 1,000 payments.

## What may change

The regulator's APP scams policy roadmap says it will hold a formal consultation in
December 2026, including on "the treatment of claims that cannot be resolved within 35
business days and the treatment of 'returns from investment'", and will publish its
decision and revised legal directions in May 2027, with changes taking effect within six
months of that. It also says its engagement with firms and consumer bodies will consider
"the 13 month reporting requirement". When we read the regulator's consultations page on
8 December 2026 the consultation had not yet been published. This rule is the position in
force on that date. It is due to be read again by 31 May 2027. If the regulator varies the maximum or the
maximum excess, the figures on file are changed in the model, and a claim reported after
the change is read with the new notice (reading 27).

## Use it

`run_model.mjs` exports `assess` (and the same function as `run`), which a web page can
import with `app_scam_reimbursement.mjs` beside it.

```js
const found = {
  gross_negligence_shown: false, victim_party_to_fraud: false, claiming_dishonestly: false,
  private_civil_dispute: false, unlawful_purpose: false, vulnerable_when_made: false,
  vulnerability_material_impact: false, vulnerability_affected_ability: false,
};
assess({
  reported_on: '2025-03-03', excess_chosen_pence: 5000,
  payments: [
    { made_on: '2025-02-03', amount_pence: 300000, receiving_firm: 'Firm A', ...found },
    { made_on: '2025-02-04', amount_pence: 100000, receiving_firm: 'Firm B', ...found },
    { made_on: '2025-02-05', amount_pence: 7000, receiving_firm: 'Firm B', ...found,
      private_civil_dispute: true },
  ],
  paid_to_victim_pence: 390000,
})
// { figures_used: {
//     maximum_reimbursement: { pence: 8500000, source: 'on_file', period_from: '2024-10-07' },
//     maximum_excess: { pence: 10000, source: 'on_file', period_from: '2024-10-07' } },
//   claim_reported_in_time: true, caution_exception_lifted: false, excess_barred: false,
//   payments: [ { reimbursable: true, grounds_for_refusal: [] },
//               { reimbursable: true, grounds_for_refusal: [] },
//               { reimbursable: false, grounds_for_refusal: ['private_civil_dispute'] } ],
//   claimed_pence: 407000, not_reimbursable_pence: 7000, reimbursable_pence: 400000,
//   required_reimbursement_pence: 395000,
//   excess_allowed_pence: 5000, excess_not_allowed_pence: 0,
//   excess_above_the_maximum_excess: false, excess_entered_where_none_is_allowed: false,
//   excess_entered_on_a_linked_claim: false,
//   excess_taken_pence: 5000, above_maximum_pence: 0,
//   receiving_firms: [
//     { receiving_firm: 'Firm A', reimbursable_sent_pence: 300000, owes_pence: 146250 },
//     { receiving_firm: 'Firm B', reimbursable_sent_pence: 100000, owes_pence: 48750 } ],
//   receiving_firms_owe_total_pence: 195000, sending_firm_bears_pence: 200000,
//   paid_to_victim: { agrees: false, more_pence: 0, less_pence: 5000 } }
```

The two figures were left out, so the rule used the ones on file, and `figures_used` says
so. `grounds_for_refusal` names each ground that applies to a payment:
`consumer_standard_of_caution`, `party_to_the_fraud`, `claiming_dishonestly`,
`private_civil_dispute`, `unlawful_purpose`, `reported_late`, `before_7_october_2024`.
The receiving firms are listed in the order they first appear among the payments.

With `earlier_linked_claims` the answer also has `linked_claims`; with `recovered_funds` it
also has a part of the same name. A linked claim of £500 after a first claim that paid
£900 and took the £100 excess, with all £500 recovered afterwards:

```js
assess({
  reported_on: '2025-03-20', excess_chosen_pence: 0,
  maximum_reimbursement_pence: 8500000, maximum_excess_pence: 10000,
  payments: [
    { made_on: '2025-02-20', amount_pence: 50000, receiving_firm: 'Firm A', ...found },
  ],
  earlier_linked_claims: { required_reimbursement_pence: 90000, excess_taken_pence: 10000 },
  recovered_funds: { amount_pence: 50000,
                     when: 'after_the_victim_and_the_contribution_were_paid' },
})
// { ..., required_reimbursement_pence: 50000, excess_taken_pence: 0,
//   receiving_firms_owe_total_pence: 25000, sending_firm_bears_pence: 25000,
//   linked_claims: { maximum_left_pence: 8400000,
//                    reimbursed_across_linked_claims_pence: 140000,
//                    excess_across_linked_claims_pence: 10000,
//                    earlier_claims_above_the_maximum: false,
//                    earlier_excess_above_the_maximum_excess: false },
//   recovered_funds: { to_victim_pence: 0, to_sending_firm_pence: 25000,
//                      to_receiving_firm_pence: 25000 } }
```

Bad input throws `RangeError`: an amount that is missing, negative or not a whole number,
an amount above the largest the rule takes, a date that is not a real day, a report dated
before a payment, no payments, more than 1,000 payments or a list with a gap in it, a yes-or-no fact that is not `true` or `false`, a fact that is not one of
those above, a list of sums claimed that does not name each receiving firm once, more
recovered than the reimbursable payments of the claim, money recovered after the victim
was paid on a claim with more than one receiving firm or while `paid_to_victim_pence` is
less than required, money that with what was already paid would give the victim more than
the reimbursable payments, a figure left out for a claim reported before 7 October 2024, or a claim too large to work out
to the penny. These refusals are the runner's own checks, not
proved claims.

## Run it

Needs [Bend](https://bend-lang.com) 2.0.41, Node, and for `--verdict`, Lean 4.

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

[`examples.json`](examples.json) has 96 cases with the working written out by hand: the
regulator's table, the boundaries, each ground for refusal, the calendar, the three
vulnerability facts, the firm's own figures, linked claims, money recovered, the figures
on file (left out, given in their place, and the first days they cover) and each reading
above. The worked cases leave the two figures out unless a case gives its own. The first three are the three rows of the regulator's Table 5. One more
follows an example the regulator gives in words, in PS23/3 paragraph 5.43: "if 100% of
funds are recovered, the victim should be reimbursed their claim excess by the sending
PSP". We found no other worked example in the sources listed above. The rest are invented
claims. A few, at £85,000 and £100:

| Case | Paid to the victim | Receiving firms owe | Sending firm bears |
|---|---|---|---|
| £1,000, no excess (Table 5) | £1,000.00 | £450.00 | £550.00 |
| £1,000, £50 excess (Table 5) | £950.00 | £450.00 | £500.00 |
| £1,000, £100 excess (Table 5) | £900.00 | £450.00 | £450.00 |
| £1,000, excess barred | £1,000.00 | £500.00 | £500.00 |
| £85,050, £100 excess | £84,900.00 | £42,450.00 | £42,450.00 |
| £200,000, excess barred | £85,000.00 | £42,500.00 | £42,500.00 |
| £60, no excess | £60.00 | £0.00 | £60.00 |
| £3,000 and £1,000 to two firms, £100 excess | £3,900.00 | £1,462.50 and £487.50 | £1,950.00 |
| £600 and £400 reimbursable, £70 in a private civil dispute, £50 excess | £950.00 | £270.00, £180.00 and £0.00 | £500.00 |
| £500 on 6 October 2024 and £500 on 7 October 2024 | £500.00 | £200.00 | £300.00 |
| £1,000 with gross negligence shown, not vulnerable | £0.00 | £0.00 | £0.00 |
| £500 linked to a £1,000 claim that took the £100 excess | £500.00 | £250.00 | £250.00 |
| £2,000 linked to an £84,000 claim that took the £100 excess | £1,000.00 | £500.00 | £500.00 |

Money recovered on a £1,000 claim with one receiving firm, after the victim and the
contribution were paid:

| Case | To the victim | To the sending firm | To the receiving firm |
|---|---|---|---|
| £100 excess taken, £1,000 recovered (PS23/3 paragraph 5.43) | £100.00 | £450.00 | £450.00 |
| £100 excess taken, £500 recovered | £0.00 | £250.00 | £250.00 |
| £100 excess taken, £500.01 recovered | £0.00 | £250.01 | £250.00 |
| No excess taken, £950 recovered | £0.00 | £500.00 | £450.00 |
| No excess taken, £1,000 recovered | £0.00 | £550.00 | £450.00 |

## Does the check catch mistakes?

```bash
python3 mutation_check.py rules/app_scam_reimbursement
```

Run from the top of the library. The mistakes are listed in [`mistakes.py`](mistakes.py).

Puts 89 deliberate mistakes into copies of the model (twelve months for thirteen, the
start put a day late, the exception lifted without a material impact, the excess taken
before the maximum, a third for a half, a step of the sharing dropped, the earlier excess
left out of what linked claims have used, an excess allowed on a linked claim, the
receiving firm's half of recovered money not held to its contribution, the figures on
file beginning a day late, the maximum read as £84,000, a pound counted as 10 pence, a
figure given ignored for the one on file, a claim said to agree while the victim is
paid short, rule 6.3 applied only to a victim paid short, and so on). All 89
are refused by the proofs **and** change at least one worked example. Refused means a
proof as written no longer checks against the changed model, at a place the checker names.
Each mistake also names the claim it is said to make false, and the check shows that
this claim's proof, checked on its own with only the proofs it rests on, is refused. That
shows the proof written for the claim no longer checks; that the claim is false, and not
only that its proof stopped fitting, is still a person's reading. This tests the claims and examples against the model, not the reading of the
rules.

The proofs are about the functions in [`MODEL.bend`](MODEL.bend).
[`run_model.mjs`](run_model.mjs) is outside them. It checks what you enter, refuses what
the rule cannot answer, and for each figure calls the model's function for a single claim
or its function for a linked claim, by whether earlier claims are given. No part of the
rule is decided there, but that choice of function is tested, not proved: the worked
examples and the made-up claims below include linked claims and claims that are not.

Division in the proofs is Bend's own definition; the built module uses the machine's
whole-number division. [`test_model.py`](test_model.py) checks the built module against
plain arithmetic written out again in Python, with real calendar dates, on 4,000 made-up
claims, on 2,000 more with the victim paid short, on 2,000 more with the victim paid short
and money recovered, on 2,000 more with money recovered after the victim was paid, and on
300 chains of
linked claims worked through one after another, and checks the refusals.

## Files

| File | What it is |
|---|---|
| `MODEL.bend` | The rules |
| `LAWS.bend` | What is claimed |
| `PROOF.bend` | The proofs. The arithmetic they use is in `../../base/NAT.bend`, shared with the other rules, and the `Date` type in `../../base/DATE.bend` |
| `app_scam_reimbursement.mjs` (+ `.sha256`) | The model as JavaScript, built by `bend`, tied to its source by hash |
| `run_model.mjs` | The input and output shape above |
| `rule.json` | What the rule answers, its sources, the figures on file and what it leaves out, for programs to read |
| `sources.json` | The day each source was read and its SHA-256 |
| `examples.json` | Hand-worked cases |
| `test_model.py`, `mistakes.py`, `build.sh` | The tests; the planted mistakes, which the library's `mutation_check.py` runs; rebuild |
| [`reviews/`](reviews/) | Two rounds of outside review of the rule against its sources and of the code, and a check of the commercial plan, with what was done about each finding |

## Challenges

[`challenges.json`](challenges.json) records every attempt to find fault with this rule and
what came of it: 76 challenges: 67 changed, 8 held, 1 open. To make one, see
[CHALLENGE_PROMPT.md](../../CHALLENGE_PROMPT.md). A challenge needs a concrete case: the
facts, the answer this rule gives, the answer the source gives, and the words that say so.
