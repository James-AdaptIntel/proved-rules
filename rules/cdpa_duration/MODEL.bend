# Copyright, Designs and Patents Act 1988, section 12: how long copyright lasts in a
# literary, dramatic, musical or artistic work.
#
# One reading of the section, as in force from 31 December 2020. README.md quotes the
# wording beside each part and lists what is left out and which reading is taken. This is
# not legal advice and it does not decide whether a real work is in copyright: the
# transitional provisions for older works are not here.
#
# Years only. The Act counts every period "from the end of the calendar year", so the day
# and month never matter, and every answer is "at the end of year N". The facts the Act
# asks about (who the author is, when a work was first made available, its country of
# origin) arrive already decided.

import Base

# Facts
# -----

# Whether an author has died, and in which calendar year.
type Life is Data:
  Died{year: Nat}
  Living{}

# known_from: the year the author's identity became known (the year the work was made, for
# a signed work), or None{} when it never has. s.9(5) makes this one-way: once known, an
# identity is not treated as unknown again.
type Author is Data:
  Author{known_from: +Maybe<Nat>, life: Life, uk_national: Bool}

# computer_generated: s.178, "no human author of the work".
# made: the calendar year the work was made.
# available: the year it was first made available to the public by an authorised act
#   (s.12(5)), or None{} when it has not been.
# uk_origin: whether the United Kingdom is the work's country of origin (s.15A).
# origin_term: for a work from elsewhere, the year at whose end the country of origin's
#   own protection runs out, or None{} when that country has not fixed one.
type Work is Data:
  Work{computer_generated: Bool, made: Nat, available: +Maybe<Nat>, uk_origin: Bool, origin_term: +Maybe<Nat>}

# The answer: copyright expires at the end of a calendar year, or no year is fixed yet
# because an author it depends on is still living.
type Term is Data:
  EndOfYear{year: Nat}
  NotYetFixed{}

# Periods
# -------

# "at the end of the period of 70 years from the end of the calendar year" Y: the end of
# year Y + 70. The number comes first so that Y + 70 <= Z + 70 computes to Y <= Z.
def seventy_years_from(year: Nat) -> Nat:
  Nat.add(70n, year)

def fifty_years_from(year: Nat) -> Nat:
  Nat.add(50n, year)

# s.12(3)(b): a work first made available during the 70 years after it was made counts 70
# years from that year instead. Made available later, nothing changes.
def Anonymous.pick(in_time: Bool, +made: Nat, +first: Nat) -> Nat:
  match in_time:
    case True{}:
      seventy_years_from(first)
    case False{}:
      seventy_years_from(made)

# s.12(3): the year at whose end a work of unknown authorship leaves copyright.
def Anonymous.end(+made: Nat, available: +Maybe<Nat>) -> Nat:
  match available:
    case None{}:
      seventy_years_from(made)
    case Some{+first}:
      Anonymous.pick(Nat.is_le(first, seventy_years_from(made)), made, first)

# Authors
# -------

def Author.known_from(a: Author) -> +Maybe<Nat>:
  match a:
    case Author{known_from, life, uk}:
      known_from

def Author.life(a: Author) -> Life:
  match a:
    case Author{known_from, life, uk}:
      life

def Author.uk(a: Author) -> Bool:
  match a:
    case Author{known_from, life, uk}:
      uk

# s.12(4): was this identity known "before the end of the period" in subsection (3)?
def Author.known_in_time(known_from: +Maybe<Nat>, period_end: Nat) -> Bool:
  match known_from:
    case None{}:
      False{}
    case Some{year}:
      Nat.is_le(year, period_end)

# s.12(4) with (8)(b): any one author's identity becoming known in time is enough.
def Authors.any_known_in_time(authors: +List<Author>, +period_end: Nat) -> Bool:
  match authors:
    case Nil{}:
      False{}
    case a <> rest:
      Bool.or(Author.known_in_time(Author.known_from(a), period_end), Authors.any_known_in_time(rest, period_end))

# The later of two lives: a living author outlasts any death.
def Life.later(a: Life, b: Life) -> Life:
  match a b:
    case Living{} _:
      Living{}
    case Died{x} Living{}:
      Living{}
    case Died{x} Died{y}:
      Died{Nat.max(x, y)}

# s.12(8)(a): only authors whose identity is known are counted.
def Author.counted_life(a: Author) -> Life:
  match a:
    case Author{known_from, life, uk}:
      match known_from:
        case None{}:
          Died{0n}
        case Some{year}:
          life

# s.12(8)(a): the death of the last known author to die.
def Authors.last_death(authors: +List<Author>) -> Life:
  match authors:
    case Nil{}:
      Died{0n}
    case a <> rest:
      Life.later(Author.counted_life(a), Authors.last_death(rest))

# s.12(8)(c): is any author a United Kingdom national?
def Authors.any_uk(authors: +List<Author>) -> Bool:
  match authors:
    case Nil{}:
      False{}
    case a <> rest:
      Bool.or(Author.uk(a), Authors.any_uk(rest))

# s.12(2): is `year` within 70 years of the end of the year of this death? A living author
# has no such year yet.
def Life.death_reaches(life: Life, year: Nat) -> Bool:
  match life:
    case Died{died}:
      Nat.is_le(year, seventy_years_from(died))
    case Living{}:
      False{}

# s.12(8)(a): only an author whose identity is known is counted.
def Author.death_reaches(a: Author, year: Nat) -> Bool:
  match a:
    case Author{known_from, life, uk}:
      match known_from:
        case None{}:
          False{}
        case Some{known}:
          Life.death_reaches(life, year)

# Is `year` within 70 years of a death already recorded for an author whose identity is
# known?
def Authors.any_death_reaches(authors: +List<Author>, +year: Nat) -> Bool:
  match authors:
    case Nil{}:
      False{}
    case a <> rest:
      Bool.or(Author.death_reaches(a, year), Authors.any_death_reaches(rest, year))

# The rule
# --------

# s.12(2): 70 years from the end of the year of death.
def Term.after_death(life: Life) -> Term:
  match life:
    case Died{year}:
      EndOfYear{seventy_years_from(year)}
    case Living{}:
      NotYetFixed{}

# s.12(2) to (4) and (8): unknown authorship unless some identity became known in time.
def Term.choose(known: Bool, authors: +List<Author>, period_end: Nat) -> Term:
  match known:
    case True{}:
      Term.after_death(Authors.last_death(authors))
    case False{}:
      EndOfYear{period_end}

def Term.domestic_over(+period_end: Nat, +authors: +List<Author>) -> Term:
  Term.choose(Authors.any_known_in_time(authors, period_end), authors, period_end)

# The term subsections (2) to (5) and (8) give, before the country-of-origin rule.
def Term.domestic(+made: Nat, available: +Maybe<Nat>, +authors: +List<Author>) -> Term:
  Term.domestic_over(Anonymous.end(made, available), authors)

# While ours has no date because a known author is living, there are still years it cannot
# end before: 70 years from the year the work was made, since that author was alive then,
# and 70 years from any death already recorded for a known author, since the last of them
# to die dies no earlier. Does the term abroad end by one of those years? Then it cannot
# exceed ours, whenever the living author dies.
def Term.abroad_ends_first(origin_term: +Maybe<Nat>, made: Nat, authors: +List<Author>) -> Bool:
  match origin_term:
    case None{}:
      False{}
    case Some{+x}:
      Bool.or(Nat.is_le(x, seventy_years_from(made)), Authors.any_death_reaches(authors, x))

# A term abroad that ends first is the answer; a later one might outlast ours.
def Term.under_floor(ends_first: Bool, +abroad: Nat) -> Term:
  match ends_first:
    case True{}:
      EndOfYear{abroad}
    case False{}:
      NotYetFixed{}

# The shorter of the term abroad and the term here.
def Term.shorter(abroad: +Maybe<Nat>, ends_first: Bool, here: Term) -> Term:
  match abroad here:
    case None{} _:
      here
    case Some{x} NotYetFixed{}:
      Term.under_floor(ends_first, x)
    case Some{x} EndOfYear{y}:
      EndOfYear{Nat.min(x, y)}

# s.12(6) with (8)(c): the country of origin's term, never more than ours, when the work
# is from elsewhere and no author is a United Kingdom national.
def Term.limit_abroad(home: Bool, origin_term: +Maybe<Nat>, ends_first: Bool, here: Term) -> Term:
  match home:
    case True{}:
      here
    case False{}:
      Term.shorter(origin_term, ends_first, here)

# s.12(7) first: for a computer-generated work "the above provisions do not apply".
def duration(work: Work, +authors: +List<Author>) -> Term:
  match work:
    case Work{computer_generated, +made, available, uk_origin, +origin_term}:
      match computer_generated:
        case True{}:
          EndOfYear{fifty_years_from(made)}
        case False{}:
          Term.limit_abroad(Bool.or(uk_origin, Authors.any_uk(authors)), origin_term, Term.abroad_ends_first(origin_term, made, authors), Term.domestic(made, available, authors))

# Comparing terms
# ---------------

# a is no longer than b. A term with no year fixed yet is longer than any dated one.
def Term.no_longer(a: Term, b: Term) -> Bool:
  match a b:
    case _ NotYetFixed{}:
      True{}
    case NotYetFixed{} EndOfYear{y}:
      False{}
    case EndOfYear{x} EndOfYear{y}:
      Nat.is_le(x, y)

# a is no later a death than b.
def Life.no_later(a: Life, b: Life) -> Bool:
  match a b:
    case _ Living{}:
      True{}
    case Living{} Died{y}:
      False{}
    case Died{x} Died{y}:
      Nat.is_le(x, y)
