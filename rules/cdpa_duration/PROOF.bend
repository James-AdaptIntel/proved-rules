# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the law
# they serve; the arithmetic they need is in NAT.bend.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ./NAT.bend as N

# Comparing lives and terms
# -------------------------

law Life.refl:
  for +a: M.Life
  {M.Life.no_later(a, a) == True{} : Bool}

def Life.refl(a):
  match a:
    case M.Living{}:
      {==}
    case M.Died{x}:
      N.Nat.le_refl(x)

law Term.refl:
  for +a: M.Term
  {M.Term.no_longer(a, a) == True{} : Bool}

def Term.refl(a):
  match a:
    case M.NotYetFixed{}:
      {==}
    case M.EndOfYear{x}:
      N.Nat.le_refl(x)

law Life.anything_no_later_than_living:
  for +a: M.Life
  {M.Life.no_later(a, M.Living{}) == True{} : Bool}

def Life.anything_no_later_than_living(a):
  match a:
    case M.Living{}:
      {==}
    case M.Died{x}:
      {==}

# Law 1: one author, so the last death is that author's.

def Laws.one_known_author(made, available, origin_term, known_from, died, uk, h):
  %Equal.sym(Bool, Nat.is_le(known_from, M.Anonymous.end(made, available)), True{}, h) :
    {M.Term.choose(Bool.or(_, False{}), [M.Author{Some{known_from}, M.Died{died}, uk}], M.Anonymous.end(made, available))
      == M.EndOfYear{M.seventy_years_from(died)} : M.Term}
  %Equal.sym(Nat, Nat.max(died, 0n), died, N.Nat.max_zero_r(died)) :
    {M.EndOfYear{M.seventy_years_from(_)} == M.EndOfYear{M.seventy_years_from(died)} : M.Term}
  {==}

# Law 2: who is known and who is a UK national do not depend on any death, and the last
# death only moves later, so the term here is no shorter.

law Life.later_mono_left:
  for +x: M.Life
  for +y: M.Life
  for +c: M.Life
  for h: {M.Life.no_later(x, y) == True{} : Bool}
  {M.Life.no_later(M.Life.later(x, c), M.Life.later(y, c)) == True{} : Bool}

def Life.later_mono_left(x, y, c, h):
  match x y c:
    case M.Living{} M.Living{} _:
      {==}
    case M.Died{xv} M.Living{} _:
      Life.anything_no_later_than_living(M.Life.later(M.Died{xv}, c))
    case M.Living{} M.Died{yv} _:
      Empty.absurd({M.Life.no_later(M.Living{}, M.Life.later(M.Died{yv}, c)) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case M.Died{xv} M.Died{yv} M.Living{}:
      {==}
    case M.Died{xv} M.Died{yv} M.Died{cv}:
      N.Nat.max_mono_left(xv, yv, cv, h)

law Life.later_mono_right:
  for +c: M.Life
  for +x: M.Life
  for +y: M.Life
  for h: {M.Life.no_later(x, y) == True{} : Bool}
  {M.Life.no_later(M.Life.later(c, x), M.Life.later(c, y)) == True{} : Bool}

def Life.later_mono_right(c, x, y, h):
  match c x y:
    case M.Living{} _ _:
      {==}
    case M.Died{cv} _ M.Living{}:
      Life.anything_no_later_than_living(M.Life.later(M.Died{cv}, x))
    case M.Died{cv} M.Living{} M.Died{yv}:
      Empty.absurd({M.Life.no_later(M.Living{}, M.Died{Nat.max(cv, yv)}) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case M.Died{cv} M.Died{xv} M.Died{yv}:
      N.Nat.max_mono_right(cv, xv, yv, h)

law Authors.known_ignores_life:
  for +prefix: +List<M.Author>
  for +known_from: +Maybe<Nat>
  for +uk: Bool
  for +x: M.Life
  for +y: M.Life
  for +rest: +List<M.Author>
  for +end: Nat
  {M.Authors.any_known_in_time(List.append(&2, M.Author, prefix, M.Author{known_from, x, uk} <> rest), end)
    == M.Authors.any_known_in_time(List.append(&2, M.Author, prefix, M.Author{known_from, y, uk} <> rest), end) : Bool}

def Authors.known_ignores_life(prefix, known_from, uk, x, y, rest, end):
  match prefix:
    case Nil{}:
      {==}
    case a <> prefix2:
      Equal.cong(Bool, Bool, b => Bool.or(M.Author.known_in_time(M.Author.known_from(a), end), b),
        M.Authors.any_known_in_time(List.append(&2, M.Author, prefix2, M.Author{known_from, x, uk} <> rest), end),
        M.Authors.any_known_in_time(List.append(&2, M.Author, prefix2, M.Author{known_from, y, uk} <> rest), end),
        Authors.known_ignores_life(prefix2, known_from, uk, x, y, rest, end))

law Authors.uk_ignores_life:
  for +prefix: +List<M.Author>
  for +known_from: +Maybe<Nat>
  for +uk: Bool
  for +x: M.Life
  for +y: M.Life
  for +rest: +List<M.Author>
  {M.Authors.any_uk(List.append(&2, M.Author, prefix, M.Author{known_from, x, uk} <> rest))
    == M.Authors.any_uk(List.append(&2, M.Author, prefix, M.Author{known_from, y, uk} <> rest)) : Bool}

def Authors.uk_ignores_life(prefix, known_from, uk, x, y, rest):
  match prefix:
    case Nil{}:
      {==}
    case a <> prefix2:
      Equal.cong(Bool, Bool, b => Bool.or(M.Author.uk(a), b),
        M.Authors.any_uk(List.append(&2, M.Author, prefix2, M.Author{known_from, x, uk} <> rest)),
        M.Authors.any_uk(List.append(&2, M.Author, prefix2, M.Author{known_from, y, uk} <> rest)),
        Authors.uk_ignores_life(prefix2, known_from, uk, x, y, rest))

law Authors.last_death_mono:
  for +prefix: +List<M.Author>
  for +known_from: +Maybe<Nat>
  for +uk: Bool
  for +x: M.Life
  for +y: M.Life
  for +rest: +List<M.Author>
  for h: {M.Life.no_later(x, y) == True{} : Bool}
  {M.Life.no_later(
     M.Authors.last_death(List.append(&2, M.Author, prefix, M.Author{known_from, x, uk} <> rest)),
     M.Authors.last_death(List.append(&2, M.Author, prefix, M.Author{known_from, y, uk} <> rest))) == True{} : Bool}

def Authors.last_death_mono(prefix, known_from, uk, x, y, rest, h):
  match prefix:
    case Nil{}:
      match known_from:
        case None{}:
          Life.refl(M.Life.later(M.Died{0n}, M.Authors.last_death(rest)))
        case Some{year}:
          Life.later_mono_left(x, y, M.Authors.last_death(rest), h)
    case a <> prefix2:
      Life.later_mono_right(M.Author.counted_life(a),
        M.Authors.last_death(List.append(&2, M.Author, prefix2, M.Author{known_from, x, uk} <> rest)),
        M.Authors.last_death(List.append(&2, M.Author, prefix2, M.Author{known_from, y, uk} <> rest)),
        Authors.last_death_mono(prefix2, known_from, uk, x, y, rest, h))

law Term.after_death_mono:
  for +x: M.Life
  for +y: M.Life
  for h: {M.Life.no_later(x, y) == True{} : Bool}
  {M.Term.no_longer(M.Term.after_death(x), M.Term.after_death(y)) == True{} : Bool}

def Term.after_death_mono(x, y, h):
  match x y:
    case M.Living{} M.Living{}:
      {==}
    case M.Died{xv} M.Living{}:
      {==}
    case M.Living{} M.Died{yv}:
      Empty.absurd({M.Term.no_longer(M.NotYetFixed{}, M.Term.after_death(M.Died{yv})) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case M.Died{xv} M.Died{yv}:
      h

law Term.choose_mono:
  for +known: Bool
  for +xs: +List<M.Author>
  for +ys: +List<M.Author>
  for +end: Nat
  for h: {M.Life.no_later(M.Authors.last_death(xs), M.Authors.last_death(ys)) == True{} : Bool}
  {M.Term.no_longer(M.Term.choose(known, xs, end), M.Term.choose(known, ys, end)) == True{} : Bool}

def Term.choose_mono(known, xs, ys, end, h):
  match known:
    case True{}:
      Term.after_death_mono(M.Authors.last_death(xs), M.Authors.last_death(ys), h)
    case False{}:
      N.Nat.le_refl(end)

def Laws.later_death_never_shortens_the_uk_term(made, available, prefix, known_from, uk, earlier, later, rest, h):
  +xs = List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)
  +ys = List.append(&2, M.Author, prefix, M.Author{known_from, later, uk} <> rest)
  +end = M.Anonymous.end(made, available)
  %Authors.known_ignores_life(prefix, known_from, uk, earlier, later, rest, end) :
    {M.Term.no_longer(M.Term.domestic_over(end, xs), M.Term.choose(_, ys, end)) == True{} : Bool}
  Term.choose_mono(M.Authors.any_known_in_time(xs, end), xs, ys, end,
    Authors.last_death_mono(prefix, known_from, uk, earlier, later, rest, h))

# Where the country-of-origin rule does not apply, the answer is the term here.
law Term.limit_at_home_mono:
  for +home: Bool
  for +abroad: +Maybe<Nat>
  for +first_x: Bool
  for +first_y: Bool
  for +x: M.Term
  for +y: M.Term
  for eh: {home == True{} : Bool}
  for h: {M.Term.no_longer(x, y) == True{} : Bool}
  {M.Term.no_longer(M.Term.limit_abroad(home, abroad, first_x, x), M.Term.limit_abroad(home, abroad, first_y, y)) == True{} : Bool}

def Term.limit_at_home_mono(home, abroad, first_x, first_y, x, y, eh, h):
  match home:
    case True{}:
      h
    case False{}:
      Empty.absurd({M.Term.no_longer(M.Term.shorter(abroad, first_x, x), M.Term.shorter(abroad, first_y, y)) == True{} : Bool}, N.Bool.false_is_not_true(eh))

def Laws.later_death_never_shortens(cg, made, available, uk_origin, origin_term, prefix, known_from, uk, earlier, later, rest, h, hh):
  match cg:
    case True{}:
      N.Nat.le_refl(M.fifty_years_from(made))
    case False{}:
      +xs = List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)
      +ys = List.append(&2, M.Author, prefix, M.Author{known_from, later, uk} <> rest)
      %Authors.uk_ignores_life(prefix, known_from, uk, earlier, later, rest) :
        {M.Term.no_longer(
           M.Term.limit_abroad(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term, M.Term.abroad_ends_first(origin_term, made, xs), M.Term.domestic(made, available, xs)),
           M.Term.limit_abroad(Bool.or(uk_origin, _), origin_term, M.Term.abroad_ends_first(origin_term, made, ys), M.Term.domestic(made, available, ys))) == True{} : Bool}
      Term.limit_at_home_mono(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term,
        M.Term.abroad_ends_first(origin_term, made, xs), M.Term.abroad_ends_first(origin_term, made, ys),
        M.Term.domestic(made, available, xs), M.Term.domestic(made, available, ys), hh,
        Laws.later_death_never_shortens_the_uk_term(made, available, prefix, known_from, uk, earlier, later, rest, h))

# Where it does apply, the two answers may be worked out from different years the term here
# cannot end before. Whatever those are, two dates stay in order ...
law Term.limit_dates_no_earlier:
  for +home: Bool
  for +abroad: +Maybe<Nat>
  for +x: M.Term
  for +y: M.Term
  for +first_x: Bool
  for +first_y: Bool
  for h: {M.Term.no_longer(x, y) == True{} : Bool}
  {Laws.no_earlier_where_both_are_dates(M.Term.limit_abroad(home, abroad, first_x, x), M.Term.limit_abroad(home, abroad, first_y, y)) == True{} : Bool}

def Term.limit_dates_no_earlier(home, abroad, x, y, first_x, first_y, h):
  match home abroad x y:
    case True{} _ M.EndOfYear{xv} M.EndOfYear{yv}:
      h
    case True{} _ M.EndOfYear{xv} M.NotYetFixed{}:
      {==}
    case True{} _ M.NotYetFixed{} _:
      {==}
    case False{} None{} M.EndOfYear{xv} M.EndOfYear{yv}:
      h
    case False{} None{} M.EndOfYear{xv} M.NotYetFixed{}:
      {==}
    case False{} None{} M.NotYetFixed{} _:
      {==}
    case False{} Some{+a} M.EndOfYear{xv} M.EndOfYear{yv}:
      N.Nat.min_mono_right(a, xv, yv, h)
    case False{} Some{+a} M.EndOfYear{xv} M.NotYetFixed{}:
      match first_y:
        case True{}:
          N.Nat.min_le_left(a, xv)
        case False{}:
          {==}
    case False{} Some{+a} M.NotYetFixed{} M.EndOfYear{yv}:
      Empty.absurd({Laws.no_earlier_where_both_are_dates(M.Term.under_floor(first_x, a), M.EndOfYear{Nat.min(a, yv)}) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case False{} Some{+a} M.NotYetFixed{} M.NotYetFixed{}:
      match first_x first_y:
        case True{} True{}:
          N.Nat.le_refl(a)
        case True{} False{}:
          {==}
        case False{} _:
          {==}

# ... and a date where there was none is the home date.
law Term.limit_new_date_is_home:
  for +home: Bool
  for +abroad: +Maybe<Nat>
  for +x: M.Term
  for +y: M.Term
  for +first_x: Bool
  for +first_y: Bool
  for h: {M.Term.no_longer(x, y) == True{} : Bool}
  {Laws.a_new_date_is_the_home_date(abroad, M.Term.limit_abroad(home, abroad, first_x, x), M.Term.limit_abroad(home, abroad, first_y, y)) == True{} : Bool}

def Term.limit_new_date_is_home(home, abroad, x, y, first_x, first_y, h):
  match home abroad x y:
    case True{} _ M.EndOfYear{xv} _:
      {==}
    case True{} _ M.NotYetFixed{} M.NotYetFixed{}:
      {==}
    case True{} _ M.NotYetFixed{} M.EndOfYear{yv}:
      Empty.absurd({Laws.is_the_home_date(abroad, yv) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case False{} None{} M.EndOfYear{xv} _:
      {==}
    case False{} None{} M.NotYetFixed{} M.NotYetFixed{}:
      {==}
    case False{} None{} M.NotYetFixed{} M.EndOfYear{yv}:
      Empty.absurd({False{} == True{} : Bool}, N.Bool.false_is_not_true(h))
    case False{} Some{+a} M.EndOfYear{xv} _:
      {==}
    case False{} Some{+a} M.NotYetFixed{} M.EndOfYear{yv}:
      Empty.absurd({Laws.a_new_date_is_the_home_date(Some{a}, M.Term.under_floor(first_x, a), M.EndOfYear{Nat.min(a, yv)}) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case False{} Some{+a} M.NotYetFixed{} M.NotYetFixed{}:
      match first_x first_y:
        case True{} _:
          {==}
        case False{} True{}:
          N.Nat.is_eq_refl(a)
        case False{} False{}:
          {==}

def Laws.later_death_never_makes_a_date_earlier(work, prefix, known_from, uk, earlier, later, rest, h):
  match work:
    case M.Work{cg, +made, +available, uk_origin, +origin_term}:
      match cg:
        case True{}:
          N.Nat.le_refl(M.fifty_years_from(made))
        case False{}:
          +xs = List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)
          +ys = List.append(&2, M.Author, prefix, M.Author{known_from, later, uk} <> rest)
          +end = M.Anonymous.end(made, available)
          %Authors.uk_ignores_life(prefix, known_from, uk, earlier, later, rest) :
            {Laws.no_earlier_where_both_are_dates(
               M.Term.limit_abroad(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term, M.Term.abroad_ends_first(origin_term, made, xs), M.Term.domestic_over(end, xs)),
               M.Term.limit_abroad(Bool.or(uk_origin, _), origin_term, M.Term.abroad_ends_first(origin_term, made, ys), M.Term.domestic_over(end, ys))) == True{} : Bool}
          %Authors.known_ignores_life(prefix, known_from, uk, earlier, later, rest, end) :
            {Laws.no_earlier_where_both_are_dates(
               M.Term.limit_abroad(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term, M.Term.abroad_ends_first(origin_term, made, xs), M.Term.domestic_over(end, xs)),
               M.Term.limit_abroad(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term, M.Term.abroad_ends_first(origin_term, made, ys), M.Term.choose(_, ys, end))) == True{} : Bool}
          Term.limit_dates_no_earlier(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term,
            M.Term.domestic_over(end, xs),
            M.Term.choose(M.Authors.any_known_in_time(xs, end), ys, end),
            M.Term.abroad_ends_first(origin_term, made, xs), M.Term.abroad_ends_first(origin_term, made, ys),
            Term.choose_mono(M.Authors.any_known_in_time(xs, end), xs, ys, end,
              Authors.last_death_mono(prefix, known_from, uk, earlier, later, rest, h)))

def Laws.later_death_gives_a_new_date_only_from_the_home_country(cg, made, available, uk_origin, origin_term, prefix, known_from, uk, earlier, later, rest, h):
  match cg:
    case True{}:
      {==}
    case False{}:
      +xs = List.append(&2, M.Author, prefix, M.Author{known_from, earlier, uk} <> rest)
      +ys = List.append(&2, M.Author, prefix, M.Author{known_from, later, uk} <> rest)
      +end = M.Anonymous.end(made, available)
      %Authors.uk_ignores_life(prefix, known_from, uk, earlier, later, rest) :
        {Laws.a_new_date_is_the_home_date(origin_term,
           M.Term.limit_abroad(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term, M.Term.abroad_ends_first(origin_term, made, xs), M.Term.domestic_over(end, xs)),
           M.Term.limit_abroad(Bool.or(uk_origin, _), origin_term, M.Term.abroad_ends_first(origin_term, made, ys), M.Term.domestic_over(end, ys))) == True{} : Bool}
      %Authors.known_ignores_life(prefix, known_from, uk, earlier, later, rest, end) :
        {Laws.a_new_date_is_the_home_date(origin_term,
           M.Term.limit_abroad(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term, M.Term.abroad_ends_first(origin_term, made, xs), M.Term.domestic_over(end, xs)),
           M.Term.limit_abroad(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term, M.Term.abroad_ends_first(origin_term, made, ys), M.Term.choose(_, ys, end))) == True{} : Bool}
      Term.limit_new_date_is_home(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term,
        M.Term.domestic_over(end, xs),
        M.Term.choose(M.Authors.any_known_in_time(xs, end), ys, end),
        M.Term.abroad_ends_first(origin_term, made, xs), M.Term.abroad_ends_first(origin_term, made, ys),
        Term.choose_mono(M.Authors.any_known_in_time(xs, end), xs, ys, end,
          Authors.last_death_mono(prefix, known_from, uk, earlier, later, rest, h)))

# Law 3: the four things the rule asks of the author list are each unchanged by a swap.

law Life.later_left_swap:
  for +a: M.Life
  for +b: M.Life
  for +c: M.Life
  {M.Life.later(a, M.Life.later(b, c)) == M.Life.later(b, M.Life.later(a, c)) : M.Life}

def Life.later_left_swap(a, b, c):
  match a b c:
    case M.Living{} M.Living{} _:
      {==}
    case M.Living{} M.Died{bv} M.Living{}:
      {==}
    case M.Living{} M.Died{bv} M.Died{cv}:
      {==}
    case M.Died{av} M.Living{} M.Living{}:
      {==}
    case M.Died{av} M.Living{} M.Died{cv}:
      {==}
    case M.Died{av} M.Died{bv} M.Living{}:
      {==}
    case M.Died{av} M.Died{bv} M.Died{cv}:
      Equal.cong(Nat, M.Life, n => M.Died{n}, Nat.max(av, Nat.max(bv, cv)), Nat.max(bv, Nat.max(av, cv)), N.Nat.max_left_swap(av, bv, cv))

law Authors.known_swap:
  for +prefix: +List<M.Author>
  for +a: M.Author
  for +b: M.Author
  for +rest: +List<M.Author>
  for +end: Nat
  {M.Authors.any_known_in_time(List.append(&2, M.Author, prefix, a <> b <> rest), end)
    == M.Authors.any_known_in_time(List.append(&2, M.Author, prefix, b <> a <> rest), end) : Bool}

def Authors.known_swap(prefix, a, b, rest, end):
  match prefix:
    case Nil{}:
      N.Bool.or_left_swap(M.Author.known_in_time(M.Author.known_from(a), end),
        M.Author.known_in_time(M.Author.known_from(b), end), M.Authors.any_known_in_time(rest, end))
    case h <> prefix2:
      Equal.cong(Bool, Bool, x => Bool.or(M.Author.known_in_time(M.Author.known_from(h), end), x),
        M.Authors.any_known_in_time(List.append(&2, M.Author, prefix2, a <> b <> rest), end),
        M.Authors.any_known_in_time(List.append(&2, M.Author, prefix2, b <> a <> rest), end),
        Authors.known_swap(prefix2, a, b, rest, end))

law Authors.uk_swap:
  for +prefix: +List<M.Author>
  for +a: M.Author
  for +b: M.Author
  for +rest: +List<M.Author>
  {M.Authors.any_uk(List.append(&2, M.Author, prefix, a <> b <> rest))
    == M.Authors.any_uk(List.append(&2, M.Author, prefix, b <> a <> rest)) : Bool}

def Authors.uk_swap(prefix, a, b, rest):
  match prefix:
    case Nil{}:
      N.Bool.or_left_swap(M.Author.uk(a), M.Author.uk(b), M.Authors.any_uk(rest))
    case h <> prefix2:
      Equal.cong(Bool, Bool, x => Bool.or(M.Author.uk(h), x),
        M.Authors.any_uk(List.append(&2, M.Author, prefix2, a <> b <> rest)),
        M.Authors.any_uk(List.append(&2, M.Author, prefix2, b <> a <> rest)),
        Authors.uk_swap(prefix2, a, b, rest))

law Authors.last_death_swap:
  for +prefix: +List<M.Author>
  for +a: M.Author
  for +b: M.Author
  for +rest: +List<M.Author>
  {M.Authors.last_death(List.append(&2, M.Author, prefix, a <> b <> rest))
    == M.Authors.last_death(List.append(&2, M.Author, prefix, b <> a <> rest)) : M.Life}

def Authors.last_death_swap(prefix, a, b, rest):
  match prefix:
    case Nil{}:
      Life.later_left_swap(M.Author.counted_life(a), M.Author.counted_life(b), M.Authors.last_death(rest))
    case h <> prefix2:
      Equal.cong(M.Life, M.Life, x => M.Life.later(M.Author.counted_life(h), x),
        M.Authors.last_death(List.append(&2, M.Author, prefix2, a <> b <> rest)),
        M.Authors.last_death(List.append(&2, M.Author, prefix2, b <> a <> rest)),
        Authors.last_death_swap(prefix2, a, b, rest))

law choose_cong:
  for +known: Bool
  for +xs: +List<M.Author>
  for +ys: +List<M.Author>
  for +end: Nat
  for ed: {M.Authors.last_death(xs) == M.Authors.last_death(ys) : M.Life}
  {M.Term.choose(known, xs, end) == M.Term.choose(known, ys, end) : M.Term}

def choose_cong(known, xs, ys, end, ed):
  match known:
    case True{}:
      Equal.cong(M.Life, M.Term, l => M.Term.after_death(l), M.Authors.last_death(xs), M.Authors.last_death(ys), ed)
    case False{}:
      {==}

law domestic_cong:
  for +end: Nat
  for +xs: +List<M.Author>
  for +ys: +List<M.Author>
  for ek: {M.Authors.any_known_in_time(xs, end) == M.Authors.any_known_in_time(ys, end) : Bool}
  for ed: {M.Authors.last_death(xs) == M.Authors.last_death(ys) : M.Life}
  {M.Term.domestic_over(end, xs) == M.Term.domestic_over(end, ys) : M.Term}

def domestic_cong(end, xs, ys, ek, ed):
  %ek :
    {M.Term.domestic_over(end, xs) == M.Term.choose(_, ys, end) : M.Term}
  choose_cong(M.Authors.any_known_in_time(xs, end), xs, ys, end, ed)

law limit_cong:
  for +home: Bool
  for +abroad: +Maybe<Nat>
  for +first_x: Bool
  for +first_y: Bool
  for +x: M.Term
  for +y: M.Term
  for ef: {first_x == first_y : Bool}
  for e: {x == y : M.Term}
  {M.Term.limit_abroad(home, abroad, first_x, x) == M.Term.limit_abroad(home, abroad, first_y, y) : M.Term}

def limit_cong(home, abroad, first_x, first_y, x, y, ef, e):
  %ef :
    {M.Term.limit_abroad(home, abroad, first_x, x) == M.Term.limit_abroad(home, abroad, _, y) : M.Term}
  Equal.cong(M.Term, M.Term, t => M.Term.limit_abroad(home, abroad, first_x, t), x, y, e)

# Two author lists that answer the rule's four questions alike get the same term: who is
# known in time, the last death, whether one is a UK national, and whether a term abroad
# ends by a year the term here cannot end before.
law duration_cong:
  for +cg: Bool
  for +made: Nat
  for +available: +Maybe<Nat>
  for +uk_origin: Bool
  for +origin_term: +Maybe<Nat>
  for +xs: +List<M.Author>
  for +ys: +List<M.Author>
  for ek: {M.Authors.any_known_in_time(xs, M.Anonymous.end(made, available)) == M.Authors.any_known_in_time(ys, M.Anonymous.end(made, available)) : Bool}
  for ed: {M.Authors.last_death(xs) == M.Authors.last_death(ys) : M.Life}
  for eu: {M.Authors.any_uk(xs) == M.Authors.any_uk(ys) : Bool}
  for ef: {M.Term.abroad_ends_first(origin_term, made, xs) == M.Term.abroad_ends_first(origin_term, made, ys) : Bool}
  {M.duration(M.Work{cg, made, available, uk_origin, origin_term}, xs)
    == M.duration(M.Work{cg, made, available, uk_origin, origin_term}, ys) : M.Term}

def duration_cong(cg, made, available, uk_origin, origin_term, xs, ys, ek, ed, eu, ef):
  match cg:
    case True{}:
      {==}
    case False{}:
      +end = M.Anonymous.end(made, available)
      %eu :
        {M.Term.limit_abroad(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term, M.Term.abroad_ends_first(origin_term, made, xs), M.Term.domestic_over(end, xs))
          == M.Term.limit_abroad(Bool.or(uk_origin, _), origin_term, M.Term.abroad_ends_first(origin_term, made, ys), M.Term.domestic_over(end, ys)) : M.Term}
      limit_cong(Bool.or(uk_origin, M.Authors.any_uk(xs)), origin_term,
        M.Term.abroad_ends_first(origin_term, made, xs), M.Term.abroad_ends_first(origin_term, made, ys),
        M.Term.domestic_over(end, xs), M.Term.domestic_over(end, ys), ef, domestic_cong(end, xs, ys, ek, ed))

law Authors.reaches_swap:
  for +prefix: +List<M.Author>
  for +a: M.Author
  for +b: M.Author
  for +rest: +List<M.Author>
  for +year: Nat
  {M.Authors.any_death_reaches(List.append(&2, M.Author, prefix, a <> b <> rest), year)
    == M.Authors.any_death_reaches(List.append(&2, M.Author, prefix, b <> a <> rest), year) : Bool}

def Authors.reaches_swap(prefix, a, b, rest, year):
  match prefix:
    case Nil{}:
      N.Bool.or_left_swap(M.Author.death_reaches(a, year), M.Author.death_reaches(b, year), M.Authors.any_death_reaches(rest, year))
    case h <> prefix2:
      Equal.cong(Bool, Bool, x => Bool.or(M.Author.death_reaches(h, year), x),
        M.Authors.any_death_reaches(List.append(&2, M.Author, prefix2, a <> b <> rest), year),
        M.Authors.any_death_reaches(List.append(&2, M.Author, prefix2, b <> a <> rest), year),
        Authors.reaches_swap(prefix2, a, b, rest, year))

law Term.ends_first_swap:
  for +origin_term: +Maybe<Nat>
  for +made: Nat
  for +prefix: +List<M.Author>
  for +a: M.Author
  for +b: M.Author
  for +rest: +List<M.Author>
  {M.Term.abroad_ends_first(origin_term, made, List.append(&2, M.Author, prefix, a <> b <> rest))
    == M.Term.abroad_ends_first(origin_term, made, List.append(&2, M.Author, prefix, b <> a <> rest)) : Bool}

def Term.ends_first_swap(origin_term, made, prefix, a, b, rest):
  match origin_term:
    case None{}:
      {==}
    case Some{+x}:
      Equal.cong(Bool, Bool, r => Bool.or(Nat.is_le(x, M.seventy_years_from(made)), r),
        M.Authors.any_death_reaches(List.append(&2, M.Author, prefix, a <> b <> rest), x),
        M.Authors.any_death_reaches(List.append(&2, M.Author, prefix, b <> a <> rest), x),
        Authors.reaches_swap(prefix, a, b, rest, x))

def Laws.author_order_irrelevant(work, prefix, a, b, rest):
  match work:
    case M.Work{cg, +made, +available, uk_origin, +origin_term}:
      duration_cong(cg, made, available, uk_origin, origin_term,
        List.append(&2, M.Author, prefix, a <> b <> rest),
        List.append(&2, M.Author, prefix, b <> a <> rest),
        Authors.known_swap(prefix, a, b, rest, M.Anonymous.end(made, available)),
        Authors.last_death_swap(prefix, a, b, rest),
        Authors.uk_swap(prefix, a, b, rest),
        Term.ends_first_swap(origin_term, made, prefix, a, b, rest))

# Law 4: a counted life is no later than the last death of any list it sits in.

law Life.no_later_than_later_left:
  for +a: M.Life
  for +b: M.Life
  {M.Life.no_later(a, M.Life.later(a, b)) == True{} : Bool}

def Life.no_later_than_later_left(a, b):
  match a b:
    case M.Living{} _:
      {==}
    case M.Died{av} M.Living{}:
      {==}
    case M.Died{av} M.Died{bv}:
      N.Nat.le_max_left(av, bv)

law Life.no_later_than_later_right:
  for +x: M.Life
  for +c: M.Life
  for +y: M.Life
  for h: {M.Life.no_later(x, y) == True{} : Bool}
  {M.Life.no_later(x, M.Life.later(c, y)) == True{} : Bool}

def Life.no_later_than_later_right(x, c, y, h):
  match x c y:
    case _ M.Living{} _:
      Life.anything_no_later_than_living(x)
    case _ M.Died{cv} M.Living{}:
      Life.anything_no_later_than_living(x)
    case M.Living{} M.Died{cv} M.Died{yv}:
      Empty.absurd({M.Life.no_later(M.Living{}, M.Died{Nat.max(cv, yv)}) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case M.Died{xv} M.Died{cv} M.Died{yv}:
      N.Nat.le_max_right(xv, cv, yv, h)

law Authors.member_no_later:
  for +prefix: +List<M.Author>
  for +year: Nat
  for +life: M.Life
  for +uk: Bool
  for +rest: +List<M.Author>
  {M.Life.no_later(life, M.Authors.last_death(List.append(&2, M.Author, prefix, M.Author{Some{year}, life, uk} <> rest))) == True{} : Bool}

def Authors.member_no_later(prefix, year, life, uk, rest):
  match prefix:
    case Nil{}:
      Life.no_later_than_later_left(life, M.Authors.last_death(rest))
    case a <> prefix2:
      Life.no_later_than_later_right(life, M.Author.counted_life(a),
        M.Authors.last_death(List.append(&2, M.Author, prefix2, M.Author{Some{year}, life, uk} <> rest)),
        Authors.member_no_later(prefix2, year, life, uk, rest))

def Laws.covers_every_known_author(made, available, origin_term, prefix, known_from, died, uk, rest, h):
  +xs = List.append(&2, M.Author, prefix, M.Author{Some{known_from}, M.Died{died}, uk} <> rest)
  +end = M.Anonymous.end(made, available)
  %Equal.sym(Bool, M.Authors.any_known_in_time(xs, end), True{}, h) :
    {M.Term.no_longer(M.EndOfYear{Nat.add(70n, died)}, M.Term.choose(_, xs, end)) == True{} : Bool}
  Term.after_death_mono(M.Died{died}, M.Authors.last_death(xs),
    Authors.member_no_later(prefix, known_from, M.Died{died}, uk, rest))

law Life.later_within:
  for +x: M.Life
  for +y: M.Life
  for +by: Nat
  for hx: {M.Life.no_later(x, M.Died{by}) == True{} : Bool}
  for hy: {M.Life.no_later(y, M.Died{by}) == True{} : Bool}
  {M.Life.no_later(M.Life.later(x, y), M.Died{by}) == True{} : Bool}

def Life.later_within(x, y, by, hx, hy):
  match x y:
    case M.Living{} _:
      Empty.absurd({M.Life.no_later(M.Living{}, M.Died{by}) == True{} : Bool}, N.Bool.false_is_not_true(hx))
    case M.Died{xv} M.Living{}:
      Empty.absurd({M.Life.no_later(M.Living{}, M.Died{by}) == True{} : Bool}, N.Bool.false_is_not_true(hy))
    case M.Died{xv} M.Died{yv}:
      N.Nat.max_within(xv, yv, by, hx, hy)

law Authors.counted_within:
  for +a: M.Author
  for +by: Nat
  for h: {Laws.known_author_died_by(a, by) == True{} : Bool}
  {M.Life.no_later(M.Author.counted_life(a), M.Died{by}) == True{} : Bool}

def Authors.counted_within(a, by, h):
  match a:
    case M.Author{known_from, life, uk}:
      match known_from life:
        case None{} _:
          N.Nat.zero_le(by)
        case Some{year} M.Died{died}:
          h
        case Some{year} M.Living{}:
          Empty.absurd({M.Life.no_later(M.Living{}, M.Died{by}) == True{} : Bool}, N.Bool.false_is_not_true(h))

# The two halves of "all of them" arrive as Booleans with their defining equations.
law Authors.within_step:
  for +first: Bool
  for +others: Bool
  for +a: M.Author
  for +rest: +List<M.Author>
  for +by: Nat
  for ef: {Laws.known_author_died_by(a, by) == first : Bool}
  for eo: {Laws.all_known_authors_died_by(rest, by) == others : Bool}
  for h: {Bool.and(first, others) == True{} : Bool}
  for ih: {Laws.all_known_authors_died_by(rest, by) == True{} : Bool} -> {M.Life.no_later(M.Authors.last_death(rest), M.Died{by}) == True{} : Bool}
  {M.Life.no_later(M.Authors.last_death(a <> rest), M.Died{by}) == True{} : Bool}

def Authors.within_step(first, others, a, rest, by, ef, eo, h, ih):
  match first others:
    case True{} True{}:
      Life.later_within(M.Author.counted_life(a), M.Authors.last_death(rest), by,
        Authors.counted_within(a, by, ef), ih(eo))
    case True{} False{}:
      Empty.absurd({M.Life.no_later(M.Authors.last_death(a <> rest), M.Died{by}) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case False{} _:
      Empty.absurd({M.Life.no_later(M.Authors.last_death(a <> rest), M.Died{by}) == True{} : Bool}, N.Bool.false_is_not_true(h))

law Authors.last_death_within:
  for +authors: +List<M.Author>
  for +by: Nat
  for h: {Laws.all_known_authors_died_by(authors, by) == True{} : Bool}
  {M.Life.no_later(M.Authors.last_death(authors), M.Died{by}) == True{} : Bool}

def Authors.last_death_within(authors, by, h):
  match authors:
    case Nil{}:
      N.Nat.zero_le(by)
    case a <> rest:
      Authors.within_step(Laws.known_author_died_by(a, by), Laws.all_known_authors_died_by(rest, by), a, rest, by,
        {==}, {==}, h, e => Authors.last_death_within(rest, by, e))

def Laws.no_later_than_the_last_known_death(made, available, origin_term, by, authors, hk, hd):
  %Equal.sym(Bool, M.Authors.any_known_in_time(authors, M.Anonymous.end(made, available)), True{}, hk) :
    {M.Term.no_longer(M.Term.choose(_, authors, M.Anonymous.end(made, available)), M.EndOfYear{Nat.add(70n, by)}) == True{} : Bool}
  Term.after_death_mono(M.Authors.last_death(authors), M.Died{by}, Authors.last_death_within(authors, by, hd))

law Life.only_living_follows_living:
  for +y: M.Life
  for h: {M.Life.no_later(M.Living{}, y) == True{} : Bool}
  {y == M.Living{} : M.Life}

def Life.only_living_follows_living(y, h):
  match y:
    case M.Living{}:
      {==}
    case M.Died{yv}:
      Empty.absurd({M.Died{yv} == M.Living{} : M.Life}, N.Bool.false_is_not_true(h))

def Laws.living_known_author_leaves_it_open(made, available, origin_term, prefix, known_from, uk, rest, h):
  +xs = List.append(&2, M.Author, prefix, M.Author{Some{known_from}, M.Living{}, uk} <> rest)
  +end = M.Anonymous.end(made, available)
  %Equal.sym(Bool, M.Authors.any_known_in_time(xs, end), True{}, h) :
    {M.Term.choose(_, xs, end) == M.NotYetFixed{} : M.Term}
  %Equal.sym(M.Life, M.Authors.last_death(xs), M.Living{},
    Life.only_living_follows_living(M.Authors.last_death(xs), Authors.member_no_later(prefix, known_from, M.Living{}, uk, rest))) :
    {M.Term.after_death(_) == M.NotYetFixed{} : M.Term}
  {==}

# Law 5: the added author leaves all three answers as they were.

law Life.later_absorb:
  for +x: Nat
  for +y: M.Life
  for h: {M.Life.no_later(M.Died{x}, y) == True{} : Bool}
  {M.Life.later(M.Died{x}, y) == y : M.Life}

def Life.later_absorb(x, y, h):
  match y:
    case M.Living{}:
      {==}
    case M.Died{yv}:
      Equal.cong(Nat, M.Life, n => M.Died{n}, Nat.max(x, yv), yv, N.Nat.max_absorb(x, yv, h))

law Life.zero_absorb:
  for +y: M.Life
  {M.Life.later(M.Died{0n}, y) == y : M.Life}

def Life.zero_absorb(y):
  match y:
    case M.Living{}:
      {==}
    case M.Died{yv}:
      {==}

law Authors.added_death:
  for +known_from: +Maybe<Nat>
  for +died: Nat
  for +authors: +List<M.Author>
  for h: {M.Life.no_later(M.Died{died}, M.Authors.last_death(authors)) == True{} : Bool}
  {M.Authors.last_death(M.Author{known_from, M.Died{died}, False{}} <> authors) == M.Authors.last_death(authors) : M.Life}

def Authors.added_death(known_from, died, authors, h):
  match known_from:
    case None{}:
      Life.zero_absorb(M.Authors.last_death(authors))
    case Some{year}:
      Life.later_absorb(died, M.Authors.last_death(authors), h)

law Authors.added_known:
  for +x: Bool
  for +y: Bool
  for h: {y == True{} : Bool}
  {Bool.or(x, y) == y : Bool}

def Authors.added_known(x, y, h):
  match y:
    case True{}:
      N.Bool.or_true_r(x)
    case False{}:
      Empty.absurd({Bool.or(x, False{}) == False{} : Bool}, N.Bool.false_is_not_true(h))

# The added death moves no year the term here cannot end before. Any home date it carries
# is carried already: by the year made, or by the death recorded no earlier.

law Author.covered_reaches:
  for +a: M.Author
  for +died: Nat
  for +x: Nat
  for hx: {Nat.is_le(x, M.seventy_years_from(died)) == True{} : Bool}
  for hc: {Laws.known_author_died_in_or_after(a, died) == True{} : Bool}
  {M.Author.death_reaches(a, x) == True{} : Bool}

def Author.covered_reaches(a, died, x, hx, hc):
  match a:
    case M.Author{known_from, life, uk}:
      match known_from life:
        case None{} _:
          Empty.absurd({False{} == True{} : Bool}, N.Bool.false_is_not_true(hc))
        case Some{known} M.Died{later}:
          N.Nat.le_trans(x, M.seventy_years_from(died), M.seventy_years_from(later), hx, hc)
        case Some{known} M.Living{}:
          Empty.absurd({False{} == True{} : Bool}, N.Bool.false_is_not_true(hc))

law Authors.covered_step:
  for +first: Bool
  for +others: Bool
  for +a: M.Author
  for +rest: +List<M.Author>
  for +died: Nat
  for +x: Nat
  for ef: {Laws.known_author_died_in_or_after(a, died) == first : Bool}
  for eo: {Laws.some_known_author_died_in_or_after(rest, died) == others : Bool}
  for hx: {Nat.is_le(x, M.seventy_years_from(died)) == True{} : Bool}
  for h: {Bool.or(first, others) == True{} : Bool}
  for ih: {Nat.is_le(x, M.seventy_years_from(died)) == True{} : Bool} -> {Laws.some_known_author_died_in_or_after(rest, died) == True{} : Bool} -> {M.Authors.any_death_reaches(rest, x) == True{} : Bool}
  {M.Authors.any_death_reaches(a <> rest, x) == True{} : Bool}

def Authors.covered_step(first, others, a, rest, died, x, ef, eo, hx, h, ih):
  match first others:
    case True{} _:
      %Equal.sym(Bool, M.Author.death_reaches(a, x), True{}, Author.covered_reaches(a, died, x, hx, ef)) :
        {Bool.or(_, M.Authors.any_death_reaches(rest, x)) == True{} : Bool}
      {==}
    case False{} True{}:
      %Equal.sym(Bool, M.Authors.any_death_reaches(rest, x), True{}, ih(hx, eo)) :
        {Bool.or(M.Author.death_reaches(a, x), _) == True{} : Bool}
      N.Bool.or_true_r(M.Author.death_reaches(a, x))
    case False{} False{}:
      Empty.absurd({M.Authors.any_death_reaches(a <> rest, x) == True{} : Bool}, N.Bool.false_is_not_true(h))

law Authors.covered_reaches:
  for +authors: +List<M.Author>
  for +died: Nat
  for +x: Nat
  for hx: {Nat.is_le(x, M.seventy_years_from(died)) == True{} : Bool}
  for hc: {Laws.some_known_author_died_in_or_after(authors, died) == True{} : Bool}
  {M.Authors.any_death_reaches(authors, x) == True{} : Bool}

def Authors.covered_reaches(authors, died, x, hx, hc):
  match authors:
    case Nil{}:
      Empty.absurd({False{} == True{} : Bool}, N.Bool.false_is_not_true(hc))
    case a <> rest:
      Authors.covered_step(Laws.known_author_died_in_or_after(a, died), Laws.some_known_author_died_in_or_after(rest, died), a, rest, died, x,
        {==}, {==}, hx, hc, h2 => e => Authors.covered_reaches(rest, died, x, h2, e))

law Authors.added_reach:
  for +known_from: +Maybe<Nat>
  for +by_made: Bool
  for +by_death: Bool
  for +died: Nat
  for +made: Nat
  for +authors: +List<M.Author>
  for +x: Nat
  for em: {Nat.is_le(died, made) == by_made : Bool}
  for ed: {Laws.some_known_author_died_in_or_after(authors, died) == by_death : Bool}
  for hf: {Bool.or(by_made, by_death) == True{} : Bool}
  for hn: {M.Author.death_reaches(M.Author{known_from, M.Died{died}, False{}}, x) == True{} : Bool}
  {Bool.or(Nat.is_le(x, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, x)) == True{} : Bool}

def Authors.added_reach(known_from, by_made, by_death, died, made, authors, x, em, ed, hf, hn):
  match known_from by_made by_death:
    case None{} _ _:
      Empty.absurd({Bool.or(Nat.is_le(x, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, x)) == True{} : Bool}, N.Bool.false_is_not_true(hn))
    case Some{known} True{} _:
      %Equal.sym(Bool, Nat.is_le(x, M.seventy_years_from(made)), True{},
        N.Nat.le_trans(x, M.seventy_years_from(died), M.seventy_years_from(made), hn, em)) :
        {Bool.or(_, M.Authors.any_death_reaches(authors, x)) == True{} : Bool}
      {==}
    case Some{known} False{} True{}:
      %Equal.sym(Bool, M.Authors.any_death_reaches(authors, x), True{}, Authors.covered_reaches(authors, died, x, hn, ed)) :
        {Bool.or(Nat.is_le(x, M.seventy_years_from(made)), _) == True{} : Bool}
      N.Bool.or_true_r(Nat.is_le(x, M.seventy_years_from(made)))
    case Some{known} False{} False{}:
      Empty.absurd({Bool.or(Nat.is_le(x, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, x)) == True{} : Bool}, N.Bool.false_is_not_true(hf))

# A third thing that is true whenever the middle one is adds nothing to an "or".
law Bool.or_absorbs:
  for +a: Bool
  for +n: Bool
  for +r: Bool
  for imp: {n == True{} : Bool} -> {Bool.or(a, r) == True{} : Bool}
  {Bool.or(a, Bool.or(n, r)) == Bool.or(a, r) : Bool}

def Bool.or_absorbs(a, n, r, imp):
  match n:
    case False{}:
      {==}
    case True{}:
      Equal.trans(Bool, Bool.or(a, True{}), True{}, Bool.or(a, r), N.Bool.or_true_r(a),
        Equal.sym(Bool, Bool.or(a, r), True{}, imp({==})))

law Term.added_death_moves_no_floor:
  for +origin_term: +Maybe<Nat>
  for +made: Nat
  for +known_from: +Maybe<Nat>
  for +died: Nat
  for +authors: +List<M.Author>
  for hf: {Bool.or(Nat.is_le(died, made), Laws.some_known_author_died_in_or_after(authors, died)) == True{} : Bool}
  {M.Term.abroad_ends_first(origin_term, made, M.Author{known_from, M.Died{died}, False{}} <> authors)
    == M.Term.abroad_ends_first(origin_term, made, authors) : Bool}

def Term.added_death_moves_no_floor(origin_term, made, known_from, died, authors, hf):
  match origin_term:
    case None{}:
      {==}
    case Some{+x}:
      Bool.or_absorbs(Nat.is_le(x, M.seventy_years_from(made)),
        M.Author.death_reaches(M.Author{known_from, M.Died{died}, False{}}, x),
        M.Authors.any_death_reaches(authors, x),
        hn => Authors.added_reach(known_from, Nat.is_le(died, made), Laws.some_known_author_died_in_or_after(authors, died),
          died, made, authors, x, {==}, {==}, hf, hn))

def Laws.earlier_death_adds_nothing(cg, made, available, uk_origin, origin_term, known_from, died, authors, hk, hd, hf):
  duration_cong(cg, made, available, uk_origin, origin_term,
    M.Author{known_from, M.Died{died}, False{}} <> authors,
    authors,
    Authors.added_known(M.Author.known_in_time(known_from, M.Anonymous.end(made, available)),
      M.Authors.any_known_in_time(authors, M.Anonymous.end(made, available)), hk),
    Authors.added_death(known_from, died, authors, hd),
    {==},
    Term.added_death_moves_no_floor(origin_term, made, known_from, died, authors, hf))

# Where the country-of-origin rule does not apply, the answer is the term here, and that
# was unchanged before the third condition was added.
law limit_at_home_cong:
  for +home: Bool
  for +abroad: +Maybe<Nat>
  for +first_x: Bool
  for +first_y: Bool
  for +x: M.Term
  for +y: M.Term
  for eh: {home == True{} : Bool}
  for e: {x == y : M.Term}
  {M.Term.limit_abroad(home, abroad, first_x, x) == M.Term.limit_abroad(home, abroad, first_y, y) : M.Term}

def limit_at_home_cong(home, abroad, first_x, first_y, x, y, eh, e):
  match home:
    case True{}:
      e
    case False{}:
      Empty.absurd({M.Term.shorter(abroad, first_x, x) == M.Term.shorter(abroad, first_y, y) : M.Term}, N.Bool.false_is_not_true(eh))

def Laws.earlier_death_adds_nothing_without_the_foreign_limit(cg, made, available, uk_origin, origin_term, known_from, died, authors, hk, hd, hh):
  match cg:
    case True{}:
      {==}
    case False{}:
      +end = M.Anonymous.end(made, available)
      limit_at_home_cong(Bool.or(uk_origin, M.Authors.any_uk(authors)), origin_term,
        M.Term.abroad_ends_first(origin_term, made, M.Author{known_from, M.Died{died}, False{}} <> authors),
        M.Term.abroad_ends_first(origin_term, made, authors),
        M.Term.domestic_over(end, M.Author{known_from, M.Died{died}, False{}} <> authors),
        M.Term.domestic_over(end, authors), hh,
        domestic_cong(end, M.Author{known_from, M.Died{died}, False{}} <> authors, authors,
          Authors.added_known(M.Author.known_in_time(known_from, end), M.Authors.any_known_in_time(authors, end), hk),
          Authors.added_death(known_from, died, authors, hd)))

# Law 6: an unidentified author is read the same way whenever they died.

law Term.unidentified_moves_no_floor:
  for +origin_term: +Maybe<Nat>
  for +made: Nat
  for +one: M.Life
  for +other: M.Life
  for +uk: Bool
  for +authors: +List<M.Author>
  {M.Term.abroad_ends_first(origin_term, made, M.Author{None{}, one, uk} <> authors)
    == M.Term.abroad_ends_first(origin_term, made, M.Author{None{}, other, uk} <> authors) : Bool}

def Term.unidentified_moves_no_floor(origin_term, made, one, other, uk, authors):
  match origin_term:
    case None{}:
      {==}
    case Some{+x}:
      {==}

def Laws.unidentified_death_is_ignored(work, one, other, uk, authors):
  match work:
    case M.Work{cg, made, available, uk_origin, +origin_term}:
      duration_cong(cg, made, available, uk_origin, origin_term,
        M.Author{None{}, one, uk} <> authors,
        M.Author{None{}, other, uk} <> authors,
        {==}, {==}, {==}, Term.unidentified_moves_no_floor(origin_term, made, one, other, uk, authors))

# Laws 7 to 13: unknown authorship.

def Laws.unknown_authorship_runs_from_the_work(made, available, origin_term, authors, h):
  %Equal.sym(Bool, M.Authors.any_known_in_time(authors, M.Anonymous.end(made, available)), False{}, h) :
    {M.Term.choose(_, authors, M.Anonymous.end(made, available)) == M.EndOfYear{M.Anonymous.end(made, available)} : M.Term}
  {==}

def Laws.identified_too_late(made, available, origin_term, known_from, life, uk, h):
  %Equal.sym(Bool, Nat.is_le(known_from, M.Anonymous.end(made, available)), False{}, h) :
    {M.Term.choose(Bool.or(_, False{}), [M.Author{Some{known_from}, life, uk}], M.Anonymous.end(made, available))
      == M.EndOfYear{M.Anonymous.end(made, available)} : M.Term}
  {==}

def Laws.never_made_available(made):
  {==}

def Laws.made_available_in_time(made, first, h):
  %Equal.sym(Bool, Nat.is_le(first, M.seventy_years_from(made)), True{}, h) :
    {M.Anonymous.pick(_, made, first) == M.seventy_years_from(first) : Nat}
  {==}

def Laws.made_available_too_late(made, first, h):
  %Equal.sym(Bool, Nat.is_le(first, M.seventy_years_from(made)), False{}, h) :
    {M.Anonymous.pick(_, made, first) == M.seventy_years_from(made) : Nat}
  {==}

law Anonymous.pick_no_shorter:
  for +in_time: Bool
  for +made: Nat
  for +first: Nat
  for h: {Nat.is_le(made, first) == True{} : Bool}
  {Nat.is_le(M.seventy_years_from(made), M.Anonymous.pick(in_time, made, first)) == True{} : Bool}

def Anonymous.pick_no_shorter(in_time, made, first, h):
  match in_time:
    case True{}:
      h
    case False{}:
      N.Nat.le_refl(M.seventy_years_from(made))

def Laws.making_available_never_shortens(made, first, h):
  Anonymous.pick_no_shorter(Nat.is_le(first, M.seventy_years_from(made)), made, first, h)

law Anonymous.pick_capped:
  for +in_time: Bool
  for +made: Nat
  for +first: Nat
  for e: {Nat.is_le(first, M.seventy_years_from(made)) == in_time : Bool}
  {Nat.is_le(M.Anonymous.pick(in_time, made, first), M.seventy_years_from(M.seventy_years_from(made))) == True{} : Bool}

def Anonymous.pick_capped(in_time, made, first, e):
  match in_time:
    case True{}:
      e
    case False{}:
      N.Nat.le_add_left(70n, made)

def Laws.anonymous_never_beyond_140_years(made, available):
  match available:
    case None{}:
      N.Nat.le_add_left(70n, made)
    case Some{+first}:
      Anonymous.pick_capped(Nat.is_le(first, M.seventy_years_from(made)), made, first, {==})

# Law 14: the computer-generated branch is taken before anything else is looked at.

def Laws.computer_generated_fifty_years(made, available, uk_origin, origin_term, authors):
  {==}

# Law 15: the shorter of two terms is no longer than either.

law Term.under_floor_no_longer_than_open:
  for +by_floor: Bool
  for +a: Nat
  {M.Term.no_longer(M.Term.under_floor(by_floor, a), M.NotYetFixed{}) == True{} : Bool}

def Term.under_floor_no_longer_than_open(by_floor, a):
  match by_floor:
    case True{}:
      {==}
    case False{}:
      {==}

law Term.limit_no_longer:
  for +home: Bool
  for +abroad: +Maybe<Nat>
  for +first: Bool
  for +here: M.Term
  {M.Term.no_longer(M.Term.limit_abroad(home, abroad, first, here), here) == True{} : Bool}

def Term.limit_no_longer(home, abroad, first, here):
  match home:
    case True{}:
      Term.refl(here)
    case False{}:
      match abroad:
        case None{}:
          Term.refl(here)
        case Some{+a}:
          match here:
            case M.NotYetFixed{}:
              Term.under_floor_no_longer_than_open(first, a)
            case M.EndOfYear{y}:
              N.Nat.min_le_right(a, y)

def Laws.foreign_work_gets_the_shorter_term(made, available, home_end, here_end, authors, h, hd):
  %Equal.sym(Bool, M.Authors.any_uk(authors), False{}, h) :
    {M.Term.limit_abroad(_, Some{home_end}, M.Term.abroad_ends_first(Some{home_end}, made, authors), M.Term.domestic(made, available, authors))
      == M.EndOfYear{Nat.min(home_end, here_end)} : M.Term}
  %Equal.sym(M.Term, M.Term.domestic(made, available, authors), M.EndOfYear{here_end}, hd) :
    {M.Term.shorter(Some{home_end}, M.Term.abroad_ends_first(Some{home_end}, made, authors), _) == M.EndOfYear{Nat.min(home_end, here_end)} : M.Term}
  {==}

# With no UK author and a known author living, the answer turns on one question.
law Term.living_foreign_answer:
  for +made: Nat
  for +available: +Maybe<Nat>
  for +home_end: Nat
  for +authors: +List<M.Author>
  for h: {M.Authors.any_uk(authors) == False{} : Bool}
  for hd: {M.Term.domestic(made, available, authors) == M.NotYetFixed{} : M.Term}
  {M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors)
    == M.Term.under_floor(Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, home_end)), home_end) : M.Term}

def Term.living_foreign_answer(made, available, home_end, authors, h, hd):
  +first = Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, home_end))
  %Equal.sym(Bool, M.Authors.any_uk(authors), False{}, h) :
    {M.Term.limit_abroad(_, Some{home_end}, first, M.Term.domestic(made, available, authors))
      == M.Term.under_floor(first, home_end) : M.Term}
  %Equal.sym(M.Term, M.Term.domestic(made, available, authors), M.NotYetFixed{}, hd) :
    {M.Term.shorter(Some{home_end}, first, _) == M.Term.under_floor(first, home_end) : M.Term}
  {==}

# The claims write "a death recorded no more than 70 years before" out for themselves. It
# is the same question the model asks.
law Authors.reach_same:
  for +authors: +List<M.Author>
  for +x: Nat
  {Laws.a_recorded_death_is_within_70_years_before(authors, x) == M.Authors.any_death_reaches(authors, x) : Bool}

def Authors.reach_same(authors, x):
  match authors:
    case Nil{}:
      {==}
    case a <> rest:
      match a:
        case M.Author{known_from, life, uk}:
          match known_from life:
            case None{} _:
              Authors.reach_same(rest, x)
            case Some{known} M.Died{died}:
              Equal.cong(Bool, Bool, b => Bool.or(Nat.is_le(x, M.seventy_years_from(died)), b),
                Laws.a_recorded_death_is_within_70_years_before(rest, x), M.Authors.any_death_reaches(rest, x),
                Authors.reach_same(rest, x))
            case Some{known} M.Living{}:
              Authors.reach_same(rest, x)

def Laws.living_author_early_home_date_applies(made, available, home_end, authors, h, hd, he):
  %Equal.sym(M.Term, M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors),
    M.Term.under_floor(Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, home_end)), home_end),
    Term.living_foreign_answer(made, available, home_end, authors, h, hd)) :
    {_ == M.EndOfYear{home_end} : M.Term}
  %Equal.sym(Bool, Nat.is_le(home_end, M.seventy_years_from(made)), True{}, he) :
    {M.Term.under_floor(Bool.or(_, M.Authors.any_death_reaches(authors, home_end)), home_end) == M.EndOfYear{home_end} : M.Term}
  {==}

def Laws.living_author_recorded_death_lets_the_home_date_apply(made, available, home_end, authors, h, hd, hr):
  %Equal.sym(M.Term, M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors),
    M.Term.under_floor(Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, home_end)), home_end),
    Term.living_foreign_answer(made, available, home_end, authors, h, hd)) :
    {_ == M.EndOfYear{home_end} : M.Term}
  %Equal.sym(Bool, M.Authors.any_death_reaches(authors, home_end), True{},
    Equal.trans(Bool, M.Authors.any_death_reaches(authors, home_end), Laws.a_recorded_death_is_within_70_years_before(authors, home_end), True{},
      Equal.sym(Bool, Laws.a_recorded_death_is_within_70_years_before(authors, home_end), M.Authors.any_death_reaches(authors, home_end), Authors.reach_same(authors, home_end)),
      hr)) :
    {M.Term.under_floor(Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), _), home_end) == M.EndOfYear{home_end} : M.Term}
  %Equal.sym(Bool, Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), True{}), True{}, N.Bool.or_true_r(Nat.is_le(home_end, M.seventy_years_from(made)))) :
    {M.Term.under_floor(_, home_end) == M.EndOfYear{home_end} : M.Term}
  {==}

def Laws.living_author_late_home_date_waits(made, available, home_end, authors, h, hd, he, hr):
  %Equal.sym(M.Term, M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors),
    M.Term.under_floor(Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, home_end)), home_end),
    Term.living_foreign_answer(made, available, home_end, authors, h, hd)) :
    {_ == M.NotYetFixed{} : M.Term}
  %Equal.sym(Bool, Nat.is_le(home_end, M.seventy_years_from(made)), False{}, he) :
    {M.Term.under_floor(Bool.or(_, M.Authors.any_death_reaches(authors, home_end)), home_end) == M.NotYetFixed{} : M.Term}
  %Equal.sym(Bool, M.Authors.any_death_reaches(authors, home_end), False{},
    Equal.trans(Bool, M.Authors.any_death_reaches(authors, home_end), Laws.a_recorded_death_is_within_70_years_before(authors, home_end), False{},
      Equal.sym(Bool, Laws.a_recorded_death_is_within_70_years_before(authors, home_end), M.Authors.any_death_reaches(authors, home_end), Authors.reach_same(authors, home_end)),
      hr)) :
    {M.Term.under_floor(_, home_end) == M.NotYetFixed{} : M.Term}
  {==}

# A date can only have come from the "ends first" branch.
law Term.under_floor_dated:
  for +first: Bool
  for +x: Nat
  for +y: Nat
  for e: {M.Term.under_floor(first, x) == M.EndOfYear{y} : M.Term}
  {first == True{} : Bool}

def Term.under_floor_dated(first, x, y, e):
  match first:
    case True{}:
      {==}
    case False{}:
      Equal.sym(Bool, True{}, False{},
        Equal.cong(M.Term, Bool, t => M.Term.no_longer(M.NotYetFixed{}, t), M.NotYetFixed{}, M.EndOfYear{y}, e))

def Laws.the_home_date_is_given_only_when_ours_cannot_end_sooner(made, available, home_end, authors, h, hd, he):
  +first = Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), M.Authors.any_death_reaches(authors, home_end))
  %Equal.sym(Bool, Laws.a_recorded_death_is_within_70_years_before(authors, home_end), M.Authors.any_death_reaches(authors, home_end), Authors.reach_same(authors, home_end)) :
    {Bool.or(Nat.is_le(home_end, M.seventy_years_from(made)), _) == True{} : Bool}
  Term.under_floor_dated(first, home_end, home_end,
    Equal.trans(M.Term, M.Term.under_floor(first, home_end),
      M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors),
      M.EndOfYear{home_end},
      Equal.sym(M.Term, M.duration(M.Work{False{}, made, available, False{}, Some{home_end}}, authors), M.Term.under_floor(first, home_end),
        Term.living_foreign_answer(made, available, home_end, authors, h, hd)),
      he))

def Laws.a_coauthor_who_died_in_2025_fixes_the_home_date_2080():
  {==}

def Laws.a_coauthor_who_died_in_2000_leaves_no_date():
  {==}

law Term.limit_without_home_date:
  for +home: Bool
  for +first: Bool
  for +here: M.Term
  {M.Term.limit_abroad(home, None{}, first, here) == here : M.Term}

def Term.limit_without_home_date(home, first, here):
  match home:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.no_home_date_gives_the_uk_term(cg, made, available, authors):
  match cg:
    case True{}:
      {==}
    case False{}:
      Term.limit_without_home_date(M.Authors.any_uk(authors), False{}, M.Term.domestic(made, available, authors))

def Laws.never_longer_for_a_foreign_work(cg, made, available, origin_term, authors):
  match cg:
    case True{}:
      N.Nat.le_refl(M.fifty_years_from(made))
    case False{}:
      Term.limit_no_longer(M.Authors.any_uk(authors), origin_term, M.Term.abroad_ends_first(origin_term, made, authors), M.Term.domestic(made, available, authors))

# Law 16: with a UK national the foreign branch is not taken.

def Laws.one_uk_author_removes_the_foreign_limit(cg, made, available, origin_term, authors, h):
  match cg:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, M.Authors.any_uk(authors), True{}, h) :
        {M.Term.limit_abroad(_, origin_term, M.Term.abroad_ends_first(origin_term, made, authors), M.Term.domestic(made, available, authors)) == M.Term.domestic(made, available, authors) : M.Term}
      {==}

# Laws 17 and 18: each is a single set of facts, so the checker just computes it.

def Laws.unidentified_runs_to_2130():
  {==}

def Laws.identified_in_2100_ended_2071():
  {==}

def Laws.one_known_coauthor_gives_2071():
  {==}

def Laws.late_coauthor_gives_2120():
  {==}
