# The claims, stated over MODEL.bend. Each is open here; PROOF.bend fills every one, and
# `bend PROOF.bend` is the gate. The plain-words reading of each, beside the wording of the
# rules, is in README.md.
#
# The rules' one fixed number, the half that the receiving firms pay, is written out here
# as 2n, not borrowed from the model. The maximum and the maximum excess are facts given to
# the rule, so most claims hold for any value of them. The worked cases at the foot use the
# values in the regulator's notices, in units of 50 pounds to keep the proof checker's
# numbers small.

import Base
import ./MODEL.bend as M

# What the claims talk about
# --------------------------

# An assessment in which no ground for refusing was found.
def clean(vulnerable: Bool) -> M.Found:
  M.Found{vulnerable, False{}, False{}, False{}, False{}, False{}}

# The same list with its first two entries the other way round.
def swapped(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case a <> Nil{}:
      a <> Nil{}
    case a <> b <> rest:
      b <> a <> rest

# One list followed by another.
def joined(xs: +List<Nat>, ys: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      ys
    case x <> rest:
      x <> joined(rest, ys)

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

# The assessment, rules 3.6 and 3.11
# ----------------------------------

# Gross negligence never refuses a vulnerable victim.
law a_vulnerable_victim_is_not_refused_for_lack_of_caution:
  for +negligent: Bool
  {M.reimbursable(M.Found{True{}, negligent, False{}, False{}, False{}, False{}}) == True{} : Bool}

# It does refuse a victim who was not vulnerable, whatever else was found.
law gross_negligence_refuses_a_victim_who_was_not_vulnerable:
  for +fraud: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  {M.reimbursable(M.Found{False{}, True{}, fraud, dispute, unlawful, late}) == False{} : Bool}

# 3 to 6. Each of the other grounds refuses on its own, vulnerable or not.
law fraud_by_the_victim_refuses_even_a_vulnerable_victim:
  for +vulnerable: Bool
  for +negligent: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  {M.reimbursable(M.Found{vulnerable, negligent, True{}, dispute, unlawful, late}) == False{} : Bool}

law a_private_civil_dispute_refuses:
  for +vulnerable: Bool
  for +negligent: Bool
  for +fraud: Bool
  for +unlawful: Bool
  for +late: Bool
  {M.reimbursable(M.Found{vulnerable, negligent, fraud, True{}, unlawful, late}) == False{} : Bool}

law an_unlawful_purpose_refuses:
  for +vulnerable: Bool
  for +negligent: Bool
  for +fraud: Bool
  for +dispute: Bool
  for +late: Bool
  {M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, True{}, late}) == False{} : Bool}

law a_report_after_13_months_refuses:
  for +vulnerable: Bool
  for +negligent: Bool
  for +fraud: Bool
  for +dispute: Bool
  for +unlawful: Bool
  {M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, True{}}) == False{} : Bool}

# With no ground found, the claim is reimbursable.
law with_no_ground_found_the_claim_is_reimbursable:
  for +vulnerable: Bool
  {M.reimbursable(clean(vulnerable)) == True{} : Bool}

# A refused claim requires nothing: no payment to the victim, no excess, no contribution.
law a_refused_claim_requires_nothing:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  for h: {M.reimbursable(found) == False{} : Bool}
  {M.required(found, maximum, maximum_excess, chosen, sent) == 0n : Nat}

law a_refused_claim_takes_no_excess:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  for h: {M.reimbursable(found) == False{} : Bool}
  {M.excess_taken(found, maximum, maximum_excess, chosen, sent) == 0n : Nat}

law a_refused_claim_draws_no_contribution:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +sent: +List<Nat>
  for h: {M.reimbursable(found) == False{} : Bool}
  {M.total(M.owed(found, maximum, maximum_excess, sent)) == 0n : Nat}

law a_refused_claim_counts_nothing_as_above_the_maximum:
  for +found: M.Found
  for +maximum: Nat
  for +sent: +List<Nat>
  for h: {M.reimbursable(found) == False{} : Bool}
  {M.over_maximum(found, maximum, sent) == 0n : Nat}

# The amount, rule 4.15
# ---------------------

# Never more than the maximum, whatever the facts, vulnerable or not (rule 3.7).
law never_more_than_the_maximum:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.is_le(M.required(found, maximum, maximum_excess, chosen, sent), maximum) == True{} : Bool}

# Never more than was lost.
law never_more_than_the_loss:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.is_le(M.required(found, maximum, maximum_excess, chosen, sent), M.total(sent)) == True{} : Bool}

# The excess taken is never more than the maximum excess, whatever the firm chose.
law the_excess_is_never_more_than_the_maximum_excess:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.is_le(M.excess_taken(found, maximum, maximum_excess, chosen, sent), maximum_excess) == True{} : Bool}

# No excess is taken from a vulnerable victim, whatever the firm chose ...
law a_vulnerable_victim_pays_no_excess:
  for +negligent: Bool
  for +fraud: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {M.excess_taken(M.Found{True{}, negligent, fraud, dispute, unlawful, late}, maximum, maximum_excess, chosen, sent) == 0n : Nat}

# ... so a vulnerable victim, negligent or not, is paid the loss up to the maximum.
law a_vulnerable_victim_is_paid_the_loss_up_to_the_maximum:
  for +negligent: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {M.required(M.Found{True{}, negligent, False{}, False{}, False{}, False{}}, maximum, maximum_excess, chosen, sent)
    == Nat.min(M.total(sent), maximum) : Nat}

# On a reimbursable claim, what is paid and the excess taken add up to the loss up to
# the maximum: nothing else comes off, and a claim smaller than the excess leaves nought,
# not less than nought.
law the_payment_and_the_excess_make_the_loss_up_to_the_maximum:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  for h: {M.reimbursable(found) == True{} : Bool}
  {Nat.add(M.required(found, maximum, maximum_excess, chosen, sent), M.excess_taken(found, maximum, maximum_excess, chosen, sent))
    == Nat.min(M.total(sent), maximum) : Nat}

# The loss up to the maximum and the part above it add up to the loss.
law up_to_the_maximum_and_above_it_make_the_loss:
  for +maximum: Nat
  for +value: Nat
  {Nat.add(Nat.min(value, maximum), M.above_maximum(maximum, value)) == value : Nat}

# On a reimbursable claim every penny of the loss is in one of three places: paid to the
# victim, taken as the excess, or above the maximum.
law the_payment_the_excess_and_the_part_above_the_maximum_make_the_loss:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  for h: {M.reimbursable(found) == True{} : Bool}
  {Nat.add(Nat.add(M.required(found, maximum, maximum_excess, chosen, sent), M.excess_taken(found, maximum, maximum_excess, chosen, sent)),
           M.over_maximum(found, maximum, sent))
    == M.total(sent) : Nat}

# The maximum first, then the excess: a loss at or above the maximum gives the maximum
# less the excess, however far above it the loss is.
law at_or_above_the_maximum_the_excess_comes_off_the_maximum:
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  for h: {Nat.is_le(maximum, M.total(sent)) == True{} : Bool}
  {M.required(clean(False{}), maximum, maximum_excess, chosen, sent) == Nat.sub(maximum, Nat.min(chosen, maximum_excess)) : Nat}

# Within the maximum and with no excess chosen, the whole loss.
law within_the_maximum_with_no_excess_the_whole_loss:
  for +vulnerable: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +sent: +List<Nat>
  for h: {Nat.is_le(M.total(sent), maximum) == True{} : Bool}
  {M.required(clean(vulnerable), maximum, maximum_excess, 0n, sent) == M.total(sent) : Nat}

# A bigger loss never gives less, however each loss is spread over the receiving firms.
law a_bigger_loss_never_gives_less:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +smaller: +List<Nat>
  for +bigger: +List<Nat>
  for h: {Nat.is_le(M.total(smaller), M.total(bigger)) == True{} : Bool}
  {Nat.is_le(M.required(found, maximum, maximum_excess, chosen, smaller),
             M.required(found, maximum, maximum_excess, chosen, bigger)) == True{} : Bool}

# A bigger excess never gives more.
law a_bigger_excess_never_gives_more:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +extra: Nat
  for +sent: +List<Nat>
  {Nat.is_le(M.required(found, maximum, maximum_excess, Nat.add(chosen, extra), sent),
             M.required(found, maximum, maximum_excess, chosen, sent)) == True{} : Bool}

# The receiving firms' contributions, rules 5.5 and 5.6
# -----------------------------------------------------

# Rule 5.6 in its own words: for a victim who is not vulnerable, what is shared is "the
# lower of" the loss "reduced by the maximum claim excess value" and the maximum "reduced
# by the maximum claim excess value". The excess the firm chose is not among the things
# M.shared and M.owed are given, so it cannot change a contribution.
law what_is_shared_is_the_lower_of_the_two_each_less_the_maximum_excess:
  for +maximum: Nat
  for +maximum_excess: Nat
  for +value: Nat
  {M.shared(False{}, maximum, maximum_excess, value) == Nat.min(Nat.sub(value, maximum_excess), Nat.sub(maximum, maximum_excess)) : Nat}

# For a vulnerable victim nothing is deducted: what is shared is what is paid.
law a_vulnerable_victims_claim_is_shared_without_the_deduction:
  for +maximum: Nat
  for +maximum_excess: Nat
  for +value: Nat
  {M.shared(True{}, maximum, maximum_excess, value) == Nat.min(value, maximum) : Nat}

# What the receiving firms owe is that amount shared out, each firm's own contribution in
# its own place. For a vulnerable victim whose claim is reimbursable it is the loss up to
# the maximum that is shared out ...
law a_vulnerable_victims_firms_share_the_loss_up_to_the_maximum:
  for +negligent: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +sent: +List<Nat>
  {M.owed(M.Found{True{}, negligent, False{}, False{}, False{}, False{}}, maximum, maximum_excess, sent)
    == M.contributions(Nat.min(M.total(sent), maximum), M.total(sent), sent) : +List<Nat>}

# ... and for any other reimbursable claim it is that less the maximum excess.
law another_victims_firms_share_it_less_the_maximum_excess:
  for +maximum: Nat
  for +maximum_excess: Nat
  for +sent: +List<Nat>
  {M.owed(clean(False{}), maximum, maximum_excess, sent)
    == M.contributions(Nat.sub(Nat.min(M.total(sent), maximum), maximum_excess), M.total(sent), sent) : +List<Nat>}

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

# "a proportion of half": a firm's contribution, times twice the value of the claim, is
# not more than what is shared times what was sent to that firm ...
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

# With one receiving firm, its contribution is half of what is shared, an odd penny
# dropped: twice it is not more than what is shared, and not two pence less.
law one_receiving_firm_pays_no_more_than_half:
  for +base: Nat
  for +value: Nat
  {Nat.is_le(Nat.mul(2n, M.contribution(base, 1n+value, 1n+value)), base) == True{} : Bool}

law one_receiving_firm_pays_half_less_at_most_the_odd_penny:
  for +base: Nat
  for +value: Nat
  {Nat.is_le(base, 1n+Nat.mul(2n, M.contribution(base, 1n+value, 1n+value))) == True{} : Bool}

# A firm that was sent the whole of the claim owes exactly half of what is shared, a
# fraction of a penny dropped. Nothing is multiplied, so the size of the claim is no limit.
law a_firm_sent_the_whole_claim_owes_half:
  for +base: Nat
  for +value: Nat
  {M.contribution(base, 1n+value, 1n+value) == Nat.div(base, 2n) : Nat}

# However many receiving firms there are, together they pay no more than half of what
# the sending firm must pay the victim: the sending firm always bears at least half.
law the_sending_firm_bears_at_least_half:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.is_le(Nat.mul(2n, M.total(M.owed(found, maximum, maximum_excess, sent))),
             M.required(found, maximum, maximum_excess, chosen, sent)) == True{} : Bool}

# What the receiving firms owe and what is left with the sending firm add up to what the
# sending firm must pay the victim.
law what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.add(M.borne(found, maximum, maximum_excess, chosen, sent), M.total(M.owed(found, maximum, maximum_excess, sent)))
    == M.required(found, maximum, maximum_excess, chosen, sent) : Nat}

# The order in which the receiving firms are listed makes no difference. Turn any two
# neighbours in the list round, wherever they are, and the same two figures turn round with
# them while every other figure stays as it was. (Any reordering can be made of such turns.)
law the_order_of_the_firms_makes_no_difference:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +before: +List<Nat>
  for +a: Nat
  for +b: Nat
  for +after: +List<Nat>
  {M.owed(found, maximum, maximum_excess, joined(before, b <> a <> after))
    == swapped_after(before, M.owed(found, maximum, maximum_excess, joined(before, a <> b <> after))) : +List<Nat>}

# Nor does it change what the victim is paid.
law the_order_of_the_firms_does_not_change_the_payment:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +before: +List<Nat>
  for +a: Nat
  for +b: Nat
  for +after: +List<Nat>
  {M.required(found, maximum, maximum_excess, chosen, joined(before, b <> a <> after))
    == M.required(found, maximum, maximum_excess, chosen, joined(before, a <> b <> after)) : Nat}

# Worked cases, in units of 50 pounds, with the maximum (85,000 pounds: 1,700 units) and the
# maximum excess (100 pounds: 2 units) of the regulator's notices
# -----------------------------------------------------------------------------------------

# The regulator's own table (PS23/4, Table 5): a 1,000 pound scam with an excess of 0,
# 50 or 100 pounds is reimbursed 1,000, 950 or 900 pounds, and the receiving firm's
# liability is 450 pounds each time.
law the_regulators_table_with_no_excess:
  {M.required(clean(False{}), 1700n, 2n, 0n, [20n]) == 20n : Nat}

law the_regulators_table_with_an_excess_of_50:
  {M.required(clean(False{}), 1700n, 2n, 1n, [20n]) == 19n : Nat}

law the_regulators_table_with_an_excess_of_100:
  {M.required(clean(False{}), 1700n, 2n, 2n, [20n]) == 18n : Nat}

law the_regulators_table_receiving_firm:
  {M.owed(clean(False{}), 1700n, 2n, [20n]) == [9n] : +List<Nat>}

# The same 1,000 pound scam with a vulnerable victim: no deduction, so the receiving firm
# owes 500 pounds.
law the_same_scam_with_a_vulnerable_victim:
  {M.owed(clean(True{}), 1700n, 2n, [20n]) == [10n] : +List<Nat>}

# Two receiving firms. A vulnerable victim who sent 3,000 and 1,000 pounds: the firms owe
# 1,500 and 500. Another victim who sent 550 pounds to each: 1,100 less 100 is shared, and
# each firm owes 250.
law two_firms_and_a_vulnerable_victim:
  {M.owed(clean(True{}), 1700n, 2n, [60n, 20n]) == [30n, 10n] : +List<Nat>}

law two_firms_and_another_victim:
  {M.owed(clean(False{}), 1700n, 2n, [11n, 11n]) == [5n, 5n] : +List<Nat>}

# A refused claim above the maximum: nothing paid, and nothing counted as above the maximum.
law a_refused_claim_above_the_maximum:
  {M.over_maximum(M.Found{False{}, True{}, False{}, False{}, False{}, False{}}, 1700n, [2000n]) == 0n : Nat}

# A loss of 85,050 pounds with an excess of 100 pounds is paid 84,900 pounds, not 84,950.
law a_loss_just_above_the_maximum:
  {M.required(clean(False{}), 1700n, 2n, 2n, [1701n]) == 1698n : Nat}

# A loss of 50 pounds with an excess of 100 pounds is paid nothing; a vulnerable victim
# is paid the 50 pounds.
law a_loss_smaller_than_the_excess:
  {M.required(clean(False{}), 1700n, 2n, 2n, [1n]) == 0n : Nat}

law a_loss_smaller_than_the_excess_for_a_vulnerable_victim:
  {M.required(clean(True{}), 1700n, 2n, 2n, [1n]) == 1n : Nat}
