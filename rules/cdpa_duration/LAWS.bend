# The laws of section 12, stated over MODEL.bend. Each is an open claim here; PROOF.bend
# fills every one, and `bend PROOF.bend` is the gate. The plain-words reading of each law,
# beside the statutory wording, is in README.md, "The laws".
#
# The periods (70, 50 and 140 years) are written out here as numbers, not borrowed from
# the model, so that a wrong number in the model cannot carry its own law with it.
#
# A work is Work{computer_generated, made, available, uk_origin, origin_term}. Where a law
# needs a fact about the case, it is a named hypothesis (a `for h...` line).

import Base
import ./MODEL.bend as M

# "Every author whose identity is known has died, in year `by` or earlier." Written here,
# not borrowed from the model, for law 4.
def known_author_died_by(a: M.Author, by: Nat) -> Bool:
  match a:
    case M.Author{known_from, life, uk}:
      match known_from life:
        case None{} _:
          True{}
        case Some{year} M.Died{died}:
          Nat.is_le(died, by)
        case Some{year} M.Living{}:
          False{}

def all_known_authors_died_by(authors: +List<M.Author>, +by: Nat) -> Bool:
  match authors:
    case Nil{}:
      True{}
    case a <> rest:
      Bool.and(known_author_died_by(a, by), all_known_authors_died_by(rest, by))

# "Where both answers are dates, the second is no earlier than the first." For law 2.
def no_earlier_where_both_are_dates(before: M.Term, after: M.Term) -> Bool:
  match before after:
    case M.EndOfYear{x} M.EndOfYear{y}:
      Nat.is_le(x, y)
    case M.EndOfYear{x} M.NotYetFixed{}:
      True{}
    case M.NotYetFixed{} _:
      True{}

def is_the_home_date(origin_term: +Maybe<Nat>, year: Nat) -> Bool:
  match origin_term:
    case None{}:
      False{}
    case Some{home}:
      Nat.is_eq(home, year)

# "If there was no date before and there is one now, it is the date the country of origin
# gives." For law 2.
def a_new_date_is_the_home_date(origin_term: +Maybe<Nat>, before: M.Term, after: M.Term) -> Bool:
  match before after:
    case M.NotYetFixed{} M.EndOfYear{y}:
      is_the_home_date(origin_term, y)
    case M.NotYetFixed{} M.NotYetFixed{}:
      True{}
    case M.EndOfYear{x} _:
      True{}

# "An author whose identity is known is recorded as dying in `year` or later." For law 5.
def known_author_died_in_or_after(a: M.Author, year: Nat) -> Bool:
  match a:
    case M.Author{known_from, life, uk}:
      match known_from life:
        case None{} _:
          False{}
        case Some{known} M.Died{died}:
          Nat.is_le(year, died)
        case Some{known} M.Living{}:
          False{}

def some_known_author_died_in_or_after(authors: +List<M.Author>, +year: Nat) -> Bool:
  match authors:
    case Nil{}:
      False{}
    case a <> rest:
      Bool.or(known_author_died_in_or_after(a, year), some_known_author_died_in_or_after(rest, year))

# "An author whose identity is known is recorded as dying no more than 70 years before
# `year`." The term here cannot end before 70 years after such a death. For law 15.
def known_author_died_within_70_years_before(a: M.Author, year: Nat) -> Bool:
  match a:
    case M.Author{known_from, life, uk}:
      match known_from life:
        case None{} _:
          False{}
        case Some{known} M.Died{died}:
          Nat.is_le(year, Nat.add(70n, died))
        case Some{known} M.Living{}:
          False{}

def a_recorded_death_is_within_70_years_before(authors: +List<M.Author>, +year: Nat) -> Bool:
  match authors:
    case Nil{}:
      False{}
    case a <> rest:
      Bool.or(known_author_died_within_70_years_before(a, year), a_recorded_death_is_within_70_years_before(rest, year))

# Law 1, s.12(2). One known author who has died: 70 years from the end of that year.

law one_known_author:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +origin_term: +Maybe<Nat>
  for +known_from: Nat
  for +died: Nat
  for +uk: Bool
  for h: {Nat.is_le(known_from, M.Anonymous.end(made, available)) == True{} : Bool}
  {M.duration(M.Work{False{}, made, available, True{}, origin_term}, [M.Author{Some{known_from}, M.Died{died}, uk}])
    == M.EndOfYear{Nat.add(70n, died)} : M.Term}

# Law 2, s.12(2). A later death never gives a shorter term. Four claims.
#
# The term subsections (2) to (5) and (8) give, before the country-of-origin rule, is never
# shorter with a later death: for every work.

law later_death_never_shortens_the_uk_term:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +prefix: +List<M.Author>
  for +known_from: +Maybe<Nat>
  for +uk: Bool
  for +earlier: M.Life
  for +later: M.Life
  for +rest: +List<M.Author>
  for h: {M.Life.no_later(earlier, later) == True{} : Bool}
  {M.Term.no_longer(
     M.Term.domestic(made, available, List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)),
     M.Term.domestic(made, available, List.append(&2, M.Author, prefix, M.Author{known_from, later, uk} <> rest))) == True{} : Bool}

# Nor is the final answer, for a computer-generated work, a work from the United Kingdom or
# a work with a United Kingdom author: wherever the country-of-origin rule does not apply.

law later_death_never_shortens:
  for +cg: Bool
  for +made: Nat
  for +available: +Maybe<Nat>
  for +uk_origin: Bool
  for +origin_term: +Maybe<Nat>
  for +prefix: +List<M.Author>
  for +known_from: +Maybe<Nat>
  for +uk: Bool
  for +earlier: M.Life
  for +later: M.Life
  for +rest: +List<M.Author>
  for h: {M.Life.no_later(earlier, later) == True{} : Bool}
  for hh: {Bool.or(cg, Bool.or(uk_origin, M.Authors.any_uk(List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)))) == True{} : Bool}
  {M.Term.no_longer(
     M.duration(M.Work{cg, made, available, uk_origin, origin_term}, List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)),
     M.duration(M.Work{cg, made, available, uk_origin, origin_term}, List.append(&2, M.Author, prefix, M.Author{known_from, later, uk} <> rest))) == True{} : Bool}

# Where the country-of-origin rule does apply, "no date yet" means only that the answer
# cannot be worked out from the facts given, and a death recorded later can settle it. So
# for every work: a later death never makes a dated answer earlier ...

law later_death_never_makes_a_date_earlier:
  for +work: M.Work
  for +prefix: +List<M.Author>
  for +known_from: +Maybe<Nat>
  for +uk: Bool
  for +earlier: M.Life
  for +later: M.Life
  for +rest: +List<M.Author>
  for h: {M.Life.no_later(earlier, later) == True{} : Bool}
  {no_earlier_where_both_are_dates(
     M.duration(work, List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)),
     M.duration(work, List.append(&2, M.Author, prefix, M.Author{known_from, later, uk} <> rest))) == True{} : Bool}

# ... and the only date it can put where there was none is the country of origin's own.

law later_death_gives_a_new_date_only_from_the_home_country:
  for +cg: Bool
  for +made: Nat
  for +available: +Maybe<Nat>
  for +uk_origin: Bool
  for +origin_term: +Maybe<Nat>
  for +prefix: +List<M.Author>
  for +known_from: +Maybe<Nat>
  for +uk: Bool
  for +earlier: M.Life
  for +later: M.Life
  for +rest: +List<M.Author>
  for h: {M.Life.no_later(earlier, later) == True{} : Bool}
  {a_new_date_is_the_home_date(origin_term,
     M.duration(M.Work{cg, made, available, uk_origin, origin_term}, List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)),
     M.duration(M.Work{cg, made, available, uk_origin, origin_term}, List.append(&2, M.Author, prefix, M.Author{known_from, later, uk} <> rest))) == True{} : Bool}

# Law 3, s.10(3) and s.12(8). The order the authors are listed in makes no difference:
# swapping any two neighbours, anywhere in the list, leaves the term unchanged.

law author_order_irrelevant:
  for +work: M.Work
  for +prefix: +List<M.Author>
  for +a: M.Author
  for +b: M.Author
  for +rest: +List<M.Author>
  {M.duration(work, List.append(&2, M.Author, prefix, a <> b <> rest))
    == M.duration(work, List.append(&2, M.Author, prefix, b <> a <> rest)) : M.Term}

# Law 4, s.12(8)(a). The term is 70 years after the latest death among the authors whose
# identity is known: never short of any one of them, never past the latest. While one of
# them is living no year is fixed.

law covers_every_known_author:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +origin_term: +Maybe<Nat>
  for +prefix: +List<M.Author>
  for +known_from: Nat
  for +died: Nat
  for +uk: Bool
  for +rest: +List<M.Author>
  for h: {M.Authors.any_known_in_time(List.append(&2, M.Author, prefix, M.Author{Some{known_from}, M.Died{died}, uk} <> rest), M.Anonymous.end(made, available)) == True{} : Bool}
  {M.Term.no_longer(
     M.EndOfYear{Nat.add(70n, died)},
     M.duration(M.Work{False{}, made, available, True{}, origin_term},
       List.append(&2, M.Author, prefix, M.Author{Some{known_from}, M.Died{died}, uk} <> rest))) == True{} : Bool}

law no_later_than_the_last_known_death:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +origin_term: +Maybe<Nat>
  for +by: Nat
  for +authors: +List<M.Author>
  for hk: {M.Authors.any_known_in_time(authors, M.Anonymous.end(made, available)) == True{} : Bool}
  for hd: {all_known_authors_died_by(authors, by) == True{} : Bool}
  {M.Term.no_longer(
     M.duration(M.Work{False{}, made, available, True{}, origin_term}, authors),
     M.EndOfYear{Nat.add(70n, by)}) == True{} : Bool}

law living_known_author_leaves_it_open:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +origin_term: +Maybe<Nat>
  for +prefix: +List<M.Author>
  for +known_from: Nat
  for +uk: Bool
  for +rest: +List<M.Author>
  for h: {M.Authors.any_known_in_time(List.append(&2, M.Author, prefix, M.Author{Some{known_from}, M.Living{}, uk} <> rest), M.Anonymous.end(made, available)) == True{} : Bool}
  {M.duration(M.Work{False{}, made, available, True{}, origin_term},
     List.append(&2, M.Author, prefix, M.Author{Some{known_from}, M.Living{}, uk} <> rest))
    == M.NotYetFixed{} : M.Term}

# Law 5, s.12(8)(a). Adding an author who died no later than the last known author changes
# nothing. Three conditions, all needed: the work already has an author known in time; the
# added author is not a United Kingdom national (one would switch off s.12(6)); and the
# added death is no later than the year the work was made or than a death already recorded
# for a known author. The third is needed while a known author is living: a later recorded
# death is a later year the term here cannot end before, and can settle a foreign work's
# date (law 15).

law earlier_death_adds_nothing:
  for +cg: Bool
  for +made: Nat
  for +available: +Maybe<Nat>
  for +uk_origin: Bool
  for +origin_term: +Maybe<Nat>
  for +known_from: +Maybe<Nat>
  for +died: Nat
  for +authors: +List<M.Author>
  for hk: {M.Authors.any_known_in_time(authors, M.Anonymous.end(made, available)) == True{} : Bool}
  for hd: {M.Life.no_later(M.Died{died}, M.Authors.last_death(authors)) == True{} : Bool}
  for hf: {Bool.or(Nat.is_le(died, made), some_known_author_died_in_or_after(authors, died)) == True{} : Bool}
  {M.duration(M.Work{cg, made, available, uk_origin, origin_term}, M.Author{known_from, M.Died{died}, False{}} <> authors)
    == M.duration(M.Work{cg, made, available, uk_origin, origin_term}, authors) : M.Term}

# The third condition is not needed for a computer-generated work, a work from the United
# Kingdom or a work that already has a United Kingdom author: there the country-of-origin
# rule does not apply.

law earlier_death_adds_nothing_without_the_foreign_limit:
  for +cg: Bool
  for +made: Nat
  for +available: +Maybe<Nat>
  for +uk_origin: Bool
  for +origin_term: +Maybe<Nat>
  for +known_from: +Maybe<Nat>
  for +died: Nat
  for +authors: +List<M.Author>
  for hk: {M.Authors.any_known_in_time(authors, M.Anonymous.end(made, available)) == True{} : Bool}
  for hd: {M.Life.no_later(M.Died{died}, M.Authors.last_death(authors)) == True{} : Bool}
  for hh: {Bool.or(cg, Bool.or(uk_origin, M.Authors.any_uk(authors))) == True{} : Bool}
  {M.duration(M.Work{cg, made, available, uk_origin, origin_term}, M.Author{known_from, M.Died{died}, False{}} <> authors)
    == M.duration(M.Work{cg, made, available, uk_origin, origin_term}, authors) : M.Term}

# Law 6, s.12(8)(a)(ii). An author whose identity is not known has no say: changing when
# they died changes nothing.

law unidentified_death_is_ignored:
  for +work: M.Work
  for +one: M.Life
  for +other: M.Life
  for +uk: Bool
  for +authors: +List<M.Author>
  {M.duration(work, M.Author{None{}, one, uk} <> authors)
    == M.duration(work, M.Author{None{}, other, uk} <> authors) : M.Term}

# Law 7, s.12(3) and (4). If nobody's identity became known in time, the term runs from
# the work, whoever the authors were and whenever they died.

law unknown_authorship_runs_from_the_work:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +origin_term: +Maybe<Nat>
  for +authors: +List<M.Author>
  for h: {M.Authors.any_known_in_time(authors, M.Anonymous.end(made, available)) == False{} : Bool}
  {M.duration(M.Work{False{}, made, available, True{}, origin_term}, authors)
    == M.EndOfYear{M.Anonymous.end(made, available)} : M.Term}

# Law 8, s.12(4). A name that surfaces after that period has run out changes nothing.

law identified_too_late:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +origin_term: +Maybe<Nat>
  for +known_from: Nat
  for +life: M.Life
  for +uk: Bool
  for h: {Nat.is_le(known_from, M.Anonymous.end(made, available)) == False{} : Bool}
  {M.duration(M.Work{False{}, made, available, True{}, origin_term}, [M.Author{Some{known_from}, life, uk}])
    == M.EndOfYear{M.Anonymous.end(made, available)} : M.Term}

# Law 9, s.12(3)(a). Never made available: 70 years from the year it was made.

law never_made_available:
  for +made: Nat
  {M.Anonymous.end(made, None{}) == Nat.add(70n, made) : Nat}

# Law 10, s.12(3)(b). Made available during the first 70 years: 70 years from then.

law made_available_in_time:
  for +made: Nat
  for +first: Nat
  for h: {Nat.is_le(first, Nat.add(70n, made)) == True{} : Bool}
  {M.Anonymous.end(made, Some{first}) == Nat.add(70n, first) : Nat}

# Law 11, s.12(3)(b). Made available after that period has run out: nothing is revived.

law made_available_too_late:
  for +made: Nat
  for +first: Nat
  for h: {Nat.is_le(first, Nat.add(70n, made)) == False{} : Bool}
  {M.Anonymous.end(made, Some{first}) == Nat.add(70n, made) : Nat}

# Law 12, s.12(3). Making an anonymous work available never shortens its term.

law making_available_never_shortens:
  for +made: Nat
  for +first: Nat
  for h: {Nat.is_le(made, first) == True{} : Bool}
  {Nat.is_le(M.Anonymous.end(made, None{}), M.Anonymous.end(made, Some{first})) == True{} : Bool}

# Law 13, s.12(3). An anonymous work never gets more than 140 years from the year made.

law anonymous_never_beyond_140_years:
  for +made: Nat
  for +available: +Maybe<Nat>
  {Nat.is_le(M.Anonymous.end(made, available), Nat.add(140n, made)) == True{} : Bool}

# Law 14, s.12(7). A computer-generated work gets 50 years from the year made, and nothing
# else about it matters.

law computer_generated_fifty_years:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +uk_origin: Bool
  for +origin_term: +Maybe<Nat>
  for +authors: +List<M.Author>
  {M.duration(M.Work{True{}, made, available, uk_origin, origin_term}, authors)
    == M.EndOfYear{Nat.add(50n, made)} : M.Term}

# Law 15, s.12(6). A work from abroad that is not computer-generated and has no United
# Kingdom author gets the shorter of the two terms, and never longer than the same work
# would get if the United Kingdom were its country of origin.

law foreign_work_gets_the_shorter_term:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +home_end: Nat
  for +here_end: Nat
  for +authors: +List<M.Author>
  for h: {M.Authors.any_uk(authors) == False{} : Bool}
  for hd: {M.Term.domestic(made, available, authors) == M.EndOfYear{here_end} : M.Term}
  {M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors)
    == M.EndOfYear{Nat.min(home_end, here_end)} : M.Term}

# While a known author is living, our term has no date. It still cannot end before 70 years
# after the year the work was made, nor before 70 years after a death already recorded for
# a known author. A home date no later than either of those is the answer ...

law living_author_early_home_date_applies:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +home_end: Nat
  for +authors: +List<M.Author>
  for h: {M.Authors.any_uk(authors) == False{} : Bool}
  for hd: {M.Term.domestic(made, available, authors) == M.NotYetFixed{} : M.Term}
  for he: {Nat.is_le(home_end, Nat.add(70n, made)) == True{} : Bool}
  {M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors)
    == M.EndOfYear{home_end} : M.Term}

law living_author_recorded_death_lets_the_home_date_apply:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +home_end: Nat
  for +authors: +List<M.Author>
  for h: {M.Authors.any_uk(authors) == False{} : Bool}
  for hd: {M.Term.domestic(made, available, authors) == M.NotYetFixed{} : M.Term}
  for hr: {a_recorded_death_is_within_70_years_before(authors, home_end) == True{} : Bool}
  {M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors)
    == M.EndOfYear{home_end} : M.Term}

# ... a home date later than both gets no date yet ...

law living_author_late_home_date_waits:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +home_end: Nat
  for +authors: +List<M.Author>
  for h: {M.Authors.any_uk(authors) == False{} : Bool}
  for hd: {M.Term.domestic(made, available, authors) == M.NotYetFixed{} : M.Term}
  for he: {Nat.is_le(home_end, Nat.add(70n, made)) == False{} : Bool}
  for hr: {a_recorded_death_is_within_70_years_before(authors, home_end) == False{} : Bool}
  {M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors)
    == M.NotYetFixed{} : M.Term}

# ... and so the home date is never given on any other ground. Whenever it is the answer
# while a known author is living, it is no later than 70 years after the year the work was
# made, or no later than 70 years after a death already recorded for a known author: a year
# the term here cannot end before.

law the_home_date_is_given_only_when_ours_cannot_end_sooner:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +home_end: Nat
  for +authors: +List<M.Author>
  for h: {M.Authors.any_uk(authors) == False{} : Bool}
  for hd: {M.Term.domestic(made, available, authors) == M.NotYetFixed{} : M.Term}
  for he: {M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors) == M.EndOfYear{home_end} : M.Term}
  {Bool.or(Nat.is_le(home_end, Nat.add(70n, made)), a_recorded_death_is_within_70_years_before(authors, home_end)) == True{} : Bool}

# One work both ways. Made in 1990 abroad, protected at home until the end of 2080, one
# author living. With a co-author recorded as dying in 2025 the term here cannot end before
# 2095, so 2080 is the answer. With one who died in 2000 it could end as early as 2070, and
# there is no date yet.

law a_coauthor_who_died_in_2025_fixes_the_home_date_2080:
  {M.duration(M.Work{False{}, 1990n, None{}, False{}, Some{2080n}}, [M.Author{Some{1990n}, M.Living{}, False{}}, M.Author{Some{1990n}, M.Died{2025n}, False{}}])
    == M.EndOfYear{2080n} : M.Term}

law a_coauthor_who_died_in_2000_leaves_no_date:
  {M.duration(M.Work{False{}, 1990n, None{}, False{}, Some{2080n}}, [M.Author{Some{1990n}, M.Living{}, False{}}, M.Author{Some{1990n}, M.Died{2000n}, False{}}])
    == M.NotYetFixed{} : M.Term}

law no_home_date_gives_the_uk_term:
  for +cg: Bool
  for +made: Nat
  for +available: +Maybe<Nat>
  for +authors: +List<M.Author>
  {M.duration(M.Work{cg, made, available, False{}, None{}}, authors)
    == M.duration(M.Work{cg, made, available, True{}, None{}}, authors) : M.Term}

law never_longer_for_a_foreign_work:
  for +cg: Bool
  for +made: Nat
  for +available: +Maybe<Nat>
  for +origin_term: +Maybe<Nat>
  for +authors: +List<M.Author>
  {M.Term.no_longer(
     M.duration(M.Work{cg, made, available, False{}, origin_term}, authors),
     M.duration(M.Work{cg, made, available, True{}, origin_term}, authors)) == True{} : Bool}

# Law 16, s.12(8)(c). One United Kingdom national among the authors, and the country of
# origin's shorter term is irrelevant.

law one_uk_author_removes_the_foreign_limit:
  for +cg: Bool
  for +made: Nat
  for +available: +Maybe<Nat>
  for +origin_term: +Maybe<Nat>
  for +authors: +List<M.Author>
  for h: {M.Authors.any_uk(authors) == True{} : Bool}
  {M.duration(M.Work{cg, made, available, False{}, origin_term}, authors)
    == M.duration(M.Work{cg, made, available, True{}, origin_term}, authors) : M.Term}

# Two consequences of this reading that a drafter might not expect. Each is a single set
# of facts, so a court taking a different reading would be rejecting one of these.

# Law 17. Identifying an author can end a copyright that looked longer. A work made in
# 2000 and first made available in 2060 by an unknown author runs to the end of 2130.
# Learn in 2100 that the author died in 2001, and it ended with 2071.

law unidentified_runs_to_2130:
  {M.duration(M.Work{False{}, 2000n, Some{2060n}, True{}, None{}}, [M.Author{None{}, M.Died{2001n}, True{}}])
    == M.EndOfYear{2130n} : M.Term}

law identified_in_2100_ended_2071:
  {M.duration(M.Work{False{}, 2000n, Some{2060n}, True{}, None{}}, [M.Author{Some{2100n}, M.Died{2001n}, True{}}])
    == M.EndOfYear{2071n} : M.Term}

# Law 18. A co-author identified late can bring a lapsed copyright back. A known author
# who died in 2001 gives 2071. Identify, in 2090, a co-author who died in 2050, and the
# term runs to the end of 2120.

law one_known_coauthor_gives_2071:
  {M.duration(M.Work{False{}, 2000n, None{}, True{}, None{}}, [M.Author{Some{2000n}, M.Died{2001n}, True{}}, M.Author{None{}, M.Died{2050n}, True{}}])
    == M.EndOfYear{2071n} : M.Term}

law late_coauthor_gives_2120:
  {M.duration(M.Work{False{}, 2000n, None{}, True{}, None{}}, [M.Author{Some{2000n}, M.Died{2001n}, True{}}, M.Author{Some{2090n}, M.Died{2050n}, True{}}])
    == M.EndOfYear{2120n} : M.Term}
