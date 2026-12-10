# The claims, stated over MODEL.bend. Each is open here; PROOF.bend fills every one, and
# `bend PROOF.bend` is the gate. The plain-words reading of each, beside the wording of the
# rules, is in README.md.
#
# The rules' fixed numbers are written out here, not borrowed from the model. Large
# numbers are written as products of small ones.

import Base
import ./MODEL.bend as M

# Claim 1: which scheme
# ---------------------

# Before 6 April 2007 an agreement is in neither scheme.
law scheme_before_6_april_2007_is_neither:
  for +d: M.Date
  for +h: {M.earlier(d, M.Date{2007n, 4n, 6n}) == True{} : Bool}
  {M.scheme(d) == M.Outside{} : M.Scheme}

# From 6 April 2007 to 31 March 2014, so before 1 April 2014, CONRED 6.
law scheme_from_6_april_2007_to_31_march_2014_is_conred_6:
  for +d: M.Date
  for +h1: {M.earlier(d, M.Date{2007n, 4n, 6n}) == False{} : Bool}
  for +h2: {M.earlier(d, M.Date{2014n, 4n, 1n}) == True{} : Bool}
  {M.scheme(d) == M.Conred6{} : M.Scheme}

# From 1 April 2014 to 1 November 2024, so before 2 November 2024, CONRED 5.
law scheme_from_1_april_2014_to_1_november_2024_is_conred_5:
  for +d: M.Date
  for +h1: {M.earlier(d, M.Date{2014n, 4n, 1n}) == False{} : Bool}
  for +h2: {M.earlier(d, M.Date{2024n, 11n, 2n}) == True{} : Bool}
  {M.scheme(d) == M.Conred5{} : M.Scheme}

# From 2 November 2024 on, neither.
law scheme_after_1_november_2024_is_neither:
  for +d: M.Date
  for +h1: {M.earlier(d, M.Date{2014n, 4n, 1n}) == False{} : Bool}
  for +h2: {M.earlier(d, M.Date{2024n, 11n, 2n}) == False{} : Bool}
  {M.scheme(d) == M.Outside{} : M.Scheme}

# The days either side of each edge, written out.
def scheme_edges() -> Bool:
  Bool.and(Nat.is_eq(M.scheme_tag(M.scheme(M.Date{2007n, 4n, 5n})), 0n),
  Bool.and(Nat.is_eq(M.scheme_tag(M.scheme(M.Date{2007n, 4n, 6n})), 6n),
  Bool.and(Nat.is_eq(M.scheme_tag(M.scheme(M.Date{2014n, 3n, 31n})), 6n),
  Bool.and(Nat.is_eq(M.scheme_tag(M.scheme(M.Date{2014n, 4n, 1n})), 5n),
  Bool.and(Nat.is_eq(M.scheme_tag(M.scheme(M.Date{2024n, 11n, 1n})), 5n),
  Nat.is_eq(M.scheme_tag(M.scheme(M.Date{2024n, 11n, 2n})), 0n))))))

law the_edges_of_the_two_schemes:
  {scheme_edges() == True{} : Bool}

# Claim 2: the exceptions of 5.2.19R
# ----------------------------------

# Where every candidate is excluded (a de minimis commission, or an APR of 0), there is no
# relevant arrangement.
law an_excluded_agreement_has_no_relevant_arrangement:
  for +high: Bool
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  {M.relevant(True{}, high, dca, tied, exc) == M.Rel{False{}, False{}, False{}} : M.Rel}

# Commission of £150 or less (the pounds counted up from the pence), CONRED 5.
law commission_of_150_pounds_or_less_is_excluded_conred_5:
  for +c: Nat
  for +apr: Nat
  for +h: {Nat.is_le(M.pounds_up(c), 150n) == True{} : Bool}
  {M.excluded(M.Conred5{}, c, apr) == True{} : Bool}

# £120 or less, CONRED 6.
law commission_of_120_pounds_or_less_is_excluded_conred_6:
  for +c: Nat
  for +apr: Nat
  for +h: {Nat.is_le(M.pounds_up(c), 120n) == True{} : Bool}
  {M.excluded(M.Conred6{}, c, apr) == True{} : Bool}

# An APR of 0 excludes, whatever the commission.
law an_apr_of_0_is_excluded:
  for +scope: M.Scheme
  for +c: Nat
  {M.excluded(scope, c, 0n) == True{} : Bool}

# More than £150 and an APR above 0: not excluded (CONRED 5) ...
law commission_above_150_pounds_is_not_excluded_conred_5:
  for +c: Nat
  for +apr: Nat
  for +h1: {Nat.is_le(M.pounds_up(c), 150n) == False{} : Bool}
  for +h2: {Nat.is_eq(apr, 0n) == False{} : Bool}
  {M.excluded(M.Conred5{}, c, apr) == False{} : Bool}

# ... and more than £120 (CONRED 6).
law commission_above_120_pounds_is_not_excluded_conred_6:
  for +c: Nat
  for +apr: Nat
  for +h1: {Nat.is_le(M.pounds_up(c), 120n) == False{} : Bool}
  for +h2: {Nat.is_eq(apr, 0n) == False{} : Bool}
  {M.excluded(M.Conred6{}, c, apr) == False{} : Bool}

# The pence are counted up to whole pounds, and to whole thousands of pounds.
def rounding_checks() -> Bool:
  Bool.and(Nat.is_eq(M.pounds_up(0n), 0n),
  Bool.and(Nat.is_eq(M.pounds_up(1n), 1n),
  Bool.and(Nat.is_eq(M.pounds_up(100n), 1n),
  Bool.and(Nat.is_eq(M.pounds_up(101n), 2n),
  Bool.and(Nat.is_eq(M.ceil_div(0n, 1000n), 0n),
  Bool.and(Nat.is_eq(M.ceil_div(1n, 1000n), 1n),
  Bool.and(Nat.is_eq(M.ceil_div(1000n, 1000n), 1n),
  Nat.is_eq(M.ceil_div(1001n, 1000n), 2n))))))))

law pence_are_counted_up_to_pounds_and_thousands:
  {rounding_checks() == True{} : Bool}

# A discretionary commission arrangement at the lowest rate the broker could select is not
# relevant; at any higher rate it is.
law a_discretionary_commission_at_the_lowest_rate_is_not_relevant:
  for +r: Nat
  {M.dca_candidate(False{}, M.HasDca{r, r}) == False{} : Bool}

law a_discretionary_commission_above_the_lowest_rate_is_relevant:
  for +r: Nat
  for +l: Nat
  for +h: {Nat.is_eq(r, l) == False{} : Bool}
  {M.dca_candidate(False{}, M.HasDca{r, l}) == True{} : Bool}

# A tie is relevant unless the captive or white-label exception is shown; a high
# commission arrangement is relevant as it is found.
law a_tie_is_relevant_unless_the_exception_is_shown:
  for +high: Bool
  for +dca: M.Dca
  for +exc: Bool
  {M.relevant(False{}, high, dca, True{}, exc) == M.Rel{M.dca_candidate(False{}, dca), high, Bool.not(exc)} : M.Rel}

law no_tie_is_no_tied_arrangement:
  for +high: Bool
  for +dca: M.Dca
  for +exc: Bool
  {M.relevant(False{}, high, dca, False{}, exc) == M.Rel{M.dca_candidate(False{}, dca), high, False{}} : M.Rel}

# Claim 3: the commission figures
# -------------------------------

# Under 39% and 10%, a very high commission is a high commission.
law very_high_commission_is_high_under_39_and_10:
  for +c: Nat
  for +tcc: Nat
  for +tac: Nat
  for +h: {M.very_high(c, tcc, tac) == True{} : Bool}
  {M.high(False{}, c, tcc, tac) == True{} : Bool}

# High commission: 39% of the total charge for credit and 10% of the credit, or 55% and 26%.
law high_commission_is_39_percent_of_the_charge_and_10_percent_of_the_credit:
  for +c: Nat
  for +tcc: Nat
  for +tac: Nat
  {M.high(False{}, c, tcc, tac) == Bool.and(Nat.is_le(Nat.mul(39n, tcc), Nat.mul(100n, c)), Nat.is_le(tac, Nat.mul(10n, c))) : Bool}

law high_commission_challenged_is_55_percent_and_26_percent:
  for +c: Nat
  for +tcc: Nat
  for +tac: Nat
  {M.high(True{}, c, tcc, tac) == Bool.and(Nat.is_le(Nat.mul(55n, tcc), Nat.mul(100n, c)), Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c))) : Bool}

law very_high_commission_is_50_percent_of_the_charge_and_22_and_a_half_percent_of_the_credit:
  for +c: Nat
  for +tcc: Nat
  for +tac: Nat
  {M.very_high(c, tcc, tac) == Bool.and(Nat.is_le(Nat.mul(50n, tcc), Nat.mul(100n, c)), Nat.is_le(Nat.mul(225n, tac), Nat.mul(1000n, c))) : Bool}

# Claim 4: every relevant arrangement adequately disclosed
# --------------------------------------------------------

# Where each relevant arrangement was adequately disclosed, none is undisclosed, so there
# is no unfair relationship.
law all_disclosed_means_no_unfair_relationship:
  for +r_dca: Bool
  for +r_high: Bool
  for +r_tied: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +h1: {Bool.and(r_dca, Bool.not(d_dca)) == False{} : Bool}
  for +h2: {Bool.and(r_high, Bool.not(d_high)) == False{} : Bool}
  for +h3: {Bool.and(r_tied, Bool.not(d_tied)) == False{} : Bool}
  {M.unfair(M.undisclosed(M.Rel{r_dca, r_high, r_tied}, d_dca, d_high, d_tied)) == False{} : Bool}

# With no unfair relationship there is no loss ...
law no_unfair_relationship_means_no_loss:
  for +rebut: Bool
  for +u: Bool
  {M.loss(False{}, rebut, u) == False{} : Bool}

# ... and an agreement that passes steps (a) to (c), with the liability rules not quashed,
# gets £0, whichever scheme. (With them quashed the answer is no figure: claim 14.)
law no_loss_means_no_redress:
  for +scope: M.Scheme
  for +redq: Bool
  for +high: Bool
  for +very: Bool
  for +rel: M.Rel
  for +und: M.Rel
  for +unfair: Bool
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  {M.res_of(M.core(scope, M.NcNone{}, False{}, False{}, redq, M.Info{high, very, rel, und, unfair, False{}}, crr, c, hy)) == M.Pay{0n} : M.Res}

# Claim 5: the loss rebuttal
# --------------------------

# Where the discretionary commission arrangement was undisclosed, showing that there was no
# loss changes nothing.
law an_undisclosed_dca_cannot_be_rebutted:
  for +unfair: Bool
  {M.loss(unfair, True{}, True{}) == M.loss(unfair, False{}, True{}) : Bool}

law the_rebuttal_removes_the_loss_otherwise:
  {M.loss(True{}, True{}, False{}) == False{} : Bool}

# Claim 6: the remedy
# -------------------
# Stated over the live path: `crr_flag` is what `assess` hands to `after_f`, and the remedy of the
# answer is the `remedy` field `after_f` gives.

def remedy_of(a: M.Ans) -> M.Remedy:
  match a:
    case M.Ans{scope, scase, nc, info, remedy, c, hy, res}:
      remedy

# Commission repayment where the high commission arrangement was undisclosed, the
# commission is very high, and the tie or the discretionary commission arrangement was
# undisclosed.
law the_remedy_is_commission_repayment_when_the_conditions_hold:
  for +scope: M.Scheme
  for +year: Nat
  for +apr: Nat
  for +info: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +dca: Bool
  for +high: Bool
  for +tied: Bool
  for +very: Bool
  for +h: {Bool.and(high, Bool.and(very, Bool.or(tied, dca))) == True{} : Bool}
  {remedy_of(M.after_f(M.crr_flag(scope, year, apr, False{}, M.Rel{dca, high, tied}, very), scope, info, c, hy)) == M.CommissionRepayment{} : M.Remedy}

law the_remedy_is_the_hybrid_otherwise:
  for +scope: M.Scheme
  for +year: Nat
  for +apr: Nat
  for +info: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +dca: Bool
  for +high: Bool
  for +tied: Bool
  for +very: Bool
  for +h: {Bool.and(high, Bool.and(very, Bool.or(tied, dca))) == False{} : Bool}
  {remedy_of(M.after_f(M.crr_flag(scope, year, apr, False{}, M.Rel{dca, high, tied}, very), scope, info, c, hy)) == M.Hybrid{} : M.Remedy}

law the_challenged_reading_repays_commission_in_every_case:
  for +scope: M.Scheme
  for +year: Nat
  for +apr: Nat
  for +info: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +und: M.Rel
  for +very: Bool
  {remedy_of(M.after_f(M.crr_flag(scope, year, apr, True{}, und, very), scope, info, c, hy)) == M.CommissionRepayment{} : M.Remedy}

# Claim 7: the commission repayment remedy
# ----------------------------------------

# C is the commission and interest on it from the agreement to the redress date ...
law the_commission_repayment_is_commission_plus_interest:
  for +comm: Nat
  for +i: Nat
  {M.crr_from(comm, i) == Nat.add(comm, i) : Nat}

# ... so C is at least the commission.
law the_commission_repayment_is_at_least_the_commission:
  for +comm: Nat
  for +i: Nat
  {Nat.is_le(comm, M.crr_from(comm, i)) == True{} : Bool}

# In a commission repayment case the redress is C exactly: no cap applies.
law a_commission_repayment_case_gets_c_exactly:
  for +scope: M.Scheme
  for +high: Bool
  for +very: Bool
  for +rel: M.Rel
  for +und: M.Rel
  for +unfair: Bool
  for +c: Nat
  for +hy: M.Hy
  for +h: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}
  {M.res_of(M.core(scope, M.NcNone{}, False{}, False{}, False{}, M.Info{high, very, rel, und, unfair, True{}}, True{}, c, hy)) == M.Pay{c} : M.Res}

# Whether the case is a commission repayment case is settled by the remedy rule alone: the
# 5th percentile test (step 10) is part of the hybrid remedy and never applies to it.
law the_5th_percentile_test_never_applies_to_commission_repayment:
  for +scope: M.Scheme
  for +year: Nat
  for +apr: Nat
  for +every: Bool
  for +und: M.Rel
  for +very: Bool
  {M.crr_flag(scope, year, apr, every, und, very) == M.repayment(every, und, very) : Bool}

# Claims 8 and 9: the hybrid remedy
# ---------------------------------

# The hybrid redress is the least of H, cap 1, cap 2 and, when the total payments made are
# given, cap 3: no more than each ...
law the_hybrid_redress_is_no_more_than_h:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +cap3: M.Opt
  {Nat.is_le(M.fig_of(M.figures_final(a, b, d, h, cap1, cap2, cap3)), h) == True{} : Bool}

law the_hybrid_redress_is_no_more_than_cap_1:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +cap3: M.Opt
  {Nat.is_le(M.fig_of(M.figures_final(a, b, d, h, cap1, cap2, cap3)), cap1) == True{} : Bool}

law the_hybrid_redress_is_no_more_than_cap_2:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +cap3: M.Opt
  {Nat.is_le(M.fig_of(M.figures_final(a, b, d, h, cap1, cap2, cap3)), cap2) == True{} : Bool}

law the_hybrid_redress_is_no_more_than_cap_3_when_given:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +x: Nat
  {Nat.is_le(M.fig_of(M.figures_final(a, b, d, h, cap1, cap2, M.Has{x})), x) == True{} : Bool}

# ... and equal to one of them.
def is_cap3(f: Nat, cap3: M.Opt) -> Bool:
  match cap3:
    case M.Nope{}:
      False{}
    case M.Has{x}:
      Nat.is_eq(f, x)

def is_one_of(+f: Nat, +h: Nat, +cap1: Nat, +cap2: Nat, cap3: M.Opt) -> Bool:
  Bool.or(Nat.is_eq(f, h), Bool.or(Nat.is_eq(f, cap1), Bool.or(Nat.is_eq(f, cap2), is_cap3(f, cap3))))

law the_hybrid_redress_is_one_of_them:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +cap3: M.Opt
  {is_one_of(M.fig_of(M.figures_final(a, b, d, h, cap1, cap2, cap3)), h, cap1, cap2, cap3) == True{} : Bool}

# Claim 9: hybrid redress is no more than C, because cap 1 is 90% of C, rounded half up.
law the_hybrid_redress_is_no_more_than_c:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +cap2: Nat
  for +c: Nat
  for +cap3: M.Opt
  {Nat.is_le(M.fig_of(M.figures_from(a, b, d, cap2, c, cap3)), c) == True{} : Bool}

# H is half of C plus D, half a penny rounding up; cap 1 is 90% of C, half a penny rounding
# up; cap 2 and D are n payments each short, and interest.
law the_hybrid_figures_are_built_as_the_rules_say:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +cap2: Nat
  for +c: Nat
  for +cap3: M.Opt
  {M.figures_from(a, b, d, cap2, c, cap3) == M.figures_final(a, b, d, Nat.div(Nat.add(Nat.add(c, d), 1n), 2n), Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n), cap2, cap3) : M.Hy}

def hybrid_checks() -> Bool:
  Bool.and(Nat.is_eq(M.fig_of(M.figures_from(0n, 0n, 0n, 100n, 10n, M.Nope{})), 5n),
  Bool.and(Nat.is_eq(M.fig_of(M.figures_from(0n, 0n, 100n, 100n, 10n, M.Nope{})), 9n),
  Bool.and(Nat.is_eq(M.fig_of(M.figures_from(0n, 0n, 0n, 2n, 10n, M.Nope{})), 2n),
  Bool.and(Nat.is_eq(M.fig_of(M.figures_from(0n, 0n, 0n, 100n, 10n, M.Has{1n})), 1n),
  Bool.and(Nat.is_eq(M.fig_of(M.figures_from(0n, 0n, 0n, 100n, 3n, M.Nope{})), 2n),
  Nat.is_eq(M.fig_of(M.figures_from(0n, 0n, 10n, 100n, 1n, M.Nope{})), 1n))))))

law the_hybrid_formulas_on_small_figures:
  {hybrid_checks() == True{} : Bool}

# What n payments each short by d come to: n x d, and interest on d from each payment date.
law the_shortfall_is_n_times_the_difference_and_interest:
  for +n: Nat
  for +diff: Nat
  for +i: Nat
  {M.shortfall_from(n, diff, i) == Nat.add(Nat.mul(n, diff), i) : Nat}

# Claim 10: the minimal cost of credit
# ------------------------------------

# An APR at or below the 5th percentile gives £0 in a hybrid case.
law an_apr_at_or_below_the_5th_percentile_gives_nothing:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +year: Nat
  for +apr: Nat
  for +mo: M.Opt
  for +dca: M.Dca
  for +p: Nat
  for +n: Nat
  for +c: Nat
  for +g: Nat
  for +cap3: M.Opt
  for +h: {M.minimal(scope, year, apr) == True{} : Bool}
  {M.hy_result(M.hybrid(cf, M.minimal(scope, year, apr), mo, scope, year, dca, apr, p, n, c, g, cap3)) == M.Pay{0n} : M.Res}

# The tables of 5th percentile APRs, in hundredths of a percent: for each year, an APR of
# the figure is minimal and one more is not.
def p5_pair(+scope: M.Scheme, +year: Nat, +v: Nat) -> Bool:
  Bool.and(M.minimal(scope, year, v), Bool.not(M.minimal(scope, year, 1n+v)))

law the_5th_percentile_for_conred_5_in_2014:
  {p5_pair(M.Conred5{}, 2014n, 420n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2015:
  {p5_pair(M.Conred5{}, 2015n, 426n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2016:
  {p5_pair(M.Conred5{}, 2016n, 290n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2017:
  {p5_pair(M.Conred5{}, 2017n, 320n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2018:
  {p5_pair(M.Conred5{}, 2018n, 292n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2019:
  {p5_pair(M.Conred5{}, 2019n, 390n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2020:
  {p5_pair(M.Conred5{}, 2020n, 390n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2021:
  {p5_pair(M.Conred5{}, 2021n, 310n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2022:
  {p5_pair(M.Conred5{}, 2022n, 390n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2023:
  {p5_pair(M.Conred5{}, 2023n, 491n) == True{} : Bool}

law the_5th_percentile_for_conred_5_in_2024:
  {p5_pair(M.Conred5{}, 2024n, 390n) == True{} : Bool}

law the_5th_percentile_for_conred_6_in_2007:
  {p5_pair(M.Conred6{}, 2007n, 690n) == True{} : Bool}

law the_5th_percentile_for_conred_6_in_2008:
  {p5_pair(M.Conred6{}, 2008n, 590n) == True{} : Bool}

law the_5th_percentile_for_conred_6_in_2009:
  {p5_pair(M.Conred6{}, 2009n, 590n) == True{} : Bool}

law the_5th_percentile_for_conred_6_in_2010:
  {p5_pair(M.Conred6{}, 2010n, 566n) == True{} : Bool}

law the_5th_percentile_for_conred_6_in_2011:
  {p5_pair(M.Conred6{}, 2011n, 490n) == True{} : Bool}

law the_5th_percentile_for_conred_6_in_2012:
  {p5_pair(M.Conred6{}, 2012n, 473n) == True{} : Bool}

law the_5th_percentile_for_conred_6_in_2013:
  {p5_pair(M.Conred6{}, 2013n, 480n) == True{} : Bool}

law the_5th_percentile_for_conred_6_in_2014:
  {p5_pair(M.Conred6{}, 2014n, 420n) == True{} : Bool}

# Tables of credit limits, in thousands of pounds, by year entered into (CONRED 5 table
# 5.1.18R; CONRED 6 table 6.1.18R, with none before 6 April 2008).
def cap_pair(scope: M.Scheme, d: M.Date, v: Nat) -> Bool:
  Nat.is_eq(M.cap_value(M.cap_of(scope, d)), v)

law the_credit_limit_for_conred_5_in_2014:
  {cap_pair(M.Conred5{}, M.Date{2014n, 6n, 1n}, 56n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2015:
  {cap_pair(M.Conred5{}, M.Date{2015n, 6n, 1n}, 60n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2016:
  {cap_pair(M.Conred5{}, M.Date{2016n, 6n, 1n}, 61n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2017:
  {cap_pair(M.Conred5{}, M.Date{2017n, 6n, 1n}, 65n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2018:
  {cap_pair(M.Conred5{}, M.Date{2018n, 6n, 1n}, 68n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2019:
  {cap_pair(M.Conred5{}, M.Date{2019n, 6n, 1n}, 70n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2020:
  {cap_pair(M.Conred5{}, M.Date{2020n, 6n, 1n}, 73n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2021:
  {cap_pair(M.Conred5{}, M.Date{2021n, 6n, 1n}, 75n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2022:
  {cap_pair(M.Conred5{}, M.Date{2022n, 6n, 1n}, 80n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2023:
  {cap_pair(M.Conred5{}, M.Date{2023n, 6n, 1n}, 82n) == True{} : Bool}

law the_credit_limit_for_conred_5_in_2024:
  {cap_pair(M.Conred5{}, M.Date{2024n, 6n, 1n}, 82n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_2007_to_5_april_2008_start:
  {cap_pair(M.Conred6{}, M.Date{2007n, 6n, 1n}, 0n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_5_april_2008:
  {cap_pair(M.Conred6{}, M.Date{2008n, 4n, 5n}, 0n) == True{} : Bool}

# Before 6 April 2008 the table sets no limit at all, which is not the same as a limit of
# nothing: cap_value reads both as 0, so these two say which it is.
law there_is_no_table_limit_for_conred_6_in_2007:
  {M.cap_of(M.Conred6{}, M.Date{2007n, 6n, 1n}) == M.NoCap{} : M.Cap}

law there_is_no_table_limit_for_conred_6_on_5_april_2008:
  {M.cap_of(M.Conred6{}, M.Date{2008n, 4n, 5n}) == M.NoCap{} : M.Cap}

law the_credit_limit_for_conred_6_in_6_april_2008:
  {cap_pair(M.Conred6{}, M.Date{2008n, 4n, 6n}, 38n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_end_2008:
  {cap_pair(M.Conred6{}, M.Date{2008n, 12n, 31n}, 38n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_2009:
  {cap_pair(M.Conred6{}, M.Date{2009n, 6n, 1n}, 39n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_2010:
  {cap_pair(M.Conred6{}, M.Date{2010n, 6n, 1n}, 43n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_2011:
  {cap_pair(M.Conred6{}, M.Date{2011n, 6n, 1n}, 45n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_2012:
  {cap_pair(M.Conred6{}, M.Date{2012n, 6n, 1n}, 47n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_2013:
  {cap_pair(M.Conred6{}, M.Date{2013n, 6n, 1n}, 51n) == True{} : Bool}

law the_credit_limit_for_conred_6_in_early_2014:
  {cap_pair(M.Conred6{}, M.Date{2014n, 1n, 1n}, 56n) == True{} : Bool}

# A credit limit is a limit in thousands of pounds: an amount (rounded up to whole thousands
# of pounds) up to the limit is within it; an adapted vehicle has no limit.
law credit_within_a_limit_is_allowed:
  for +credit: Nat
  for +k: Nat
  for +h: {Nat.is_le(M.thousands(credit), k) == True{} : Bool}
  {M.credit_ok(False{}, M.Cap{k}, credit) == True{} : Bool}

law credit_above_a_limit_is_not_allowed:
  for +credit: Nat
  for +k: Nat
  for +h: {Nat.is_le(M.thousands(credit), k) == False{} : Bool}
  {M.credit_ok(False{}, M.Cap{k}, credit) == False{} : Bool}

law an_adapted_vehicle_has_no_credit_limit:
  for +cap: M.Cap
  for +credit: Nat
  {M.credit_ok(True{}, cap, credit) == True{} : Bool}

# Claims 13 and 14: the switches
# ------------------------------

# 13. Scheme 1 quashed: no figure for a CONRED 6 agreement ...
law scheme_1_quashed_gives_no_figure_for_conred_6:
  for +nc: M.Nc
  for +liabq: Bool
  for +redq: Bool
  for +info: M.Info
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  {M.res_of(M.core(M.Conred6{}, nc, True{}, liabq, redq, info, crr, c, hy)) == M.NoFig{M.Scheme1{}} : M.Res}

# ... and the same answer as with it in force for any other agreement.
law scheme_1_quashed_changes_nothing_for_other_agreements:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +liabq: Bool
  for +redq: Bool
  for +info: M.Info
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  for +h: {Nat.is_eq(M.scheme_tag(scope), 6n) == False{} : Bool}
  {M.core(scope, nc, True{}, liabq, redq, info, crr, c, hy) == M.core(scope, nc, False{}, liabq, redq, info, crr, c, hy) : M.Ans}

# 14. Liability rules quashed: no figure for every agreement that passes (a) to (c).
law liability_rules_quashed_gives_no_figure:
  for +scope: M.Scheme
  for +redq: Bool
  for +info: M.Info
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  for +h: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}
  {M.res_of(M.core(scope, M.NcNone{}, False{}, True{}, redq, info, crr, c, hy)) == M.NoFig{M.Liability{}} : M.Res}

# Redress rules quashed: no figure exactly where the rules as made find an unfair
# relationship causing loss ...
law redress_rules_quashed_gives_no_figure_where_there_is_loss:
  for +scope: M.Scheme
  for +high: Bool
  for +very: Bool
  for +rel: M.Rel
  for +und: M.Rel
  for +unfair: Bool
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  for +h: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}
  {M.res_of(M.core(scope, M.NcNone{}, False{}, False{}, True{}, M.Info{high, very, rel, und, unfair, True{}}, crr, c, hy)) == M.NoFig{M.RedressRules{}} : M.Res}

# ... and otherwise the same answer.
law redress_rules_quashed_changes_nothing_without_loss:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +s1q: Bool
  for +liabq: Bool
  for +high: Bool
  for +very: Bool
  for +rel: M.Rel
  for +und: M.Rel
  for +unfair: Bool
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  {M.core(scope, nc, s1q, liabq, True{}, M.Info{high, very, rel, und, unfair, False{}}, crr, c, hy) == M.core(scope, nc, s1q, liabq, False{}, M.Info{high, very, rel, und, unfair, False{}}, crr, c, hy) : M.Ans}


# Helpers for comparing two answers
# ---------------------------------

# a implies b
def imp(a: Bool, b: Bool) -> Bool:
  Bool.or(Bool.not(a), b)

# The first answer is no less than the second, where both give a figure.
def at_least(a: M.Res, b: M.Res) -> Bool:
  match a:
    case M.Pay{x}:
      match b:
        case M.Pay{y}:
          Nat.is_le(y, x)
        case M.NoFig{w}:
          True{}
    case M.NoFig{v}:
      True{}

# The stronger form: the first is at least the second, and it gives a figure wherever the second does
# (no figure first beside a figure second is False here, though at_least lets it pass).
def at_least_and_pay(a: M.Res, b: M.Res) -> Bool:
  match a:
    case M.Pay{x}:
      match b:
        case M.Pay{y}:
          Nat.is_le(y, x)
        case M.NoFig{w}:
          True{}
    case M.NoFig{v}:
      match b:
        case M.Pay{y}:
          False{}
        case M.NoFig{w}:
          True{}

# Each arrangement the first finds, the second finds too.
def rel_le(a: M.Rel, b: M.Rel) -> Bool:
  match a:
    case M.Rel{d1, h1, t1}:
      match b:
        case M.Rel{d2, h2, t2}:
          Bool.and(imp(d1, d2), Bool.and(imp(h1, h2), imp(t1, t2)))


# Claims 15 and 17: the shape of the answer, and what a wider reading can only add
# --------------------------------------------------------------------------------

# In a hybrid case the redress never comes to more than C (claim 9), so a case settled
# by commission repayment, which is C, is never less than the same case settled as a hybrid.
law the_hybrid_remedy_never_gives_more_than_commission_repayment:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +cap2: Nat
  for +c: Nat
  for +cap3: M.Opt
  {at_least(M.Pay{c}, M.hy_result(M.figures_from(a, b, d, cap2, c, cap3))) == True{} : Bool}

# Where the cost of credit is minimal, the hybrid redress is 0; where no multiplier is
# found, there is no figure.
law a_minimal_cost_of_credit_is_never_more_than_commission_repayment:
  for +c: Nat
  {at_least(M.Pay{c}, M.hy_result(M.HyMin{})) == True{} : Bool}

# With no multiplier the hybrid remedy has no figure: the answer is no figure, for want of Table 11.
law no_multiplier_gives_the_table_11_answer:
  {M.hy_result(M.HyNo11{}) == M.NoFig{M.Table11{}} : M.Res}

# The by-year reading has a multiplier only for CONRED 5 agreements of 2017 to 2020.
law the_by_year_multiplier_is_missing_outside_2017_to_2020:
  for +year: Nat
  for +ho: {Bool.or(Bool.not(Nat.is_le(2017n, year)), Bool.not(Nat.is_le(year, 2020n))) == True{} : Bool}
  {M.mult(M.Conred5{}, True{}, year) == M.Nope{} : M.Opt}

law the_by_year_multiplier_is_missing_in_conred_6:
  for +year: Nat
  {M.mult(M.Conred6{}, True{}, year) == M.Nope{} : M.Opt}

law the_by_year_multiplier_is_missing_outside_both_schemes:
  for +year: Nat
  {M.mult(M.Outside{}, True{}, year) == M.Nope{} : M.Opt}

# In general: wherever the by-year reading has no multiplier, a hybrid case whose APR is above the 5th
# percentile has no figure (the Table 11 answer), in either scheme.
law by_year_without_a_multiplier_gives_no_figure_unless_the_apr_is_minimal:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +year: Nat
  for +dca: M.Dca
  for +apr: Nat
  for +p: Nat
  for +n: Nat
  for +c: Nat
  for +g: Nat
  for +o: M.Opt
  for +hn: {M.mult(scope, True{}, year) == M.Nope{} : M.Opt}
  for +hm: {M.minimal(scope, year, apr) == False{} : Bool}
  {M.hy_result(M.hybrid(cf, M.minimal(scope, year, apr), M.mult(scope, True{}, year), scope, year, dca, apr, p, n, c, g, o)) == M.NoFig{M.Table11{}} : M.Res}

# For CONRED 6 there is no by-year multiplier in any year.
law by_year_in_conred_6_gives_no_figure_unless_the_apr_is_minimal:
  for +cf: M.Cfg
  for +year: Nat
  for +dca: M.Dca
  for +apr: Nat
  for +p: Nat
  for +n: Nat
  for +c: Nat
  for +g: Nat
  for +o: M.Opt
  for +hm: {M.minimal(M.Conred6{}, year, apr) == False{} : Bool}
  {M.hy_result(M.hybrid(cf, M.minimal(M.Conred6{}, year, apr), M.mult(M.Conred6{}, True{}, year), M.Conred6{}, year, dca, apr, p, n, c, g, o)) == M.NoFig{M.Table11{}} : M.Res}

# So, under the by-year reading, in a CONRED 5 hybrid case of a year outside 2017 to 2020 there
# is no figure (the Table 11 answer) unless the APR is at or below the 5th percentile, when the
# hybrid remedy gives nothing (Pay 0).
law by_year_outside_2017_to_2020_gives_no_figure_unless_the_apr_is_minimal:
  for +cf: M.Cfg
  for +year: Nat
  for +dca: M.Dca
  for +apr: Nat
  for +p: Nat
  for +n: Nat
  for +c: Nat
  for +g: Nat
  for +o: M.Opt
  for +ho: {Bool.or(Bool.not(Nat.is_le(2017n, year)), Bool.not(Nat.is_le(year, 2020n))) == True{} : Bool}
  for +hm: {M.minimal(M.Conred5{}, year, apr) == False{} : Bool}
  {M.hy_result(M.hybrid(cf, M.minimal(M.Conred5{}, year, apr), M.mult(M.Conred5{}, True{}, year), M.Conred5{}, year, dca, apr, p, n, c, g, o)) == M.NoFig{M.Table11{}} : M.Res}

# A wider finding of loss, and a wider use of commission repayment, never gives a smaller
# figure, where both give one.
law a_wider_loss_and_a_wider_remedy_never_give_less:
  for +l1: Bool
  for +l2: Bool
  for +redq: Bool
  for +crr1: Bool
  for +crr2: Bool
  for +scope: M.Scheme
  for +info1: M.Info
  for +info2: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +h1: {imp(l1, l2) == True{} : Bool}
  for +h2: {imp(crr1, crr2) == True{} : Bool}
  for +hb: {at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}
  {at_least(M.res_of(M.after_e(l2, scope, redq, info2, crr2, c, hy)), M.res_of(M.after_e(l1, scope, redq, info1, crr1, c, hy))) == True{} : Bool}

# Claim 15: every_case. Every case is a commission repayment case ...
law every_case_makes_every_case_a_commission_repayment_case:
  for +und: M.Rel
  for +very: Bool
  {M.repayment(True{}, und, very) == True{} : Bool}

# ... so it never gives less than as_made.
law every_case_never_gives_less_than_as_made:
  for +l: Bool
  for +redq: Bool
  for +scope: M.Scheme
  for +info: M.Info
  for +und: M.Rel
  for +very: Bool
  for +c: Nat
  for +hy: M.Hy
  for +hb: {at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}
  {at_least_and_pay(M.res_of(M.after_e(l, scope, redq, info, M.repayment(True{}, und, very), c, hy)), M.res_of(M.after_e(l, scope, redq, info, M.repayment(False{}, und, very), c, hy))) == True{} : Bool}

# Which agreements are scheme cases (step (b) of the answer), for both schemes and wired to the whole
# answer. An agreement outside both schemes, not a regulated agreement (CONRED 6, before 6 April 2008,
# credit over 25 thousand pounds, adapted vehicle or not), with no commission, or with credit above
# the limit is not a scheme case and the answer is no redress (Pay 0); the one exception is a CONRED 6
# agreement with the scheme 1 reading quashed, which gets no figure, for scheme 1, first. An agreement
# with none of these is a scheme case.

def nc_is_none(nc: M.Nc) -> Bool:
  match nc:
    case M.NcNone{}:
      True{}
    case M.NcOutside{}:
      False{}
    case M.NcNoCommission{}:
      False{}
    case M.NcAboveLimit{}:
      False{}
    case M.NcNotRegulated{}:
      False{}

def scase_of(a: M.Ans) -> Bool:
  match a:
    case M.Ans{scope, scase, nc, info, remedy, c, hy, res}:
      scase

def res_is_zero(r: M.Res) -> Bool:
  match r:
    case M.Pay{x}:
      Nat.is_eq(x, 0n)
    case M.NoFig{w}:
      False{}

def not_a_case(+a: M.Ans) -> Bool:
  Bool.and(Bool.not(scase_of(a)), res_is_zero(M.res_of(a)))

law an_agreement_outside_both_schemes_is_not_a_case:
  for +cf: M.Cfg
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  {not_a_case(M.assess_with(cf, M.Outside{}, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)) == True{} : Bool}

law a_not_regulated_agreement_is_not_a_case:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +hn: {M.not_regulated(scope, agree, credit) == True{} : Bool}
  for +hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}
  {not_a_case(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)) == True{} : Bool}

law an_agreement_with_no_commission_is_not_a_case:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +hn: {Nat.is_eq(comm, 0n) == True{} : Bool}
  for +hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}
  {not_a_case(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)) == True{} : Bool}

law an_agreement_with_credit_above_the_limit_is_not_a_case:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +hn: {Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit)) == True{} : Bool}
  for +hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}
  {not_a_case(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)) == True{} : Bool}

law an_agreement_with_none_of_these_is_a_scheme_case:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +h0: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}
  for +hn: {M.not_regulated(scope, agree, credit) == False{} : Bool}
  for +hc: {Nat.is_eq(comm, 0n) == False{} : Bool}
  for +hl: {Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit)) == False{} : Bool}
  for +hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}
  {scase_of(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)) == True{} : Bool}

# Claim 14, in full: quashing the redress rules changes the answer only where the rules as made find
# an unfair relationship causing loss in a scheme case, with the liability rules and scheme 1 not
# quashed. Everywhere else (outside both schemes, not regulated, no commission, credit above the
# limit, scheme 1 quashed for CONRED 6, the liability rules quashed, or no loss found) it changes
# nothing.
law quashing_the_redress_rules_changes_nothing_unless_the_rules_find_loss:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +hq: {Bool.or(Bool.or(Nat.is_eq(M.scheme_tag(scope), 0n), Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q)), Bool.or(Bool.not(nc_is_none(M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))))), Bool.or(liabq, Bool.not(info_loss(M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut)))))) == True{} : Bool}
  {M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, True{}, high55, every, by_year, eight) == M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, False{}, high55, every, by_year, eight) : M.Ans}

# Claims 9 to 11, wired: how the hybrid figures are built. D is the shortfall of the payments at the
# APR over the payments at the adjusted rate, cap 2 the shortfall over the payments at the 5th percentile,
# H the midpoint of C and D counted up, cap 1 nine tenths of C counted up, and the figure the least of
# H, cap 1 and cap 2, less again to cap 3 when there is one.
law the_hybrid_figures_are_built_from_the_payments_the_rules_say:
  for +cf: M.Cfg
  for +a: Nat
  for +b: Nat
  for +e: Nat
  for +n: Nat
  for +c: Nat
  for +g: Nat
  for +cap3: M.Opt
  {M.figures(cf, a, b, e, n, c, g, cap3) == M.HyFig{a, b, M.shortfall(cf, n, Nat.sub(a, b), g), Nat.div(Nat.add(Nat.add(c, M.shortfall(cf, n, Nat.sub(a, b), g)), 1n), 2n), Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n), M.shortfall(cf, n, Nat.sub(a, e), g), cap3, M.lessen(Nat.min(Nat.div(Nat.add(Nat.add(c, M.shortfall(cf, n, Nat.sub(a, b), g)), 1n), 2n), Nat.min(Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n), M.shortfall(cf, n, Nat.sub(a, e), g))), cap3)} : M.Hy}

law cap_3_lowers_the_figure_to_cap_3_when_there_is_one:
  for +m: Nat
  for +x: Nat
  {M.lessen(m, M.Has{x}) == Nat.min(m, x) : Nat}

law with_no_cap_3_the_figure_is_not_lowered:
  for +m: Nat
  {M.lessen(m, M.Nope{}) == m : Nat}

law the_hybrid_is_built_from_the_payments_at_the_apr_the_adjusted_rate_and_the_5th_percentile:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +year: Nat
  for +dca: M.Dca
  for +apr: Nat
  for +p: Nat
  for +n: Nat
  for +c: Nat
  for +g: Nat
  for +m: Nat
  for +cap3: M.Opt
  {M.hybrid(cf, False{}, M.Has{m}, scope, year, dca, apr, p, n, c, g, cap3) == M.figures(cf, M.payment(cf, p, Nat.mul(apr, 1000n), n), M.payment(cf, p, M.adjusted(dca, apr, m), n), M.payment(cf, p, Nat.mul(M.p5(scope, year), 1000n), n), n, c, g, cap3) : M.Hy}

# Cap 3 is what was paid, less the credit, plus the interest on that.
law cap_3_is_what_was_paid_less_the_credit_plus_interest_on_that:
  for +cf: M.Cfg
  for +t: Nat
  for +tac: Nat
  for +g: Nat
  {M.cap3_of(cf, M.Has{t}, tac, g) == M.Has{Nat.add(Nat.sub(t, tac), M.interest(cf, Nat.sub(t, tac), g))} : M.Opt}

law cap_3_is_absent_when_the_amount_paid_is_not_given:
  for +cf: M.Cfg
  for +tac: Nat
  for +g: Nat
  {M.cap3_of(cf, M.Nope{}, tac, g) == M.Nope{} : M.Opt}

def remedy_is_none(r: M.Remedy) -> Bool:
  match r:
    case M.NoRemedy{}:
      True{}
    case M.CommissionRepayment{}:
      False{}
    case M.Hybrid{}:
      False{}

def no_redress(+a: M.Ans) -> Bool:
  Bool.and(res_is_zero(M.res_of(a)), remedy_is_none(remedy_of(a)))

# An unfairness rebuttal (the firm shows no unfair relationship) leaves no loss: with the liability
# rules in force the answer is nothing (Pay 0) with no remedy.
law a_rebutted_unfair_relationship_gives_no_redress:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +hl: {liabq == False{} : Bool}
  for +hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}
  {no_redress(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, True{}, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)) == True{} : Bool}

# The unfairness finding itself, under the rebuttal: an unfairness rebuttal leaves no unfair relationship
# (the unfair field of the findings is False), not only no loss.
def info_unfair(+i: M.Info) -> Bool:
  match i:
    case M.Info{high, very, rel, und, unfair, loss}:
      unfair

def ans_info(+a: M.Ans) -> M.Info:
  match a:
    case M.Ans{scope, scase, nc, info, remedy, c, hy, res}:
      info

law a_rebutted_unfair_relationship_is_found_not_unfair:
  for +high: Bool
  for +very: Bool
  for +rel: M.Rel
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +rebut: Bool
  {info_unfair(M.info_of(high, very, rel, d_dca, d_high, d_tied, True{}, rebut)) == False{} : Bool}

# On the whole answer: with the unfairness rebuttal made, the findings the answer reports have no unfair
# relationship, on every path (outside both schemes, scheme 1 quashed, not covered, liability quashed, or
# the findings themselves).
law a_rebutted_unfair_relationship_is_reported_as_not_unfair_on_the_whole_answer:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  {info_unfair(ans_info(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, True{}, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight))) == False{} : Bool}

# Claim 17: 55_and_26. A commission that is high on the 55% and 26% test is high on the
# 39% and 10% test.
law high_on_55_and_26_is_high_on_39_and_10:
  for +c: Nat
  for +tcc: Nat
  for +tac: Nat
  {imp(M.high(True{}, c, tcc, tac), M.high(False{}, c, tcc, tac)) == True{} : Bool}

# So the narrower test never finds more arrangements, never finds more loss ...
law a_narrower_high_commission_test_never_finds_more:
  for +excl: Bool
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +h1: Bool
  for +h2: Bool
  for +hh: {imp(h1, h2) == True{} : Bool}
  {rel_le(M.relevant(excl, h1, dca, tied, exc), M.relevant(excl, h2, dca, tied, exc)) == True{} : Bool}

law a_narrower_high_commission_test_never_finds_more_loss:
  for +unfair_rebut: Bool
  for +excl: Bool
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +rebut: Bool
  for +h1: Bool
  for +h2: Bool
  for +hh: {imp(h1, h2) == True{} : Bool}
  {imp(M.loss(M.not_rebutted(unfair_rebut, M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied)), rebut, M.dca_of(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied))), M.loss(M.not_rebutted(unfair_rebut, M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied)), rebut, M.dca_of(M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied)))) == True{} : Bool}

# ... and never calls for commission repayment where the wider test does not.
law a_narrower_high_commission_test_never_calls_for_more_repayment:
  for +excl: Bool
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +every: Bool
  for +very: Bool
  for +h1: Bool
  for +h2: Bool
  for +hh: {imp(h1, h2) == True{} : Bool}
  {imp(M.repayment(every, M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied), very), M.repayment(every, M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied), very)) == True{} : Bool}

# So the answer on 55_and_26 is never more than the answer on 39_and_10.
law the_55_and_26_answer_is_never_more_than_the_39_and_10_answer:
  for +unfair_rebut: Bool
  for +excl: Bool
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +rebut: Bool
  for +every: Bool
  for +very: Bool
  for +h1: Bool
  for +h2: Bool
  for +redq: Bool
  for +scope: M.Scheme
  for +info1: M.Info
  for +info2: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +hh: {imp(h1, h2) == True{} : Bool}
  for +hb: {at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}
  {at_least(M.res_of(M.after_e(M.loss(M.not_rebutted(unfair_rebut, M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied)), rebut, M.dca_of(M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied))), scope, redq, info2, M.repayment(every, M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied), very), c, hy)), M.res_of(M.after_e(M.loss(M.not_rebutted(unfair_rebut, M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied)), rebut, M.dca_of(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied))), scope, redq, info1, M.repayment(every, M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied), very), c, hy))) == True{} : Bool}

# Tables, thresholds and the calendar
# -----------------------------------


# Is this optional number the one given, or missing?
def opt_is(o: M.Opt, v: Nat) -> Bool:
  match o:
    case M.Nope{}:
      False{}
    case M.Has{x}:
      Nat.is_eq(x, v)

def opt_none(o: M.Opt) -> Bool:
  match o:
    case M.Nope{}:
      True{}
    case M.Has{x}:
      False{}

def date_is(a: M.Date, b: M.Date) -> Bool:
  match a:
    case M.Date{y1, m1, d1}:
      match b:
        case M.Date{y2, m2, d2}:
          Bool.and(Nat.is_eq(y1, y2), Bool.and(Nat.is_eq(m1, m2), Nat.is_eq(d1, d2)))

def rate_of(y: Nat) -> Nat:
  M.head(M.skip(Nat.sub(y, 2007n), M.rates()))

def eight_of(y: Nat) -> Nat:
  M.head(M.skip(Nat.sub(y, 2007n), M.rates_eight()))

def leap_checks() -> Bool:
  Bool.and(M.leap(2000n), Bool.and(M.leap(2024n), Bool.and(M.leap(2020n), Bool.and(Bool.not(M.leap(1900n)), Bool.and(Bool.not(M.leap(2100n)), Bool.and(Bool.not(M.leap(2023n)), Bool.not(M.leap(2019n))))))))

# Leap years: every fourth year, except a century year not divisible by 400.
law the_leap_years:
  {leap_checks() == True{} : Bool}

def month_checks() -> Bool:
  Bool.and(Nat.is_eq(M.month_length(0n, False{}), 31n), Bool.and(Nat.is_eq(M.month_length(1n, False{}), 28n), Bool.and(Nat.is_eq(M.month_length(2n, False{}), 31n), Bool.and(Nat.is_eq(M.month_length(3n, False{}), 30n), Bool.and(Nat.is_eq(M.month_length(4n, False{}), 31n), Bool.and(Nat.is_eq(M.month_length(5n, False{}), 30n), Bool.and(Nat.is_eq(M.month_length(6n, False{}), 31n), Bool.and(Nat.is_eq(M.month_length(7n, False{}), 31n), Bool.and(Nat.is_eq(M.month_length(8n, False{}), 30n), Bool.and(Nat.is_eq(M.month_length(9n, False{}), 31n), Bool.and(Nat.is_eq(M.month_length(10n, False{}), 30n), Bool.and(Nat.is_eq(M.month_length(11n, False{}), 31n), Nat.is_eq(M.month_length(1n, True{}), 29n)))))))))))))

# The months have 31, 28 (29 in a leap year), 31, 30, 31, 30, 31, 31, 30, 31, 30 and 31 days.
law the_lengths_of_the_months:
  {month_checks() == True{} : Bool}

def ordinal_checks() -> Bool:
  Bool.and(Nat.is_eq(M.ordinal(M.Date{2024n, 1n, 1n}), 1n), Bool.and(Nat.is_eq(M.ordinal(M.Date{2024n, 3n, 1n}), 61n), Bool.and(Nat.is_eq(M.ordinal(M.Date{2023n, 3n, 1n}), 60n), Bool.and(Nat.is_eq(M.ordinal(M.Date{2024n, 12n, 31n}), 366n), Bool.and(Nat.is_eq(M.ordinal(M.Date{2023n, 12n, 31n}), 365n), Nat.is_eq(M.ordinal(M.Date{2023n, 1n, 31n}), 31n))))))

# The day of the year: 1 January is day 1; 1 March is day 61 in 2024 and day 60 in 2023.
law the_day_of_the_year:
  {ordinal_checks() == True{} : Bool}

def month_adding_checks() -> Bool:
  Bool.and(date_is(M.add_months(M.Date{2024n, 1n, 31n}, 1n), M.Date{2024n, 2n, 29n}), Bool.and(date_is(M.add_months(M.Date{2023n, 1n, 31n}, 1n), M.Date{2023n, 2n, 28n}), Bool.and(date_is(M.add_months(M.Date{2023n, 12n, 15n}, 2n), M.Date{2024n, 2n, 15n}), Bool.and(date_is(M.add_months(M.Date{2023n, 3n, 31n}, 1n), M.Date{2023n, 4n, 30n}), Bool.and(date_is(M.add_months(M.Date{2023n, 5n, 10n}, 0n), M.Date{2023n, 5n, 10n}), Bool.and(date_is(M.add_months(M.Date{2023n, 5n, 10n}, 12n), M.Date{2024n, 5n, 10n}), date_is(M.add_months(M.Date{2023n, 11n, 30n}, 3n), M.Date{2024n, 2n, 29n})))))))

# A number of months on keeps the day, or the last day of a shorter month.
law months_on_from_a_date:
  {month_adding_checks() == True{} : Bool}

def order_checks() -> Bool:
  Bool.and(M.earlier(M.Date{2024n,1n,1n}, M.Date{2024n,1n,2n}), Bool.and(Bool.not(M.earlier(M.Date{2024n,1n,2n}, M.Date{2024n,1n,1n})), Bool.and(Bool.not(M.earlier(M.Date{2024n,1n,1n}, M.Date{2024n,1n,1n})), Bool.and(M.earlier(M.Date{2023n,12n,31n}, M.Date{2024n,1n,1n}), Bool.and(Bool.not(M.earlier(M.Date{2024n,2n,1n}, M.Date{2024n,1n,31n})), M.earlier(M.Date{2023n,6n,1n}, M.Date{2024n,1n,1n}))))))

# A date is earlier than another by year, then month, then day, and not earlier than itself.
law which_date_is_earlier:
  {order_checks() == True{} : Bool}

def rate_checks_2007() -> Bool:
  Bool.and(Nat.is_eq(rate_of(2007n), 651n), Bool.and(Nat.is_eq(rate_of(2008n), 568n), Bool.and(Nat.is_eq(rate_of(2009n), 300n), Nat.is_eq(rate_of(2010n), 300n))))

# The yearly rate of compensatory interest (hundredths of a percent) for 2007 to 2010, from the
# 6 April 2007 start of the table in 5.4.35R.
law the_compensatory_rates_for_2007_to_2010:
  {rate_checks_2007() == True{} : Bool}

def rate_checks_2011() -> Bool:
  Bool.and(Nat.is_eq(rate_of(2011n), 300n), Bool.and(Nat.is_eq(rate_of(2012n), 300n), Bool.and(Nat.is_eq(rate_of(2013n), 300n), Bool.and(Nat.is_eq(rate_of(2014n), 300n), Bool.and(Nat.is_eq(rate_of(2015n), 300n), Nat.is_eq(rate_of(2016n), 300n))))))

# The yearly rate of compensatory interest (hundredths of a percent) for 2011 to 2016, from the
# 6 April 2007 start of the table in 5.4.35R.
law the_compensatory_rates_for_2011_to_2016:
  {rate_checks_2011() == True{} : Bool}

def rate_checks_2017() -> Bool:
  Bool.and(Nat.is_eq(rate_of(2017n), 300n), Bool.and(Nat.is_eq(rate_of(2018n), 300n), Bool.and(Nat.is_eq(rate_of(2019n), 300n), Bool.and(Nat.is_eq(rate_of(2020n), 300n), Bool.and(Nat.is_eq(rate_of(2021n), 300n), Nat.is_eq(rate_of(2022n), 300n))))))

# The yearly rate of compensatory interest (hundredths of a percent) for 2017 to 2022, from the
# 6 April 2007 start of the table in 5.4.35R.
law the_compensatory_rates_for_2017_to_2022:
  {rate_checks_2017() == True{} : Bool}

def rate_checks_2023() -> Bool:
  Bool.and(Nat.is_eq(rate_of(2023n), 568n), Bool.and(Nat.is_eq(rate_of(2024n), 611n), Nat.is_eq(rate_of(2025n), 525n)))

# The yearly rate of compensatory interest (hundredths of a percent) for 2023 to 2025, from the
# 6 April 2007 start of the table in 5.4.35R.
law the_compensatory_rates_for_2023_to_2025:
  {rate_checks_2023() == True{} : Bool}

def rate_checks_2026() -> Bool:
  Bool.and(Nat.is_eq(rate_of(2026n), 449n), Bool.and(Nat.is_eq(rate_of(2027n), 440n), Nat.is_eq(rate_of(2028n), 460n)))

# The yearly rate of compensatory interest (hundredths of a percent) for 2026 to 2028, from the
# 6 April 2007 start of the table in 5.4.35R.
law the_compensatory_rates_for_2026_to_2028:
  {rate_checks_2026() == True{} : Bool}

def eight_checks() -> Bool:
  Bool.and(Nat.is_eq(eight_of(2007n), 800n), Bool.and(Nat.is_eq(eight_of(2015n), 800n), Bool.and(Nat.is_eq(eight_of(2023n), 800n), Nat.is_eq(eight_of(2028n), 800n))))

# Under the eight_percent reading the rate is 8% (800 hundredths) in every year.
law the_eight_percent_rate_is_800_every_year:
  {eight_checks() == True{} : Bool}

# A leap year's days are counted over 365 and any other year's over 366 (the common
# denominator of the two year lengths). The days of whole years are the laws on the interest walk below.
def year_unit_checks() -> Bool:
  Bool.and(Nat.is_eq(M.factor(M.leap(2024n)), 365n), Bool.and(Nat.is_eq(M.factor(M.leap(2023n)), 366n),
  True{}))

law whole_calendar_years_are_counted_by_their_own_length:
  {year_unit_checks() == True{} : Bool}

# Option 3's flat multiplier for CONRED 5 is 830.
law the_flat_multiplier_for_conred_5_is_830:
  {opt_is(M.mult(M.Conred5{}, False{}, 2018n), 830n) == True{} : Bool}

# The flat multiplier for CONRED 6 is 790.
law the_flat_multiplier_for_conred_6_is_790:
  {opt_is(M.mult(M.Conred6{}, False{}, 2010n), 790n) == True{} : Bool}

# Table 11 (by_year): 2017 has 758.
law table_11_for_2017:
  {opt_is(M.mult(M.Conred5{}, True{}, 2017n), 758n) == True{} : Bool}

# Table 11: 2018 has 807.
law table_11_for_2018:
  {opt_is(M.mult(M.Conred5{}, True{}, 2018n), 807n) == True{} : Bool}

# Table 11: 2019 has 852.
law table_11_for_2019:
  {opt_is(M.mult(M.Conred5{}, True{}, 2019n), 852n) == True{} : Bool}

# Table 11: 2020 has 889.
law table_11_for_2020:
  {opt_is(M.mult(M.Conred5{}, True{}, 2020n), 889n) == True{} : Bool}

# Table 11 has no row before 2017.
law table_11_has_no_row_before_2017:
  {opt_none(M.mult(M.Conred5{}, True{}, 2016n)) == True{} : Bool}

# Table 11 has no row after 2020.
law table_11_has_no_row_after_2020:
  {opt_none(M.mult(M.Conred5{}, True{}, 2021n)) == True{} : Bool}

# Table 11 has no row for 2024.
law table_11_has_no_row_for_2024:
  {opt_none(M.mult(M.Conred5{}, True{}, 2024n)) == True{} : Bool}

# Under by_year, a CONRED 6 agreement has no table 11 row, so no figure.
law by_year_gives_no_multiplier_for_conred_6:
  {opt_none(M.mult(M.Conred6{}, True{}, 2010n)) == True{} : Bool}

# The adjusted market rate is the multiplier times the APR, and with a discretionary
# commission arrangement is not less than the lowest rate the broker could select
# (in the same thousandths).
law the_adjusted_rate_without_a_discretionary_commission_arrangement:
  for +apr: Nat
  for +m: Nat
  {M.adjusted(M.NoDca{}, apr, m) == Nat.mul(apr, m) : Nat}

law the_adjusted_rate_with_a_discretionary_commission_arrangement:
  for +apr: Nat
  for +m: Nat
  for +r: Nat
  for +l: Nat
  {M.adjusted(M.HasDca{r, l}, apr, m) == Nat.max(Nat.mul(apr, m), Nat.mul(1000n, l)) : Nat}

# Step (b): outside both schemes, not a regulated agreement (CONRED 6 before 6 April 2008 over
# 25 thousand pounds), no commission, or a credit above the limit: not covered. The first that
# applies, in that order, is the reason given; the answer is the same whichever it is.
law outside_both_schemes_is_not_covered:
  for +a: Bool
  for +b: Bool
  for +c: Bool
  {M.nc_of(M.Outside{}, a, b, c) == M.NcOutside{} : M.Nc}

law a_pre_2008_agreement_over_25_thousand_pounds_is_not_regulated_in_conred_6:
  for +b: Bool
  for +c: Bool
  {M.nc_of(M.Conred6{}, True{}, b, c) == M.NcNotRegulated{} : M.Nc}

law no_commission_is_not_covered_in_conred_5:
  for +c: Bool
  {M.nc_of(M.Conred5{}, False{}, True{}, c) == M.NcNoCommission{} : M.Nc}

law no_commission_is_not_covered_in_conred_6:
  for +c: Bool
  {M.nc_of(M.Conred6{}, False{}, True{}, c) == M.NcNoCommission{} : M.Nc}

law a_credit_above_the_limit_is_not_covered_in_conred_5:
  {M.nc_of(M.Conred5{}, False{}, False{}, True{}) == M.NcAboveLimit{} : M.Nc}

law a_credit_above_the_limit_is_not_covered_in_conred_6:
  {M.nc_of(M.Conred6{}, False{}, False{}, True{}) == M.NcAboveLimit{} : M.Nc}

law a_covered_conred_5_agreement_has_none_of_these:
  {M.nc_of(M.Conred5{}, False{}, False{}, False{}) == M.NcNone{} : M.Nc}

law a_covered_conred_6_agreement_has_none_of_these:
  {M.nc_of(M.Conred6{}, False{}, False{}, False{}) == M.NcNone{} : M.Nc}

# Not regulated is a CONRED 6 matter alone, and an adapted vehicle does not lift it (the adapted
# vehicle exception is read only in the credit limit, after this).
law only_a_conred_6_agreement_can_be_not_regulated:
  for +d: M.Date
  for +credit: Nat
  {Bool.or(M.not_regulated(M.Outside{}, d, credit), Bool.or(M.not_regulated(M.Conred5{}, d, credit), False{})) == False{} : Bool}

law conred_6_not_regulated_is_before_6_april_2008_and_over_25_thousand_pounds:
  for +d: M.Date
  for +credit: Nat
  {M.not_regulated(M.Conred6{}, d, credit) == Bool.and(M.earlier(d, M.Date{2008n, 4n, 6n}), Bool.not(Nat.is_le(M.thousands(credit), 25n))) : Bool}

# A credit limit is counted in whole thousands of pounds, the pence counted up to pounds
# and the pounds counted up to thousands.
law credit_is_counted_in_whole_thousands_of_pounds:
  for +p: Nat
  {M.thousands(p) == M.ceil_div(M.pounds_up(p), 1000n) : Nat}


# The same in pence, for every amount: a penny more is not within the limit. (A pounds figure
# counted up is at most N pounds exactly when the pence are at most N times 100; a thousands
# figure counted up is at most k thousands exactly when the pence are at most k times 1000 times 100.)
# The pounds figure counted up is at most n exactly when the pence are at most n times 100, for
# every n (so £150 is 15000 pence and £120 is 12000: a penny more is not within it). The checker
# cannot evaluate a product as large as 15000, so this is proved for every n rather than by
# putting the product in.
law a_pounds_figure_is_at_most_n_when_the_pence_are_at_most_n_times_100:
  for +c: Nat
  for +n: Nat
  {Nat.is_le(M.pounds_up(c), n) == Nat.is_le(c, Nat.mul(n, 100n)) : Bool}

law the_de_minimis_is_150_pounds_in_conred_5:
  for +c: Nat
  {M.de_minimis(M.Conred5{}, c) == Nat.is_le(M.pounds_up(c), 150n) : Bool}

law the_de_minimis_is_150_pounds_outside_both_schemes:
  for +c: Nat
  {M.de_minimis(M.Outside{}, c) == Nat.is_le(M.pounds_up(c), 150n) : Bool}

law the_de_minimis_is_120_pounds_in_conred_6:
  for +c: Nat
  {M.de_minimis(M.Conred6{}, c) == Nat.is_le(M.pounds_up(c), 120n) : Bool}

law a_credit_is_within_k_thousand_pounds_when_its_pence_are_at_most_k_times_1000_times_100:
  for +credit: Nat
  for +k: Nat
  {Nat.is_le(M.thousands(credit), k) == Nat.is_le(credit, Nat.mul(Nat.mul(k, 1000n), 100n)) : Bool}

law the_credit_limit_is_k_thousand_pounds_in_pence:
  for +credit: Nat
  for +k: Nat
  {M.credit_ok(False{}, M.Cap{k}, credit) == Nat.is_le(credit, Nat.mul(Nat.mul(k, 1000n), 100n)) : Bool}

# The interest walk. Each day from the first up to, but not including, the last is counted once, at the rate of
# its calendar year, times 365 or 366 (the length of the year it is not). Stated here on a table of unknown rates
# (r for 2007, t for 2008, u for 2009), so that the counting is shown and not the rates.

# One day inside a year: 10 March to 11 March 2007 is one day (10 March), at the 2007 rate.
law one_day_inside_a_year_is_one_day_at_that_years_rate:
  for +r: Nat
  for +rest: +List<Nat>
  {M.between(r <> rest, M.Date{2007n, 3n, 10n}, M.Date{2007n, 3n, 11n}) == Nat.mul(Nat.mul(r, 1n), 366n) : Nat}

# Across the turn of a non-leap year to a leap year, 31 December 2007 to 1 January 2008: one day (31 December),
# at the 2007 rate, and none at the 2008 rate.
law the_last_day_of_a_year_is_counted_at_that_years_rate_not_the_next:
  for +r: Nat
  for +t: Nat
  for +rest: +List<Nat>
  {M.between(r <> t <> rest, M.Date{2007n, 12n, 31n}, M.Date{2008n, 1n, 1n}) == Nat.add(Nat.mul(Nat.mul(r, 1n), 366n), Nat.mul(Nat.mul(t, 0n), 365n)) : Nat}

# Across the turn of a leap year to a non-leap year, 31 December 2008 to 1 January 2009: one day at the 2008 rate.
law the_last_day_of_a_leap_year_is_counted_at_that_years_rate:
  for +r: Nat
  for +t: Nat
  for +u: Nat
  for +rest: +List<Nat>
  {M.between(r <> t <> u <> rest, M.Date{2008n, 12n, 31n}, M.Date{2009n, 1n, 1n}) == Nat.add(Nat.mul(Nat.mul(t, 1n), 365n), Nat.mul(Nat.mul(u, 0n), 366n)) : Nat}

# A whole leap year, 1 January 2008 to 1 January 2009: 366 days at the 2008 rate, none at the 2009 rate.
law a_whole_leap_year_is_366_days:
  for +r: Nat
  for +t: Nat
  for +u: Nat
  for +rest: +List<Nat>
  {M.between(r <> t <> u <> rest, M.Date{2008n, 1n, 1n}, M.Date{2009n, 1n, 1n}) == Nat.add(Nat.mul(Nat.mul(t, 366n), 365n), Nat.mul(Nat.mul(u, 0n), 366n)) : Nat}

# A whole non-leap year, 1 January 2007 to 1 January 2008: 365 days at the 2007 rate.
law a_whole_non_leap_year_is_365_days:
  for +r: Nat
  for +t: Nat
  for +rest: +List<Nat>
  {M.between(r <> t <> rest, M.Date{2007n, 1n, 1n}, M.Date{2008n, 1n, 1n}) == Nat.add(Nat.mul(Nat.mul(r, 365n), 366n), Nat.mul(Nat.mul(t, 0n), 365n)) : Nat}

# Claims 12 and 16: what is proved of the interest tables
# -------------------------------------------------------

# No days, no interest units: from a date to one no later than it, the days counted at
# every yearly rate are none.
law no_days_from_a_date_to_one_no_later_than_it:
  for +tbl: +List<Nat>
  for +s: M.Date
  for +e: M.Date
  for +h: {M.earlier(s, e) == False{} : Bool}
  {M.between(tbl, s, e) == 0n : Nat}

# With no payment missed there is nothing over-paid at any rate.
law no_payments_no_interest_units:
  for +tbl: +List<Nat>
  for +first: M.Date
  for +r: M.Date
  {M.over_payments(0n, tbl, first, r) == 0n : Nat}

# 16. The eight_percent table is no less than the table in every year of it.
def eight_dominates(+y: Nat) -> Bool:
  Nat.is_le(rate_of(y), eight_of(y))

def eight_dominates_2007() -> Bool:
  Bool.and(eight_dominates(2007n), Bool.and(eight_dominates(2008n), Bool.and(eight_dominates(2009n), eight_dominates(2010n))))

law the_eight_percent_table_is_never_below_the_table_in_2007_to_2010:
  {eight_dominates_2007() == True{} : Bool}

def eight_dominates_2011() -> Bool:
  Bool.and(eight_dominates(2011n), Bool.and(eight_dominates(2012n), Bool.and(eight_dominates(2013n), Bool.and(eight_dominates(2014n), Bool.and(eight_dominates(2015n), eight_dominates(2016n))))))

law the_eight_percent_table_is_never_below_the_table_in_2011_to_2016:
  {eight_dominates_2011() == True{} : Bool}

def eight_dominates_2017() -> Bool:
  Bool.and(eight_dominates(2017n), Bool.and(eight_dominates(2018n), Bool.and(eight_dominates(2019n), Bool.and(eight_dominates(2020n), Bool.and(eight_dominates(2021n), eight_dominates(2022n))))))

law the_eight_percent_table_is_never_below_the_table_in_2017_to_2022:
  {eight_dominates_2017() == True{} : Bool}

def eight_dominates_2023() -> Bool:
  Bool.and(eight_dominates(2023n), Bool.and(eight_dominates(2024n), Bool.and(eight_dominates(2025n), Bool.and(eight_dominates(2026n), Bool.and(eight_dominates(2027n), eight_dominates(2028n))))))

law the_eight_percent_table_is_never_below_the_table_in_2023_to_2028:
  {eight_dominates_2023() == True{} : Bool}



# Claim 12: interest
# ------------------

# Interest on p for g units of rate-and-days is 2pg/2K, half a unit rounding up: the whole
# computation of the model, however many halving steps it takes, is exactly this quotient.
# (Any number of halving steps, and any K from 1 up: the model's are in cfg().)
law interest_is_the_rounded_half_up_quotient:
  for +p: Nat
  for +g: Nat
  for +st: Nat
  for +kp: Nat
  {M.interest_div(st, 1n+kp, p, g) == Nat.div(Nat.add(Nat.mul(p, Nat.mul(2n, g)), 1n+kp), Nat.add(1n+kp, 1n+kp)) : Nat}

# No loan, no interest.
law interest_on_nothing_is_nothing:
  for +g: Nat
  for +st: Nat
  for +kp: Nat
  {M.interest_div(st, 1n+kp, 0n, g) == 0n : Nat}

# No days at the rate, no interest.
law interest_for_no_days_is_nothing:
  for +p: Nat
  for +st: Nat
  for +kp: Nat
  {M.interest_div(st, 1n+kp, p, 0n) == 0n : Nat}

# A larger loan, or more days at the rate, never gives less interest.
law interest_is_never_less_for_a_larger_loan_or_more_days:
  for +p1: Nat
  for +p2: Nat
  for +g1: Nat
  for +g2: Nat
  for +st: Nat
  for +kp: Nat
  for +hp: {Nat.is_le(p1, p2) == True{} : Bool}
  for +hg: {Nat.is_le(g1, g2) == True{} : Bool}
  {Nat.is_le(M.interest_div(st, 1n+kp, p1, g1), M.interest_div(st, 1n+kp, p2, g2)) == True{} : Bool}

# The same of the model's interest, for any set-up of it.
law the_models_interest_is_never_less_for_a_larger_loan_or_more_days:
  for +cf: M.Cfg
  for +p1: Nat
  for +p2: Nat
  for +g1: Nat
  for +g2: Nat
  for +hp: {Nat.is_le(p1, p2) == True{} : Bool}
  for +hg: {Nat.is_le(g1, g2) == True{} : Bool}
  {Nat.is_le(M.interest(cf, p1, g1), M.interest(cf, p2, g2)) == True{} : Bool}


# Claims 16 and 18: comparing two rate tables
# -------------------------------------------

# Every rate of the second table is zero (the table has run out).
def all_zero(l: +List<Nat>) -> Bool:
  match l:
    case Nil{}:
      True{}
    case y <> ys:
      Bool.and(Nat.is_le(y, 0n), all_zero(ys))

# The first table is no lower than the second in every year.
def tbl_ge(a: +List<Nat>, b: +List<Nat>) -> Bool:
  match a:
    case Nil{}:
      all_zero(b)
    case x <> xs:
      match b:
        case Nil{}:
          True{}
        case y <> ys:
          Bool.and(Nat.is_le(y, x), tbl_ge(xs, ys))

# The 8% table is no lower than the table in any of its years.
law the_eight_percent_table_is_no_lower_than_the_table:
  {tbl_ge(M.rates_eight(), M.rates()) == True{} : Bool}


# What it means for one set of hybrid figures to be no more than another
# ----------------------------------------------------------------------

# The optional cap 3: both missing, or both given and the first no more.
def opt_le(a: M.Opt, b: M.Opt) -> Bool:
  match a:
    case M.Nope{}:
      match b:
        case M.Nope{}:
          True{}
        case M.Has{y}:
          False{}
    case M.Has{x}:
      match b:
        case M.Nope{}:
          False{}
        case M.Has{y}:
          Nat.is_le(x, y)

# The hybrid outcomes are of the same kind, and where figures, the first no more.
def hy_le(a: M.Hy, b: M.Hy) -> Bool:
  match a:
    case M.HyNone{}:
      match b:
        case M.HyNone{}:
          True{}
        case M.HyMin{}:
          False{}
        case M.HyNo11{}:
          False{}
        case M.HyFig{a2, b2, d2, h2, k1b, k2b, k3b, f2}:
          False{}
    case M.HyMin{}:
      match b:
        case M.HyNone{}:
          False{}
        case M.HyMin{}:
          True{}
        case M.HyNo11{}:
          False{}
        case M.HyFig{a2, b2, d2, h2, k1b, k2b, k3b, f2}:
          False{}
    case M.HyNo11{}:
      match b:
        case M.HyNone{}:
          False{}
        case M.HyMin{}:
          False{}
        case M.HyNo11{}:
          True{}
        case M.HyFig{a2, b2, d2, h2, k1b, k2b, k3b, f2}:
          False{}
    case M.HyFig{a1, b1, d1, h1, k1a, k2a, k3a, f1}:
      match b:
        case M.HyNone{}:
          False{}
        case M.HyMin{}:
          False{}
        case M.HyNo11{}:
          False{}
        case M.HyFig{a2, b2, d2, h2, k1b, k2b, k3b, f2}:
          Nat.is_le(f1, f2)

# Claim 16: with more interest everywhere, the hybrid figure is never less

law the_hybrid_figure_never_falls_when_the_interest_figures_rise:
  for +a: Nat
  for +b: Nat
  for +d1: Nat
  for +d2: Nat
  for +k1: Nat
  for +k2: Nat
  for +c1: Nat
  for +c2: Nat
  for +o1: M.Opt
  for +o2: M.Opt
  for +hd: {Nat.is_le(d1, d2) == True{} : Bool}
  for +hk: {Nat.is_le(k1, k2) == True{} : Bool}
  for +hc: {Nat.is_le(c1, c2) == True{} : Bool}
  for +ho: {opt_le(o1, o2) == True{} : Bool}
  {hy_le(M.figures_from(a, b, d1, k1, c1, o1), M.figures_from(a, b, d2, k2, c2, o2)) == True{} : Bool}


# The shortfall on n payments each short by the same sum is never less if the interest runs for more days.
law the_shortfall_never_falls_with_more_days_of_interest:
  for +cf: M.Cfg
  for +n: Nat
  for +diff: Nat
  for +g1: Nat
  for +g2: Nat
  for +hg: {Nat.is_le(g1, g2) == True{} : Bool}
  {Nat.is_le(M.shortfall(cf, n, diff, g1), M.shortfall(cf, n, diff, g2)) == True{} : Bool}

# The same of the commission repayment, C.
law the_commission_repayment_never_falls_with_more_days_of_interest:
  for +cf: M.Cfg
  for +comm: Nat
  for +g1: Nat
  for +g2: Nat
  for +hg: {Nat.is_le(g1, g2) == True{} : Bool}
  {Nat.is_le(M.crr_amount(cf, comm, g1), M.crr_amount(cf, comm, g2)) == True{} : Bool}

# The same of cap 3, where there is one.
law cap_3_never_falls_with_more_days_of_interest:
  for +cf: M.Cfg
  for +paid: M.Opt
  for +tac: Nat
  for +g1: Nat
  for +g2: Nat
  for +hg: {Nat.is_le(g1, g2) == True{} : Bool}
  {opt_le(M.cap3_of(cf, paid, tac, g1), M.cap3_of(cf, paid, tac, g2)) == True{} : Bool}

# The figures step of the hybrid (the outcome, given the three payments): a larger C, more days
# of interest on the payments over-paid, and a larger cap 3 never give a smaller hybrid figure.
law the_hybrid_figures_never_fall_when_c_cap_3_and_the_days_of_interest_rise:
  for +cf: M.Cfg
  for +a: Nat
  for +b: Nat
  for +e: Nat
  for +n: Nat
  for +c1: Nat
  for +c2: Nat
  for +g1: Nat
  for +g2: Nat
  for +o1: M.Opt
  for +o2: M.Opt
  for +hc: {Nat.is_le(c1, c2) == True{} : Bool}
  for +hg: {Nat.is_le(g1, g2) == True{} : Bool}
  for +ho: {opt_le(o1, o2) == True{} : Bool}
  {hy_le(M.figures(cf, a, b, e, n, c1, g1, o1), M.figures(cf, a, b, e, n, c2, g2, o2)) == True{} : Bool}



# Claim 16: the 8% table never gives less
# ---------------------------------------

# The days of interest from one date to another are never fewer at 8% than at the table:
# the interest-units of a payment from its date to the redress date.
law the_eight_percent_table_gives_no_fewer_units_between_two_dates:
  for +s: M.Date
  for +e: M.Date
  {Nat.is_le(M.between(M.rates(), s, e), M.between(M.rates_eight(), s, e)) == True{} : Bool}

# ... nor over all the payments over-paid.
law the_eight_percent_table_gives_no_fewer_units_over_all_the_payments:
  for +n: Nat
  for +first: M.Date
  for +r: M.Date
  {Nat.is_le(M.over_payments(n, M.rates(), first, r), M.over_payments(n, M.rates_eight(), first, r)) == True{} : Bool}


# The whole hybrid step, payments included: a larger C, more days of interest on the payments
# over-paid, and a larger cap 3 never give a smaller hybrid figure, nor change its kind.
law the_hybrid_step_never_falls_when_the_interest_inputs_rise:
  for +cf: M.Cfg
  for +minimal: Bool
  for +mo: M.Opt
  for +scope: M.Scheme
  for +year: Nat
  for +dca: M.Dca
  for +apr: Nat
  for +p: Nat
  for +n: Nat
  for +c1: Nat
  for +c2: Nat
  for +g1: Nat
  for +g2: Nat
  for +o1: M.Opt
  for +o2: M.Opt
  for +hc: {Nat.is_le(c1, c2) == True{} : Bool}
  for +hg: {Nat.is_le(g1, g2) == True{} : Bool}
  for +ho: {opt_le(o1, o2) == True{} : Bool}
  {hy_le(M.hybrid(cf, minimal, mo, scope, year, dca, apr, p, n, c1, g1, o1), M.hybrid(cf, minimal, mo, scope, year, dca, apr, p, n, c2, g2, o2)) == True{} : Bool}

# Claim 16, on the whole answer: the same agreement and readings, the 8% table in place of the
# table, never gives a smaller redress (where both give a figure).
law the_eight_percent_answer_is_never_less_than_the_table_answer:
  for +cf: M.Cfg
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  {at_least_and_pay(M.res_of(M.assess_cf(cf, M.Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, by_year, True{}})), M.res_of(M.assess_cf(cf, M.Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, by_year, False{}}))) == True{} : Bool}

# The "loss" of an Info.
def info_loss(i: M.Info) -> Bool:
  match i:
    case M.Info{high, very, rel, und, unfair, loss}:
      loss


# The whole answer, in stages
# ---------------------------

# Claims 13 to 17, on the whole answer. `assess_with` is `assess` once the agreement's scheme has
# been found from its date (and the rule's own set-up of interest and payments, `cfg`, is any
# set-up `cf`): the claims below hold for every scheme and every set-up. This law pins that wiring.
law assess_is_assess_with_the_scheme_of_the_agreement:
  for +cf: M.Cfg
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  {M.assess_cf(cf, M.Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, by_year, eight}) == M.assess_with(cf, M.scheme(agree), agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight) : M.Ans}

# 13. Scheme 1 quashed: the answer for a CONRED 6 agreement is no figure, the reason scheme 1 ...
law quashing_scheme_1_gives_no_figure_for_a_conred_6_agreement:
  for +cf: M.Cfg
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  {M.res_of(M.assess_with(cf, M.Conred6{}, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, True{}, liabq, redq, high55, every, by_year, eight)) == M.NoFig{M.Scheme1{}} : M.Res}

# ... and the same answer as with scheme 1 in force for any other agreement.
law quashing_scheme_1_changes_nothing_for_other_agreements:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +h: {Nat.is_eq(M.scheme_tag(scope), 6n) == False{} : Bool}
  {M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, True{}, liabq, redq, high55, every, by_year, eight) == M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, False{}, liabq, redq, high55, every, by_year, eight) : M.Ans}

# 14. Liability rules quashed: no figure for every agreement that passes (a) to (c).
law quashing_the_liability_rules_gives_no_figure:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +h0: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}
  for +hn: {M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))) == M.NcNone{} : M.Nc}
  {M.res_of(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, False{}, True{}, redq, high55, every, by_year, eight)) == M.NoFig{M.Liability{}} : M.Res}

# Redress rules quashed: no figure exactly where the rules as made find an unfair relationship causing loss ...
law quashing_the_redress_rules_gives_no_figure_where_there_is_loss:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +h0: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}
  for +hn: {M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))) == M.NcNone{} : M.Nc}
  for +hl: {info_loss(M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut)) == True{} : Bool}
  {M.res_of(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, False{}, False{}, True{}, high55, every, by_year, eight)) == M.NoFig{M.RedressRules{}} : M.Res}

# ... and otherwise the same answer.
law quashing_the_redress_rules_changes_nothing_without_loss:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +high55: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  for +hl: {info_loss(M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut)) == False{} : Bool}
  {M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, True{}, high55, every, by_year, eight) == M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, False{}, high55, every, by_year, eight) : M.Ans}

# Claim 15: every_case never gives less than as_made, on the whole answer (where both give a figure).
law every_case_never_gives_less_than_as_made_on_the_whole_answer:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +by_year: Bool
  for +eight: Bool
  {at_least_and_pay(M.res_of(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, True{}, by_year, eight)), M.res_of(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, False{}, by_year, eight))) == True{} : Bool}

# Claim 17: the 55_and_26 answer is never more than the 39_and_10 answer, on the whole answer.
law the_55_and_26_answer_is_never_more_than_the_39_and_10_answer_on_the_whole_answer:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +every: Bool
  for +by_year: Bool
  for +eight: Bool
  {at_least(M.res_of(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, False{}, every, by_year, eight)), M.res_of(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, True{}, every, by_year, eight))) == True{} : Bool}

# Powers for the payment
# ----------------------

# 2^k - 1: the most the payment's bit search can reach in k bits.
def wk(+k: Nat) -> Nat:
  match k:
    case 0n:
      0n
    case 1n+j:
      1n+Nat.add(wk(j), wk(j))


# q^n.
def qpow(+q: Nat, +n: Nat) -> Nat:
  match n:
    case 0n:
      1n
    case 1n+j:
      Nat.mul(qpow(q, j), q)


# The sum the payment divides by: 0, then (previous sum x d) + q^j for each further payment j.
def tn(+q: Nat, +d: Nat, +n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+j:
      Nat.add(Nat.mul(tn(q, d, j), d), qpow(q, j))


# The annuity the payment rounds to: p q^n / (the sum of q^i d^(n-1-i) for i below n, times d),
# rounded half up (the same as (2 p q^n + D) div 2D, where D is that divisor). Here q = d + x is
# 1 + the rate each period (x/d), so with r = x/d it is the textbook P r (1+r)^n / ((1+r)^n - 1)
# for the payment on P over n periods at the rate r, after the rounding.
def annuity(+p: Nat, +q: Nat, +d: Nat, +n: Nat) -> Nat:
  Nat.div(Nat.add(Nat.mul(qpow(q, n), Nat.mul(2n, p)), Nat.mul(tn(q, d, n), d)), Nat.mul(Nat.mul(tn(q, d, n), d), 2n))

# Claim 11a: the payment is the rounded annuity (held to 2^bits - 1), for any digit base from 2,
# any period count from 1, any bit count, and any rate from nothing up.
law the_payment_is_the_rounded_annuity:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +bits: Nat
  for +p: Nat
  for +x: Nat
  for +nn: Nat
  {M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x, 1n+nn) == Nat.min(wk(bits), annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn)) : Nat}

# Claim 11b: a higher rate never gives a smaller payment.
law the_payment_never_falls_when_the_rate_rises:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +bits: Nat
  for +p: Nat
  for +x1: Nat
  for +x2: Nat
  for +nn: Nat
  for +hx: {Nat.is_le(x1, x2) == True{} : Bool}
  {Nat.is_le(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x1, 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x2, 1n+nn)) == True{} : Bool}

# Digit lists: their value, and the comparison
# -----------------------------------------

def val(l: +List<Nat>, +b: Nat) -> Nat:
  match l:
    case Nil{}:
      0n
    case x <> xs:
      Nat.add(x, Nat.mul(b, val(xs, b)))


def small(l: +List<Nat>, +k: Nat) -> Bool:
  match l:
    case Nil{}:
      True{}
    case x <> xs:
      Bool.and(Nat.is_le(x, k), small(xs, k))


def pwp(+w: M.Pw) -> +List<Nat>:
  match w:
    case M.Pw{power, sum}:
      power


def pws(+w: M.Pw) -> +List<Nat>:
  match w:
    case M.Pw{power, sum}:
      sum


law the_digits_of_the_power_add_up_to_q_to_the_n:
  for +n: Nat
  for +q: Nat
  for +d: Nat
  for +bp: Nat
  {val(pwp(M.powers(n, q, d, 1n+(1n+bp))), 1n+(1n+bp)) == qpow(q, n) : Nat}

law the_digits_of_the_sum_add_up_to_the_annuity_divisor:
  for +n: Nat
  for +q: Nat
  for +d: Nat
  for +bp: Nat
  {val(pws(M.powers(n, q, d, 1n+(1n+bp))), 1n+(1n+bp)) == tn(q, d, n) : Nat}

law comparing_digit_lists_is_comparing_the_numbers:
  for +a: +List<Nat>
  for +b: +List<Nat>
  for +bp: Nat
  for +ha: {small(a, 1n+bp) == True{} : Bool}
  for +hb: {small(b, 1n+bp) == True{} : Bool}
  {M.cmp(a, b) == Nat.cmp(val(a, 1n+(1n+bp)), val(b, 1n+(1n+bp))) : Cmp}

# Claim 18, the pieces: a lower multiplier gives a lower adjusted rate, so a lower payment B, a
# larger shortfall D and so a hybrid figure that is never less. The caps (and C) do not read the
# multiplier. This is stated over any set-up with a digit base of at least 2, a rate divisor of at least 1
# (as claim 11a) and at least one payment.

law the_shortfall_never_falls_when_the_difference_rises:
  for +cf: M.Cfg
  for +n: Nat
  for +diff1: Nat
  for +diff2: Nat
  for +g: Nat
  for +hd: {Nat.is_le(diff1, diff2) == True{} : Bool}
  {Nat.is_le(M.shortfall(cf, n, diff1, g), M.shortfall(cf, n, diff2, g)) == True{} : Bool}

law the_hybrid_step_never_falls_when_the_multiplier_falls:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +bits: Nat
  for +minimal: Bool
  for +mo1: M.Opt
  for +mo2: M.Opt
  for +scope: M.Scheme
  for +year: Nat
  for +dca: M.Dca
  for +apr: Nat
  for +p: Nat
  for +nn: Nat
  for +c: Nat
  for +g: Nat
  for +o: M.Opt
  for +ho: {opt_le(mo1, mo2) == True{} : Bool}
  {hy_le(M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, minimal, mo2, scope, year, dca, apr, p, 1n+nn, c, g, o), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, minimal, mo1, scope, year, dca, apr, p, 1n+nn, c, g, o)) == True{} : Bool}

# Claim 18, on the whole answer, CONRED 5, whole set-ups with a digit base of at least 2, a rate divisor
# of at least 1 and at least one payment: in 2017 and 2018 the by-year multiplier is below the flat 830,
# so the redress by year is never less than the flat one (where both give a figure); in 2019 and 2020
# it is above, so never more. Everything before the hybrid step ignores the multiplier.

law the_by_year_answer_for_2017_is_never_less_than_the_flat_answer:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +bits: Nat
  for +mo: Nat
  for +da: Nat
  for +first: M.Date
  for +nn: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +eight: Bool
  {at_least(M.res_of(M.assess_cf(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.Facts{M.Date{2017n, mo, da}, first, 1n+nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, True{}, eight})), M.res_of(M.assess_cf(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.Facts{M.Date{2017n, mo, da}, first, 1n+nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, False{}, eight}))) == True{} : Bool}

law the_by_year_answer_for_2018_is_never_less_than_the_flat_answer:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +bits: Nat
  for +mo: Nat
  for +da: Nat
  for +first: M.Date
  for +nn: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +eight: Bool
  {at_least(M.res_of(M.assess_cf(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.Facts{M.Date{2018n, mo, da}, first, 1n+nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, True{}, eight})), M.res_of(M.assess_cf(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.Facts{M.Date{2018n, mo, da}, first, 1n+nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, False{}, eight}))) == True{} : Bool}

law the_by_year_answer_for_2019_is_never_more_than_the_flat_answer:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +bits: Nat
  for +mo: Nat
  for +da: Nat
  for +first: M.Date
  for +nn: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +eight: Bool
  {at_least(M.res_of(M.assess_cf(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.Facts{M.Date{2019n, mo, da}, first, 1n+nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, False{}, eight})), M.res_of(M.assess_cf(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.Facts{M.Date{2019n, mo, da}, first, 1n+nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, True{}, eight}))) == True{} : Bool}

law the_by_year_answer_for_2020_is_never_more_than_the_flat_answer:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +bits: Nat
  for +mo: Nat
  for +da: Nat
  for +first: M.Date
  for +nn: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +tied: Bool
  for +exc: Bool
  for +adapted: Bool
  for +d_dca: Bool
  for +d_high: Bool
  for +d_tied: Bool
  for +unfair_rebut: Bool
  for +rebut: Bool
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +high55: Bool
  for +every: Bool
  for +eight: Bool
  {at_least(M.res_of(M.assess_cf(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.Facts{M.Date{2020n, mo, da}, first, 1n+nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, False{}, eight})), M.res_of(M.assess_cf(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.Facts{M.Date{2020n, mo, da}, first, 1n+nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, True{}, eight}))) == True{} : Bool}


# What the rule's set-up (cfg()) is made of, one field at a time: 48 steps of the interest search, 34 bits
# for the payment and the digit base 64 x 64. (The rate divisor, 12 x 1000 x 10000, and the interest
# search's range are too large for the checker to compare, so they are read from the definitions, not proved.)
def cfg_steps(c: M.Cfg) -> Nat:
  match c:
    case M.Cfg{steps, kp, d, b, bits}:
      steps

def cfg_bits(c: M.Cfg) -> Nat:
  match c:
    case M.Cfg{steps, kp, d, b, bits}:
      bits

def cfg_b(c: M.Cfg) -> Nat:
  match c:
    case M.Cfg{steps, kp, d, b, bits}:
      b

law the_rules_setup_has_48_steps:
  {cfg_steps(M.cfg()) == 48n : Nat}

law the_rules_setup_has_34_bits:
  {cfg_bits(M.cfg()) == 34n : Nat}

law the_rules_setup_has_the_digit_base:
  {cfg_b(M.cfg()) == M.base() : Nat}

law the_rules_digit_base_is_64_times_64:
  {M.base() == Nat.mul(64n, 64n) : Nat}

# So the rule's rate divisor (12 x 1000 x 10000, which cfg() takes as dd()) and digit base (base()) are of the forms 1 + dp
# and 1 + (1 + bp) that claims 11a, 11b and 18 are stated for.
law the_rules_rate_divisor_is_one_more_than_its_predecessor:
  {M.dd() == 1n+Nat.sub(M.dd(), 1n) : Nat}

law the_rules_digit_base_is_two_more_than_its_second_predecessor:
  {M.base() == 1n+(1n+Nat.sub(M.base(), 2n)) : Nat}

# The 34-bit cap never binds in the runner's range. A loan of less than 2^31 pence, and a rate
# each period of at most the rate divisor (the runner's largest, 10 million, is below the rule's 120
# million; not a law, because the checker cannot compare numbers that large), over any number of payments from one: the annuity is below 2^34 (in
# fact no more than twice the loan), so the payment of the rule's 34 bits is the annuity itself.
law the_annuity_is_below_the_34_bit_cap_when_the_rate_is_at_most_the_rate_divisor:
  for +p: Nat
  for +x: Nat
  for +dp: Nat
  for +nn: Nat
  for +hp: {Nat.is_lt(p, M.pow2(31n)) == True{} : Bool}
  for +hx: {Nat.is_le(x, 1n+dp) == True{} : Bool}
  {Nat.is_lt(annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn), M.pow2(34n)) == True{} : Bool}

# The same for a cap of 3 + k bits and a loan below 2^k.
law the_payment_is_the_annuity_when_the_loan_is_below_two_to_the_k:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +p: Nat
  for +x: Nat
  for +nn: Nat
  for +k: Nat
  for +hp: {Nat.is_lt(p, M.pow2(k)) == True{} : Bool}
  for +hx: {Nat.is_le(x, 1n+dp) == True{} : Bool}
  {M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), 1n+(1n+(1n+k))}, p, x, 1n+nn) == annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn) : Nat}

law the_payment_is_the_annuity_itself_when_the_rate_is_at_most_the_rate_divisor:
  for +steps: Nat
  for +kp: Nat
  for +dp: Nat
  for +bp: Nat
  for +p: Nat
  for +x: Nat
  for +nn: Nat
  for +hp: {Nat.is_lt(p, M.pow2(31n)) == True{} : Bool}
  for +hx: {Nat.is_le(x, 1n+dp) == True{} : Bool}
  {M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), 34n}, p, x, 1n+nn) == annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn) : Nat}

# The payment, checked on worked cases of a small set-up
# ------------------------------------------------------
# The rule's payment works on numbers too large for the checker to run on the page (it builds the
# annuity from digits in base 4096 and finds the answer bit by bit, 34 bits). These checks run the
# very same code with a small set-up: a rate of x tenths each period, digits in base 16, 5 bits.
# The payment on p over n payments, with x/10 as the rate each period, is
# p (1 + x/10)^n / (sum of (1 + x/10)^i for i below n), rounded half up and held to 31 at most
# (with no payments, 31). They are checked cases; the general claims, for every number, are 11a and 11b above.

law the_payment_in_a_small_setup_no_interest:
  {M.payment(M.Cfg{0n, 0n, 10n, 16n, 5n}, 50n, 0n, 3n) == 17n : Nat}

law the_payment_in_a_small_setup_one_in_ten:
  {M.payment(M.Cfg{0n, 0n, 10n, 16n, 5n}, 55n, 1n, 3n) == 22n : Nat}

law the_payment_in_a_small_setup_three_payments:
  {M.payment(M.Cfg{0n, 0n, 10n, 16n, 5n}, 40n, 2n, 3n) == 19n : Nat}

law the_payment_in_a_small_setup_top_bit_needed:
  {M.payment(M.Cfg{0n, 0n, 10n, 16n, 5n}, 25n, 2n, 2n) == 16n : Nat}

law the_payment_in_a_small_setup_saturating:
  {M.payment(M.Cfg{0n, 0n, 10n, 16n, 5n}, 20n, 0n, 0n) == 31n : Nat}

# Claim 18 (the part that is proved): the multiplier by year against the flat 830, CONRED 5
# --------------------------------------------------------------------------------------
# A lower multiplier is a lower adjusted rate; the step from there to the redress (a lower
# adjusted rate gives a larger payment shortfall) uses that the payment never falls when the
# rate rises (claim 11b), and is proved further down on the whole answer.

law the_multiplier_by_year_for_2017_is_no_higher_than_the_flat_830:
  {opt_le(M.mult(M.Conred5{}, True{}, 2017n), M.mult(M.Conred5{}, False{}, 2017n)) == True{} : Bool}

law the_multiplier_by_year_for_2018_is_no_higher_than_the_flat_830:
  {opt_le(M.mult(M.Conred5{}, True{}, 2018n), M.mult(M.Conred5{}, False{}, 2018n)) == True{} : Bool}

law the_multiplier_by_year_for_2019_is_no_lower_than_the_flat_830:
  {opt_le(M.mult(M.Conred5{}, False{}, 2019n), M.mult(M.Conred5{}, True{}, 2019n)) == True{} : Bool}

law the_multiplier_by_year_for_2020_is_no_lower_than_the_flat_830:
  {opt_le(M.mult(M.Conred5{}, False{}, 2020n), M.mult(M.Conred5{}, True{}, 2020n)) == True{} : Bool}


# Payment schedules: D and cap 2 line by line, 5.4.12R to 5.4.14R
# ===============================================================
# A line sets one payment against the same payment at a lower rate (a "gap"). What the rules
# add up is written out here, apart from the model.

# What a carry stands for, in parts of dv.
def value(c: M.Carry, dv: Nat) -> Nat:
  match c:
    case M.Carry{whole, left}:
      Nat.add(Nat.mul(whole, dv), left)

def left_of(c: M.Carry) -> Nat:
  match c:
    case M.Carry{whole, left}:
      left

def up_of(t: M.Tally) -> Nat:
  match t:
    case M.Tally{up, down, int_up, int_down}:
      up

def down_of(t: M.Tally) -> Nat:
  match t:
    case M.Tally{up, down, int_up, int_down}:
      down

def int_up_of(t: M.Tally) -> M.Carry:
  match t:
    case M.Tally{up, down, int_up, int_down}:
      int_up

def int_down_of(t: M.Tally) -> M.Carry:
  match t:
    case M.Tally{up, down, int_up, int_down}:
      int_down

# The differentials above nothing, added up: what was paid over the lower figure ...
def above(gaps: +List<M.Gap>) -> Nat:
  match gaps:
    case Nil{}:
      0n
    case gap <> rest:
      match gap:
        case M.Gap{date, paid, other}:
          Nat.add(Nat.sub(paid, other), above(rest))

# ... and those below it, which count as nothing where the reading says so.
def below_one(nil: Bool, paid: Nat, other: Nat) -> Nat:
  match nil:
    case True{}:
      0n
    case False{}:
      Nat.sub(other, paid)

def below(+nil: Bool, gaps: +List<M.Gap>) -> Nat:
  match gaps:
    case Nil{}:
      0n
    case gap <> rest:
      match gap:
        case M.Gap{date, paid, other}:
          Nat.add(below_one(nil, paid, other), below(nil, rest))

# Each differential x 2 x its days of interest, each day at its year's rate (the units of
# interest_is_the_rounded_half_up_quotient), added up and nowhere rounded.
def days_above(+tbl: +List<Nat>, +redr: M.Date, gaps: +List<M.Gap>) -> Nat:
  match gaps:
    case Nil{}:
      0n
    case gap <> rest:
      match gap:
        case M.Gap{date, paid, other}:
          Nat.add(Nat.mul(Nat.sub(paid, other), Nat.mul(2n, M.between(tbl, date, redr))), days_above(tbl, redr, rest))

def days_below(+nil: Bool, +tbl: +List<Nat>, +redr: M.Date, gaps: +List<M.Gap>) -> Nat:
  match gaps:
    case Nil{}:
      0n
    case gap <> rest:
      match gap:
        case M.Gap{date, paid, other}:
          Nat.add(Nat.mul(below_one(nil, paid, other), Nat.mul(2n, M.between(tbl, date, redr))), days_below(nil, tbl, redr, rest))

# One walk of the binary digits gives the quotient and the remainder the rule's two long
# divisions give.
law one_walk_gives_the_same_quotient_and_remainder:
  for +steps: Nat
  for +base: Nat
  for +sent: Nat
  for +dv: Nat
  {M.both(steps, base, sent, dv) == M.Qr{M.times_over(steps, base, sent, dv), M.left_over(steps, base, sent, dv)} : M.Qr}

# Adding a line's interest to a carry adds it exactly ...
law gathering_interest_adds_it_exactly:
  for +steps: Nat
  for +dp: Nat
  for +c: M.Carry
  for +p: Nat
  for +g: Nat
  {value(M.gather(steps, 1n+dp, c, p, g), 1n+dp) == Nat.add(Nat.mul(p, Nat.mul(2n, g)), value(c, 1n+dp)) : Nat}

# ... and what is left over stays below the divisor, so nothing is ever rounded away.
law what_is_left_over_stays_below_the_divisor:
  for +steps: Nat
  for +dp: Nat
  for +c: M.Carry
  for +p: Nat
  for +g: Nat
  {Nat.is_le(left_of(M.gather(steps, 1n+dp, c, p, g)), dp) == True{} : Bool}

# Over any lines, the differentials are added up above and below nothing ...
law the_differentials_are_added_up:
  for +steps: Nat
  for +dv: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  {M.Tally{up_of(M.tally_of(steps, dv, tbl, redr, nil, gaps, M.nothing())), down_of(M.tally_of(steps, dv, tbl, redr, nil, gaps, M.nothing())), M.Carry{0n, 0n}, M.Carry{0n, 0n}} == M.Tally{above(gaps), below(nil, gaps), M.Carry{0n, 0n}, M.Carry{0n, 0n}} : M.Tally}

# ... and the interest on them is the exact sum, in parts of dv.
law the_interest_over_any_lines_is_the_exact_sum:
  for +steps: Nat
  for +dp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  {M.Tally{value(int_up_of(M.tally_of(steps, 1n+dp, tbl, redr, nil, gaps, M.nothing())), 1n+dp), value(int_down_of(M.tally_of(steps, 1n+dp, tbl, redr, nil, gaps, M.nothing())), 1n+dp), M.Carry{0n, 0n}, M.Carry{0n, 0n}} == M.Tally{days_above(tbl, redr, gaps), days_below(nil, tbl, redr, gaps), M.Carry{0n, 0n}, M.Carry{0n, 0n}} : M.Tally}

# D, and cap 2, over any lines: the differentials and their interest, never below nothing,
# worked exactly and rounded half up once. k = 1 + kp is half the divisor.
law the_shortfall_is_the_exact_figure_rounded_half_up_once:
  for +steps: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  {M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, gaps, M.nothing())) == Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(above(gaps), Nat.add(1n+kp, 1n+kp)), days_above(tbl, redr, gaps)), 1n+kp), Nat.add(Nat.mul(below(nil, gaps), Nat.add(1n+kp, 1n+kp)), days_below(nil, tbl, redr, gaps))), Nat.add(1n+kp, 1n+kp)) : Nat}

# A line as it was, and with more paid or less due at the lower rate.
type Shift is Data:
  Shift{date: M.Date, paid: Nat, other: Nat, more: Nat, less: Nat}

def as_it_was(lines: +List<Shift>) -> +List<M.Gap>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Shift{date, paid, other, more, less}:
          M.Gap{date, paid, other} <> as_it_was(rest)

def with_more(lines: +List<Shift>) -> +List<M.Gap>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Shift{date, paid, other, more, less}:
          M.Gap{date, Nat.add(paid, more), Nat.sub(other, less)} <> with_more(rest)

# Paying more on any lines, or less being due at the lower rate, never lowers D or cap 2.
law paying_more_or_a_lower_rate_never_lowers_the_shortfall:
  for +steps: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +lines: +List<Shift>
  {Nat.is_le(M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, as_it_was(lines), M.nothing())), M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, with_more(lines), M.nothing()))) == True{} : Bool}

# The order two lines are taken in makes no difference, whatever has been added up before.
law the_order_of_the_lines_makes_no_difference:
  for +steps: Nat
  for +dp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +first: M.Gap
  for +second: M.Gap
  for +rest: +List<M.Gap>
  for +so_far: M.Tally
  {M.tally_of(steps, 1n+dp, tbl, redr, nil, first <> second <> rest, so_far) == M.tally_of(steps, 1n+dp, tbl, redr, nil, second <> first <> rest, so_far) : M.Tally}

# Lines where the lower figure is the payment itself.
def unchanged(lines: +List<Shift>) -> +List<M.Gap>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Shift{date, +paid, other, more, less}:
          M.Gap{date, paid, paid} <> unchanged(rest)

# Where the lower rate changes no payment there is no shortfall.
law no_change_in_any_payment_is_no_shortfall:
  for +steps: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +lines: +List<Shift>
  {M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, unchanged(lines), M.nothing())) == 0n : Nat}

def total_paid(gaps: +List<M.Gap>) -> Nat:
  match gaps:
    case Nil{}:
      0n
    case gap <> rest:
      match gap:
        case M.Gap{date, paid, other}:
          Nat.add(paid, total_paid(rest))

def total_other(gaps: +List<M.Gap>) -> Nat:
  match gaps:
    case Nil{}:
      0n
    case gap <> rest:
      match gap:
        case M.Gap{date, paid, other}:
          Nat.add(other, total_other(rest))

# Netted, the differentials are what was paid in all less what would have been in all
# (above + all lower figures = below + all payments).
law netted_differentials_are_all_paid_less_all_at_the_lower_rate:
  for +steps: Nat
  for +dv: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +gaps: +List<M.Gap>
  {Nat.add(up_of(M.tally_of(steps, dv, tbl, redr, False{}, gaps, M.nothing())), total_other(gaps)) == Nat.add(down_of(M.tally_of(steps, dv, tbl, redr, False{}, gaps, M.nothing())), total_paid(gaps)) : Nat}

# Option 3 line by line
# ---------------------
# Option 3 is the same n payments of a, set against b: its lines are written out here.
def level_lines(n: Nat, +k: Nat, +first: M.Date, +a: Nat, +b: Nat, +e: Nat) -> +List<M.Line>:
  match n:
    case 0n:
      Nil{}
    case 1n+rest:
      M.Line{M.add_months(first, k), a, b, e} <> level_lines(rest, 1n+k, first, a, b, e)

# The formula's rows build exactly those lines ...
law the_formulas_rows_build_level_lines:
  for +n: Nat
  for +alone: Bool
  for +first: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  {M.merged(False{}, True{}, alone, M.formula_rows(n, 0n, first, a, b, e), Nil{}, 0n, 0n) == level_lines(n, 0n, first, a, b, e) : +List<M.Line>}

# ... and over them the line-by-line D is the formula's D, at the adjusted rate ...
law level_lines_give_the_formulas_shortfall:
  for +steps: Nat
  for +kp: Nat
  for +d: Nat
  for +bb: Nat
  for +bits: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +n: Nat
  for +first: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  {M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, M.against_adjusted(level_lines(n, 0n, first, a, b, e)), M.nothing())) == M.shortfall(M.Cfg{steps, kp, d, bb, bits}, n, Nat.sub(a, b), M.over_payments(n, tbl, first, redr)) : Nat}

# ... and its cap 2 is the formula's, at the 5th percentile.
law level_lines_give_the_formulas_second_cap:
  for +steps: Nat
  for +kp: Nat
  for +d: Nat
  for +bb: Nat
  for +bits: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +n: Nat
  for +first: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  {M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, M.against_low(level_lines(n, 0n, first, a, b, e)), M.nothing())) == M.shortfall(M.Cfg{steps, kp, d, bb, bits}, n, Nat.sub(a, e), M.over_payments(n, tbl, first, redr)) : Nat}

def ans_of(out: M.Out) -> M.Ans:
  match out:
    case M.Out{ans, option, bad, work, comm_interest, limit, actual_unused, settlement_unused}:
      ans

# So with no schedule and no settlement, the line-by-line answer is the whole of the
# formula's answer, whatever the facts, readings and settings.
law with_no_schedule_the_answer_line_by_line_is_the_formulas:
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +st: M.Setting
  for +show: Bool
  {ans_of(M.scheduled_cf(cf, facts, rd, Nil{}, Nil{}, st, show)) == M.assess_cf(cf, facts, rd) : M.Ans}

# Early settlement: regulation 4 of the Consumer Credit (Early Settlement) Regulations 2004
# ----------------------------------------------------------------------------------------
# Written out apart from the model, in whole numbers: after each month the credit and what
# has been repaid are each carried on at q/d and the month's instalment added to what has
# been repaid, so that (credit - paid) / den is what is still owed. A part settlement sum
# paid part-way through a month counts as sum / factor at the start of it (factor in
# thousand-millionths).

type Ledger is Data:
  Ledger{credit: Nat, paid: Nat, den: Nat}

def val_paid(led: Ledger) -> Nat:
  match led:
    case Ledger{credit, paid, den}:
      paid

def val_den(led: Ledger) -> Nat:
  match led:
    case Ledger{credit, paid, den}:
      den

def part_in(+unit: Nat, on: Bool, led: Ledger, +sum: Nat, +factor: Nat) -> Ledger:
  match on:
    case False{}:
      led
    case True{}:
      match led:
        case Ledger{credit, paid, +den}:
          Ledger{Nat.mul(credit, factor), Nat.add(Nat.mul(paid, factor), Nat.mul(Nat.mul(den, sum), unit)), Nat.mul(den, factor)}

def parts_in(+unit: Nat, parts: +List<M.Part>, +k: Nat, led: Ledger) -> Ledger:
  match parts:
    case Nil{}:
      led
    case part <> rest:
      match part:
        case M.Part{at, sum, factor}:
          parts_in(unit, rest, k, part_in(unit, Nat.is_eq(at, k), led, sum, factor))

def month_in(led: Ledger, +q: Nat, +d: Nat, +h: Nat) -> Ledger:
  match led:
    case Ledger{credit, paid, den}:
      +next = Nat.mul(den, d)
      Ledger{Nat.mul(credit, q), Nat.add(Nat.mul(paid, q), Nat.mul(next, h)), next}

def months_in(+unit: Nat, amounts: +List<Nat>, +parts: +List<M.Part>, +k: Nat, led: Ledger, +q: Nat, +d: Nat) -> Ledger:
  match amounts:
    case Nil{}:
      led
    case h <> rest:
      months_in(unit, rest, parts, 1n+k, parts_in(unit, parts, 1n+k, month_in(led, q, d, h)), q, d)

def nothing_paid(n: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+j:
      0n <> nothing_paid(j)

# The first instalment a step of fq/fd on, and each later one a month of q/d after it.
def first_then_months(+unit: Nat, amounts: +List<Nat>, +parts: +List<M.Part>, +k: Nat, led: Ledger, +fq: Nat, +fd: Nat, +q: Nat, +d: Nat) -> Ledger:
  match amounts:
    case Nil{}:
      led
    case h <> rest:
      months_in(unit, rest, parts, 1n+k, months_in(unit, h <> Nil{}, parts, k, led, fq, fd), q, d)

# The account of p pence: `empty` months with no instalment, a step of fq/fd to the first one,
# and a month of q/d to each one after it.
def account(+unit: Nat, +p: Nat, +empty: Nat, +fq: Nat, +fd: Nat, amounts: +List<Nat>, +parts: +List<M.Part>, +q: Nat, +d: Nat) -> Ledger:
  first_then_months(unit, amounts, parts, empty, months_in(unit, nothing_paid(empty), parts, 0n, parts_in(unit, parts, 0n, Ledger{p, 0n, 1n}), q, d), fq, fd, q, d)

# What is owed, carried on by f parts in `unit` for the part month, rounded half up once and
# never below nothing.
def balance(+unit: Nat, led: Ledger, +f: Nat) -> Nat:
  match led:
    case Ledger{credit, paid, +den}:
      Nat.div(Nat.sub(Nat.add(Nat.mul(credit, Nat.mul(2n, f)), Nat.mul(den, unit)), Nat.mul(paid, Nat.mul(2n, f))), Nat.add(Nat.mul(den, unit), Nat.mul(den, unit)))

# A figure of 2 to the bits or more is not given.
def unless_over(over: Bool, q: Nat) -> M.Opt:
  match over:
    case True{}:
      M.Nope{}
    case False{}:
      M.Has{q}

def factors_positive(parts: +List<M.Part>) -> Bool:
  match parts:
    case Nil{}:
      True{}
    case part <> rest:
      match part:
        case M.Part{at, sum, factor}:
          Bool.and(Nat.is_le(1n, factor), factors_positive(rest))

# Whatever the rate, the unit of the factors (a thousand million in the model), the largest
# figure given (2 to the 34) and the base of the digits.
law the_balance_is_the_regulations_formula_rounded_half_up_once:
  for +p: Nat
  for +q: Nat
  for +d: Nat
  for +empty: Nat
  for +fq: Nat
  for +fd: Nat
  for +amounts: +List<Nat>
  for +parts: +List<M.Part>
  for +f: Nat
  for +unit: Nat
  for +bits: Nat
  for +bp: Nat
  for +some_months: {Nat.is_le(1n, d) == True{} : Bool}
  for +some_first: {Nat.is_le(1n, fd) == True{} : Bool}
  for +some_unit: {Nat.is_le(1n, unit) == True{} : Bool}
  for +positive: {factors_positive(parts) == True{} : Bool}
  {M.owed_in(p, q, d, empty, fq, fd, amounts, parts, f, unit, bits, 1n+(1n+bp)) == unless_over(Nat.is_le(M.pow2(bits), balance(unit, account(unit, p, empty, fq, fd, amounts, parts, q, d), f)), balance(unit, account(unit, p, empty, fq, fd, amounts, parts, q, d), f)) : M.Opt}

# An instalment or part sum, and the same with more paid.
type Raised is Data:
  Raised{sum: Nat, extra: Nat}

type RaisedPart is Data:
  RaisedPart{at: Nat, sum: Nat, extra: Nat, factor: Nat}

def lower_sums(xs: +List<Raised>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case x <> rest:
      match x:
        case Raised{sum, extra}:
          sum <> lower_sums(rest)

def higher_sums(xs: +List<Raised>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case x <> rest:
      match x:
        case Raised{sum, extra}:
          Nat.add(sum, extra) <> higher_sums(rest)

def lower_parts(xs: +List<RaisedPart>) -> +List<M.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case x <> rest:
      match x:
        case RaisedPart{at, sum, extra, factor}:
          M.Part{at, sum, factor} <> lower_parts(rest)

def higher_parts(xs: +List<RaisedPart>) -> +List<M.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case x <> rest:
      match x:
        case RaisedPart{at, sum, extra, factor}:
          M.Part{at, Nat.add(sum, extra), factor} <> higher_parts(rest)

# Repaying more, by instalment or by part settlement, never leaves more owed; so no balance
# is more than the credit carried on with nothing repaid.
law repaying_more_never_leaves_more_owed:
  for +p: Nat
  for +q: Nat
  for +d: Nat
  for +empty: Nat
  for +fq: Nat
  for +fd: Nat
  for +instalments: +List<Raised>
  for +parts: +List<RaisedPart>
  for +f: Nat
  for +unit: Nat
  {Nat.is_le(balance(unit, account(unit, p, empty, fq, fd, higher_sums(instalments), higher_parts(parts), q, d), f), balance(unit, account(unit, p, empty, fq, fd, lower_sums(instalments), lower_parts(parts), q, d), f)) == True{} : Bool}

def all_of_them(amounts: +List<Nat>) -> Nat:
  match amounts:
    case Nil{}:
      0n
    case h <> rest:
      Nat.add(h, all_of_them(rest))

# With no interest (a month carries a balance on by d/d, and the first step by fd/fd), what is
# owed on a payment date (a factor of one whole unit) is the credit less what has been repaid.
law with_no_interest_the_balance_is_the_credit_less_what_was_repaid:
  for +p: Nat
  for +d: Nat
  for +empty: Nat
  for +fd: Nat
  for +amounts: +List<Nat>
  for +unit: Nat
  for +some_months: {Nat.is_le(1n, d) == True{} : Bool}
  for +some_first: {Nat.is_le(1n, fd) == True{} : Bool}
  for +some_unit: {Nat.is_le(1n, unit) == True{} : Bool}
  {balance(unit, account(unit, p, empty, fd, fd, amounts, Nil{}, d, d), unit) == Nat.sub(p, all_of_them(amounts)) : Nat}

# Working the contract again, 5.4.11R(2)
# --------------------------------------

# No instalment has a part that does not turn on the rate.
def no_balloon(rows: +List<M.Row>) -> Bool:
  match rows:
    case Nil{}:
      True{}
    case row <> rest:
      match row:
        case M.Row{due, pence, fixed, paid, given_b, given_e}:
          Bool.and(Bool.and(Nat.is_eq(fixed, 0n), Nat.is_lt(0n, pence)), no_balloon(rest))

def how_many(rows: +List<M.Row>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      1n+how_many(rest)

# With no balloon and a first period of one month, the level instalment found for a schedule is
# option 3's annuity, rounded half up; one too large to hold is refused, not cut down.
law with_no_balloon_the_reworked_instalment_is_the_annuity:
  for +steps: Nat
  for +kp: Nat
  for +dd: Nat
  for +bp: Nat
  for +bits: Nat
  for +p: Nat
  for +x: Nat
  for +dp: Nat
  for +unit: Nat
  for +row: M.Row
  for +rows: +List<M.Row>
  for +plain: {no_balloon(row <> rows) == True{} : Bool}
  {M.level_at(M.Cfg{steps, kp, dd, 1n+(1n+bp), bits}, p, x, 1n+dp, unit, M.Lead{1n, 0n}, row <> rows) == unless_over(Nat.is_le(M.pow2(bits), annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+how_many(rows))), annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+how_many(rows))) : M.Opt}

# So it is the very figure the formula's own instalment function gives.
law with_no_balloon_the_reworked_instalment_is_the_formulas_instalment:
  for +steps: Nat
  for +kp: Nat
  for +dd: Nat
  for +bp: Nat
  for +bits: Nat
  for +p: Nat
  for +x: Nat
  for +dp: Nat
  for +unit: Nat
  for +row: M.Row
  for +rows: +List<M.Row>
  for +plain: {no_balloon(row <> rows) == True{} : Bool}
  for +fits: {Nat.is_le(M.pow2(bits), annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+how_many(rows))) == False{} : Bool}
  {M.level_at(M.Cfg{steps, kp, dd, 1n+(1n+bp), bits}, p, x, 1n+dp, unit, M.Lead{1n, 0n}, row <> rows) == M.Has{M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x, 1n+how_many(rows))} : M.Opt}

law reworking_the_formulas_rows_gives_level_lines:
  for +n: Nat
  for +alone: Bool
  for +first: M.Date
  for +a: Nat
  for +given_b: Nat
  for +given_e: Nat
  for +b: Nat
  for +e: Nat
  {M.merged(False{}, False{}, alone, M.formula_rows(n, 0n, first, 1n+a, given_b, given_e), Nil{}, b, e) == level_lines(n, 0n, first, 1n+a, b, e) : +List<M.Line>}

# The rows of the working
# -----------------------

def over(x: M.Signed) -> Nat:
  match x:
    case M.Signed{up, down}:
      up

def under(x: M.Signed) -> Nat:
  match x:
    case M.Signed{up, down}:
      down

# What the rows of the working show above and below nothing: differentials and interest.
def shown_up(rows: +List<M.Fig>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case M.Fig{date, paid, adjusted, diff, interest, low, cap_diff, cap_interest}:
          Nat.add(Nat.add(over(diff), over(interest)), shown_up(rest))

def shown_down(rows: +List<M.Fig>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case M.Fig{date, paid, adjusted, diff, interest, low, cap_diff, cap_interest}:
          Nat.add(Nat.add(under(diff), under(interest)), shown_down(rest))

def cap_up(rows: +List<M.Fig>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case M.Fig{date, paid, adjusted, diff, interest, low, cap_diff, cap_interest}:
          Nat.add(Nat.add(over(cap_diff), over(cap_interest)), cap_up(rest))

def cap_down(rows: +List<M.Fig>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case M.Fig{date, paid, adjusted, diff, interest, low, cap_diff, cap_interest}:
          Nat.add(Nat.add(under(cap_diff), under(cap_interest)), cap_down(rest))

law the_rows_of_the_working_add_up_to_the_shortfall:
  for +steps: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +lines: +List<M.Line>
  {Nat.sub(shown_up(M.figs(steps, 1n+kp, tbl, redr, nil, lines, M.nothing(), M.nothing())), shown_down(M.figs(steps, 1n+kp, tbl, redr, nil, lines, M.nothing(), M.nothing()))) == M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, M.against_adjusted(lines), M.nothing())) : Nat}

law the_rows_of_the_working_add_up_to_the_second_cap:
  for +steps: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +lines: +List<M.Line>
  {Nat.sub(cap_up(M.figs(steps, 1n+kp, tbl, redr, nil, lines, M.nothing(), M.nothing())), cap_down(M.figs(steps, 1n+kp, tbl, redr, nil, lines, M.nothing(), M.nothing()))) == M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, M.against_low(lines), M.nothing())) : Nat}

# Option 1, 5.4.12R(2)
# --------------------

def lines_of(made: M.Made) -> +List<M.Line>:
  match made:
    case M.Made{bad, lines, settled}:
      lines

def none_over(lines: +List<M.Line>) -> Bool:
  match lines:
    case Nil{}:
      True{}
    case line <> rest:
      match line:
        case M.Line{date, paid, adjusted, low}:
          Bool.and(Nat.is_le(adjusted, paid), none_over(rest))

# Under option 1, whatever the schedule and settlements, no payment at the adjusted rate is
# more than the payment made ...
law under_option_one_no_adjusted_payment_is_more_than_was_paid:
  for +cf: M.Cfg
  for +full: M.Full
  for +given: Bool
  for +alone: Bool
  for +settles: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +credit: Nat
  for +rb: Nat
  for +re: Nat
  for +xa: Nat
  for +xb: Nat
  for +low: Nat
  {none_over(lines_of(M.made_from(full, cf, True{}, given, alone, settles, agree, rows, credit, rb, re, xa, xb, low))) == True{} : Bool}

# ... and where none is, there is nothing below nothing to net off.
law with_no_adjusted_payment_over_there_is_nothing_below:
  for +nil: Bool
  for +lines: +List<M.Line>
  for +plain: {none_over(lines) == True{} : Bool}
  {below(nil, M.against_adjusted(lines)) == 0n : Nat}

# Which option, 5.4.10R
# ---------------------

def some_row(rows: +List<M.Row>) -> Bool:
  match rows:
    case Nil{}:
      False{}
    case row <> rest:
      True{}

def some_settlement(settles: +List<M.Settle>) -> Bool:
  match settles:
    case Nil{}:
      False{}
    case settle <> rest:
      True{}

def every_sum_given(settles: +List<M.Settle>) -> Bool:
  match settles:
    case Nil{}:
      True{}
    case settle <> rest:
      match settle:
        case M.Settle{date, full, paid, paid_on}:
          match paid:
            case M.Nope{}:
              False{}
            case M.Has{sum}:
              every_sum_given(rest)

# The day of the full settlement, or the day given where there is none.
def settled_day(settles: +List<M.Settle>, otherwise: M.Date) -> M.Date:
  match settles:
    case Nil{}:
      otherwise
    case settle <> rest:
      match settle:
        case M.Settle{date, full, paid, paid_on}:
          match full:
            case True{}:
              date
            case False{}:
              settled_day(rest, otherwise)

def payment_shown(paid: M.Paid) -> Bool:
  match paid:
    case M.Unpaid{}:
      False{}
    case M.Paid{date, pence}:
      True{}

def every_payment_shown(+day: M.Date, rows: +List<M.Row>) -> Bool:
  match rows:
    case Nil{}:
      True{}
    case row <> rest:
      match row:
        case M.Row{due, pence, fixed, paid, given_b, given_e}:
          Bool.and(Bool.or(Bool.not(M.no_later(due, day)), payment_shown(paid)), every_payment_shown(day, rest))

def one_or_two(both: Bool) -> Nat:
  match both:
    case True{}:
      1n
    case False{}:
      2n

def which_option(contract: Bool, early: Bool, actual: Bool) -> Nat:
  match contract:
    case False{}:
      3n
    case True{}:
      one_or_two(Bool.and(early, actual))

# Option 3 with no schedule; option 1 where there was a settlement, every settlement sum is
# given and every payment up to the full settlement (or the redress date) is shown; option 2
# otherwise.
law the_option_is_the_one_the_rules_say:
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  for +redr: M.Date
  {M.option_of(rows, settles, redr) == which_option(some_row(rows), some_settlement(settles), Bool.and(every_sum_given(settles), every_payment_shown(settled_day(settles, redr), rows))) : Nat}

# After a full settlement
# -----------------------

def all_due_by(+day: M.Date, rows: +List<M.Row>) -> Bool:
  match rows:
    case Nil{}:
      True{}
    case row <> rest:
      match row:
        case M.Row{due, pence, fixed, paid, given_b, given_e}:
          Bool.and(M.no_later(due, day), all_due_by(day, rest))

def no_lines(lines: +List<M.Line>) -> Bool:
  match lines:
    case Nil{}:
      True{}
    case line <> rest:
      False{}

def last_day(lines: +List<M.Line>, otherwise: M.Date) -> M.Date:
  match lines:
    case Nil{}:
      otherwise
    case line <> rest:
      match line:
        case M.Line{date, paid, adjusted, low}:
          last_day(rest, date)

def all_but_last(lines: +List<M.Line>) -> +List<M.Line>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> +rest:
      match rest:
        case Nil{}:
          Nil{}
        case next <> more:
          line <> all_but_last(rest)

law no_instalment_due_after_the_settlement_is_kept:
  for +day: M.Date
  for +rows: +List<M.Row>
  {all_due_by(day, M.up_to(day, rows)) == True{} : Bool}

# Where the settlement is worked, the lines end with it ...
law a_full_settlement_is_the_last_line:
  for +cf: M.Cfg
  for +day: M.Date
  for +paid: M.Opt
  for +on: M.Date
  for +actual: Bool
  for +given: Bool
  for +alone: Bool
  for +settles: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +credit: Nat
  for +rb: Nat
  for +re: Nat
  for +xa: Nat
  for +xb: Nat
  for +low: Nat
  {last_day(lines_of(M.made_from(M.Full{day, paid, on}, cf, actual, given, alone, settles, agree, rows, credit, rb, re, xa, xb, low)), on) == on : M.Date}

# ... and what comes before it is built from the instalments due by that day only.
law before_a_full_settlement_come_only_the_instalments_due_by_it:
  for +cf: M.Cfg
  for +day: M.Date
  for +paid: M.Opt
  for +on: M.Date
  for +actual: Bool
  for +given: Bool
  for +alone: Bool
  for +settles: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +credit: Nat
  for +rb: Nat
  for +re: Nat
  for +xa: Nat
  for +xb: Nat
  for +low: Nat
  for +worked: {no_lines(lines_of(M.made_from(M.Full{day, paid, on}, cf, actual, given, alone, settles, agree, rows, credit, rb, re, xa, xb, low))) == False{} : Bool}
  {all_but_last(lines_of(M.made_from(M.Full{day, paid, on}, cf, actual, given, alone, settles, agree, rows, credit, rb, re, xa, xb, low))) == M.merged(actual, given, alone, M.up_to(day, rows), settles, rb, re) : +List<M.Line>}

# The readings on a schedule
# --------------------------

type Decided is Data:
  Decided{scope: M.Scheme, scheme_case: Bool, not_case: M.Nc, info: M.Info, remedy: M.Remedy, commission: M.Opt}

def decided(a: M.Ans) -> Decided:
  match a:
    case M.Ans{scope, scase, nc, info, remedy, c, hy, res}:
      Decided{scope, scase, nc, info, remedy, c}

# A schedule never changes what is decided: which scheme, whether a scheme case, the
# presumptions, the remedy or the commission with its interest. So the readings that act
# there act on a scheduled answer as they do on the formula's.
law a_schedule_never_changes_what_is_decided:
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  for +st: M.Setting
  for +show: Bool
  {decided(ans_of(M.scheduled_cf(cf, facts, rd, rows, settles, st, show))) == decided(M.assess_cf(cf, facts, rd)) : Decided}

law where_the_formula_gives_no_hybrid_figure_a_schedule_changes_nothing:
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  for +st: M.Setting
  for +show: Bool
  for +none: {M.is_fig(M.hy_of(M.assess_cf(cf, facts, rd))) == False{} : Bool}
  {ans_of(M.scheduled_cf(cf, facts, rd, rows, settles, st, show)) == M.assess_cf(cf, facts, rd) : M.Ans}

# The 8% reading over a schedule: where no payment falls short of the other figure, the 8%
# table never lowers the shortfall. (Where some do and they are netted off, it can.)
law with_nothing_below_the_eight_percent_table_never_lowers_a_schedules_shortfall:
  for +steps: Nat
  for +kp: Nat
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  for +none: {below(nil, gaps) == 0n : Nat}
  {Nat.is_le(M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.rates(), redr, nil, gaps, M.nothing())), M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.rates_eight(), redr, nil, gaps, M.nothing()))) == True{} : Bool}

# What each payment, part settlement and full settlement puts into the working
# ---------------------------------------------------------------------------

# The line the rules give for one instalment, b and e being that instalment at the market
# adjusted APR and at the 5th percentile. Option 2 takes the contract's payment on the day it
# falls due. Option 1 takes what was paid, on the day it was paid, or the contract's payment
# for one still to come, and the adjusted payment is never more (5.4.12R(2)).
def line_by_the_rules(actual: Bool, due: M.Date, +pence: Nat, paid: M.Paid, +b: Nat, e: Nat) -> M.Line:
  match actual:
    case False{}:
      M.Line{due, pence, b, e}
    case True{}:
      match paid:
        case M.Unpaid{}:
          M.Line{due, pence, Nat.min(b, pence), e}
        case M.Paid{date, +got}:
          M.Line{date, got, Nat.min(b, got), e}

law each_payment_gives_the_line_the_rules_say:
  for +actual: Bool
  for +given: Bool
  for +due: M.Date
  for +pence: Nat
  for +fixed: Nat
  for +paid: M.Paid
  for +gb: Nat
  for +ge: Nat
  for +rb: Nat
  for +re: Nat
  {M.option_line(actual, given, M.Row{due, pence, fixed, paid, gb, ge}, rb, re) == line_by_the_rules(actual, due, pence, paid, M.reworked(given, pence, fixed, rb, gb), M.reworked(given, pence, fixed, re, ge)) : M.Line}

def turning_part(turns: Bool, level: Nat) -> Nat:
  match turns:
    case True{}:
      level
    case False{}:
      0n

# Worked again, an instalment is its fixed part as it was and, where more of it than that
# turns on the rate, the new level instalment.
law a_part_that_does_not_turn_on_the_rate_is_held:
  for +pence: Nat
  for +fixed: Nat
  for +level: Nat
  for +own: Nat
  {M.reworked(False{}, pence, fixed, level, own) == Nat.add(turning_part(Nat.is_lt(fixed, pence), level), fixed) : Nat}

# The present values behind the reworked instalment, in whole numbers over q to the N: the
# power q^N, d^k so far, one penny on each row that has a part turning on the rate, and the
# fixed parts.
type Worth is Data:
  Worth{power: Nat, dpow: Nat, ones: Nat, held: Nat}

def one_if(turns: Bool, next: Nat) -> Nat:
  match turns:
    case True{}:
      next
    case False{}:
      0n

def worth_step(w: Worth, +q: Nat, +d: Nat, turns: Bool, +fixed: Nat) -> Worth:
  match w:
    case Worth{power, dpow, ones, held}:
      +next = Nat.mul(dpow, d)
      Worth{Nat.mul(power, q), next, Nat.add(Nat.mul(ones, q), one_if(turns, next)), Nat.add(Nat.mul(held, q), Nat.mul(next, fixed))}

def worth(rows: +List<M.Row>, w: Worth, +q: Nat, +d: Nat) -> Worth:
  match rows:
    case Nil{}:
      w
    case row <> rest:
      match row:
        case M.Row{due, pence, +fixed, paid, given_b, given_e}:
          worth(rest, worth_step(w, q, d, Nat.is_lt(fixed, pence), fixed), q, d)

def ones_of(w: Worth) -> Nat:
  match w:
    case Worth{power, dpow, ones, held}:
      ones

# Whether the fixed parts are worth no more than the credit p.
def held_fits(w: Worth, p: Nat) -> Bool:
  match w:
    case Worth{power, dpow, ones, held}:
      Nat.is_le(held, Nat.mul(power, p))

# The credit less the fixed parts' worth, over the worth of a penny a row, rounded half up.
def reworked_figure(w: Worth, +p: Nat) -> Nat:
  match w:
    case Worth{power, dpow, +ones, held}:
      Nat.div(Nat.sub(Nat.add(Nat.mul(power, Nat.mul(2n, p)), ones), Nat.mul(held, 2n)), Nat.mul(ones, 2n))

def exact_rework(fits: Bool, +bits: Nat, +figure: Nat) -> M.Opt:
  match fits:
    case False{}:
      M.Nope{}
    case True{}:
      unless_over(Nat.is_le(M.pow2(bits), figure), figure)

# `n` months with no instalment in them.
def blank_worth(n: Nat, w: Worth, +q: Nat, +d: Nat) -> Worth:
  match n:
    case 0n:
      w
    case 1n+j:
      blank_worth(j, worth_step(w, q, d, False{}, 0n), q, d)

# The first instalment a step of fq/fd on, and each later one a month of q/d after it.
def first_worth(rows: +List<M.Row>, w: Worth, +fq: Nat, +fd: Nat, +q: Nat, +d: Nat) -> Worth:
  match rows:
    case Nil{}:
      w
    case row <> rest:
      worth(rest, worth(row <> Nil{}, w, fq, fd), q, d)

# What the rows are worth where the first period is `empty` months and then a step of fq/fd.
def dated_worth(rows: +List<M.Row>, +empty: Nat, +fq: Nat, +fd: Nat, +q: Nat, +d: Nat) -> Worth:
  first_worth(rows, blank_worth(empty, Worth{1n, 1n, 0n, 0n}, q, d), fq, fd, q, d)

# The worth of the rows at x over d a month, over the first period given, with the days left
# over held in parts of `unit`.
def worth_over(+lead: M.Lead, +rows: +List<M.Row>, +x: Nat, +d: Nat, +unit: Nat, +bits: Nat, +b: Nat) -> Worth:
  dated_worth(rows, M.empty_of(lead), M.first_q(M.whole_only(lead), x, d, M.over_of(lead), unit, bits, b), M.first_d(M.whole_only(lead), d, unit), Nat.add(d, x), d)

# At a rate of x over d a month, whatever the fixed parts (a balloon, fees) and the first
# period, the reworked instalment is that exact figure rounded once. None where the fixed parts
# are worth more than the credit, or the figure would be 2 to the `bits` or more.
law the_reworked_instalment_is_the_exact_figure_with_the_fixed_parts_held:
  for +steps: Nat
  for +kp: Nat
  for +dd: Nat
  for +bp: Nat
  for +bits: Nat
  for +p: Nat
  for +x: Nat
  for +d: Nat
  for +unit: Nat
  for +lead: M.Lead
  for +rows: +List<M.Row>
  for +some_turn: {Nat.is_le(1n, ones_of(worth_over(lead, rows, x, d, unit, bits, 1n+(1n+bp)))) == True{} : Bool}
  {M.level_at(M.Cfg{steps, kp, dd, 1n+(1n+bp), bits}, p, x, d, unit, lead, rows) == exact_rework(held_fits(worth_over(lead, rows, x, d, unit, bits, 1n+(1n+bp)), p), bits, reworked_figure(worth_over(lead, rows, x, d, unit, bits, 1n+(1n+bp)), p)) : M.Opt}

def worked_again_at(twelfth: Bool, +cf: M.Cfg, +p: Nat, +x: Nat, +lead: M.Lead, +rows: +List<M.Row>) -> M.Opt:
  match twelfth:
    case True{}:
      M.level_at(cf, p, x, M.twelfth_of(cf), M.unit_of(cf), lead, rows)
    case False{}:
      M.level_at(cf, p, M.monthly(cf, x), M.month_of(cf), M.unit_of(cf), lead, rows)

law the_contract_is_worked_again_at_the_rate_asked_for:
  for +twelfth: Bool
  for +cf: M.Cfg
  for +p: Nat
  for +x: Nat
  for +lead: M.Lead
  for +rows: +List<M.Row>
  {M.level_rework(twelfth, cf, p, x, lead, rows) == worked_again_at(twelfth, cf, p, x, lead, rows) : M.Opt}

# The first of the two reworked instalments is at the market adjusted APR (xb) and the second,
# for cap 2, at the 5th percentile (xe).
law the_contract_is_worked_again_at_both_lower_rates:
  for +cf: M.Cfg
  for +twelfth: Bool
  for +credit: Nat
  for +xb: Nat
  for +xe: Nat
  for +lead: M.Lead
  for +rows: +List<M.Row>
  {M.prep_even(True{}, cf, twelfth, credit, xb, xe, lead, rows) == M.prep_levels(M.level_rework(twelfth, cf, credit, xb, lead, rows), M.level_rework(twelfth, cf, credit, xe, lead, rows), rows, M.first_turning(rows)) : M.Prep}

def part_by_the_reading(alone: Bool, date: M.Date, +sum: Nat) -> M.Line:
  match alone:
    case False{}:
      M.Line{date, sum, sum, sum}
    case True{}:
      M.Line{date, sum, 0n, 0n}

# A part settlement is a line of its own, on its day: the same sum on each side, or nothing
# on the two worked sides under the other reading.
law a_part_settlement_is_a_line_of_its_own:
  for +alone: Bool
  for +date: M.Date
  for +sum: Nat
  {M.part_line(alone, date, sum) == part_by_the_reading(alone, date, sum) : M.Line}

def paid_in_lines(lines: +List<M.Line>) -> Nat:
  match lines:
    case Nil{}:
      0n
    case line <> rest:
      match line:
        case M.Line{date, paid, adjusted, low}:
          Nat.add(paid, paid_in_lines(rest))

def part_sum(full: Bool, paid: M.Opt) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      match paid:
        case M.Nope{}:
          0n
        case M.Has{sum}:
          sum

def part_sums(settles: +List<M.Settle>) -> Nat:
  match settles:
    case Nil{}:
      0n
    case settle <> rest:
      match settle:
        case M.Settle{date, full, paid, paid_on}:
          Nat.add(part_sum(full, paid), part_sums(rest))

# Putting the part settlements among the instalments loses none and counts none twice.
law no_payment_is_lost_or_counted_twice:
  for +actual: Bool
  for +given: Bool
  for +alone: Bool
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  for +rb: Nat
  for +re: Nat
  {paid_in_lines(M.merged(actual, given, alone, rows, settles, rb, re)) == Nat.add(paid_in_lines(M.schedule_lines(actual, given, rows, rb, re)), part_sums(settles)) : Nat}

def due_count(on: Bool, rest: Nat) -> Nat:
  match on:
    case True{}:
      1n+rest
    case False{}:
      rest

def due_by(+day: M.Date, rows: +List<M.Row>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case M.Row{due, pence, fixed, paid, given_b, given_e}:
          due_count(M.no_later(due, day), due_by(day, rest))

law no_instalment_due_by_the_settlement_is_left_out:
  for +day: M.Date
  for +rows: +List<M.Row>
  {due_by(day, M.up_to(day, rows)) == due_by(day, rows) : Nat}

# A full settlement is worked from the instalments due by its day: the contract's payments at
# the contract's monthly rate, and the reworked ones at the market adjusted rate and at the
# 5th percentile, over the days since the last instalment out of the days to the next.
law a_settlement_is_worked_from_what_fell_due_by_it_at_each_sides_rate:
  for +cf: M.Cfg
  for +sp: M.Spot
  for +actual: Bool
  for +given: Bool
  for +alone: Bool
  for +settles: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +credit: Nat
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +rb: Nat
  for +re: Nat
  for +xa: Nat
  for +xb: Nat
  for +low: Nat
  {M.full_if(True{}, cf, sp, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low) == M.full_sides(M.apr_side(actual, cf, settles, agree, rows, credit, M.monthly(cf, xa), M.paid_column(M.schedule_lines(actual, given, M.up_to(date, rows), rb, re)), sp, date), M.balance_on(cf, alone, settles, agree, rows, credit, M.monthly(cf, xb), M.adjusted_column(M.schedule_lines(actual, given, M.up_to(date, rows), rb, re)), sp, date), M.balance_on(cf, alone, settles, agree, rows, credit, M.monthly(cf, Nat.mul(low, 1000n)), M.low_column(M.schedule_lines(actual, given, M.up_to(date, rows), rb, re)), sp, date), actual, paid_on, paid, date, M.merged(actual, given, alone, M.up_to(date, rows), settles, rb, re), M.spot_before(sp), M.monthly(cf, xa), M.monthly(cf, xb), M.monthly(cf, Nat.mul(low, 1000n))) : M.Made}

def amount(paid: M.Opt) -> Nat:
  match paid:
    case M.Nope{}:
      0n
    case M.Has{sum}:
      sum

# Option 2 takes the three worked settlement figures. Option 1 takes the sum paid, and the
# market adjusted figure is never more than it.
def settlement_by_the_rules(actual: Bool, date: M.Date, paid: M.Opt, a: Nat, +b: Nat, e: Nat) -> M.Line:
  match actual:
    case False{}:
      M.Line{date, a, b, e}
    case True{}:
      +got = amount(paid)
      M.Line{date, got, Nat.min(b, got), e}

# The line is dated the day the money was paid, and the record the settlement's own day.
def made_with(line: M.Line, day: M.Date, body: +List<M.Line>, before: Nat, rate: Nat, adjusted_rate: Nat, low_rate: Nat) -> M.Made:
  match line:
    case M.Line{+date, +paid, +adjusted, +low}:
      M.Made{M.BadNone{}, M.join(body, M.Line{date, paid, adjusted, low} <> Nil{}), M.Settled{day, before, paid, adjusted, low, rate, adjusted_rate, low_rate}}

law the_settlement_line_is_the_one_the_rules_say:
  for +actual: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +day: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  for +body: +List<M.Line>
  for +before: Nat
  for +rate: Nat
  for +adjusted_rate: Nat
  for +low_rate: Nat
  {M.full_sides(M.Has{a}, M.Has{b}, M.Has{e}, actual, date, paid, day, body, before, rate, adjusted_rate, low_rate) == made_with(settlement_by_the_rules(actual, date, paid, a, b, e), day, body, before, rate, adjusted_rate, low_rate) : M.Made}

# The first period, from the agreement to the first payment
# --------------------------------------------------------

law the_first_period_runs_from_the_agreement_to_the_first_row:
  for +agree: M.Date
  for +due: M.Date
  for +pence: Nat
  for +fixed: Nat
  for +paid: M.Paid
  for +given_b: Nat
  for +given_e: Nat
  for +rows: +List<M.Row>
  {M.lead_rows(agree, M.Row{due, pence, fixed, paid, given_b, given_e} <> rows) == M.lead_of(agree, due) : M.Lead}

def lead_is(lead: M.Lead, months: Nat, over: Nat) -> Bool:
  match lead:
    case M.Lead{m, o}:
      Bool.and(Nat.is_eq(m, months), Nat.is_eq(o, over))

# 31, 45 and 61 days.
law a_first_period_of_a_month_has_no_days_over:
  {lead_is(M.lead_of(M.Date{2018n, 5n, 14n}, M.Date{2018n, 6n, 14n}), 1n, 0n) == True{} : Bool}

law a_first_period_of_45_days_is_a_month_and_14_days:
  {lead_is(M.lead_of(M.Date{2018n, 5n, 14n}, M.Date{2018n, 6n, 28n}), 1n, 14n) == True{} : Bool}

law a_first_period_of_61_days_is_two_months:
  {lead_is(M.lead_of(M.Date{2018n, 5n, 14n}, M.Date{2018n, 7n, 14n}), 2n, 0n) == True{} : Bool}

# Under a month, into the next year; and from 31 January, where a month on is the last day of
# February and what is left runs from there.
law a_first_period_under_a_month_is_all_days:
  {lead_is(M.lead_of(M.Date{2018n, 12n, 20n}, M.Date{2019n, 1n, 10n}), 0n, 21n) == True{} : Bool}

law a_month_from_the_31st_of_january_ends_february:
  {lead_is(M.lead_of(M.Date{2018n, 1n, 31n}, M.Date{2018n, 3n, 2n}), 1n, 2n) == True{} : Bool}

# Whole months are counted across a new year.
law a_first_period_over_a_new_year_counts_its_months:
  {lead_is(M.lead_of(M.Date{2018n, 12n, 20n}, M.Date{2019n, 2n, 4n}), 1n, 15n) == True{} : Bool}

# How the first period is run: the months with nothing in them, and the step that reaches the
# first instalment, over its divisor.
type Opening is Data:
  Opening{empty: Nat, q: Nat, d: Nat}

def opening_of(+lead: M.Lead, +x: Nat, +d: Nat, +unit: Nat, +bits: Nat, +b: Nat) -> Opening:
  Opening{M.empty_of(lead), M.first_q(M.whole_only(lead), x, d, M.over_of(lead), unit, bits, b), M.first_d(M.whole_only(lead), d, unit)}

# n + 1 whole months: n with nothing in them, then a month like any other.
law a_first_period_of_whole_months_ends_in_a_month_like_the_rest:
  for +n: Nat
  for +x: Nat
  for +d: Nat
  for +unit: Nat
  for +bits: Nat
  for +b: Nat
  {opening_of(M.Lead{1n+n, 0n}, x, d, unit, bits, b) == Opening{n, Nat.add(d, x), d} : Opening}

# With days left over, every whole month has nothing in it and the days reach the instalment.
law a_first_period_with_days_over_ends_in_those_days:
  for +n: Nat
  for +days: Nat
  for +x: Nat
  for +d: Nat
  for +unit: Nat
  for +bits: Nat
  for +b: Nat
  {opening_of(M.Lead{n, 1n+days}, x, d, unit, bits, b) == Opening{n, M.day_factor(x, d, 1n+days, unit, bits, b), unit} : Opening}

# A first payment on the day of the agreement: nothing is gone before it, and its step is the
# one for no days.
law a_first_payment_on_the_day_of_the_agreement_is_run_as_no_days:
  for +x: Nat
  for +d: Nat
  for +unit: Nat
  for +bits: Nat
  for +b: Nat
  {opening_of(M.Lead{0n, 0n}, x, d, unit, bits, b) == Opening{0n, M.day_factor(x, d, 0n, unit, bits, b), unit} : Opening}

# The binomial series of (1 + x/d)^(12 days/365), over the common divisor k! 365^k d^k: the
# size of the last term, the divisor, and the terms added and taken away.
type Sum is Data:
  Sum{last: Nat, den: Nat, up: Nat, down: Nat}

def term_step(s: Sum, +x: Nat, +d: Nat, +a: Nat, +m: Nat, +off: Bool) -> Sum:
  match s:
    case Sum{last, den, up, down}:
      +next = Nat.mul(Nat.mul(last, x), a)
      Sum{next, Nat.mul(Nat.mul(den, d), m), Nat.add(Nat.mul(Nat.mul(up, d), m), one_if(Bool.not(off), next)), Nat.add(Nat.mul(Nat.mul(down, d), m), one_if(off, next))}

# Term k = j + 1 is the one before it times x/d times (p - 365j) over 365k, with p = 12 x days.
def terms(fuel: Nat, +j: Nat, +off: Bool, s: Sum, +x: Nat, +d: Nat, +p: Nat) -> Sum:
  match fuel:
    case 0n:
      s
    case 1n+f:
      terms(f, 1n+j, Bool.not(off), term_step(s, x, d, Nat.sub(Nat.mul(j, 365n), p), Nat.mul(1n+j, 365n), off), x, d, p)

# One, the first power, and `more` terms after it.
def series_of(+more: Nat, +x: Nat, +d: Nat, +days: Nat) -> Sum:
  terms(more, 1n, True{}, term_step(Sum{1n, 1n, 1n, 0n}, x, d, Nat.mul(12n, days), 365n, False{}), x, d, Nat.mul(12n, days))

# What the terms come to in parts of `unit`, cut down.
def cut_to(s: Sum, +unit: Nat) -> Nat:
  match s:
    case Sum{last, +den, up, down}:
      Nat.div(Nat.sub(Nat.mul(up, Nat.mul(2n, unit)), Nat.mul(down, Nat.mul(2n, unit))), Nat.add(den, den))

law the_days_left_over_grow_a_sum_by_twelve_terms_of_the_binomial_series:
  for +x: Nat
  for +d: Nat
  for +days: Nat
  for +unit: Nat
  for +bits: Nat
  for +bp: Nat
  for +some: {Nat.is_le(1n, d) == True{} : Bool}
  for +fits: {Nat.is_le(M.pow2(bits), cut_to(series_of(11n, x, d, days), unit)) == False{} : Bool}
  {M.day_factor(x, d, days, unit, bits, 1n+(1n+bp)) == cut_to(series_of(11n, x, d, days), unit) : Nat}

# And no days is no time at all.
law no_days_grow_nothing:
  for +x: Nat
  for +d: Nat
  for +unit: Nat
  for +bits: Nat
  for +bp: Nat
  for +some: {Nat.is_le(1n, d) == True{} : Bool}
  for +fits: {Nat.is_le(M.pow2(bits), unit) == False{} : Bool}
  {M.day_factor(x, d, 0n, unit, bits, 1n+(1n+bp)) == unit : Nat}

# A settlement day from the first instalment on: after the empty months and the instalments
# due, and so many days of the way to the next.
law from_the_first_instalment_a_day_falls_after_those_due:
  for +due: Nat
  for +from: M.Date
  for +to: M.Date
  for +agree: M.Date
  for +date: M.Date
  for +lead: M.Lead
  for +i: Nat
  for +cf: M.Cfg
  {M.place_of(M.Spot{1n+due, from, to}, agree, date, lead, i, cf) == M.Place{Nat.add(M.empty_of(lead), 1n+due), M.part_factor(i, M.days(from, date), M.days(from, to))} : M.Place}

# Before it, in one of the first period's whole months: that month's days.
law before_it_a_day_in_a_whole_month_counts_that_months_days:
  for +from: M.Date
  for +to: M.Date
  for +agree: M.Date
  for +date: M.Date
  for +lead: M.Lead
  for +i: Nat
  for +cf: M.Cfg
  for +w: Nat
  for +over: Nat
  for +gone: {M.lead_of(agree, date) == M.Lead{w, over} : M.Lead}
  for +within: {Nat.is_lt(w, M.months_of(lead)) == True{} : Bool}
  {M.place_of(M.Spot{0n, from, to}, agree, date, lead, i, cf) == M.Place{w, M.part_factor(i, over, M.days(M.add_months(agree, w), M.add_months(agree, 1n+w)))} : M.Place}

# Before it, in the days left after the whole months: days of a year of 365, as the instalment
# at the end of them is.
law before_it_a_day_after_the_whole_months_counts_in_days_of_365:
  for +from: M.Date
  for +to: M.Date
  for +agree: M.Date
  for +date: M.Date
  for +lead: M.Lead
  for +i: Nat
  for +cf: M.Cfg
  for +w: Nat
  for +over: Nat
  for +gone: {M.lead_of(agree, date) == M.Lead{w, over} : M.Lead}
  for +past: {Nat.is_lt(w, M.months_of(lead)) == False{} : Bool}
  {M.place_of(M.Spot{0n, from, to}, agree, date, lead, i, cf) == M.Place{w, M.day_factor(i, M.month_of(cf), over, M.unit_of(cf), M.bits_of(cf), M.base_of(cf))} : M.Place}

law a_part_settlement_counts_where_its_day_falls:
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +rest: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +i: Nat
  for +cf: M.Cfg
  {M.parts_of(M.Settle{date, False{}, paid, paid_on} <> rest, agree, rows, i, cf) == M.part_at(M.place_of(M.spot(rows, date, agree, 0n), agree, date, M.lead_rows(agree, rows), i, cf), M.value_of(paid)) <> M.parts_of(rest, agree, rows, i, cf) : +List<M.Part>}

law a_balance_is_worked_from_where_its_day_falls_in_the_first_period:
  for +cf: M.Cfg
  for +alone: Bool
  for +settles: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +credit: Nat
  for +i: Nat
  for +column: +List<Nat>
  for +sp: M.Spot
  for +date: M.Date
  {M.balance_on(cf, alone, settles, agree, rows, credit, i, column, sp, date) == M.balance_with(M.place_of(sp, agree, date, M.lead_rows(agree, rows), i, cf), M.lead_rows(agree, rows), credit, i, column, M.counted_parts(alone, settles, agree, rows, i, cf), M.month_of(cf), M.unit_of(cf), M.bits_of(cf), M.base_of(cf)) : M.Opt}

# The balance runs the first period as the contract is worked again: its empty months (no more
# than have gone by), its step to the first instalment, then a month to each one.
law a_balance_runs_the_first_period_as_the_contract_does:
  for +gone: Nat
  for +factor: Nat
  for +lead: M.Lead
  for +credit: Nat
  for +i: Nat
  for +column: +List<Nat>
  for +parts: +List<M.Part>
  for +month: Nat
  for +unit: Nat
  for +bits: Nat
  for +b: Nat
  {M.balance_with(M.Place{gone, factor}, lead, credit, i, column, parts, month, unit, bits, b) == M.owed_in(credit, Nat.add(month, i), month, Nat.min(gone, M.empty_of(lead)), M.first_q(M.whole_only(lead), i, month, M.over_of(lead), unit, bits, b), M.first_d(M.whole_only(lead), month, unit), column, parts, factor, unit, bits, b) : M.Opt}

# The 92 days a settlement period may have are between instalments: before the first one the
# time is counted from the agreement.
law before_the_first_instalment_the_92_days_do_not_apply:
  for +from: M.Date
  for +to: M.Date
  {M.period_ok(M.Spot{0n, from, to}) == True{} : Bool}

law the_contract_is_worked_again_over_its_own_first_period:
  for +cf: M.Cfg
  for +twelfth: Bool
  for +credit: Nat
  for +xb: Nat
  for +xe: Nat
  for +agree: M.Date
  for +rows: +List<M.Row>
  {M.prep_rows(False{}, cf, twelfth, credit, xb, xe, agree, rows) == M.prep_even(Bool.and(M.has_turning(rows), M.level_ok(M.first_turning(rows), rows)), cf, twelfth, credit, xb, xe, M.lead_rows(agree, rows), rows) : M.Prep}

# Cap 3's total, and the figure named as limiting the redress
# ----------------------------------------------------------

def paid_in(paid: M.Paid) -> Nat:
  match paid:
    case M.Unpaid{}:
      0n
    case M.Paid{date, pence}:
      pence

def payments_made(rows: +List<M.Row>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case M.Row{due, pence, fixed, paid, given_b, given_e}:
          Nat.add(paid_in(paid), payments_made(rest))

def sums_paid(settles: +List<M.Settle>) -> Nat:
  match settles:
    case Nil{}:
      0n
    case settle <> rest:
      match settle:
        case M.Settle{date, full, paid, paid_on}:
          Nat.add(amount(paid), sums_paid(rest))

def settled_in_full(settles: +List<M.Settle>) -> Bool:
  match settles:
    case Nil{}:
      False{}
    case settle <> rest:
      match settle:
        case M.Settle{date, full, paid, paid_on}:
          Bool.or(full, settled_in_full(rest))

def not_paid(paid: M.Paid) -> Bool:
  match paid:
    case M.Unpaid{}:
      True{}
    case M.Paid{date, pence}:
      False{}

def counted_if(on: Bool, pence: Nat) -> Nat:
  match on:
    case True{}:
      pence
    case False{}:
      0n

# The instalments not yet paid that fall due after the redress date.
def yet_to_fall_due(+redr: M.Date, rows: +List<M.Row>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case M.Row{due, pence, fixed, paid, given_b, given_e}:
          Nat.add(counted_if(Bool.and(M.earlier(redr, due), not_paid(paid)), pence), yet_to_fall_due(redr, rest))

def to_come(nothing_more: Bool, redr: M.Date, rows: +List<M.Row>) -> Nat:
  match nothing_more:
    case True{}:
      0n
    case False{}:
      yet_to_fall_due(redr, rows)

# Under option 1, with no total given: the payments made and the settlement sums, and, for an
# agreement still running (neither settled in full nor asked for as paid so far), the
# instalments to come.
law cap_3_counts_what_was_actually_paid:
  for +so_far: Bool
  for +redr: M.Date
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  {M.counted_of(M.Nope{}, True{}, so_far, redr, rows, settles) == M.Has{Nat.add(Nat.add(payments_made(rows), sums_paid(settles)), to_come(Bool.or(so_far, settled_in_full(settles)), redr, rows))} : M.Opt}

law a_total_given_for_cap_3_is_used_as_given:
  for +total: Nat
  for +actual: Bool
  for +so_far: Bool
  for +redr: M.Date
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  {M.counted_of(M.Has{total}, actual, so_far, redr, rows, settles) == M.Has{total} : M.Opt}

law with_no_total_given_there_is_no_cap_3_without_the_actual_payments:
  for +so_far: Bool
  for +redr: M.Date
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  {M.counted_of(M.Nope{}, False{}, so_far, redr, rows, settles) == M.Nope{} : M.Opt}

def is_the_total(cap3: M.Opt, figure: Nat) -> Bool:
  match cap3:
    case M.Nope{}:
      False{}
    case M.Has{x}:
      Nat.is_eq(x, figure)

# Whether the figure numbered `limit` (1 the formula, 2 to 4 the caps) is the redress.
def is_that_figure(limit: Nat, h: Nat, cap1: Nat, cap2: Nat, cap3: M.Opt, figure: Nat) -> Bool:
  match limit:
    case 0n:
      False{}
    case 1n+a:
      match a:
        case 0n:
          Nat.is_eq(h, figure)
        case 1n+b:
          match b:
            case 0n:
              Nat.is_eq(cap1, figure)
            case 1n+c:
              match c:
                case 0n:
                  Nat.is_eq(cap2, figure)
                case 1n+e:
                  is_the_total(cap3, figure)

def redress_figure(hy: M.Hy) -> Nat:
  match hy:
    case M.HyNone{}:
      0n
    case M.HyMin{}:
      0n
    case M.HyNo11{}:
      0n
    case M.HyFig{a, b, d, h, cap1, cap2, cap3, figure}:
      figure

law the_limit_named_is_a_figure_the_redress_equals:
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +cap3: M.Opt
  {is_that_figure(M.limit_of(M.figures_final(a, b, d, h, cap1, cap2, cap3)), h, cap1, cap2, cap3, redress_figure(M.figures_final(a, b, d, h, cap1, cap2, cap3))) == True{} : Bool}

# Where compensatory interest starts
# ---------------------------------

# On the commission, and in cap 3, from the day of the agreement; in the formula over each
# instalment from the day it falls due.
law interest_starts_at_the_agreement_and_at_each_instalment:
  for +cf: M.Cfg
  for +scope: M.Scheme
  for +agree: M.Date
  for +first: M.Date
  for +n: Nat
  for +credit: Nat
  for +tcc: Nat
  for +comm: Nat
  for +apr: Nat
  for +dca: M.Dca
  for +paid: M.Opt
  for +redr: M.Date
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +by_year: Bool
  for +eight: Bool
  for +nc: M.Nc
  for +info: M.Info
  for +crr: Bool
  {M.assess_figures(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, by_year, eight, nc, info, crr) == M.core(scope, nc, s1q, liabq, redq, info, crr, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr)))) : M.Ans}

law each_instalments_interest_starts_on_its_due_day:
  for +j: Nat
  for +tbl: +List<Nat>
  for +first: M.Date
  for +r: M.Date
  {M.over_payments(1n+j, tbl, first, r) == Nat.add(M.between(tbl, M.add_months(first, j), r), M.over_payments(j, tbl, first, r)) : Nat}

# A fee paid at signing
# ---------------------

# It is in no instalment, so the contract worked again at another rate repays the credit less
# the fee ...
law a_fee_at_signing_comes_off_the_credit_worked_again:
  for +cf: M.Cfg
  for +given: Bool
  for +twelfth: Bool
  for +part_alone: Bool
  for +floor_nil: Bool
  for +so_far: Bool
  for +fee: Nat
  for +n: Nat
  for +first: M.Date
  for +credit: Nat
  for +xb: Nat
  for +xe: Nat
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +a: Nat
  for +b: Nat
  {M.prep_option(False{}, cf, M.Setting{given, twelfth, part_alone, floor_nil, so_far, fee}, n, first, credit, xb, xe, agree, rows, a, b) == M.prep_rows(given, cf, twelfth, Nat.sub(credit, fee), xb, xe, agree, rows) : M.Prep}

# ... and a settlement balance is worked on the credit less the fee.
law a_fee_at_signing_comes_off_a_settlement_balance:
  for +cf: M.Cfg
  for +given: Bool
  for +twelfth: Bool
  for +part_alone: Bool
  for +floor_nil: Bool
  for +so_far: Bool
  for +fee: Nat
  for +show: Bool
  for +actual: Bool
  for +agree: M.Date
  for +redr: M.Date
  for +credit: Nat
  for +c: Nat
  for +g_ac: Nat
  for +tbl: +List<Nat>
  for +paid: M.Opt
  for +xa: Nat
  for +xb: Nat
  for +low: Nat
  for +settles: +List<M.Settle>
  for +own: Bool
  for +rows: +List<M.Row>
  for +rb: Nat
  for +re: Nat
  {M.made_of(M.Ctx{cf, M.Setting{given, twelfth, part_alone, floor_nil, so_far, fee}, show, actual, agree, redr, credit, c, g_ac, tbl, paid, xa, xb, low, settles}, own, rows, rb, re) == M.made_from(M.full_of(settles), cf, actual, own, part_alone, settles, agree, rows, Nat.sub(credit, fee), rb, re, xa, xb, low) : M.Made}

# The fee is one of the actual payments: the check of a total given counts it, and cap 3
# takes the credit in full from the total.
law the_totals_over_a_schedule_count_a_fee_at_signing:
  for +lines: +List<M.Line>
  for +settled: M.Settled
  for +cf: M.Cfg
  for +given: Bool
  for +twelfth: Bool
  for +part_alone: Bool
  for +floor_nil: Bool
  for +so_far: Bool
  for +fee: Nat
  for +show: Bool
  for +actual: Bool
  for +agree: M.Date
  for +redr: M.Date
  for +credit: Nat
  for +c: Nat
  for +g_ac: Nat
  for +tbl: +List<Nat>
  for +paid: M.Opt
  for +xa: Nat
  for +xb: Nat
  for +low: Nat
  for +settles: +List<M.Settle>
  for +rows: +List<M.Row>
  for +monthly: M.Opt
  for +other: M.Opt
  {M.of_made(M.Made{M.BadNone{}, lines, settled}, M.Ctx{cf, M.Setting{given, twelfth, part_alone, floor_nil, so_far, fee}, show, actual, agree, redr, credit, c, g_ac, tbl, paid, xa, xb, low, settles}, rows, monthly, other) == M.summed(M.total_short(paid, actual, Nat.add(fee, Nat.add(M.paid_total(rows), M.sums(settles)))), cf, floor_nil, show, tbl, redr, lines, monthly, other, c, M.with_fee(actual, paid, fee, M.counted_of(paid, actual, so_far, redr, rows, settles)), credit, g_ac, xb, low, settled) : M.Got}

# Where the rule adds the payments up itself, the fee is added to them ...
law a_fee_at_signing_is_added_to_the_payments_added_up:
  for +fee: Nat
  for +total: Nat
  {M.with_fee(True{}, M.Nope{}, fee, M.Has{total}) == M.Has{Nat.add(fee, total)} : M.Opt}

# ... and a total given is not added to.
law a_fee_at_signing_is_not_added_to_a_total_given:
  for +actual: Bool
  for +total: Nat
  for +fee: Nat
  for +counted: M.Opt
  {M.with_fee(actual, M.Has{total}, fee, counted) == counted : M.Opt}

# The day a settlement was paid
# -----------------------------

# A full settlement keeps both its days: the one its balance is worked to, and the one its
# money was paid, which its line takes.
law a_full_settlement_keeps_its_day_and_the_day_it_was_paid:
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +rest: +List<M.Settle>
  {M.full_of(M.Settle{date, True{}, paid, paid_on} <> rest) == M.Full{date, paid, paid_on} : M.Full}

# The two searches, the day counts and what counts as level
# --------------------------------------------------------

# A month's rate is tried against the twelfth power: with m a million and tm ten million,
# (2m + 2i - 1)^12 x tm is no more than (2m)^12 x (tm + x), for i millionths a month and an
# APR of x ten-millionths. So the rate tried is i millionths less half of one.
law a_months_rate_is_tried_against_the_twelfth_power_half_up:
  for +i: Nat
  for +x: Nat
  for +m: Nat
  for +tm: Nat
  for +b: Nat
  {M.rate_fits(i, x, m, tm, b) == M.no_more(M.muladd(M.pow_big(12n, Nat.sub(Nat.add(Nat.mul(2n, m), Nat.mul(2n, i)), 1n), b), tm, Nil{}, 0n, b), M.muladd(M.pow_big(12n, Nat.mul(2n, m), b), Nat.add(tm, x), Nil{}, 0n, b)) : Bool}

# The search ends on a rate that passes the test, or on nothing ...
law the_rate_the_search_finds_passes_its_test:
  for +k: Nat
  for +x: Nat
  for +m: Nat
  for +tm: Nat
  for +b: Nat
  {Bool.or(Nat.is_eq(M.rate_search(k, 0n, x, m, tm, b), 0n), M.rate_fits(M.rate_search(k, 0n, x, m, tm, b), x, m, tm, b)) == True{} : Bool}

# ... and the millionth after it fails, where the rate one past the search's reach does.
law and_the_next_rate_fails_it:
  for +k: Nat
  for +x: Nat
  for +m: Nat
  for +tm: Nat
  for +b: Nat
  for +h: {M.rate_fits(M.pow2(k), x, m, tm, b) == False{} : Bool}
  {M.rate_fits(Nat.add(M.rate_search(k, 0n, x, m, tm, b), 1n), x, m, tm, b) == False{} : Bool}

# A month's rate is searched for to 17 bits.
law a_months_rate_is_searched_for_to_17_bits:
  {M.rate_bits() == 17n : Nat}

# The factor for part of a month is found the same way: where a factor of one passes the
# test, so does the factor the search ends on ...
law the_factor_the_search_finds_passes_its_test:
  for +k: Nat
  for +one: Nat
  for +e: Nat
  for +len: Nat
  for +right: +List<Nat>
  for +m: Nat
  for +b: Nat
  for +h: {M.factor_fits(Nat.add(one, 0n), e, len, right, m, b) == True{} : Bool}
  {M.factor_fits(M.factor_search(k, 0n, one, e, len, right, m, b), e, len, right, m, b) == True{} : Bool}

# ... and the factor after it fails, where the one past the search's reach does.
law and_the_next_factor_fails_it:
  for +k: Nat
  for +one: Nat
  for +e: Nat
  for +len: Nat
  for +right: +List<Nat>
  for +m: Nat
  for +b: Nat
  for +h: {M.factor_fits(Nat.add(one, M.pow2(k)), e, len, right, m, b) == False{} : Bool}
  {M.factor_fits(Nat.add(M.factor_search(k, 0n, one, e, len, right, m, b), 1n), e, len, right, m, b) == False{} : Bool}

# ... in a search run to 26 bits.
law the_part_factor_is_searched_for_to_26_bits:
  {M.part_bits() == 26n : Nat}

# The days between two dates count a leap year's 366.
law the_days_of_a_leap_year_are_366:
  {M.days(M.Date{2008n, 1n, 1n}, M.Date{2009n, 1n, 1n}) == 366n : Nat}

law the_days_of_an_ordinary_year_are_365:
  {M.days(M.Date{2009n, 1n, 1n}, M.Date{2010n, 1n, 1n}) == 365n : Nat}

# Instalments are level when they are within 100 pence of each other.
law instalments_a_pound_apart_are_level:
  {Bool.and(M.near(200n, 100n), M.near(100n, 200n)) == True{} : Bool}

law and_a_penny_more_apart_are_not:
  {Bool.or(M.near(201n, 100n), M.near(100n, 201n)) == False{} : Bool}
