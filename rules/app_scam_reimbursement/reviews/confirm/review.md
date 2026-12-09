### Findings

1. **Severity:** gap  
   **Where:** `REVIEW_RECORD.md` (Code audit, finding 4) and `test_check_quotations.py`  
   **Finding:** `REVIEW_RECORD.md` states that the three quotation-checker changes (the 600-character ellipsis limit, the web-address requirement, and the download size limit) were added "each with a test", but `test_check_quotations.py` has no test for the download size limit (`LARGEST_SOURCE`).  
   **Evidence:** `check_quotations.py` enforces `LARGEST_SOURCE = 64 * 1024 * 1024` in `download` (`content = response.read(LARGEST_SOURCE + 1)`), and `test_check_quotations.py` tests the ellipsis limit (`test_ellipsis_does_not_join_passages_far_apart`, `test_ellipsis_tries_a_later_start`) and the URL scheme (`test_a_source_must_have_a_web_address`), but its only download tests (`test_download` and `test_download_failure_is_reported`) never return more than `LARGEST_SOURCE` bytes.  
   **Suggested change:** Add a test in `test_check_quotations.py` that monkeypatches `LARGEST_SOURCE` to a small value (e.g. `10`) and `urlopen` to return `11` bytes, asserting exit code `1` and `"more than 10 bytes"` in stdout.  
   **Confidence:** high

2. **Severity:** gap  
   **Where:** `rule.json` (`input.properties.payments`)  
   **Finding:** The 1,000-payment limit enforced by `run_model.mjs` (`MOST_PAYMENTS = 1000`) is stated in `payments.description`, but `maxItems: 1000` is missing from the JSON Schema for `payments`.  
   **Evidence:** `rule.json` specifies `"minItems": 1` on `payments` and `"maximum": 281474976710655` on every integer field, so a schema-validating caller or tool reading `rule.json` will not see the upper bound on `payments` programmatically.  
   **Suggested change:** Add `"maxItems": 1000` beside `"minItems": 1` in `rule.json` under `input.properties.payments`.  
   **Confidence:** high

### Particular points (no errors found)

- **D.1 (`excess_over_the_limit_on`):** `MODEL.bend` lines 474–479 return `False{}` on any linked claim and delegate to `excess_over_the_limit` otherwise; the two new laws in `LAWS.bend` match `README.md`; `run_model.mjs` line 181 passes the model's result through unchanged.
- **D.2 (`LARGEST` and `MOST_PAYMENTS`):** Every amount field in `run_model.mjs` (including `earlier_linked_claims.*`, `recovered_funds.amount_pence`, `paid_to_victim_pence`, and `claimed_from_receiving_firms_pence[*].claimed_pence`) is checked by `whole` against `LARGEST = 281474976710655`. Nothing is refused that `README.md` or `rule.json` says is answered.
- **D.3 (New planted mistakes and "refused"):** Each of the three new mutants in `mutation_check.py` makes its named claim false (`barred=False, maximum_excess=0n, chosen=1n` for the linked-claim warning; `months_after_november=0n, day=1n` for the 2025 start; `recovered=2n` for half to the sending firm before payment). The updated `refused` check requires `returncode != 0`, no `"ALL PROOFS CHECK"` in stdout, and both `"SOME PROOFS FAIL"` and `"Location:"` in stderr, so a missing file or crash without a named proof failure does not count as refused.
- **D.4 (`follow` and `find` in `check_quotations.py`):** `limit = start + MOST_LEFT_OUT + len(parts[0])` allows `position - start <= MOST_LEFT_OUT` exactly between every two consecutive parts, with backtracking over all matches of `parts[0]` and each subsequent part.
- **D.5 (Worked examples):** Both "Linked claim: the firm entered a £150 excess on it" and "A very large claim over three firms, to the penny" (including `8,490,000 × 166,666,666,667 / 1,000,000,000,002 = 1,415,000` exactly) recompute to the exact figures in `examples.json`.
- **Counts in `README.md`:** 157 claims in `LAWS.bend` (115 general + 42 particular), 70 worked examples in `examples.json`, and 66 planted mistakes in `mutation_check.py` all match the files.

### Confirmed

- **Sources 1 / Code 1 (warning on a linked claim):** Traced in `MODEL.bend` (lines 474–479), `LAWS.bend` (two new laws), `run_model.mjs` (line 181), `mutation_check.py`, `examples.json`, `README.md`, and `rule.json`; all right.
- **Sources 2 (working a penny out):** Recomputed and confirmed in `examples.json` ("A very large claim over three firms, to the penny").
- **Sources 3 (worked example renamed):** Confirmed in `examples.json` ("The firm's own figures beside the rules': the payment short, the claim over").
- **Sources 4 (money recovered with a second firm owing nothing, kept):** Reason is sound and accurately stated in `README.md` and `rule.json`.
- **Code 2 (amounts above `LARGEST`):** Confirmed across all nine amount fields in `run_model.mjs` and in `test_model.py`, `README.md`, and `rule.json`.
- **Code 3 (tests repeating the linked-claim warning bug):** Confirmed fixed in `_by_hand` and checked in `test_what_the_proofs_say_holds_on_random_claims` in `test_model.py`.
- **Code 4 (quotation checker, taken in part):** Ellipsis limit, URL scheme check, and download size limit confirmed in `check_quotations.py`; reason for not restricting search to the cited source is sound. (Missing test for download size limit noted as finding 1.)
- **Code 5 (1,000-payment limit):** Confirmed in `run_model.mjs`, `test_model.py`, `README.md`, and `rule.json` description. (Missing `maxItems` noted as finding 2.)
- **Code 6 (refusals and odd labels):** Confirmed in `_REFUSES` and `test_a_thousand_payments_and_odd_labels_are_answered` in `test_model.py`.
- **Code 8 (linked-claims test lowering the maximum):** Confirmed in `test_linked_claims_stay_within_one_maximum_and_one_excess` in `test_model.py`.
- **Code 9 (new planted mistakes and stricter "refused"):** Confirmed in `mutation_check.py`; reason for not mutating the wrapper is sound.

### Things I could not check

- `build.sh` (Code audit finding 7) is not in the packet, so the added note could not be verified.
- `challenges.json` is not in the packet, so the count "45 challenges: 42 changed, 3 held" in `README.md` could not be verified.
- `PROOF.bend`, `app_scam_reimbursement.mjs`, and `app_scam_reimbursement.mjs.sha256` are not in the packet, and nothing was executed.
