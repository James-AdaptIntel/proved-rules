[← Back to README](../README.md)

# Studies and benchmarks

Multi-core whole-book studies and throughput benchmarks built on the proved rule modules.

| Study | Rule | What it measures | Runner |
|---|---|---|---|
| [UK MiFIR & FCA MAR 14 blotter audit](mifir_blotter/README.md) | [`uk_transaction_reporting_scope`](../rules/uk_transaction_reporting_scope/) | 4-panel reconciliation, PS26/15 relief, 3 April 2028 cutover, and 9-reading sensitivity on a 31-column blotter CSV or 10,000-trade synthetic book | [`mifir_blotter/run.mjs`](mifir_blotter/run.mjs) |
| [FCA FIRDS UK underlying exposure (`2026-12-12`)](firds_uk_underlying_001/README.md) ([Zenodo DOI ↗](https://doi.org/10.5281/zenodo.25153156) · [SSRN ↗](https://ssrn.com/abstract=7821958)) | [`uk_transaction_reporting_scope`](../rules/uk_transaction_reporting_scope/) | 5.14M-record FCA FIRDS + ISO MIC venue graph, `64,584` decomposition, `478,111` active UK-venue underlying funnel, Bend 2 insufficiency proof, and 60-scenario counterfactuals | [`firds_uk_underlying_001/scripts/firds_verify.py`](firds_uk_underlying_001/scripts/firds_verify.py) |
| [Motor finance redress sensitivity](motor_finance_book/SENSITIVITY.md) | [`motor_finance_redress`](../rules/motor_finance_redress/) | 10,000-agreement CONRED 5 & 6 synthetic book across Upper Tribunal switches and payment-schedule choices | [`motor_finance_book/run.mjs`](motor_finance_book/run.mjs) |
| [Rule throughput benchmarks](speed/speed.json) | 8 benchmarked rules | Single-vCPU and 32-vCPU batch throughput on synthetic normalised JSONL inputs (`lib/batch.mjs` + `parallel.mjs`) | [`speed/speed.mjs`](speed/speed.mjs) |
