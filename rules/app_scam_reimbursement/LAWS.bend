# The claims, stated over MODEL.bend. Each is open here; PROOF.bend fills every one, and
# `bend PROOF.bend` is the gate. The plain-words reading of each, beside the wording of the
# rules, is in README.md.
#
# The rules' fixed numbers are written out here, not borrowed from the model: the half that
# the receiving firms pay as 2n, the thirteen months as 13n, and 7 October 2024 as the
# year 2024n, the month 10n and the day 7n. The maximum and the maximum excess are facts
# given to the rule or left to the figures on file, so most claims hold for any value
# of them. The worked cases at the
# foot use the values in the regulator's notices, in units of 50 pounds to keep the proof
# checker's numbers small.

import Base
import ./MODEL.bend as M
import ../../base/DATE.bend as D

# What the claims talk about
# --------------------------

# Was it made no more than thirteen months after at least one of these payments?
def within_of_one(+reported: D.Date, payments: +List<M.Payment>) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      Bool.or(M.within(reported, M.made_on(p)), within_of_one(reported, rest))

# One list of payments followed by another.
def followed(before: +List<M.Payment>, rest: +List<M.Payment>) -> +List<M.Payment>:
  match before:
    case Nil{}:
      rest
    case p <> more:
      p <> followed(more, rest)

# The reimbursable payments, added up one by one.
def worth(+lifted: Bool, +timely: Bool, payments: +List<M.Payment>) -> Nat:
  match payments:
    case Nil{}:
      0n
    case p <> rest:
      Nat.add(M.counted(lifted, timely, p), worth(lifted, timely, rest))

# A payment's amount if it went to this firm, nothing if it went to another.
def if_to(same: Bool, pence: Nat) -> Nat:
  match same:
    case True{}:
      pence
    case False{}:
      0n

# The reimbursable payments sent to one firm, added up one by one.
def sent_to(+firm: Nat, +lifted: Bool, +timely: Bool, payments: +List<M.Payment>) -> Nat:
  match payments:
    case Nil{}:
      0n
    case p <> rest:
      match p:
        case M.Payment{+made, +pence, +to, +found}:
          Nat.add(if_to(Nat.is_eq(to, firm), M.counted(lifted, timely, M.Payment{made, pence, to, found})), sent_to(firm, lifted, timely, rest))

# The figure at one place in a list, the first place being 0 (nothing beyond its end).
def entry(xs: +List<Nat>, place: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case x <> rest:
      match place:
        case 0n:
          x
        case 1n+before:
          entry(rest, before)

# The plain sum of rule 5.5: what is shared, times what was sent to the firm, over twice
# the reimbursable payments of the claim, a fraction dropped.
def plain(base: Nat, value: Nat, sent: Nat) -> Nat:
  Nat.div(Nat.mul(base, sent), Nat.mul(2n, value))

# One list of figures followed by another.
def joined(xs: +List<Nat>, ys: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      ys
    case x <> rest:
      x <> joined(rest, ys)

# The same list with its first two entries the other way round.
def swapped(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case a <> Nil{}:
      a <> Nil{}
    case a <> b <> rest:
      b <> a <> rest

# The list xs with two neighbours the other way round: the pair that comes after as many
# entries as `before` has.
def swapped_after(before: +List<Nat>, xs: +List<Nat>) -> +List<Nat>:
  match before:
    case Nil{}:
      swapped(xs)
    case b <> more:
      match xs:
        case Nil{}:
          Nil{}
        case x <> rest:
          x <> swapped_after(more, rest)

# Any reordering of a list. A reordering is made by choosing which entry comes first, then
# which of those left comes second, and so on: `picks` holds the choices, each the place
# (from 0) of the entry to take among those still left (the last, if the place is beyond
# them). When the choices run out the entries still left keep their order. From x followed
# by rest, taken_from gives the entry chosen and left_from the entries not chosen.
def taken_from(rest: +List<Nat>, pick: Nat, x: Nat) -> Nat:
  match rest:
    case Nil{}:
      x
    case r <> more:
      match pick:
        case 0n:
          x
        case 1n+p:
          taken_from(more, p, r)

def left_from(rest: +List<Nat>, pick: Nat, x: Nat) -> +List<Nat>:
  match rest:
    case Nil{}:
      Nil{}
    case r <> more:
      match pick:
        case 0n:
          r <> more
        case 1n+p:
          x <> left_from(more, p, r)

def reordered(picks: +List<Nat>, xs: +List<Nat>) -> +List<Nat>:
  match picks:
    case Nil{}:
      xs
    case +p <> later:
      match xs:
        case Nil{}:
          Nil{}
        case +x <> +rest:
          taken_from(rest, p, x) <> reordered(later, left_from(rest, p, x))

# Any reordering of the payments of a claim, made the same way.
def taken_payment(rest: +List<M.Payment>, pick: Nat, p: M.Payment) -> M.Payment:
  match rest:
    case Nil{}:
      p
    case r <> more:
      match pick:
        case 0n:
          p
        case 1n+q:
          taken_payment(more, q, r)

def left_payments(rest: +List<M.Payment>, pick: Nat, p: M.Payment) -> +List<M.Payment>:
  match rest:
    case Nil{}:
      Nil{}
    case r <> more:
      match pick:
        case 0n:
          r <> more
        case 1n+q:
          p <> left_payments(more, q, r)

def relisted(picks: +List<Nat>, payments: +List<M.Payment>) -> +List<M.Payment>:
  match picks:
    case Nil{}:
      payments
    case +pick <> later:
      match payments:
        case Nil{}:
          Nil{}
        case +p <> +rest:
          taken_payment(rest, pick, p) <> relisted(later, left_payments(rest, pick, p))

# Dates
# -----

# The model counts months from the year 0. These four say the count runs as the calendar
# does. Within a year, the months are counted in order ...
law the_months_of_a_year_are_counted_in_order:
  for +year: Nat
  for +month: Nat
  for +gap: Nat
  {Nat.is_lt(M.months(year, month), M.months(year, 1n+Nat.add(month, gap))) == True{} : Bool}

# ... and every month of a year (the months being numbered up to 12) is counted before
# every month of a later year (numbered from 1).
law every_month_of_an_earlier_year_is_counted_first:
  for +year: Nat
  for +month: Nat
  for +gap: Nat
  for +later_month: Nat
  for h: {Nat.is_le(month, 12n) == True{} : Bool}
  {Nat.is_lt(M.months(year, month), M.months(1n+Nat.add(year, gap), 1n+later_month)) == True{} : Bool}

# Thirteen months after a month before December (numbered 1 to 11) is the month after
# it, a year on ...
law thirteen_months_after_a_month_before_december:
  for +year: Nat
  for +month: Nat
  for h: {Bool.and(Nat.is_le(1n, month), Nat.is_lt(month, 12n)) == True{} : Bool}
  {M.months(1n+year, 1n+month) == Nat.add(13n, M.months(year, month)) : Nat}

# ... and thirteen months after December is the January after next.
law thirteen_months_after_december:
  for +year: Nat
  {M.months(2n+year, 1n) == Nat.add(13n, M.months(year, 12n)) : Nat}

# The time limit, rule 3.11(6)
# ----------------------------

# A report made in the month thirteen months after a payment is within thirteen months of
# it exactly when its day of the month is not after the payment's. So the limit is the day
# with the same number thirteen months on, or the end of that month where it has no such
# day: thirteen months after 30 January is the end of February.
law in_the_thirteenth_month_the_day_of_the_month_decides:
  for +reported_year: Nat
  for +reported_month: Nat
  for +reported_day: Nat
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for h: {M.months(reported_year, reported_month) == Nat.add(13n, M.months(year, month)) : Nat}
  {M.within(D.Date{reported_year, reported_month, reported_day}, D.Date{year, month, day}) == Nat.is_le(reported_day, day) : Bool}

# A report made in any month before that one is within thirteen months, whatever the days ...
law before_the_thirteenth_month_a_report_is_in_time:
  for +reported_year: Nat
  for +reported_month: Nat
  for +reported_day: Nat
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for h: {Nat.is_lt(M.months(reported_year, reported_month), Nat.add(13n, M.months(year, month))) == True{} : Bool}
  {M.within(D.Date{reported_year, reported_month, reported_day}, D.Date{year, month, day}) == True{} : Bool}

# ... and one made in any month after it is not.
law after_the_thirteenth_month_a_report_is_late:
  for +reported_year: Nat
  for +reported_month: Nat
  for +reported_day: Nat
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for +h: {Nat.is_lt(Nat.add(13n, M.months(year, month)), M.months(reported_year, reported_month)) == True{} : Bool}
  {M.within(D.Date{reported_year, reported_month, reported_day}, D.Date{year, month, day}) == False{} : Bool}

# "the date of the final FPS APP scam payment of the claim": a claim is in time exactly
# when it is reported within thirteen months of at least one of its payments, whichever
# that is and wherever it is listed. So the latest payment sets the limit, an earlier one
# never shortens it, and a claim more than thirteen months after every payment is late.
law time_runs_from_the_final_payment:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  {M.in_time(reported, payments) == within_of_one(reported, payments) : Bool}

# So a claim reported more than thirteen months after every one of its payments has no
# reimbursable payment in it.
law a_claim_reported_late_has_nothing_reimbursable:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for h: {within_of_one(reported, payments) == False{} : Bool}
  {M.value(reported, payments) == 0n : Nat}

# The start, rules 3.2 and 3.8
# ----------------------------

# "The implementation date is 7 October 2024." A day in any year before 2024 is before it ...
law a_day_in_an_earlier_year_is_before_the_start:
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for h: {Nat.is_lt(year, 2024n) == True{} : Bool}
  {M.before_the_start(D.Date{year, month, day}) == True{} : Bool}

# ... and so is a day in 2024 in any month before October ...
law a_day_in_2024_before_october_is_before_the_start:
  for +month: Nat
  for +day: Nat
  for h: {Nat.is_lt(month, 10n) == True{} : Bool}
  {M.before_the_start(D.Date{2024n, month, day}) == True{} : Bool}

# ... and so are the first six days of October 2024.
law a_day_in_october_2024_before_the_7th_is_before_the_start:
  for +day: Nat
  for h: {Nat.is_lt(day, 7n) == True{} : Bool}
  {M.before_the_start(D.Date{2024n, 10n, day}) == True{} : Bool}

# 7 October 2024 and every later day of that October are not before it ...
law the_7th_of_october_2024_and_after_is_not_before_the_start:
  for +days_after_the_7th: Nat
  {M.before_the_start(D.Date{2024n, 10n, Nat.add(7n, days_after_the_7th)}) == False{} : Bool}

# ... nor is any day of November or December 2024 ...
law a_day_later_in_2024_is_not_before_the_start:
  for +months_after_november: Nat
  for +day: Nat
  {M.before_the_start(D.Date{2024n, Nat.add(11n, months_after_november), day}) == False{} : Bool}

# ... nor any day of a later year.
law a_day_in_a_later_year_is_not_before_the_start:
  for +years_after_2025: Nat
  for +month: Nat
  for +day: Nat
  {M.before_the_start(D.Date{Nat.add(2025n, years_after_2025), month, day}) == False{} : Bool}

# The figures on file, rules 3.4, 3.7 and 4.15(i)
# ------------------------------------------------

# The regulator's notices come into force on 7 October 2024, and the claim is made when the
# victim reports it, so the figures on file cover a claim reported on 7 October 2024 or
# later. The figures are stated for any `pound`, the pence in a pound: the rule is run
# with 100, and the claims do not depend on it. The day 7 October 2024 and every later day
# of that October are covered ...
law the_figures_on_file_cover_the_7th_of_october_2024_and_after:
  for +days_after_the_7th: Nat
  {M.figures_cover(D.Date{2024n, 10n, Nat.add(7n, days_after_the_7th)}) == True{} : Bool}

# ... and so is any day of November or December 2024 ...
law the_figures_on_file_cover_any_day_of_november_or_december_2024:
  for +months_after_november: Nat
  for +day: Nat
  {M.figures_cover(D.Date{2024n, Nat.add(11n, months_after_november), day}) == True{} : Bool}

# ... and any day of a later year.
law the_figures_on_file_cover_any_day_of_a_later_year:
  for +years_after_2025: Nat
  for +month: Nat
  for +day: Nat
  {M.figures_cover(D.Date{Nat.add(2025n, years_after_2025), month, day}) == True{} : Bool}

# No figure is on file for a claim reported in a year before 2024 ...
law no_figures_are_on_file_for_a_claim_reported_in_an_earlier_year:
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for +h: {Nat.is_lt(year, 2024n) == True{} : Bool}
  {M.figures_cover(D.Date{year, month, day}) == False{} : Bool}

# ... nor in 2024 before October ...
law no_figures_are_on_file_for_a_claim_reported_in_2024_before_october:
  for +month: Nat
  for +day: Nat
  for +h: {Nat.is_lt(month, 10n) == True{} : Bool}
  {M.figures_cover(D.Date{2024n, month, day}) == False{} : Bool}

# ... nor in the first six days of October 2024.
law no_figures_are_on_file_for_a_claim_reported_in_october_2024_before_the_7th:
  for +day: Nat
  for h: {Nat.is_lt(day, 7n) == True{} : Bool}
  {M.figures_cover(D.Date{2024n, 10n, day}) == False{} : Bool}

# The first day the figures cover is 7 October 2024, and a pound is 100 pence.
law the_figures_on_file_begin_on_the_7th_of_october_2024:
  {M.figures_from() == D.Date{2024n, 10n, 7n} : D.Date}

law a_pound_is_a_hundred_pence:
  {M.pence_in_a_pound() == 100n : Nat}

# Where the figures cover the day, the maximum on file is 85,000 pounds and the maximum
# excess on file is 100 pounds.
law the_maximum_on_file_is_85000_pounds:
  for +reported: D.Date
  for +pound: Nat
  for h: {M.figures_cover(reported) == True{} : Bool}
  {M.maximum_on_file(reported, pound) == Nat.mul(85n, Nat.mul(1000n, pound)) : Nat}

law the_maximum_excess_on_file_is_100_pounds:
  for +reported: D.Date
  for +pound: Nat
  for h: {M.figures_cover(reported) == True{} : Bool}
  {M.maximum_excess_on_file(reported, pound) == Nat.mul(100n, pound) : Nat}

# A figure given is used whatever is on file, and is never refused for want of one on file.
law a_maximum_given_is_the_maximum_used:
  for +reported: D.Date
  for +given: Nat
  for +pound: Nat
  {M.maximum_used(reported, M.Given{given}, pound) == given : Nat}

law a_maximum_excess_given_is_the_maximum_excess_used:
  for +reported: D.Date
  for +given: Nat
  for +pound: Nat
  {M.maximum_excess_used(reported, M.Given{given}, pound) == given : Nat}

law a_figure_given_is_known_on_any_day:
  for +reported: D.Date
  for +given: Nat
  {M.figure_known(reported, M.Given{given}) == True{} : Bool}

# Leaving a figure out gives exactly the answer that giving the figure on file would give.
law a_maximum_left_out_is_the_maximum_given_as_on_file:
  for +reported: D.Date
  for +pound: Nat
  for h: {M.figures_cover(reported) == True{} : Bool}
  {M.maximum_used(reported, M.Omitted{}, pound) == M.maximum_used(reported, M.Given{Nat.mul(85n, Nat.mul(1000n, pound))}, pound) : Nat}

law a_maximum_excess_left_out_is_the_maximum_excess_given_as_on_file:
  for +reported: D.Date
  for +pound: Nat
  for h: {M.figures_cover(reported) == True{} : Bool}
  {M.maximum_excess_used(reported, M.Omitted{}, pound) == M.maximum_excess_used(reported, M.Given{Nat.mul(100n, pound)}, pound) : Nat}

# So the victim is paid, and each receiving firm owes, the same whether the two figures are
# left out or given as the ones on file.
law with_the_figures_left_out_the_victim_is_paid_what_the_figures_on_file_give:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +chosen: Nat
  for +pound: Nat
  for +h: {M.figures_cover(reported) == True{} : Bool}
  {M.to_victim(reported, payments, M.maximum_used(reported, M.Omitted{}, pound), M.maximum_excess_used(reported, M.Omitted{}, pound), chosen)
    == M.to_victim(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), Nat.mul(100n, pound), chosen) : Nat}

law with_the_figures_left_out_each_firm_owes_what_the_figures_on_file_give:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +pound: Nat
  for +h: {M.figures_cover(reported) == True{} : Bool}
  {M.firms_owe(reported, payments, M.maximum_used(reported, M.Omitted{}, pound), M.maximum_excess_used(reported, M.Omitted{}, pound))
    == M.firms_owe(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), Nat.mul(100n, pound)) : +List<Nat>}

# Past the covered period there is a refusal: a figure left out, with none on file for the
# day, has no figure to use.
law a_figure_left_out_is_refused_where_none_is_on_file:
  for +reported: D.Date
  for h: {M.figures_cover(reported) == False{} : Bool}
  {M.figure_known(reported, M.Omitted{}) == False{} : Bool}

law a_figure_left_out_is_refused_for_a_claim_reported_on_6_october_2024:
  {M.figure_known(D.Date{2024n, 10n, 6n}, M.Omitted{}) == False{} : Bool}

law a_figure_left_out_is_used_for_a_claim_reported_on_7_october_2024:
  {M.figure_known(D.Date{2024n, 10n, 7n}, M.Omitted{}) == True{} : Bool}

# Each payment, rules 3.6, 3.8 and 3.11
# -------------------------------------

# A payment made on or after 7 October 2024, in a claim reported in time, about which no
# ground was found, is reimbursable, whatever was found about vulnerability.
law with_no_ground_found_a_payment_is_reimbursable:
  for +lifted: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  for h: {M.before_the_start(made) == False{} : Bool}
  {M.reimbursable(lifted, True{}, M.Payment{made, pence, firm, M.Found{False{}, False{}, False{}, False{}, False{}, vulnerable, impact, affected}}) == True{} : Bool}

# Rule 3.11(1). Gross negligence refuses a payment where the exception has not been lifted
# from the claim and the victim was not vulnerable when the payment was authorised ...
law gross_negligence_refuses_a_payment:
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +impact: Bool
  for +affected: Bool
  {M.reimbursable(False{}, timely, M.Payment{made, pence, firm, M.Found{True{}, party, dishonest, dispute, unlawful, False{}, impact, affected}}) == False{} : Bool}

# ... but not a payment authorised while the victim was vulnerable ...
law but_not_a_payment_made_while_the_victim_was_vulnerable:
  for +lifted: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +impact: Bool
  for +affected: Bool
  for h: {M.before_the_start(made) == False{} : Bool}
  {M.reimbursable(lifted, True{}, M.Payment{made, pence, firm, M.Found{negligent, False{}, False{}, False{}, False{}, True{}, impact, affected}}) == True{} : Bool}

# ... nor any payment of a claim from which the exception has been lifted (rule 3.6).
law nor_any_payment_once_the_exception_is_lifted:
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  for h: {M.before_the_start(made) == False{} : Bool}
  {M.reimbursable(True{}, True{}, M.Payment{made, pence, firm, M.Found{negligent, False{}, False{}, False{}, False{}, vulnerable, impact, affected}}) == True{} : Bool}

# Rule 3.6: one payment made while the victim was vulnerable, where that had a material
# impact, lifts the exception from the whole claim, wherever the payment is listed ...
law one_payment_made_while_vulnerable_with_material_impact_lifts_the_exception:
  for +before: +List<M.Payment>
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +affected: Bool
  for +after: +List<M.Payment>
  {M.lifted(followed(before, M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, True{}, True{}, affected}} <> after)) == True{} : Bool}

# ... and a payment without both leaves the claim as it was.
law a_payment_without_material_impact_lifts_nothing:
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +affected: Bool
  for +rest: +List<M.Payment>
  {M.lifted(M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, False{}, affected}} <> rest) == M.lifted(rest) : Bool}

law a_payment_made_while_not_vulnerable_lifts_nothing:
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +impact: Bool
  for +affected: Bool
  for +rest: +List<M.Payment>
  {M.lifted(M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, False{}, impact, affected}} <> rest) == M.lifted(rest) : Bool}

# Rule 3.11(2) to (5). Each of the other grounds refuses a payment on its own, whatever
# else was found, vulnerable or not.
law being_party_to_the_fraud_refuses_a_payment:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  {M.reimbursable(lifted, timely, M.Payment{made, pence, firm, M.Found{negligent, True{}, dishonest, dispute, unlawful, vulnerable, impact, affected}}) == False{} : Bool}

law claiming_dishonestly_refuses_a_payment:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  {M.reimbursable(lifted, timely, M.Payment{made, pence, firm, M.Found{negligent, party, True{}, dispute, unlawful, vulnerable, impact, affected}}) == False{} : Bool}

law a_private_civil_dispute_refuses_a_payment:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  {M.reimbursable(lifted, timely, M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, True{}, unlawful, vulnerable, impact, affected}}) == False{} : Bool}

law an_unlawful_purpose_refuses_a_payment:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  {M.reimbursable(lifted, timely, M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, True{}, vulnerable, impact, affected}}) == False{} : Bool}

# Rule 3.11(6). No payment of a claim reported late is reimbursable ...
law no_payment_of_a_late_claim_is_reimbursable:
  for +lifted: Bool
  for +payment: M.Payment
  {M.reimbursable(lifted, False{}, payment) == False{} : Bool}

# ... and rule 3.8: nor is a payment made before 7 October 2024.
law a_payment_before_the_start_is_not_reimbursable:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +found: M.Found
  for h: {M.before_the_start(made) == True{} : Bool}
  {M.reimbursable(lifted, timely, M.Payment{made, pence, firm, found}) == False{} : Bool}

# The grounds the answer names for a payment are the tests it failed, each under its own name.
law each_ground_is_named_for_its_own_test:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  {M.grounds(lifted, timely, M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}})
    == M.Grounds{Bool.and(negligent, Bool.and(Bool.not(lifted), Bool.not(vulnerable))), party, dishonest, dispute, unlawful, Bool.not(timely), M.before_the_start(made)} : M.Grounds}

# What each firm was sent, rule 5.5
# ---------------------------------

# A reimbursable payment counts in full ...
law a_reimbursable_payment_counts_in_full:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +found: M.Found
  for h: {M.reimbursable(lifted, timely, M.Payment{made, pence, firm, found}) == True{} : Bool}
  {M.counted(lifted, timely, M.Payment{made, pence, firm, found}) == pence : Nat}

# ... and one that is not reimbursable counts for nothing.
law a_payment_that_is_not_reimbursable_counts_for_nothing:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +found: M.Found
  for h: {M.reimbursable(lifted, timely, M.Payment{made, pence, firm, found}) == False{} : Bool}
  {M.counted(lifted, timely, M.Payment{made, pence, firm, found}) == 0n : Nat}

# "the total value of Reimbursable FPS APP scam payments sent to that Receiving PSP": each
# firm's figure is the reimbursable payments sent to it, and to no other firm, added up ...
law each_firms_figure_is_the_reimbursable_payments_sent_to_it:
  for +firm: Nat
  for +lifted: Bool
  for +timely: Bool
  for +payments: +List<M.Payment>
  {entry(M.tally(lifted, timely, payments), firm) == sent_to(firm, lifted, timely, payments) : Nat}

# ... and "the total value of Reimbursable FPS APP scam payments in the FPS APP scam
# claim": the firms' figures together are the reimbursable payments of the claim.
law the_firms_figures_add_up_to_the_reimbursable_payments:
  for +lifted: Bool
  for +timely: Bool
  for +payments: +List<M.Payment>
  {M.total(M.tally(lifted, timely, payments)) == worth(lifted, timely, payments) : Nat}

# For a claim, each payment is judged on whether the claim was reported in time and on
# whether the exception is lifted from it: the reimbursable payments of the claim are the
# payments that are reimbursable given those two facts about it, added up ...
law the_reimbursable_payments_of_a_claim:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  {M.value(reported, payments) == worth(M.lifted(payments), M.in_time(reported, payments), payments) : Nat}

# ... and each firm's figure for the claim is the ones among them that were sent to it.
law what_each_firm_was_sent_on_a_claim:
  for +firm: Nat
  for +reported: D.Date
  for +payments: +List<M.Payment>
  {entry(M.sent(reported, payments), firm) == sent_to(firm, M.lifted(payments), M.in_time(reported, payments), payments) : Nat}

# Every penny claimed is either reimbursable or not.
law every_penny_claimed_is_reimbursable_or_not:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  {Nat.add(M.value(reported, payments), M.not_reimbursable(reported, payments)) == M.claimed(payments) : Nat}

# The order of the payments
# -------------------------

# List the payments of a claim in any order at all, and the claim is the same claim. It is
# in time or not as before ...
law however_the_payments_are_listed_the_claim_is_in_time_or_not_as_before:
  for +reported: D.Date
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.in_time(reported, relisted(picks, payments)) == M.in_time(reported, payments) : Bool}

# ... the exception is lifted or not as before ...
law however_the_payments_are_listed_the_exception_is_lifted_or_not_as_before:
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.lifted(relisted(picks, payments)) == M.lifted(payments) : Bool}

# ... and the excess is barred or not as before. Each payment is judged on what was found
# about it and on those first two facts about the claim (M.grounds is given nothing else),
# so each payment is reimbursable or not as before.
law however_the_payments_are_listed_the_excess_is_barred_or_not_as_before:
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.barred(relisted(picks, payments)) == M.barred(payments) : Bool}

# Each receiving firm was sent what it was sent before. Every amount in the answer for the
# claim is worked out from this list and from whether the excess is barred, so every one
# of them is as before.
law however_the_payments_are_listed_each_firm_was_sent_the_same:
  for +reported: D.Date
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.sent(reported, relisted(picks, payments)) == M.sent(reported, payments) : +List<Nat>}

# So are the two totals that are added up payment by payment.
law however_the_payments_are_listed_the_same_is_claimed:
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.claimed(relisted(picks, payments)) == M.claimed(payments) : Nat}

law however_the_payments_are_listed_the_same_is_not_reimbursable:
  for +reported: D.Date
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.not_reimbursable(reported, relisted(picks, payments)) == M.not_reimbursable(reported, payments) : Nat}

# The amount, rule 4.15
# ---------------------

# Never more than the maximum, whatever the facts (rule 3.7).
law never_more_than_the_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.to_victim(reported, payments, maximum, maximum_excess, chosen), maximum) == True{} : Bool}

# Never more than the reimbursable payments.
law never_more_than_the_reimbursable_payments:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.value(reported, payments)) == True{} : Bool}

# The excess taken is never more than the maximum excess, whatever the firm chose.
law the_excess_is_never_more_than_the_maximum_excess:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.excess_taken(reported, payments, maximum, maximum_excess, chosen), maximum_excess) == True{} : Bool}

# Rule 4.15(iii): one payment made while the victim was vulnerable, where that affected
# their ability to protect themselves, bars the excess, wherever the payment is listed ...
law one_payment_made_while_vulnerable_and_affected_bars_the_excess:
  for +before: +List<M.Payment>
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +impact: Bool
  for +after: +List<M.Payment>
  {M.barred(followed(before, M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, True{}, impact, True{}}} <> after)) == True{} : Bool}

# ... and a payment without both leaves the claim as it was.
law a_payment_where_vulnerability_did_not_affect_the_victim_bars_nothing:
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +rest: +List<M.Payment>
  {M.barred(M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, False{}}} <> rest) == M.barred(rest) : Bool}

law a_payment_made_while_not_vulnerable_bars_nothing:
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +impact: Bool
  for +affected: Bool
  for +rest: +List<M.Payment>
  {M.barred(M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, False{}, impact, affected}} <> rest) == M.barred(rest) : Bool}

# Where the excess is barred none is taken, whatever the firm chose ...
law where_the_excess_is_barred_none_is_taken:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {M.barred(payments) == True{} : Bool}
  {M.excess_taken(reported, payments, maximum, maximum_excess, chosen) == 0n : Nat}

# ... so the victim is paid the reimbursable payments up to the maximum.
law where_the_excess_is_barred_the_reimbursable_payments_are_paid_up_to_the_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {M.barred(payments) == True{} : Bool}
  {M.to_victim(reported, payments, maximum, maximum_excess, chosen) == Nat.min(M.value(reported, payments), maximum) : Nat}

# Every penny of the reimbursable payments is in one of three places: paid to the victim,
# taken as the excess, or above the maximum. Nothing else comes off, and a claim smaller
# than the excess leaves nought, not less than nought.
law the_payment_the_excess_and_the_part_above_the_maximum_make_the_reimbursable_payments:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.add(Nat.add(M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.excess_taken(reported, payments, maximum, maximum_excess, chosen)),
           M.over_maximum(reported, payments, maximum))
    == M.value(reported, payments) : Nat}

# The maximum first, then the excess: where an excess is open to the firm, reimbursable
# payments at or above the maximum give the maximum less the excess, however far above.
law at_or_above_the_maximum_the_excess_comes_off_the_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for b: {M.barred(payments) == False{} : Bool}
  for h: {Nat.is_le(maximum, M.value(reported, payments)) == True{} : Bool}
  {M.to_victim(reported, payments, maximum, maximum_excess, chosen) == Nat.sub(maximum, Nat.min(chosen, maximum_excess)) : Nat}

# Within the maximum and with no excess chosen, the whole of the reimbursable payments.
law within_the_maximum_with_no_excess_the_whole_of_the_reimbursable_payments:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for h: {Nat.is_le(M.value(reported, payments), maximum) == True{} : Bool}
  {M.to_victim(reported, payments, maximum, maximum_excess, 0n) == M.value(reported, payments) : Nat}

# More in reimbursable payments never gives less, however each sum is spread over the
# receiving firms.
law more_in_reimbursable_payments_never_gives_less:
  for +barred: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +smaller: +List<Nat>
  for +bigger: +List<Nat>
  for h: {Nat.is_le(M.total(smaller), M.total(bigger)) == True{} : Bool}
  {Nat.is_le(M.required(barred, maximum, maximum_excess, chosen, smaller),
             M.required(barred, maximum, maximum_excess, chosen, bigger)) == True{} : Bool}

# A bigger excess never gives more.
law a_bigger_excess_never_gives_more:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +extra: Nat
  {Nat.is_le(M.to_victim(reported, payments, maximum, maximum_excess, Nat.add(chosen, extra)),
             M.to_victim(reported, payments, maximum, maximum_excess, chosen)) == True{} : Bool}

# A claim with nothing reimbursable in it requires nothing: no payment to the victim, no
# excess, no contribution, and nothing counted as above the maximum.
law with_nothing_reimbursable_nothing_is_paid:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {M.value(reported, payments) == 0n : Nat}
  {M.to_victim(reported, payments, maximum, maximum_excess, chosen) == 0n : Nat}

law with_nothing_reimbursable_no_excess_is_taken:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {M.value(reported, payments) == 0n : Nat}
  {M.excess_taken(reported, payments, maximum, maximum_excess, chosen) == 0n : Nat}

law with_nothing_reimbursable_no_firm_owes_anything:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for h: {M.value(reported, payments) == 0n : Nat}
  {M.firms_owe_in_all(reported, payments, maximum, maximum_excess) == 0n : Nat}

law with_nothing_reimbursable_nothing_is_above_the_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for h: {M.value(reported, payments) == 0n : Nat}
  {M.over_maximum(reported, payments, maximum) == 0n : Nat}

# Where the firm's own figures break the rules
# --------------------------------------------

# The excess the firm entered is the part the rules allow and the part they do not.
law the_excess_entered_is_the_part_allowed_and_the_part_not:
  for +barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.add(M.excess_allowed(barred, maximum_excess, chosen), M.excess_refused(barred, maximum_excess, chosen)) == chosen : Nat}

# With neither warning, the excess entered is allowed in full.
law with_neither_warning_the_excess_entered_is_allowed_in_full:
  for +barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  for h1: {M.excess_over_the_limit(barred, maximum_excess, chosen) == False{} : Bool}
  for h2: {M.excess_where_barred(barred, chosen) == False{} : Bool}
  {M.excess_allowed(barred, maximum_excess, chosen) == chosen : Nat}

# An excess above the maximum excess is cut down to it (rule 4.15(i)) ...
law an_excess_above_the_maximum_excess_is_cut_down_to_it:
  for +barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {M.excess_over_the_limit(barred, maximum_excess, chosen) == True{} : Bool}
  {M.excess_allowed(barred, maximum_excess, chosen) == maximum_excess : Nat}

# ... and an excess entered where the excess is barred is not allowed at all (rule 4.15(iii)).
law an_excess_where_it_is_barred_is_not_allowed_at_all:
  for +barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {M.excess_where_barred(barred, chosen) == True{} : Bool}
  {M.excess_refused(barred, maximum_excess, chosen) == chosen : Nat}

# A figure the firm used and the figure the rules give: the one, with what it falls short
# by, is the other, with what it goes over by.
law a_figure_and_its_shortfall_are_the_ruled_figure_and_the_overshoot:
  for +actual: Nat
  for +ruled: Nat
  {Nat.add(actual, M.less_than(actual, ruled)) == Nat.add(ruled, M.more_than(actual, ruled)) : Nat}

# A figure said to agree is the ruled figure ...
law a_figure_that_agrees_is_the_ruled_figure:
  for +actual: Nat
  for +ruled: Nat
  for h: {M.agrees(actual, ruled) == True{} : Bool}
  {actual == ruled : Nat}

# ... and one said not to agree is over or short by at least a penny.
law a_figure_that_does_not_agree_is_over_or_short:
  for +actual: Nat
  for +ruled: Nat
  for h: {M.agrees(actual, ruled) == False{} : Bool}
  {Nat.is_lt(0n, Nat.add(M.more_than(actual, ruled), M.less_than(actual, ruled))) == True{} : Bool}

# A claim on a receiving firm where the victim was paid short, rule 5.1 and SR1 5.12
# ----------------------------------------------------------------------------------

# While the victim has been paid less than the rules require, no sum claimed from a
# receiving firm agrees, not even the contribution on full payment.
law no_claim_on_a_receiving_firm_agrees_while_the_victim_is_paid_short:
  for +paid: Nat
  for +required: Nat
  for +claimed: Nat
  for +owes: Nat
  for h: {Nat.is_lt(paid, required) == True{} : Bool}
  {M.claim_agrees(M.Given{paid}, required, claimed, owes) == False{} : Bool}

# Paid what the rules require, or more, a claim agrees exactly when it is the contribution ...
law with_the_victim_paid_in_full_a_claim_is_set_beside_the_contribution:
  for +paid: Nat
  for +required: Nat
  for +claimed: Nat
  for +owes: Nat
  for h: {Nat.is_lt(paid, required) == False{} : Bool}
  {M.claim_agrees(M.Given{paid}, required, claimed, owes) == M.agrees(claimed, owes) : Bool}

# ... and so it does when nothing is said about what the victim was paid.
law with_nothing_said_of_what_was_paid_a_claim_is_set_beside_the_contribution:
  for +required: Nat
  for +claimed: Nat
  for +owes: Nat
  {M.claim_agrees(M.Omitted{}, required, claimed, owes) == M.agrees(claimed, owes) : Bool}

# The cap on a short payment is never more than half of what was paid, nor than half of
# what was required (SR1 paragraph 5.12: "50% of the lower of") ...
law the_cap_is_never_more_than_half_of_what_was_paid:
  for +paid: Nat
  for +required: Nat
  for +owes: Nat
  {Nat.is_le(Nat.mul(2n, M.cap_when_short(M.Given{paid}, required, owes)), paid) == True{} : Bool}

law the_cap_is_never_more_than_half_of_what_was_required:
  for +paid: Nat
  for +required: Nat
  for +owes: Nat
  {Nat.is_le(Nat.mul(2n, M.cap_when_short(M.Given{paid}, required, owes)), required) == True{} : Bool}

# ... nor than the contribution on full payment ...
law the_cap_is_never_more_than_the_contribution_on_full_payment:
  for +paid: Nat
  for +required: Nat
  for +owes: Nat
  {Nat.is_le(M.cap_when_short(M.Given{paid}, required, owes), owes) == True{} : Bool}

# ... and while the victim is short it is the lower of half of what was paid, a fraction
# dropped, and that contribution.
law while_the_victim_is_short_the_cap_is_half_of_what_was_paid_or_the_contribution_if_lower:
  for +paid: Nat
  for +required: Nat
  for +owes: Nat
  for h: {Nat.is_lt(paid, required) == True{} : Bool}
  {M.cap_when_short(M.Given{paid}, required, owes) == Nat.min(Nat.div(paid, 2n), owes) : Nat}

# "attributable to": however what was paid is shared, a firm's payments are attributed at
# least what the other firms' payments cannot take up. The cap is settled where that least
# gives the figure the whole payment would. So it is for a firm sent all the reimbursable
# payments, for any firm where nothing was paid, and for a firm that owes nothing on full
# payment, as one sent none of them does.
law a_firm_sent_all_the_reimbursable_payments_has_a_settled_cap:
  for +paid: Nat
  for +required: Nat
  for +value: Nat
  for +owes: Nat
  {M.cap_settled(M.Given{paid}, required, value, value, owes) == True{} : Bool}

law with_nothing_paid_every_cap_is_settled:
  for +required: Nat
  for +sent: Nat
  for +value: Nat
  for +owes: Nat
  {M.cap_settled(M.Given{0n}, required, sent, value, owes) == True{} : Bool}

law a_firm_that_owes_nothing_on_full_payment_has_a_settled_cap:
  for +paid: Nat
  for +required: Nat
  for +sent: Nat
  for +value: Nat
  {M.cap_settled(M.Given{paid}, required, sent, value, 0n) == True{} : Bool}

# Where a cap is settled, every sum that could be attributed to the firm's payments, from
# the least to the whole of what was paid, gives the same figure ...
law where_a_cap_is_settled_every_way_of_sharing_what_was_paid_gives_the_same_one:
  for +paid: Nat
  for +required: Nat
  for +sent: Nat
  for +value: Nat
  for +owes: Nat
  for +share: Nat
  for h1: {M.cap_settled(M.Given{paid}, required, sent, value, owes) == True{} : Bool}
  for h2: {Nat.is_le(Nat.sub(Nat.min(paid, value), Nat.sub(value, sent)), share) == True{} : Bool}
  for h3: {Nat.is_le(share, Nat.min(paid, value)) == True{} : Bool}
  {M.cap_on(share, owes) == M.cap_on(Nat.min(paid, value), owes) : Nat}

# ... and it is the cap given, where the victim is short and no more is required than is
# reimbursable ...
law the_cap_given_is_the_one_the_whole_payment_gives:
  for +paid: Nat
  for +required: Nat
  for +value: Nat
  for +owes: Nat
  for +h1: {Nat.is_lt(paid, required) == True{} : Bool}
  for h2: {Nat.is_le(required, value) == True{} : Bool}
  {M.cap_when_short(M.Given{paid}, required, owes) == M.cap_on(Nat.min(paid, value), owes) : Nat}

# ... and where the least gives less than that, none is settled.
law where_the_sharing_would_change_the_cap_none_is_settled:
  for +paid: Nat
  for +required: Nat
  for +sent: Nat
  for +value: Nat
  for +owes: Nat
  for h: {Nat.is_lt(M.cap_on(Nat.sub(Nat.min(paid, value), Nat.sub(value, sent)), owes), M.cap_on(Nat.min(paid, value), owes)) == True{} : Bool}
  {M.cap_settled(M.Given{paid}, required, sent, value, owes) == False{} : Bool}

# The receiving firms' contributions, rules 5.5 and 5.6
# -----------------------------------------------------

# Rule 5.6 in its own words: where an excess was open to the sending firm, what is shared
# is "the lower of" the reimbursable payments "reduced by the maximum claim excess value"
# and the maximum "reduced by the maximum claim excess value". The excess the firm chose is
# not among the things M.shared and M.firms_owe are given, so it cannot change a
# contribution.
law what_is_shared_is_the_lower_of_the_two_each_less_the_maximum_excess:
  for +maximum: Nat
  for +maximum_excess: Nat
  for +value: Nat
  {M.shared(False{}, maximum, maximum_excess, value) == Nat.min(Nat.sub(value, maximum_excess), Nat.sub(maximum, maximum_excess)) : Nat}

# Where the excess is barred nothing is deducted: what is shared is what is paid.
law where_the_excess_is_barred_what_is_shared_is_what_is_paid:
  for +maximum: Nat
  for +maximum_excess: Nat
  for +value: Nat
  {M.shared(True{}, maximum, maximum_excess, value) == Nat.min(value, maximum) : Nat}

# What the receiving firms owe on a claim is that amount shared out over the firms' own
# figures. Where the excess is barred it is the reimbursable payments up to the maximum
# that are shared out ...
law where_the_excess_is_barred_the_firms_share_the_payments_up_to_the_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for h: {M.barred(payments) == True{} : Bool}
  {M.firms_owe(reported, payments, maximum, maximum_excess)
    == M.contributions(Nat.min(M.value(reported, payments), maximum), M.value(reported, payments), M.sent(reported, payments)) : +List<Nat>}

# ... and on any other claim it is that less the maximum excess.
law on_any_other_claim_the_firms_share_it_less_the_maximum_excess:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for h: {M.barred(payments) == False{} : Bool}
  {M.firms_owe(reported, payments, maximum, maximum_excess)
    == M.contributions(Nat.sub(Nat.min(M.value(reported, payments), maximum), maximum_excess), M.value(reported, payments), M.sent(reported, payments)) : +List<Nat>}

# Wherever a firm comes in the list, its figure is its own contribution, and the figures
# for the firms before and after it are theirs.
law every_firm_wherever_listed_gets_its_own_contribution:
  for +base: Nat
  for +value: Nat
  for +before: +List<Nat>
  for +s: Nat
  for +after: +List<Nat>
  {M.contributions(base, value, joined(before, s <> after))
    == joined(M.contributions(base, value, before), M.contribution(base, value, s) <> M.contributions(base, value, after)) : +List<Nat>}

# The model works a contribution out a step at a time, so that a large claim never needs a
# number too large to hold. The answer is the plain sum of rule 5.5, for every claim.
law worked_out_step_by_step_or_in_one_sum_the_contribution_is_the_same:
  for +base: Nat
  for +value: Nat
  for +sent: Nat
  {M.contribution(base, 1n+value, sent) == plain(base, 1n+value, sent) : Nat}

# "a proportion of half": a firm's contribution, times twice the reimbursable payments of
# the claim, is not more than what is shared times what was sent to that firm ...
law no_firm_is_asked_for_more_than_its_proportion_of_half:
  for +base: Nat
  for +value: Nat
  for +sent: Nat
  {Nat.is_le(Nat.mul(M.contribution(base, value, sent), Nat.mul(2n, value)), Nat.mul(base, sent)) == True{} : Bool}

# ... and a penny more would be too much: only a fraction of a penny is dropped.
law nor_for_a_whole_penny_less:
  for +base: Nat
  for +value: Nat
  for +sent: Nat
  {Nat.is_lt(Nat.mul(base, sent), Nat.mul(1n+M.contribution(base, 1n+value, sent), Nat.mul(2n, 1n+value))) == True{} : Bool}

# A firm that was sent all the reimbursable payments owes exactly half of what is shared,
# an odd penny dropped.
law a_firm_sent_the_whole_claim_owes_half:
  for +base: Nat
  for +value: Nat
  {M.contribution(base, 1n+value, 1n+value) == Nat.div(base, 2n) : Nat}

# However many receiving firms there are, together they pay no more than half of what
# the sending firm must pay the victim: the sending firm always bears at least half.
law the_sending_firm_bears_at_least_half:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(Nat.mul(2n, M.firms_owe_in_all(reported, payments, maximum, maximum_excess)),
             M.to_victim(reported, payments, maximum, maximum_excess, chosen)) == True{} : Bool}

# What the receiving firms owe and what is left with the sending firm add up to what the
# sending firm must pay the victim.
law what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.add(M.sending_firm_bears(reported, payments, maximum, maximum_excess, chosen), M.firms_owe_in_all(reported, payments, maximum, maximum_excess))
    == M.to_victim(reported, payments, maximum, maximum_excess, chosen) : Nat}

# The order in which the receiving firms are numbered makes no difference. Reorder the
# firms' figures in any way at all, and each firm's contribution moves with its figure ...
law however_the_firms_are_ordered_each_keeps_its_contribution:
  for +barred: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +picks: +List<Nat>
  for +sent: +List<Nat>
  {M.owed(barred, maximum, maximum_excess, reordered(picks, sent))
    == reordered(picks, M.owed(barred, maximum, maximum_excess, sent)) : +List<Nat>}

# ... while what the victim is paid stays as it was.
law however_the_firms_are_ordered_the_payment_is_the_same:
  for +barred: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +picks: +List<Nat>
  for +sent: +List<Nat>
  {M.required(barred, maximum, maximum_excess, chosen, reordered(picks, sent))
    == M.required(barred, maximum, maximum_excess, chosen, sent) : Nat}

# The simplest reordering, said directly: turn any two neighbours round, wherever they are,
# and the same two contributions turn round with them while every other stays as it was.
law turning_two_firms_round_turns_their_contributions_round:
  for +barred: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +before: +List<Nat>
  for +a: Nat
  for +b: Nat
  for +after: +List<Nat>
  {M.owed(barred, maximum, maximum_excess, joined(before, b <> a <> after))
    == swapped_after(before, M.owed(barred, maximum, maximum_excess, joined(before, a <> b <> after))) : +List<Nat>}

# Linked claims, rule 4.4
# -----------------------

# What is paid on a claim and the excess taken from it are, together, its reimbursable
# payments up to the maximum. That is what a claim uses of the one maximum.
law what_is_paid_and_the_excess_taken_are_the_payments_up_to_the_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.add(M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.excess_taken(reported, payments, maximum, maximum_excess, chosen))
    == Nat.min(M.value(reported, payments), maximum) : Nat}

# On a linked claim the victim is paid its reimbursable payments up to what is left of
# the maximum. The excess the firm entered is not among the things M.linked_to_victim is
# given, so no new excess is taken, whatever was entered and whoever the victim is.
law a_linked_claim_is_paid_up_to_what_is_left_of_the_maximum_with_no_new_excess:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)
    == Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))) : Nat}

# No excess is allowed on a linked claim, and none is taken, whatever was entered.
law no_excess_is_allowed_on_a_linked_claim:
  for +chosen: Nat
  {M.linked_excess_allowed(chosen) == 0n : Nat}

law no_excess_is_taken_on_a_linked_claim:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {M.linked_excess_taken(reported, payments, maximum, paid_before, excess_before) == 0n : Nat}

# An excess entered on a linked claim is not allowed, any of it ...
law an_excess_entered_on_a_linked_claim_is_not_allowed_at_all:
  for +chosen: Nat
  {M.linked_excess_refused(chosen) == chosen : Nat}

# ... and the answer says so ...
law an_excess_entered_on_a_linked_claim_is_flagged:
  for +chosen: Nat
  {M.excess_on_a_linked_claim(True{}, 1n+chosen) == True{} : Bool}

# ... but not where none was entered, or the claim is not linked to another.
law a_linked_claim_with_no_excess_entered_is_not_flagged:
  {M.excess_on_a_linked_claim(True{}, 0n) == False{} : Bool}

law a_claim_that_is_not_linked_is_not_flagged:
  for +chosen: Nat
  {M.excess_on_a_linked_claim(False{}, chosen) == False{} : Bool}

# On a linked claim the warning that the excess entered is above the maximum excess is not
# given, whatever was entered: no excess at all is open to the firm, and the warning above
# says so ...
law on_a_linked_claim_no_warning_of_an_excess_above_the_maximum_excess_is_given:
  for +barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  {M.excess_over_the_limit_on(True{}, barred, maximum_excess, chosen) == False{} : Bool}

# ... and on any other claim the warning is the one for a single claim.
law on_a_claim_that_is_not_linked_the_warning_is_the_one_for_a_single_claim:
  for +barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  {M.excess_over_the_limit_on(False{}, barred, maximum_excess, chosen) == M.excess_over_the_limit(barred, maximum_excess, chosen) : Bool}

# "the maximum level of reimbursement will also apply across all linked claims": if the
# earlier claims were within the maximum, then with this claim they still are ...
law a_linked_claim_keeps_the_claims_within_the_one_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  for h: {Nat.is_le(Nat.add(paid_before, excess_before), maximum) == True{} : Bool}
  {Nat.is_le(Nat.add(M.paid_across(reported, payments, maximum, paid_before, excess_before), excess_before), maximum) == True{} : Bool}

# ... and exactly: what the claims have used of the maximum, this one included, is what
# the earlier claims used and this claim's reimbursable payments, up to the one maximum.
# So linked claims use the one maximum as one claim holding all their reimbursable
# payments would. Each linked claim keeps its own time limit, caution exception and
# excess, so this is not always what one claim holding all the payments would pay:
# README.md shows where the two differ.
law linked_claims_are_paid_as_their_payments_together_up_to_one_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  for h: {Nat.is_le(Nat.add(paid_before, excess_before), maximum) == True{} : Bool}
  {Nat.add(Nat.add(paid_before, excess_before), M.linked_to_victim(reported, payments, maximum, paid_before, excess_before))
    == Nat.min(Nat.add(Nat.add(paid_before, excess_before), M.value(reported, payments)), maximum) : Nat}

# Every penny of a linked claim's reimbursable payments is paid to the victim or is above
# what is left of the maximum.
law every_penny_of_a_linked_claim_is_paid_or_is_above_the_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {Nat.add(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.linked_over_maximum(reported, payments, maximum, paid_before, excess_before))
    == M.value(reported, payments) : Nat}

# What the receiving firms share on a linked claim is what the victim is paid on it:
# nothing is deducted for an excess the sending firm had no choice about.
law on_a_linked_claim_the_firms_share_what_is_paid:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {M.linked_firms_owe(reported, payments, maximum, paid_before, excess_before)
    == M.contributions(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.value(reported, payments), M.sent(reported, payments)) : +List<Nat>}

# On a linked claim too, the sending firm bears at least half ...
law on_a_linked_claim_too_the_sending_firm_bears_at_least_half:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {Nat.is_le(Nat.mul(2n, M.linked_firms_owe_in_all(reported, payments, maximum, paid_before, excess_before)),
             M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)) == True{} : Bool}

# ... and what the firms owe and what it bears make the payment.
law on_a_linked_claim_what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {Nat.add(M.linked_sending_firm_bears(reported, payments, maximum, paid_before, excess_before), M.linked_firms_owe_in_all(reported, payments, maximum, paid_before, excess_before))
    == M.linked_to_victim(reported, payments, maximum, paid_before, excess_before) : Nat}

# The figures given for the earlier claims: within the one maximum they are not flagged,
# beyond it they are ...
law earlier_claims_within_the_maximum_are_not_flagged:
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  for h: {Nat.is_le(Nat.add(paid_before, excess_before), maximum) == True{} : Bool}
  {M.earlier_claims_over_the_maximum(maximum, paid_before, excess_before) == False{} : Bool}

law earlier_claims_beyond_the_maximum_are_flagged:
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  for h: {Nat.is_le(Nat.add(paid_before, excess_before), maximum) == False{} : Bool}
  {M.earlier_claims_over_the_maximum(maximum, paid_before, excess_before) == True{} : Bool}

# ... and the same for the excess taken on them, against the maximum excess.
law an_earlier_excess_within_the_maximum_excess_is_not_flagged:
  for +maximum_excess: Nat
  for +excess_before: Nat
  for h: {Nat.is_le(excess_before, maximum_excess) == True{} : Bool}
  {M.earlier_excess_over_the_limit(maximum_excess, excess_before) == False{} : Bool}

law an_earlier_excess_beyond_the_maximum_excess_is_flagged:
  for +maximum_excess: Nat
  for +excess_before: Nat
  for h: {Nat.is_le(excess_before, maximum_excess) == False{} : Bool}
  {M.earlier_excess_over_the_limit(maximum_excess, excess_before) == True{} : Bool}

# Any number of linked claims, one after another. Each is a day reported and a list of
# payments.
type Claim is Data:
  Claim{reported: D.Date, payments: +List<M.Payment>}

# What the victim has been paid across the linked claims once each of these further
# claims has been added in turn, each working from the figures left by those before it.
def paid_after(claims: +List<Claim>, +maximum: Nat, paid: Nat, +excess: Nat) -> Nat:
  match claims:
    case Nil{}:
      paid
    case c <> rest:
      match c:
        case Claim{reported, payments}:
          paid_after(rest, maximum, M.paid_across(reported, payments, maximum, paid, excess), excess)

# However many claims are linked, what the victim is paid across them and the one excess
# never pass the one maximum.
law however_many_claims_are_linked_they_stay_within_the_one_maximum:
  for +claims: +List<Claim>
  for +maximum: Nat
  for +paid: Nat
  for +excess: Nat
  for h: {Nat.is_le(Nat.add(paid, excess), maximum) == True{} : Bool}
  {Nat.is_le(Nat.add(paid_after(claims, maximum, paid, excess), excess), maximum) == True{} : Bool}

# From the first claim on: take any first claim and any further claims linked to it. The
# only excess across them is the one taken on the first claim, which is never more than
# the maximum excess, and what is paid across them with that excess is within the maximum.
law from_the_first_claim_on_linked_claims_stay_within_one_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +claims: +List<Claim>
  {Nat.is_le(Nat.add(paid_after(claims, maximum, M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.excess_taken(reported, payments, maximum, maximum_excess, chosen)),
                     M.excess_taken(reported, payments, maximum, maximum_excess, chosen)), maximum) == True{} : Bool}

# Money recovered, rules 6.2 and 6.3
# ----------------------------------

# Rule 6.2: before the victim has been paid, all of it goes to the victim ...
law before_the_victim_is_paid_all_that_is_recovered_goes_to_the_victim:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  {M.returned_to_victim(False{}, recovered, required, contribution) == recovered : Nat}

# ... and none to either firm.
law before_the_victim_is_paid_nothing_goes_to_the_sending_firm:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  {M.returned_to_sending(False{}, recovered, required, contribution) == 0n : Nat}

law before_the_victim_is_paid_nothing_goes_to_the_receiving_firm:
  for +recovered: Nat
  for +contribution: Nat
  {M.returned_to_receiving(False{}, recovered, contribution) == 0n : Nat}

# Whenever it is recovered, every penny of it goes to one of the three, and no more than
# was recovered.
law nothing_recovered_is_lost_or_made:
  for +paid: Bool
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  {Nat.add(M.returned_to_receiving(paid, recovered, contribution), Nat.add(M.returned_to_sending(paid, recovered, required, contribution), M.returned_to_victim(paid, recovered, required, contribution)))
    == recovered : Nat}

# Rule 6.3: "No party should receive back more funds than they paid out". The receiving
# firm never gets back more than its contribution ...
law the_receiving_firm_never_gets_back_more_than_it_paid:
  for +paid: Bool
  for +recovered: Nat
  for +contribution: Nat
  {Nat.is_le(M.returned_to_receiving(paid, recovered, contribution), contribution) == True{} : Bool}

# ... nor the sending firm more than it bore: what it paid the victim less the contribution.
law the_sending_firm_never_gets_back_more_than_it_bore:
  for +paid: Bool
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  {Nat.is_le(M.returned_to_sending(paid, recovered, required, contribution), Nat.sub(required, contribution)) == True{} : Bool}

# After the victim and the contribution are paid: while what is recovered is no more than
# twice the contribution, the receiving firm gets half of it, an odd penny dropped ...
law while_half_is_within_its_contribution_the_receiving_firm_gets_half:
  for +recovered: Nat
  for +contribution: Nat
  for h: {Nat.is_le(recovered, Nat.mul(2n, contribution)) == True{} : Bool}
  {M.returned_to_receiving(True{}, recovered, contribution) == Nat.div(recovered, 2n) : Nat}

# ... and from there on it has its contribution back in full.
law beyond_that_the_receiving_firm_has_its_contribution_back:
  for +recovered: Nat
  for +contribution: Nat
  for h: {Nat.is_le(Nat.mul(2n, contribution), recovered) == True{} : Bool}
  {M.returned_to_receiving(True{}, recovered, contribution) == contribution : Nat}

# Until all that the sending firm paid the victim has been recovered, the sending firm
# gets the rest (the contribution being no more than half of what it paid, as it always
# is) ...
law until_all_that_was_paid_is_recovered_the_sending_firm_gets_the_rest:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for h1: {Nat.is_le(recovered, required) == True{} : Bool}
  for h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  {M.returned_to_sending(True{}, recovered, required, contribution) == Nat.sub(recovered, M.returned_to_receiving(True{}, recovered, contribution)) : Nat}

# ... and nothing goes to the victim.
law until_all_that_was_paid_is_recovered_nothing_goes_to_the_victim:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for h1: {Nat.is_le(recovered, required) == True{} : Bool}
  for h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  {M.returned_to_victim(True{}, recovered, required, contribution) == 0n : Nat}

# Rule 6.3 in its own words: once all that was paid is recovered, the sending firm gets
# what it paid the victim less the contribution (the receiving firm, its contribution,
# as above) ...
law once_all_that_was_paid_is_recovered_the_sending_firm_has_back_what_it_bore:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for +h1: {Nat.is_le(required, recovered) == True{} : Bool}
  for h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  {M.returned_to_sending(True{}, recovered, required, contribution) == Nat.sub(required, contribution) : Nat}

# ... and "any remainder to the Victim".
law and_the_remainder_goes_to_the_victim:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for +h1: {Nat.is_le(required, recovered) == True{} : Bool}
  for +h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  {M.returned_to_victim(True{}, recovered, required, contribution) == Nat.sub(recovered, required) : Nat}

# For a claim: with what comes back, the victim never has more than the reimbursable
# payments, so long as no more than those was recovered.
law with_what_comes_back_the_victim_never_has_more_than_the_reimbursable_payments:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +recovered: Nat
  for h: {Nat.is_le(recovered, M.value(reported, payments)) == True{} : Bool}
  {Nat.is_le(Nat.add(M.to_victim(reported, payments, maximum, maximum_excess, chosen),
                     M.returned_to_victim(True{}, recovered, M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.firms_owe_in_all(reported, payments, maximum, maximum_excess))),
             M.value(reported, payments)) == True{} : Bool}

# The same for a claim linked to earlier claims.
law on_a_linked_claim_too_with_what_comes_back_the_victim_never_has_more_than_the_reimbursable_payments:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  for +recovered: Nat
  for h: {Nat.is_le(recovered, M.value(reported, payments)) == True{} : Bool}
  {Nat.is_le(Nat.add(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before),
                     M.returned_to_victim(True{}, recovered, M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.linked_firms_owe_in_all(reported, payments, maximum, paid_before, excess_before))),
             M.value(reported, payments)) == True{} : Bool}

# Money recovered where the victim was paid short, rules 6.2 and 6.3
# ------------------------------------------------------------------

# While the victim has been paid less than the rules require, rule 6.3 does not apply:
# nothing recovered is shared between the firms.
law rule_6_3_does_not_apply_while_the_victim_is_paid_short:
  for +paid: Nat
  for +required: Nat
  for h: {Nat.is_lt(paid, required) == True{} : Bool}
  {M.rule_6_3_applies(M.Given{paid}, required) == False{} : Bool}

# Paid what the rules require, or more, it does ...
law with_the_victim_paid_in_full_rule_6_3_applies:
  for +paid: Nat
  for +required: Nat
  for h: {Nat.is_lt(paid, required) == False{} : Bool}
  {M.rule_6_3_applies(M.Given{paid}, required) == True{} : Bool}

# ... and so it does when nothing is said about what the victim was paid.
law with_nothing_said_of_what_was_paid_rule_6_3_applies:
  for +required: Nat
  {M.rule_6_3_applies(M.Omitted{}, required) == True{} : Bool}

# Where money coming back under rule 6.2 is answered for a victim paid in part, what they
# were paid and what comes back are together no more than the reimbursable payments ...
law money_back_to_a_victim_paid_in_part_never_passes_what_they_lost:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h1: {Nat.is_lt(paid, required) == True{} : Bool}
  for h2: {M.within_the_loss(M.Given{paid}, required, recovered, value) == True{} : Bool}
  {Nat.is_le(Nat.add(paid, recovered), value) == True{} : Bool}

# ... and where the two would pass them, it is not answered.
law past_what_a_victim_paid_in_part_lost_nothing_is_answered:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h1: {Nat.is_lt(paid, required) == True{} : Bool}
  for h2: {Nat.is_lt(value, Nat.add(paid, recovered)) == True{} : Bool}
  {M.within_the_loss(M.Given{paid}, required, recovered, value) == False{} : Bool}

# ... while up to what they lost it is answered.
law up_to_what_a_victim_paid_in_part_lost_money_back_is_answered:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h1: {Nat.is_lt(paid, required) == True{} : Bool}
  for h2: {Nat.is_le(Nat.add(paid, recovered), value) == True{} : Bool}
  {M.within_the_loss(M.Given{paid}, required, recovered, value) == True{} : Bool}

# With nothing yet paid, whatever may be entered as recovered goes back.
law with_nothing_paid_all_that_may_be_recovered_goes_back_to_the_victim:
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h: {Nat.is_le(recovered, value) == True{} : Bool}
  {M.within_the_loss(M.Given{0n}, required, recovered, value) == True{} : Bool}

# Paid in full or more, or with nothing said, what was paid changes nothing here.
law with_the_victim_paid_in_full_the_loss_is_not_asked_about:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h: {Nat.is_lt(paid, required) == False{} : Bool}
  {M.within_the_loss(M.Given{paid}, required, recovered, value) == True{} : Bool}

law with_nothing_said_of_what_was_paid_the_loss_is_not_asked_about:
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  {M.within_the_loss(M.Omitted{}, required, recovered, value) == True{} : Bool}

# Worked cases
# ------------

# Whole claims worked through from the payments. Amounts are in units of 50 pounds, so the
# maximum of 85,000 pounds is 1700n and the maximum excess of 100 pounds is 2n.

# A payment about which no ground was found, by a victim who was not vulnerable ...
def clean(made: D.Date, pence: Nat, firm: Nat) -> M.Payment:
  M.Payment{made, pence, firm, M.Found{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}}}

# ... and one made while the victim was vulnerable, where that had a material impact on
# their ability to protect themselves and affected it.
def while_vulnerable(made: D.Date, pence: Nat, firm: Nat) -> M.Payment:
  M.Payment{made, pence, firm, M.Found{False{}, False{}, False{}, False{}, False{}, True{}, True{}, True{}}}

# The regulator's own table (PS23/4, Table 5): a 1,000 pound scam paid on 3 February
# 2025 and reported a month later. With no excess the victim is paid 1,000 pounds; with an
# excess of 50 pounds, 950; with 100 pounds, 900. The receiving firm owes 450 pounds
# whichever of the three the sending firm chose.
law the_regulators_table_with_no_excess:
  {M.to_victim(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 0n) == 20n : Nat}

law the_regulators_table_with_an_excess_of_50:
  {M.to_victim(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 1n) == 19n : Nat}

law the_regulators_table_with_an_excess_of_100:
  {M.to_victim(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 2n) == 18n : Nat}

law the_regulators_table_receiving_firm:
  {M.firms_owe(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n) == [9n] : +List<Nat>}

# The same scam with a vulnerable victim: no excess whatever the firm entered, no
# deduction, and the receiving firm owes 500 pounds.
law the_same_scam_with_a_vulnerable_victim:
  {M.to_victim(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 2n) == 20n : Nat}

law the_same_scam_with_a_vulnerable_victim_receiving_firm:
  {M.firms_owe(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n) == [10n] : +List<Nat>}

# Two receiving firms. A vulnerable victim who sent 3,000 and 1,000 pounds: the firms owe
# 1,500 and 500. Another victim who sent 550 pounds to each: 1,100 less 100 is shared, and
# each firm owes 250.
law two_firms_and_a_vulnerable_victim:
  {M.firms_owe(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 60n, 0n), clean(D.Date{2025n, 2n, 4n}, 20n, 1n)], 1700n, 2n) == [30n, 10n] : +List<Nat>}

law two_firms_and_another_victim:
  {M.firms_owe(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 11n, 0n), clean(D.Date{2025n, 2n, 4n}, 11n, 1n)], 1700n, 2n) == [5n, 5n] : +List<Nat>}

# Reimbursable payments of 85,050 pounds with an excess of 100 pounds: 84,900 pounds is
# paid, not 84,950, and 50 pounds is above the maximum.
law reimbursable_payments_just_above_the_maximum:
  {M.to_victim(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 1701n, 0n)], 1700n, 2n, 2n) == 1698n : Nat}

law the_part_just_above_the_maximum:
  {M.over_maximum(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 1701n, 0n)], 1700n) == 1n : Nat}

# A payment of 50 pounds with an excess of 100 pounds: nothing is paid, and the excess
# taken is the 50 pounds. A vulnerable victim is paid the 50 pounds.
law a_claim_smaller_than_the_excess:
  {M.to_victim(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 1n, 0n)], 1700n, 2n, 2n) == 0n : Nat}

law the_excess_taken_from_a_claim_smaller_than_it:
  {M.excess_taken(D.Date{2025n, 3n, 3n}, [clean(D.Date{2025n, 2n, 3n}, 1n, 0n)], 1700n, 2n, 2n) == 1n : Nat}

law a_claim_smaller_than_the_excess_for_a_vulnerable_victim:
  {M.to_victim(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 1n, 0n)], 1700n, 2n, 2n) == 1n : Nat}

# A claim where only some payments are reimbursable. 550 pounds to each of two firms, and
# 350 pounds to a third that is the subject of a private civil dispute. The third payment
# is not reimbursable: 1,100 pounds is reimbursable, 350 is not, 1,000 is paid with the
# maximum excess, the first two firms owe 250 pounds each and the third nothing.
def a_part_reimbursable_claim() -> +List<M.Payment>:
  [clean(D.Date{2025n, 2n, 3n}, 11n, 0n), clean(D.Date{2025n, 2n, 4n}, 11n, 1n),
   M.Payment{D.Date{2025n, 2n, 5n}, 7n, 2n, M.Found{False{}, False{}, False{}, True{}, False{}, False{}, False{}, False{}}}]

law only_the_reimbursable_payments_count:
  {M.payments_reimbursable(D.Date{2025n, 3n, 3n}, a_part_reimbursable_claim()) == [True{}, True{}, False{}] : +List<Bool>}

law only_the_reimbursable_payments_are_shared:
  {M.sent(D.Date{2025n, 3n, 3n}, a_part_reimbursable_claim()) == [11n, 11n, 0n] : +List<Nat>}

law the_payment_that_is_not_reimbursable_is_set_apart:
  {M.not_reimbursable(D.Date{2025n, 3n, 3n}, a_part_reimbursable_claim()) == 7n : Nat}

law a_part_reimbursable_claim_is_paid_on_its_reimbursable_payments:
  {M.to_victim(D.Date{2025n, 3n, 3n}, a_part_reimbursable_claim(), 1700n, 2n, 2n) == 20n : Nat}

law a_firm_sent_only_a_payment_that_is_not_reimbursable_owes_nothing:
  {M.firms_owe(D.Date{2025n, 3n, 3n}, a_part_reimbursable_claim(), 1700n, 2n) == [5n, 5n, 0n] : +List<Nat>}

# The time limit on real dates. A last payment on 30 January 2025: reported on 28 February
# 2026 the claim is in time, and on 1 March 2026 it is late. A last payment on 31 December
# 2024: in time on 31 January 2026, late on 1 February 2026. An earlier payment does not
# shorten the limit: with payments on 10 January and 20 June 2025, a report on 20 July
# 2026 is in time.
law the_end_of_february_is_in_time_for_the_30th_of_january:
  {M.in_time(D.Date{2026n, 2n, 28n}, [clean(D.Date{2025n, 1n, 30n}, 20n, 0n)]) == True{} : Bool}

law the_1st_of_march_is_late_for_the_30th_of_january:
  {M.in_time(D.Date{2026n, 3n, 1n}, [clean(D.Date{2025n, 1n, 30n}, 20n, 0n)]) == False{} : Bool}

law the_31st_of_january_is_in_time_for_the_31st_of_december:
  {M.in_time(D.Date{2026n, 1n, 31n}, [clean(D.Date{2024n, 12n, 31n}, 20n, 0n)]) == True{} : Bool}

law the_1st_of_february_is_late_for_the_31st_of_december:
  {M.in_time(D.Date{2026n, 2n, 1n}, [clean(D.Date{2024n, 12n, 31n}, 20n, 0n)]) == False{} : Bool}

law the_later_payment_sets_the_limit:
  {M.in_time(D.Date{2026n, 7n, 20n}, [clean(D.Date{2025n, 6n, 20n}, 20n, 0n), clean(D.Date{2025n, 1n, 10n}, 20n, 0n)]) == True{} : Bool}

law the_day_after_the_limit_is_late:
  {M.in_time(D.Date{2026n, 7n, 21n}, [clean(D.Date{2025n, 1n, 10n}, 20n, 0n), clean(D.Date{2025n, 6n, 20n}, 20n, 0n)]) == False{} : Bool}

# A claim reported late: nothing is paid, no firm owes anything, and nothing is counted as
# above the maximum however large the claim.
law a_late_claim_is_paid_nothing:
  {M.to_victim(D.Date{2026n, 3n, 4n}, [clean(D.Date{2025n, 2n, 3n}, 2000n, 0n)], 1700n, 2n, 0n) == 0n : Nat}

law a_late_claim_counts_nothing_as_above_the_maximum:
  {M.over_maximum(D.Date{2026n, 3n, 4n}, [clean(D.Date{2025n, 2n, 3n}, 2000n, 0n)], 1700n) == 0n : Nat}

# 7 October 2024. Of two payments of 500 pounds, one on 6 October 2024 and one on 7 October
# 2024, only the second is reimbursable.
law the_payment_on_the_6th_of_october_2024_is_not_reimbursable:
  {M.payments_reimbursable(D.Date{2024n, 11n, 1n}, [clean(D.Date{2024n, 10n, 6n}, 10n, 0n), clean(D.Date{2024n, 10n, 7n}, 10n, 0n)]) == [False{}, True{}] : +List<Bool>}

law the_payment_on_the_7th_of_october_2024_is_paid:
  {M.to_victim(D.Date{2024n, 11n, 1n}, [clean(D.Date{2024n, 10n, 6n}, 10n, 0n), clean(D.Date{2024n, 10n, 7n}, 10n, 0n)], 1700n, 2n, 0n) == 10n : Nat}

# The three vulnerability facts. Gross negligence is shown on both of two payments. The
# victim was vulnerable when making the second only, and that had no material impact and
# did not affect their ability to protect themselves. The exception is not lifted, so the
# first payment is refused; the second is not refused, because the victim was vulnerable
# when it was authorised (rule 3.11(1)); and the excess may still be taken.
def negligent_throughout_and_vulnerable_at_the_second() -> +List<M.Payment>:
  [M.Payment{D.Date{2025n, 2n, 3n}, 20n, 0n, M.Found{True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}}},
   M.Payment{D.Date{2025n, 2n, 4n}, 20n, 0n, M.Found{True{}, False{}, False{}, False{}, False{}, True{}, False{}, False{}}}]

law vulnerable_at_one_payment_saves_that_payment:
  {M.payments_reimbursable(D.Date{2025n, 3n, 3n}, negligent_throughout_and_vulnerable_at_the_second()) == [False{}, True{}] : +List<Bool>}

law and_the_excess_may_still_be_taken:
  {M.to_victim(D.Date{2025n, 3n, 3n}, negligent_throughout_and_vulnerable_at_the_second(), 1700n, 2n, 2n) == 18n : Nat}

# Where it did have a material impact, the exception is lifted from the whole claim and
# both payments are reimbursable (rule 3.6).
law material_impact_at_one_payment_saves_them_all:
  {M.payments_reimbursable(D.Date{2025n, 3n, 3n},
      [M.Payment{D.Date{2025n, 2n, 3n}, 20n, 0n, M.Found{True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}}},
       M.Payment{D.Date{2025n, 2n, 4n}, 20n, 0n, M.Found{True{}, False{}, False{}, False{}, False{}, True{}, True{}, False{}}}])
    == [True{}, True{}] : +List<Bool>}

# The grounds are given by name. A payment made on 6 October 2024 that is the subject of a
# private civil dispute, in a claim reported late, is refused on those three grounds and
# no other.
law the_grounds_for_one_payment_by_name:
  {M.payment_grounds(D.Date{2026n, 3n, 4n}, [M.Payment{D.Date{2024n, 10n, 6n}, 20n, 0n, M.Found{False{}, False{}, False{}, True{}, False{}, False{}, False{}, False{}}}])
    == [M.Grounds{False{}, False{}, False{}, True{}, False{}, True{}, True{}}] : +List<M.Grounds>}

# Linked claims. A first claim of 84,000 pounds with the 100 pound excess: 83,900 paid
# and 100 taken. A linked claim of 2,000 pounds a month later is paid the 1,000 pounds
# left of the maximum, and the receiving firm owes half of that.
law a_linked_claim_is_paid_what_is_left_of_the_maximum:
  {M.linked_to_victim(D.Date{2025n, 4n, 3n}, [clean(D.Date{2025n, 3n, 10n}, 40n, 0n)], 1700n, 1678n, 2n) == 20n : Nat}

law the_receiving_firm_of_a_linked_claim_owes_half_of_what_is_paid_on_it:
  {M.linked_firms_owe(D.Date{2025n, 4n, 3n}, [clean(D.Date{2025n, 3n, 10n}, 40n, 0n)], 1700n, 1678n, 2n) == [10n] : +List<Nat>}

# A first claim of 50 pounds from which 50 pounds was taken as the excess, nothing paid.
# A linked claim of 1,000 pounds is paid in full: no new excess.
law a_claim_linked_to_one_smaller_than_the_excess_is_paid_in_full:
  {M.linked_to_victim(D.Date{2025n, 4n, 3n}, [clean(D.Date{2025n, 3n, 10n}, 20n, 0n)], 1700n, 0n, 1n) == 20n : Nat}

# A first claim of 50,000 pounds with the 100 pound excess, then two linked claims of
# 20,000 pounds each: 49,900, then 20,000, then the 15,000 left. 84,900 in all.
law three_linked_claims_are_paid_up_to_the_one_maximum:
  {paid_after([Claim{D.Date{2025n, 4n, 3n}, [clean(D.Date{2025n, 3n, 10n}, 400n, 0n)]}, Claim{D.Date{2025n, 5n, 6n}, [clean(D.Date{2025n, 4n, 20n}, 400n, 1n)]}], 1700n, 998n, 2n) == 1698n : Nat}

# Money recovered. What goes to the victim, to the sending firm and to the receiving firm.
def returned(+paid: Bool, +recovered: Nat, +required: Nat, +contribution: Nat) -> +List<Nat>:
  [M.returned_to_victim(paid, recovered, required, contribution), M.returned_to_sending(paid, recovered, required, contribution), M.returned_to_receiving(paid, recovered, contribution)]

# The 1,000 pound scam with the 100 pound excess: 900 paid, the receiving firm paid 450.
# All 1,000 pounds recovered: each firm has its 450 back and the victim the 100 pounds
# that was taken as the excess (the regulator's example in PS23/3, paragraph 5.43).
law everything_recovered_returns_the_excess_to_the_victim:
  {returned(True{}, 20n, 18n, 9n) == [2n, 9n, 9n] : +List<Nat>}

# Half of it recovered: 250 pounds to each firm, nothing to the victim.
law half_recovered_is_shared_between_the_firms:
  {returned(True{}, 10n, 18n, 9n) == [0n, 5n, 5n] : +List<Nat>}

# 350 pounds recovered, in units that do not halve: the odd unit goes to the sending firm.
law an_odd_amount_recovered_leaves_the_odd_unit_with_the_sending_firm:
  {returned(True{}, 7n, 18n, 9n) == [0n, 4n, 3n] : +List<Nat>}

# The same scam with no excess taken: 1,000 paid, the receiving firm paid 450, the sending
# firm bore 550. With 950 pounds recovered the receiving firm has its 450 and the sending
# firm 500; with all 1,000, the sending firm has its 550 and nothing is left over.
law with_no_excess_taken_the_sending_firm_gets_what_the_receiving_firm_cannot:
  {returned(True{}, 19n, 20n, 9n) == [0n, 10n, 9n] : +List<Nat>}

law with_no_excess_taken_everything_recovered_goes_to_the_firms:
  {returned(True{}, 20n, 20n, 9n) == [0n, 11n, 9n] : +List<Nat>}

# Recovered before the victim was paid: all of it to the victim.
law recovered_before_the_victim_is_paid:
  {returned(False{}, 20n, 18n, 9n) == [20n, 0n, 0n] : +List<Nat>}

# A vulnerable victim of the 1,000 pound scam is owed 1,000 and the receiving firm 500. The
# firm has paid 900 pounds and claims 500: the claim does not agree, and the cap is 450.
law having_paid_900_of_1000_a_claim_of_500_does_not_agree:
  {M.claim_agrees(M.Given{18n}, M.to_victim(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 0n), 10n, 10n) == False{} : Bool}

law and_the_cap_on_that_claim_is_450:
  {M.cap_when_short(M.Given{18n}, M.to_victim(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 0n), 10n) == 9n : Nat}

# That victim, paid 900 of the 1,000 owed: money recovered afterwards is not shared out;
# 100 recovered is answered (all of it goes to the victim, as any money recovered before
# payment does), and all 1,000 would pass what they lost.
law having_paid_900_of_1000_rule_6_3_does_not_apply:
  {M.rule_6_3_applies(M.Given{18n}, M.to_victim(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 0n)) == False{} : Bool}

law having_paid_900_of_1000_a_further_100_recovered_is_answered:
  {M.within_the_loss(M.Given{18n}, M.to_victim(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 0n), 2n, M.value(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)])) == True{} : Bool}

law having_paid_900_of_1000_all_1000_recovered_is_not_answered:
  {M.within_the_loss(M.Given{18n}, M.to_victim(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)], 1700n, 2n, 0n), 20n, M.value(D.Date{2025n, 3n, 3n}, [while_vulnerable(D.Date{2025n, 2n, 3n}, 20n, 0n)])) == False{} : Bool}
