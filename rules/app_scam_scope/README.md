# Is a push payment scam claim covered at all? Written down and proved

Since 7 October 2024 a bank or payment firm must, in most cases, reimburse a customer who
was tricked into sending money by Faster Payments (an authorised push payment, or APP,
scam). But only some payers, some accounts and some payments are covered. This rule
decides, payment by payment, whether a claim falls within the Faster Payments reimbursement
requirement at all. It is the step before
[`app_scam_reimbursement`](../app_scam_reimbursement/), which works out the money and takes
this question as already decided.

It also gives, for a claim or a payment that is refused, the reason code the regulator's
reporting standard lists for it.

**This is not advice about anyone's claim.** Whether a payment was an APP scam at all,
whether the payer can use the account it went to, where an account is held: these are
judgements and facts for the sending firm, and after it the Financial Ombudsman Service or
a court. This rule does not make them. You tell it what was found, and it works out what
follows. No payments lawyer or other specialist has checked the reading. Where the wording
can be read more than one way, the reading taken is listed below, and that list is what a
specialist would need to review.

**Outside this requirement is not the same as no remedy.** A payment this rule finds out of
scope may still be refunded another way. Of payments made by a fraudster who had control of
the payer's account, PS25/5 says they "may, however, separately qualify as unauthorised
payments under the Payment Services Regulations 2017". For payments before 7 October 2024
it points to reimbursement "under the contingent reimbursement model (CRM) Code", which
firms could sign up to. And a consumer unhappy with how their firm assessed a claim "can
take their complaint to the Financial Ombudsman Service". This rule says only whether the
Faster Payments reimbursement requirement applies.

## Sources

Read on 9 December 2026. [`sources.json`](sources.json) records the SHA-256 of what was
read. Every passage in double quotation marks on this page, in [`rule.json`](rule.json), in
[`examples.json`](examples.json) and in the comments of the `.bend` files is a quotation
from one of these sources, and [`check_quotations.py`](../../check_quotations.py) checks
each of them against the source texts word for word. The sources themselves are not copied
here; read them at the links.

- [Pay.UK, Faster Payments Scheme rules, Schedule 4: FPS reimbursement rules](https://www.wearepay.uk/wp-content/uploads/2024/12/FPS-Reimbursement-Rules-Schedule-4-v4.0.pdf),
  version 4.0, dated 1 May 2026 (**rule** below): rules 3.2, 3.10 and 3.11, and the
  definitions in section 10. © Pay.UK; quoted here only in short passages.
- The Payment Systems Regulator's
  [Specific Direction 20](https://www.psr.org.uk/media/rqrpnb0w/amended-specific-direction-20-july-2024.pdf)
  (amended July 2024; **SD20** below), which places the requirement on firms and defines
  its terms, and
  [Specific Requirement 1](https://www.psr.org.uk/media/xenefhgp/amended-specific-requirement-1-july-2024-corrected.pdf)
  (July 2024, corrected; **SR1** below), which defines them in the same words for Pay.UK's
  rules.
- The regulator's
  [Faster Payments APP scams: Compliance Data Reporting Standard](https://www.psr.org.uk/media/egvjalcq/psr-compliance-data-reporting-standards.pdf)
  (**CDRS** below), "updated October 2024", the version the regulator's
  [page for it](https://www.psr.org.uk/publications/policy-statements/compliance-data-reporting-standards/)
  links to. Its metric 2.3 lists the reason codes.
- Pay.UK's
  [FPS Reimbursement Rules Compliance Monitoring Regime](https://www.wearepay.uk/wp-content/uploads/2026/06/FPS-Reimbursement-Rules-Compliance-Monitoring-Regime-v6.0.pdf),
  version 6.0, dated 5 June 2026, on which reporting standard is in force. © Pay.UK;
  quoted only in short passages.
- The regulator's
  [consolidated policy statement PS25/5](https://www.psr.org.uk/media/rhelv4op/ps25-5-app-scams-reimbursement-consolidated-policy-statement-may-2025.pdf)
  (May 2025), chapter 3, paragraphs 4.5 and 4.9 of chapter 4 on reporting, and its questions and
  answers in chapter 5;
  [policy statement PS23/3](https://www.psr.org.uk/media/iolpbw0u/ps23-3-app-fraud-reimbursement-policy-statement-final-june-2023.pdf)
  (June 2023), paragraphs 2.23 and 2.24 on scams in more than one step; its
  [policy clarifications](https://www.psr.org.uk/our-work/app-scams/policy-clarifications/);
  and its
  [APP scams policy roadmap](https://www.psr.org.uk/our-work/app-scams/app-scams-policy-roadmap/).
  These are policy and guidance, not legal instruments. PS25/5 says of its answers that
  "nothing in this guidance alters in any way the contents of these or any other legal
  instruments we have issued".

## The rule in five steps

1. **Is the payer a Consumer?** (SD20, SR1 and the rule's definition) A service user, one
   who uses Faster Payments through a firm and does not take part in it, who is an
   individual, a microenterprise, or a charity under the income limit. A payer who is not
   has no payment in scope.
2. **Is each payment an FPS APP scam payment?** (rule 3.10 and the definition in section
   10) Over Faster Payments, executed in the UK, authorised by the payer, from a relevant
   account the payer holds with the sending firm, into a relevant account the payer does
   not control, to the account the payer's payment order named, as part of an APP scam.
3. **Was it made on or after 7 October 2024?** (rule 3.2) A payment made before then is
   outside the requirement.
4. **Is anything reimbursable?** Pass the payments in scope to
   [`app_scam_reimbursement`](../app_scam_reimbursement/). Give its grounds for refusing
   each payment back to this rule, and it says whether the claim includes a reimbursable
   payment or is rejected.
5. **Which reason codes?** Each way a payment can fail, here or in the reimbursement rule,
   is matched to a reason code in metric 2.3 of the CDRS. A failure of the definition of an
   APP scam that has no code of its own is given code `vii` (readings 14 and 15).

## How to use it with the reimbursement rule

Run this rule first, without grounds. Each payment comes back `in_scope` or not. Give
only the payments in scope to `app_scam_reimbursement`. That matters: the reimbursement
rule counts the 13 months from the latest payment it is given, and rule 3.8 counts them
from "the final FPS APP scam payment of the claim". A payment that is not an FPS APP scam
payment, such as one to the payer's own account elsewhere, must not set the limit.

Then, to have the outcome of the claim and its reason codes, run this rule again with
`grounds_for_refusal` for each payment in scope, as `app_scam_reimbursement` returned them.

**Answer `app_scam` for whether the firm takes the payment as part of an APP scam claim to
be assessed, not for what the assessment then finds.** A private civil dispute, the payer
being party to the fraud, and a claim made dishonestly are found in the assessment under
rule 3.11; give them to `app_scam_reimbursement`, and its grounds give codes `v` and `x`.
Answered as `app_scam: false`, the same payment would be out of scope with code `vii`, and
would not count towards the 13 months. Reading 11 says why, and gives the other reading.

## What to enter

Yes-or-no facts are `true` or `false`; none is assumed. For the payer:

| Input | Meaning |
|---|---|
| `service_user` | The payer is a service user: "a person who uses a service provided by a payment system and is not a participant in that payment system" (SD20). A firm that takes part in Faster Payments, directly or indirectly, is not one (PS25/5, question 17). The account paid from is provided to the payer, so this also says whether that account is provided to a service user |
| `individual` | The payer is an individual. The payer is the sending firm's customer who holds the account paid from: for a payment from a company's or a charity's account, the company or the charity, not the director or employee who made the payment (reading 3) |
| `enterprise` | Optional: give it only for a payer that is an enterprise. `{persons_employed, annual_turnover_euro_cents, annual_balance_sheet_euro_cents}` |
| `charity` | Optional: give it only for a payer that is "a charity as defined by the Charities Act 2011, Charities and Trustee Investment (Scotland) Act 2005 or the Charities Act (Northern Ireland) 2008" (SD20). `{annual_income_pence}` |

For each payment, all of these:

| Input | Meaning |
|---|---|
| `made_on` | The day the payment was executed, `YYYY-MM-DD` (reading 9) |
| `through_faster_payments` | It was executed and settled through the Faster Payments Scheme |
| `executed_in_the_uk` | The sending firm executed it in the UK |
| `authorised_by_the_payer` | The payer gave their explicit consent to it, or to a series of payments it was part of |
| `app_scam` | A judgement for the sending firm: whether it takes the payment as part of an APP scam claim to be assessed (reading 11). That is: a person used "a fraudulent or dishonest act or course of conduct to manipulate, deceive or persuade" the payer into making it, and the recipient was not who the payer meant to pay, or it was not for the purpose they meant (the definition of an APP scam); and the payment went to the account named in the payer's payment order (rule 3.10(5)). A civil dispute, the payer's part in the fraud and a dishonest claim are found in that assessment and given as grounds, not here. It is `false` for, say, a payment sent to the wrong account by the payer's own mistake, with no one deceiving them, or one the firm sent to an account other than the one in the payment order |
| `sending_account` | The account it was paid from: `{held_by_the_payer, held_in_the_uk, provided_by}` |
| `receiving_account` | The account it was paid into: `{controlled_by_the_payer, held_in_the_uk, provided_to_a_service_user, provided_by}` |
| `grounds_for_refusal` | Optional, for a payment in scope only: the grounds `app_scam_reimbursement` returned for it, `[]` if none. Give it for every payment in scope or for none |

And for each account:

| Input | Meaning |
|---|---|
| `held_by_the_payer` | The payer is a customer of the sending firm and holds this account with it (rule 3.10(1)): the account is provided to the payer, with at least a record, for the payer, of the money passing in, out and through it. Without that record there is no relevant account (reading 4), and the answer is `false` |
| `controlled_by_the_payer` | The payer can access this account and make payments from it. Being in their name is not enough (the definition of an account controlled by the consumer) |
| `held_in_the_uk` | The account is held in the UK: Great Britain and Northern Ireland, not the Channel Islands or the Isle of Man. A virtual account with a UK sort code and account number can be, wherever its holder lives (reading 6) |
| `provided_to_a_service_user` | The account paid into only. It is provided to someone who is not a participant in Faster Payments. An account provided to a payment firm, such as a money remittance firm, by an indirect access provider is not, and there is no relevant account without at least a record, for each customer, of the money passing through it (reading 4) |
| `provided_by` | `credit_union`, `municipal_bank`, `national_savings_bank`, or `another_firm` |

## What the answer gives

For each payment: `in_scope`; `outside_scope_because`, the tests it failed; `reimbursable`,
when grounds were given; and `cdrs_reason_codes`, the codes of metric 2.3 that its failures
match. For the claim: `payer_is_a_consumer`; `claim`, which is one of

- `no_payment_in_scope`: nothing in the claim is covered. The claim is rejected.
- `in_scope`: at least one payment is covered. Give those payments to
  `app_scam_reimbursement`.
- `rejected`: the grounds were given, and no payment is reimbursable.
- `includes_reimbursable_payments`: the grounds were given, and at least one payment is
  reimbursable;

and `cdrs_reason_codes` for the claim, when it is rejected.

The reason codes, as metric 2.3 of the CDRS numbers and names them, and what gives each
here. Every way a payment can fail gives at least one:

| Code | The CDRS | Given for |
|---|---|---|
| `i` | "Payments made before 7 October 2024" | A payment made before 7 October 2024 |
| `ii` | "Payments made for unlawful purposes" | The ground `unlawful_purpose` |
| `iii` | "Payments which take place across other payment systems (Non-FPS payments)" | A payment not through Faster Payments |
| `iv` | "International payments" | A payment not executed in the UK, or from or to an account not held in the UK |
| `v` | "Civil disputes" | The ground `private_civil_dispute` |
| `vi` | "Claimant does not meet the definition of a consumer" | A payer who is not a Consumer |
| `vii` | "Payments do not meet the definition of an APP scam" | A payment that was not authorised by the payer or was not an APP scam; from an account the payer does not hold; into an account the payer controls; from or into an account provided by a credit union, a municipal bank or a national savings bank; or into an account not provided to a service user (reading 14) |
| `viii` | "Consumer standard of caution" | The ground `consumer_standard_of_caution` |
| `ix` | "Time limit for FPS APP scam claims (13 months)" | The ground `reported_late` |
| `x` | "First-party fraud" | The grounds `party_to_the_fraud` and `claiming_dishonestly` |

A code says what a claim would be reported under, not that it must be reported. Metric
2.3 counts claims "deemed ‘in-scope’ for assessment", and PS25/5 says firms need not report
"issues reported by consumers which are unambiguously not in scope of the APP scams
reimbursement requirement". Code `vii` for a failure the CDRS names no code for is this
rule's reading (readings 14 and 15).

**The codes are listed in the CDRS, but the part of it that asks for them had not come into
effect when this was checked.** The CDRS marks metric 2.3 for reporting standard B only.
Standard A, under which the sending firm reports, has the number and value of claims that
are not reimbursable, and of those rejected for the consumer standard of caution (metric
5.1), but not the reason codes of metric 2.3. PS25/5 says standard A "came into effect on 7
October 2024" and standard B is "to come into effect on a date to be confirmed". Pay.UK's
compliance monitoring regime of June 2026 still speaks of the time "If the PSR decide to
bring Reporting Standard B into effect following consultation". The codes are the
regulator's own list of the reasons a claim is rejected, and its
[APP scams reimbursement dashboard](https://www.psr.org.uk/information-for-consumers/app-scams-reimbursement-dashboard/)
points to it: "These rejection reasons are set out in Metric 2.3 in Compliance Data
Reporting Standard." This rule gives the codes for that reason, not because they must be
reported today.

## What is proved

`bend PROOF.bend` checks 106 claims, written in [`LAWS.bend`](LAWS.bend). 91 hold for every
payer, payment and claim; 15 are single cases (the exact limit of two million euros, the
four kinds of firm, and ten particular claims). In plain words:

### The payer

- A payer who is not a service user is not a Consumer, whatever else is said of them. The
  claims below are of a payer who is.
- An individual is a Consumer, whatever else is said of them.
- An enterprise of fewer than ten persons is a Consumer if its turnover does not exceed
  two million euros, whatever its balance sheet, and also if its balance sheet does not,
  whatever its turnover.
- An enterprise of ten or more is not a Consumer as an enterprise, and nor is one over two
  million euros on both figures, however few it employs.
- Two million euros exactly does not exceed the limit; a cent more does; any figure under
  two whole millions does not, and three million or more does.
- A charity with income under one million pounds is a Consumer; one with one million pounds
  or more is not a Consumer as a charity. Anything under one whole million is less than the
  limit, and exactly one million is not.
- A payer who is none of the three is not a Consumer. Nor is a payer that is not an
  individual and is both an enterprise and a charity failing both tests: ten or more
  persons, or over two million euros on both figures, with an income of one million pounds
  or more. The figures of an
  enterprise the payer is not, and the income of a charity the payer is not, make no
  difference.

### The accounts and the start

- Credit unions, municipal banks and national savings banks are excluded, and no other
  kind of firm is.
- A payment made on a day before 7 October 2024 is before the start; 7 October 2024 and
  every later day are not.

### Each payment

- A payment with every feature, by a Consumer, made on or after 7 October 2024, is in
  scope, whatever grounds were found.
- Each feature it lacks takes it out, whatever else is true of it: a payer who is not a
  Consumer, a day before the start, not through Faster Payments, not executed in the UK,
  not authorised by the payer, not an APP scam, a sending account the payer does not hold,
  each account not held in the UK or provided by an excluded firm, a receiving account the
  payer controls, and a receiving account not provided to a service user. Thirteen claims,
  one for each.
- The answer's list of the tests a payment failed holds each test at its own place, failed
  exactly when the fact it names fails: thirteen claims, one for each place. The names the
  answer prints for those places are the field names of the model, which a proof cannot
  see; a test holds them to the places these claims speak of.
- Each reason code is given for a payment exactly when one of the failures or grounds it
  stands for is there, and never otherwise (the table above): ten claims, one for each
  code.
- A payment is not reimbursable before its grounds are given, nor when it is outside
  scope, nor when any ground was found. A payment in scope with no ground found is.

### The claim

- A claim with no payment in scope is answered `no_payment_in_scope`, with every code of
  its payments.
- A claim with a payment in scope, not yet assessed, goes on to be assessed, with no code.
- Once assessed, a claim with a reimbursable payment includes one, with no code; one with
  a payment in scope but none reimbursable is rejected, with every code of its payments.
- The two before, stated again with the payment named at its place in the claim, so that
  they do not rest on the way the claims above ask whether there is such a payment: a
  payment in scope anywhere in a claim sends it on to be assessed, and once assessed, a
  reimbursable payment anywhere in it means it includes one. That no payment is in scope,
  or that none is reimbursable, is still said by asking the payments one by one, as the
  model does, and so are the claims about a claim's codes.
- The codes collected from a claim's payments, which are the codes of a claim with no
  payment in scope and of a rejected claim: none from no payments, and each payment adds
  its own codes, wherever it is listed, and no others. Two sets of codes put together give
  each code exactly when either gives it: ten claims, one for each code, so a code two
  payments share is given once and never cancelled out.
- A claim of at least one payment by a payer who is not a Consumer has no payment in scope
  and is rejected with code `vi`.
- However the payments are listed, the outcome and the codes are the same.

### Particular claims

- A scam in two steps: the claim on the payment to the payer's own account has nothing in
  scope and is rejected with code `vii`, and the claim on the payment on from it goes on to
  be assessed.
- A Faster Payment into an account held in Jersey: nothing in scope, and rejected with code
  `iv`.
- A Faster Payment into an account at a credit union: nothing in scope, and rejected with
  code `vii`.
- Of payments on 6 and 7 October 2024, only the second is in scope.
- A payment to the fraudster on 10 November 2024, found late, and one to the payer's own
  account on 1 December 2025: rejected, with codes `vii` and `ix`.

Proved means each claim follows from the model for every case it covers. It does not show
that the model reads the rules correctly; that is what the readings below and a
specialist's review are for. The checks on what you enter (a real date, a known ground,
grounds for every payment in scope or none), and the way the wrapper splits a sum of money
into whole millions and what is left over before the model sees it, are the wrapper's own,
tested but not proved.

## What writing it down brought out

- **A payment into a credit union account is not covered, on the words.** The definition of
  a relevant account excludes accounts provided by credit unions, municipal banks and
  national savings banks, and rule 3.10 and SD20's own definitions ask for a relevant
  account at both ends. So a victim who sends money by Faster Payments from a bank
  to a fraudster's credit union account is outside the requirement. See reading 4.
- **The 13 months can be set by the wrong payment.** The reimbursement rule counts from the
  latest payment it is given. If a later payment to the payer's own account is given too,
  the limit moves later. Give it only the payments in scope.
- **The reason codes are not yet reported.** The CDRS lists them for reporting standard B,
  which had not come into effect. See [What the answer gives](#what-the-answer-gives).
- **Whether a civil dispute is "not an APP scam" moves the 13 months.** The definition of an
  APP scam and rule 3.11 point different ways on a civil dispute and on a payer who was
  party to the fraud. Which is taken decides whether such a payment counts as the final
  payment of the claim. See reading 11.
- **The CDRS names no code for some failures.** An excluded firm, an account not provided
  to a service user, and a sending account the payer does not hold all fail the definition
  of an APP scam, so they are given code `vii`. See readings 14 and 15.

## Readings taken, and the other readings

1. **Both definitions of an FPS APP scam payment must be met.** Rule 3.10 sets out five
   features under the heading "Validating an in-scope FPS APP scam claim reported by a
   Consumer". Section 10 of the rule, SD20 and SR1 define the same term with five features
   in slightly different words. A payment is taken to be in scope only if it has every
   feature of both. They part in six places:
   - Rule 3.10(1) adds that the payer is "a customer of and holds a Relevant account with
     the Sending PSP"; PS25/5 says of that test "Where this condition is not satisfied, any
     such payments are presently out of scope". It is asked as `held_by_the_payer`.
   - Rule 3.10(1) also asks that the payer "holds that Relevant account as a Consumer": the
     capacity in which the account is held. See reading 3.
   - Rule 3.10(2) says "executed by the Sending PSP from a Relevant account located in the
     UK" where the definition says "executed by that PSP in the UK", so both the account
     and the execution are asked about; PS25/5 says "What matters is whether the payment is
     both executed in the UK and received into a relevant account in the UK".
   - Rule 3.10(3) says "settled through FPS" where the definition says "executed through
     the Faster Payments Scheme"; both are asked as one fact, `through_faster_payments`,
     because the texts give no case of a payment executed through Faster Payments and
     settled another way.
   - Rule 3.10(4) asks for an account "under the control of a Receiving PSP in the UK". It
     is taken to be met by an account held in the UK. See reading 6.
   - Rule 3.10(5) asks that "the payment is executed to the Relevant account identified in
     the Consumer's payment order to the Sending PSP". That is part of `app_scam` here: a
     payment that went somewhere other than where the payer told the firm to send it is not
     the push payment the payer authorised.

   Another reading would take rule 3.10 alone, or the definition alone; the first drops
   the test of where the payment was executed, the second the test that the payer is the
   firm's customer.
2. **A Consumer is a service user who is an individual, a microenterprise or a charity, and
   meeting any one of the three is enough.** The definition: "Consumer, for the purposes of
   this direction, refers to service users of PSPs", and these are "individuals,
   microenterprises (an enterprise that employs fewer than ten persons and that has
   either an annual turnover or annual balance sheet total that does not exceed €2
   million) or charities (a body whose annual income is less than £1 million per year and
   is a charity as defined by the Charities Act 2011, Charities and Trustee Investment
   (Scotland) Act 2005 or the Charities Act (Northern Ireland) 2008)" (SD20).
   - **A service user is one who does not take part in Faster Payments.** SD20: "Service
     user means a person who uses a service provided by a payment system and is not a
     participant in that payment system." PS25/5: "a person who is a participant in Faster
     Payments, whether directly or indirectly, cannot also be a service user for the
     purposes of Specific Direction 20". So a firm that takes part in Faster Payments is not
     a Consumer, however small. SD20 also asks that a relevant account be "provided to a
     service user". For the account paid from this is asked in two parts. That the
     account is provided to the payer, with at least a record for the payer of the money
     passing through it (the test reading 4 gives), is asked with `held_by_the_payer`. That
     the one it is provided to is a service user is asked of the payer, once. Another
     reading would ask the second part of the account as a test of its own; a payer who is
     not a service user would then fail it too, and the payment would have code `vii` as
     well as `vi`.
   - **An individual is a Consumer with no test of size or purpose**, so a sole trader who
     is a service user is one whatever their business. The definition puts no condition on individuals. Another
     reading would test an individual in business as an enterprise.
   - **"fewer than ten persons"**: nine is fewer; ten is not.
   - **"either an annual turnover or annual balance sheet total that does not exceed €2
     million"**: one of the two within €2 million is enough. Exactly €2,000,000.00 does not
     exceed it; €2,000,000.01 does.
   - **"less than £1 million"**: £999,999.99 is less; exactly £1,000,000.00 is not.
   - **The figures are yours.** The texts do not say how persons are counted (by head or
     by full-time equivalent), for which year, or at what rate pounds become euros. You give
     the count, and the turnover and balance sheet in euro cents.
   - **A charity can also be an enterprise.** If you give both `charity` and `enterprise`,
     the payer is a Consumer if either test is met. The texts do not say whether a charity
     with an income of £1 million or more can be a Consumer as a microenterprise. Give the
     enterprise figures only for a payer you take to be an enterprise. The other reading
     would test a charity as a charity only.
3. **The payer tested is the customer who holds the account paid from, in the capacity in
   which they hold it.** Rule 3.10(1) asks that the payment be authorised by a Victim who
   is "a customer of and holds a Relevant account with the Sending PSP" and "holds that
   Relevant account as a Consumer". This rule asks whether that payer is a Consumer, and
   whether they hold the sending account, as two facts. So for a payment from a company's
   account the payer is the company, not the director or employee who pressed the button,
   and the company is tested as an enterprise. The words "as a Consumer" are read to mean
   that you answer `individual`, `enterprise` and `charity` for the holder in the capacity
   in which it holds the account: an individual who holds an account only as a trustee of
   a charity is answered as the charity. The texts do not say more, and a specialist should
   look at this. Another reading would treat any individual as a Consumer, whatever the
   capacity in which they hold the account.
4. **Both accounts must be relevant accounts.** A relevant account is "an account that is
   provided to a service user, is held in the UK and can send or receive payments using
   the Faster Payments Scheme, but excludes accounts provided by credit unions, municipal
   banks and national savings banks" (SD20). Rule 3.10 asks it of the account paid from
   and of the account paid into, and so do SD20's own definitions: an FPS APP scam payment
   is "received in a relevant account in the UK that is not controlled by the consumer",
   and an APP scam is a transfer "to a relevant account not controlled by the consumer".
   So, on the words, a payment into an account at a credit union, a municipal bank or a
   national savings bank is not an FPS APP scam payment, even if it went over Faster
   Payments from a bank. PS25/5 lists among its examples that a relevant account "cannot
   be an account provided by a credit union, a municipal bank, or a national savings bank",
   without saying more about the account paid into. A specialist should look at this
   consequence. The cases are among the worked examples.

   Whether an account is provided to a service user is your fact: of the account paid
   into, `provided_to_a_service_user`; of the account paid from, `held_by_the_payer` and
   the payer's `service_user` (reading 2). PS25/5 gives two tests of it. A relevant account "cannot be an account provided to a Payment Service Provider,
   such as a money remittance firm, by an indirect access provider". And "There must be,
   at least, a unique record, for each consumer, of funds passing in, out, and through an
   account provided by a PSP. If this is not present, there is no 'relevant account'".
   Otherwise an account that meets the definition is one "irrespective of whether the
   account is used to facilitate an international payment transfer".
5. **An account a payment went from or to over Faster Payments can send or receive
   payments using it.** That part of the definition is not asked separately. A payment not
   through Faster Payments is outside scope already.
6. **Where an account is held is your fact.** PS25/5 says held in the UK means that its
   unique identifier "is issued by a Payment Service Provider in the UK and must
   correspond to an identifiable Service User", and that "The term 'UK' within our legal
   instruments is limited to Great Britain and Northern Ireland and does not include the
   Channel Islands". An account held in Jersey, Guernsey or the Isle of Man is not held in
   the UK, even if it has a sort code. Of Gibraltar PS25/5 says "The test will thus be
   whether any accounts provided by those PSPs are 'held in the UK'". Rule 3.10(4) also
   asks for an account "under the control of a Receiving PSP in the UK"; this rule takes
   that to be met by an account held in the UK, as PS25/5's answer on Gibraltar does,
   and asks nothing more of the receiving firm. Where the payer or the recipient lives
   does not matter: "Our policy does not require that the sender or recipient of funds be
   physically domiciled in the UK to fall within its scope". A virtual account with a UK
   sort code and account number, issued by a firm in the UK and meeting the other tests of
   a relevant account, can be one "regardless of where the recipient is domiciled" when it
   is held in the recipient's name; one held in the sender's name can bring a payment from
   it into scope, though the sender, "wherever they are domiciled", must still be a
   Consumer.
7. **Control is a test of what the payer can do with the account paid into, not of whose
   name it is in.** An account controlled by the consumer is "a relevant account that a
   consumer can access and make payments from. It is not sufficient for it to be in the
   consumer's name" (SD20). Rule 3.10(4) reads "received in a Relevant account under the
   control of a Receiving PSP in the UK that is not controlled by the Consumer": "that" is
   taken to mean the account, as section 10 says it plainly ("received in a Relevant
   account in the UK that is not controlled by the Consumer"). So in a scam in more than
   one step, a payment to the payer's own account at another firm is not covered, and the
   payment on from that account is, with that firm as the sending firm. PS23/3: "The new
   reimbursement requirement applies to the Faster Payment to an account controlled by a
   person other than the customer".
8. **Whether a payment was an APP scam, and whether the payer authorised it, are for you
   to say.** They are judgements about what happened. PS25/5: if a fraudster with control
   of the account made the payment, "they are not within scope of the reimbursement
   requirement"; if a lawyer or accountant executed it and "the consumer personally
   authorised the payment order", it can be. The regulator's clarifications say that
   where a money mule is used, "the in-scope transaction is the initial transaction
   between the victim and the mule".
9. **The start is a test of the day each payment was made.** Rule 3.2: "The FPS
   reimbursement requirement applies to all Reimbursable FPS APP scam payments executed
   from the implementation date. The implementation date is 7 October 2024." SD20 says
   "executed on or after the implementation date". PS25/5: "Where any claim is made up of
   a series of payments, any payments made prior to the start date for the new
   reimbursement requirement are not covered by it." 7 October 2024 is in; 6 October 2024
   is out. Both texts speak of the day a payment was executed, so `made_on` is that day. This rule tests the start itself, so a payment made before it is not passed to
   the reimbursement rule. `app_scam_reimbursement` makes the same test, and its ground
   `before_7_october_2024` can then never arise for a payment passed to it; this rule
   refuses it as a ground for that reason.
10. **The other grounds are the reimbursement rule's, taken as given.** Gross negligence,
    being party to the fraud, claiming dishonestly, a private civil dispute, an unlawful
    purpose and a late report are tests of rule 3.11, which `app_scam_reimbursement`
    works out and proves. Working them out again here would be a second copy that could
    drift from the first. So this rule takes the grounds that rule returned and only
    matches them to reason codes. Another design would take the findings themselves and
    repeat the tests.
11. **`app_scam` asks whether the firm takes a payment as part of an APP scam claim to be
    assessed. A civil dispute, the payer being party to the fraud and a dishonest claim
    are grounds found in that assessment.** The first two could each be called "not an APP
    scam": PS25/5 says "Civil disputes do not meet our definition of an APP fraud as the
    consumer has not been deceived", and the definition of an APP scam says "if the
    consumer is party to the fraud or dishonesty, this is not an APP scam". A dishonest
    claim is a fault of the claim, not of the payment, which can be a real APP scam. But rule 3.11 tests them
    of a payment that is already an FPS APP scam payment: it is reimbursable if, among
    other things, "the Victim is not party to the fraud" and "the Victim is not claiming
    for an amount which is the subject of a Private civil dispute". Those tests would have
    nothing to test if such a payment could not be an FPS APP scam payment. And the CDRS
    gives civil disputes code `v` and first-party fraud code `x`, apart from code `vii`. So
    this rule takes them as grounds: answer `app_scam: true` for a payment the firm
    assesses as part of an APP scam claim, and give what the assessment finds to
    `app_scam_reimbursement`, whose grounds give codes `v` and `x`.

    The choice moves the 13 months. Rule 3.11 counts them from "the final FPS APP scam
    payment of the claim", and `app_scam_reimbursement` counts from the latest payment it
    is given, whether or not that payment is reimbursable. On this reading a later payment
    that the assessment finds to be a civil dispute, or one the payer was party to the
    fraud in, is given to it and can be the final one, so an earlier payment reported more
    than 13 months after it was made can be in time. On the definition's reading such a
    payment is not an APP scam, is out of scope with code `vii`, and does not set the
    limit: to take that reading, answer `app_scam: false` for it. A third reading would
    report it under code `v` or `x`, as this rule does, and still not let it set the limit;
    `app_scam_reimbursement` does not take that reading. The texts do not settle which; a
    specialist should look at this. Until then, know that on this reading such a payment
    may move the date from which the 13 months run.
12. **Being party to the fraud and claiming dishonestly are both "First-party fraud".**
    The CDRS does not define the term. PS25/5 describes the exception "Where the consumer
    has acted fraudulently ('first-party fraud')". Another reading would report a payer who
    was party to the fraud under code `vii`, for the reason given in reading 11.
13. **An account outside the UK, or a payment executed outside it, is an "International
    payment".** The CDRS does not define the term. PS25/5 answers a consumer who
    "transferred money overseas" by saying the policy covers payments "where both the
    sending and receiving accounts are held in the UK". Another reading would keep code
    `iv` for payments that leave the UK's payment systems, and report a Faster Payment to
    an account held in Jersey another way.
14. **Every failure of the definition of an APP scam that has no code of its own is code
    `vii`.** The definition is of a person deceiving a consumer "into transferring funds
    from the consumer's relevant account to a relevant account not controlled by the
    consumer"; an authorised push payment is one made "in accordance with an authorisation
    given by its consumer". So a payment the payer did not authorise, one that was not an
    APP scam, one from an account the payer does not hold, one into an account the payer
    controls, and one from or into an account that is not a relevant account because of
    the firm that provided it or because it is not provided to a service user, all fail
    the definition, and are code `vii`. Where the CDRS has a code of its own, that code is
    given instead: an account held outside the UK is code `iv` (reading 13), a payer who
    is not a Consumer code `vi`. Another reading would give `vii` as well.
15. **No failure is left without a code, though the CDRS names none for some.** It names
    none for an account provided by a credit union, a municipal bank or a national savings
    bank, for an account not provided to a service user, or for a sending account the
    payer does not hold; reading 14 puts them under `vii`. Another reading would give them
    no code, on the view that such a claim need not be reported at all. PS25/5 4.9 says
    firms need not include "issues reported by consumers which are unambiguously not in
    scope of the APP scams reimbursement requirement", but also that "If a consumer raises
    an issue that may be in the scope of the APP scams reimbursement requirement, PSPs must
    collate, retain and include it in the data reported to Pay.UK". Whether a payment into
    a credit union account is unambiguously out of scope is itself the question of reading
    4, so this rule gives the code for when such a claim is reported. Two more points bear
    on it. Metric 2.3 counts claims "deemed ‘in-scope’ for assessment" (the CDRS), so
    `vii` for these failures is this rule's reading, not a code the CDRS names for them.
    And a credit union, a municipal bank or a national savings bank provides no relevant
    accounts, so it is not a firm SD20 directs: it "applies to all PSPs participating in
    the Faster Payments Scheme that provide relevant accounts". For a payment sent from an
    account one of them provides, no firm reports under the CDRS at all, and the code is
    only what such a claim would be given if it were reported.
16. **Every code that applies is given, in the CDRS's order.** The CDRS does not say
    whether a claim is counted under one code or several, or which comes first.
17. **A claim is rejected when it includes no reimbursable payment**, and its codes are
    every code of its payments. The definition of a claim closed: "the assessment has
    determined that the FPS APP scam claim did not include any Reimbursable FPS APP scam
    payment(s) and the claim has been rejected". A claim with at least one reimbursable
    payment is not rejected, and has no codes as a claim; each refused payment still shows
    its own. The CDRS counts claims "that are not reimbursable, with reason codes", and
    does not say how a claim refused in part is counted. The regulator's dashboard counts
    such a claim as reimbursable: its metric 2.1.2 includes "transactions within a claim
    that are rejected for reimbursement" when "there is one or more transactions with the
    claim that are reimbursable".

## What is left out

- **Deciding the facts.** Whether it was an APP scam; whether the payer authorised it;
  whether they can use the account paid into; where an account is held; whether the payer
  or the holder of the account paid into takes part in Faster Payments; whether an account
  keeps a record of each customer's money; whether a body is a charity under the Acts or an
  enterprise; how its staff are counted and its figures turned into euros.
- **Which firm must deal with the claim**: whether a firm is a directed firm, whether it
  has registered with Pay.UK, and what happens when the firm paid cannot be identified.
- **CHAPS payments**, which have their own rules from the Bank of England and their own
  reporting standard. See [`chaps_scam_reimbursement`](../chaps_scam_reimbursement/).
- **The other metrics of the CDRS**, such as the four reasons of metric 5.2 for applying
  the consumer standard of caution.
- **Payments into a second victim's account** (a victim beneficiary), which version 4.0 of
  the rule added. Whether such a payment is in scope is for you to say through the facts
  above. How much can be paid back is not this rule's question: the rule says the
  requirement does not supersede firms' obligations "under the Proceeds of Crime Act 2002
  or Anti-Money Laundering Regulations 2017, and these pieces of legislation may restrict
  the value of the Reimbursable Amount".
- **Transfers within one firm.** Whether a payment between two accounts at the same firm
  went through Faster Payments is for you to say. The regulator's dashboard leaves out
  "'on us' APP scam reimbursement", where "both the sending and receiving accounts are
  within the same firm, and the transactions pass via an internal book transfer".
- **Anything after the claim is decided**: the money, the time limits, linked claims and
  money recovered, which are in [`app_scam_reimbursement`](../app_scam_reimbursement/) and
  [`app_scam_deadlines`](../app_scam_deadlines/).

## What may change

The regulator's roadmap says it will consider "the future of our fraud performance data
regime and changes to the compliance data reporting requirements", and guidance "on the
application of the consumer standard of caution, civil disputes and me-to-me
transactions". The last bears on readings 7 and 11. The CDRS says it "is effective from 7
October 2024 until the date of a subsequent version". This rule is the position in force on
9 December 2026. It is due to be read again by 31 May 2027.

## Use it

`run_model.mjs` exports `assess` (and the same function as `run`), which a web page can
import with `app_scam_scope.mjs` beside it.

```js
const bank = { held_by_the_payer: true, held_in_the_uk: true, provided_by: 'another_firm' };
const fraudster = { controlled_by_the_payer: false, held_in_the_uk: true,
  provided_to_a_service_user: true, provided_by: 'another_firm' };
const payment = { through_faster_payments: true, executed_in_the_uk: true,
  authorised_by_the_payer: true, app_scam: true, sending_account: bank };
assess({
  payer: { service_user: true, individual: true },
  payments: [
    { ...payment, made_on: '2024-11-10', receiving_account: fraudster },
    { ...payment, made_on: '2025-12-01',
      receiving_account: { ...fraudster, controlled_by_the_payer: true } },
  ],
})
// { payer_is_a_consumer: true,
//   payments: [
//     { in_scope: true, outside_scope_because: [], cdrs_reason_codes: [] },
//     { in_scope: false, outside_scope_because: ['receiving_account_controlled_by_the_payer'],
//       cdrs_reason_codes: ['vii'] } ],
//   claim: 'in_scope', cdrs_reason_codes: [] }
```

Only the first payment goes to `app_scam_reimbursement`. If it finds that payment reported
late, add `grounds_for_refusal: ['reported_late']` to the first payment and run again: the
claim is `rejected`, with codes `vii` and `ix`.

`assess` refuses, with a message, anything it cannot answer: a fact missing or of the
wrong kind, a key it does not know, a date that is not a day of the calendar (or is in the
year 0000), a figure that is not a whole number, no payments or more than 1,000, grounds
that are not a list, a ground `app_scam_reimbursement` does not give, a ground named twice, `before_7_october_2024` given as a ground (a payment
in scope cannot have it), grounds for a payment not in scope, and grounds for some payments
in scope but not all. These refusals are the wrapper's own checks, not proved claims.

## Run it

Needs [Bend](https://bend-lang.com) 2.0.40, Node, and for `--verdict`, Lean 4. The model
and its proofs stand alone; the Boolean lemmas the proofs need are in `../../base/BOOL.bend`, shared with the other rules, and the `Date` type is in `../../base/DATE.bend`.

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

[`examples.json`](examples.json) has 35 cases worked by hand, at least one for each of the
thirteen tests, each kind of excluded firm, each ground and each code. The sources give no
worked example of these tests, so all 35 are invented claims. A few:

| Case | Claim | Codes |
|---|---|---|
| A firm of nine with turnover of exactly two million euros | `in_scope` | none |
| A firm of nine one cent over two million euros on both figures | `no_payment_in_scope` | `vi` |
| A charity with income of exactly one million pounds | `no_payment_in_scope` | `vi` |
| Paid on 6 and on 7 October 2024 | `in_scope` | none (the first payment has `i`) |
| A scam in two steps: first to the payer's own account | `no_payment_in_scope` | `vii` |
| Into an account held in Jersey | `no_payment_in_scope` | `iv` |
| Into an account at a credit union | `no_payment_in_scope` | `vii` |
| A firm of ten that is also a charity with income of one million pounds | `no_payment_in_scope` | `vi` |
| A firm of nine that is also a charity with income of two million pounds | `in_scope` | none |
| Paid on 31 December 2023 and on 30 September 2024 | `no_payment_in_scope` | `i`, once for both payments |
| Assessed: reported late, with a payment to the payer's own account | `rejected` | `vii`, `ix` |
| Assessed: one payment refused, one reimbursable | `includes_reimbursable_payments` | none |

## Does the check catch mistakes?

```bash
python3 mutation_check.py rules/app_scam_scope
```

Run from the top of the library. The mistakes are listed in [`mistakes.py`](mistakes.py).

Puts 46 deliberate mistakes into copies of the model (a payer who is not a service user
let in, ten persons let in as a microenterprise, two million euros read as a limit to stay
under, the cents over two million not looked at, one million pounds read as a limit to
reach, an enterprise's figures looked at for a payer that is not one, a charity tested as
a charity only, an enterprise and a charity that each fail let in together, an earlier
year not before the start, the year left out of the test for a day before October 2024,
October counted from nought, a credit union, a municipal bank or a national savings
bank not excluded, only the account paid from checked for an excluded firm, a payment to
the payer's own account let in, the test of an account the payer controls turned round,
two tests of the answer put in each other's places, a civil dispute given the code for an
unlawful purpose, claiming dishonestly given no code, the second of two payments' code
`vii` dropped, a code two payments share cancelled out, a payment outside scope made reimbursable, only the
first payment looked at for scope, for being reimbursable or for its codes, and so on).
All 46 are refused by the proofs **and** change at least one worked example. Refused means a proof as written no
longer checks against the changed model, at a place the checker names. Each mistake also
names the claim it is said to make false, and the check shows that this claim's proof,
checked on its own with only the proofs it rests on, is refused. That shows the proof
written for the claim no longer checks; that the claim is false, and not only that its
proof stopped fitting, is still a person's reading. This tests the claims and examples
against the model, not the reading of the rules.

[`test_model.py`](test_model.py) works every answer out again in Python and compares: on
the worked examples and on 4,000 made-up claims. It also checks the limits on each side,
that the start agrees with `app_scam_reimbursement` on every day from 1 December 2023 to
31 July 2025 and three far off, each reported ten days after it was paid, that the order
of the payments makes no difference, that the random claims reach every test, code, ground
and kind of firm, that the grounds taken are those `app_scam_reimbursement` can give, that
the names the answer prints sit at the places the proofs speak of, and that the wrapper
refuses what it should.

## Files

| File | What it is |
|---|---|
| `MODEL.bend` | The payer, the accounts, the tests of each payment, the reason codes and the claim |
| `LAWS.bend` | What is claimed |
| `PROOF.bend` | The proofs. The Boolean lemmas they use are in `../../base/BOOL.bend` |
| `app_scam_scope.mjs` (+ `.sha256`) | The model as JavaScript, built by `bend`, tied to its source by hash |
| `run_model.mjs` | The input and output shape above |
| `rule.json` | What the rule answers, its sources and what it leaves out, for programs to read |
| `sources.json` | The day each source was read and its SHA-256 |
| `examples.json` | Hand-worked cases |
| `test_model.py`, `mistakes.py`, `build.sh` | The tests; the planted mistakes, which the library's `mutation_check.py` runs; rebuild |
| [`reviews/`](reviews/) | Outside reviews of the rule against its sources and of its code, with what was done about each finding |

## Challenges

[`challenges.json`](challenges.json) records every attempt to find fault with this rule and
what came of it: 52 challenges: 51 changed, 1 held. To make one, see
[CHALLENGE_PROMPT.md](../../CHALLENGE_PROMPT.md). A challenge needs a concrete case: the
facts, the answer this rule gives, the answer the source gives, and the words that say so.
