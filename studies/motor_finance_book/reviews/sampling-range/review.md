# Independent audit — synthetic-book sampling range

## Executive conclusion

**The standard-error calculation is substantially correct. The principal sentence explaining it is not.**

The tool calculates an approximate confidence interval for the **long-run average result of its synthetic-book generator**, expressed at a selected number of agreements. It describes that interval as though it were a prediction interval for another book. Those are different quantities.

The difference is material. In the default run, a finance director reading the result as a prediction for another book of 1,000 agreements is being told that the range should hold about 95% of the time. The working supports approximately **63%**, under favourable assumptions. The authors' own repeated-runs evidence gives only **62%** for that reading.

| Question | Verdict |
|---|---|
| Standard error of the base figure | Correct for the stated synthetic estimand |
| Standard error of a scenario's change | Correctly paired |
| Treatment of missing figures | Correct for the ordinary displayed scenario rows; some edge-case inconsistencies |
| Independence | Reasonable simulation assumption, not established mathematical independence |
| “A different book … about 19 times in 20” | **False under the natural reading** |
| Normal approximation | Reasonable for the main default figures; not reliable universally |
| Scaling | Correct for estimating a long-run mean; not generally for predicting a finite book |
| Rounding | Produces visible inconsistencies |
| Existing tests | Do not establish the public claim |

The smallest important repair is to change the interpretation of the range, not the standard-error formula.

**Recommended replacement:**

> Give or take £49,000: this is the approximate sampling margin for the long-run average result of books made with these settings. It is not a prediction of what another book would pay.

This audit is based strictly on the supplied files. I have checked the formulas and the arithmetic recoverable from the supplied summaries. I have not represented the supplied simulation results as independently reproduced runs.

---

# Valid-input findings

## 1. Critical — the page claims prediction coverage for a confidence interval

**Files:** `book-view.mjs`, `rangeText`, `rangeSentence`; `scenarios.mjs`, `spreadOf`.

### What the code says

`rangeText`:

```js
const pence = 2 * spread.se_pence * unit;
```

`rangeSentence`:

```js
export const rangeSentence = text => (text === '' ? '' : `${text}: a different book of this shape would give a figure in that range about 19 times in 20.`);
```

The comment above `spreadOf` also says:

> the mean moves by about twice this, up or down, from one draw of the book to the next, 19 times in 20.

### Exact inputs

- **Run A:** published defaults, seed `2026`, size `4000`, scale blank.
- **Run B:** same settings, scale `120000`.
- **Quicker:** published defaults, seed `2026`, size `1000`, scale blank.

### What is wrong

Let:

- \(X_i\) be the contribution of agreement \(i\) to the total, including zero contributions;
- \(\mu\) and \(\sigma^2\) be its synthetic-population mean and variance;
- \(n\) be the number of agreements actually simulated;
- \(M\) be the number of agreements the displayed figure is expressed for;
- \(\bar X_n\) and \(s\) be the simulated mean and sample standard deviation.

The page displays approximately:

\[
M\bar X_n \ \pm\ 2M\frac{s}{\sqrt n}.
\]

That is an approximate confidence interval for \(M\mu\).

It does **not** include the additional variation of a second independently drawn finite book.

The distinction persists even when the rule itself is perfectly deterministic.

### Coverage under each interpretation

The calculations below use the independent-draw normal approximation, replacing \(s\) by \(\sigma\). They are nominal repeated-sampling coverages, before display rounding, not exact probabilities for the particular seed-2026 output.

#### Reading 1: The long-run figure for this shape

The estimation error has standard deviation \(M\sigma/\sqrt n\).

Therefore:

\[
P(|Z|\leq2)=2\Phi(2)-1=95.45\%.
\]

This is the interpretation the calculation supports, subject to the approximation being adequate.

#### Reading 2: Another synthetic run of the same size

Two independently simulated means both contain sampling error.

\[
\operatorname{SD}(\bar X_n'-\bar X_n)
=\sigma\sqrt{\frac2n}.
\]

Consequently, the coverage is:

\[
2\Phi(2/\sqrt2)-1
=84.27\%.
\]

Scaling both means to 1,000 or to 120,000 does not change this probability.

#### Reading 3: A separate book containing exactly \(M\) agreements

Assume, favourably, that this book really is an independent draw from precisely the same synthetic distribution.

The difference between its total and the displayed estimated total has standard deviation:

\[
M\sigma\sqrt{\frac1M+\frac1n}.
\]

The page's range therefore has approximate coverage:

\[
\boxed{2\Phi\left(\frac{2}{\sqrt{1+n/M}}\right)-1}.
\]

### Results

| Run | Simulated \(n\) | Displayed \(M\) | Long-run figure | Another run of size \(n\) | Separate book of size \(M\) |
|---|---:|---:|---:|---:|---:|
| A | 4,000 | 1,000 | 95.45% | 84.27% | **62.89%** |
| B | 4,000 | 120,000 | 95.45% | 84.27% | **95.09%** |
| Quicker | 1,000 | 1,000 | 95.45% | 84.27% | **84.27%** |
| Quicker, scaled | 1,000 | 120,000 | 95.45% | 84.27% | **95.36%** |

The finite-book calculations are:

- Run A: \(2\Phi(2/\sqrt5)-1=62.89\%\).
- Run B: \(2\Phi(2/\sqrt{1+1/30})-1=95.09\%\).
- Quicker: \(2\Phi(2/\sqrt2)-1=84.27\%\).
- Quicker scaled: \(2\Phi(2/\sqrt{1+1/120})-1=95.36\%\).

Run B happens to come close to 95% under the third interpretation because the target book is much larger than the simulation. That does not validate the general claim.

For an actual lender's book that does not follow the generator's distribution, none of these coverage numbers is established.

### What an ordinary reader would understand

“A different book of this shape” naturally describes a second finite book, not an unobservable population mean.

The headings reinforce that interpretation:

> Per 1,000 agreements, from a synthetic book of 4,000

and:

> For 120,000 agreements, scaled from a synthetic book of 4,000

The ordinary reader could reasonably choose either reading 2 or reading 3. Reading 1 is the least natural interpretation of the sentence.

### Smallest change

Replace `rangeSentence` with wording that identifies the estimated quantity:

```js
export const rangeSentence = text => text === '' ? '' :
  `${text}: this is an approximate sampling margin for the long-run average result of books made with these settings, not a prediction for another book.`;
```

Correct the corresponding comment in `spreadOf`.

If retaining the 19-in-20 statement, qualify it for sufficiently well-sampled figures:

> With enough agreements contributing to the result, ranges calculated this way would contain the long-run average for these settings about 19 times in 20.

The simpler replacement is safer until the sparse-result issue in finding 3 is addressed.

---

## 2. High — the authors' repeated-run check contradicts the public sentence

**File:** `repeated-runs.txt`, Parts 1 and 2.

### What the file says

For the base result at 1,000 agreements:

> the pooled figure lies inside a book's own 'give or take' (2 standard errors): 56 of 60 books (93%)

> another book's figure lies inside a book's own 'give or take': 82% of the 3,540 ordered pairs

For the 4,000-agreement runs:

> a separate book of exactly 1,000 agreements has a total inside the run's 'give or take': 517 of 840 (62%)

### Exact inputs

Published default shape, seeds `1` through `60`, 1,000 agreements per seed, with groups of four books pooled for Part 2.

### Arithmetic check

The supplied ratios and pooled-figure percentages are consistent with the displayed inputs to the available precision.

| Scenario | SD ÷ mean SE, recalculated | Pooled figure coverage | Other-book coverage reported |
|---|---:|---:|---:|
| Rules as made | 51,561 / 48,847 = 1.056 | 56/60 = 93.33% | 82% |
| High commission | 35,422 / 31,971 = 1.108 | 55/60 = 91.67% | 81% |
| Commission repayment | 24,716 / 27,409 = 0.902 | 59/60 = 98.33% | 88% |
| Compensatory interest | 18,854 / 18,131 = 1.040 | 56/60 = 93.33% | 83% |
| Contract rate twelfth | 3,079 / 3,038 = 1.013 | 57/60 = 95.00% | 85% |
| Negative differential | 603 / 497 = 1.213 | 42/60 = 70.00% | 73% |
| Part settlement | 1,081 / 837 = 1.292 | 40/60 = 66.67% | 70% |
| Option 2 | 393 / 446 = 0.881 | 54/60 = 90.00% | 84% |
| Option 3 | 2,346 / 2,054 = 1.142 | 56/60 = 93.33% | 78% |

The comparison counts also make sense:

\[
60\times59=3,540
\]

ordered distinct-book comparisons, and:

\[
15\times(60-4)=840
\]

comparisons between each pooled group and its non-overlapping single books.

For Part 2:

\[
517/840=61.55\%,
\]

correctly rounded to 62%.

The theoretical prediction in finding 1 was 62.89%. The agreement is strong.

The mean half-width of £48,923 at 4,000 agreements is also consistent with the mean SE of £48,847 at 1,000 agreements:

\[
2\times £48,847/\sqrt4=£48,847.
\]

The small discrepancy is unsurprising for estimated standard errors.

### Limits of the check

There are three qualifications.

1. The pooled figure is calculated partly from the very sample being tested. It is not an independent population truth. Under independent equal-variance runs, comparison with that pooled mean reduces the variance of the estimation error by a factor of \(59/60\) for Part 1, and \(14/15\) for Part 2.

2. The 3,540 ordered comparisons and 840 pooled comparisons are not independent observations. The same books appear repeatedly. They must not be treated as that many independent coverage trials.

3. Sixty books are adequate to expose gross discrepancies, but not to establish precise 95% calibration.

**Blocked:** The underlying 60 per-book means, standard errors and agreement results are not supplied. I cannot independently reconstruct the empirical coverage counts, verify the construction of the pooled standard errors, or reproduce the runs without `assess`.

### What is wrong

The repeated-runs check distinguishes the two interpretations correctly in its numbers. The public sentence does not.

### Smallest change

Use the evidence to correct the public interpretation. Do not change the standard-error multiplier merely to make the pooled-figure and other-book checks give the same result: they measure different things.

---

## 3. High — two standard errors are not universally a 95% range, particularly for sparse changes

**Files:** `scenarios.mjs`, `spreadOf`; `book-view.mjs`, `rangeText`; `book.mjs`, `agreement`, `assumptionsFor`.

### What the code says

`spreadOf`:

```js
const variance = n > 1 ? values.reduce((sum, v) => sum + (v - mean) ** 2, 0) / (n - 1) : 0;
return { n, mean_pence: mean, se_pence: Math.sqrt(variance / n) };
```

`rangeText`:

```js
if (!spread || !(spread.se_pence > 0)) return '';
const pence = 2 * spread.se_pence * unit;
if (pence < 50) return '';
```

### Exact valid inputs

The following settings are accepted by the supplied form conversion and generator validation:

```js
{
  yearFrom: 2024,
  yearTo: 2024,
  pcp: 55,
  creditMin: 5000,
  creditMax: 30000,
  aprMin: 3.9,
  aprMax: 19.9,
  commissionMin: 38.9,
  commissionMax: 39.1,
  discretionary: 0
}
```

With:

```js
{ size: 1000, seed: 2026 }
```

A further boundary input is:

```js
{
  yearFrom: 2024,
  yearTo: 2024,
  pcp: 0,
  creditMin: 5000,
  creditMax: 5000,
  aprMin: 0,
  aprMax: 0,
  commissionMin: 0,
  commissionMax: 0,
  discretionary: 0
}
```

These are useful stress shapes because they remove or constrain several sources of variation. They are not assertions that the missing rule will produce a particular outcome.

### What is wrong

A correct sample standard error does not guarantee a correct normal-approximation interval.

The problem is especially important for a scenario's change. A base total can have thousands of nonzero contributions while a particular change affects only a handful of agreements.

A simple illustration is a contribution which equals £1,000 with probability \(p=0.001\) and zero otherwise.

| Agreements run | Expected nonzero results | Probability of observing none |
|---:|---:|---:|
| 1,000 | 1 | \(0.999^{1000}=36.77\%\) |
| 4,000 | 4 | \(0.999^{4000}=1.83\%\) |
| 10,000 | 10 | \(0.999^{10000}=0.0045\%\) |

At 1,000 agreements, more than a third of samples would report a zero mean and zero sample SE even though the underlying mean is positive.

Even when a single nonzero result is observed, a symmetric two-SE interval for this distribution can be poorly calibrated.

This example establishes the statistical failure mode; it is not a claim about a measured frequency under `assess`.

### Evidence of the problem in the supplied runs

The authors already have two striking examples at size 1,000:

- `negative_differential_nil`: pooled figure covered in **70%** of books.
- `part_settlement_instalment_only`: pooled figure covered in **67%** of books.

Those scenarios are not among the eight scenarios displayed on the browser page. They establish that the shared method can fail for sparse changes, not that the default browser rows currently fail to that extent.

For the four main reported browser quantities, the supplied pooled coverages of 92%–98% are reasonably consistent with an approximate 95% interval at the default shape.

### At what size is it sound?

There is no universal safe \(n\).

| Size | Assessment |
|---|---|
| 1,000 | Plausible for the principal default results; demonstrably unsafe for some sparse changes |
| 4,000 | Better approximation for well-populated results; not a guarantee |
| 10,000 | Better again, but still unsafe if the effective number of contributing agreements is small |

The relevant factors are the frequency, concentration and size distribution of the nonzero contributions, not merely the number of agreements.

**Blocked:** Without `assess`, I cannot determine the exact sparsest attainable browser scenario, the nonzero counts for the stress inputs above, or a defensible universal threshold for these particular redress distributions.

One important constraint is that the browser does not expose every generator setting. The tied-arrangement share, for example, remains 15%. It would therefore be unjustified to claim that the form can make the total liability rate arbitrarily small merely by setting discretionary commission to zero.

### Zero standard error and the 50p suppression

Consider this exact input to the supplied display function:

```js
rangeText(
  { n: 1000, mean_pence: 0, se_pence: 0 },
  1000,
  1000
)
```

It returns `''`.

That can mean:

- the result is genuinely constant;
- the scenario never affects this distribution;
- the sample simply failed to contain a rare affected agreement.

The page cannot distinguish those explanations from the SE alone.

Likewise:

```js
rangeText(
  { n: 1000, mean_pence: 1, se_pence: 1 },
  1000,
  1
)
```

returns `''`, because the scaled half-width is only 2p.

That second suppression is a display choice, not evidence of statistical inadequacy. The two cases should not be confused.

### Smallest change

Retain the SE calculation but carry a count of nonzero contributions alongside it, using nonzero **paired differences** for changes.

Where there are too few contributions to justify the approximation, replace the numerical assurance with:

> Too few agreements affected in this sample to give a reliable range.

When no changes were observed, distinguish:

> No change observed in this sample.

from a statement that no change is possible.

A numerical cutoff would need validation against the actual rule and supported input shapes. A bare count threshold is a screening safeguard, not a mathematical proof of coverage.

---

## 4. High — the synthetic-book disclaimer does not fully prevent real-book misinterpretation

**Files:** `book-view.mjs`, `SYNTHETIC`, `RANGE_NOTE`; `tool-output-as-rendered.txt`, Run B.

### What the page says

> A synthetic book of this shape, not any lender’s book. These figures are not an estimate of any lender’s liability.

> The range is about the sample of made-up agreements, not about the rule or any lender’s book.

The column is headed:

> How far the sample can be trusted

### Exact input

Published defaults, size `4000`, seed `2026`, scale `120000`.

The headline is:

> £115,000,000 under the rules as made, on the agreements answered

followed by:

> give or take £5,800,000: a different book of this shape would give a figure in that range about 19 times in 20.

### What is wrong

The existing disclaimers are directionally correct. They do not cure the more concrete prediction claim.

Scaling to the size of a finance director's portfolio invites the interpretation that £115 million ± £5.8 million describes a plausible liability band for that portfolio.

The range does not measure:

- whether the visitor's synthetic assumptions represent the real agreements;
- uncertainty in the assumed proportions or distributions;
- the consequences of dependencies between real agreements;
- uncertainty about the legal reading;
- amounts potentially payable on refused or unanswered agreements.

Even a simulation of unlimited size would not resolve any of these.

### Smallest change

Add one sentence beside the range:

> Running more agreements reduces simulation error only. It does not reduce uncertainty about a real book, the assumptions used to make it, or amounts the rule cannot calculate.

Replace the column heading with:

> Sampling margin for the total or change

This is a substantive identification of the statistical quantity, rather than a general statement of trustworthiness.

---

## 5. Medium — the base standard error and paired change are correctly calculated, but their denominator needs to be understood

**File:** `scenarios.mjs`, `summarise`, `spreadOf`.

### What the code says

```js
const pence = record => (record.answer ? record.answer.redress_pence ?? 0 : 0);
const n = book.length;
```

and:

```js
out[run.scenario.key] = measure(run.records.map((record, i) => pence(record) - base[i]));
```

### Exact calculation input

Consider four agreements with base records:

```js
[
  { answer: { redress_pence: 100 } },
  { answer: { redress_pence: 300 } },
  { refused: ['repossession'] },
  { answer: { redress_pence: null } }
]
```

On a book of length four, the statistical contributions are:

\[
[100,300,0,0]\text{ pence}.
\]

The total is 400p, the mean is 100p, and:

\[
s^2=\frac{0^2+200^2+(-100)^2+(-100)^2}{3}
=20,000.
\]

Therefore:

\[
SE=\sqrt{20,000/4}=70.7107\text{ pence}.
\]

That is exactly the calculation in `spreadOf`.

### Verdict on the working

**Pass.** The formula is correct for the contribution per generated agreement, using all generated agreements as the denominator.

It is not a standard error for the mean conditional on receiving an answer. Nor should it be, given how the totals are scaled.

For a refusal, assigning a zero **contribution to the reported partial total** is not equivalent to concluding that the agreement has a zero legal liability.

The distinction matters because `answeredText` says:

> A refusal is not a figure of nothing: the totals are for the agreements answered.

That statement is defensible, provided readers understand that the reported amount is nevertheless expressed per generated agreement, including the contribution of the refusal rate.

### Paired working

Suppose a second, fully comparable scenario changes the amounts from:

\[
[100,300,0,0]
\]

to:

\[
[150,350,0,0].
\]

The paired changes are:

\[
[50,50,0,0].
\]

Their mean is 25p, and their SE is:

\[
\sqrt{\frac{4(25^2)}{3\times4}}=14.4338\text{ pence}.
\]

Calculating the variance of the paired changes automatically includes the covariance between the two scenario results.

This is preferable to treating the scenario totals as independent.

`runsFrom` reconstructs the records at their original index:

```js
records.forEach((record, i) => { run.records[from + i] = record; });
```

Thus nondeterministic worker completion order does not disturb pairing.

### Smallest change

No change to the formula.

Clarify the denominator in the results:

> Amounts are expressed per agreement generated, including those the rule refused. Only calculated amounts contribute to the total.

---

## 6. Medium — exclusion of missing-figure comparisons is sensible but asymmetric

**Files:** `scenarios.mjs`, `figureOf`, `compareRuns`, `spreadOf`; `book-view.mjs`, `rowsFor`, `exactRows`.

### What the code says

`spreadOf`:

```js
const noFigure = run.records.some(record => record.answer && record.answer.redress_pence === null);
```

```js
if (noFigure || lost) continue;
```

`rowsFor`:

```js
} else if (s.no_figure > 0) {
  row.kind = 'no_figure';
```

`compareRuns`:

```js
comparable: lost === 0 && gained === 0,
```

### Exact valid input showing the ordinary behaviour

Published default shape, seed `2026`, size `4000`, scale blank.

For CONRED 6 quashed, the displayed result is:

> £514,000 on the agreements that still have a figure

and:

> No figure for 386 of 1,000 agreements

No monetary change and no range are shown.

### Verdict on ordinary behaviour

**Pass for the rendered examples.**

It would be misleading to report:

\[
£514,000-£962,000=-£448,000
\]

as an estimated reduction in liability when the missing amount is unknown rather than necessarily abolished.

The absence of a change interval is therefore appropriate.

One could calculate a sampling SE for the partial total itself, but that would be a different estimand. The page consistently omits the change range in these ordinary cases.

### Edge case: the base itself contains a missing figure

Consider the following exact record arrays passed to `spreadOf`, with a two-entry book:

```js
const runs = [
  {
    scenario: { key: 'as_made' },
    records: [
      { answer: { redress_pence: null } },
      { answer: { redress_pence: 100 } }
    ]
  },
  {
    scenario: { key: 'alternative' },
    records: [
      { answer: { redress_pence: 500 } },
      { answer: { redress_pence: 100 } }
    ]
  }
];
```

The base contributions become `[0, 100]`.

The alternative has no nulls and the answering status is unchanged. Its calculated paired differences are therefore:

\[
[500,0].
\]

That yields a mean change of 250p and an SE of 250p.

The first difference is not actually known: the base amount is missing.

The alternative's `rowsFor` branch can nevertheless report a monetary change and a range.

The inconsistency arises because null amounts in the **alternative** prevent comparison, but null amounts in the **base** do not.

**Blocked:** Whether a valid browser shape can induce a null amount under the rules-as-made baseline depends on the missing `assess`. The record-level defect is established; browser reachability is not.

### Related inconsistency

`compareRuns` can set `comparable: true` for a scenario containing null amounts because `figureOf` converts null to zero. That field currently means comparable answering status, not comparable numerical results.

`rowsFor` supplies an additional guard for alternative null amounts. Consumers relying solely on `comparable` would not receive that protection.

### Smallest change

Require numerical figures on both sides before reporting a paired monetary change.

Use one shared comparison condition for `compareRuns`, `spreadOf`, `rowsFor` and `exactRows`, distinguishing at least:

- changed refusal or answer status;
- missing numerical amounts;
- fully comparable amounts.

For the base headline, make clear that its sampling margin applies only to the calculated partial total if base nulls are possible.

---

## 7. Medium — the generator has no evident fixed-count dependence, but its independence is an assumption

**File:** `book.mjs`, `streamFor`, `mulberry32`, `agreement`, `makeBook`.

### What the code says

```js
const rng = streamFor(seed, index);
```

The initial stream state is made from:

```js
let h = (Math.imul(seed >>> 0, 0x85ebca6b) ^ Math.imul(index + 1, 0x9e3779b9)) >>> 0;
```

and:

```js
return Array.from({ length: size }, (_, i) => agreement(seed, i, A));
```

### Exact input

```js
makeBook(2026, 4000, {})
```

compared with:

```js
makeBook(2026, 1000, {})
```

### What I checked

#### No planted fixed-position cases

There is no supplied code that makes, for example:

- every tenth agreement a zero-APR agreement;
- exactly 55% of each book PCP;
- the first 40 agreements voluntary terminations;
- exactly 3% of eligible agreements part settlements.

The word `planted` refers to randomly generated termination kinds, not a fixed grid of agreement positions.

For example:

```js
const ending = rng();
```

is used to select the ending category.

The inputs are sampled proportions, not quotas.

#### No shared random book-level draw

The common assumptions and dates are fixed parameters of the requested shape. They are not randomly drawn once per book and then inherited by all its agreements.

There is no evident depletion, sampling without replacement from a finite agreement list, running balance, shared borrower, or index-based allocation of cases.

Within-agreement dependencies, such as the relationship between credit, instalments and commission, are intentional. They do not themselves invalidate an SE calculated across agreements.

#### Pseudorandom stream qualification

The index and seed determine all agreement streams.

For a fixed seed and distinct indices within the supported sizes, multiplication by the odd index constant and the subsequent invertible mixing steps give distinct initial stream states. There is no obvious accidental reuse of identical stream seeds within a book.

However, every stream is a deterministic function of the same 32-bit master seed. It is not literally a collection of independently sampled random seeds.

The `mulberry32` state increment is also common to the streams:

```js
a = (a + 0x6d2b79f5) >>> 0;
```

Distinct initial states are not a proof of statistical independence.

### Direction of any departure

For contributions with identical marginal variance:

\[
\operatorname{Var}(\bar X)
=
\frac{\sigma^2}{n}
+
\frac{2}{n^2}\sum_{i<j}\operatorname{Cov}(X_i,X_j).
\]

- Positive aggregate covariance makes the true spread larger than the ordinary independent-draw SE.
- Negative aggregate covariance makes it smaller.
- Fixed quotas would generally remove some composition variability, but no such quotas are evident here.
- A common random book-level factor could increase spread substantially, but no such factor is evident here.

There is insufficient information to assign a direction to any residual pseudorandom-generator dependence for the actual redress outputs.

The default base empirical ratio of 1.056 gives no compelling evidence of a large generator defect. Sixty trials are not enough to infer a systematic 5.6% understatement.

### Important exact dependence between runs

The two example calls above share their first 1,000 agreements exactly.

Thus a rerun with a larger size and the same seed is **not** an independent second book.

For perfectly independent underlying draws with a shared prefix, comparing a 1,000-agreement mean against its enclosing 4,000-agreement mean has variance:

\[
\sigma^2(1/1000-1/4000),
\]

not the independent-book value:

\[
\sigma^2(1/1000+1/4000).
\]

The shared-prefix comparison has less spread.

### Smallest change

Retain the existing standard-error method as an ordinary Monte Carlo approximation. Do not claim exact independence or exact 95% calibration from the generator construction.

Use distinct seeds for empirical independent-run checks, and avoid treating nested same-seed runs as independent.

---

## 8. Medium — rounded counts and monetary figures visibly fail to reconcile

**Files:** `book-view.mjs`, `countText`, `answeredText`, `wholeText`, `rangeText`, `before2014`; `tool-output-as-rendered.txt`.

### What the code says

```js
return commas(sig(Math.round(value), 3));
```

and:

```js
const sig = (x, digits) => (x === 0 ? 0 : Number(x.toPrecision(digits)));
```

Amounts and changes are rounded separately from their underlying unrounded values.

### Exact inputs

Run A and Run B as supplied.

### Count discrepancies

#### Run A

> Of every 1,000 agreements, the rule answered 953 and refused 48

But:

\[
953+48=1,001.
\]

The reported figures are consistent with 3,810 answered and 190 refused in the original 4,000:

\[
3810/4=952.5\rightarrow953,
\]

\[
190/4=47.5\rightarrow48.
\]

Both half counts are rounded upwards.

#### Run B

> Of 120,000 agreements, the rule answered 114,000 and refused 5,700

But:

\[
114,000+5,700=119,700.
\]

Using the same underlying counts:

\[
3810\times30=114,300\rightarrow114,000,
\]

\[
190\times30=5,700.
\]

The apparent shortfall is 300 agreements.

This is a display problem, not evidence that agreements disappeared from the simulation.

### Monetary discrepancies

| Rendered amounts | Arithmetic using displayed figures | Displayed answer |
|---|---:|---:|
| Run A: base less CONRED 6 quashed | £962,000 − £514,000 = £448,000 | £447,000 before 2014 |
| Run A: base plus commission repayment change | £962,000 + £533,000 = £1,495,000 | £1,500,000 |
| Run A: base plus interest change | £962,000 + £313,000 = £1,275,000 | £1,270,000 |
| Run B: base less CONRED 6 quashed | £115m − £61.7m = £53.3m | £53.7m before 2014 |
| Run B: base plus high commission change | £115m − £38.5m = £76.5m | £76.9m |

These discrepancies can arise from independently rounding the exact underlying totals, differences and subtotals.

The supplied outputs are not sufficient to prove a pre-rounding monetary inconsistency.

### Range rounding

The rendered note says:

> Figures are rounded to 3 significant figures.

But `rangeText` explicitly uses:

```js
sig(pence / 100, 2)
```

and percentages are rounded to whole percentages.

The note is therefore not literally true of every displayed figure.

There is also an apparent scaling discrepancy:

\[
£49,000\times120=£5,880,000,
\]

whereas Run B displays £5,800,000.

This is possible under separate rounding. For instance, an unrounded Run A half-width of £48,600 would display as £49,000; multiplied by 120, it becomes £5,832,000, displayed as £5,800,000.

### Can rounding materially change coverage?

Yes. The theoretical probabilities in finding 1 apply to the underlying interval, not necessarily the interval inferred from independently rounded centre and half-width.

For example, £115 million rounded to three significant figures has a rounding increment of £1 million. Its rounding error can approach £500,000, against a displayed half-width of £5.8 million.

This does not overturn the main statistical finding but is another reason not to promise an exact coverage.

### Smallest change

For complementary counts, calculate one rounded count and derive the other by subtraction, displaying enough digits to preserve the total.

For Run A, one defensible presentation is:

> Approximately 952 answered and 48 refused per 1,000.

For Run B:

> Approximately 114,300 answered and 5,700 refused.

Alternatively, show the exact observed counts and the scaled refusal percentage.

For the monetary figures, replace the rounding note with:

> Amounts are rounded to three significant figures, sampling margins to two, and percentages to whole percentages. Totals and changes are rounded separately and may not add up exactly.

---

## 9. Medium — percentage changes and the 47% share do not inherit the displayed pound ranges

**Files:** `book-view.mjs`, `rowsFor`, `before2014`, `percentText`; `scenarios.mjs`, `percent`.

### What the code says

```js
const percent = (change, base) => (base === 0 ? null : Math.round((change / base) * 1e6) / 1e4);
```

and:

```js
const share = made.total_redress_pence === 0 ? null : (pence / made.total_redress_pence) * 100;
```

### Exact input

Published defaults, seed `2026`, size `4000`, scale blank.

The table says:

> -£321,000 (-33%)

with:

> give or take £31,000

And separately:

> £447,000 is on agreements made before 1 April 2014, 47% of it.

### What is wrong

The percentage changes are point estimates derived from the unrounded amounts. There is nothing inherently wrong with displaying them without their own intervals.

However, the range in such a scenario row is a range for the **pound change**, not:

- the scenario's resulting total;
- the percentage change;
- the percentage of the base attributable to an agreement class.

Dividing the pound margin by the displayed base is not generally a correct percentage margin because the base is itself random and correlated with the change.

For instance:

\[
£31,000/£962,000=3.22\%
\]

does not establish a ±3.22 percentage-point confidence interval around −33%.

### Is “47% of it” safe?

As a description of the observed sample, yes, subject to the meaning of the underlying subtotal.

The displayed rounded amounts give:

\[
447,000/962,000=46.47\%.
\]

That rounds to 46%, not 47%.

Nevertheless, the code calculates the percentage before rounding the amounts. An exact ratio above 46.5% is possible with amounts that display as £447,000 and £962,000.

For Run B:

\[
53.7/115=46.70
