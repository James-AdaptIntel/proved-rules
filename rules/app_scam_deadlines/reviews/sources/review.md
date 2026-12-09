## Findings

### 1. Overclaim in README of what is proved for multiple requests
- **Severity:** error
- **Where:** `README.md`, under "What is proved → Stopping the clock"; `LAWS.bend`, `the_clock_is_stopped_while_any_request_stops_it`
- **Finding:** `README.md` states that it is proved that "With several requests, the clock is stopped on a day **exactly when** one of them stops it." `LAWS.bend` proves only one direction: if some request in the list stops the day, then `M.stopped` is `True`. It does not prove the converse (that if `M.stopped` is `True`, at least one request in the list stops the day, or that if no request stops it, `M.stopped` is `False`).
- **Evidence:** `LAWS.bend`:
  ```
  law the_clock_is_stopped_while_any_request_stops_it:
    for +date: M.Date
    for +before: +List<M.Pause>
    for +pause: M.Pause
    for +after: +List<M.Pause>
    for h: {M.stopped_by(date, pause) == True{} : Bool}
    {M.stopped(date, together(before, pause <> after)) == True{} : Bool}
  ```
  There is no corresponding law for the `False` case.
- **Suggested change:** Either add a converse law in `LAWS.bend` (e.g., if `M.stopped_by` is `False` for every element of `pauses`, then `M.stopped(date, pauses) == False{}`), or soften the README bullet to "With several requests, the clock is stopped on a day whenever any of them stops it."
- **Confidence:** high

---

### 2. Unqualified "one business day for each request" in Reading 3's alternative readings
- **Severity:** error
- **Where:** `README.md`, "Readings taken, and the other readings", item 3
- **Finding:** Reading 3 states that alternative reading (a) (neither request day nor answer day counted) "makes the time limit one business day later for each request" and alternative reading (b) (both counted) "makes it one business day earlier for each request answered on a later day." Both statements are false in common edge cases where the difference is zero: when the answer (for (a)) or request (for (b)) falls on a weekend or bank holiday, when a request is sent on the day of the report, when requests overlap or adjoin, or when the 35-business-day cap binds.
- **Evidence:** Take a claim reported on Thursday 3 April 2025 with a request sent on Saturday 5 April and answered on Sunday 13 April. Neither 5 April nor 13 April is a business day, so readings (a), (b) and the model all give the exact same time limit (Thursday 10 April 2025 — zero days' difference). Similarly, for two adjoining requests (7–9 April and 9–15 April), 9 April is already stopped by the second request under the model, so reading (a) adds zero days for the first request.
- **Suggested change:** Change "makes the time limit one business day later/earlier for each request" to "can make the time limit up to one business day later/earlier for each request" (matching the cautious phrasing already used in the opening warning and in `rule.json`'s `caution`).
- **Confidence:** high

---

### 3. Wrong rule number cited in `rule.json` for permitted "stop the clock" purposes
- **Severity:** error
- **Where:** `rule.json`, `not_covered[0]`
- **Finding:** `rule.json` cites `rule 4.5` for the permitted purposes for stopping the clock, whereas the six permitted reasons are set out in `rule 4.6`.
- **Evidence:** `rule.json`: `"whether a request for information was made for one of the purposes the rules allow (rule 4.5 and Specific Requirement 1, paragraph 5.4)"`. In `SCHEDULE_4.txt`, rule 4.5 states only the general power to pause when requesting further information; rule 4.6 lists the six reasons (`1.` to `6.`). `README.md` ("What is left out") correctly cites "the six purposes in rule 4.6".
- **Suggested change:** Change `rule 4.5` to `rule 4.6` (or `rules 4.5 and 4.6`) in `rule.json`.
- **Confidence:** high

---

### 4. Rule 4.14 omitted from the analysis of the five-business-day payment limit
- **Severity:** gap
- **Where:** `README.md`, "The rule in six steps" and "Readings taken, and the other readings", item 1; `MODEL.bend` comments
- **Finding:** Schedule 4 rule 4.14 (under the heading "Payment of the Reimbursable Amount to the Victim") is not cited anywhere in `README.md`, `MODEL.bend`, or `rule.json`. It is directly relevant to Reading 1 in two ways: it expressly uses "by no later than the end of the fifth Business day ... **following**" (strongly supporting not counting the starting day and treating payment on the fifth day as in time), but it measures the five days from "the notification of the reported FPS APP scam claim under clause 4.1" (which must be sent within two Business hours of the report) rather than from the victim's report itself.
- **Evidence:** `SCHEDULE_4.txt`, rule 4.14: `"it must credit the value of the Reimbursable Amount to the Relevant account from which the FPS APP scam payment(s) occurred by no later than the end of the fifth Business day (subject to any extension pursuant to clause 4.6 above) following the notification of the reported FPS APP scam claim under clause 4.1 above."` For a claim reported late on a Friday afternoon or on a weekend, the clause 4.1 notification (within two Business hours, where Business hours are 9am–5pm on a Business day) could fall on the following Monday, which under a literal reading of 4.14 would shift the five-day count by one business day compared to rule 3.3 and SR1 paragraph 5.1.
- **Suggested change:** Cite rule 4.14 in Reading 1 as supporting "following" and "by no later than the end of the fifth Business day", and note that the model follows rule 3.3 and SR1 paragraph 5.1 in counting from the day of the report rather than the clause 4.1 notification.
- **Confidence:** high

---

### 5. Minor inaccuracy in the count of general vs. worked-case laws in `README.md`
- **Severity:** improvement
- **Where:** `README.md`, "What is proved"
- **Finding:** `README.md` says "24 hold for every date, every list of bank holidays and every set of requests; 20 are particular dates worked through." In `LAWS.bend`, 24 laws are universally quantified, 18 are particular dates worked through (under `# Worked cases`), and 2 (`after_sunday_comes_monday` and `nought_is_no_day_found`) are ground facts about constants rather than particular dates worked through.
- **Evidence:** `LAWS.bend` has 44 `law` declarations: 24 with `for` quantifiers, 2 ground laws in the general sections (`after_sunday_comes_monday`, `nought_is_no_day_found`), and 18 ground laws under `# Worked cases`.
- **Suggested change:** Say "24 are general claims, 2 check fixed constants, and 18 are particular dates worked through" (or "26 general claims and 18 worked cases").
- **Confidence:** high

---

### 6. Incomplete cross-references in "What is left out"
- **Severity:** improvement
- **Where:** `README.md`, "What is left out"; `rule.json`, `not_covered[4]`
- **Finding:** Both files attribute "the opportunity to respond" solely to `rule 4.11` (whereas the three-business-day opportunity to respond is defined in `rule 4.2` and referenced in `4.3(1)`, `4.11`, `4.12`, `4.13`), and omit the two-business-hour initial notification period in `rule 4.1`.
- **Evidence:** `SCHEDULE_4.txt`, rule 4.1 ("within two Business hours of the FPS APP scam claim being reported") and rule 4.2 ("up to a maximum of three Business days after the reporting").
- **Suggested change:** Add `rule 4.1` (two business hours to notify the receiving firm of a reported claim) and cite `rules 4.2 and 4.11` for the opportunity to respond.
- **Confidence:** high

---

## Things I could not check
- `PROOF.bend`, `test_model.py`, `mutation_check.py`, `sources.json`, `challenges.json`, and `app_scam_deadlines.mjs` were not in the packet, so I could not check the proofs, the Python test suite, the mutation tests, or the SHA-256 hashes.
- I could not run `bend` or `node` to execute the model or tests.
- The Bank of England's CHAPS reimbursement rules are not in the packet, so I could not verify the statement in `README.md` and `rule.json` that CHAPS sets the same periods in the same clause numbers (with "bank or public holiday").
- The APP Fraud Reimbursement Best Practice Guide (referenced in Schedule 4) is not in the packet; it is possible (though not legally binding per Schedule 4, s. 12) that it contains operational guidance on whole-day vs. part-day counting for "stop the clock".

## What is sound
- **Core rule reading (items A, C, D, E, G):**
  - Not counting the day of the report (rule 3.3, 4.9, 4.14, SR1 5.1, 5.7) and not shifting weekend/out-of-hours reports to the next business day (consistent with rule 3.4 and SR1 5.3) are sound.
  - Taking the earlier of the fifth counted day and the 35th business day as the payment deadline, with the 35 days running regardless of pauses and capping payment via rule 4.9 + rule 4.13 (and SR1 5.7 + 5.8), is sound.
  - Stopping the clock whenever any request stops a day (`stopped` = disjunction of `stopped_by`) and resuming the five-day count without resetting it accurately implements rules 4.8 and 4.9(i) for overlapping, adjoining, and separate requests.
  - Counting the receiving firm's five business days from the day after notification without being moved by "stop the clock" accurately implements rule 5.7 (and 3.5).
- **The half-open pause reading (item B):** Treating `[requested_on, answered_on)` as stopped is a clean, defensible reading of the unresolved tension between SR1 5.5 (point-in-time pause) and the whole-day Business day definition, and the warning about it is placed prominently in `README.md` and `rule.json`.
- **Bank holidays (item F):** Treating a bank holiday in any part of the UK (England & Wales, Scotland, Northern Ireland) as a non-business day nationwide matches the definition of Business day in Schedule 4 (s. 10.4) and SR1 (s. 12.4). The Scottish and Northern Irish examples in `README.md` match `BANK_HOLIDAYS.txt`, and `examples.json`'s 2025 default list matches the union of the three divisions in `BANK_HOLIDAYS.txt`. The risk of omitting a bank holiday from the caller-supplied list is clearly stated.
- **Calendar arithmetic (item H):** `leap`, `month_length`, `before`, `eve`, `weekday`, and `tomorrow` in `MODEL.bend` are exact for all valid dates from 2000-01-01 to 2199-12-31, including the 2000 offset, 29 February in leap years, and 2100 not being a leap year.
- **Laws vs. README (item I):** Every other bullet under "What is proved" in `README.md` matches the formal statements in `LAWS.bend` without vacuous hypotheses, and "Not proved, and tested instead" accurately describes what is left to testing.
- **Worked examples (item J):** All 8 rows of the `README.md` table, both receiving-firm examples beneath it, and 13 cases in `examples.json` (including 7 Oct 2024, 10 Jul 2025 NI holiday, 24 Feb 2028 leap year, and two sequential requests) were recounted by hand against `BANK_HOLIDAYS.txt` and all dates and days of the week match.
