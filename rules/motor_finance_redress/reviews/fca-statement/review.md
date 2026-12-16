# Audit: FCA motor finance statement of 15 December 2026

**Verdict: the central commercial claim goes beyond the FCA's statement.** The FCA expressly identifies compensation under its scheme as a benchmark for what it would want consumers to receive under an individually agreed approach. It does not identify the aggregate output of a CONRED calculator as the minimum amount a lender's programme must pay. Nor does it adopt the authors' implementation, specify that the full hybrid calculation must be retained, or say that the disputed parameters must be negotiated.

The distinction matters. The public pages turn a conditional, consumer-facing regulatory objective into something resembling an established portfolio-level pricing requirement. The rule README is substantially more careful, but repeats part of the same overclaim.

There is also a separate, material error about when ordinary complaint handling resumes.

## Sources and scope

I use these short references throughout:

- **[S1]** [FCA will not defend motor finance scheme legal challenges and sets out no scheme plans](https://www.fca.org.uk/news/statements/fca-not-defend-motor-finance-scheme-legal-challenges-sets-out-no-scheme-plans), 15 December 2026.
- **[S2]** [Motor finance legal challenge to be heard in February 2027](https://www.fca.org.uk/news/statements/motor-finance-legal-challenge-be-heard-february-2027), updated 15 December 2026.
- **[S3]** [Motor finance compensation scheme calculation](https://www.fca.org.uk/news/statements/motor-finance-compensation-scheme-calculation), updated 15 December 2026.
- **[S4]** [Motor finance scheme: settlement offers](https://www.fca.org.uk/firms/information-firms-motor-finance-complaints/settlement-offers), updated 15 December 2026.

All conclusions concern the supplied snapshots. A finding marked **BLOCKED** is not a finding that the authors' assertion is false. It means the evidence needed to establish it is absent.

# Findings, ranked by impact

## 1. Critical — The FCA did not establish a minimum aggregate programme payment

**File:** `motor-finance-page.txt`, “For a lender, in the next month”.

| Authors | FCA |
|---|---|
| “Run every agreement under the rules as made. The total is the least the FCA says it wants an agreed programme to pay, and each agreement's figure can be worked again by anyone with the same module.” | **[S1]** “We would want consumers to get at least the compensation they would have had under the scheme we designed, plus interest, for example by relying on the caps included in our scheme:” |

**What is wrong**

The authors change both the object and the measurement of the FCA's objective:

- The FCA speaks of what **consumers get**.
- The authors speak of what **a programme pays in total**.
- The FCA refers to compensation consumers would have received under its scheme.
- The authors substitute the sum produced by their particular implementation, applied to a lender's whole book.

Those propositions are not equivalent. A programme could match the aggregate while underpaying some consumers and overpaying others. Conversely, the programme might cover a different population, use a different timetable or apply a different method to establish compensation.

There is a legitimate conditional inference here. If the same consumers are covered, the comparison amounts are correct, the interest basis is aligned and every consumer receives at least that amount, the corresponding sum is necessarily at least the sum of those amounts. The FCA did not establish those premises for this calculator or for a whole-book exercise.

The authors' own coverage exclusions make the claim particularly untenable.

**Smallest defensible change**

> Run every supported agreement under the rules as made. The total is a comparison figure for the agreements modelled. The FCA says it would want consumers to receive at least what they would have received under its scheme, plus interest.

---

## 2. High — The headline, homepage and README turn a conditional consumer objective into a definitive numerical floor

**Files:** `motor-finance-page.txt`, `homepage.txt`, `rules/motor_finance_redress/README.md`.

| Authors | FCA |
|---|---|
| “For any programme it agrees with a lender, the scheme's figure is the least it wants paid.” | **[S1]** “Any structured approach we agree with firms on an individual basis would be transparent and public.” |
| “The scheme’s figure is what it wants matched.” | **[S1]** “We would want consumers to get at least the compensation they would have had under the scheme we designed, plus interest, for example by relying on the caps included in our scheme:” |
| “On 15 December the FCA said it will not defend its motor finance scheme, and that any programme it agrees with a lender should pay at least what the scheme would have.” | **[S1]** Same passage. |
| “Its figures are what the rules as made would give, which is the least the FCA says it would want an agreed approach to pay, and each switch shows what one disputed point is worth.” | **[S1]** Same passage. |

**What is wrong**

There are four distinct issues.

### A. The statement is about consumers, not an abstract programme payment

The FCA's formulation is deliberately consumer-facing. The authors remove the recipient. That makes the portfolio-level interpretation in finding 1 substantially easier to draw.

### B. “At least” and “plus interest” cannot be silently collapsed into “the scheme's figure”

The actual sequence is:

> “at least the compensation they would have had under the scheme we designed, plus interest”

The comparator is the compensation the consumers would have had. Interest is expressly additional in the sentence. The FCA does not say merely to match an unspecified scheme figure.

The authors' model already incorporates compensatory interest. Part B does not establish whether the FCA is describing that same interest, additional interest for delay, a different period, or another convention.

It would therefore also be unjustified to conclude that the correct programme benchmark is necessarily the calculator's interest-inclusive result **plus another layer of interest**. The text leaves that unresolved.

### C. “Any programme” is a stronger formulation than the source warrants

The FCA explicitly uses “Any” in its sentence about **transparency and publicity**. Its next sentence expresses what it “would want” consumers to receive.

It is reasonable to understand this as a general objective for individually agreed structured approaches. It is not reasonable to report it as an already established universal pricing condition applicable to every programme.

The headline's use of “wants” rather than “requires” avoids the worst possible misstatement, but “the least” still gives a false impression of numerical certainty.

### D. “Programme” is not invented terminology

This part survives scrutiny. The FCA expressly says:

> **[S1]** “For example, we can agree lender-specific redress programmes with firms (through so-called voluntary requirements or VREQs), which would also bind Financial Ombudsman decisions.”

The problem is not the word *programme*. It is treating one example of a structured approach as if its calculation and minimum payment had already been established.

**Smallest defensible changes**

Motor finance headline:

> For individually agreed approaches, the FCA says it would want consumers to receive at least their scheme compensation, plus interest.

Homepage heading:

> The FCA wants consumers to receive at least their scheme compensation, plus interest.

Homepage body:

> On 15 December the FCA said it would not defend the legal challenges and that, under individually agreed approaches, it would want consumers to get at least their scheme compensation, plus interest.

README:

> Its figures model the rules as made. The FCA refers to compensation under its scheme, plus interest, as the benchmark it would want for consumers under an agreed approach.

---

## 3. High — The pages omit the FCA's own example of an alternative calculation, while selling the full CONRED calculation as the answer

**Files:** `motor-finance-page.txt`, `homepage.txt`, `rules/motor_finance_redress/README.md`.

| Authors | FCA |
|---|---|
| “This is that calculation: CONRED 5 and 6 as made, as a proved module you run on your own book.” | **[S1]** “We would want consumers to get at least the compensation they would have had under the scheme we designed, plus interest, for example by relying on the caps included in our scheme:” |
| “What would the scheme have paid on my book?” | **[S1]** “The small number of cases with the most serious unfairness would receive the compensation decided by the Supreme Court in its motor finance decision, ie 100% of commission paid.” |
| “The scheme’s figure is what it wants matched.” | **[S1]** “Consumers with less serious cases would not receive as much compensation as those treated most unfairly: the lower of either 90% of commission paid or the total cost of credit they paid adjusted for a reasonable cost of credit where appropriate.” |

**What is wrong**

This is the most consequential omission in the presentation of the calculation.

The FCA does not stop after its benchmark sentence. It immediately gives an example of how a structured approach might achieve its objective. That example refers to commission repayment for serious cases and a comparison of caps for less serious cases.

The authors' own description of the hybrid calculation is different in an important respect: it takes the lower of the hybrid formula and the applicable caps. An approach relying on the caps need not reproduce the hybrid formula.

For example, using the authors' own worked figures:

- Hybrid formula: £592.
- Commission cap: £720.
- Adjusted realised cost cap: £1,543.68.

On those figures, the lower of the two specified caps is £720, not £592. This illustrates why the distinction matters. It is not a finding that the FCA's short example prescribes £720 for that agreement; the example does not supply enough detail to establish that.

The FCA's example **supports using the original scheme as a comparator**. It cuts directly against suggesting that an agreed approach must reproduce every step of the original scheme calculation.

The motor finance page eventually says:

> “The rule works CONRED 5 and 6 as made. It does not work out what the Financial Ombudsman Service would decide on a complaint, or any programme a lender agrees with the FCA.”

That qualification is correct. It does not cure the earlier identification of the calculator with the programme minimum.

**Smallest defensible change**

Replace “This is that calculation” with:

> This models CONRED 5 and 6 as made, for comparison. The FCA also describes a possible approach using the scheme's caps; it has not said that an agreed programme must reproduce the full calculation.

---

## 4. High — Ordinary complaint handling is tied to the end of litigation, not the requested stay date

**Files:** `motor-finance-page.txt`, “Said”; `rules/motor_finance_redress/rule.json`, `caution`.

| Authors | FCA |
|---|---|
| “It has asked for the litigation to be stayed until 16 February 2027, the day the hearing would have begun.” | **[S1]** “We have therefore asked the court and those challenging to stay litigation until 16 February 2027. This is when the court hearing would have begun and would allow an orderly transition to complaints handling without a scheme.” |
| “After that, it expects lenders to answer complaints under the ordinary complaint-handling rules, without a scheme.” | **[S1]** “Once litigation ends, and in line with scenario planning we have asked lenders to undertake, firms will need to respond to complaints under our normal complaint-handling rules and deadlines, unless they have agreed an alternative approach individually with us.” |
| “On 15 December 2026 the FCA said it will not defend the challenges to the schemes and has asked for the litigation to be stayed until 16 February 2027, after which it expects complaints to be handled without a scheme; when this was checked the stay had not been granted and CONRED 5 and 6 had not been revoked.” | **[S1]** Same passage. |

**What is wrong**

The first quoted author sentence is accurate. The next sentence changes the trigger.

The FCA identifies two separate events:

1. The requested end date of a stay.
2. The end of litigation.

The authors' “After that” and “after which” connect normal complaint handling to the former. The source connects it to the latter. A stay is not a final determination or necessarily the end of proceedings.

The motor finance page also deletes the express exception for individually agreed alternative approaches. Without that exception, its description of what lenders will have to do is wrong.

The README gets both points right:

> “Once the litigation ends it expects lenders to answer complaints under the ordinary complaint-handling rules, without a scheme, unless a lender has agreed its own approach with the FCA.”

That creates an avoidable contradiction between the public-facing account, the machine-readable caution and the rule's own documentation.

**Smallest defensible change**

> Once litigation ends, firms will need to respond under the normal complaint-handling rules and deadlines unless they have agreed an alternative approach individually with the FCA.

In `rule.json`, end the sentence at “16 February 2027” and use that replacement as a separate sentence.

---

## 5. High — The FCA did not say that most contested scheme parameters must be settled in lender programmes

**File:** `motor-finance-page.txt`, switch introduction and “Three questions this answers”.

| Authors | FCA |
|---|---|
| “Since 15 December the Tribunal may never decide them, but most are terms a redress programme still has to settle one way or the other.” | **[S1]** “So, over the next month, we will discuss with firms more structured ways to resolve claims that get more certain compensation to consumers faster.” |
| “What is each term of a programme worth?” | **[S1]** “For example, we can agree lender-specific redress programmes with firms (through so-called voluntary requirements or VREQs), which would also bind Financial Ombudsman decisions.” |
| “The points the challenges disputed are switches: the high-commission threshold, which cases get the commission back, the APR adjustment, the interest rate.” | **[S1]** “We would want consumers to get at least the compensation they would have had under the scheme we designed, plus interest, for example by relying on the caps included in our scheme:” |

**What is wrong**

“Most are terms a redress programme still has to settle” is an **unmarked inference**, not an FCA statement.

It is also doubtful on the authors' own classification:

- Three switches concern quashing the authority for, or operation of, parts of the statutory schemes.
- Four are expressly described as illustrative replacements rather than remedies the Tribunal could impose in those words.
- The FCA's cap-based example does not specify an APR-adjustment multiplier at all.
- Nothing in Part B requires programmes to adopt the authors' high-commission thresholds, classification of unfairness, annual APR adjustments or interest alternatives.

Some underlying questions will plainly matter to the design of a redress programme. It does not follow that most of these seven particular switches represent terms that every programme must settle.

The authors do not identify this as their inference. They present it as an unconditional statement about what programmes require.

**Smallest defensible change**

> The Tribunal may never decide these points. Some could also matter when designing a lender-specific approach; the switches illustrate their effect under our model.

Replace the question with:

> What are alternative scheme assumptions worth on my book?

---

## 6. High — The synthetic-book headlines describe a total for 10,000 agreements when the calculator refused 500

**Files:** `homepage.txt`, motor finance card; `motor-finance-page.txt`, evidence sentence.

| Authors | FCA |
|---|---|
| “£9.57m what the scheme would pay on 10,000 synthetic agreements (seed 2026)” | **[S1]** “We would want consumers to get at least the compensation they would have had under the scheme we designed, plus interest, for example by relying on the caps included in our scheme:” |
| “On a synthetic book of 10,000 agreements (seed 2026): £9.57m under the rules as made, of which £4.32m is on agreements made before 1 April 2014.” | No Part B source reports these figures. They are the authors' study results. |

**Contradictory evidence in Part A**

The motor finance page itself says:

> “Under the rules as made, 9,500 of 10,000 agreements were answered and 500 refused: 422 voluntary termination, 78 repossession.”

**What is wrong**

The homepage makes an affirmative claim about what the scheme would pay on all 10,000 agreements. The supplied evidence establishes a figure for 9,500. Five per cent of the book is unanswered.

A refusal is not a finding that nothing is payable. The authors explicitly recognise that distinction elsewhere when describing quashed rules and missing table entries.

The motor finance evidence sentence is less categorical than the homepage, but still gives an unqualified whole-book total before explaining the excluded cases much later.

The pre-April 2014 amount is arithmetically consistent with the table:

£9,566,422.97 − £5,243,313.37 = **£4,323,109.60**.

That supports the rounded £4.32m on the answered population, not an unrestricted valuation of the entire synthetic book.

**Smallest defensible changes**

Homepage:

> £9.57m modelled redress on 9,500 of 10,000 synthetic agreements; 500 were refused.

Motor finance page:

> On a synthetic book of 10,000 agreements, the model returned £9.57m across the 9,500 it answered, including £4.32m on agreements made before 1 April 2014.

---

## 7. Medium–high — The advertised range is a model sensitivity, not a range established by the dispute or by the FCA

**Files:** `motor-finance-page.txt`, `homepage.txt`.

| Authors | FCA |
|---|---|
| “A single disputed term moves the total to between £6.32m and £14.94m, and one rate convention the rules leave open moves £378,910 across 4,428 agreements.” | **[S1]** “So, over the next month, we will discuss with firms more structured ways to resolve claims that get more certain compensation to consumers faster.” |
| “On this book a single disputed term moves the total to between £6.32m and £14.94m, and one rate convention the rules leave open moves £378,910 across 4,428 agreements.” | No Part B source identifies those parameters, alternatives or figures as terms of a proposed programme. |

**What is wrong**

The numerical summaries agree with the displayed study results:

| Scenario | Reported total |
|---|---:|
| Default | £9,566,422.97 |
| Illustrative 55%/26% threshold | £6,317,952.17 |
| Illustrative commission repayment in every qualifying case | £14,940,130.62 |
| Alternative monthly-rate convention | £9,187,512.94 |

The rate-convention difference is exactly £378,910.03. The displayed table reports 4,428 affected agreements.

The problem is what the ranges are said to represent.

The two endpoints arise from **different illustrative switches**, not from opposite settings of one identified disputed term. Each changes one assumption from the baseline. Neither is established in Part B as a proposed programme term.

The rule README is unusually explicit about this:

> “No party's grounds name a new threshold, a new class of cases for the commission repayment remedy, a new APR adjustment or a new interest rate.”

That admission is hard to reconcile with the unqualified commercial shorthand “a single disputed term”.

The alternative rate convention also belongs to the authors' separate schedule readings, not the challenges. The sentence distinguishes it grammatically, which is correct.

**BLOCKED:** Establishing exactly what each challenger sought requires the four statements of grounds. Independent reproduction of the totals requires `sensitivity.json`, `SENSITIVITY.md` and the study inputs or implementation. None is attached.

**Smallest defensible change**

> Changing one illustrative assumption at a time gives modelled totals from £6.32m to £14.94m on the agreements answered. A separate rate convention changes the total by £378,910 across 4,428 agreements.

---

## 8. Medium–high — The public “Said” list upgrades proposed discussions into individual programme discussions with lenders one by one

**File:** `motor-finance-page.txt`, “Where things stand”.

| Authors | FCA |
|---|---|
| “Over the next month it will discuss redress programmes with lenders one by one, and wants each to give consumers at least what the scheme would have, plus interest.” | **[S1]** “So, over the next month, we will discuss with firms more structured ways to resolve claims that get more certain compensation to consumers faster.” |
| | **[S1]** “For example, we can agree lender-specific redress programmes with firms (through so-called voluntary requirements or VREQs), which would also bind Financial Ombudsman decisions.” |
| | **[S1]** “Any structured approach we agree with firms on an individual basis would be transparent and public.” |

**What is wrong**

“Over the next month” is exact. The remainder conflates three different statements:

1. The FCA will discuss structured ways of resolving claims with firms.
2. Lender-specific programmes are one example.
3. Structured approaches ultimately agreed individually would be public.

The FCA does not say that it will hold individual programme negotiations with every lender during the next month, or that discussions will proceed “one by one”.

An individual agreement is not evidence of an individual discussion schedule. Nor does “can agree” mean “will agree”.

The final clause is closer to the source than the headline because it retains consumers and interest, but it still strengthens the conditional formulation.

**Smallest defensible change**

> Over the next month it will discuss more structured ways to resolve claims with firms, including possible lender-specific programmes. It would want consumers to receive at least their scheme compensation, plus interest.

---

## 9. Medium–high — “The stay had not been granted” is stronger than the supplied evidence

**Files:** `motor-finance-page.txt`, `rules/motor_finance_redress/README.md`, `rule.json`.

| Authors | FCA |
|---|---|
| “The stay had not been granted when this page was checked.” | **[S1]** “We have therefore asked the court and those challenging to stay litigation until 16 February 2027.” |
| “When this page was checked, on 15 December 2026, the stay had been asked for and not granted, the suspension below still stood, and CONRED 5 and 6 had not been revoked.” | **[S1]** “Until a stay in the litigation is agreed, firms can continue to send no redress letters as the terms of the suspension order continue to apply.” |
| “On 15 December 2026 the FCA said it will not defend the challenges to the schemes and has asked for the litigation to be stayed until 16 February 2027, after which it expects complaints to be handled without a scheme; when this was checked the stay had not been granted and CONRED 5 and 6 had not been revoked.” | **[S1]** Same passages. |

**What is wrong**

Part B strongly supports the conclusion that the FCA was announcing a **request**, not announcing an agreed stay. The language about what continues “Until a stay ... is agreed” reinforces that interpretation.

It does not independently establish the state of the Tribunal's docket at the time the authors checked their page. A request could have been granted after publication on the same day.

There is also a difference between a stay being agreed between parties and an order being granted by the Tribunal. The authors use the latter, stronger proposition.

This is **not contradicted** by Part B. It is an evidential overreach.

**BLOCKED:** The Upper Tribunal's case record, subsequent directions or order granting or refusing the stay, or a contemporaneous confirmation from the Tribunal.

**Smallest defensible change**

> The FCA announced that it had requested a stay; its statement did not report that one had been granted.

The README's “What may change” item should similarly say:

> Whether the requested stay is granted, and how the litigation ends.

That wording is safe as a statement of what remained unresolved in the supplied announcement.

---

## 10. Medium–high — Non-revocation and the precise continued effect of the rules are not independently established by Part B

**Files:** `motor-finance-page.txt`, `rules/motor_finance_redress/README.md`, `rule.json`.

| Authors | FCA |
|---|---|
| “CONRED 5 and 6 have not been revoked. Most of both is still suspended by the Upper Tribunal.” | **[S2]** “The scheme is currently partially suspended.” |
| “When this page was checked, on 15 December 2026, the stay had been asked for and not granted, the suspension below still stood, and CONRED 5 and 6 had not been revoked.” | **[S1]** “Until a stay in the litigation is agreed, firms can continue to send no redress letters as the terms of the suspension order continue to apply.” |
| “Until CONRED 5 and 6 are revoked or quashed they stay as made, most of them suspended.” | **[S3]** “Lenders should continue to comply with the scheme rules that remain in force.” |
| “Most of the schemes are suspended.” | **[S2]** “Lenders must comply with the scheme rules that remain in force.” |

**What is wrong**

The sources support several propositions:

- A partial suspension exists.
- Some scheme rules remain in force.
- The suspension order continues to matter.
- The decision not to defend is not itself presented as revocation.
- The FCA has not announced in these sources that the whole scheme has been revoked.

They do **not** establish the precise legal status of each instrument, the quantitative statement “most”, or the absence of any intervening amendment or revocation at the authors' check time.

The README's categorical statement about what happens “Until” revocation or quashing is especially vulnerable. The README itself quotes a suspension lasting until further Tribunal order or final determination. Even taking that quoted wording at face value, the suspension could change without revocation or quashing. So could the rules through amendment.

**BLOCKED:** The consolidated FCA Handbook text as at the check time; FCA 2026/19 and FCA 2026/20 and any subsequent amending or revoking instruments; the Tribunal's suspension order, retained-rules appendix and subsequent directions.

**Smallest defensible change**

> The FCA's statement treats the existing suspension order as continuing to apply pending an agreed stay. It does not announce revocation of the scheme.

For “What may change”:

> The rules and the suspension may change through further regulatory action or Tribunal orders.

If the authors have separately checked the instruments and orders, that can support a stronger dated statement. Part B alone does not.

---

## 11. Medium — The machine-readable caution overstates the reach of the suspension

**File:** `rules/motor_finance_redress/rule.json`, `caution`.

| Authors | FCA |
|---|---|
| “It has suspended the rest since 29 June 2026, until further order or the final determination of the challenges, including the presumptions of unfairness and loss and every rule that works out redress: the figures are what the rules as made would give.” | **[S2]** “Until the legal process concludes, lenders do not need to calculate or pay compensation under the scheme.” |
| | **[S4]** “While this Annex is currently suspended, it can provide some guidance on what to include.” |

**Internal contradiction**

The rule README says:

> “It suspends the whole of CONRED 5.3 (whether the relationship was unfair and caused loss) and of CONRED 5.4 (the remedy and the calculation), apart from 5.4.40R and 5.4.41G.”

The preceding sentence in the JSON caution lists retained rules from sections 5.1 and 5.2. The next says the Tribunal suspended “the rest”. On the README's own account, that is not true: provisions in section 5.4 were retained.

The broad practical conclusion that lenders need not presently calculate or pay scheme compensation is supported by [S2]. The exhaustive description of what was suspended is not.

**BLOCKED:** Tribunal suspension direction of 1 July 2026, effective date, retained-rules appendix, subsequent orders, and the precise text of the retained provisions for both schemes.

**Smallest defensible change**

> Other provisions are suspended, including the provisions requiring calculation and payment of scheme redress. The figures are what the rules as made would give under the model's readings.

If the order verifies the README's exceptions, include them in the JSON caution rather than saying “the rest”.

---

## 12. Medium — The reason for the FCA's reversal is omitted where the scheme calculation is being promoted as the benchmark

**Files:** `motor-finance-page.txt`, `homepage.txt`, `rules/motor_finance_redress/README.md`.

| Authors | FCA |
|---|---|
| “The FCA has stopped defending its motor finance scheme. For any programme it agrees with a lender, the scheme's figure is the least it wants paid.” | **[S1]** “We previously disclosed errors in how data used to calculate compensation was categorised. As we continued to prepare our response to the legal challenges, we identified a further data categorisation inconsistency.” |
| “The FCA has stopped defending its scheme. The scheme’s figure is what it wants matched.” | **[S1]** “We do not think it likely that combined they would have a significant impact, if any, on the average compensation individual consumers would have received under the scheme. However, we recognise their impact on the ongoing and heavily contested litigation.” |
| “On 26 November 2026 the FCA said it had found errors in the data behind the 17% adjustment. Their effect, if any, would be "less than 1 percentage point either side of 17%".” | **[S3]** “Our initial work to understand the impact of the errors suggests that, if there is any impact, this would be less than 1 percentage point either side of 17%.” |

**What is wrong**

The public-facing account tells lenders that the scheme's result is the benchmark without explaining that errors in the data underlying the calculation were part of the FCA's explanation for its reversal.

The README mentions both sets of data issues, but drops the provisional nature of the November estimate. More importantly, it does not explain the December assessment of their combined effect. The November percentage-point estimate cannot automatically be applied to the additional inconsistency.

The distinction is material because readers might otherwise infer either that:

- the FCA has reaffirmed every numerical assumption behind the original scheme; or
- the data problems mean that the statutory formula is necessarily invalid or that compensation is materially wrong.

Neither conclusion follows.

The December statement gives a qualified assessment of **average compensation**, not an assurance about each agreement, the 17% multiplier in isolation, or a particular lender's portfolio.

It also explains its materiality language:

> **[S1]** “By significant impact, we mean an impact above a change in average individual compensation greater than tens of pounds.”

**Smallest defensible change**

Add to the account of the decision:

> The FCA identified a further data categorisation inconsistency. It said a significant combined effect on average individual compensation was unlikely, but recognised the implications for the litigation.

In the README replace “Their effect, if any, would be” with:

> Its initial work suggested that their effect, if any, would be

**BLOCKED:** Whether any actual scheme multiplier or table was subsequently amended requires the relevant instrument. Part B reports no such amendment.

---

## 13. Medium — The account of voluntary settlement offers strips away the FCA's conditions and omits its specific pause request

**File:** `rules/motor_finance_redress/README.md`.

| Authors | FCA |
|---|---|
| “A lender may still make a voluntary full and final settlement offer, and the FCA expects each to be "no less than the maximum redress that would be available under the scheme" for that consumer (its page on settlement offers, 3 November 2026).” | **[S4]** “Some firms may choose to make voluntary settlement offers to consumers during this period.” |
| | **[S4]** “Here we set out our minimum expectations for communications accompanying such offers that are determined in line with the scheme.” |
| | **[S4]** “This is on the basis that the lender can demonstrate that the offer reflects no less than the maximum redress that would be available under the scheme (ie the amount calculated for the individual consumer under the scheme methodology, including relevant adjustments and caps).” |
| | **[S3]** “Barclays has been offering full and final settlement offers to their customers. We have asked that they pause making these offers while we work through the data issues identified and implications they might have, if any.” |

**What is wrong**

The quotation is genuine. The surrounding proposition is too broad.

[S4] describes scheme-aligned offers, associated communications, and the basis on which an accepted settlement would ordinarily result in the complaint being treated as withdrawn.

The authors generalise that into a statement about every voluntary offer. They also omit a specific FCA request to a named lender to pause its offers. The supplied sources do not establish whether that request had subsequently been lifted.

The README is right to mention that the FCA will discuss the appropriate basis for future offers:

> **[S1]** “We will also discuss with firms that wish to make settlement offers the most appropriate basis for doing so.”

But that does not establish that any previous pause request has expired.

There is a further distinction relevant to the headline: the November settlement page expressly defines “maximum redress” by individual scheme methodology and caps. The December statement about possible structured approaches uses a different formulation. The two should not be treated as interchangeable regulatory requirements.

**Smallest defensible change**

> For voluntary offers determined in line with the scheme, the FCA's November guidance expects firms to demonstrate that the offer covers at least the individual consumer's maximum scheme redress, including adjustments and caps. The FCA also reported asking Barclays to pause offers and said on 15 December that it would discuss the appropriate basis for offers with firms.

**BLOCKED:** Whether the Barclays request remained operative at the authors' precise check time.

---

## 14. Medium — The ordinary complaint-handling description omits consumer rights and the distinctive legal effect of an agreed approach

**Files:** `motor-finance-page.txt`; `rules/motor_finance_redress/README.md`.

| Authors | FCA |
|---|---|
| “After that, it expects lenders to answer complaints under the ordinary complaint-handling rules, without a scheme.” | **[S1]** “Under normal complaint-handling rules, consumers have the right to a response from their lender within 8 weeks and a free review by the Financial Ombudsman Service if they are not happy with how their lender has dealt with their complaint.” |
| “No programme is described here. The FCA says any it agrees with a lender will be made public.” | **[S1]** “For example, we can agree lender-specific redress programmes with firms (through so-called voluntary requirements or VREQs), which would also bind Financial Ombudsman decisions.” |
| “The rule works CONRED 5 and 6 as made. It does not work out what the Financial Ombudsman Service would decide on a complaint, or any programme a lender agrees with the FCA.” | **[S1]** “The Financial Ombudsman considers what is fair and reasonable, taking account of law and regulation. That would include recent case law from the Supreme Court (Johnson) and High Court (Clydesdale).” |

**What is wrong**

The final authors' sentence is correct and important. The omitted context nevertheless changes what a lender or consumer might understand by the two routes.

The possible programmes are not merely voluntary alternative spreadsheets. The FCA identifies VREQs as one possible mechanism and expressly says that those programmes would also bind Financial Ombudsman decisions.

Conversely, ordinary complaint handling is not the original scheme administered individually. It includes a response deadline and a free Ombudsman review applying a fair-and-reasonable assessment.

These distinctions matter precisely because the page offers the original scheme calculation as the common reference point for lender decisions.

**Smallest defensible change**

> Under the ordinary route, the FCA describes an eight-week response deadline and free Ombudsman review. It also identifies lender-specific VREQ programmes, which would bind Ombudsman decisions, as one possible alternative.

The eight-week statement must remain attached to the ordinary route once applicable. It should not be presented as an unconditional deadline already running on 15 December.

---

## 15. Medium — The move to complaints handling is presented without the FCA's continuing expectation concerning non-complainants

**Files:** `motor-finance-page.txt`; `rules/motor_finance_redress/README.md`.

| Authors | FCA |
|---|---|
| “After that, it expects lenders to answer complaints under the ordinary complaint-handling rules, without a scheme.” | **[S1]** “We will still expect all firms to contact consumers who may be due compensation but have not yet complained.” |
| “Once the litigation ends it expects lenders to answer complaints under the ordinary complaint-handling rules, without a scheme, unless a lender has agreed its own approach with the FCA.” | **[S1]** “We expect this would be part of any requirements we agree with lenders on an individual, voluntary basis.” |
| | **[S1]** “We will also consider making general rules to this effect, if necessary.” |

**What is wrong**

The authors' focus on responding to complaints creates a foreseeable misunderstanding that, without a scheme, lenders need only deal with complaints already made.

That is not the FCA's stated expectation. It specifically expects all firms to contact potentially eligible non-complainants and anticipates this being included in individually agreed requirements.

This is particularly relevant to a page promoting whole-book valuation. The scope of potential outreach affects which consumers a lender should consider. It cannot be inferred solely from the population of submitted complaints.

There is an important qualification in the opposite direction: the December statement does not itself establish that a new generally binding outreach rule has already been made.

**Smallest defensible change**

> The FCA also says it still expects all firms to contact consumers who may be due compensation but have not complained; it may consider general rules if necessary.

---

## 16. Medium — The public coverage claim overstates which missing facts and exclusions produce a refusal

**File:** `motor-finance-page.txt`, coverage notes.

| Authors | FCA |
|---|---|
| “Where the rule cannot answer, it says so and why. It does not guess.” | **[S4]** “This is on the basis that the lender can demonstrate that the offer reflects no less than the maximum redress that would be available under the scheme (ie the amount calculated for the individual consumer under the scheme methodology, including relevant adjustments and caps).” |
| “The fallback figures for missing data, set-off against arrears and more than one agreement for one vehicle” | No Part B source establishes the behaviour of the authors' calculator. |

**Internal evidence**

The README expressly says of multiple agreements:

> “Given one at a time, each is judged on its own figures.”

It also says:

> “Where the lender holds the payments and they are not given, the figure is not the scheme's.”

And `rule.json` describes options and input defaults that permit a result without all relevant real-world determinations being affirmatively supplied.

**What is wrong**

The calculator does not necessarily recognise that an input represents one part of a multi-agreement case, that a set-off is relevant, or that the user has omitted records held by the lender.

The public description groups those omissions with circumstances expressly refused. It therefore implies a stronger protection against inappropriate results than the rule documentation describes.

This matters to the FCA claim because a calculator that can return a number without detecting that the number is not the individual consumer's full scheme calculation cannot be treated as automatically establishing the FCA's benchmark.

This is a documentation finding. I have not reviewed or tested runtime behaviour.

**Smallest defensible change**

> The rule refuses some unsupported cases. Other exclusions and missing records must be identified by the caller; the rule may still return a figure without accounting for them.

---

## 17. Lower — The decision not to defend is sometimes reported as a completed procedural act

**Files:** `motor-finance-page.txt`, `homepage.txt`.

| Authors | FCA |
|---|---|
| “The FCA has stopped defending its motor finance scheme.” | **[S1]** “We have decided it is no longer in the public interest to continue to defend the legal challenges to the motor finance compensation scheme.” |
| “The FCA has stopped defending its scheme.” | **[S2]** “15 December 2026 update: We’ve decided not to defend the legal challenges to our motor finance compensation scheme.” |

**What is wrong**

The FCA announced a decision. The headline describes an accomplished state.

This is a defensible journalistic shorthand, not a clear substantive falsehood in isolation. It becomes less defensible where the same page is trying to distinguish requested, granted and completed procedural events.

Part B does not establish a formal withdrawal, disposal of proceedings, consent order, concession on the merits, or completed transition to an alternative regime.

The authors' other formulations — “said it would not defend” and “will not defend” — are better supported.

**Smallest defensible change**

> The FCA has decided not to defend the legal challenges to its motor finance scheme.

---

## 18. Lower — The sources list asserts notices on documents not supplied in Part B

**File:** `rules/motor_finance_redress/README.md`, “Sources”.

| Authors | FCA |
|---|---|
| “Since that statement, PS26/3, the further information for firms, the page on settlement offers and the two earlier statements each carry a notice pointing to it.” | **[S2]** “15 December 2026 update: We’ve decided not to defend the legal challenges to our motor finance compensation scheme. Read the latest news.” |
| | **[S3]** “15 December 2026 update: We’ve decided not to defend the legal challenges to our motor finance compensation scheme. Read the latest news.” |
| | **[S4]** “15 December 2026: We’ve decided not to defend the legal challenges to our motor finance compensation scheme. Read more in our statement, including what your firm needs to do next.” |

**What is wrong**

Three of the five notice claims are supported. Two cannot be checked.

**BLOCKED:** The supplied copies of PS26/3 and the FCA's further information for firms, including any cover notices or publication landing pages.

The claim is not contradicted. Nor is it established merely because the documents are listed in `rule.json`.

**Smallest defensible change on the supplied evidence**

> The settlement offers page and the two earlier FCA statements carry notices pointing to the 15 December statement.

---

## 19. Lower — The November and October date descriptions are accurate, but part of the hearing chronology and the named parties require additional sources

**Files:** `rules/motor_finance_redress/README.md`, hearing section and sources; `rule.json`.

| Authors | FCA |
|---|---|
| “Four challenges to the schemes were listed in the Upper Tribunal for "12 days commencing 16 February 2027" (the Tribunal's directions of 26 October 2026), that is, "between 16 February and 3 March 2027" (FCA statement, 26 October 2026).” | **[S2]** “26 October 2026 update: The dates of the hearing have been extended by the Tribunal from 16 to 26 February 2027 to 16 February to 3 March 2027.” |
| “Three lenders (Volkswagen Financial Services, CA Auto Finance and Mercedes-Benz Financial Services) say the schemes go too far.” | **[S2]** “The scheme was challenged by 3 lenders - Volkswagen Financial Services, Mercedes Benz Financial Services, and Crédit Agricole Auto Finance - and by Consumer Voice, represented by Courmacs Legal.” |
| “Consumer Voice says they pay too little, by "at least £4.6 billion".” | No Part B passage gives the amount or sets out Consumer Voice's grounds. |

**What is wrong**

No hearing-date or challenge-count error is established.

However:

- [S2] was first published on **13 October**, not 26 October. The latter is the update containing the extended dates. The README's source list correctly records both. Its opening reference to an “FCA statement, 26 October 2026” is imprecise but readily explained.
- [S2] calls the lender Crédit Agricole Auto Finance. The authors use CA Auto Finance. That is plausibly an abbreviated or legal-entity name; Part B does not establish the correspondence formally.
- The Tribunal's exact quotation and Consumer Voice's £4.6 billion cannot be checked against Part B.

**BLOCKED:** Tribunal directions of 26 October 2026; the four statements of grounds and their case titles, particularly CA Auto Finance and Consumer Voice.

**Smallest defensible change**

Use:

> FCA statement of 13 October 2026, updated 26 October 2026.

For identification on the evidence supplied:

> Crédit Agricole Auto Finance

Retain the other claims only against their separately verified primary documents.

# Specific checks on the “Said” list

The five entries do not have the same evidential status.

| Item | Exact author wording | Supporting FCA wording | Verdict |
|---|---|---|---|
| 1 | “It will not defend the four legal challenges to the scheme.” | **[S1]** “We have decided it is no longer in the public interest to continue to defend the legal challenges to the motor finance compensation scheme.” **[S3]** “Following the legal challenges, parts of the scheme have been suspended on terms agreed by us with the 4 challengers.” | **Supported.** Four challengers are identified; [S2] names the three lenders and Consumer Voice. Exact procedural enumeration of applications depends on the court record, but there is no evident miscount. |
| 2 | “It has asked for the litigation to be stayed until 16 February 2027, the day the hearing would have begun.” | **[S1]** “We have therefore asked the court and those challenging to stay litigation until 16 February 2027. This is when the court hearing would have begun and would allow an orderly transition to complaints handling without a scheme.” | **Supported exactly.** The request and date are correct. |
| 3 | “After that, it expects lenders to answer complaints under the ordinary complaint-handling rules, without a scheme.” | **[S1]** “Once litigation ends, and in line with scenario planning we have asked lenders to undertake, firms will need to respond to complaints under our normal complaint-handling rules and deadlines, unless they have agreed an alternative approach individually with us.” | **Materially wrong.** Wrong trigger and missing exception. Finding 4. |
| 4 | “Over the next month it will discuss redress programmes with lenders one by one, and wants each to give consumers at least what the scheme would have, plus interest.” | **[S1]** “So, over the next month, we will discuss with firms more structured ways to resolve claims that get more certain compensation to consumers faster.” | **Partly supported.** Correct duration and broad objective. Unsupported one-by-one process, narrowed description of discussions and strengthened conditionality. Findings 2 and 8. |
| 5 | “It is very unlikely to make a new scheme.” | **[S1]** “We are very unlikely to conclude that it is in the public interest to do so.” | **Fair paraphrase.** Strictly, the FCA describes its likely public-interest assessment. The authors preserve the uncertainty and do not turn it into an impossibility. |

# Specific checks on the “Not yet” list

| Authors' claim | What Part B supports | Verdict |
|---|---|---|
| “The stay had not been granted when this page was checked.” | [S1] reports a request and uses conditional language about a stay being agreed. | **Strongly suggested at publication; BLOCKED as a categorical check-time assertion.** |
| “CONRED 5 and 6 have not been revoked.” | [S1]–[S3] contemplate a continuing suspension and surviving duties. No attached statement announces revocation. | **Consistent with Part B; BLOCKED as a comprehensive legal-status check.** |
| “Most of both is still suspended by the Upper Tribunal.” | [S2] expressly says the scheme is partially suspended. [S1] says the suspension order continues to apply pending an agreed stay. | **Partial suspension supported. “Most”, the precise extent and the operative text are BLOCKED.** |
| “No programme is described here.” | Part A describes no agreed lender's programme. [S1] gives an illustrative structure, not a completed lender agreement. | **Supported if “here” means the authors' page.** It must not be read as saying the FCA describes no possible programme structure. |
| “The FCA says any it agrees with a lender will be made public.” | **[S1]** “Any structured approach we agree with firms on an individual basis would be transparent and public.” | **Supported in substance.** The source explicitly says “Any” here. |

**None of the core “Not yet” status claims is directly contradicted by Part B.** The problem is that the authors present inferences from an announcement as if they had established the complete legal and procedural position at a particular time.

# Other statements checked and cleared

These passages survived the audit, subject to the evidential limits already identified.

| File and authors' wording | FCA evidence | Conclusion |
|---|---|---|
| README: “The FCA has said it will not defend the challenges.” | **[S1]** “We have decided it is no longer in the public interest to continue to defend the legal challenges to the motor finance compensation scheme.” | Accurate. |
| README: “Once the litigation ends it expects lenders to answer complaints under the ordinary complaint-handling rules, without a scheme, unless a lender has agreed its own approach with the FCA.” | **[S1]** “Once litigation ends, and in line with scenario planning we have asked lenders to undertake, firms will need to respond to complaints under our normal complaint-handling rules and deadlines, unless they have agreed an alternative approach individually with us.” | Accurate in substance. “Will need” is stronger than “expects”, but the essential trigger and exception are preserved. |
| README: “It says it is very unlikely to make a new scheme, and that under an agreed approach it would want consumers to get "at least the compensation they would have had under the scheme we designed, plus interest".” | **[S1]** “We are very unlikely to conclude that it is in the public interest to do so.” And the quoted compensation passage. | Accurate. This is the best formulation in Part A. |
| README: “So the hearing may never take place, and the Tribunal may never decide the points below.” | **[S1]** “This is when the court hearing would have begun and would allow an orderly transition to complaints handling without a scheme.” | Reasonable inference, properly marked as a possibility. Not an announcement of cancellation. |
| README: “No lender has to pay under those now.” | **[S2]** “Until the legal process concludes, lenders do not need to calculate or pay compensation under the scheme.” | Supported as a statement about scheme compensation, not other liabilities. |
| README: “On 15 December 2026 it said it would "discuss with firms that wish to make settlement offers the most appropriate basis for doing so", so that expectation may change.” | **[S1]** “We will also discuss with firms that wish to make settlement offers the most appropriate basis for doing so.” | Accurate quotation and explicitly conditional inference. |
| README: “What the FCA says next: it promises "a further update by the end of January 2027".” | **[S1]** “We will provide a further update by the end of January 2027.” | Accurate. |
| README: “On 15 December 2026 it said it had "identified a further data categorisation inconsistency".” | **[S1]** “As we continued to prepare our response to the legal challenges, we identified a further data categorisation inconsistency.” | Accurate. |
| `rule.json`, `question`: “which were listed for hearing from 16 February to 3 March 2027 and which the FCA said on 15 December 2026 it would not defend.” | [S2] extended hearing dates and dated update; [S1] decision. | Accurate historical formulation. |
| `rule.json`, `readings.description`: “The switches for the four challenges brought in the Upper Tribunal (listed for hearing from 16 February to 3 March 2027; on 15 December 2026 the FCA said it would not defend them).” | [S1], [S2], [S3]. | Accurate as to the FCA position, date and broad chronology. |
| Study README: “On 15 December 2026 the FCA said it would no longer defend the challenges, so the Tribunal may never decide any of the seven (see the rule's page).” | [S1] decision and requested stay. | Accurate, qualified inference. The seven are the authors' modelled points, not seven challenges. |

The older hearing page still contains:

> **[S2]** “Our scheme is the quickest, fairest and most efficient way to compensate consumers and we will defend it robustly.”

That does **not** undermine the authors' account of the reversal. The prominently dated 15 December update and [S1] supersede the older position on defending the litigation. Equally, unchanged historical references to a future hearing do not prove that the hearing had actually been cancelled.

# Internal consistency across the five files

| Issue | Rule README | `rule.json` | Study README | Motor finance page | Homepage |
|---|---|---|---|---|---|
| FCA decision date | 15 Dec 2026 | 15 Dec 2026 | 15 Dec 2026 | 15 Dec 2026 | 15 Dec 2026 |
| Number of challenges | Four | Four | Seven switches, not seven challenges | Four | No conflicting count in the card |
| Extended hearing dates | 16 Feb–3 Mar 2027 | 16 Feb–3 Mar 2027 | Not specified | 16 Feb–3 Mar 2027 | Not specified |
| Requested stay date | 16 Feb 2027 | 16 Feb 2027 | Not specified | 16 Feb 2027 | Not specified |
| Hearing may not happen | Qualified possibility | Historical listing | Qualified possibility | Qualified possibility | Not addressed |
| Ordinary complaints trigger | End of litigation | Implies after requested stay date | Not addressed | Implies after requested stay date | Not addressed |
| Individually agreed exception | Explicit | Omitted from timing sentence | Not addressed | Omitted from timing sentence | Not addressed |
| Compensation objective | Accurate quotation, then overclaim | Does not assert programme minimum | Not asserted | Consumer objective converted to portfolio floor | Interest omitted; programme benchmark overstated |
| Suspension scope | Express retained exceptions | Says “the rest” suspended | Not addressed | Broad summary | Not addressed in the card |
| Synthetic book | Not the study | Not the study | Describes synthetic model outputs | Discloses 500 refusals below headline | Presents £9.57m as payment on 10,000 |

**No material disagreement about the FCA decision date, the number of identified challengers, the extended hearing dates or the requested stay date.**

The material inconsistencies are about legal consequences, not chronology:

1. End of litigation versus expiry of the requested stay.
2. Conditional consumer compensation objective versus aggregate programme minimum.
3. Explicit exceptions to the suspension versus “the rest”.
4. A study with refused agreements versus a headline claiming a whole-book payment.

One further timing point: the motor finance page dates the synthetic figures to **11 December 2026**, four days before the FCA announcement. That is not a numerical contradiction. It does mean that the study cannot itself be evidence that the authors modelled a programme architecture announced on 15 December. It was a pre-existing sensitivity study subsequently placed in that context.

# Matters that remain blocked

These claims cannot be fully audited from the four supplied FCA pages.

| Claim | Primary material required |
|---|---|
| Exact status of the stay at the authors' check time | Tribunal docket, subsequent orders or contemporaneous procedural confirmation |
| Whether both instruments remained unrevoked and unamended | Dated FCA Handbook consolidation, FCA 2026/19, FCA 2026/20, subsequent instruments |
| Exact effective date, duration and scope of the suspension | Tribunal's suspension direction of 1 July 2026, retained-rules appendix and subsequent directions |
| “12 days commencing 16 February 2027” | Tribunal directions of 26 October 2026 |
| Exact challenger identities, grounds, amounts sought and attribution of individual switches | All four statements of grounds, and where relevant the FCA's grounds of response |
| Tribunal remedial powers and the assertion that replacement rules are for the FCA | Applicable text of FSMA section 404D and relevant Tribunal procedural material |
| Whether PS26/3 and further information carry 15 December notices | Those documents or their dated publication pages |
| Whether the calculation conventions genuinely remain open under CONRED | Instruments, policy statement, technical annex and relevant guidance |
| Independent verification of the synthetic totals and affected populations | Generated sensitivity report, underlying study data and run artefacts |
| Whether the Barclays pause request was subsequently lifted | Subsequent FCA communication or other authoritative confirmation |

None of these evidential gaps justifies rejecting the entire account of 15 December. They do prevent the stronger claims of complete legal-status verification and exact programme pricing.

# Leads (unverified, from memory)

I have no independently reliable, memory-based information about later FCA announcements, Tribunal orders, amendments, revocations or lender-specific agreements that I can responsibly add to this supplied record.

In particular, I would not assert from memory that the requested stay was granted, that the February hearing was vacated, that the schemes were subsequently revoked, or that the FCA adopted a particular cap-based programme.

There are two **bundle-derived leads**, distinct from memory-based claims:

- [S1] links to a **motor finance redress analyst briefing and briefing transcript dated 15 December 2026**. Those materials may clarify the intended compensation comparator, interest treatment and relationship between the original calculation and the illustrative caps. Their contents are not attached.
- [S1] promises a further update by the end of January 2027. Any subsequent update would need to be checked separately before extending this dated audit beyond 15 December.

# The five hardest points checked

1. **Does the FCA actually endorse scheme compensation as a benchmark?**  
   Yes. The words are explicit. Rejecting the benchmark altogether would be as wrong as the authors' overclaim. What the FCA does not establish is that this implementation's interest-inclusive aggregate is the minimum payable by a lender's programme.

2. **Does “at least” refer to the caps, and does “plus interest” require additional interest on the calculator's output?**  
   “At least” attaches to the compensation consumers would have received under the scheme. The caps are introduced as an example of how that objective might be achieved. Interest is expressly mentioned, but the relationship between that interest and the calculator's existing compensatory-interest component is unresolved. Neither omission nor automatic double-counting is justified.

3. **Did the authors invent the concept of lender-specific programmes or universal publicity?**  
   No. The FCA expressly mentions lender-specific redress programmes, VREQs and the public nature of any individually agreed structured approach. What is invented is the certainty of one-by-one programme negotiations and the necessity of settling most of the authors' seven switches.

4. **Can the statement establish that the stay was ungranted and the schemes unrevoked?**  
   It establishes that a stay was requested and treats the suspension order and surviving duties as continuing. It strongly suggests that no stay had yet been agreed when the announcement was written. It does not establish the complete procedural and legislative position at the authors' later check time. The categorical claims are blocked, not disproved.

5. **Do the dates, challenge counts and sensitivity figures genuinely conflict?**  
   The main dates and identified challenger count agree. The displayed study arithmetic also agrees with the rounded figures. The substantive errors are in their interpretation: the expiry of a requested stay is not the end of litigation, the synthetic total excludes 500 unanswered agreements, and the sensitivity endpoints are illustrative modelling choices rather than established terms of a post-scheme redress programme.
