# Rules worth doing next

A list of UK, EU and regulatory rules that would be worth writing down and proving, grouped into tracks. Each
track is a large system broken into pieces small enough for one person to finish, and each
piece becomes one folder under [`rules/`](rules/).

**How to use it.** Pick a piece, open an issue saying you are taking it, and put its name and
its link into [STARTER_PROMPT.md](STARTER_PROMPT.md).
[CONTRIBUTING.md](CONTRIBUTING.md) has the steps. Do not see your area?
[Suggest a rule](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=suggest-a-rule.md).

**How it is ordered.** Tracks come roughly in order of how many people, or how much money,
the rules in them touch, on the figures given. That is a judgement and you are welcome to
argue with it.

**What the figures mean.** Each figure shows the size of the system a rule governs. None is
a forecast of savings. A proved rule catches a rule being worked out wrongly; it does not
supply missing facts or settle a question of judgement. Every figure was read on the page
linked, on 8 December 2026. An entry with no Scale line is one where we have not yet read an
official figure.

**What is deliberately missing.** No rates, thresholds or amounts appear below. They change,
often every April, and whoever builds a rule must read them from the source on the day.

**Already has a calculator?** Some of these do. That is not a reason to skip them: a proved
rule is a part other software can call, with its readings listed, and something an existing
calculator can be tested against (see
[Infrastructure, not another web calculator](docs/why.md#infrastructure-not-another-web-calculator)). Where we looked and found no
official one, we say where we looked. We have not tested anyone else's calculator and say
nothing here about how good any of them is.

**Size** is our guess at the work: small is one provision with a handful of facts, large is
a set of regulations.

| Track | Proved | Wanted |
|---|---|---|
| [Benefits](#benefits) | 1 | 2 |
| [Tax](#tax) | 0 | 3 |
| [Planning](#planning) | 0 | 5 |
| [Renting](#renting) | 0 | 2 |
| [Education](#education) | 0 | 2 |
| [Pay and work](#pay-and-work) | 0 | 5 |
| [Councils](#councils) | 0 | 2 |
| [Money and consumer rights](#money-and-consumer-rights) | 7 | 3 |
| [Buying for the public](#buying-for-the-public) | 0 | 1 |
| [Travel and trade](#travel-and-trade) | 0 | 3 |
| [Copyright](#copyright) | 1 | 0 |
| [EU institutions and records](#eu-institutions-and-records) | 1 | 0 |

Nine more were checked and left off for now, each for a stated reason: see
[Looked at and left for now](#looked-at-and-left-for-now).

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

## Tax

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

### The High Income Child Benefit Charge

- **Where it is written:** Income Tax (Earnings and Pensions) Act 2003, sections
  [681B](https://www.legislation.gov.uk/ukpga/2003/1/section/681B) to 681H.
- **What it would settle:** the charge for a tax year, from adjusted net income and the
  Child Benefit received, and which of two partners pays it.
- **Already out there:** [HMRC's Child Benefit tax calculator](https://www.gov.uk/child-benefit-tax-calculator).
- **Start with:** the amount of the charge ([section 681C](https://www.legislation.gov.uk/ukpga/2003/1/section/681C))
  for one tax year, with adjusted net income as a fact supplied.
- **Watch:** the threshold and the taper changed from the 2024 to 2025 tax year, so the
  rule must take the tax year as one of its facts.
- **Size:** small. A reference to test other calculators against.

### Inheritance Tax: the bands, and the relief for farms and businesses

- **Where it is written:** Inheritance Tax Act 1984:
  [Schedule 1](https://www.legislation.gov.uk/ukpga/1984/51/schedule/1) (the rates),
  [section 8D](https://www.legislation.gov.uk/ukpga/1984/51/section/8D) (the residence nil-rate band), and sections
  [104](https://www.legislation.gov.uk/ukpga/1984/51/section/104) and [116](https://www.legislation.gov.uk/ukpga/1984/51/section/116) (business
  and agricultural property), as amended by
  [Schedule 12 to the Finance Act 2026](https://www.legislation.gov.uk/ukpga/2026/11/schedule/12).
- **What it would settle:** the tax on an estate at death from its values: the nil-rate
  band, the residence band and its taper, and how much business and agricultural property
  is relieved in full.
- **Already out there:** HMRC lists
  [several Inheritance Tax tools](https://www.gov.uk/guidance/hmrc-tools-and-calculators).
  We did not open them and do not know whether they cover the 2026 change.
- **Start with:** the bands and the taper, then the relief allowance as a second piece.
  Whether property counts as business or agricultural property is a judgement: take it as a
  fact supplied.
- **Watch:** the reliefs changed for transfers on or after 6 April 2026, and the bands are
  frozen until the 2030 to 2031 tax year
  ([Finance Act 2021, section 86](https://www.legislation.gov.uk/ukpga/2021/26/section/86)).
- **Size:** large. Best taken as two or three pieces.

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

### Loft conversions and other roof changes

- **Where it is written:** General Permitted Development Order 2015,
  [Schedule 2, Part 1](https://www.legislation.gov.uk/uksi/2015/596/schedule/2/part/1), Classes B and C. England.
- **What it would settle:** whether a roof extension or alteration is within the limits,
  with the paragraph that decides it.
- **Already out there:** the Planning Portal's
  [volume calculators](https://www.planningportal.co.uk/services/professional-portal/volume-calculator),
  which work out the cubic metres added and stop there, and its
  [guidance on loft conversions](https://www.planningportal.co.uk/permission/common-projects/loft-conversion/planning-permission).
- **Start with:** the limits in paragraph B.1 and the conditions in B.2, taking the volume
  added and whether the house is on protected land as facts. Whether materials are of "a
  similar appearance" is a judgement: take it as a fact supplied.
- **Watch:** B.1 refers across to Class AA, which was amended in April 2026 (S.I. 2026/313).
- **Size:** medium. It shares many of its facts with the rear extension above.

### Outbuildings and garden rooms

- **Where it is written:** the same Part, Class E. England.
- **What it would settle:** whether a shed, garden room or other outbuilding is within the
  limits on where it stands, how high it is and how much of the plot is covered.
- **Already out there:** the Planning Portal's
  [guidance on outbuildings](https://www.planningportal.co.uk/permission/common-projects/outbuildings/planning-permission).
  We found no calculator for this class there or on GOV.UK.
- **Start with:** the limits in paragraph E.1 and the extra limits on protected land in E.2
  and E.3. Whether the building is "required for a purpose incidental to the enjoyment of
  the dwellinghouse" is about use, not measurement: take it as a fact supplied.
- **Size:** small to medium.

### Biodiversity net gain: is this application exempt?

- **Where it is written:** [Biodiversity Gain Requirements (Exemptions) Regulations 2024](https://www.legislation.gov.uk/uksi/2024/47).
- **What it would settle:** from the date and kind of a planning application and the size
  of the site, whether the biodiversity gain condition applies to it at all.
- **Already out there:** GOV.UK sets out
  [the exemptions in words](https://www.gov.uk/guidance/biodiversity-net-gain-exempt-developments).
  Natural England's
  [statutory metric tool](https://www.gov.uk/guidance/calculate-biodiversity-value-with-the-statutory-biodiversity-metric)
  works out biodiversity value, which is a different question.
- **Start with:** the exemptions that turn on dates, site area and the kind of application.
  Whether a habitat is affected needs the metric: take it as a fact supplied.
- **Watch:** the regulations were amended on 6 August 2026
  ([S.I. 2026/790](https://www.legislation.gov.uk/uksi/2026/790)): an exemption by site area and one for temporary
  development were added, and the self-build exemption ended for new applications. A
  [consultation on a further exemption](https://www.gov.uk/government/consultations/biodiversity-net-gain-considering-a-targeted-exemption-for-brownfield-residential-development)
  has closed. Expect more change.
- **Size:** small.

## Renting

Renting law in England changed on 1 May 2026 and is still being brought into force in
stages. Two rules here are steady enough to write; possession notices and deposit penalties
are in [Looked at and left for now](#looked-at-and-left-for-now).

### Does a shared house need a licence, and are its bedrooms big enough?

- **Where it is written:** [Licensing of Houses in Multiple Occupation (Prescribed Description) (England) Order 2018](https://www.legislation.gov.uk/uksi/2018/221)
  and paragraph 1A of [Schedule 4 to the Housing Act 2004](https://www.legislation.gov.uk/ukpga/2004/34/schedule/4).
  England.
- **What it would settle:** from the number of people and households and the kind of
  building, whether the national licensing rule applies; and from each bedroom's floor area
  and who sleeps in it, whether the room meets the minimum.
- **Already out there:** none found on GOV.UK, which has guidance written for councils.
- **Start with:** article 4 of the Order, taking the kind of building as a fact supplied,
  then the room sizes.
- **Watch:** a council can also require licences under local schemes of its own, which this
  rule would not cover.
- **Size:** small. A good first rule.

### Tenant Fees Act 2019: which payments can be asked for

- **Where it is written:** Tenant Fees Act 2019, [section 1](https://www.legislation.gov.uk/ukpga/2019/4/section/1),
  [Schedule 1](https://www.legislation.gov.uk/ukpga/2019/4/schedule/1) (permitted payments) and
  [Schedule 2](https://www.legislation.gov.uk/ukpga/2019/4/schedule/2) (holding deposits). England.
- **What it would settle:** whether a payment a landlord or agent asks for is allowed, the
  most that can be taken as a deposit or a holding deposit for a given rent, and when a
  holding deposit must be repaid.
- **Already out there:** GOV.UK has
  [guidance](https://www.gov.uk/guidance/fees-you-can-charge-as-part-of-a-tenancy). We found
  no checker on it.
- **Start with:** the list in Schedule 1 and the two caps. "Reasonable" costs are a
  judgement: take them as facts supplied.
- **Watch:** Schedule 1 was amended from 1 May 2026 for some tenancies, and
  legislation.gov.uk prints the old and new wording side by side.
- **Size:** small to medium.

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

### Statutory Maternity Pay and Statutory Paternity Pay

- **Where it is written:** Social Security Contributions and Benefits Act 1992,
  [Part XII](https://www.legislation.gov.uk/ukpga/1992/4/part/XII) and [Part 12ZA](https://www.legislation.gov.uk/ukpga/1992/4/part/12ZA), and the
  [Statutory Maternity Pay (General) Regulations 1986](https://www.legislation.gov.uk/uksi/1986/1960/contents).
- **What it would settle:** whether an employee qualifies, from the qualifying week, the
  length of employment and average earnings, and what is due each week.
- **Already out there:** [GOV.UK's calculator for employers](https://www.gov.uk/maternity-paternity-calculator).
- **Start with:** maternity pay for one employee on regular weekly pay. Adoption pay and
  shared parental pay have their own Parts of the Act and can follow.
- **Watch:** the flat weekly rate changes each April, and the Employment Rights Act 2025
  changed the paternity pay rules in 2026.
- **Size:** medium.

## Councils

Rules that every council in England applies for itself.

### Council tax premiums on empty and second homes

- **Where it is written:** Local Government Finance Act 1992, sections
  [11B](https://www.legislation.gov.uk/ukpga/1992/14/section/11B) and [11C](https://www.legislation.gov.uk/ukpga/1992/14/section/11C), with the
  exceptions in the
  [Council Tax (Prescribed Classes of Dwellings) (England) Regulations 2003](https://www.legislation.gov.uk/uksi/2003/3011/contents)
  as [amended in 2024](https://www.legislation.gov.uk/uksi/2024/1007). England.
- **What it would settle:** whether a home can be charged a premium in a given year and the
  most a council may charge, from how long it has been empty, whether it is furnished and
  whether an exception applies.
- **Already out there:** none found on GOV.UK.
- **Start with:** the premium on empty homes in section 11B, including how short spells of
  occupation are treated, then the exceptions. Whether a home is marketed "at a price that
  is reasonable" is a judgement: take it as a fact supplied.
- **Watch:** the Act sets only the most a council may charge. What a council does charge is
  its own decision and is not part of the rule.
- **Size:** medium.

### Blue Badge: who qualifies without a further assessment

- **Where it is written:** [Disabled Persons (Badges for Motor Vehicles) (England) Regulations 2000](https://www.legislation.gov.uk/uksi/2000/682),
  regulation 4. England.
- **What it would settle:** whether a person falls within one of the descriptions that turn
  on a benefit, a score or a register, and so needs no further assessment.
- **Already out there:** [GOV.UK's application service](https://www.gov.uk/apply-blue-badge)
  checks eligibility as part of applying.
- **Start with:** the descriptions in regulation 4(2) that depend on a benefit award or a
  registration. Leave the one that needs an expert assessor.
- **Watch:** read the scores from the regulation itself. The amendments we saw to
  regulation 4 date from 2019.
- **Size:** small. A good first rule.

## Money and consumer rights

**Proved:** [reimbursing the victim of a push payment scam](rules/app_scam_reimbursement/)
(the Payment Systems Regulator's Specific Requirement 1 and Pay.UK's Faster Payments
reimbursement rules). It covers the arithmetic once the sending firm has assessed a claim:
what the victim must be paid and what each receiving firm owes, across linked claims, and
where money recovered goes in the cases the rules settle. The judgements, such as gross
negligence and vulnerability, are facts you supply; the regulator's maximum and maximum
excess are on file.

**Proved:** [the same for CHAPS payments](rules/chaps_scam_reimbursement/) (the Bank of
England's CHAPS reimbursement rules), built on the Faster Payments model with the one
difference in the wording proved; and [the time limits](rules/app_scam_deadlines/): the
five business days to pay, stopping the clock, the 35 business day limit and the receiving
firm's five business days, with the published bank holidays on file.

**Proved:** [whether a claim is covered at all](rules/app_scam_scope/): whether the payer
is a Consumer, whether each payment is an FPS APP scam payment between relevant accounts
made on or after 7 October 2024, whether the claim is rejected or goes on to be assessed,
and the reason codes of the regulator's reporting standard for each refusal.

**Proved:** [UK transaction reporting instrument scope](rules/uk_transaction_reporting_scope/): whether executing a financial instrument falls within UK MiFIR Article 26(2), PS26/15 supervisory flexibility (`2026-08-03` to `2028-04-02`), or FCA `MAR 14` (from `2028-04-03`), across direct venues, admission requests, OTC TOTV matches, immediate underlyings, indices, baskets, and RAO Article 89 fractional rights.

Still open to anyone who wants them: claims that mix CHAPS and Faster Payments payments,
and money recovered in the cases the rules do not settle.

**Proved:** [is the lender liable too?](rules/section_75_cca/) (sections 75 and 75A of the
Consumer Credit Act 1974): for one purchase paid for with credit, which of the two the Act
gives, item by item. Whether the supplier broke the contract, whether the agreement is a
regulated one and what arrangements the lender had are facts you supply. A card scheme's
chargeback is not decided.

**Proved:** [motor finance commission redress](rules/motor_finance_redress/) (the FCA's
schemes in CONRED 5 and CONRED 6): whether an agreement is a scheme case, which commission
arrangements count, whether there is an unfair relationship, which remedy applies and the
redress in pence, with seven switches for the readings the Upper Tribunal is to hear in
February and March 2027. Most of the schemes are suspended until it decides. The lender's
evidence, such as what was disclosed and any rebuttal, is facts you supply.

### The price cap on high-cost short-term credit

- **Where it is written:** the Financial Conduct Authority's Handbook,
  [CONC 5A.2](https://handbook.fca.org.uk/handbook/conc5a/conc5as2). A regulator's rulebook,
  not legislation.
- **What it would settle:** whether the charges under a loan stay within the daily cap, the
  cap on default charges and the cap on the total.
- **Already out there:** none found in the Handbook pages or on GOV.UK.
- **Start with:** one loan with no refinancing, taking as a fact that it counts as
  high-cost short-term credit (the Handbook's Glossary defines that).
- **Watch:** the FCA's page shows these rules as last updated on 2 January 2015.
- **Size:** small. Nearly all arithmetic, and it would be the library's first rule from a
  regulator's handbook.

### Faulty goods: which remedy, and by when

- **Where it is written:** Consumer Rights Act 2015, sections
  [19](https://www.legislation.gov.uk/ukpga/2015/15/section/19) to [24](https://www.legislation.gov.uk/ukpga/2015/15/section/24).
- **What it would settle:** on a given day after delivery, which remedy is open: rejecting
  the goods for a refund, repair or replacement, or a price reduction or final rejection,
  and how the days are counted.
- **Already out there:** none found on GOV.UK.
- **Start with:** the order of the remedies in section 19 and the time limit in
  [section 22](https://www.legislation.gov.uk/ukpga/2015/15/section/22). Whether the goods are faulty at all is a
  judgement: take it as a fact supplied.
- **Size:** small.

### Payments from water companies for missed service standards

- **Where it is written:** [Water Supply and Sewerage Services (Customer Service Standards) Regulations 2008](https://www.legislation.gov.uk/uksi/2008/594),
  as [amended in 2025](https://www.legislation.gov.uk/uksi/2025/662/contents). England and Wales.
- **What it would settle:** whether a payment is due and how much, for a missed
  appointment, a late reply to a complaint or an interruption to supply.
- **Already out there:** none found on GOV.UK. We could not open Ofwat's site to look
  there.
- **Start with:** appointments and complaints for a company in England.
- **Watch:** since 2025 the rules for companies in England and in Wales differ, with
  different amounts. We have not yet read the exceptions.
- **Size:** medium.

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

## EU institutions and records

**Proved:** [EU and EIB record disposition and hold gating](rules/eu_record_disposition/)
(Regulation (EU) 2018/1725, Council Regulation (EEC, Euratom) No 354/83 as amended by
Regulations (EC, Euratom) No 1700/2003 and (EU) 2015/496, and the EIB Historical Archives
Policy 2018).

## Looked at and left for now

These were suggested and checked against their sources on 8 December 2026. Each was left
off the list for the reason given. If you think a piece of one can be cut out cleanly,
[say so in an issue](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=suggest-a-rule.md).

| Rule | Where it is written | Why it was left |
|---|---|---|
| Notice periods and grounds for possession | [Housing Act 1988, section 8](https://www.legislation.gov.uk/ukpga/1988/50/section/8) and Schedule 2 | Changed on 1 May 2026 for private tenancies only, so the old and new versions apply side by side. [GOV.UK says](https://www.gov.uk/guidance/repossessing-your-privately-rented-property-after-1-may-2026) the changes reach social landlords from 2027 |
| The penalty for an unprotected tenancy deposit | [Housing Act 2004, sections 213 to 215](https://www.legislation.gov.uk/ukpga/2004/34/section/214) | Changed on the same date, and the amount is a judge's choice within a range |
| Keeper liability for private parking charges | [Protection of Freedoms Act 2012, Schedule 4](https://www.legislation.gov.uk/ukpga/2012/9/schedule/4) | A new [Private Parking Code of Practice](https://www.gov.uk/government/publications/private-parking-code-of-practice) is due on 21 December 2026. Worth another look after that |
| The deposit protection limit | [PRA Rulebook, Depositor Protection](https://www.prarulebook.co.uk/pra-rules/depositor-protection) | The scheme has [its own checker](https://www.fscs.org.uk/check/check-your-money-is-protected/), and the PRA opened [a consultation on changes](https://www.bankofengland.co.uk/prudential-regulation/publication/2026/december/depositor-protection-and-further-fscs-related-policy-changes-consultation-paper) on 8 December 2026 |
| Right to Buy discounts | Housing Act 1985, Part 5, and the [2024 Order on limits](https://www.legislation.gov.uk/uksi/2024/1073/contents) | We have read the discount rules but not the rules on who qualifies |
| Free travel to school | [Education Act 1996, Schedule 35B](https://www.legislation.gov.uk/ukpga/1996/56/schedule/35B) | Most cases turn on what a child can reasonably be expected to do |
| Homelessness: the prevention and relief duties | [Housing Act 1996, sections 189B](https://www.legislation.gov.uk/ukpga/1996/52/section/189B) and [195](https://www.legislation.gov.uk/ukpga/1996/52/section/195) | The time limits are simple. What starts and ends them is the council's judgement |
| Charging for adult social care | [Care and Support (Charging and Assessment of Resources) Regulations 2014](https://www.legislation.gov.uk/uksi/2014/2672/contents) | The amounts are reset each April and key tests are judgements |
| Commercial buildings to homes | General Permitted Development Order 2015, [Schedule 2, Part 3](https://www.legislation.gov.uk/uksi/2015/596/schedule/2/part/3), Class MA | Most of the decision is the council's prior approval |
