# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the claim
# they serve. The arithmetic they need is in ../app_scam_reimbursement/NAT.bend, shared
# with that rule.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ../app_scam_reimbursement/NAT.bend as N

# Small facts
# -----------

def nothing(n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+more:
      False{}

def less_one(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+fewer:
      fewer

def zero_is_not_more(k: Nat, e: {0n == 1n+k : Nat}) -> Empty:
  N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, Equal.cong(Nat, Bool, nothing, 0n, 1n+k, e)))

law Bool.and_false_r:
  for a: Bool
  {Bool.and(a, False{}) == False{} : Bool}

def Bool.and_false_r(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law Bool.and_true_r:
  for a: Bool
  {Bool.and(a, True{}) == a : Bool}

def Bool.and_true_r(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law Bool.not_and_self:
  for a: Bool
  {Bool.and(Bool.not(a), a) == False{} : Bool}

def Bool.not_and_self(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law Nat.le_both_ways:
  for +a: Nat
  for +b: Nat
  for h1: {Nat.is_le(a, b) == True{} : Bool}
  for h2: {Nat.is_le(b, a) == True{} : Bool}
  {a == b : Nat}

def Nat.le_both_ways(a, b, h1, h2):
  match a:
    case 0n:
      match b:
        case 0n:
          {==}
        case 1n+bp:
          Empty.absurd({0n == 1n+bp : Nat}, N.Bool.false_is_not_true(h2))
    case 1n+ap:
      match b:
        case 0n:
          Empty.absurd({1n+ap == 0n : Nat}, N.Bool.false_is_not_true(h1))
        case 1n+bp:
          Equal.cong(Nat, Nat, x => 1n+x, ap, bp, Nat.le_both_ways(ap, bp, h1, h2))

# The calendar
# ------------

law every_month_has_a_day:
  for +month: Nat
  for +leap: Bool
  {Nat.is_le(1n, M.month_length(month, leap)) == True{} : Bool}

def every_month_has_a_day(month, leap):
  match month:
    case 0n:
      {==}
    case 1n+a:
      match a:
        case 0n:
          match leap:
            case True{}:
              {==}
            case False{}:
              {==}
        case 1n+b:
          match b:
            case 0n:
              {==}
            case 1n+c:
              match c:
                case 0n:
                  {==}
                case 1n+d:
                  match d:
                    case 0n:
                      {==}
                    case 1n+e:
                      match e:
                        case 0n:
                          {==}
                        case 1n+f:
                          match f:
                            case 0n:
                              {==}
                            case 1n+g:
                              match g:
                                case 0n:
                                  {==}
                                case 1n+h:
                                  match h:
                                    case 0n:
                                      {==}
                                    case 1n+i:
                                      match i:
                                        case 0n:
                                          {==}
                                        case 1n+j:
                                          match j:
                                            case 0n:
                                              {==}
                                            case 1n+k:
                                              {==}

# The three ways a day ends: within its month, at the end of a month, at the end of the
# year. a says whether the month has more days and b whether the year has more months.
# A year of 365 days moves the day of the week on as one day does, and a leap year as two
# days do, whatever the day: the day after any number is a day of the week, and the days
# of the week come round every seven.
law a_year_moves_the_day_on:
  for +leap: Bool
  for +weekday: Nat
  {M.shift(M.year_shift(leap), weekday) == M.shift(M.before(12n, leap), weekday) : Nat}

def a_year_moves_the_day_on(leap, weekday):
  match leap:
    case True{}:
      match weekday:
        case 0n:
          {==}
        case 1n+a:
          match a:
            case 0n:
              {==}
            case 1n+b:
              match b:
                case 0n:
                  {==}
                case 1n+c:
                  match c:
                    case 0n:
                      {==}
                    case 1n+d:
                      match d:
                        case 0n:
                          {==}
                        case 1n+e:
                          match e:
                            case 0n:
                              {==}
                            case 1n+f:
                              {==}
    case False{}:
      match weekday:
        case 0n:
          {==}
        case 1n+a:
          match a:
            case 0n:
              {==}
            case 1n+b:
              match b:
                case 0n:
                  {==}
                case 1n+c:
                  match c:
                    case 0n:
                      {==}
                    case 1n+d:
                      match d:
                        case 0n:
                          {==}
                        case 1n+e:
                          match e:
                            case 0n:
                              {==}
                            case 1n+f:
                              {==}

# Counting on from the day after is the day after counting on ...
law the_day_after_counted_on:
  for +days: Nat
  for +weekday: Nat
  {M.shift(days, M.next(weekday)) == M.next(M.shift(days, weekday)) : Nat}

def the_day_after_counted_on(days, weekday):
  match days:
    case 0n:
      {==}
    case 1n+fewer:
      Equal.cong(Nat, Nat, x => M.next(x), M.shift(fewer, M.next(weekday)), M.next(M.shift(fewer, weekday)), the_day_after_counted_on(fewer, weekday))

# ... so the model's count of days on is the claims' count, a day at a time.
law counted_on_either_way:
  for +days: Nat
  for +weekday: Nat
  {M.shift(days, weekday) == Laws.on(days, weekday) : Nat}

def counted_on_either_way(days, weekday):
  match days:
    case 0n:
      {==}
    case 1n+fewer:
      Equal.trans(Nat, M.next(M.shift(fewer, weekday)), M.shift(fewer, M.next(weekday)), Laws.on(fewer, M.next(weekday)),
        Equal.sym(Nat, M.shift(fewer, M.next(weekday)), M.next(M.shift(fewer, weekday)), the_day_after_counted_on(fewer, weekday)),
        counted_on_either_way(fewer, M.next(weekday)))

def Laws.a_year_on_is_every_day_of_it_counted(year):
  Equal.trans(Nat, M.shift(M.year_shift(M.leap(year)), M.eve(year)), M.shift(M.before(12n, M.leap(year)), M.eve(year)), Laws.on(M.before(12n, M.leap(year)), M.eve(year)),
    a_year_moves_the_day_on(M.leap(year), M.eve(year)),
    counted_on_either_way(M.before(12n, M.leap(year)), M.eve(year)))

def Laws.a_year_has_365_days():
  {==}

def Laws.a_leap_year_has_366_days():
  {==}

law the_next_day.either:
  for +a: Bool
  for +b: Bool
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for ea: {Nat.is_lt(day, M.month_length(M.from_zero(month), M.leap(year))) == a : Bool}
  for eb: {Nat.is_lt(month, 12n) == b : Bool}
  for h1: {Nat.is_le(1n, month) == True{} : Bool}
  for h2: {Nat.is_le(month, 12n) == True{} : Bool}
  for h4: {Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year))) == True{} : Bool}
  {M.weekday(M.roll(a, b, year, month, day)) == M.next(M.weekday(M.Date{year, month, day})) : Nat}

def the_next_day.either(a, b, year, month, day, ea, eb, h1, h2, h4):
  match a:
    case True{}:
      {==}
    case False{}:
      match b:
        case True{}:
          match month:
            case 0n:
              Empty.absurd({M.weekday(M.Date{year, 1n, 1n}) == M.next(M.weekday(M.Date{year, 0n, day})) : Nat}, N.Bool.false_is_not_true(h1))
            case 1n+m:
              %Equal.sym(Nat, day, M.month_length(m, M.leap(year)), Nat.le_both_ways(day, M.month_length(m, M.leap(year)), h4, N.Nat.not_lt_gives_le(day, M.month_length(m, M.leap(year)), ea))) :
                {M.weekday(M.Date{year, 2n+m, 1n}) == M.next(M.weekday(M.Date{year, 1n+m, _})) : Nat}
              {==}
        case False{}:
          %Equal.sym(Nat, day, M.month_length(M.from_zero(month), M.leap(year)), Nat.le_both_ways(day, M.month_length(M.from_zero(month), M.leap(year)), h4, N.Nat.not_lt_gives_le(day, M.month_length(M.from_zero(month), M.leap(year)), ea))) :
            {M.weekday(M.Date{1n+year, 1n, 1n}) == M.next(M.weekday(M.Date{year, month, _})) : Nat}
          %Equal.sym(Nat, month, 12n, Nat.le_both_ways(month, 12n, h2, N.Nat.not_lt_gives_le(month, 12n, eb))) :
            {M.weekday(M.Date{1n+year, 1n, 1n}) == M.next(M.weekday(M.Date{year, _, M.month_length(M.from_zero(_), M.leap(year))})) : Nat}
          Equal.cong(Nat, Nat, x => M.next(x), M.shift(M.year_shift(M.leap(year)), M.eve(year)), M.shift(M.before(12n, M.leap(year)), M.eve(year)),
            a_year_moves_the_day_on(M.leap(year), M.eve(year)))

def Laws.the_day_after_is_the_next_day_of_the_week(date, h):
  match date:
    case M.Date{year, month, day}:
      the_next_day.either(Nat.is_lt(day, M.month_length(M.from_zero(month), M.leap(year))), Nat.is_lt(month, 12n), year, month, day, {==}, {==},
        N.Bool.and_l(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year))))), h),
        N.Bool.and_l(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year)))),
          N.Bool.and_r(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year))))), h)),
        N.Bool.and_r(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year))),
          N.Bool.and_r(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year)))),
            N.Bool.and_r(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year))))), h))))

# The same three ways, for the day after being a day of the calendar.
law the_next_day.is_a_day:
  for +a: Bool
  for +b: Bool
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for ea: {Nat.is_lt(day, M.month_length(M.from_zero(month), M.leap(year))) == a : Bool}
  for eb: {Nat.is_lt(month, 12n) == b : Bool}
  for h1: {Nat.is_le(1n, month) == True{} : Bool}
  for h2: {Nat.is_le(month, 12n) == True{} : Bool}
  {Laws.valid(M.roll(a, b, year, month, day)) == True{} : Bool}

def the_next_day.is_a_day(a, b, year, month, day, ea, eb, h1, h2):
  match a:
    case True{}:
      N.Bool.and_true(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, 1n+day), Nat.is_le(1n+day, M.month_length(M.from_zero(month), M.leap(year))))), h1,
        N.Bool.and_true(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, 1n+day), Nat.is_le(1n+day, M.month_length(M.from_zero(month), M.leap(year)))), h2,
          N.Bool.and_true(Nat.is_le(1n, 1n+day), Nat.is_le(1n+day, M.month_length(M.from_zero(month), M.leap(year))), N.Nat.zero_le(day),
            Equal.trans(Bool, Nat.is_le(1n+day, M.month_length(M.from_zero(month), M.leap(year))), Nat.is_lt(day, M.month_length(M.from_zero(month), M.leap(year))), True{}, N.Nat.lt_is_succ_le(day, M.month_length(M.from_zero(month), M.leap(year))), ea))))
    case False{}:
      match b:
        case True{}:
          N.Bool.and_true(Nat.is_le(1n, 1n+month), Bool.and(Nat.is_le(1n+month, 12n), Bool.and(Nat.is_le(1n, 1n), Nat.is_le(1n, M.month_length(month, M.leap(year))))), N.Nat.zero_le(month),
            N.Bool.and_true(Nat.is_le(1n+month, 12n), Bool.and(Nat.is_le(1n, 1n), Nat.is_le(1n, M.month_length(month, M.leap(year)))),
              Equal.trans(Bool, Nat.is_le(1n+month, 12n), Nat.is_lt(month, 12n), True{}, N.Nat.lt_is_succ_le(month, 12n), eb),
              every_month_has_a_day(month, M.leap(year))))
        case False{}:
          {==}

def Laws.the_day_after_is_a_day_of_the_calendar(date, h):
  match date:
    case M.Date{year, month, day}:
      the_next_day.is_a_day(Nat.is_lt(day, M.month_length(M.from_zero(month), M.leap(year))), Nat.is_lt(month, 12n), year, month, day, {==}, {==},
        N.Bool.and_l(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year))))), h),
        N.Bool.and_l(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year)))),
          N.Bool.and_r(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year))))), h)))

def Laws.any_number_of_days_on_the_day_of_the_week_is_the_calendars(days, date, h):
  match days:
    case 0n:
      {==}
    case 1n+fewer:
      Equal.trans(Nat,
        M.weekday(M.ahead(fewer, M.tomorrow(date))),
        Laws.on(fewer, M.weekday(M.tomorrow(date))),
        Laws.on(fewer, M.next(M.weekday(date))),
        Laws.any_number_of_days_on_the_day_of_the_week_is_the_calendars(fewer, M.tomorrow(date), Laws.the_day_after_is_a_day_of_the_calendar(date, h)),
        Equal.cong(Nat, Nat, x => Laws.on(fewer, x), M.weekday(M.tomorrow(date)), M.next(M.weekday(date)), Laws.the_day_after_is_the_next_day_of_the_week(date, h)))

def Laws.after_sunday_comes_monday():
  {==}

# Business days
# -------------

law a_date_is_itself:
  for +date: M.Date
  {M.same(date, date) == True{} : Bool}

def a_date_is_itself(date):
  match date:
    case M.Date{year, month, day}:
      N.Bool.and_true(Nat.is_eq(year, year), Bool.and(Nat.is_eq(month, month), Nat.is_eq(day, day)), N.Nat.is_eq_refl(year),
        N.Bool.and_true(Nat.is_eq(month, month), Nat.is_eq(day, day), N.Nat.is_eq_refl(month), N.Nat.is_eq_refl(day)))

law a_date_in_the_list_is_listed:
  for +date: M.Date
  for +before: +List<M.Date>
  for +after: +List<M.Date>
  {M.listed(date, Laws.joined(before, date <> after)) == True{} : Bool}

def a_date_in_the_list_is_listed(date, before, after):
  match before:
    case Nil{}:
      %Equal.sym(Bool, M.same(date, date), True{}, a_date_is_itself(date)) :
        {Bool.or(_, M.listed(date, after)) == True{} : Bool}
      {==}
    case d <> rest:
      N.Bool.or_r(M.same(date, d), M.listed(date, Laws.joined(rest, date <> after)), a_date_in_the_list_is_listed(date, rest, after))

def Laws.a_saturday_is_never_a_business_day(date, holidays):
  {==}

def Laws.a_sunday_is_never_a_business_day(date, holidays):
  {==}

def Laws.a_listed_bank_holiday_is_never_a_business_day(weekday, date, before, after):
  N.Bool.not_or_r(M.weekend(weekday), M.listed(date, Laws.joined(before, date <> after)), a_date_in_the_list_is_listed(date, before, after))

def Laws.a_day_that_is_neither_is_a_business_day(weekday, date, holidays, h1, h2):
  %Equal.sym(Bool, M.weekend(weekday), False{}, h1) :
    {Bool.not(Bool.or(_, M.listed(date, holidays))) == True{} : Bool}
  %Equal.sym(Bool, M.listed(date, holidays), False{}, h2) :
    {Bool.not(Bool.or(False{}, _)) == True{} : Bool}
  {==}

# Stopping the clock
# ------------------

def Laws.a_day_on_which_the_clock_is_stopped_does_not_count(weekday, date, holidays, pauses, h):
  %Equal.sym(Bool, M.stopped(date, pauses), True{}, h) :
    {Bool.and(M.business(weekday, date, holidays), Bool.not(_)) == False{} : Bool}
  Bool.and_false_r(M.business(weekday, date, holidays))

def Laws.with_no_request_every_business_day_counts(weekday, date, holidays):
  Bool.and_true_r(M.business(weekday, date, holidays))

# No day is before itself.
law no_day_is_before_itself:
  for +date: M.Date
  {M.earlier(date, date) == False{} : Bool}

def no_day_is_before_itself(date):
  match date:
    case M.Date{year, month, day}:
      %Equal.sym(Bool, Nat.is_lt(year, year), False{}, N.Nat.lt_irrefl(year)) :
        {Bool.or(_, Bool.and(Nat.is_eq(year, year), Bool.or(Nat.is_lt(month, month), Bool.and(Nat.is_eq(month, month), Nat.is_lt(day, day))))) == False{} : Bool}
      %Equal.sym(Bool, Nat.is_lt(month, month), False{}, N.Nat.lt_irrefl(month)) :
        {Bool.and(Nat.is_eq(year, year), Bool.or(_, Bool.and(Nat.is_eq(month, month), Nat.is_lt(day, day)))) == False{} : Bool}
      %Equal.sym(Bool, Nat.is_lt(day, day), False{}, N.Nat.lt_irrefl(day)) :
        {Bool.and(Nat.is_eq(year, year), Bool.and(Nat.is_eq(month, month), _)) == False{} : Bool}
      %Equal.sym(Bool, Bool.and(Nat.is_eq(month, month), False{}), False{}, Bool.and_false_r(Nat.is_eq(month, month))) :
        {Bool.and(Nat.is_eq(year, year), _) == False{} : Bool}
      Bool.and_false_r(Nat.is_eq(year, year))

def Laws.the_day_of_a_request_still_waiting_is_stopped(day, answered):
  %Equal.sym(Bool, M.earlier(day, day), False{}, no_day_is_before_itself(day)) :
    {Bool.and(Bool.not(_), True{}) == True{} : Bool}
  {==}

def Laws.the_day_of_a_request_answered_later_is_stopped(day, answered, h):
  %Equal.sym(Bool, M.earlier(day, day), False{}, no_day_is_before_itself(day)) :
    {Bool.and(Bool.not(_), Bool.or(False{}, M.earlier(day, answered))) == True{} : Bool}
  h

def Laws.the_day_of_the_answer_is_not_stopped(requested, answered):
  %Equal.sym(Bool, M.earlier(answered, answered), False{}, no_day_is_before_itself(answered)) :
    {Bool.and(M.no_later(requested, answered), Bool.or(False{}, _)) == False{} : Bool}
  Bool.and_false_r(M.no_later(requested, answered))

# "No later than" is "not before", so a day the answer is no later than is not before it.
law not_before_what_is_no_later:
  for +before: Bool
  for h: {Bool.not(before) == True{} : Bool}
  {before == False{} : Bool}

def not_before_what_is_no_later(before, h):
  match before:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, N.Bool.false_is_not_true(h))
    case False{}:
      {==}

def Laws.no_day_from_the_answer_on_is_stopped(date, requested, answered, h):
  %Equal.sym(Bool, M.earlier(date, answered), False{}, not_before_what_is_no_later(M.earlier(date, answered), h)) :
    {Bool.and(M.no_later(requested, date), Bool.or(False{}, _)) == False{} : Bool}
  Bool.and_false_r(M.no_later(requested, date))

def Laws.a_request_answered_the_same_day_stops_nothing(date, day):
  Bool.not_and_self(M.earlier(date, day))

def Laws.the_clock_is_stopped_while_any_request_stops_it(date, before, pause, after, h):
  match before:
    case Nil{}:
      %Equal.sym(Bool, M.stopped_by(date, pause), True{}, h) :
        {Bool.or(_, M.stopped(date, after)) == True{} : Bool}
      {==}
    case p <> rest:
      N.Bool.or_r(M.stopped_by(date, p), M.stopped(date, Laws.together(rest, pause <> after)), Laws.the_clock_is_stopped_while_any_request_stops_it(date, rest, pause, after, h))

def Laws.a_request_that_does_not_stop_a_day_changes_nothing(date, before, pause, after, h):
  match before:
    case Nil{}:
      %Equal.sym(Bool, M.stopped_by(date, pause), False{}, h) :
        {Bool.or(_, M.stopped(date, after)) == M.stopped(date, after) : Bool}
      {==}
    case p <> rest:
      Equal.cong(Bool, Bool, x => Bool.or(M.stopped_by(date, p), x), M.stopped(date, Laws.together(rest, pause <> after)), M.stopped(date, Laws.together(rest, after)), Laws.a_request_that_does_not_stop_a_day_changes_nothing(date, rest, pause, after, h))

def Laws.with_no_request_the_clock_is_not_stopped(date):
  {==}

# Counting the days
# -----------------

def Laws.each_day_of_the_count_is_its_own_day(days, date, weekday, holidays, pauses, place, h):
  match days:
    case 0n:
      match place:
        case 0n:
          Empty.absurd({False{} == M.counts(Laws.on(1n, weekday), M.ahead(1n, date), holidays, pauses) : Bool}, N.Bool.false_is_not_true(h))
        case 1n+p:
          Empty.absurd({False{} == M.counts(Laws.on(2n+p, weekday), M.ahead(2n+p, date), holidays, pauses) : Bool}, N.Bool.false_is_not_true(h))
    case 1n+fewer:
      match place:
        case 0n:
          {==}
        case 1n+p:
          Laws.each_day_of_the_count_is_its_own_day(fewer, M.tomorrow(date), M.next(weekday), holidays, pauses, p, h)

def Laws.the_count_runs_over_as_many_days_as_asked(days, date, weekday, holidays, pauses):
  match days:
    case 0n:
      {==}
    case 1n+fewer:
      Equal.cong(Nat, Nat, x => 1n+x, Laws.length(M.flags(fewer, M.tomorrow(date), M.next(weekday), holidays, pauses)), fewer,
        Laws.the_count_runs_over_as_many_days_as_asked(fewer, M.tomorrow(date), M.next(weekday), holidays, pauses))

# One more day is never the first day ...
def a_later_day_is_not_the_first(found: Nat, e: {M.after(found) == 1n : Nat}) -> Empty:
  match found:
    case 0n:
      zero_is_not_more(0n, e)
    case 1n+days:
      zero_is_not_more(days, Equal.sym(Nat, 1n+days, 0n, Equal.cong(Nat, Nat, less_one, 2n+days, 1n, e)))

# ... and if it is a later one, the day before it was found.
law the_day_before_was_found:
  for +found: Nat
  for +place: Nat
  for e: {M.after(found) == 2n+place : Nat}
  {found == 1n+place : Nat}

def the_day_before_was_found(found, place, e):
  match found:
    case 0n:
      Empty.absurd({0n == 1n+place : Nat}, zero_is_not_more(1n+place, e))
    case 1n+days:
      Equal.cong(Nat, Nat, less_one, 2n+days, 2n+place, e)

def Laws.the_day_found_counts(flags, wanted, place, h):
  match flags:
    case Nil{}:
      Empty.absurd({False{} == True{} : Bool}, zero_is_not_more(place, h))
    case flag <> rest:
      match flag:
        case False{}:
          match place:
            case 0n:
              Empty.absurd({False{} == True{} : Bool}, a_later_day_is_not_the_first(M.nth(rest, wanted), h))
            case 1n+p:
              Laws.the_day_found_counts(rest, wanted, p, the_day_before_was_found(M.nth(rest, wanted), p, h))
        case True{}:
          match wanted:
            case 0n:
              Empty.absurd({Laws.at(True{} <> rest, place) == True{} : Bool}, zero_is_not_more(place, h))
            case 1n+more:
              match more:
                case 0n:
                  match place:
                    case 0n:
                      {==}
                    case 1n+p:
                      Empty.absurd({Laws.at(rest, p) == True{} : Bool}, zero_is_not_more(p, Equal.cong(Nat, Nat, less_one, 1n, 2n+p, h)))
                case 1n+others:
                  match place:
                    case 0n:
                      Empty.absurd({True{} == True{} : Bool}, a_later_day_is_not_the_first(M.nth(rest, 1n+others), h))
                    case 1n+p:
                      Laws.the_day_found_counts(rest, 1n+others, p, the_day_before_was_found(M.nth(rest, 1n+others), p, h))

def Laws.the_day_found_is_the_one_wanted(flags, wanted, place, h):
  match flags:
    case Nil{}:
      Empty.absurd({0n == wanted : Nat}, zero_is_not_more(place, h))
    case flag <> rest:
      match flag:
        case False{}:
          match place:
            case 0n:
              Empty.absurd({0n == wanted : Nat}, a_later_day_is_not_the_first(M.nth(rest, wanted), h))
            case 1n+p:
              Laws.the_day_found_is_the_one_wanted(rest, wanted, p, the_day_before_was_found(M.nth(rest, wanted), p, h))
        case True{}:
          match wanted:
            case 0n:
              Empty.absurd({Laws.counted(1n+place, True{} <> rest) == 0n : Nat}, zero_is_not_more(place, h))
            case 1n+more:
              match more:
                case 0n:
                  match place:
                    case 0n:
                      {==}
                    case 1n+p:
                      Empty.absurd({1n+Laws.counted(1n+p, rest) == 1n : Nat}, zero_is_not_more(p, Equal.cong(Nat, Nat, less_one, 1n, 2n+p, h)))
                case 1n+others:
                  match place:
                    case 0n:
                      Empty.absurd({1n == 2n+others : Nat}, a_later_day_is_not_the_first(M.nth(rest, 1n+others), h))
                    case 1n+p:
                      Equal.cong(Nat, Nat, x => 1n+x, Laws.counted(1n+p, rest), 1n+others,
                        Laws.the_day_found_is_the_one_wanted(rest, 1n+others, p, the_day_before_was_found(M.nth(rest, 1n+others), p, h)))

# One more day stays within one more day looked at.
law a_later_day_is_within_a_longer_list:
  for +found: Nat
  for +days: Nat
  for h: {Nat.is_le(found, days) == True{} : Bool}
  {Nat.is_le(M.after(found), 1n+days) == True{} : Bool}

def a_later_day_is_within_a_longer_list(found, days, h):
  match found:
    case 0n:
      {==}
    case 1n+f:
      h

# The day after a day that was found is a day found.
law a_later_day_is_found:
  for +found: Nat
  for h: {M.found(found) == True{} : Bool}
  {M.found(M.after(found)) == True{} : Bool}

def a_later_day_is_found(found, h):
  match found:
    case 0n:
      Empty.absurd({False{} == True{} : Bool}, N.Bool.false_is_not_true(h))
    case 1n+days:
      {==}

def Laws.a_day_is_found_when_enough_days_count(flags, wanted, h):
  match flags:
    case Nil{}:
      Empty.absurd({False{} == True{} : Bool}, N.Bool.false_is_not_true(h))
    case flag <> rest:
      match flag:
        case False{}:
          a_later_day_is_found(M.nth(rest, 1n+wanted), Laws.a_day_is_found_when_enough_days_count(rest, wanted, h))
        case True{}:
          match wanted:
            case 0n:
              {==}
            case 1n+others:
              a_later_day_is_found(M.nth(rest, 1n+others), Laws.a_day_is_found_when_enough_days_count(rest, others, h))

def Laws.no_day_is_found_past_the_days_looked_at(flags, wanted):
  match flags:
    case Nil{}:
      {==}
    case flag <> rest:
      match flag:
        case False{}:
          a_later_day_is_within_a_longer_list(M.nth(rest, wanted), Laws.length(rest), Laws.no_day_is_found_past_the_days_looked_at(rest, wanted))
        case True{}:
          match wanted:
            case 0n:
              {==}
            case 1n+more:
              match more:
                case 0n:
                  N.Nat.zero_le(Laws.length(rest))
                case 1n+others:
                  a_later_day_is_within_a_longer_list(M.nth(rest, 1n+others), Laws.length(rest), Laws.no_day_is_found_past_the_days_looked_at(rest, 1n+others))

# The time limits
# ---------------

def Laws.the_fifth_counted_day_is_not_looked_for_past_the_35th_business_day(reported, holidays, pauses):
  %Laws.the_count_runs_over_as_many_days_as_asked(M.close_days(reported, holidays), reported, M.weekday(reported), holidays, pauses) :
    {Nat.is_le(M.pay_days(reported, holidays, pauses), _) == True{} : Bool}
  Laws.no_day_is_found_past_the_days_looked_at(M.flags(M.close_days(reported, holidays), reported, M.weekday(reported), holidays, pauses), 5n)

law the_earlier_of_the_two_is_never_after_the_second:
  for +pay: Nat
  for +close: Nat
  {Nat.is_le(M.either(pay, close), close) == True{} : Bool}

def the_earlier_of_the_two_is_never_after_the_second(pay, close):
  match pay:
    case 0n:
      N.Nat.le_refl(close)
    case 1n+days:
      N.Nat.min_le_r(1n+days, close)

def Laws.the_time_limit_is_never_after_the_35th_business_day(reported, holidays, pauses):
  the_earlier_of_the_two_is_never_after_the_second(M.pay_days(reported, holidays, pauses), M.close_days(reported, holidays))

def Laws.a_fifth_counted_day_by_then_is_the_time_limit(pay, close, h):
  N.Nat.min_when_le(1n+pay, close, h)

def Laws.with_no_fifth_counted_day_by_then_the_35th_business_day_is_the_time_limit(close):
  {==}

def Laws.done_on_the_last_day_is_in_time(days, start):
  %Equal.sym(Bool, M.earlier(M.ahead(days, start), M.ahead(days, start)), False{}, no_day_is_before_itself(M.ahead(days, start))) :
    {Bool.not(_) == True{} : Bool}
  {==}

def Laws.nought_is_no_day_found():
  {==}

# Worked cases
# ------------

def Laws.the_rules_began_on_a_monday():
  {==}

def Laws.the_first_day_of_2000_was_a_saturday():
  {==}

def Laws.leap_day_2028_is_a_tuesday():
  {==}

def Laws.the_first_of_march_2100_is_a_monday():
  {==}

def Laws.the_day_after_28_february_2024():
  {==}

def Laws.the_day_after_28_february_2025():
  {==}

def Laws.the_day_after_28_february_2100():
  {==}

def Laws.the_day_after_31_december_2025():
  {==}

def Laws.five_business_days_from_a_thursday():
  {==}

def Laws.thirty_five_business_days_across_easter_and_two_may_holidays():
  {==}

def Laws.fifty_five_days_after_3_april_2025():
  {==}

def Laws.a_request_moves_the_fifth_counted_day():
  {==}

def Laws.a_request_on_the_day_of_the_report_answered_the_next_day_moves_nothing():
  {==}

def Laws.a_request_never_answered_leaves_the_35th_business_day():
  {==}

def Laws.a_bank_holiday_in_one_part_of_the_united_kingdom_is_not_a_business_day():
  {==}

def Laws.and_without_it_the_day_is_one_sooner():
  {==}

def Laws.a_contribution_notified_before_christmas():
  {==}

def Laws.paid_on_the_fifth_business_day():
  {==}

def Laws.paid_the_day_after():
  {==}
