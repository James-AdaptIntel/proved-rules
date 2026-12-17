# Motor finance redress on a made-up book

This study runs the rule [`motor_finance_redress`](../../rules/motor_finance_redress/) on a made-up book of motor finance agreements. It runs the book once under the rules as made and once for each change: seven switches for points put to the Upper Tribunal in the challenges to the schemes, and several choices the rules leave open. It then reports how far each change moves the total. Every figure is the rule's own answer.

- `book.mjs` makes the book from stated assumptions.
- `run.mjs` runs it and writes `sensitivity.json` and `SENSITIVITY.md` (both generated: do not edit).
- `scenarios.mjs` holds the scenarios and the working of every figure from the rule's answers. It imports nothing, so it runs in a browser as it is; `run.mjs` and the page's tool on provedrules.com both use it, so for the same shape, seed and size they give the same figures to the penny (`tests/motor_book_browser.test.mjs` holds that).
- `shape.example.json` is an example of a described shape.

## Run it as published

```
node studies/motor_finance_book/run.mjs --size 10000 --seed 2026 --cores all
```

This writes over `sensitivity.json` and `SENSITIVITY.md` in this folder. `--out DIR` writes them elsewhere. `--render-only` writes `SENSITIVITY.md` again from the `sensitivity.json` already in the folder.

## Run a described shape

A shape is a JSON file that changes some of the book's assumptions. Anything it leaves out keeps the published assumption.

```
node studies/motor_finance_book/run.mjs --shape studies/motor_finance_book/shape.example.json --out ~/my-run --cores all
```

`--out` is required with `--shape`, and it cannot be this folder: the published study must not be overwritten. The shape is recorded in `sensitivity.json` under `book.shape`, and `SENSITIVITY.md` says in its first paragraph that this is a made-up book in a described shape, not any lender's book. Its list of assumptions is written from the shape, so it describes the book actually made. The file may carry `size` and `seed`; `--size` and `--seed` on the command line win.

Fields, all optional. Weights need not add up to 1. An unknown field, or a value outside its range, stops the run with a message that names it.

| Field | Meaning | Allowed |
|---|---|---|
| `pcp_share` | Share of PCP agreements; the rest are HP | 0 to 1 |
| `agreement_dates` | `{ "from", "to" }`, uniform by day | `YYYY-MM-DD`, within 2007-04-06 to 2024-11-01 |
| `agreement_years` | Year to weight, uniform by day within each year (kept within the schemes' span). Not with `agreement_dates` | years 2007 to 2024, weights 0 or more |
| `term_months` | Term to weight | terms 12 to 84 whole months |
| `credit_pounds` | `{ "min", "max" }`, uniform | whole pounds, 1,000 to 250,000 |
| `apr_percent` | `{ "min", "max", "zero_share" }`; `zero_share` is the share at 0% | 0 to 50 in steps of 0.1; 0 to 1 |
| `balloon_share_of_credit` | `{ "min", "max" }` for a PCP | 0 to 0.9 |
| `commission_share_of_charge` | `{ "min", "max" }` | 0 to 1 |
| `discretionary_commission_share` | Still only before 28 January 2021 | 0 to 1 |
| `tied_share`, `settled_early_share`, `voluntary_termination_share`, `repossession_share` | Shares of agreements; the last three must add up to 1 or less | 0 to 1 |

Where a narrow range leaves no whole pound for a balloon or a commission, the nearest whole pound above the minimum is used, so a balloon or commission can sit just over the maximum by under £1.

## Limits

- The agreements are made up. Nothing here describes any real lender's book, and how many agreements the rule answers is a property of the assumptions, not of real data.
- The assumptions are stated in `SENSITIVITY.md`. They are the caller's: a shape is a choice, not a finding.
- No lawyer has checked the model's reading of the rules.
- A run of a few thousand made-up agreements is a sample. The range the page on provedrules.com shows beside a figure is a range for the long-run average for the shape, not a forecast for any one book. An outside review of it, the measurements behind it and what was done with each finding are in [`reviews/sampling-range/`](reviews/sampling-range/).
- Four of the seven switches are illustrations of size and direction only, not predictions of what the Upper Tribunal will decide. On 15 December 2026 the FCA said it would no longer defend the challenges, so the Tribunal may never decide any of the seven (see the rule's page).
- Where rules are quashed, or a table has no value, the model gives no figure. That is not a figure of nothing, so the report shows how many agreements have no figure and does not show a fall.
