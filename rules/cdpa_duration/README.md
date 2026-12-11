# How long does copyright last? Section 12 of the Copyright, Designs and Patents Act 1988

One section of UK statute written as a small program, with 18 statements about it checked
by machine. It covers literary, dramatic, musical and artistic works: a song, a novel, a
play, a painting.

**What the check means.** Each law holds for every set of facts the model accepts (any
years, any number of authors), not just for the examples. Laws 17 and 18 are the
exceptions: each is one worked case. Law 15 also carries one worked pair.

**What it does not mean.** It does not show that this is the right reading of the Act.
Turning a statute into logic is itself interpretation, so the choices made are listed
below. This is not legal advice, and it cannot tell you whether a real older work is in
copyright: the transitional provisions are not here.

## Run it

From this folder:

```bash
bend PROOF.bend
```

```bash
bend PROOF.bend --verdict
```

```bash
node run_model.mjs examples.json
```

The first checks every proof (0.4 s). The second rechecks them with a small checker that
has itself been proved correct in Lean, a theorem prover (1.1 s). The third prints the
worked examples (0.3 s). Measured 8 December 2026 on a Mac mini M2 with 8 GB. The first
`--verdict` on a machine also builds that checker, which has taken 24 to 70 s and about
900 MB, so run it once before showing anyone.

To show the checker refusing a wrong rule: change `70n` to `69n` in `MODEL.bend`, run
`bend PROOF.bend` (it reports `SOME PROOFS FAIL`), then undo the change.

## The laws

Wording is quoted from [legislation.gov.uk](https://www.legislation.gov.uk/ukpga/1988/48/section/12)
as read on 8 December 2026 (no outstanding amendments shown), under the
[Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
"Expires with 2070" means at the end of 31 December 2070. Laws 1, 4, 7 and 8 are about a
work from the United Kingdom that is not computer-generated. Laws 9 to 13 are about the
subsection (3) period on its own, before subsections (4), (6) and (7) have their say.

### Subsection (2): the ordinary rule

> Copyright expires at the end of the period of 70 years from the end of the calendar year
> in which the author dies, subject as follows.

1. **One known author, identified in time, who has died:** copyright expires with the
   70th year after the year of death. "In time" is explained under subsection (4) below.
2. **A later death never gives a shorter term.** A living author counts as the latest.
   Four things are proved.
   - The term subsections (2) to (5) and (8) give, before subsection (6) is applied, is
     never shorter with a later death. This holds for every work.
   - Nor is the final answer, for a computer-generated work, a work from the United Kingdom
     or a work with a UK author: wherever subsection (6) does not apply.
   - For every work, a later death never makes a dated answer earlier.
   - For every work, the only other thing it can do is put a date where there was none, and
     that date is the one the country of origin gives (law 15).

   Until 9 December 2026 this law said only "a later death never gives a shorter term", for
   every work, counting "no date yet" as longer than any date. That is no longer true of a
   foreign work's final answer, and the law was restated. See reading choice 7.

### Subsection (8)(a): joint authors and songs

> the reference in subsection (2) to the death of the author shall be construed (i) if the
> identity of all the authors is known, as a reference to the death of the last of them to
> die, and (ii) if the identity of one or more of the authors is known and the identity of
> one or more others is not, as a reference to the death of the last whose identity is
> known

3. **The order the authors are listed in makes no difference.**
4. **Once any author has been identified in time, the term is 70 years after the latest
   death among the authors whose identity is known:** never short of any of them, never
   past the latest, and with no end date while one of them is living.
5. **Adding an author who died no later than the last known author changes nothing**,
   provided the work already has an author identified in time, the added one is not a UK
   national, and the added death is no later than the year the work was made or than a
   death already recorded for a known author. All three conditions are needed: see reading
   choices 7 and 8. The third was added on 9 December 2026. It is not needed for a
   computer-generated work, a work from the United Kingdom or a work that already has a UK
   author, and that is proved as a second claim.
6. **When an author whose identity is not known died changes nothing.** Their nationality
   still counts for a work from abroad (reading choice 8).

### Subsections (3) and (4): unknown authorship

> (3) If the work is of unknown authorship, copyright expires (a) at the end of the period
> of 70 years from the end of the calendar year in which the work was made, or (b) if
> during that period the work is made available to the public, at the end of the period of
> 70 years from the end of the calendar year in which it is first so made available,
> subject as follows.
>
> (4) Subsection (2) applies if the identity of the author becomes known before the end of
> the period specified in paragraph (a) or (b) of subsection (3).

7. **If no author's identity became known in time,** the term runs from the work, not from
   anyone's death.
8. **Where there is one author, a name that surfaces after that period has run out changes
   nothing.** (With co-authors, see law 18.)
9. **Never made available:** 70 years from the year the work was made.
10. **Made available during those 70 years:** 70 years from the year it first was.
11. **Made available after they have run out:** nothing is revived.
12. **Making an anonymous work available never shortens its term, while it stays
    anonymous.** It can once the author is identified: take a work made in 2000 whose
    author died in 2001 and is identified in 2100. First made available in 2010, it expired
    with 2080, before the name surfaced. First made available in 2060, the name arrives in
    time and the work expired with 2071 (law 17).
13. **An anonymous work never gets more than 140 years** from the year it was made.

### Subsection (7): computer-generated works

> If the work is computer-generated the above provisions do not apply and copyright expires
> at the end of the period of 50 years from the end of the calendar year in which the work
> was made.

14. **A computer-generated work gets 50 years from the year it was made,** and nothing else
    about it matters.

### Subsections (6) and (8)(c): works from abroad

> (6) Where the country of origin of the work is not the United Kingdom and the author of
> the work is not a national of the United Kingdom, the duration of copyright is that to
> which the work is entitled in the country of origin, provided that does not exceed the
> period which would apply under subsections (2) to (5).
>
> (8)(c) the reference in subsection (6) to the author not being a national of the United
> Kingdom shall be construed as a reference to none of the authors being a national of the
> United Kingdom.

15. **A foreign work with no UK author, not computer-generated, gets the shorter of the
    two terms.**
    - Both countries have an end date: the earlier one.
    - A known author is living, so our term has no date yet: the home date applies if it is
      no later than 70 years after the year the work was made, or no later than 70 years
      after a death already recorded for a known author; otherwise no date yet.
    - The home date is never given on any other ground. Whenever it is the answer while a
      known author is living, it is no later than one of those two years, and our term
      cannot end before either.
    - One work both ways: made in 1990, protected at home until 2080, one author living.
      A co-author who died in 2025 gives 2080. A co-author who died in 2000 gives no date
      yet.
    - The home country gives no end date: the UK term.
    - It never gets longer than the same work would as a UK work.
16. **One UK national among the authors** and the shorter foreign term does not apply.

## Two results a drafter might not expect

Writing the section down exactly produced these. Both follow from the reading taken here.

17. **Finding out who wrote a work can end its copyright early, and backwards in time.** A
    work made in 2000 by an unknown author and first made available in 2060 is protected
    until the end of 2130. Suppose it is discovered in 2100 that the author died in 2001.
    Subsection (4) then says subsection (2) applies, and 70 years from 2001 ended with 2071,
    29 years before the discovery.

    Moving to life-plus-70 once the author is identified is deliberate: the EU directive on
    copyright term that these words implemented does the same (now Directive 2006/116/EC,
    Article 1(3), though its trigger is the author disclosing their identity, where
    subsection (4) says it "becomes known"). An author who discloses is alive when doing
    so, and life plus 70 cannot then have run out already; the backwards result needs the
    wider UK words, which also cover finding out after a death. What is open to argument is
    a term that ends before the discovery that produces it.
18. **A co-author identified late can bring a lapsed copyright back.** A work made in 2000
    by a known author who died in 2001, with a co-author nobody has identified, expires with
    2071. Identify that co-author in 2090, find they died in 2050, and it is protected until
    the end of 2120. A court might well hold that
    copyright which has expired stays expired.

## Which reading this takes

These are choices, and each could be made differently.

1. **Which text.** Section 12 as it stands since 31 December 2020. Earlier versions say
   *an EEA state* where subsection (6) now says "the United Kingdom", and copies with the
   old words are still in circulation.
2. **Years only.** The UK periods run "from the end of the calendar year", so the model
   has no days or months, and that those terms end on 31 December is built into its design,
   not proved. A term taken from the country of origin under subsection (6) need not end at
   a year end: treating it as one is a simplification.
3. **"during that period" and "before the end of the period"** include the whole of the
   period's last year. In subsection (4) "the period" is the one that applies: if
   publication extended it, there is longer to identify the author.
4. **Late co-authors (law 18).** In subsection (8)(a) "is known" is read as of whenever
   the question is asked, not as of the date copyright would otherwise have expired. So every
   author whose identity is known counts, however late it became known. (The time limit in
   subsection (4) does not help: a work with one author known from the start was never of
   unknown authorship.) Reading (8)(a) as unable to revive an expired copyright would
   remove law 18. This is the choice most worth a lawyer's view.
5. **Discovery works backwards (law 17).** Subsection (4) is applied as written, even where
   the life-plus-70 date it produces has already passed.
6. **Computer-generated comes first.** The words "the above provisions do not apply"
   include subsection (6), so a foreign computer-generated work gets 50 years here whatever its
   country of origin gives.
7. **"provided that does not exceed"** is read as "the shorter of the two". While a known
   author is living the UK term has no date, but there are years it cannot end before: 70
   years after the year the work was made, since that author was alive then, and 70 years
   after any death already recorded for a known author, since the last of them to die dies
   no earlier. A home date no later than one of those years is therefore the shorter one
   whatever happens, and the model gives it; a later home date gets "no date yet".

   The second of those years was added on 9 December 2026, after an outside review. Before
   then only the year made was used, and a foreign joint work made in 1990, protected at
   home until 2080, with one author living and a co-author who died in 2025, got no date
   yet, though the UK term cannot end before 2095. It now gets 2080.

   That change cost two laws their old wording. "No date yet" had been counted as longer
   than any date, and for a foreign work it is not that: it means only that the answer
   cannot be worked out from the facts given. Two cases show it. Take the same work with a
   co-author who died in 2000: no date yet. Record the co-author's death as 2025 instead, a
   later death, and the answer is 2080, a date where there was none. So law 2 as it stood
   ("a later death never gives a shorter term", for every work) is false of the final
   answer, and was restated. And take the work with its living author alone: no date yet.
   Add a known co-author, not a UK national, who died in 2025: 2080. So law 5 as it stood
   is false too, and gained its third condition. Law 15's "otherwise no date yet" gained
   the matching condition.

   The floor is still simple. That an author is alive today would put it later, so the
   model can say "no date yet" where a date could be worked out. It has no notion of today.
8. **"none of the authors"** in (8)(c) includes authors whose identity is not known. That is
   why law 5 needs its second condition: a UK co-author who died long ago does not move the
   date by dying, but does switch off the foreign limit. The first condition is needed
   because naming an author of an anonymous work changes which rule applies. The third is
   explained under reading choice 7.
9. **Songs.** Subsection (8) makes its changes "in relation to a work of joint authorship"
   or "a work of co-authorship" (music and words made to be used together, section 10A). So
   composer and lyricist are counted like joint authors: one date for music and words, set
   by the last to die, although section 10A(2) still treats them as two works. One record
   for the work also assumes the music and the words share the year made, the year made
   available and the country of origin.

## Facts the model takes as already decided

The hard questions in a real case are often here, and the model does not answer them:
whether an identity could be found "by reasonable inquiry" (section 9(5)); whether a work
was made available by an authorised act (subsection (5)); whether a work is
computer-generated, meaning "there is no human author" (section 178); an author's
nationality; the work's country of origin (section 15A) and the term that country gives.
An author with no year of death is treated as living. The model does not check that the
years are consistent with each other. Law 12 assumes a work is not made available before it
is made; law 10 is stated without that assumption and is only meaningful with it.

`run_model.mjs` checks the shape of the facts however it is called, on its own or through
the library: every fact present and no others, yes or no as `true` or `false`, every year a
whole number from 0 to 281474976710585 (the largest the built module can add 70 to), and
no more than 1000 authors. It refuses anything else with a `RangeError`. It does not refuse
years out of order. A literary, dramatic or musical work is made when it is recorded
(section 3(2)), by the author or by anyone else (section 3(3)), so a song performed in
public before it was written down is made available before it is made, and one written
down from dictation after its author died is made after the death.

Two inputs behave in ways worth knowing:

- No end date for the country of origin (`origin_term` empty) gives the full UK term. The
  model cannot say "the country of origin gives no protection at all".
- An empty list of authors is treated as unknown authorship with no UK national among them.

## What is left out

- Transitional provisions. The current section 12 took effect on 1 January 1996 (S.I.
  1995/3297); older works, and co-written songs affected by the 2013 changes, follow
  further rules. **Do not use this to date a real work.**
- Crown copyright, Parliamentary copyright and certain international organisations
  (subsection (9)).
- Sound recordings, films, broadcasts and typographical arrangements, which have their own
  sections.
- Whether copyright exists at all, who owns it, moral rights and performers' rights.

## Worked examples

`examples.json` holds them with answers worked out from the wording;
[`test_model.py`](test_model.py) runs them through the model. All are
invented works.

| Facts | Expires with |
|---|---|
| One author, died 2000 | 2070 |
| Author still living | no date yet |
| Song: composer died 1980, lyricist 2015 (either order) | 2085 |
| Unknown author, made 1990, never made available | 2060 |
| The same, first made available 2040 | 2110 |
| The same, first made available 2065 | 2060 |
| Made 1990, never made available, author (died 2050) identified in 2070 | 2060 |
| Two authors, one never identified; the known one died 2000 | 2070 |
| Computer-generated, made 2026 | 2076 |
| Foreign work, no UK author, protection at home ends 2050; author died 2000 | 2050 |
| The same with a UK co-author who died 1995 | 2070 |
| Foreign work protected at home until 2090; author died 2000 | 2070 |
| Foreign work, home country gives no end date; author died 2000 | 2070 |
| Foreign work made 2020, author living, protection at home ends 2070 | 2070 |
| Foreign work made 2020, author living, protection at home ends 2120 | no date yet |
| Foreign joint work made 1990, protection at home ends 2080; one author living, the other died 2025 | 2080 |
| The same, the other died 2000 | no date yet |
| The same, the other died 2025 and was never identified | no date yet |
| Made 2000, first made available 2010, author (died 2001) identified in 2100 | 2080 |
| Law 17, before and after the discovery | 2130, then 2071 |
| Law 18, before and after the discovery | 2071, then 2120 |

## Does the check catch mistakes?

```bash
python3 mutation_check.py rules/cdpa_duration
```

Run from the top of the library. The mistakes are listed in [`mistakes.py`](mistakes.py).

This puts fifteen deliberate errors into copies of the model, among them 69 years for 70,
the first joint author to die instead of the last, a UK co-author ignored, a foreign
term longer than ours and a recorded death that no longer holds the term up. It passes
only if the proof check refuses every one and each also changes at least one worked
example (15 of 15 on 9 December 2026). Each mistake also names the claim it is said to make false, and the check shows that
this claim's proof, checked on its own with only the proofs it rests on, is refused. That
shows the proof written for the claim no longer checks; that the claim is false, and not
only that its proof stopped fitting, is still a person's reading. This tests the laws, not the
reading: a mistake of interpretation written into both the model and the laws passes.

## Files

| File | What | Lines |
|---|---|---|
| `MODEL.bend` | The rule. Start here. | 268 |
| `LAWS.bend` | The 18 laws as 34 open claims: 28 hold for every case and 6 are about a single case. The human's file: proofs never change a claim. | 513 |
| `PROOF.bend` | The proofs. The arithmetic and Boolean lemmas they need are in `../../base/NAT.bend` and `../../base/BOOL.bend`, shared with the other rules. No `@unsafe`. | 1254 |
| `cdpa_duration.mjs`, `.sha256`, `build.sh` | The JavaScript module built from `MODEL.bend`, its pinned hashes, and the rebuild command. | |
| `run_model.mjs`, `examples.json`, `test_model.py` | Runner, worked examples, and the test that runs them. | |
| `mistakes.py` | The planted mistakes, which the library's `mutation_check.py` runs. | 70 |

Built with bend 2.0.41, Lean 4.34.0 and Node 26.

## Outside review

A second model, from a different maker, read the model, the laws and this page against the
statute. Its twelve findings, and what was done with each, are in
[`reviews/`](reviews/). The first is why a foreign work with
a living author can now get a date (reading choice 7). A later review of all five rules
raised one more: a death already recorded for a co-author also holds the UK term up. It
changed the model, and laws 2 and 5 were restated because of it; it is recorded there too.

## Challenges

[`challenges.json`](challenges.json) records every attempt to find fault with this rule and
what came of it: 14 so far, of which 14 led to a change and 0 left the rule as it was. To
make one, see
[CHALLENGE_PROMPT.md](../../CHALLENGE_PROMPT.md). A challenge needs a concrete case: the
facts, the answer this rule gives, the answer the source gives, and the words that say so.
