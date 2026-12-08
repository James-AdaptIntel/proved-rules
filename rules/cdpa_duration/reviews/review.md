### Findings

#### 1. Foreign work with a living author and a fixed country-of-origin term can return `NotYetFixed{}` when the foreign term is already shorter than any possible UK term
- **Severity:** error
- **Where:** `MODEL.bend:172-179` (`Term.shorter`), `README.md:164-166` (Choice 7)
- **Finding:** When `uk_origin` is `False{}`, no author is a UK national, `origin_term` is `Some{x}`, and the UK term is `NotYetFixed{}` (because a known author is still living), `Term.shorter` always returns `NotYetFixed{}`. Under s.12(6), however, if the country of origin's fixed expiry year `x` is already earlier than the minimum possible UK term (at least `current_year + 70`, or even `made + 70`), `x` cannot exceed the UK period, so copyright expires at the end of `x`.
- **Evidence:** `MODEL.bend:176-177`:
  ```bend
  case Some{x} NotYetFixed{}:
    NotYetFixed{}
  ```
  Concrete facts: a non-UK work made in 2020 by a living non-UK author (`known_from = 2020`, `died = null`), where the country of origin grants a fixed 50-year term ending in 2070 (`origin_term = Some{2070n}`). Because the author was alive in 2020, the UK period under s.12(2) cannot end before 2090. `2070` does not exceed the UK period, so s.12(6) gives `2070`, but `duration` returns `NotYetFixed{}`. (Note: in `examples.json:95-98`, `origin_term` is `2120` for a work made in `2020`; there `NotYetFixed{}` is defensible because the author could die before 2050, making the UK term shorter than 2120.)
- **Suggested change:** Either pass a `reference_year` (the year in which the author is known to be living) and return `EndOfYear{x}` whenever `x <= reference_year + 70`, or at minimum document in Choice 7 that the model cannot determine whether `origin_term` is already below the living author's minimum possible UK term.
- **Confidence:** high

#### 2. Law 15 does not constrain `Term.shorter`: a broken model that expires all foreign works in year 0 AD passes every proof
- **Severity:** gap
- **Where:** `LAWS.bend:194-214` (`no_longer_than_at_home`, `never_longer_for_a_foreign_work`)
- **Finding:** Law 15 only asserts two upper bounds (`duration <= home_end` and `duration <= uk_duration`), never a lower bound or equality. In addition, no law in `LAWS.bend` constrains `Term.shorter` when `origin_term` is `None{}` or when `here` is `NotYetFixed{}`.
- **Evidence:** If `MODEL.bend:179` is changed from `EndOfYear{Nat.min(x, y)}` to `EndOfYear{0n}`, `no_longer_than_at_home` still holds (`0 <= home_end`), `never_longer_for_a_foreign_work` still holds (`0 <= y`), `later_death_never_shortens` still holds (`0 <= 0`), and all other laws either fix `uk_origin = True{}` or do not depend on `Term.shorter`. Similarly, changing `MODEL.bend:177` from `NotYetFixed{}` to `EndOfYear{x}` (contradicting Choice 7) still satisfies all 22 laws in `LAWS.bend`.
- **Suggested change:** Replace or supplement `no_longer_than_at_home` with an exact-value law: for a non-CG foreign work with `Authors.any_uk(authors) == False{}`, `origin_term == Some{home_end}`, and `Term.domestic(...) == EndOfYear{here_end}`, `duration(...) == EndOfYear{Nat.min(home_end, here_end)}`. Add laws covering `origin_term = None{}` and `Term.domestic(...) = NotYetFixed{}` (and add a `origin_term = null` foreign case to `examples.json`).
- **Confidence:** high

#### 3. Laws 9–13 are stated over the internal helper `M.Anonymous.end`, not `M.duration`
- **Severity:** gap
- **Where:** `LAWS.bend:142-175`, `README.md:46-47`, `README.md:90-94`
- **Finding:** Laws 9–13 in `LAWS.bend` are properties of `M.Anonymous.end` rather than `M.duration`. In `README.md:46-47`, the qualification "about a work from the United Kingdom that is not computer-generated" is explicitly limited to "Laws 1, 4, 7 and 8", leaving the reader to think Laws 9–13 apply to `duration` generally—which is false for computer-generated and foreign works.
- **Evidence:** `LAWS.bend:144`: `{M.Anonymous.end(made, None{}) == Nat.add(70n, made) : Nat}`, and similarly lines 152, 160, 168, 175. By contrast, `duration(Work{True{}, 2000n, None{}, True{}, None{}}, [])` is `EndOfYear{2050n}`, not `2070n`. Moreover, for `duration`, making a work available *later* (e.g. 2060 vs 2010) can shorten the term via Law 17 (`made = 2000`, `died = 2001`, `known_from = Some{2100n}`: `available = Some{2010}` gives `2080`, whereas `available = Some{2060}` gives `2071`).
- **Suggested change:** State Laws 9–13 directly over `M.duration` for a UK, non-computer-generated work of unknown authorship (i.e. `Authors.any_known_in_time(...) == False{}`), or state explicitly in the README that Laws 9–13 are about the anonymous-period calculation before s.12(4), (6), and (7).
- **Confidence:** high

#### 4. The README's claim that "every term ends on 31 December" is false for s.12(6) foreign works
- **Severity:** error
- **Where:** `README.md:147-149` (Choice 2), `MODEL.bend:9-10`
- **Finding:** The README states that "Every period runs 'from the end of the calendar year', so the model has no days or months. That every term ends on 31 December is built into the model's design, not proved." While subsections (2), (3), and (7) run from the end of the calendar year, subsection (6) imports "that to which the work is entitled in the country of origin", which need not end on 31 December.
- **Evidence:** `STATUTE.txt:28` (s.12(6)): "the duration of copyright is that to which the work is entitled in the country of origin, provided that does not exceed the period which would apply under subsections (2) to (5)." Some jurisdictions calculate certain terms from the exact date of publication or creation rather than the end of the calendar year.
- **Suggested change:** Qualify Choice 2 to note that only UK-calculated periods under subsections (2), (3), and (7) necessarily end on 31 December, and that modelling `origin_term` as a year-end is a simplification for s.12(6).
- **Confidence:** high

#### 5. Undisclosed modelling assumptions: `origin_term = None{}` and empty `authors` list
- **Severity:** gap
- **Where:** `MODEL.bend:172-175`, `MODEL.bend:101-104`, `MODEL.bend:137-140`, `README.md:176-184`
- **Finding:** Two inputs have silent default behaviours not disclosed in the README:
  1. For a foreign work, `origin_term = None{}` returns the full UK term (`here`). The model cannot distinguish "country of origin has not fixed an expiry date yet (e.g. life-based term with a living author, or perpetual copyright)" from "work has no copyright protection in its country of origin".
  2. For a non-computer-generated work, an empty author list `[]` is silently treated as a work of unknown authorship with no UK national (`any_known_in_time = False{}`, `any_uk = False{}`).
- **Evidence:** `MODEL.bend:174-175`: `case None{} _: here`. `MODEL.bend:103-104`: `case Nil{}: False{}`. `MODEL.bend:139-140`: `case Nil{}: False{}`. Neither is mentioned in `README.md`.
- **Suggested change:** Document both behaviours in `README.md` under "Facts the model takes as already decided", and consider giving `origin_term` a three-way type (`NoProtection{}`, `EndOfYear{year}`, `NotYetFixed{}`).
- **Confidence:** high

#### 6. Law 6 in the README contradicts Choice 8
- **Severity:** error
- **Where:** `README.md:73`, `README.md:167-170` (Choice 8), `LAWS.bend:106-113`
- **Finding:** Law 6 in the README states: "**An author whose identity is not known has no say:** when they died changes nothing." That first clause is false in the model: an unidentified author's `uk_national` field *does* have a say, because `Authors.any_uk` counts it and switches off s.12(6) for a foreign work (as Choice 8 explicitly explains).
- **Evidence:** `MODEL.bend:137-142` checks `Author.uk(a)` regardless of `known_from`. `LAWS.bend:106-113` only varies `life` (`one` vs `other`), keeping `uk` fixed.
- **Suggested change:** Reword Law 6 in `README.md:73` to: "**When an unidentified author died has no say:** changing their year of death changes nothing. (Their nationality still matters for foreign works: see Choice 8.)"
- **Confidence:** high

#### 7. Law 1 in `LAWS.bend` requires a "known in time" hypothesis that the README omits
- **Severity:** gap
- **Where:** `LAWS.bend:16-25`, `README.md:54-55`
- **Finding:** The README states Law 1 as "**One known author who has died:** copyright expires with the 70th year after the year of death." In `LAWS.bend:23`, however, `one_known_author` requires the hypothesis `Nat.is_le(known_from, M.Anonymous.end(made, available)) == True{}`—i.e., the author's identity must have become known *in time*.
- **Evidence:** `LAWS.bend:23`: `for h: {Nat.is_le(known_from, M.Anonymous.end(made, available)) == True{} : Bool}`. Without `h`, a single author with `known_from = Some{2070n}` for a work made in `1990` (never made available) gets `2060`, not `died + 70` (which is Law 8).
- **Suggested change:** Add "identified in time" to Law 1 in `README.md:54`, matching Law 4.
- **Confidence:** high

#### 8. Law 18's "before" case omits the second co-author rather than representing them as unidentified
- **Severity:** improvement
- **Where:** `LAWS.bend:248-254`, `examples.json:113-126`
- **Finding:** Law 18 is described as identifying a co-author late (`README.md:135-138`), but `one_known_coauthor_gives_2071` passes a one-author list (`[Author{Some{2000n}, Died{2001n}, True{}}]`) while `late_coauthor_gives_2120` passes a two-author list. By contrast, Law 17 keeps the same author list and changes `known_from` from `None{}` to `Some{2100n}`.
- **Evidence:** `LAWS.bend:249` vs `LAWS.bend:253`; `examples.json:115` vs `examples.json:121-124`. (Adding `Author{None{}, Died{2050n}, True{}}` to the "before" list produces the same `2071` result and accurately models the same joint work before and after the co-author is identified.)
- **Suggested change:** Include the unidentified co-author (`Author{None{}, Died{2050n}, True{}}`) in `one_known_coauthor_gives_2071` and in `examples.json:113-117`.
- **Confidence:** high

#### 9. No law bounds the term from above for multiple known UK authors
- **Severity:** gap
- **Where:** `LAWS.bend:57-101` (Laws 4 and 5)
- **Finding:** Law 4 proves only a *lower* bound (`70 + died <= duration`) for each known deceased author, and Law 5 (`earlier_death_adds_nothing`) applies only when the added author is *not* a UK national (`False{}`). There is no law stating that for a list of multiple known deceased UK authors, `duration` equals `70 + max(deaths)` rather than a larger year or `NotYetFixed{}`.
- **Evidence:** `LAWS.bend:67-70` uses `Term.no_longer(EndOfYear{Nat.add(70n, died)}, duration(...))`. `LAWS.bend:100` fixes `uk_national = False{}` on the added author.
- **Suggested change:** Add a law stating that for a UK, non-CG work with at least one author known in time and all known authors deceased, `duration` is no longer than `70 + max_death` (or equals `Term.after_death(Authors.last_death(authors))`).
- **Confidence:** high

#### 10. `build.sh` and `test_cdpa_duration_model.py` do not check `PROOF.bend` or pin `LAWS.bend` / `PROOF.bend`
- **Severity:** gap
- **Where:** `build.sh:6`, `test_cdpa_duration_model.py:23-35`
- **Finding:** `build.sh` runs `bend MODEL.bend --check-only` rather than `bend PROOF.bend`, so it will happily compile and re-pin `cdpa_duration.mjs.sha256` from a `MODEL.bend` that breaks the proofs. Likewise, `test_cdpa_duration_model.py` only checks the hashes of `MODEL.bend` and `cdpa_duration.mjs`, not `LAWS.bend` or `PROOF.bend`, and never invokes `bend`.
- **Evidence:** `build.sh:6-8`:
  ```bash
  bend MODEL.bend --check-only
  bend MODEL.bend -o cdpa_duration.mjs
  shasum -a 256 MODEL.bend cdpa_duration.mjs > cdpa_duration.mjs.sha256
  ```
- **Suggested change:** Run `bend PROOF.bend` (or `bend PROOF.bend --verdict`) inside `build.sh` before emitting `cdpa_duration.mjs`, and consider hashing `LAWS.bend`, `PROOF.bend`, and `NAT.bend` alongside `MODEL.bend`.
- **Confidence:** high

#### 11. Legal reading: s.10A co-authorship (songs) and Directive 2006/116/EC Article 1(3)
- **Severity:** improvement
- **Where:** `README.md:130-134` (Law 17), `README.md:171-174` (Choice 9)
- **Finding:** Two legal points could be sharper:
  1. **Directive 2006/116/EC Article 1(3):** The README notes that the Directive's trigger is "the author disclosing their identity" whereas s.12(4) says it "becomes known", but misses the key consequence: an author who *discloses* their identity is alive at the time, so life-plus-70 can never have expired before the disclosure. The backward-in-time expiry in Law 17 is specifically a consequence of the UK's broader "becomes known" wording allowing posthumous identification.
  2. **Songs (s.10A):** Choice 9 notes that s.10A(2) still treats music and words as two separate works, yet `MODEL.bend` forces them into a single `Work` record with one `made` year, one `available` year, one `uk_origin`, and one `origin_term`. If music and lyrics were created or first published in different years (or have different countries of origin), the model cannot represent them separately.
- **Evidence:** `README.md:130-134`, `README.md:171-174`, `MODEL.bend:37-38`.
- **Suggested change:** Add one sentence to Law 17 explaining why the Directive's "discloses" avoids backward-in-time expiry, and note in Choice 9 that the single-`Work` representation assumes music and lyrics share `made`, `available`, and `uk_origin`.
- **Confidence:** medium (on the Directive point, I am relying on general knowledge of Directive 2006/116/EC Art. 1(3) rather than a text included in the packet)

#### 12. Law 10 does not guard against `available < made`, and the "nine deliberate errors" check is unscripted
- **Severity:** improvement
- **Where:** `LAWS.bend:148-152`, `README.md:221-229`
- **Finding:** `made_available_in_time` (Law 10) has no `made <= first` hypothesis, so it formally requires `Anonymous.end(2000, Some{1990}) == 2060` (shorter than `made + 70`). Separately, the "nine deliberate errors" mutation check described in `README.md:221-229` has no script in the packet, so a reader cannot reproduce it.
- **Evidence:** `LAWS.bend:148-152` vs `LAWS.bend:164-168` (where Law 12 does include `Nat.is_le(made, first) == True{}`).
- **Suggested change:** Either add `Nat.is_le(made, first) == True{}` to Law 10 (and `Anonymous.end`), or note in `README.md:184` that Law 10 also assumes `made <= first`. Optionally include a small mutation-test script for the deliberate errors.
- **Confidence:** high

---

### Things I could not check

- **Execution of `bend`, `node`, and `pytest`:** I did not have a shell to run `bend PROOF.bend`, `bend PROOF.bend --verdict`, `node run_model.mjs examples.json`, or `pytest`, nor to inspect the emitted `cdpa_duration.mjs` or `cdpa_duration.mjs.sha256` (which are not in the packet).
- **Exact text of external statutory provisions and EU law:** `STATUTE.txt` contains only CDPA 1988 s.12. References to ss. 9(4), 9(5), 10, 10A, 15A, 178, S.I. 1995/3297, S.I. 2013/1782, and Directive 2006/116/EC Art. 1(3) were checked from legal knowledge rather than primary texts in the packet.
- **Bend 2 compiler semantics:** I relied on the packet's statement that the proofs pass both the Bend checker and its Lean-verified kernel; I did not independently verify Bend 2's `List.append(&2, ...)` or `+` erasure semantics.

---

### What is sound

- **Statutory quotations in `README.md`:** Every block quote and inline quote of s.12(2), (3), (4), (6), (7), (8)(a), and (8)(c) in `README.md` matches `STATUTE.txt` verbatim (aside from minor punctuation/formatting of inline sub-paragraphs).
- **Worked examples:** Every row of the `README.md` table (lines 203–219) and every case in `examples.json` (lines 4–126) is arithmetically consistent with `MODEL.bend` and with the stated reading of s.12 (subject to Finding 1's caveat on living-author foreign works if `origin_term` were earlier than `2090`, and Finding 8 on Law 18's "before" case).
- **Sentinel `Died{0n}` in `Author.counted_life` and `Authors.last_death`:** Using `Died{0n}` as the identity element for `Life.later` is safe inside `duration`, because `Authors.last_death` is only called when `Authors.any_known_in_time` is `True{}`, which guarantees at least one known author whose `Life` dominates `Died{0n}` (since `Nat >= 0`).
- **Proof completeness and hygiene:** All 22 `law` declarations in `LAWS.bend` have corresponding `def` proofs in `PROOF.bend`, and there is no `@unsafe` anywhere in `MODEL.bend`, `LAWS.bend`, `PROOF.bend`, or `NAT.bend`. The file line counts in `README.md:235-237` (221, 254, and 677 + 273 = 950) are exact.
- **Core interpretive honesty:** The README is clear about what is excluded (transitional provisions, Crown/Parliamentary copyright, other work types) and accurately flags Laws 17 and 18 as genuine consequences of a literal reading of s.12(4) and s.12(8)(a) that a court might resist.
