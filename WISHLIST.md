# Rules worth doing next

A list of UK rules that would be worth writing down and proving, grouped into tracks. Each
track is a large system broken into pieces small enough for one person to finish, and each
piece becomes one folder under [`rules/`](rules/).

**How to use it.** Pick a piece, open an issue saying you are taking it, and put its name and
its link into [STARTER_PROMPT.md](STARTER_PROMPT.md).
[CONTRIBUTING.md](CONTRIBUTING.md) has the steps. Do not see your area?
[Suggest a rule](https://github.com/James-AdaptIntel/uk-proved-rules/issues/new?template=suggest-a-rule.md).

**How it is ordered.** Tracks come roughly in order of how many people, or how much money,
the rules in them touch, on the figures given. That is a judgement and you are welcome to
argue with it.

**What the figures mean.** Each figure shows the size of the system a rule governs. None is
a forecast of savings. A proved rule catches a rule being worked out wrongly; it does not
supply missing facts or settle a question of judgement. Every figure was read on the page
linked, on 8 December 2026.

**What is deliberately missing.** No rates, thresholds or amounts appear below. They change,
often every April, and whoever builds a rule must read them from the source on the day.

**Already has a calculator?** Some of these do. That is not a reason to skip them: a proved
rule is a part other software can call, with its readings listed, and something an existing
calculator can be tested against (see
[Not another calculator](README.md#not-another-calculator)). Where we looked and found no
official one, we say where we looked. We have not tested anyone else's calculator and say
nothing here about how good any of them is.

**Size** is our guess at the work: small is one provision with a handful of facts, large is
a set of regulations.

| Track | Proved | Wanted |
|---|---|---|
| [Benefits](#benefits) | 1 | 2 |
| [Tax on buying a home](#tax-on-buying-a-home) | 0 | 1 |
| [Planning](#planning) | 0 | 2 |
| [Education](#education) | 0 | 2 |
| [Pay and work](#pay-and-work) | 0 | 4 |
| [Buying for the public](#buying-for-the-public) | 0 | 1 |
| [Travel and trade](#travel-and-trade) | 0 | 3 |
| [Copyright](#copyright) | 1 | 0 |

More tracks are being checked against their sources and will be added: renting, councils,
and money and consumer rights.

---

## Benefits

**Proved:** [the Carer's Allowance weekly earnings limit](rules/carers_allowance_earnings/).

### Universal Credit: the monthly award

- **Where it is written:** [Universal Credit Regulations 2013](https://www.legislation.gov.uk/uksi/2013/376/contents).
- **What it would settle:** how a month's award follows from the elements a household
  qualifies for, its earnings in the assessment period and its capital.
- **Scale:** 24 in every 100 Universal Credit claims were overpaid or underpaid in the year
  to March 2026, on spending of £79.2 billion
  ([DWP, fraud and error estimates](https://www.gov.uk/government/statistics/fraud-and-error-in-the-benefit-system-financial-year-ending-fye-2026-estimates/fraud-and-error-in-the-benefit-system-financial-year-ending-fye-2026-estimates)).
  That figure covers every cause, including fraud and mistakes by claimants, not only rules
  worked out wrongly.
- **Already out there:** GOV.UK has no calculator of its own and
  [points to independent ones](https://www.gov.uk/benefits-calculators) (Turn2us, Policy in
  Practice, entitledto).
- **Start with:** assessment periods and the deduction of earnings (regulations 20 to 22),
  the standard allowance and one or two elements (regulations 23 to 36), and income from
  capital (regulation 72). Leave the benefit cap, self-employment and transitional
  protection for later pieces.
- **Watch:** the Universal Credit Act 2025 changed the health element for assessment
  periods from 6 April 2026.
- **Size:** large. Best taken as several pieces.

### Pension Credit: the guarantee credit

- **Where it is written:** [State Pension Credit Act 2002](https://www.legislation.gov.uk/ukpga/2002/16/contents)
  and the [State Pension Credit Regulations 2002](https://www.legislation.gov.uk/uksi/2002/1792/contents).
- **What it would settle:** whether a pensioner household's income and capital fall short of
  the guaranteed amount, and by how much.
- **Scale:** 62% of the pensioner families entitled to Pension Credit claimed it in the
  year to March 2025
  ([DWP, take-up estimates](https://www.gov.uk/government/statistics/income-related-benefits-estimates-of-take-up-financial-year-ending-2025/income-related-benefits-estimates-of-take-up-financial-year-ending-2025)),
  and 37 in every 100 claims were overpaid or underpaid in the year to March 2026 (the same
  DWP fraud and error estimates as above, all causes).
- **Already out there:** GOV.UK's own page says
  ["The Pension Credit calculator is no longer available"](https://www.gov.uk/pension-credit-calculator)
  and points to the application service and to independent calculators.
- **Start with:** the amount of the guarantee credit (regulation 6), weekly income
  (regulation 17) and capital (regulation 19), for a single person and a couple. Leave
  housing costs and the additional amounts in Schedule I for a second piece.
- **Size:** medium.

## Tax on buying a home

### Stamp Duty Land Tax on a residential purchase

- **Where it is written:** Finance Act 2003, Part 4:
  [section 55](https://www.legislation.gov.uk/ukpga/2003/14/section/55) (the rates),
  [Schedule 4ZA](https://www.legislation.gov.uk/ukpga/2003/14/schedule/4ZA) (higher rates
  for additional dwellings),
  [Schedule 6ZA](https://www.legislation.gov.uk/ukpga/2003/14/schedule/6ZA) (first-time
  buyers) and [Schedule 9A](https://www.legislation.gov.uk/ukpga/2003/14/schedule/9A)
  (buyers not resident in the UK). England and Northern Ireland; Scotland and Wales have
  their own taxes.
- **What it would settle:** the tax due on a purchase, including which of the reliefs and
  surcharges apply together.
- **Scale:** £13,885 million collected on 1,049,600 residential transactions in 2024 to
  2025; 211,700 of them paid the higher rate for additional dwellings and 155,400 had
  first-time buyers' relief
  ([HMRC, annual stamp tax statistics](https://www.gov.uk/government/statistics/uk-stamp-tax-statistics/uk-stamp-tax-statistics-2023-to-2024-commentary)).
- **Already out there:** [HMRC's calculator](https://www.tax.service.gov.uk/calculate-stamp-duty-land-tax/),
  which says it "will work out the SDLT payable for most transactions" and sends anyone
  unsure, or who may qualify for a relief, to the guidance.
- **Start with:** a freehold purchase by individuals: the standard rates, first-time
  buyers' relief, and the higher rates including replacing a main residence. Leave leases,
  linked transactions, mixed use and companies for later pieces.
- **Watch:** the thresholds changed on 1 April 2025 and the higher-rate surcharge on
  31 October 2024.
- **Size:** medium.

## Planning

### A single-storey rear extension without planning permission

- **Where it is written:** General Permitted Development Order 2015, Schedule 2, Part 1,
  [Class A](https://www.legislation.gov.uk/uksi/2015/596/schedule/2/part/1/crossheading/class-a-enlargement-improvement-or-other-alteration-of-a-dwellinghouse).
  England.
- **What it would settle:** whether a given extension is within the limits, and so needs no
  application, with the paragraph that decides it.
- **Scale:** 145,600 decisions on householder applications in England in the year to June
  2026, half of all planning decisions
  ([MHCLG, planning applications statistics](https://www.gov.uk/government/statistics/planning-applications-in-england-april-to-june-2026/planning-applications-in-england-april-to-june-2026-statistical-release)).
  Work within the limits needs no application, so this counts the cases next door to the
  rule, not the extensions it covers.
- **Already out there:** the Planning Portal's
  [interactive guidance](https://www.planningportal.co.uk/permission/interactive-guidance),
  which describes itself as a way "to explore planning permission requirements".
- **Start with:** the limits in paragraph A.1 and the extra restrictions on protected land
  in A.2, taking as given facts whether the house has lost its rights through a planning
  condition or a local direction. Leave the larger-extension procedure in A.4 for a second
  piece.
- **Size:** medium. Mostly lengths, heights and yes-or-no facts, and it suits a drawing.

### Community Infrastructure Levy: keeping the self-build exemption

- **Where it is written:** Community Infrastructure Levy Regulations 2010, regulations
  [54A](https://www.legislation.gov.uk/uksi/2010/948/regulation/54A) to
  [54D](https://www.legislation.gov.uk/uksi/2010/948/regulation/54D) and
  [67](https://www.legislation.gov.uk/uksi/2010/948/regulation/67).
- **What it would settle:** whether, given the dates on which each form was sent and work
  began, a self-builder still has the exemption.
- **Scale:** no national figure found. The ministry wrote to councils on 25 June 2026 that
  it is "aware of some historic cases where householders have failed to obtain an exemption
  due to procedural errors", which in some cases "resulted in the imposition of significant
  CIL charges"
  ([letter](https://assets.publishing.service.gov.uk/media/6a3ceb0333bc5beefd3c49ab/260625_MHCLG_letter_-_Community_Infrastructure_Levy___Household_Developer_Exemptions.pdf)).
- **Already out there:** none found as a tool on GOV.UK or the Planning Portal, which has
  [guidance and the forms](https://www.planningportal.co.uk/planning/policy-and-legislation/CIL).
- **Start with:** the order of the steps and their deadlines: the claim, the commencement
  notice, the evidence after completion, and the events that withdraw the exemption.
- **Watch:** the same letter says the government proposes to consult on changes for
  householders and self-builders. Check before you start.
- **Size:** medium. A sequence of steps and dates, not sums.

## Education

### The 20-week timetable for an education, health and care plan

- **Where it is written:** Special Educational Needs and Disability Regulations 2014,
  regulations [4](https://www.legislation.gov.uk/uksi/2014/1530/regulation/4),
  [5](https://www.legislation.gov.uk/uksi/2014/1530/regulation/5),
  [10](https://www.legislation.gov.uk/uksi/2014/1530/regulation/10) and
  [13](https://www.legislation.gov.uk/uksi/2014/1530/regulation/13). England.
- **What it would settle:** given the date of a request, the date each step is due by, and
  whether one of the listed exceptions applies.
- **Scale:** 46.1% of new plans were issued within 20 weeks in 2025, and there were
  718,838 plans in January 2026
  ([Department for Education](https://explore-education-statistics.service.gov.uk/find-statistics/education-health-and-care-plans)).
- **Already out there:** none found on GOV.UK, whose
  [guide](https://www.gov.uk/children-with-special-educational-needs/extra-SEN-help) states
  the 20 weeks in a sentence.
- **Start with:** the deadlines counted in weeks from the request, and the four exceptions
  in regulation 10(4).
- **Watch:** the government has said it intends to legislate to change this system. No
  change to these regulations was found.
- **Size:** small. A good first rule.

### Student loan repayments

- **Where it is written:** [Education (Student Loans) (Repayment) Regulations 2009](https://www.legislation.gov.uk/uksi/2009/470/contents).
- **What it would settle:** the deduction due from a given pay packet, by loan plan.
- **Scale:** £5.3 billion repaid by higher education borrowers in England in 2025 to 2026
  ([Student Loans Company](https://www.gov.uk/government/statistics/student-loans-in-england-2025-to-2026/student-loans-in-england-financial-year-2025-26)).
- **Already out there:** GOV.UK gives
  [worked examples](https://www.gov.uk/repaying-your-student-loan/what-you-pay), not a form
  to fill in.
- **Start with:** deductions by an employer (regulations 41 to 50) for one plan, then add
  the others.
- **Watch:** amending regulations (S.I. 2026/1175) come into force on 6 April 2027.
- **Size:** small to medium.

## Pay and work

### National Minimum Wage: was the minimum paid in this pay period?

- **Where it is written:** [National Minimum Wage Regulations 2015](https://www.legislation.gov.uk/uksi/2015/621/contents).
- **What it would settle:** whether pay for a pay reference period meets the minimum once
  the payments that do not count and the deductions that reduce pay are taken into account.
- **Scale:** in 2024 to 2025 HMRC identified about £5.8 million owed to 25,200 workers and
  issued about 750 penalties
  ([Department for Business and Trade](https://assets.publishing.service.gov.uk/media/690b1479c22e4ed8b05184a6/national-minimum-wage-enforcement-and-compliance-report-2024-2025.pdf)).
  That counts the cases HMRC found, not all underpayment.
- **Already out there:** GOV.UK calculators for
  [employers](https://www.gov.uk/minimum-wage-calculator-employers) and
  [workers](https://www.gov.uk/am-i-getting-minimum-wage).
- **Start with:** time work (regulations 30 to 35), the pay reference period (regulation 6),
  the calculation (regulation 7) and deductions (regulations 11 to 16). Leave salaried,
  output and unmeasured work for later pieces.
- **Watch:** the rates change each April.
- **Size:** medium to large.

### Statutory Sick Pay

- **Where it is written:** [Social Security Contributions and Benefits Act 1992, Part XI](https://www.legislation.gov.uk/ukpga/1992/4/part/XI)
  and the [Statutory Sick Pay (General) Regulations 1982](https://www.legislation.gov.uk/uksi/1982/894/contents).
- **What it would settle:** for a run of sick days, which days are paid and how much is due,
  including where one period of sickness links to another.
- **Already out there:** [GOV.UK's calculator](https://www.gov.uk/calculate-statutory-sick-pay),
  which says that with more than one linked period "you'll need to work out the SSP
  manually".
- **Start with:** qualifying days, the period of entitlement and linked periods.
- **Watch:** the Employment Rights Act 2025 changed entitlement from 6 April 2026, with
  [rules for absences that span that date](https://www.gov.uk/guidance/sickness-absences-that-start-before-and-end-on-or-after-6-april-2026).
  Work from the current text.
- **Size:** medium.

### Holiday for irregular hours and part-year workers

- **Where it is written:** Working Time Regulations 1998, regulations
  [15B](https://www.legislation.gov.uk/uksi/1998/1833/regulation/15B) to 15F,
  [16](https://www.legislation.gov.uk/uksi/1998/1833/regulation/16) and
  [16A](https://www.legislation.gov.uk/uksi/1998/1833/regulation/16A), in force from
  1 January 2024.
- **What it would settle:** how much leave has built up over a pay period, and what is paid
  for it, including pay rolled up into wages.
- **Already out there:** [GOV.UK's entitlement calculator](https://www.gov.uk/calculate-your-holiday-entitlement),
  which covers leave built up. We did not see pay on that page.
- **Start with:** the build-up of leave for one worker over one leave year, then rolled-up
  pay.
- **Size:** medium.

### Statutory redundancy pay

- **Where it is written:** Employment Rights Act 1996, sections
  [135](https://www.legislation.gov.uk/ukpga/1996/18/section/135),
  [155](https://www.legislation.gov.uk/ukpga/1996/18/section/155),
  [162](https://www.legislation.gov.uk/ukpga/1996/18/section/162) and
  [227](https://www.legislation.gov.uk/ukpga/1996/18/section/227).
- **What it would settle:** the payment due from age, years of service and a capped week's
  pay.
- **Scale:** about 120,000 people were made redundant in the three months to September 2026
  ([ONS, Employment in the UK](https://www.ons.gov.uk/employmentandlabourmarket/peopleinwork/employmentandemployeetypes/bulletins/employmentintheuk/november2026)).
  That counts redundancies, not statutory payments.
- **Already out there:** [GOV.UK's calculator](https://www.gov.uk/calculate-your-redundancy-pay).
- **Start with:** the amount (section 162), given the length of service and the week's pay
  as facts.
- **Watch:** the cap on a week's pay changes each April by order.
- **Size:** small. A good first rule for learning the method, and a reference to test other
  calculators against.

## Buying for the public

### Procurement Act 2023: is a contract covered, which notices, and when it can be signed

- **Where it is written:** [Procurement Act 2023](https://www.legislation.gov.uk/ukpga/2023/54/contents)
  ([Schedule 1](https://www.legislation.gov.uk/ukpga/2023/54/schedule/1) for the thresholds,
  [section 50](https://www.legislation.gov.uk/ukpga/2023/54/section/50) and
  [section 51](https://www.legislation.gov.uk/ukpga/2023/54/section/51) for award notices
  and the standstill period) and the
  [Procurement Regulations 2024](https://www.legislation.gov.uk/uksi/2024/692/contents).
- **What it would settle:** from the kind of buyer, the kind of contract and its value:
  whether it is above the threshold, which notices must be published, and the earliest day
  it may be signed.
- **Scale:** public sector procurement spending was £394.8 billion in 2024 to 2025
  ([Cabinet Office](https://www.gov.uk/government/news/government-orders-that-public-spending-must-back-british-jobs-and-skills-in-every-postcode)).
- **Already out there:** none found on GOV.UK, which publishes guidance and training.
- **Start with:** the thresholds and the standstill period, then the notices.
- **Watch:** the thresholds were replaced from 1 January 2026.
- **Size:** medium.

## Travel and trade

### Compensation for cancelled and long-delayed flights

- **Where it is written:** [Regulation (EC) No 261/2004](https://www.legislation.gov.uk/eur/2004/261/contents)
  as it applies in the UK, articles
  [5](https://www.legislation.gov.uk/eur/2004/261/article/5) to
  [7](https://www.legislation.gov.uk/eur/2004/261/article/7).
- **What it would settle:** whether a fixed sum is due and which one, from the length of
  the flight, the delay or the notice given, and any re-routing.
- **Already out there:** none found on GOV.UK or the Civil Aviation Authority's site, whose
  [page on delays](https://www.caa.co.uk/air-passengers/travel-problems-and-rights/flight-delays-and-cancellations/delays/)
  sets the rules out in words.
- **Start with:** article 7 and the cancellation rules in article 5, taking "extraordinary
  circumstances" as a fact supplied, since it is a matter of judgement.
- **Watch:** the UK text was amended in 2019, which put the sums into pounds, and again in
  December 2023. Read the current text on legislation.gov.uk, not a summary of the original.
- **Size:** small.

### Rail Delay Repay

- **Where it is written:** not in legislation. The
  [National Rail Conditions of Travel](https://assets.nationalrail.co.uk/e8xgegruud3g/7iflSDtwN50mQZMP6SKWH0/3bded7549df32c2f5eeadefac8bcb5d9/National_Rail_Conditions_of_Travel_July_2026.pdf)
  (the edition from 30 July 2026, conditions 32 and 33) give the right to claim, and each
  train company's passenger's charter sets out how compensation is worked out.
- **What it would settle:** the compensation due for a delay, by ticket type and length of
  delay, for a named operator.
- **Scale:** train operators closed 9,103,840 delay compensation claims in the year to
  March 2026 and approved 80.5% of them
  ([Office of Rail and Road](https://dataportal.orr.gov.uk/media/ittbwvrh/delay-compensation-claims-factsheet-2025-26-rail-periods-11-13.pdf)).
- **Already out there:** claims are made to each train company. We saw no calculator on
  [National Rail's page](https://www.nationalrail.co.uk/help-and-assistance/compensation-and-refunds/).
- **Start with:** one operator's charter. Each operator is its own small rule.
- **Size:** small for each operator.

### Interest and fixed sums on late commercial payments

- **Where it is written:** [Late Payment of Commercial Debts (Interest) Act 1998](https://www.legislation.gov.uk/ukpga/1998/20/contents),
  sections [4](https://www.legislation.gov.uk/ukpga/1998/20/section/4),
  [5A](https://www.legislation.gov.uk/ukpga/1998/20/section/5A) and
  [6](https://www.legislation.gov.uk/ukpga/1998/20/section/6).
- **What it would settle:** for an unpaid invoice, the day interest starts to run, the
  interest due on a given day and the fixed sum that can be added.
- **Already out there:** none found as a form on GOV.UK, which gives
  [a worked example](https://www.gov.uk/late-commercial-payments-interest-debt-recovery/charging-interest-commercial-debt).
- **Start with:** the period interest runs for (section 4) and the fixed sums (section 5A).
- **Watch:** the government announced a Bill on late payment on 19 May 2026. We could not
  confirm how far it has got.
- **Size:** small.

## Copyright

**Proved:** [how long copyright lasts](rules/cdpa_duration/) (section 12 of the Copyright,
Designs and Patents Act 1988). Sound recordings, films, broadcasts and Crown copyright have
their own sections and are open to anyone who wants them.
