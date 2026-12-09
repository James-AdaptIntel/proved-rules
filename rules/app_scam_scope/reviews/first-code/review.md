```json
{
  "summary": "The formal claims in LAWS.bend leave M.tests (which produces outside_scope_because) completely unspecified, prove a credit-union claim law that still holds even if credit union payments are accepted into scope, and copy M.any_in_scope and M.any_reimbursable verbatim in their list helpers. In run_model.mjs, non-string grounds can throw uncaught TypeErrors via JSON.stringify instead of RangeError, validation ordering produces a factually false error when a pre-start payment carries before_7_october_2024 and materializes arbitrarily large sparse arrays before checking MOST_PAYMENTS, and year 0000 dates are accepted where test_model.py crashes. Finally, README.md miscounts the fourteen scope-exclusion claims as thirteen, examples.json omits five scope failures and two excluded firm types (preventing mutation checks on them), and test_model.py never checks the six accepted refusal-ground names against app_scam_reimbursement.",
  "findings": [
    {
      "file": "rule/MODEL.bend",
      "line": 133,
      "quote": "def tests(consumer: Bool, payment: Payment) -> Tests:",
      "claim": "None of the 76 laws in LAWS.bend mentions M.tests or M.Tests, leaving each payment's outside_scope_because output completely unproved.",
      "confidence": "high",
      "why": "run_model.mjs:245 emits outside_scope_because via trueNames(model['tests'](consumer, p)), using the record field names of type Tests (MODEL.bend:128) and the 14 positional booleans constructed in def tests (MODEL.bend:133-139). Unlike M.Codes—which has 10 field projections and 10 iff laws in LAWS.bend:553-722—M.Tests has zero projections and zero laws in LAWS.bend. Because Bend constructors and matches in MODEL.bend and PROOF.bend are positional, swapping field names in type Tests (for example sending_account_not_provided_to_a_service_user and receiving_account_not_provided_to_a_service_user) still passes bend PROOF.bend --verdict with no changes to LAWS.bend or PROOF.bend while returning the wrong outside_scope_because reason. Even in def tests, permuting any two expressions that map to the same CDRS code (not_in_uk/s_not_uk/r_not_uk for iv, or not_authorised/not_scam/controlled for vii) or to no code (not_holder, s_not_user, s_excluded, r_not_user, r_excluded) leaves every law in LAWS.bend mathematically true."
    },
    {
      "file": "rule/LAWS.bend",
      "line": 933,
      "quote": "# A Faster Payment into an account at a credit union: nothing in scope, and no code.\nlaw a_payment_into_a_credit_union_account_is_rejected_with_no_code:\n  {M.claim_codes(True{}, False{}, scam(M.Date{2025n, 3n, 3n}, M.Receiving{False{}, True{}, True{}, M.CreditUnion{}}, no_ground()) <> Nil{}) == none_given() : M.Codes}",
      "claim": "a_payment_into_a_credit_union_account_is_rejected_with_no_code does not check M.outcome and remains true even if credit union payments are accepted as in scope.",
      "confidence": "high",
      "why": "Both README.md:231 ('A Faster Payment into an account at a credit union: rejected with no code') and the law's name and comment state that the claim is rejected with nothing in scope. However, the law only asserts M.claim_codes(...) == none_given(). In MODEL.bend:257-265, codes_if_rejected returns no_codes() (which equals none_given()) not only when a claim is rejected with empty codes, but also when outcome is InScope{} (not rejected, going on to be assessed). Moreover, test_codes (MODEL.bend:194-197) ignores r_excluded, so every_code for this payment is no_codes() regardless of provider. If CreditUnion{} is mutated to not be excluded (as in mistakes.py:56-58), or if M.CreditUnion{} in this law is replaced by M.AnotherFirm{}, M.outcome becomes M.InScope{} yet this law still passes by {==}; it must also assert M.outcome(...) == M.NoPaymentInScope{}."
    },
    {
      "file": "rule/run_model.mjs",
      "line": 170,
      "quote": "    if (typeof ground !== 'string' || !Object.hasOwn(GROUNDS, ground)) {\n      refuse(`${name}[${i}] is ${JSON.stringify(ground)}, which is not a ground app_scam_reimbursement gives: use ${Object.keys(GROUNDS).join(', ')}`);\n    }",
      "claim": "groundsOf calls JSON.stringify(ground) when typeof ground !== 'string', throwing an uncaught TypeError instead of RangeError on BigInt or circular objects and formatting Symbol or function values as 'undefined'.",
      "confidence": "high",
      "why": "assess is exported for direct JavaScript callers (README.md:394) and its error contract is to refuse invalid inputs with RangeError (run_model.mjs:23-25, 284; test_model.py:818). When grounds_for_refusal contains a BigInt (e.g. [1n]) or a circular object, typeof ground !== 'string' is true and JSON.stringify(ground) executes before refuse(...), throwing a TypeError instead of RangeError. When ground is a Symbol or function, JSON.stringify returns undefined, producing the misleading message 'payments[0].grounds_for_refusal[0] is undefined'. Checking typeof ground !== 'string' and refusing before calling JSON.stringify avoids all non-string serialization failures."
    },
    {
      "file": "rule/run_model.mjs",
      "line": 167,
      "quote": "    if (ground === 'before_7_october_2024') {\n      refuse(`${name}[${i}] is before_7_october_2024: a payment given to app_scam_reimbursement is in scope, and so made on or after 7 October 2024, so that rule cannot have found before_7_october_2024 for it`);\n    }",
      "claim": "Because paymentOf validates groundsOf before assess checks in_scope, passing ['before_7_october_2024'] on a payment actually made before 7 October 2024 produces a factually false refusal message.",
      "confidence": "high",
      "why": "assess calls paymentOf (and therefore groundsOf at run_model.mjs:208) at run_model.mjs:224 before checking whether payments with grounds_for_refusal are in scope at run_model.mjs:227-233. If a caller forgets to filter out an out-of-scope payment with made_on: '2024-10-06', runs app_scam_reimbursement on it (which returns 'before_7_october_2024', as shown in test_model.py:708), and passes that ground back to assess, line 168 falsely tells the caller that payments[0] is in scope, was made on or after 7 October 2024, and could not have received before_7_october_2024—instead of reaching line 231 ('grounds_for_refusal is given for a payment that is not in scope: app_scam_reimbursement should be given only the payments in scope'). Since MODEL.bend:133-148 computes in_scope without looking at grounds, checking in_scope before calling groundsOf fixes the ordering."
    },
    {
      "file": "rule/run_model.mjs",
      "line": 221,
      "quote": "  const entries = each(input.payments, 'payments');\n  if (entries.length === 0) refuse('payments must list at least one payment');\n  if (entries.length > MOST_PAYMENTS) refuse(`payments must list no more than ${MOST_PAYMENTS} payments`);",
      "claim": "each(input.payments, 'payments') runs Array.from before checking MOST_PAYMENTS, allocating huge dense arrays on oversized or sparse inputs before the 1,000-item limit is checked.",
      "confidence": "high",
      "why": "each (run_model.mjs:76-79) immediately calls Array.from(value) before line 223 checks entries.length > MOST_PAYMENTS (1000). Passing a sparse array such as const a = []; a[100_000_000] = p; causes Array.from to allocate and populate 100,000,001 elements (risking out-of-memory failure or multi-second stalls) rather than immediately throwing RangeError('payments must list no more than 1000 payments'). The same unbounded Array.from runs in groundsOf (run_model.mjs:163) even though valid unique grounds have at most 6 entries."
    },
    {
      "file": "rule/run_model.mjs",
      "line": 52,
      "quote": "  const [year, month, day] = parts.slice(1).map(Number);\n  const real = new Date(Date.UTC(2000, month - 1, day));\n  real.setUTCFullYear(year);\n  if (real.getUTCFullYear() !== year || real.getUTCMonth() !== month - 1 || real.getUTCDate() !== day) {\n    refuse(`${name} is not a day of the calendar: ${value}`);",
      "claim": "date accepts year 0000 strings such as '0000-01-01', contradicting the Python reference implementation _by_hand in test_model.py which crashes on year 0.",
      "confidence": "high",
      "why": "For value = '0000-01-01', /^(\\d{4})-(\\d{2})-(\\d{2})$/ matches with year = 0, and JavaScript Date.prototype.setUTCFullYear(0) succeeds (representing 1 BC in ISO 8601), so assess accepts the payment and answers in_scope: false. By contrast, _failed_tests in test_model.py:161 calls datetime.date.fromisoformat(payment['made_on']), which rejects year 0 (Python MINYEAR is 1) with ValueError: year 0 is out of range. Neither _random_day (years 2000..2199, test_model.py:293-300) nor _spoilt (test_model.py:749) exercises year 0000."
    },
    {
      "file": "rule/LAWS.bend",
      "line": 85,
      "quote": "def in_scope_somewhere(+consumer: Bool, payments: +List<M.Payment>) -> Bool:",
      "claim": "The specification helpers in_scope_somewhere and reimbursable_somewhere in LAWS.bend are verbatim copies of M.any_in_scope and M.any_reimbursable in MODEL.bend rather than independent definitions.",
      "confidence": "high",
      "why": "in_scope_somewhere (LAWS.bend:85-90) and reimbursable_somewhere (LAWS.bend:92-97) have the exact same recursive Bool.or definitions as M.any_in_scope and M.any_reimbursable (MODEL.bend:219-231), and PROOF.bend:1039-1091 spends 50 lines proving those identical definitions equal despite claiming at line 1039 that LAWS.bend asks 'in its own words'. Any structural mistake in that fold would be shared if copied between the two, whereas LAWS.bend already defines followed (LAWS.bend:76-81, used at line 855) which can express existential membership as followed(before, p <> after) with M.in_scope(consumer, p) == True{} without duplicating the model's fold."
    },
    {
      "file": "rule/test_model.py",
      "line": 707,
      "quote": "process.stdout.write(JSON.stringify(days.map(day =>\n  run(claim(day)).payments[0].grounds_for_refusal.includes('before_7_october_2024'))));",
      "claim": "test_model.py invokes app_scam_reimbursement to check 'before_7_october_2024' (a ground this rule refuses), but never tests that the six accepted GROUNDS names match what app_scam_reimbursement actually emits.",
      "confidence": "high",
      "why": "README.md:85-87 instructs callers to pass grounds_for_refusal 'as app_scam_reimbursement returned them' directly into assess, and test_the_start_date_agrees_with_app_scam_reimbursement (test_model.py:692-725) already imports and runs REIMBURSEMENT_DIR / 'run_model.mjs'. Notice in _START_CHECK (test_model.py:699-701) that app_scam_reimbursement's input fields use different names (such as gross_negligence_shown and victim_party_to_fraud) from GROUNDS in run_model.mjs:106-113 (consumer_standard_of_caution, party_to_the_fraud, etc.), yet test_model.py never runs app_scam_reimbursement with those refusal conditions enabled to verify that its emitted grounds_for_refusal strings are accepted by run_model.mjs."
    },
    {
      "file": "rule/mistakes.py",
      "line": 56,
      "quote": "        \"a credit union not excluded\",",
      "claim": "Five of the fourteen scope failures and two of the three excluded providers are absent from both mistakes.py and examples.json, so mutations on those branches fail to change any worked example.",
      "confidence": "high",
      "why": "As README.md:479-480 states, every planted mistake is required both to be refused by the proofs and to change at least one worked example in examples.json. Across all 23 cases in examples.json, app_scam is always true, sending_account.held_in_the_uk is always true, provided_to_a_service_user is always true on both accounts, sending_account.provided_by is always 'another_firm', and neither 'municipal_bank' nor 'national_savings_bank' ever appears (nor is 'national_savings_bank' tested deterministically in test_each_failure_gives_the_code_the_readme_names at test_model.py:652-664). Consequently, plausible mistakes in MODEL.bend—such as returning False{} for MunicipalBank{} or NationalSavingsBank{} in excluded (lines 95-98), or omitting Bool.not(scam), Bool.not(s_uk), Bool.not(s_user), excluded(s_provider), or Bool.not(r_user) in tests (line 139)—do not change any worked example in examples.json."
    },
    {
      "file": "rule/README.md",
      "line": 205,
      "quote": "  and each account not held in the UK, not provided to a service user, or provided by an\n  excluded firm, and a receiving account the payer controls. Thirteen claims, one for each.",
      "claim": "README.md says there are 'Thirteen claims, one for each' payment scope exclusion, contradicting the fourteen features listed in that sentence and the fourteen exclusion laws in LAWS.bend.",
      "confidence": "high",
      "why": "The sentence lists 14 features (payer not a Consumer, before the start, not Faster Payments, not executed in the UK, not authorised, not an APP scam, sending account not held by the payer, 3 relevant-account tests on each of the 2 accounts = 6, plus receiving account controlled by the payer: 7 + 6 + 1 = 14). LAWS.bend:356-546 defines 14 corresponding laws, matching the 14 fields of Tests in MODEL.bend:128-129 and TESTS in test_model.py:45-61 ('# The fourteen tests of scope')."
    }
  ]
}
```
