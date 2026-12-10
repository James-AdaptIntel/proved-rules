# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the claim
# they serve. The arithmetic they need is in NAT.bend.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ./NAT.bend as N

# Claim 1
# -------

# A date before 6 April 2007 is before 1 April 2014: the year is below 2007, or it is 2007.
def before_2007_year(b1: Bool, b2: Bool, y: Nat, hb1: {Nat.is_lt(y, 2007n) == b1 : Bool}, hb2: {Nat.is_eq(y, 2007n) == b2 : Bool}, x: Bool, h: {Bool.or(b1, Bool.and(b2, x)) == True{} : Bool}) -> {Nat.is_lt(y, 2014n) == True{} : Bool}:
  match b1:
    case True{}:
      N.Nat.lt_le_trans(y, 2007n, 2014n, hb1, {==})
    case False{}:
      match b2:
        case True{}:
          %Equal.sym(Nat, y, 2007n, N.Nat.is_eq_true(y, 2007n, hb2)) : {Nat.is_lt(_, 2014n) == True{} : Bool}
          {==}
        case False{}:
          Empty.absurd({Nat.is_lt(y, 2014n) == True{} : Bool}, N.Bool.false_is_not_true(h))

law before_6_april_2007_is_before_1_april_2014:
  for +d: M.Date
  for +h: {M.earlier(d, M.Date{2007n, 4n, 6n}) == True{} : Bool}
  {M.earlier(d, M.Date{2014n, 4n, 1n}) == True{} : Bool}

def before_6_april_2007_is_before_1_april_2014(d, h):
  match d:
    case M.Date{+y, +m, dd}:
      %Equal.sym(Bool, Nat.is_lt(y, 2014n), True{}, before_2007_year(Nat.is_lt(y, 2007n), Nat.is_eq(y, 2007n), y, {==}, {==}, Bool.or(Nat.is_lt(m, 4n), Bool.and(Nat.is_eq(m, 4n), Nat.is_lt(dd, 6n))), h)) : {Bool.or(_, Bool.and(Nat.is_eq(y, 2014n), Bool.or(Nat.is_lt(m, 4n), Bool.and(Nat.is_eq(m, 4n), Nat.is_lt(dd, 1n))))) == True{} : Bool}
      {==}

def Laws.scheme_before_6_april_2007_is_neither(d, h):
  %Equal.sym(Bool, M.earlier(d, M.Date{2014n, 4n, 1n}), True{}, before_6_april_2007_is_before_1_april_2014(d, h)) : {M.choose(_, M.earlier(d, M.Date{2007n, 4n, 6n}), M.earlier(d, M.Date{2024n, 11n, 2n})) == M.Outside{} : M.Scheme}
  %Equal.sym(Bool, M.earlier(d, M.Date{2007n, 4n, 6n}), True{}, h) : {M.choose(True{}, _, M.earlier(d, M.Date{2024n, 11n, 2n})) == M.Outside{} : M.Scheme}
  {==}

def Laws.scheme_from_6_april_2007_to_31_march_2014_is_conred_6(d, h1, h2):
  %Equal.sym(Bool, M.earlier(d, M.Date{2014n, 4n, 1n}), True{}, h2) : {M.choose(_, M.earlier(d, M.Date{2007n, 4n, 6n}), M.earlier(d, M.Date{2024n, 11n, 2n})) == M.Conred6{} : M.Scheme}
  %Equal.sym(Bool, M.earlier(d, M.Date{2007n, 4n, 6n}), False{}, h1) : {M.choose(True{}, _, M.earlier(d, M.Date{2024n, 11n, 2n})) == M.Conred6{} : M.Scheme}
  {==}

def Laws.scheme_from_1_april_2014_to_1_november_2024_is_conred_5(d, h1, h2):
  %Equal.sym(Bool, M.earlier(d, M.Date{2014n, 4n, 1n}), False{}, h1) : {M.choose(_, M.earlier(d, M.Date{2007n, 4n, 6n}), M.earlier(d, M.Date{2024n, 11n, 2n})) == M.Conred5{} : M.Scheme}
  %Equal.sym(Bool, M.earlier(d, M.Date{2024n, 11n, 2n}), True{}, h2) : {M.choose(False{}, M.earlier(d, M.Date{2007n, 4n, 6n}), _) == M.Conred5{} : M.Scheme}
  {==}

def Laws.scheme_after_1_november_2024_is_neither(d, h1, h2):
  %Equal.sym(Bool, M.earlier(d, M.Date{2014n, 4n, 1n}), False{}, h1) : {M.choose(_, M.earlier(d, M.Date{2007n, 4n, 6n}), M.earlier(d, M.Date{2024n, 11n, 2n})) == M.Outside{} : M.Scheme}
  %Equal.sym(Bool, M.earlier(d, M.Date{2024n, 11n, 2n}), False{}, h2) : {M.choose(False{}, M.earlier(d, M.Date{2007n, 4n, 6n}), _) == M.Outside{} : M.Scheme}
  {==}

def Laws.the_edges_of_the_two_schemes():
  {==}

# Claim 2
# -------

def Laws.an_excluded_agreement_has_no_relevant_arrangement(high, dca, tied, exc):
  match dca:
    case M.NoDca{}:
      {==}
    case M.HasDca{r, l}:
      {==}

def Laws.commission_of_150_pounds_or_less_is_excluded_conred_5(c, apr, h):
  %Equal.sym(Bool, Nat.is_le(M.pounds_up(c), 150n), True{}, h) : {Bool.or(_, Nat.is_eq(apr, 0n)) == True{} : Bool}
  {==}

def Laws.commission_of_120_pounds_or_less_is_excluded_conred_6(c, apr, h):
  %Equal.sym(Bool, Nat.is_le(M.pounds_up(c), 120n), True{}, h) : {Bool.or(_, Nat.is_eq(apr, 0n)) == True{} : Bool}
  {==}

def Laws.an_apr_of_0_is_excluded(scope, c):
  N.Bool.or_true_r(M.de_minimis(scope, c))

def Laws.commission_above_150_pounds_is_not_excluded_conred_5(c, apr, h1, h2):
  %Equal.sym(Bool, Nat.is_le(M.pounds_up(c), 150n), False{}, h1) : {Bool.or(_, Nat.is_eq(apr, 0n)) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(apr, 0n), False{}, h2) : {Bool.or(False{}, _) == False{} : Bool}
  {==}

def Laws.commission_above_120_pounds_is_not_excluded_conred_6(c, apr, h1, h2):
  %Equal.sym(Bool, Nat.is_le(M.pounds_up(c), 120n), False{}, h1) : {Bool.or(_, Nat.is_eq(apr, 0n)) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(apr, 0n), False{}, h2) : {Bool.or(False{}, _) == False{} : Bool}
  {==}

def Laws.pence_are_counted_up_to_pounds_and_thousands():
  {==}

def Laws.a_discretionary_commission_at_the_lowest_rate_is_not_relevant(r):
  %Equal.sym(Bool, Nat.is_eq(r, r), True{}, N.Nat.is_eq_refl(r)) : {Bool.and(True{}, Bool.not(_)) == False{} : Bool}
  {==}

def Laws.a_discretionary_commission_above_the_lowest_rate_is_relevant(r, l, h):
  %Equal.sym(Bool, Nat.is_eq(r, l), False{}, h) : {Bool.and(True{}, Bool.not(_)) == True{} : Bool}
  {==}

def Laws.a_tie_is_relevant_unless_the_exception_is_shown(high, dca, exc):
  {==}

def Laws.no_tie_is_no_tied_arrangement(high, dca, exc):
  {==}

# Claim 3
# -------

def mono_const(+a: Nat, +e: Nat, +t: Nat) -> {Nat.is_le(Nat.mul(a, t), Nat.mul(Nat.add(a, e), t)) == True{} : Bool}:
  %Equal.sym(Nat, Nat.mul(Nat.add(a, e), t), Nat.add(Nat.mul(a, t), Nat.mul(e, t)), N.Nat.mul_add_r(a, e, t)) : {Nat.is_le(Nat.mul(a, t), _) == True{} : Bool}
  N.Nat.le_add_right(Nat.mul(a, t), Nat.mul(a, t), Nat.mul(e, t), N.Nat.le_refl(Nat.mul(a, t)))

def Laws.very_high_commission_is_high_under_39_and_10(c, tcc, tac, h):
  N.Bool.and_true(Nat.is_le(Nat.mul(39n, tcc), Nat.mul(100n, c)), Nat.is_le(tac, Nat.mul(10n, c)),
    N.Nat.le_trans(Nat.mul(39n, tcc), Nat.mul(50n, tcc), Nat.mul(100n, c), mono_const(39n, 11n, tcc), N.Bool.and_l(Nat.is_le(Nat.mul(50n, tcc), Nat.mul(100n, c)), Nat.is_le(Nat.mul(225n, tac), Nat.mul(1000n, c)), h)),
    Equal.trans(Bool, Nat.is_le(tac, Nat.mul(10n, c)), Nat.is_le(Nat.mul(100n, tac), Nat.mul(100n, Nat.mul(10n, c))), True{},
      Equal.sym(Bool, Nat.is_le(Nat.mul(1n+99n, tac), Nat.mul(1n+99n, Nat.mul(10n, c))), Nat.is_le(tac, Nat.mul(10n, c)), N.Nat.le_cancel_mul(99n, tac, Nat.mul(10n, c))),
      %Equal.sym(Nat, Nat.mul(100n, Nat.mul(10n, c)), Nat.mul(1000n, c), N.Nat.mul_assoc(100n, 10n, c)) : {Nat.is_le(Nat.mul(100n, tac), _) == True{} : Bool}
      N.Nat.le_trans(Nat.mul(100n, tac), Nat.mul(225n, tac), Nat.mul(1000n, c), mono_const(100n, 125n, tac), N.Bool.and_r(Nat.is_le(Nat.mul(50n, tcc), Nat.mul(100n, c)), Nat.is_le(Nat.mul(225n, tac), Nat.mul(1000n, c)), h))))

def Laws.high_commission_is_39_percent_of_the_charge_and_10_percent_of_the_credit(c, tcc, tac):
  {==}

def Laws.high_commission_challenged_is_55_percent_and_26_percent(c, tcc, tac):
  {==}

def Laws.very_high_commission_is_50_percent_of_the_charge_and_22_and_a_half_percent_of_the_credit(c, tcc, tac):
  {==}

# Claim 4
# -------

def Laws.all_disclosed_means_no_unfair_relationship(r_dca, r_high, r_tied, d_dca, d_high, d_tied, h1, h2, h3):
  %Equal.sym(Bool, Bool.and(r_dca, Bool.not(d_dca)), False{}, h1) : {Bool.or(_, Bool.or(Bool.and(r_high, Bool.not(d_high)), Bool.and(r_tied, Bool.not(d_tied)))) == False{} : Bool}
  %Equal.sym(Bool, Bool.and(r_high, Bool.not(d_high)), False{}, h2) : {Bool.or(False{}, Bool.or(_, Bool.and(r_tied, Bool.not(d_tied)))) == False{} : Bool}
  %Equal.sym(Bool, Bool.and(r_tied, Bool.not(d_tied)), False{}, h3) : {Bool.or(False{}, Bool.or(False{}, _)) == False{} : Bool}
  {==}

def Laws.no_unfair_relationship_means_no_loss(rebut, u):
  {==}

def Laws.no_loss_means_no_redress(scope, redq, high, very, rel, und, unfair, crr, c, hy):
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred5{}:
      {==}
    case M.Conred6{}:
      {==}

# Claim 5
# -------

def Laws.an_undisclosed_dca_cannot_be_rebutted(unfair):
  {==}

def Laws.the_rebuttal_removes_the_loss_otherwise():
  {==}

# Claim 6
# -------

def Laws.the_remedy_is_commission_repayment_when_the_conditions_hold(scope, year, apr, info, c, hy, dca, high, tied, very, h):
  %Equal.sym(Bool, Bool.and(high, Bool.and(very, Bool.or(tied, dca))), True{}, h) : {Laws.remedy_of(M.after_f(Bool.or(False{}, _), scope, info, c, hy)) == M.CommissionRepayment{} : M.Remedy}
  {==}

def Laws.the_remedy_is_the_hybrid_otherwise(scope, year, apr, info, c, hy, dca, high, tied, very, h):
  %Equal.sym(Bool, Bool.and(high, Bool.and(very, Bool.or(tied, dca))), False{}, h) : {Laws.remedy_of(M.after_f(Bool.or(False{}, _), scope, info, c, hy)) == M.Hybrid{} : M.Remedy}
  {==}

def Laws.the_challenged_reading_repays_commission_in_every_case(scope, year, apr, info, c, hy, und, very):
  match und:
    case M.Rel{dca, high, tied}:
      {==}

# Division
# --------

def absurd_tf(-T: Type, e: {True{} == False{} : Bool}) -> T:
  Empty.absurd(T, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, e)))

# A quotient is at most q if the dividend is below (1+q) divisors.
def dl1_case(b: Bool, +a: Nat, +bp: Nat, +q: Nat, hb: {Nat.is_le(Nat.div(a, 1n+bp), q) == b : Bool}, h: {Nat.is_lt(a, Nat.mul(1n+bp, 1n+q)) == True{} : Bool}) -> {Nat.is_le(Nat.div(a, 1n+bp), q) == True{} : Bool}:
  match b:
    case True{}:
      hb
    case False{}:
      Empty.absurd({Nat.is_le(Nat.div(a, 1n+bp), q) == True{} : Bool},
        N.Bool.false_is_not_true(
          Equal.trans(Bool, False{}, Nat.is_le(Nat.mul(1n+bp, 1n+q), a), True{},
            Equal.sym(Bool, Nat.is_le(Nat.mul(1n+bp, 1n+q), a), False{}, N.Nat.lt_gives_not_le(a, Nat.mul(1n+bp, 1n+q), h)),
            N.Nat.le_trans(Nat.mul(1n+bp, 1n+q), Nat.mul(1n+bp, Nat.div(a, 1n+bp)), a,
              Equal.trans(Bool, Nat.is_le(Nat.mul(1n+bp, 1n+q), Nat.mul(1n+bp, Nat.div(a, 1n+bp))), Nat.is_le(1n+q, Nat.div(a, 1n+bp)), True{},
                N.Nat.le_cancel_mul(bp, 1n+q, Nat.div(a, 1n+bp)),
                Equal.trans(Bool, Nat.is_le(1n+q, Nat.div(a, 1n+bp)), Nat.is_lt(q, Nat.div(a, 1n+bp)), True{},
                  N.Nat.lt_is_succ_le(q, Nat.div(a, 1n+bp)),
                  N.Nat.not_le_gives_lt(q, Nat.div(a, 1n+bp), hb))),
              %N.Nat.mul_comm(Nat.div(a, 1n+bp), 1n+bp) : {Nat.is_le(_, a) == True{} : Bool}
              N.Nat.div_not_more(a, bp)))))

law Nat.div_le_of_lt:
  for +a: Nat
  for +bp: Nat
  for +q: Nat
  for +h: {Nat.is_lt(a, Nat.mul(1n+bp, 1n+q)) == True{} : Bool}
  {Nat.is_le(Nat.div(a, 1n+bp), q) == True{} : Bool}

def Nat.div_le_of_lt(a, bp, q, h):
  dl1_case(Nat.is_le(Nat.div(a, 1n+bp), q), a, bp, q, {==}, h)

def dl2_case(b: Bool, +a: Nat, +e: Nat, +bp: Nat, hb: {Nat.is_le(Nat.div(a, 1n+bp), Nat.div(e, 1n+bp)) == b : Bool}, h: {Nat.is_le(a, e) == True{} : Bool}) -> {Nat.is_le(Nat.div(a, 1n+bp), Nat.div(e, 1n+bp)) == True{} : Bool}:
  match b:
    case True{}:
      hb
    case False{}:
      Empty.absurd({Nat.is_le(Nat.div(a, 1n+bp), Nat.div(e, 1n+bp)) == True{} : Bool},
        N.Bool.false_is_not_true(
          Equal.trans(Bool, False{}, Nat.is_le(Nat.mul(1n+bp, 1n+Nat.div(e, 1n+bp)), e), True{},
            Equal.sym(Bool, Nat.is_le(Nat.mul(1n+bp, 1n+Nat.div(e, 1n+bp)), e), False{},
              %N.Nat.mul_comm(1n+Nat.div(e, 1n+bp), 1n+bp) : {Nat.is_le(_, e) == False{} : Bool}
              N.Nat.lt_gives_not_le(e, Nat.mul(1n+Nat.div(e, 1n+bp), 1n+bp), N.Nat.div_not_one_fewer(e, bp))),
            N.Nat.le_trans(Nat.mul(1n+bp, 1n+Nat.div(e, 1n+bp)), a, e,
              N.Nat.le_trans(Nat.mul(1n+bp, 1n+Nat.div(e, 1n+bp)), Nat.mul(1n+bp, Nat.div(a, 1n+bp)), a,
                Equal.trans(Bool, Nat.is_le(Nat.mul(1n+bp, 1n+Nat.div(e, 1n+bp)), Nat.mul(1n+bp, Nat.div(a, 1n+bp))), Nat.is_le(1n+Nat.div(e, 1n+bp), Nat.div(a, 1n+bp)), True{},
                  N.Nat.le_cancel_mul(bp, 1n+Nat.div(e, 1n+bp), Nat.div(a, 1n+bp)),
                  Equal.trans(Bool, Nat.is_le(1n+Nat.div(e, 1n+bp), Nat.div(a, 1n+bp)), Nat.is_lt(Nat.div(e, 1n+bp), Nat.div(a, 1n+bp)), True{},
                    N.Nat.lt_is_succ_le(Nat.div(e, 1n+bp), Nat.div(a, 1n+bp)),
                    N.Nat.not_le_gives_lt(Nat.div(e, 1n+bp), Nat.div(a, 1n+bp), hb))),
                %N.Nat.mul_comm(Nat.div(a, 1n+bp), 1n+bp) : {Nat.is_le(_, a) == True{} : Bool}
                N.Nat.div_not_more(a, bp)),
              h))))

law Nat.div_mono:
  for +a: Nat
  for +e: Nat
  for +bp: Nat
  for +h: {Nat.is_le(a, e) == True{} : Bool}
  {Nat.is_le(Nat.div(a, 1n+bp), Nat.div(e, 1n+bp)) == True{} : Bool}

def Nat.div_mono(a, e, bp, h):
  dl2_case(Nat.is_le(Nat.div(a, 1n+bp), Nat.div(e, 1n+bp)), a, e, bp, {==}, h)

# Ninety per cent, rounded half up, is no more than the whole.
law Nat.nine_tenths_le:
  for +c: Nat
  {Nat.is_le(Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n), c) == True{} : Bool}

def Nat.nine_tenths_le(c):
  %Equal.sym(Nat, c, Nat.div(Nat.add(Nat.mul(c, 10n), 9n), 1n+9n), N.Nat.div_is(Nat.add(Nat.mul(c, 10n), 9n), c, 9n, 9n, {==}, {==})) : {Nat.is_le(Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n), _) == True{} : Bool}
  Nat.div_mono(Nat.add(Nat.mul(9n, c), 5n), Nat.add(Nat.mul(c, 10n), 9n), 9n,
    %N.Nat.mul_comm(10n, c) : {Nat.is_le(Nat.add(Nat.mul(9n, c), 5n), Nat.add(_, 9n)) == True{} : Bool}
    N.Nat.add_le_add(Nat.mul(9n, c), Nat.add(c, Nat.mul(9n, c)), 5n, 9n, N.Nat.le_add_left(Nat.mul(9n, c), c, Nat.mul(9n, c), N.Nat.le_refl(Nat.mul(9n, c))), {==}))

# Claim 7
# -------

def Laws.the_commission_repayment_is_commission_plus_interest(comm, i):
  {==}

def Laws.the_commission_repayment_is_at_least_the_commission(comm, i):
  N.Nat.le_add_right(comm, comm, i, N.Nat.le_refl(comm))

def Laws.a_commission_repayment_case_gets_c_exactly(scope, high, very, rel, und, unfair, c, hy, h):
  match scope:
    case M.Outside{}:
      absurd_tf({M.res_of(M.core(M.Outside{}, M.NcNone{}, False{}, False{}, False{}, M.Info{high, very, rel, und, unfair, True{}}, True{}, c, hy)) == M.Pay{c} : M.Res}, h)
    case M.Conred5{}:
      {==}
    case M.Conred6{}:
      {==}

def Laws.the_5th_percentile_test_never_applies_to_commission_repayment(scope, year, apr, every, und, very):
  {==}

# Claims 8 and 9
# --------------

law lessen_le:
  for +m: Nat
  for +cap3: M.Opt
  {Nat.is_le(M.lessen(m, cap3), m) == True{} : Bool}

def lessen_le(m, cap3):
  match cap3:
    case M.Nope{}:
      N.Nat.le_refl(m)
    case M.Has{x}:
      N.Nat.min_le_l(m, x)

def Laws.the_hybrid_redress_is_no_more_than_h(a, b, d, h, cap1, cap2, cap3):
  N.Nat.le_trans(M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3), Nat.min(h, Nat.min(cap1, cap2)), h, lessen_le(Nat.min(h, Nat.min(cap1, cap2)), cap3), N.Nat.min_le_l(h, Nat.min(cap1, cap2)))

def Laws.the_hybrid_redress_is_no_more_than_cap_1(a, b, d, h, cap1, cap2, cap3):
  N.Nat.le_trans(M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3), Nat.min(h, Nat.min(cap1, cap2)), cap1, lessen_le(Nat.min(h, Nat.min(cap1, cap2)), cap3),
    N.Nat.le_trans(Nat.min(h, Nat.min(cap1, cap2)), Nat.min(cap1, cap2), cap1, N.Nat.min_le_r(h, Nat.min(cap1, cap2)), N.Nat.min_le_l(cap1, cap2)))

def Laws.the_hybrid_redress_is_no_more_than_cap_2(a, b, d, h, cap1, cap2, cap3):
  N.Nat.le_trans(M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3), Nat.min(h, Nat.min(cap1, cap2)), cap2, lessen_le(Nat.min(h, Nat.min(cap1, cap2)), cap3),
    N.Nat.le_trans(Nat.min(h, Nat.min(cap1, cap2)), Nat.min(cap1, cap2), cap2, N.Nat.min_le_r(h, Nat.min(cap1, cap2)), N.Nat.min_le_r(cap1, cap2)))

def Laws.the_hybrid_redress_is_no_more_than_cap_3_when_given(a, b, d, h, cap1, cap2, x):
  N.Nat.min_le_r(Nat.min(h, Nat.min(cap1, cap2)), x)

# min is one of its two arguments
def min_is_one_case(b: Bool, +x: Nat, +y: Nat, hb: {Nat.is_le(x, y) == b : Bool}) -> {Bool.or(Nat.is_eq(Nat.min(x, y), x), Nat.is_eq(Nat.min(x, y), y)) == True{} : Bool}:
  match b:
    case True{}:
      %Equal.sym(Nat, Nat.min(x, y), x, N.Nat.min_when_le(x, y, hb)) : {Bool.or(Nat.is_eq(_, x), Nat.is_eq(_, y)) == True{} : Bool}
      %Equal.sym(Bool, Nat.is_eq(x, x), True{}, N.Nat.is_eq_refl(x)) : {Bool.or(_, Nat.is_eq(x, y)) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(Nat, Nat.min(x, y), y, N.Nat.min_when_ge(x, y, N.Nat.lt_to_le(y, x, N.Nat.not_le_gives_lt(y, x, hb)))) : {Bool.or(Nat.is_eq(_, x), Nat.is_eq(_, y)) == True{} : Bool}
      %Equal.sym(Bool, Nat.is_eq(y, y), True{}, N.Nat.is_eq_refl(y)) : {Bool.or(Nat.is_eq(y, x), _) == True{} : Bool}
      N.Bool.or_true_r(Nat.is_eq(y, x))

def min_is_one(+x: Nat, +y: Nat) -> {Bool.or(Nat.is_eq(Nat.min(x, y), x), Nat.is_eq(Nat.min(x, y), y)) == True{} : Bool}:
  min_is_one_case(Nat.is_le(x, y), x, y, {==})

# Helpers for: equal to one of them
def or_t_true(+b: Bool) -> {Bool.or(b, True{}) == True{} : Bool}:
  N.Bool.or_true_r(b)

def t1(+x: Nat, r: Bool) -> {Bool.or(Nat.is_eq(x, x), r) == True{} : Bool}:
  %Equal.sym(Bool, Nat.is_eq(x, x), True{}, N.Nat.is_eq_refl(x)) : {Bool.or(_, r) == True{} : Bool}
  {==}

def t2(+a: Bool, +x: Nat, r: Bool) -> {Bool.or(a, Bool.or(Nat.is_eq(x, x), r)) == True{} : Bool}:
  %Equal.sym(Bool, Nat.is_eq(x, x), True{}, N.Nat.is_eq_refl(x)) : {Bool.or(a, Bool.or(_, r)) == True{} : Bool}
  N.Bool.or_true_r(a)

def t3(+a: Bool, +b: Bool, +x: Nat, z: Bool) -> {Bool.or(a, Bool.or(b, Bool.or(Nat.is_eq(x, x), z))) == True{} : Bool}:
  %Equal.sym(Bool, Nat.is_eq(x, x), True{}, N.Nat.is_eq_refl(x)) : {Bool.or(a, Bool.or(b, Bool.or(_, z))) == True{} : Bool}
  %Equal.sym(Bool, Bool.or(b, True{}), True{}, N.Bool.or_true_r(b)) : {Bool.or(a, _) == True{} : Bool}
  N.Bool.or_true_r(a)

def t4(+a: Bool, +b: Bool, +c: Bool, +x: Nat) -> {Bool.or(a, Bool.or(b, Bool.or(c, Nat.is_eq(x, x)))) == True{} : Bool}:
  %Equal.sym(Bool, Nat.is_eq(x, x), True{}, N.Nat.is_eq_refl(x)) : {Bool.or(a, Bool.or(b, Bool.or(c, _))) == True{} : Bool}
  %Equal.sym(Bool, Bool.or(c, True{}), True{}, N.Bool.or_true_r(c)) : {Bool.or(a, Bool.or(b, _)) == True{} : Bool}
  %Equal.sym(Bool, Bool.or(b, True{}), True{}, N.Bool.or_true_r(b)) : {Bool.or(a, _) == True{} : Bool}
  N.Bool.or_true_r(a)

def one3_case2(bc: Bool, +h: Nat, +c1: Nat, +c2: Nat, z: Bool, hc: {Nat.is_le(c1, c2) == bc : Bool}) -> {Bool.or(Nat.is_eq(Nat.min(c1, c2), h), Bool.or(Nat.is_eq(Nat.min(c1, c2), c1), Bool.or(Nat.is_eq(Nat.min(c1, c2), c2), z))) == True{} : Bool}:
  match bc:
    case True{}:
      %Equal.sym(Nat, Nat.min(c1, c2), c1, N.Nat.min_when_le(c1, c2, hc)) : {Bool.or(Nat.is_eq(_, h), Bool.or(Nat.is_eq(_, c1), Bool.or(Nat.is_eq(_, c2), z))) == True{} : Bool}
      t2(Nat.is_eq(c1, h), c1, Bool.or(Nat.is_eq(c1, c2), z))
    case False{}:
      %Equal.sym(Nat, Nat.min(c1, c2), c2, N.Nat.min_when_ge(c1, c2, N.Nat.lt_to_le(c2, c1, N.Nat.not_le_gives_lt(c2, c1, hc)))) : {Bool.or(Nat.is_eq(_, h), Bool.or(Nat.is_eq(_, c1), Bool.or(Nat.is_eq(_, c2), z))) == True{} : Bool}
      t3(Nat.is_eq(c2, h), Nat.is_eq(c2, c1), c2, z)

def one3_case(bh: Bool, +h: Nat, +c1: Nat, +c2: Nat, z: Bool, hh: {Nat.is_le(h, Nat.min(c1, c2)) == bh : Bool}) -> {Bool.or(Nat.is_eq(Nat.min(h, Nat.min(c1, c2)), h), Bool.or(Nat.is_eq(Nat.min(h, Nat.min(c1, c2)), c1), Bool.or(Nat.is_eq(Nat.min(h, Nat.min(c1, c2)), c2), z))) == True{} : Bool}:
  match bh:
    case True{}:
      %Equal.sym(Nat, Nat.min(h, Nat.min(c1, c2)), h, N.Nat.min_when_le(h, Nat.min(c1, c2), hh)) : {Bool.or(Nat.is_eq(_, h), Bool.or(Nat.is_eq(_, c1), Bool.or(Nat.is_eq(_, c2), z))) == True{} : Bool}
      t1(h, Bool.or(Nat.is_eq(h, c1), Bool.or(Nat.is_eq(h, c2), z)))
    case False{}:
      %Equal.sym(Nat, Nat.min(h, Nat.min(c1, c2)), Nat.min(c1, c2), N.Nat.min_when_ge(h, Nat.min(c1, c2), N.Nat.lt_to_le(Nat.min(c1, c2), h, N.Nat.not_le_gives_lt(Nat.min(c1, c2), h, hh)))) : {Bool.or(Nat.is_eq(_, h), Bool.or(Nat.is_eq(_, c1), Bool.or(Nat.is_eq(_, c2), z))) == True{} : Bool}
      one3_case2(Nat.is_le(c1, c2), h, c1, c2, z, {==})

def one3(+h: Nat, +c1: Nat, +c2: Nat, z: Bool) -> {Bool.or(Nat.is_eq(Nat.min(h, Nat.min(c1, c2)), h), Bool.or(Nat.is_eq(Nat.min(h, Nat.min(c1, c2)), c1), Bool.or(Nat.is_eq(Nat.min(h, Nat.min(c1, c2)), c2), z))) == True{} : Bool}:
  one3_case(Nat.is_le(h, Nat.min(c1, c2)), h, c1, c2, z, {==})

def one4_case(bx: Bool, +h: Nat, +c1: Nat, +c2: Nat, +x: Nat, hx: {Nat.is_le(Nat.min(h, Nat.min(c1, c2)), x) == bx : Bool}) -> {Bool.or(Nat.is_eq(Nat.min(Nat.min(h, Nat.min(c1, c2)), x), h), Bool.or(Nat.is_eq(Nat.min(Nat.min(h, Nat.min(c1, c2)), x), c1), Bool.or(Nat.is_eq(Nat.min(Nat.min(h, Nat.min(c1, c2)), x), c2), Nat.is_eq(Nat.min(Nat.min(h, Nat.min(c1, c2)), x), x)))) == True{} : Bool}:
  match bx:
    case True{}:
      %Equal.sym(Nat, Nat.min(Nat.min(h, Nat.min(c1, c2)), x), Nat.min(h, Nat.min(c1, c2)), N.Nat.min_when_le(Nat.min(h, Nat.min(c1, c2)), x, hx)) : {Bool.or(Nat.is_eq(_, h), Bool.or(Nat.is_eq(_, c1), Bool.or(Nat.is_eq(_, c2), Nat.is_eq(_, x)))) == True{} : Bool}
      one3(h, c1, c2, Nat.is_eq(Nat.min(h, Nat.min(c1, c2)), x))
    case False{}:
      %Equal.sym(Nat, Nat.min(Nat.min(h, Nat.min(c1, c2)), x), x, N.Nat.min_when_ge(Nat.min(h, Nat.min(c1, c2)), x, N.Nat.lt_to_le(x, Nat.min(h, Nat.min(c1, c2)), N.Nat.not_le_gives_lt(x, Nat.min(h, Nat.min(c1, c2)), hx)))) : {Bool.or(Nat.is_eq(_, h), Bool.or(Nat.is_eq(_, c1), Bool.or(Nat.is_eq(_, c2), Nat.is_eq(_, x)))) == True{} : Bool}
      t4(Nat.is_eq(x, h), Nat.is_eq(x, c1), Nat.is_eq(x, c2), x)

def Laws.the_hybrid_redress_is_one_of_them(a, b, d, h, cap1, cap2, cap3):
  match cap3:
    case M.Nope{}:
      one3(h, cap1, cap2, False{})
    case M.Has{x}:
      one4_case(Nat.is_le(Nat.min(h, Nat.min(cap1, cap2)), x), h, cap1, cap2, x, {==})

def Laws.the_hybrid_redress_is_no_more_than_c(a, b, d, cap2, c, cap3):
  N.Nat.le_trans(M.fig_of(M.figures_from(a, b, d, cap2, c, cap3)), Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n), c,
    Laws.the_hybrid_redress_is_no_more_than_cap_1(a, b, d, Nat.div(Nat.add(Nat.add(c, d), 1n), 2n), Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n), cap2, cap3),
    Nat.nine_tenths_le(c))

def Laws.the_hybrid_figures_are_built_as_the_rules_say(a, b, d, cap2, c, cap3):
  {==}

def Laws.the_hybrid_formulas_on_small_figures():
  {==}

def Laws.the_shortfall_is_n_times_the_difference_and_interest(n, diff, i):
  {==}

# Claim 10
# --------

def Laws.an_apr_at_or_below_the_5th_percentile_gives_nothing(cf, scope, year, apr, mo, dca, p, n, c, g, cap3, h):
  %Equal.sym(Bool, M.minimal(scope, year, apr), True{}, h) : {M.hy_result(M.hybrid(cf, _, mo, scope, year, dca, apr, p, n, c, g, cap3)) == M.Pay{0n} : M.Res}
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2014():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2015():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2016():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2017():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2018():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2019():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2020():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2021():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2022():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2023():
  {==}

def Laws.the_5th_percentile_for_conred_5_in_2024():
  {==}

def Laws.the_5th_percentile_for_conred_6_in_2007():
  {==}

def Laws.the_5th_percentile_for_conred_6_in_2008():
  {==}

def Laws.the_5th_percentile_for_conred_6_in_2009():
  {==}

def Laws.the_5th_percentile_for_conred_6_in_2010():
  {==}

def Laws.the_5th_percentile_for_conred_6_in_2011():
  {==}

def Laws.the_5th_percentile_for_conred_6_in_2012():
  {==}

def Laws.the_5th_percentile_for_conred_6_in_2013():
  {==}

def Laws.the_5th_percentile_for_conred_6_in_2014():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2014():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2015():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2016():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2017():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2018():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2019():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2020():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2021():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2022():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2023():
  {==}

def Laws.the_credit_limit_for_conred_5_in_2024():
  {==}

def Laws.the_credit_limit_for_conred_6_in_2007_to_5_april_2008_start():
  {==}

def Laws.the_credit_limit_for_conred_6_in_5_april_2008():
  {==}

def Laws.there_is_no_table_limit_for_conred_6_in_2007():
  {==}

def Laws.there_is_no_table_limit_for_conred_6_on_5_april_2008():
  {==}

def Laws.the_credit_limit_for_conred_6_in_6_april_2008():
  {==}

def Laws.the_credit_limit_for_conred_6_in_end_2008():
  {==}

def Laws.the_credit_limit_for_conred_6_in_2009():
  {==}

def Laws.the_credit_limit_for_conred_6_in_2010():
  {==}

def Laws.the_credit_limit_for_conred_6_in_2011():
  {==}

def Laws.the_credit_limit_for_conred_6_in_2012():
  {==}

def Laws.the_credit_limit_for_conred_6_in_2013():
  {==}

def Laws.the_credit_limit_for_conred_6_in_early_2014():
  {==}

def Laws.credit_within_a_limit_is_allowed(credit, k, h):
  h

def Laws.credit_above_a_limit_is_not_allowed(credit, k, h):
  h

def Laws.an_adapted_vehicle_has_no_credit_limit(cap, credit):
  {==}

# Claims 13 and 14
# ----------------

def Laws.scheme_1_quashed_gives_no_figure_for_conred_6(nc, liabq, redq, info, crr, c, hy):
  {==}

def Laws.scheme_1_quashed_changes_nothing_for_other_agreements(scope, nc, liabq, redq, info, crr, c, hy, h):
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred5{}:
      {==}
    case M.Conred6{}:
      absurd_tf({M.core(M.Conred6{}, nc, True{}, liabq, redq, info, crr, c, hy) == M.core(M.Conred6{}, nc, False{}, liabq, redq, info, crr, c, hy) : M.Ans}, h)

def Laws.liability_rules_quashed_gives_no_figure(scope, redq, info, crr, c, hy, h):
  match scope:
    case M.Outside{}:
      absurd_tf({M.res_of(M.core(M.Outside{}, M.NcNone{}, False{}, True{}, redq, info, crr, c, hy)) == M.NoFig{M.Liability{}} : M.Res}, h)
    case M.Conred5{}:
      {==}
    case M.Conred6{}:
      {==}

def Laws.redress_rules_quashed_gives_no_figure_where_there_is_loss(scope, high, very, rel, und, unfair, crr, c, hy, h):
  match scope:
    case M.Outside{}:
      absurd_tf({M.res_of(M.core(M.Outside{}, M.NcNone{}, False{}, False{}, True{}, M.Info{high, very, rel, und, unfair, True{}}, crr, c, hy)) == M.NoFig{M.RedressRules{}} : M.Res}, h)
    case M.Conred5{}:
      {==}
    case M.Conred6{}:
      {==}

def rq_after_b(nc: M.Nc, liabq: Bool, +scope: M.Scheme, +high: Bool, +very: Bool, +rel: M.Rel, +und: M.Rel, +unfair: Bool, +crr: Bool, +c: Nat, +hy: M.Hy) -> {M.after_b(scope, nc, liabq, True{}, M.Info{high, very, rel, und, unfair, False{}}, crr, c, hy) == M.after_b(scope, nc, liabq, False{}, M.Info{high, very, rel, und, unfair, False{}}, crr, c, hy) : M.Ans}:
  match nc:
    case M.NcNone{}:
      match liabq:
        case True{}:
          {==}
        case False{}:
          {==}
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}

def Laws.redress_rules_quashed_changes_nothing_without_loss(scope, nc, s1q, liabq, high, very, rel, und, unfair, crr, c, hy):
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred5{}:
      rq_after_b(nc, liabq, M.Conred5{}, high, very, rel, und, unfair, crr, c, hy)
    case M.Conred6{}:
      match s1q:
        case True{}:
          {==}
        case False{}:
          rq_after_b(nc, liabq, M.Conred6{}, high, very, rel, und, unfair, crr, c, hy)

# Claims 15 and 17: comparing answers
# ---------------------------------

def absurd_ft(-T: Type, e: {False{} == True{} : Bool}) -> T:
  Empty.absurd(T, N.Bool.false_is_not_true(e))

def imp_refl(+x: Bool) -> {Laws.imp(x, x) == True{} : Bool}:
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def imp_and(+a1: Bool, +a2: Bool, +b1: Bool, +b2: Bool, h1: {Laws.imp(a1, a2) == True{} : Bool}, h2: {Laws.imp(b1, b2) == True{} : Bool}) -> {Laws.imp(Bool.and(a1, b1), Bool.and(a2, b2)) == True{} : Bool}:
  match a1:
    case True{}:
      match a2:
        case True{}:
          match b1:
            case True{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  absurd_ft({Laws.imp(Bool.and(True{}, True{}), Bool.and(True{}, False{})) == True{} : Bool}, h2)
            case False{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  {==}
        case False{}:
          match b1:
            case True{}:
              match b2:
                case True{}:
                  absurd_ft({Laws.imp(Bool.and(True{}, True{}), Bool.and(False{}, True{})) == True{} : Bool}, h1)
                case False{}:
                  absurd_ft({Laws.imp(Bool.and(True{}, True{}), Bool.and(False{}, False{})) == True{} : Bool}, h1)
            case False{}:
              match b2:
                case True{}:
                  absurd_ft({Laws.imp(Bool.and(True{}, False{}), Bool.and(False{}, True{})) == True{} : Bool}, h1)
                case False{}:
                  absurd_ft({Laws.imp(Bool.and(True{}, False{}), Bool.and(False{}, False{})) == True{} : Bool}, h1)
    case False{}:
      match a2:
        case True{}:
          match b1:
            case True{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  absurd_ft({Laws.imp(Bool.and(False{}, True{}), Bool.and(True{}, False{})) == True{} : Bool}, h2)
            case False{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  {==}
        case False{}:
          match b1:
            case True{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  absurd_ft({Laws.imp(Bool.and(False{}, True{}), Bool.and(False{}, False{})) == True{} : Bool}, h2)
            case False{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  {==}

def imp_or(+a1: Bool, +a2: Bool, +b1: Bool, +b2: Bool, h1: {Laws.imp(a1, a2) == True{} : Bool}, h2: {Laws.imp(b1, b2) == True{} : Bool}) -> {Laws.imp(Bool.or(a1, b1), Bool.or(a2, b2)) == True{} : Bool}:
  match a1:
    case True{}:
      match a2:
        case True{}:
          match b1:
            case True{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  absurd_ft({Laws.imp(Bool.or(True{}, True{}), Bool.or(True{}, False{})) == True{} : Bool}, h2)
            case False{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  {==}
        case False{}:
          match b1:
            case True{}:
              match b2:
                case True{}:
                  absurd_ft({Laws.imp(Bool.or(True{}, True{}), Bool.or(False{}, True{})) == True{} : Bool}, h1)
                case False{}:
                  absurd_ft({Laws.imp(Bool.or(True{}, True{}), Bool.or(False{}, False{})) == True{} : Bool}, h1)
            case False{}:
              match b2:
                case True{}:
                  absurd_ft({Laws.imp(Bool.or(True{}, False{}), Bool.or(False{}, True{})) == True{} : Bool}, h1)
                case False{}:
                  absurd_ft({Laws.imp(Bool.or(True{}, False{}), Bool.or(False{}, False{})) == True{} : Bool}, h1)
    case False{}:
      match a2:
        case True{}:
          match b1:
            case True{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  absurd_ft({Laws.imp(Bool.or(False{}, True{}), Bool.or(True{}, False{})) == True{} : Bool}, h2)
            case False{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  {==}
        case False{}:
          match b1:
            case True{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  absurd_ft({Laws.imp(Bool.or(False{}, True{}), Bool.or(False{}, False{})) == True{} : Bool}, h2)
            case False{}:
              match b2:
                case True{}:
                  {==}
                case False{}:
                  {==}

def imp_not(+a1: Bool, +a2: Bool, h: {Laws.imp(a1, a2) == True{} : Bool}) -> {Laws.imp(Bool.not(a2), Bool.not(a1)) == True{} : Bool}:
  match a1:
    case True{}:
      match a2:
        case True{}:
          {==}
        case False{}:
          absurd_ft({Laws.imp(Bool.not(False{}), Bool.not(True{})) == True{} : Bool}, h)
    case False{}:
      match a2:
        case True{}:
          {==}
        case False{}:
          {==}


# at_least helpers
def at_least_zero(r: M.Res) -> {Laws.at_least(r, M.Pay{0n}) == True{} : Bool}:
  match r:
    case M.Pay{x}:
      N.Nat.zero_le(x)
    case M.NoFig{w}:
      {==}

def at_least_refl(r: M.Res) -> {Laws.at_least(r, r) == True{} : Bool}:
  match r:
    case M.Pay{x}:
      N.Nat.le_refl(x)
    case M.NoFig{w}:
      {==}

def Laws.a_wider_loss_and_a_wider_remedy_never_give_less(l1, l2, redq, crr1, crr2, scope, info1, info2, c, hy, h1, h2, hb):
  match l1:
    case False{}:
      at_least_zero(M.res_of(M.after_e(l2, scope, redq, info2, crr2, c, hy)))
    case True{}:
      match l2:
        case False{}:
          absurd_ft({Laws.at_least(M.res_of(M.after_e(False{}, scope, redq, info2, crr2, c, hy)), M.res_of(M.after_e(True{}, scope, redq, info1, crr1, c, hy))) == True{} : Bool}, h1)
        case True{}:
          match redq:
            case True{}:
              {==}
            case False{}:
              match crr1:
                case True{}:
                  match crr2:
                    case False{}:
                      absurd_ft({Laws.at_least(M.res_of(M.after_e(True{}, scope, False{}, info2, False{}, c, hy)), M.res_of(M.after_e(True{}, scope, False{}, info1, True{}, c, hy))) == True{} : Bool}, h2)
                    case True{}:
                      N.Nat.le_refl(c)
                case False{}:
                  match crr2:
                    case True{}:
                      hb
                    case False{}:
                      at_least_refl(M.hy_result(hy))

def Laws.every_case_makes_every_case_a_commission_repayment_case(und, very):
  match und:
    case M.Rel{dca, high, tied}:
      {==}

def imp_true_r(+x: Bool) -> {Laws.imp(x, True{}) == True{} : Bool}:
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def al_pay_refl(+c: Nat) -> {Laws.at_least_and_pay(M.Pay{c}, M.Pay{c}) == True{} : Bool}:
  N.Nat.le_refl(c)

def al_pay(+c: Nat, +r: M.Res, h: {Laws.at_least(M.Pay{c}, r) == True{} : Bool}) -> {Laws.at_least_and_pay(M.Pay{c}, r) == True{} : Bool}:
  match r:
    case M.Pay{y}:
      h
    case M.NoFig{w}:
      {==}

def ev_e(+loss: Bool, +scope: M.Scheme, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hb: {Laws.at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}) -> {Laws.at_least_and_pay(M.res_of(M.after_e(loss, scope, redq, info, True{}, c, hy)), M.res_of(M.after_e(loss, scope, redq, info, crr, c, hy))) == True{} : Bool}:
  match loss:
    case False{}:
      {==}
    case True{}:
      match redq:
        case True{}:
          {==}
        case False{}:
          match crr:
            case True{}:
              al_pay_refl(c)
            case False{}:
              al_pay(c, M.hy_result(hy), hb)

def Laws.every_case_never_gives_less_than_as_made(l, redq, scope, info, und, very, c, hy, hb):
  %Equal.sym(Bool, M.repayment(True{}, und, very), True{}, Laws.every_case_makes_every_case_a_commission_repayment_case(und, very)) : {Laws.at_least_and_pay(M.res_of(M.after_e(l, scope, redq, info, _, c, hy)), M.res_of(M.after_e(l, scope, redq, info, M.repayment(False{}, und, very), c, hy))) == True{} : Bool}
  ev_e(l, scope, redq, info, M.repayment(False{}, und, very), c, hy, hb)

def ev_b(+scope: M.Scheme, +nc: M.Nc, +liabq: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hb: {Laws.at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}) -> {Laws.at_least_and_pay(M.res_of(M.after_b(scope, nc, liabq, redq, info, True{}, c, hy)), M.res_of(M.after_b(scope, nc, liabq, redq, info, crr, c, hy))) == True{} : Bool}:
  match nc:
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}
    case M.NcNone{}:
      match liabq:
        case True{}:
          {==}
        case False{}:
          match info:
            case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
              ev_e(loss, scope, redq, M.Info{high, very, rel, und, unfair, loss}, crr, c, hy, hb)

def ev_core(+scope: M.Scheme, +nc: M.Nc, +s1q: Bool, +liabq: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hb: {Laws.at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}) -> {Laws.at_least_and_pay(M.res_of(M.core(scope, nc, s1q, liabq, redq, info, True{}, c, hy)), M.res_of(M.core(scope, nc, s1q, liabq, redq, info, crr, c, hy))) == True{} : Bool}:
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred6{}:
      match s1q:
        case True{}:
          {==}
        case False{}:
          ev_b(M.Conred6{}, nc, liabq, redq, info, crr, c, hy, hb)
    case M.Conred5{}:
      ev_b(M.Conred5{}, nc, liabq, redq, info, crr, c, hy, hb)

law ev_core_rep:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +info: M.Info
  for +und: M.Rel
  for +very: Bool
  for +c: Nat
  for +hy: M.Hy
  for +hb: {Laws.at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}
  {Laws.at_least_and_pay(M.res_of(M.core(scope, nc, s1q, liabq, redq, info, M.repayment(True{}, und, very), c, hy)), M.res_of(M.core(scope, nc, s1q, liabq, redq, info, M.repayment(False{}, und, very), c, hy))) == True{} : Bool}

def ev_core_rep(scope, nc, s1q, liabq, redq, info, und, very, c, hy, hb):
  %Equal.sym(Bool, M.repayment(True{}, und, very), True{}, Laws.every_case_makes_every_case_a_commission_repayment_case(und, very)) : {Laws.at_least_and_pay(M.res_of(M.core(scope, nc, s1q, liabq, redq, info, _, c, hy)), M.res_of(M.core(scope, nc, s1q, liabq, redq, info, M.repayment(False{}, und, very), c, hy))) == True{} : Bool}
  ev_core(scope, nc, s1q, liabq, redq, info, M.repayment(False{}, und, very), c, hy, hb)

def Laws.the_hybrid_remedy_never_gives_more_than_commission_repayment(a, b, d, cap2, c, cap3):
  Laws.the_hybrid_redress_is_no_more_than_c(a, b, d, cap2, c, cap3)

def Laws.a_minimal_cost_of_credit_is_never_more_than_commission_repayment(c):
  N.Nat.zero_le(c)

def Laws.no_multiplier_gives_the_table_11_answer():
  {==}

def window_out(+lo: Bool, +hi: Bool, +v: Nat, h: {Bool.or(Bool.not(lo), Bool.not(hi)) == True{} : Bool}) -> {M.window(lo, hi, v) == M.Nope{} : M.Opt}:
  match lo:
    case False{}:
      {==}
    case True{}:
      match hi:
        case False{}:
          {==}
        case True{}:
          Empty.absurd({M.window(True{}, True{}, v) == M.Nope{} : M.Opt}, N.Bool.false_is_not_true(h))

def Laws.the_by_year_multiplier_is_missing_outside_2017_to_2020(year, ho):
  window_out(Nat.is_le(2017n, year), Nat.is_le(year, 2020n), M.at(Nat.sub(year, 2017n), 758n <> 807n <> 852n <> 889n <> Nil{}, 0n), ho)

def Laws.the_by_year_multiplier_is_missing_in_conred_6(year):
  {==}

def Laws.the_by_year_multiplier_is_missing_outside_both_schemes(year):
  {==}

def Laws.by_year_without_a_multiplier_gives_no_figure_unless_the_apr_is_minimal(cf, scope, year, dca, apr, p, n, c, g, o, hn, hm):
  %Equal.sym(Bool, M.minimal(scope, year, apr), False{}, hm) : {M.hy_result(M.hybrid(cf, _, M.mult(scope, True{}, year), scope, year, dca, apr, p, n, c, g, o)) == M.NoFig{M.Table11{}} : M.Res}
  %Equal.sym(M.Opt, M.mult(scope, True{}, year), M.Nope{}, hn) : {M.hy_result(M.hybrid(cf, False{}, _, scope, year, dca, apr, p, n, c, g, o)) == M.NoFig{M.Table11{}} : M.Res}
  {==}

def Laws.by_year_outside_2017_to_2020_gives_no_figure_unless_the_apr_is_minimal(cf, year, dca, apr, p, n, c, g, o, ho, hm):
  Laws.by_year_without_a_multiplier_gives_no_figure_unless_the_apr_is_minimal(cf, M.Conred5{}, year, dca, apr, p, n, c, g, o, Laws.the_by_year_multiplier_is_missing_outside_2017_to_2020(year, ho), hm)

def Laws.by_year_in_conred_6_gives_no_figure_unless_the_apr_is_minimal(cf, year, dca, apr, p, n, c, g, o, hm):
  Laws.by_year_without_a_multiplier_gives_no_figure_unless_the_apr_is_minimal(cf, M.Conred6{}, year, dca, apr, p, n, c, g, o, Laws.the_by_year_multiplier_is_missing_in_conred_6(year), hm)

# Claim 17
# --------

def imp_le_trans_case(b0: Bool, +a: Nat, +b: Nat, +c: Nat, +h: {Nat.is_le(a, b) == True{} : Bool}, +hb: {Nat.is_le(b, c) == b0 : Bool}) -> {Laws.imp(Nat.is_le(b, c), Nat.is_le(a, c)) == True{} : Bool}:
  match b0:
    case True{}:
      %Equal.sym(Bool, Nat.is_le(b, c), True{}, hb) : {Laws.imp(_, Nat.is_le(a, c)) == True{} : Bool}
      N.Nat.le_trans(a, b, c, h, hb)
    case False{}:
      %Equal.sym(Bool, Nat.is_le(b, c), False{}, hb) : {Laws.imp(_, Nat.is_le(a, c)) == True{} : Bool}
      {==}

def le_b(+tac: Nat, +c: Nat, +h: {Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c)) == True{} : Bool}) -> {Nat.is_le(tac, Nat.mul(10n, c)) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_le(tac, Nat.mul(10n, c)), Nat.is_le(Nat.mul(10n, tac), Nat.mul(10n, Nat.mul(10n, c))), True{},
    Equal.sym(Bool, Nat.is_le(Nat.mul(1n+9n, tac), Nat.mul(1n+9n, Nat.mul(10n, c))), Nat.is_le(tac, Nat.mul(10n, c)), N.Nat.le_cancel_mul(9n, tac, Nat.mul(10n, c))),
    %Equal.sym(Nat, Nat.mul(10n, Nat.mul(10n, c)), Nat.mul(100n, c), N.Nat.mul_assoc(10n, 10n, c)) : {Nat.is_le(Nat.mul(10n, tac), _) == True{} : Bool}
    N.Nat.le_trans(Nat.mul(10n, tac), Nat.mul(26n, tac), Nat.mul(100n, c), mono_const(10n, 16n, tac), h))

def imp_b_case(b0: Bool, +tac: Nat, +c: Nat, +hb: {Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c)) == b0 : Bool}) -> {Laws.imp(Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c)), Nat.is_le(tac, Nat.mul(10n, c))) == True{} : Bool}:
  match b0:
    case True{}:
      %Equal.sym(Bool, Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c)), True{}, hb) : {Laws.imp(_, Nat.is_le(tac, Nat.mul(10n, c))) == True{} : Bool}
      le_b(tac, c, hb)
    case False{}:
      %Equal.sym(Bool, Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c)), False{}, hb) : {Laws.imp(_, Nat.is_le(tac, Nat.mul(10n, c))) == True{} : Bool}
      {==}

def Laws.high_on_55_and_26_is_high_on_39_and_10(c, tcc, tac):
  imp_and(Nat.is_le(Nat.mul(55n, tcc), Nat.mul(100n, c)), Nat.is_le(Nat.mul(39n, tcc), Nat.mul(100n, c)), Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c)), Nat.is_le(tac, Nat.mul(10n, c)),
    imp_le_trans_case(Nat.is_le(Nat.mul(55n, tcc), Nat.mul(100n, c)), Nat.mul(39n, tcc), Nat.mul(55n, tcc), Nat.mul(100n, c), mono_const(39n, 16n, tcc), {==}),
    imp_b_case(Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c)), tac, c, {==}))

def and3(+a: Bool, +b: Bool, +c: Bool, ha: {a == True{} : Bool}, hb: {b == True{} : Bool}, hc: {c == True{} : Bool}) -> {Bool.and(a, Bool.and(b, c)) == True{} : Bool}:
  N.Bool.and_true(a, Bool.and(b, c), ha, N.Bool.and_true(b, c, hb, hc))

def Laws.a_narrower_high_commission_test_never_finds_more(excl, dca, tied, exc, h1, h2, hh):
  and3(Laws.imp(M.dca_candidate(excl, dca), M.dca_candidate(excl, dca)),
    Laws.imp(Bool.and(Bool.not(excl), h1), Bool.and(Bool.not(excl), h2)),
    Laws.imp(Bool.and(Bool.not(excl), Bool.and(tied, Bool.not(exc))), Bool.and(Bool.not(excl), Bool.and(tied, Bool.not(exc)))),
    imp_refl(M.dca_candidate(excl, dca)),
    imp_and(Bool.not(excl), Bool.not(excl), h1, h2, imp_refl(Bool.not(excl)), hh),
    imp_refl(Bool.and(Bool.not(excl), Bool.and(tied, Bool.not(exc)))))

law und_mono:
  for +a: M.Rel
  for +b: M.Rel
  for +d1: Bool
  for +d2: Bool
  for +d3: Bool
  for +h: {Laws.rel_le(a, b) == True{} : Bool}
  {Laws.rel_le(M.undisclosed(a, d1, d2, d3), M.undisclosed(b, d1, d2, d3)) == True{} : Bool}

def und_mono(a, b, d1, d2, d3, h):
  match a b:
    case M.Rel{+x1, +y1, +z1} M.Rel{+x2, +y2, +z2}:
      and3(Laws.imp(Bool.and(x1, Bool.not(d1)), Bool.and(x2, Bool.not(d1))),
        Laws.imp(Bool.and(y1, Bool.not(d2)), Bool.and(y2, Bool.not(d2))),
        Laws.imp(Bool.and(z1, Bool.not(d3)), Bool.and(z2, Bool.not(d3))),
        imp_and(x1, x2, Bool.not(d1), Bool.not(d1), N.Bool.and_l(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h), imp_refl(Bool.not(d1))),
        imp_and(y1, y2, Bool.not(d2), Bool.not(d2), N.Bool.and_l(Laws.imp(y1, y2), Laws.imp(z1, z2), N.Bool.and_r(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h)), imp_refl(Bool.not(d2))),
        imp_and(z1, z2, Bool.not(d3), Bool.not(d3), N.Bool.and_r(Laws.imp(y1, y2), Laws.imp(z1, z2), N.Bool.and_r(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h)), imp_refl(Bool.not(d3))))

law unfair_mono:
  for +a: M.Rel
  for +b: M.Rel
  for +h: {Laws.rel_le(a, b) == True{} : Bool}
  {Laws.imp(M.unfair(a), M.unfair(b)) == True{} : Bool}

def unfair_mono(a, b, h):
  match a b:
    case M.Rel{+x1, +y1, +z1} M.Rel{+x2, +y2, +z2}:
      imp_or(x1, x2, Bool.or(y1, z1), Bool.or(y2, z2), N.Bool.and_l(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h),
        imp_or(y1, y2, z1, z2, N.Bool.and_l(Laws.imp(y1, y2), Laws.imp(z1, z2), N.Bool.and_r(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h)), N.Bool.and_r(Laws.imp(y1, y2), Laws.imp(z1, z2), N.Bool.and_r(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h))))

law dca_mono:
  for +a: M.Rel
  for +b: M.Rel
  for +h: {Laws.rel_le(a, b) == True{} : Bool}
  {Laws.imp(M.dca_of(a), M.dca_of(b)) == True{} : Bool}

def dca_mono(a, b, h):
  match a b:
    case M.Rel{+x1, +y1, +z1} M.Rel{+x2, +y2, +z2}:
      N.Bool.and_l(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h)

def Laws.a_narrower_high_commission_test_never_finds_more_loss(unfair_rebut, excl, dca, tied, exc, d_dca, d_high, d_tied, rebut, h1, h2, hh):
  imp_and(M.not_rebutted(unfair_rebut, M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied)), M.not_rebutted(unfair_rebut, M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied)),
    Bool.not(Bool.and(rebut, Bool.not(M.dca_of(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied))))),
    Bool.not(Bool.and(rebut, Bool.not(M.dca_of(M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied))))),
    imp_and(M.unfair(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied)), M.unfair(M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied)), Bool.not(unfair_rebut), Bool.not(unfair_rebut),
      unfair_mono(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied), M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied), und_mono(M.relevant(excl, h1, dca, tied, exc), M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied, Laws.a_narrower_high_commission_test_never_finds_more(excl, dca, tied, exc, h1, h2, hh))),
      imp_refl(Bool.not(unfair_rebut))),
    imp_not(Bool.and(rebut, Bool.not(M.dca_of(M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied)))), Bool.and(rebut, Bool.not(M.dca_of(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied)))),
      imp_and(rebut, rebut, Bool.not(M.dca_of(M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied))), Bool.not(M.dca_of(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied))),
        imp_refl(rebut),
        imp_not(M.dca_of(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied)), M.dca_of(M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied)),
          dca_mono(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied), M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied),
            und_mono(M.relevant(excl, h1, dca, tied, exc), M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied, Laws.a_narrower_high_commission_test_never_finds_more(excl, dca, tied, exc, h1, h2, hh)))))))

law rep_mono:
  for +every: Bool
  for +a: M.Rel
  for +b: M.Rel
  for +very: Bool
  for +h: {Laws.rel_le(a, b) == True{} : Bool}
  {Laws.imp(M.repayment(every, a, very), M.repayment(every, b, very)) == True{} : Bool}

def rep_mono(every, a, b, very, h):
  match a b:
    case M.Rel{+x1, +y1, +z1} M.Rel{+x2, +y2, +z2}:
      imp_or(every, every, Bool.and(y1, Bool.and(very, Bool.or(z1, x1))), Bool.and(y2, Bool.and(very, Bool.or(z2, x2))), imp_refl(every),
        imp_and(y1, y2, Bool.and(very, Bool.or(z1, x1)), Bool.and(very, Bool.or(z2, x2)),
          N.Bool.and_l(Laws.imp(y1, y2), Laws.imp(z1, z2), N.Bool.and_r(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h)),
          imp_and(very, very, Bool.or(z1, x1), Bool.or(z2, x2), imp_refl(very),
            imp_or(z1, z2, x1, x2, N.Bool.and_r(Laws.imp(y1, y2), Laws.imp(z1, z2), N.Bool.and_r(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h)), N.Bool.and_l(Laws.imp(x1, x2), Bool.and(Laws.imp(y1, y2), Laws.imp(z1, z2)), h)))))

def Laws.a_narrower_high_commission_test_never_calls_for_more_repayment(excl, dca, tied, exc, d_dca, d_high, d_tied, every, very, h1, h2, hh):
  rep_mono(every, M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied), M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied), very,
    und_mono(M.relevant(excl, h1, dca, tied, exc), M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied, Laws.a_narrower_high_commission_test_never_finds_more(excl, dca, tied, exc, h1, h2, hh)))

def Laws.the_55_and_26_answer_is_never_more_than_the_39_and_10_answer(unfair_rebut, excl, dca, tied, exc, d_dca, d_high, d_tied, rebut, every, very, h1, h2, redq, scope, info1, info2, c, hy, hh, hb):
  Laws.a_wider_loss_and_a_wider_remedy_never_give_less(
    M.loss(M.not_rebutted(unfair_rebut, M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied)), rebut, M.dca_of(M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied))),
    M.loss(M.not_rebutted(unfair_rebut, M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied)), rebut, M.dca_of(M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied))),
    redq,
    M.repayment(every, M.undisclosed(M.relevant(excl, h1, dca, tied, exc), d_dca, d_high, d_tied), very),
    M.repayment(every, M.undisclosed(M.relevant(excl, h2, dca, tied, exc), d_dca, d_high, d_tied), very),
    scope, info1, info2, c, hy,
    Laws.a_narrower_high_commission_test_never_finds_more_loss(unfair_rebut, excl, dca, tied, exc, d_dca, d_high, d_tied, rebut, h1, h2, hh),
    Laws.a_narrower_high_commission_test_never_calls_for_more_repayment(excl, dca, tied, exc, d_dca, d_high, d_tied, every, very, h1, h2, hh),
    hb)

# Tables and the calendar
# -----------------------

def Laws.the_leap_years():
  {==}

def Laws.the_lengths_of_the_months():
  {==}

def Laws.the_day_of_the_year():
  {==}

def Laws.months_on_from_a_date():
  {==}

def Laws.which_date_is_earlier():
  {==}

def Laws.the_compensatory_rates_for_2007_to_2010():
  {==}

def Laws.the_compensatory_rates_for_2011_to_2016():
  {==}

def Laws.the_compensatory_rates_for_2017_to_2022():
  {==}

def Laws.the_compensatory_rates_for_2023_to_2025():
  {==}

def Laws.the_compensatory_rates_for_2026_to_2028():
  {==}

def Laws.the_eight_percent_rate_is_800_every_year():
  {==}

def Laws.whole_calendar_years_are_counted_by_their_own_length():
  {==}

def Laws.the_flat_multiplier_for_conred_5_is_830():
  {==}

def Laws.the_flat_multiplier_for_conred_6_is_790():
  {==}

def Laws.table_11_for_2017():
  {==}

def Laws.table_11_for_2018():
  {==}

def Laws.table_11_for_2019():
  {==}

def Laws.table_11_for_2020():
  {==}

def Laws.table_11_has_no_row_before_2017():
  {==}

def Laws.table_11_has_no_row_after_2020():
  {==}

def Laws.table_11_has_no_row_for_2024():
  {==}

def Laws.by_year_gives_no_multiplier_for_conred_6():
  {==}

def Laws.the_adjusted_rate_without_a_discretionary_commission_arrangement(apr, m):
  {==}

def Laws.the_adjusted_rate_with_a_discretionary_commission_arrangement(apr, m, r, l):
  {==}





def Laws.outside_both_schemes_is_not_covered(a, b, c):
  {==}

def Laws.a_pre_2008_agreement_over_25_thousand_pounds_is_not_regulated_in_conred_6(b, c):
  {==}

def Laws.no_commission_is_not_covered_in_conred_5(c):
  {==}

def Laws.no_commission_is_not_covered_in_conred_6(c):
  {==}

def Laws.a_credit_above_the_limit_is_not_covered_in_conred_5():
  {==}

def Laws.a_credit_above_the_limit_is_not_covered_in_conred_6():
  {==}

def Laws.a_covered_conred_5_agreement_has_none_of_these():
  {==}

def Laws.a_covered_conred_6_agreement_has_none_of_these():
  {==}

def Laws.only_a_conred_6_agreement_can_be_not_regulated(d, credit):
  {==}

def Laws.conred_6_not_regulated_is_before_6_april_2008_and_over_25_thousand_pounds(d, credit):
  {==}

def Laws.credit_is_counted_in_whole_thousands_of_pounds(p):
  {==}

# Claims 12 and 16 (the parts proved)
# -----------------------------------

def Laws.no_days_from_a_date_to_one_no_later_than_it(tbl, s, e, h):
  %Equal.sym(Bool, M.earlier(s, e), False{}, h) : {M.between_if(_, tbl, s, e) == 0n : Nat}
  {==}

def Laws.no_payments_no_interest_units(tbl, first, r):
  {==}

def Laws.the_eight_percent_table_is_never_below_the_table_in_2007_to_2010():
  {==}

def Laws.the_eight_percent_table_is_never_below_the_table_in_2011_to_2016():
  {==}

def Laws.the_eight_percent_table_is_never_below_the_table_in_2017_to_2022():
  {==}

def Laws.the_eight_percent_table_is_never_below_the_table_in_2023_to_2028():
  {==}


# Interest (claim 12)
# -------------------

def eq_trans3(-T: Type, -a: T, -b: T, -c: T, -d: T, p: {a == b : T}, q: {b == c : T}, r: {c == d : T}) -> {a == d : T}:
  Equal.trans(T, a, c, d, Equal.trans(T, a, b, c, p, q), r)

def mm(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(Nat.mul(a, b), c) == Nat.mul(Nat.mul(a, c), b) : Nat}:
  eq_trans3(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), Nat.mul(a, Nat.mul(c, b)), Nat.mul(Nat.mul(a, c), b),
    Equal.sym(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), N.Nat.mul_assoc(a, b, c)),
    %N.Nat.mul_comm(c, b) : {Nat.mul(a, _) == Nat.mul(a, Nat.mul(c, b)) : Nat}
    {==},
    N.Nat.mul_assoc(a, c, b))

def id_split(+base: Nat, +s: Nat) -> {Nat.mul(base, s) == Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), s), 2n), Nat.mul(Nat.mod(base, 2n), s)) : Nat}:
  %N.Nat.div_mod(base, 1n) : {Nat.mul(_, s) == Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), s), 2n), Nat.mul(Nat.mod(base, 2n), s)) : Nat}
  Equal.trans(Nat, Nat.mul(Nat.add(Nat.mul(Nat.div(base, 2n), 2n), Nat.mod(base, 2n)), s), Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), 2n), s), Nat.mul(Nat.mod(base, 2n), s)), Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), s), 2n), Nat.mul(Nat.mod(base, 2n), s)),
    N.Nat.mul_add_r(Nat.mul(Nat.div(base, 2n), 2n), Nat.mod(base, 2n), s),
    %Equal.sym(Nat, Nat.mul(Nat.mul(Nat.div(base, 2n), 2n), s), Nat.mul(Nat.mul(Nat.div(base, 2n), s), 2n), mm(Nat.div(base, 2n), 2n, s)) : {Nat.add(_, Nat.mul(Nat.mod(base, 2n), s)) == Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), s), 2n), Nat.mul(Nat.mod(base, 2n), s)) : Nat}
    {==})


def mod_from(+n: Nat, +q: Nat, +r: Nat, +dp: Nat, +e: {Nat.add(Nat.mul(q, 1n+dp), r) == n : Nat}, +hr: {Nat.is_le(r, dp) == True{} : Bool}) -> {Nat.mod(n, 1n+dp) == r : Nat}:
  Equal.sym(Nat, r, Nat.mod(n, 1n+dp),
    N.Nat.add_cancel(Nat.mul(q, 1n+dp), r, Nat.mod(n, 1n+dp),
      Equal.trans(Nat, Nat.add(Nat.mul(q, 1n+dp), r), n, Nat.add(Nat.mul(q, 1n+dp), Nat.mod(n, 1n+dp)), e,
        %Equal.sym(Nat, q, Nat.div(n, 1n+dp), N.Nat.div_is(n, q, r, dp, e, hr)) : {n == Nat.add(Nat.mul(_, 1n+dp), Nat.mod(n, 1n+dp)) : Nat}
        Equal.sym(Nat, Nat.add(Nat.mul(Nat.div(n, 1n+dp), 1n+dp), Nat.mod(n, 1n+dp)), n, N.Nat.div_mod(n, dp)))))

def shift_e(+q: Nat, +a: Nat, +dp: Nat) -> {Nat.add(Nat.mul(Nat.add(q, Nat.div(a, 1n+dp)), 1n+dp), Nat.mod(a, 1n+dp)) == Nat.add(Nat.mul(q, 1n+dp), a) : Nat}:
  eq_trans3(Nat, Nat.add(Nat.mul(Nat.add(q, Nat.div(a, 1n+dp)), 1n+dp), Nat.mod(a, 1n+dp)),
    Nat.add(Nat.add(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(a, 1n+dp), 1n+dp)), Nat.mod(a, 1n+dp)),
    Nat.add(Nat.mul(q, 1n+dp), Nat.add(Nat.mul(Nat.div(a, 1n+dp), 1n+dp), Nat.mod(a, 1n+dp))),
    Nat.add(Nat.mul(q, 1n+dp), a),
    %Equal.sym(Nat, Nat.mul(Nat.add(q, Nat.div(a, 1n+dp)), 1n+dp), Nat.add(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(a, 1n+dp), 1n+dp)), N.Nat.mul_add_r(q, Nat.div(a, 1n+dp), 1n+dp)) : {Nat.add(_, Nat.mod(a, 1n+dp)) == Nat.add(Nat.add(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(a, 1n+dp), 1n+dp)), Nat.mod(a, 1n+dp)) : Nat}
    {==},
    N.Nat.add_assoc(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(a, 1n+dp), 1n+dp), Nat.mod(a, 1n+dp)),
    %Equal.sym(Nat, Nat.add(Nat.mul(Nat.div(a, 1n+dp), 1n+dp), Nat.mod(a, 1n+dp)), a, N.Nat.div_mod(a, dp)) : {Nat.add(Nat.mul(q, 1n+dp), _) == Nat.add(Nat.mul(q, 1n+dp), a) : Nat}
    {==})

def shift_div(+q: Nat, +a: Nat, +dp: Nat) -> {Nat.div(Nat.add(Nat.mul(q, 1n+dp), a), 1n+dp) == Nat.add(q, Nat.div(a, 1n+dp)) : Nat}:
  Equal.sym(Nat, Nat.add(q, Nat.div(a, 1n+dp)), Nat.div(Nat.add(Nat.mul(q, 1n+dp), a), 1n+dp),
    N.Nat.div_is(Nat.add(Nat.mul(q, 1n+dp), a), Nat.add(q, Nat.div(a, 1n+dp)), Nat.mod(a, 1n+dp), dp, shift_e(q, a, dp), N.Nat.mod_small(a, dp)))

def shift_mod(+q: Nat, +a: Nat, +dp: Nat) -> {Nat.mod(Nat.add(Nat.mul(q, 1n+dp), a), 1n+dp) == Nat.mod(a, 1n+dp) : Nat}:
  mod_from(Nat.add(Nat.mul(q, 1n+dp), a), Nat.add(q, Nat.div(a, 1n+dp)), Nat.mod(a, 1n+dp), dp, shift_e(q, a, dp), N.Nat.mod_small(a, dp))

def key_split(+x: Nat, +a: Nat, +dp: Nat) -> {Nat.add(Nat.mul(x, 2n), a) == Nat.add(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 2n), 1n+dp), Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a)) : Nat}:
  %N.Nat.div_mod(x, dp) : {Nat.add(Nat.mul(_, 2n), a) == Nat.add(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 2n), 1n+dp), Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a)) : Nat}
  eq_trans3(Nat, Nat.add(Nat.mul(Nat.add(Nat.mul(Nat.div(x, 1n+dp), 1n+dp), Nat.mod(x, 1n+dp)), 2n), a),
    Nat.add(Nat.add(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 1n+dp), 2n), Nat.mul(Nat.mod(x, 1n+dp), 2n)), a),
    Nat.add(Nat.add(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 2n), 1n+dp), Nat.mul(Nat.mod(x, 1n+dp), 2n)), a),
    Nat.add(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 2n), 1n+dp), Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a)),
    %N.Nat.mul_add_r(Nat.mul(Nat.div(x, 1n+dp), 1n+dp), Nat.mod(x, 1n+dp), 2n) : {Nat.add(Nat.mul(Nat.add(Nat.mul(Nat.div(x, 1n+dp), 1n+dp), Nat.mod(x, 1n+dp)), 2n), a) == Nat.add(_, a) : Nat}
    {==},
    %mm(Nat.div(x, 1n+dp), 1n+dp, 2n) : {Nat.add(Nat.add(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 1n+dp), 2n), Nat.mul(Nat.mod(x, 1n+dp), 2n)), a) == Nat.add(Nat.add(_, Nat.mul(Nat.mod(x, 1n+dp), 2n)), a) : Nat}
    {==},
    N.Nat.add_assoc(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 2n), 1n+dp), Nat.mul(Nat.mod(x, 1n+dp), 2n), a))

def key_div(+x: Nat, +a: Nat, +dp: Nat) -> {Nat.div(Nat.add(Nat.mul(x, 2n), a), 1n+dp) == Nat.add(Nat.mul(Nat.div(x, 1n+dp), 2n), Nat.div(Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a), 1n+dp)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.mul(x, 2n), a), Nat.add(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 2n), 1n+dp), Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a)), key_split(x, a, dp)) : {Nat.div(_, 1n+dp) == Nat.add(Nat.mul(Nat.div(x, 1n+dp), 2n), Nat.div(Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a), 1n+dp)) : Nat}
  shift_div(Nat.mul(Nat.div(x, 1n+dp), 2n), Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a), dp)

def key_mod(+x: Nat, +a: Nat, +dp: Nat) -> {Nat.mod(Nat.add(Nat.mul(x, 2n), a), 1n+dp) == Nat.mod(Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a), 1n+dp) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.mul(x, 2n), a), Nat.add(Nat.mul(Nat.mul(Nat.div(x, 1n+dp), 2n), 1n+dp), Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a)), key_split(x, a, dp)) : {Nat.mod(_, 1n+dp) == Nat.mod(Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a), 1n+dp) : Nat}
  shift_mod(Nat.mul(Nat.div(x, 1n+dp), 2n), Nat.add(Nat.mul(Nat.mod(x, 1n+dp), 2n), a), dp)

law lo_exact:
  for +steps: Nat
  for +base: Nat
  for +sent: Nat
  for +dp: Nat
  {M.left_over(steps, base, sent, 1n+dp) == Nat.mod(Nat.mul(base, sent), 1n+dp) : Nat}

def lo_exact(steps, base, sent, dp):
  match steps:
    case 0n:
      {==}
    case 1n+k:
      %Equal.sym(Nat, M.left_over(k, Nat.div(base, 2n), sent, 1n+dp), Nat.mod(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), lo_exact(k, Nat.div(base, 2n), sent, dp)) : {Nat.mod(Nat.add(Nat.mul(_, 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp) == Nat.mod(Nat.mul(base, sent), 1n+dp) : Nat}
      Equal.trans(Nat, Nat.mod(Nat.add(Nat.mul(Nat.mod(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp),
        Nat.mod(Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), sent), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp), Nat.mod(Nat.mul(base, sent), 1n+dp),
        Equal.sym(Nat, Nat.mod(Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), sent), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp), Nat.mod(Nat.add(Nat.mul(Nat.mod(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp), key_mod(Nat.mul(Nat.div(base, 2n), sent), Nat.mul(Nat.mod(base, 2n), sent), dp)),
        %Equal.sym(Nat, Nat.mul(base, sent), Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), sent), 2n), Nat.mul(Nat.mod(base, 2n), sent)), id_split(base, sent)) : {Nat.mod(Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), sent), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp) == Nat.mod(_, 1n+dp) : Nat}
        {==})

law to_exact:
  for +steps: Nat
  for +base: Nat
  for +sent: Nat
  for +dp: Nat
  {M.times_over(steps, base, sent, 1n+dp) == Nat.div(Nat.mul(base, sent), 1n+dp) : Nat}

def to_exact(steps, base, sent, dp):
  match steps:
    case 0n:
      {==}
    case 1n+k:
      %Equal.sym(Nat, M.times_over(k, Nat.div(base, 2n), sent, 1n+dp), Nat.div(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), to_exact(k, Nat.div(base, 2n), sent, dp)) : {Nat.add(Nat.mul(_, 2n), Nat.div(Nat.add(Nat.mul(M.left_over(k, Nat.div(base, 2n), sent, 1n+dp), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp)) == Nat.div(Nat.mul(base, sent), 1n+dp) : Nat}
      %Equal.sym(Nat, M.left_over(k, Nat.div(base, 2n), sent, 1n+dp), Nat.mod(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), lo_exact(k, Nat.div(base, 2n), sent, dp)) : {Nat.add(Nat.mul(Nat.div(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), 2n), Nat.div(Nat.add(Nat.mul(_, 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp)) == Nat.div(Nat.mul(base, sent), 1n+dp) : Nat}
      Equal.trans(Nat, Nat.add(Nat.mul(Nat.div(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), 2n), Nat.div(Nat.add(Nat.mul(Nat.mod(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp)),
        Nat.div(Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), sent), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp), Nat.div(Nat.mul(base, sent), 1n+dp),
        Equal.sym(Nat, Nat.div(Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), sent), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp), Nat.add(Nat.mul(Nat.div(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), 2n), Nat.div(Nat.add(Nat.mul(Nat.mod(Nat.mul(Nat.div(base, 2n), sent), 1n+dp), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp)), key_div(Nat.mul(Nat.div(base, 2n), sent), Nat.mul(Nat.mod(base, 2n), sent), dp)),
        %Equal.sym(Nat, Nat.mul(base, sent), Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), sent), 2n), Nat.mul(Nat.mod(base, 2n), sent)), id_split(base, sent)) : {Nat.div(Nat.add(Nat.mul(Nat.mul(Nat.div(base, 2n), sent), 2n), Nat.mul(Nat.mod(base, 2n), sent)), 1n+dp) == Nat.div(_, 1n+dp) : Nat}
        {==})

def small_div(+a: Nat, +dp: Nat, h: {Nat.is_le(a, dp) == True{} : Bool}) -> {Nat.div(a, 1n+dp) == 0n : Nat}:
  Equal.sym(Nat, 0n, Nat.div(a, 1n+dp), N.Nat.div_is(a, 0n, a, dp, {==}, h))

def half_case(b: Bool, +r: Nat, +kp: Nat, +hr: {Nat.is_le(r, Nat.add(kp, 1n+kp)) == True{} : Bool}, +hb: {Nat.is_le(1n+kp, r) == b : Bool}) -> {Nat.div(Nat.add(r, 1n+kp), 1n+Nat.add(kp, 1n+kp)) == M.bump(b) : Nat}:
  match b:
    case False{}:
      small_div(Nat.add(r, 1n+kp), Nat.add(kp, 1n+kp),
        N.Nat.add_le_add(r, kp, 1n+kp, 1n+kp,
          Equal.trans(Bool, Nat.is_le(r, kp), Nat.is_lt(r, 1n+kp), True{},
            Equal.trans(Bool, Nat.is_le(r, kp), Nat.is_le(1n+r, 1n+kp), Nat.is_lt(r, 1n+kp), {==}, N.Nat.lt_is_succ_le(r, 1n+kp)),
            N.Nat.not_le_gives_lt(r, 1n+kp, hb)),
          N.Nat.le_refl(1n+kp)))
    case True{}:
      Equal.sym(Nat, 1n, Nat.div(Nat.add(r, 1n+kp), 1n+Nat.add(kp, 1n+kp)),
        N.Nat.div_is(Nat.add(r, 1n+kp), 1n, Nat.sub(r, 1n+kp), Nat.add(kp, 1n+kp),
          eq_trans3(Nat, Nat.add(Nat.mul(1n, 1n+Nat.add(kp, 1n+kp)), Nat.sub(r, 1n+kp)), Nat.add(Nat.add(1n+kp, 1n+kp), Nat.sub(r, 1n+kp)), Nat.add(Nat.add(1n+kp, Nat.sub(r, 1n+kp)), 1n+kp), Nat.add(r, 1n+kp),
            %Equal.sym(Nat, Nat.add(1n+Nat.add(kp, 1n+kp), 0n), 1n+Nat.add(kp, 1n+kp), N.Nat.add_zero_r(1n+Nat.add(kp, 1n+kp))) : {Nat.add(_, Nat.sub(r, 1n+kp)) == Nat.add(Nat.add(1n+kp, 1n+kp), Nat.sub(r, 1n+kp)) : Nat}
            {==},
            Equal.sym(Nat, Nat.add(Nat.add(1n+kp, Nat.sub(r, 1n+kp)), 1n+kp), Nat.add(Nat.add(1n+kp, 1n+kp), Nat.sub(r, 1n+kp)), N.Nat.add_right_swap(1n+kp, Nat.sub(r, 1n+kp), 1n+kp)),
            %N.Nat.add_then_sub(r, 1n+kp, hb) : {Nat.add(Nat.add(1n+kp, Nat.sub(r, 1n+kp)), 1n+kp) == Nat.add(_, 1n+kp) : Nat}
            {==}),
          N.Nat.le_trans(Nat.sub(r, 1n+kp), r, Nat.add(kp, 1n+kp), N.Nat.sub_le(r, 1n+kp), hr)))

def ex_arg(+x: Nat, +kp: Nat) -> {Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp)) == Nat.add(x, 1n+kp) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp)), Nat.add(Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.mod(x, 1n+Nat.add(kp, 1n+kp))), 1n+kp), Nat.add(x, 1n+kp),
    Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.mod(x, 1n+Nat.add(kp, 1n+kp))), 1n+kp), Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp)), N.Nat.add_assoc(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp)),
    %N.Nat.div_mod(x, Nat.add(kp, 1n+kp)) : {Nat.add(Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.mod(x, 1n+Nat.add(kp, 1n+kp))), 1n+kp) == Nat.add(_, 1n+kp) : Nat}
    {==})

def round_up(+x: Nat, +kp: Nat) -> {Nat.add(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), M.bump(Nat.is_le(1n+kp, Nat.mod(x, 1n+Nat.add(kp, 1n+kp))))) == Nat.div(Nat.add(x, 1n+kp), 1n+Nat.add(kp, 1n+kp)) : Nat}:
  eq_trans3(Nat, Nat.add(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), M.bump(Nat.is_le(1n+kp, Nat.mod(x, 1n+Nat.add(kp, 1n+kp))))), Nat.add(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), Nat.div(Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp), 1n+Nat.add(kp, 1n+kp))), Nat.div(Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.div(Nat.add(x, 1n+kp), 1n+Nat.add(kp, 1n+kp)),
    %(half_case(Nat.is_le(1n+kp, Nat.mod(x, 1n+Nat.add(kp, 1n+kp))), Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), kp, N.Nat.mod_small(x, Nat.add(kp, 1n+kp)), {==})) : {Nat.add(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), _) == Nat.add(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), Nat.div(Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp), 1n+Nat.add(kp, 1n+kp))) : Nat}
    {==},
    Equal.sym(Nat, Nat.div(Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), Nat.div(Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp), 1n+Nat.add(kp, 1n+kp))), shift_div(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp), Nat.add(kp, 1n+kp))),
    %ex_arg(x, kp) : {Nat.div(Nat.add(Nat.mul(Nat.div(x, 1n+Nat.add(kp, 1n+kp)), 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mod(x, 1n+Nat.add(kp, 1n+kp)), 1n+kp)), 1n+Nat.add(kp, 1n+kp)) == Nat.div(_, 1n+Nat.add(kp, 1n+kp)) : Nat}
    {==})

law interest_exact:
  for +st: Nat
  for +p: Nat
  for +g: Nat
  for +kp: Nat
  {M.interest_div(st, 1n+kp, p, g) == Nat.div(Nat.add(Nat.mul(p, Nat.mul(2n, g)), 1n+kp), Nat.add(1n+kp, 1n+kp)) : Nat}

def interest_exact(st, p, g, kp):
  %Equal.sym(Nat, M.times_over(st, p, Nat.mul(2n, g), 1n+Nat.add(kp, 1n+kp)), Nat.div(Nat.mul(p, Nat.mul(2n, g)), 1n+Nat.add(kp, 1n+kp)), to_exact(st, p, Nat.mul(2n, g), Nat.add(kp, 1n+kp))) : {Nat.add(_, M.bump(Nat.is_le(1n+kp, M.left_over(st, p, Nat.mul(2n, g), 1n+Nat.add(kp, 1n+kp))))) == Nat.div(Nat.add(Nat.mul(p, Nat.mul(2n, g)), 1n+kp), 1n+Nat.add(kp, 1n+kp)) : Nat}
  %Equal.sym(Nat, M.left_over(st, p, Nat.mul(2n, g), 1n+Nat.add(kp, 1n+kp)), Nat.mod(Nat.mul(p, Nat.mul(2n, g)), 1n+Nat.add(kp, 1n+kp)), lo_exact(st, p, Nat.mul(2n, g), Nat.add(kp, 1n+kp))) : {Nat.add(Nat.div(Nat.mul(p, Nat.mul(2n, g)), 1n+Nat.add(kp, 1n+kp)), M.bump(Nat.is_le(1n+kp, _))) == Nat.div(Nat.add(Nat.mul(p, Nat.mul(2n, g)), 1n+kp), 1n+Nat.add(kp, 1n+kp)) : Nat}
  round_up(Nat.mul(p, Nat.mul(2n, g)), kp)


def Laws.interest_is_the_rounded_half_up_quotient(p, g, st, kp):
  interest_exact(st, p, g, kp)

def Laws.interest_on_nothing_is_nothing(g, st, kp):
  %Equal.sym(Nat, M.interest_div(st, 1n+kp, 0n, g), Nat.div(Nat.add(Nat.mul(0n, Nat.mul(2n, g)), 1n+kp), Nat.add(1n+kp, 1n+kp)), interest_exact(st, 0n, g, kp)) : {_ == 0n : Nat}
  small_div(Nat.add(0n, 1n+kp), Nat.add(kp, 1n+kp), N.Nat.le_add_left(1n+kp, kp, 1n+kp, N.Nat.le_refl(1n+kp)))

def Laws.interest_for_no_days_is_nothing(p, st, kp):
  %Equal.sym(Nat, M.interest_div(st, 1n+kp, p, 0n), Nat.div(Nat.add(Nat.mul(p, Nat.mul(2n, 0n)), 1n+kp), Nat.add(1n+kp, 1n+kp)), interest_exact(st, p, 0n, kp)) : {_ == 0n : Nat}
  %Equal.sym(Nat, Nat.mul(p, 0n), 0n, N.Nat.mul_zero_r(p)) : {Nat.div(Nat.add(_, 1n+kp), Nat.add(1n+kp, 1n+kp)) == 0n : Nat}
  small_div(Nat.add(0n, 1n+kp), Nat.add(kp, 1n+kp), N.Nat.le_add_left(1n+kp, kp, 1n+kp, N.Nat.le_refl(1n+kp)))

def le_mul_r(+a: Nat, +b: Nat, +c: Nat, h: {Nat.is_le(a, b) == True{} : Bool}) -> {Nat.is_le(Nat.mul(a, c), Nat.mul(b, c)) == True{} : Bool}:
  %N.Nat.add_then_sub(b, a, h) : {Nat.is_le(Nat.mul(a, c), Nat.mul(_, c)) == True{} : Bool}
  mono_const(a, Nat.sub(b, a), c)

def le_mul_l(+a: Nat, +b: Nat, +c: Nat, h: {Nat.is_le(a, b) == True{} : Bool}) -> {Nat.is_le(Nat.mul(c, a), Nat.mul(c, b)) == True{} : Bool}:
  %Equal.sym(Nat, Nat.mul(c, a), Nat.mul(a, c), N.Nat.mul_comm(c, a)) : {Nat.is_le(_, Nat.mul(c, b)) == True{} : Bool}
  %Equal.sym(Nat, Nat.mul(c, b), Nat.mul(b, c), N.Nat.mul_comm(c, b)) : {Nat.is_le(Nat.mul(a, c), _) == True{} : Bool}
  le_mul_r(a, b, c, h)

def mul_mono(+a: Nat, +b: Nat, +c: Nat, +d: Nat, ha: {Nat.is_le(a, b) == True{} : Bool}, hd: {Nat.is_le(c, d) == True{} : Bool}) -> {Nat.is_le(Nat.mul(a, c), Nat.mul(b, d)) == True{} : Bool}:
  N.Nat.le_trans(Nat.mul(a, c), Nat.mul(b, c), Nat.mul(b, d), le_mul_r(a, b, c, ha), le_mul_l(c, d, b, hd))

def twice_mono(+g1: Nat, +g2: Nat, +h: {Nat.is_le(g1, g2) == True{} : Bool}) -> {Nat.is_le(Nat.mul(2n, g1), Nat.mul(2n, g2)) == True{} : Bool}:
  N.Nat.add_le_add(g1, g2, Nat.add(g1, 0n), Nat.add(g2, 0n), h, N.Nat.add_le_add(g1, g2, 0n, 0n, h, {==}))

def Laws.interest_is_never_less_for_a_larger_loan_or_more_days(p1, p2, g1, g2, st, kp, hp, hg):
  %Equal.sym(Nat, M.interest_div(st, 1n+kp, p1, g1), Nat.div(Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), 1n+kp), Nat.add(1n+kp, 1n+kp)), interest_exact(st, p1, g1, kp)) : {Nat.is_le(_, M.interest_div(st, 1n+kp, p2, g2)) == True{} : Bool}
  %Equal.sym(Nat, M.interest_div(st, 1n+kp, p2, g2), Nat.div(Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), 1n+kp), Nat.add(1n+kp, 1n+kp)), interest_exact(st, p2, g2, kp)) : {Nat.is_le(Nat.div(Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), 1n+kp), Nat.add(1n+kp, 1n+kp)), _) == True{} : Bool}
  Nat.div_mono(Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), 1n+kp), Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), 1n+kp), Nat.add(kp, 1n+kp),
    N.Nat.add_le_add(Nat.mul(p1, Nat.mul(2n, g1)), Nat.mul(p2, Nat.mul(2n, g2)), 1n+kp, 1n+kp, mul_mono(p1, p2, Nat.mul(2n, g1), Nat.mul(2n, g2), hp, twice_mono(g1, g2, hg)), N.Nat.le_refl(1n+kp)))


def Laws.the_models_interest_is_never_less_for_a_larger_loan_or_more_days(cf, p1, p2, g1, g2, hp, hg):
  match cf:
    case M.Cfg{steps, kp, d, b, bits}:
      Laws.interest_is_never_less_for_a_larger_loan_or_more_days(p1, p2, g1, g2, steps, kp, hp, hg)


# Claim 16: the tables
# --------------------

def Laws.the_eight_percent_table_is_no_lower_than_the_table():
  {==}

def head_ge(+a: +List<Nat>, +b: +List<Nat>, h: {Laws.tbl_ge(a, b) == True{} : Bool}) -> {Nat.is_le(M.head(b), M.head(a)) == True{} : Bool}:
  match a:
    case Nil{}:
      match b:
        case Nil{}:
          {==}
        case y <> ys:
          N.Bool.and_l(Nat.is_le(y, 0n), Laws.all_zero(ys), h)
    case x <> xs:
      match b:
        case Nil{}:
          N.Nat.zero_le(x)
        case y <> ys:
          N.Bool.and_l(Nat.is_le(y, x), Laws.tbl_ge(xs, ys), h)

def tbl_ge_nil(+a: +List<Nat>) -> {Laws.tbl_ge(a, Nil{}) == True{} : Bool}:
  match a:
    case Nil{}:
      {==}
    case x <> xs:
      {==}

def tail_ge(+a: +List<Nat>, +b: +List<Nat>, h: {Laws.tbl_ge(a, b) == True{} : Bool}) -> {Laws.tbl_ge(M.tail(a), M.tail(b)) == True{} : Bool}:
  match a:
    case Nil{}:
      match b:
        case Nil{}:
          {==}
        case y <> ys:
          match ys:
            case Nil{}:
              {==}
            case z <> zs:
              N.Bool.and_r(Nat.is_le(y, 0n), Laws.all_zero(z <> zs), h)
    case x <> xs:
      match b:
        case Nil{}:
          tbl_ge_nil(xs)
        case y <> ys:
          N.Bool.and_r(Nat.is_le(y, x), Laws.tbl_ge(xs, ys), h)


# between and the payments over-paid are no less under a table no lower
law skip_ge:
  for +n: Nat
  for +a: +List<Nat>
  for +b: +List<Nat>
  for +h: {Laws.tbl_ge(a, b) == True{} : Bool}
  {Laws.tbl_ge(M.skip(n, a), M.skip(n, b)) == True{} : Bool}

def skip_ge(n, a, b, h):
  match n:
    case 0n:
      h
    case 1n+j:
      skip_ge(j, M.tail(a), M.tail(b), tail_ge(a, b, h))

law segment_ge:
  for +r1: Nat
  for +r2: Nat
  for +days: Nat
  for +lp: Bool
  for +h: {Nat.is_le(r2, r1) == True{} : Bool}
  {Nat.is_le(M.segment(r2, days, lp), M.segment(r1, days, lp)) == True{} : Bool}

def segment_ge(r1, r2, days, lp, h):
  le_mul_r(Nat.mul(r2, days), Nat.mul(r1, days), M.factor(lp), le_mul_r(r2, r1, days, h))

law walk_ge:
  for +steps: Nat
  for +a: +List<Nat>
  for +b: +List<Nat>
  for +y: Nat
  for +os: Nat
  for +oe: Nat
  for +h: {Laws.tbl_ge(a, b) == True{} : Bool}
  {Nat.is_le(M.walk(steps, b, y, os, oe), M.walk(steps, a, y, os, oe)) == True{} : Bool}

def walk_ge(steps, a, b, y, os, oe, h):
  match steps:
    case 0n:
      segment_ge(M.head(a), M.head(b), Nat.sub(oe, os), M.leap(y), head_ge(a, b, h))
    case 1n+k:
      N.Nat.add_le_add(M.segment(M.head(b), Nat.add(Nat.sub(M.year_length(M.leap(y)), os), 1n), M.leap(y)), M.segment(M.head(a), Nat.add(Nat.sub(M.year_length(M.leap(y)), os), 1n), M.leap(y)),
        M.walk(k, M.tail(b), 1n+y, 1n, oe), M.walk(k, M.tail(a), 1n+y, 1n, oe),
        segment_ge(M.head(a), M.head(b), Nat.add(Nat.sub(M.year_length(M.leap(y)), os), 1n), M.leap(y), head_ge(a, b, h)),
        walk_ge(k, M.tail(a), M.tail(b), 1n+y, 1n, oe, tail_ge(a, b, h)))

law between_if_ge:
  for +lt: Bool
  for +a: +List<Nat>
  for +b: +List<Nat>
  for +s: M.Date
  for +e: M.Date
  for +h: {Laws.tbl_ge(a, b) == True{} : Bool}
  {Nat.is_le(M.between_if(lt, b, s, e), M.between_if(lt, a, s, e)) == True{} : Bool}

def between_if_ge(lt, a, b, s, e, h):
  match lt:
    case False{}:
      {==}
    case True{}:
      match s e:
        case M.Date{+ys, ms, ds} M.Date{+ye, me, de}:
          walk_ge(Nat.sub(ye, ys), M.skip(Nat.sub(ys, 2007n), a), M.skip(Nat.sub(ys, 2007n), b), ys, M.ordinal(M.Date{ys, ms, ds}), M.ordinal(M.Date{ye, me, de}), skip_ge(Nat.sub(ys, 2007n), a, b, h))

law between_ge:
  for +a: +List<Nat>
  for +b: +List<Nat>
  for +s: M.Date
  for +e: M.Date
  for +h: {Laws.tbl_ge(a, b) == True{} : Bool}
  {Nat.is_le(M.between(b, s, e), M.between(a, s, e)) == True{} : Bool}

def between_ge(a, b, s, e, h):
  between_if_ge(M.earlier(s, e), a, b, s, e, h)

law over_ge:
  for +n: Nat
  for +a: +List<Nat>
  for +b: +List<Nat>
  for +first: M.Date
  for +r: M.Date
  for +h: {Laws.tbl_ge(a, b) == True{} : Bool}
  {Nat.is_le(M.over_payments(n, b, first, r), M.over_payments(n, a, first, r)) == True{} : Bool}

def over_ge(n, a, b, first, r, h):
  match n:
    case 0n:
      {==}
    case 1n+j:
      N.Nat.add_le_add(M.between(b, M.add_months(first, j), r), M.between(a, M.add_months(first, j), r), M.over_payments(j, b, first, r), M.over_payments(j, a, first, r),
        between_ge(a, b, M.add_months(first, j), r, h), over_ge(j, a, b, first, r, h))


# Claim 16: the figures
# ---------------------

def le_min_case(bb: Bool, +a: Nat, +b: Nat, +z: Nat, ha: {Nat.is_le(z, a) == True{} : Bool}, hb: {Nat.is_le(z, b) == True{} : Bool}, +hc: {Nat.is_le(a, b) == bb : Bool}) -> {Nat.is_le(z, Nat.min(a, b)) == True{} : Bool}:
  match bb:
    case True{}:
      %Equal.sym(Nat, Nat.min(a, b), a, N.Nat.min_when_le(a, b, hc)) : {Nat.is_le(z, _) == True{} : Bool}
      ha
    case False{}:
      %Equal.sym(Nat, Nat.min(a, b), b, N.Nat.min_when_ge(a, b, N.Nat.lt_to_le(b, a, N.Nat.not_le_gives_lt(b, a, hc)))) : {Nat.is_le(z, _) == True{} : Bool}
      hb

def le_min(+a: Nat, +b: Nat, +z: Nat, ha: {Nat.is_le(z, a) == True{} : Bool}, hb: {Nat.is_le(z, b) == True{} : Bool}) -> {Nat.is_le(z, Nat.min(a, b)) == True{} : Bool}:
  le_min_case(Nat.is_le(a, b), a, b, z, ha, hb, {==})

def min_mono2(+x1: Nat, +x2: Nat, +y1: Nat, +y2: Nat, hx: {Nat.is_le(x1, x2) == True{} : Bool}, hy: {Nat.is_le(y1, y2) == True{} : Bool}) -> {Nat.is_le(Nat.min(x1, y1), Nat.min(x2, y2)) == True{} : Bool}:
  le_min(x2, y2, Nat.min(x1, y1), N.Nat.le_trans(Nat.min(x1, y1), x1, x2, N.Nat.min_le_l(x1, y1), hx), N.Nat.le_trans(Nat.min(x1, y1), y1, y2, N.Nat.min_le_r(x1, y1), hy))

law lessen_mono:
  for +m1: Nat
  for +m2: Nat
  for +c1: M.Opt
  for +c2: M.Opt
  for +hm: {Nat.is_le(m1, m2) == True{} : Bool}
  for +ho: {Laws.opt_le(c1, c2) == True{} : Bool}
  {Nat.is_le(M.lessen(m1, c1), M.lessen(m2, c2)) == True{} : Bool}

def lessen_mono(m1, m2, c1, c2, hm, ho):
  match c1 c2:
    case M.Nope{} M.Nope{}:
      hm
    case M.Nope{} M.Has{y}:
      absurd_ft({Nat.is_le(M.lessen(m1, M.Nope{}), M.lessen(m2, M.Has{y})) == True{} : Bool}, ho)
    case M.Has{x} M.Nope{}:
      absurd_ft({Nat.is_le(M.lessen(m1, M.Has{x}), M.lessen(m2, M.Nope{})) == True{} : Bool}, ho)
    case M.Has{x} M.Has{y}:
      min_mono2(m1, m2, x, y, hm, ho)

law half_mono:
  for +c1: Nat
  for +c2: Nat
  for +d1: Nat
  for +d2: Nat
  for hc: {Nat.is_le(c1, c2) == True{} : Bool}
  for hd: {Nat.is_le(d1, d2) == True{} : Bool}
  {Nat.is_le(Nat.div(Nat.add(Nat.add(c1, d1), 1n), 2n), Nat.div(Nat.add(Nat.add(c2, d2), 1n), 2n)) == True{} : Bool}

def half_mono(c1, c2, d1, d2, hc, hd):
  Nat.div_mono(Nat.add(Nat.add(c1, d1), 1n), Nat.add(Nat.add(c2, d2), 1n), 1n,
    N.Nat.add_le_add(Nat.add(c1, d1), Nat.add(c2, d2), 1n, 1n, N.Nat.add_le_add(c1, c2, d1, d2, hc, hd), N.Nat.le_refl(1n)))

law ninety_mono:
  for +c1: Nat
  for +c2: Nat
  for h: {Nat.is_le(c1, c2) == True{} : Bool}
  {Nat.is_le(Nat.div(Nat.add(Nat.mul(9n, c1), 5n), 10n), Nat.div(Nat.add(Nat.mul(9n, c2), 5n), 10n)) == True{} : Bool}

def ninety_mono(c1, c2, h):
  Nat.div_mono(Nat.add(Nat.mul(9n, c1), 5n), Nat.add(Nat.mul(9n, c2), 5n), 9n,
    N.Nat.add_le_add(Nat.mul(9n, c1), Nat.mul(9n, c2), 5n, 5n, le_mul_l(c1, c2, 9n, h), N.Nat.le_refl(5n)))

def Laws.the_hybrid_figure_never_falls_when_the_interest_figures_rise(a, b, d1, d2, k1, k2, c1, c2, o1, o2, hd, hk, hc, ho):
  lessen_mono(Nat.min(Nat.div(Nat.add(Nat.add(c1, d1), 1n), 2n), Nat.min(Nat.div(Nat.add(Nat.mul(9n, c1), 5n), 10n), k1)), Nat.min(Nat.div(Nat.add(Nat.add(c2, d2), 1n), 2n), Nat.min(Nat.div(Nat.add(Nat.mul(9n, c2), 5n), 10n), k2)), o1, o2,
    min_mono2(Nat.div(Nat.add(Nat.add(c1, d1), 1n), 2n), Nat.div(Nat.add(Nat.add(c2, d2), 1n), 2n), Nat.min(Nat.div(Nat.add(Nat.mul(9n, c1), 5n), 10n), k1), Nat.min(Nat.div(Nat.add(Nat.mul(9n, c2), 5n), 10n), k2),
      half_mono(c1, c2, d1, d2, hc, hd),
      min_mono2(Nat.div(Nat.add(Nat.mul(9n, c1), 5n), 10n), Nat.div(Nat.add(Nat.mul(9n, c2), 5n), 10n), k1, k2, ninety_mono(c1, c2, hc), hk)),
    ho)

def Laws.the_shortfall_never_falls_with_more_days_of_interest(cf, n, diff, g1, g2, hg):
  N.Nat.add_le_add(Nat.mul(n, diff), Nat.mul(n, diff), M.interest(cf, diff, g1), M.interest(cf, diff, g2), N.Nat.le_refl(Nat.mul(n, diff)),
    Laws.the_models_interest_is_never_less_for_a_larger_loan_or_more_days(cf, diff, diff, g1, g2, N.Nat.le_refl(diff), hg))

def Laws.the_commission_repayment_never_falls_with_more_days_of_interest(cf, comm, g1, g2, hg):
  N.Nat.add_le_add(comm, comm, M.interest(cf, comm, g1), M.interest(cf, comm, g2), N.Nat.le_refl(comm),
    Laws.the_models_interest_is_never_less_for_a_larger_loan_or_more_days(cf, comm, comm, g1, g2, N.Nat.le_refl(comm), hg))

def Laws.cap_3_never_falls_with_more_days_of_interest(cf, paid, tac, g1, g2, hg):
  match paid:
    case M.Nope{}:
      {==}
    case M.Has{t}:
      N.Nat.add_le_add(Nat.sub(t, tac), Nat.sub(t, tac), M.interest(cf, Nat.sub(t, tac), g1), M.interest(cf, Nat.sub(t, tac), g2), N.Nat.le_refl(Nat.sub(t, tac)),
        Laws.the_models_interest_is_never_less_for_a_larger_loan_or_more_days(cf, Nat.sub(t, tac), Nat.sub(t, tac), g1, g2, N.Nat.le_refl(Nat.sub(t, tac)), hg))


def Laws.the_hybrid_figures_never_fall_when_c_cap_3_and_the_days_of_interest_rise(cf, a, b, e, n, c1, c2, g1, g2, o1, o2, hc, hg, ho):
  Laws.the_hybrid_figure_never_falls_when_the_interest_figures_rise(a, b, M.shortfall(cf, n, Nat.sub(a, b), g1), M.shortfall(cf, n, Nat.sub(a, b), g2), M.shortfall(cf, n, Nat.sub(a, e), g1), M.shortfall(cf, n, Nat.sub(a, e), g2), c1, c2, o1, o2,
    Laws.the_shortfall_never_falls_with_more_days_of_interest(cf, n, Nat.sub(a, b), g1, g2, hg),
    Laws.the_shortfall_never_falls_with_more_days_of_interest(cf, n, Nat.sub(a, e), g1, g2, hg), hc, ho)


def Laws.the_eight_percent_table_gives_no_fewer_units_between_two_dates(s, e):
  between_ge(M.rates_eight(), M.rates(), s, e, Laws.the_eight_percent_table_is_no_lower_than_the_table())

def Laws.the_eight_percent_table_gives_no_fewer_units_over_all_the_payments(n, first, r):
  over_ge(n, M.rates_eight(), M.rates(), first, r, Laws.the_eight_percent_table_is_no_lower_than_the_table())

def Laws.the_hybrid_step_never_falls_when_the_interest_inputs_rise(cf, minimal, mo, scope, year, dca, apr, p, n, c1, c2, g1, g2, o1, o2, hc, hg, ho):
  match minimal:
    case True{}:
      {==}
    case False{}:
      match mo:
        case M.Nope{}:
          {==}
        case M.Has{m}:
          Laws.the_hybrid_figures_never_fall_when_c_cap_3_and_the_days_of_interest_rise(cf, M.payment(cf, p, Nat.mul(apr, 1000n), n), M.payment(cf, p, M.adjusted(dca, apr, m), n), M.payment(cf, p, Nat.mul(M.p5(scope, year), 1000n), n), n, c1, c2, g1, g2, o1, o2, hc, hg, ho)

# Stages of the answer, with a larger C and a larger hybrid outcome

def hy_res_mono(+h1: M.Hy, +h2: M.Hy, +hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least(M.hy_result(h2), M.hy_result(h1)) == True{} : Bool}:
  match h1 h2:
    case M.HyNone{} M.HyNone{}:
      {==}
    case M.HyNone{} M.HyMin{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyMin{}), M.hy_result(M.HyNone{})) == True{} : Bool}, hh)
    case M.HyNone{} M.HyNo11{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyNo11{}), M.hy_result(M.HyNone{})) == True{} : Bool}, hh)
    case M.HyNone{} M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}), M.hy_result(M.HyNone{})) == True{} : Bool}, hh)
    case M.HyMin{} M.HyNone{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyNone{}), M.hy_result(M.HyMin{})) == True{} : Bool}, hh)
    case M.HyMin{} M.HyMin{}:
      {==}
    case M.HyMin{} M.HyNo11{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyNo11{}), M.hy_result(M.HyMin{})) == True{} : Bool}, hh)
    case M.HyMin{} M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}), M.hy_result(M.HyMin{})) == True{} : Bool}, hh)
    case M.HyNo11{} M.HyNone{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyNone{}), M.hy_result(M.HyNo11{})) == True{} : Bool}, hh)
    case M.HyNo11{} M.HyMin{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyMin{}), M.hy_result(M.HyNo11{})) == True{} : Bool}, hh)
    case M.HyNo11{} M.HyNo11{}:
      {==}
    case M.HyNo11{} M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}), M.hy_result(M.HyNo11{})) == True{} : Bool}, hh)
    case M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1} M.HyNone{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyNone{}), M.hy_result(M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1})) == True{} : Bool}, hh)
    case M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1} M.HyMin{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyMin{}), M.hy_result(M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1})) == True{} : Bool}, hh)
    case M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1} M.HyNo11{}:
      absurd_ft({Laws.at_least(M.hy_result(M.HyNo11{}), M.hy_result(M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1})) == True{} : Bool}, hh)
    case M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1} M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}:
      hh

def after_f_mono(+crr: Bool, +scope: M.Scheme, +info: M.Info, +c1: Nat, +c2: Nat, +h1: M.Hy, +h2: M.Hy, hc: {Nat.is_le(c1, c2) == True{} : Bool}, hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least(M.res_of(M.after_f(crr, scope, info, c2, h2)), M.res_of(M.after_f(crr, scope, info, c1, h1))) == True{} : Bool}:
  match crr:
    case True{}:
      hc
    case False{}:
      hy_res_mono(h1, h2, hh)

def after_e_mono(+loss: Bool, +scope: M.Scheme, +redq: Bool, +info: M.Info, +crr: Bool, +c1: Nat, +c2: Nat, +h1: M.Hy, +h2: M.Hy, hc: {Nat.is_le(c1, c2) == True{} : Bool}, hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least(M.res_of(M.after_e(loss, scope, redq, info, crr, c2, h2)), M.res_of(M.after_e(loss, scope, redq, info, crr, c1, h1))) == True{} : Bool}:
  match loss:
    case False{}:
      {==}
    case True{}:
      match redq:
        case True{}:
          {==}
        case False{}:
          after_f_mono(crr, scope, info, c1, c2, h1, h2, hc, hh)

def after_d_mono(+scope: M.Scheme, +redq: Bool, +info: M.Info, +crr: Bool, +c1: Nat, +c2: Nat, +h1: M.Hy, +h2: M.Hy, hc: {Nat.is_le(c1, c2) == True{} : Bool}, hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least(M.res_of(M.after_d(scope, redq, info, crr, c2, h2)), M.res_of(M.after_d(scope, redq, info, crr, c1, h1))) == True{} : Bool}:
  match info:
    case M.Info{high, very, rel, und, unfair, loss}:
      after_e_mono(loss, scope, redq, M.Info{high, very, rel, und, unfair, loss}, crr, c1, c2, h1, h2, hc, hh)

def after_b_mono(+scope: M.Scheme, +nc: M.Nc, +liabq: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c1: Nat, +c2: Nat, +h1: M.Hy, +h2: M.Hy, hc: {Nat.is_le(c1, c2) == True{} : Bool}, hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least(M.res_of(M.after_b(scope, nc, liabq, redq, info, crr, c2, h2)), M.res_of(M.after_b(scope, nc, liabq, redq, info, crr, c1, h1))) == True{} : Bool}:
  match nc:
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}
    case M.NcNone{}:
      match liabq:
        case True{}:
          {==}
        case False{}:
          after_d_mono(scope, redq, info, crr, c1, c2, h1, h2, hc, hh)

law core_mono:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +info: M.Info
  for +crr: Bool
  for +c1: Nat
  for +c2: Nat
  for +h1: M.Hy
  for +h2: M.Hy
  for +hc: {Nat.is_le(c1, c2) == True{} : Bool}
  for +hh: {Laws.hy_le(h1, h2) == True{} : Bool}
  {Laws.at_least(M.res_of(M.core(scope, nc, s1q, liabq, redq, info, crr, c2, h2)), M.res_of(M.core(scope, nc, s1q, liabq, redq, info, crr, c1, h1))) == True{} : Bool}

def core_mono(scope, nc, s1q, liabq, redq, info, crr, c1, c2, h1, h2, hc, hh):
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred6{}:
      match s1q:
        case True{}:
          {==}
        case False{}:
          after_b_mono(M.Conred6{}, nc, liabq, redq, info, crr, c1, c2, h1, h2, hc, hh)
    case M.Conred5{}:
      after_b_mono(M.Conred5{}, nc, liabq, redq, info, crr, c1, c2, h1, h2, hc, hh)

def hy_res_mono_s(+h1: M.Hy, +h2: M.Hy, +hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least_and_pay(M.hy_result(h2), M.hy_result(h1)) == True{} : Bool}:
  match h1 h2:
    case M.HyNone{} M.HyNone{}:
      {==}
    case M.HyNone{} M.HyMin{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyMin{}), M.hy_result(M.HyNone{})) == True{} : Bool}, hh)
    case M.HyNone{} M.HyNo11{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyNo11{}), M.hy_result(M.HyNone{})) == True{} : Bool}, hh)
    case M.HyNone{} M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}), M.hy_result(M.HyNone{})) == True{} : Bool}, hh)
    case M.HyMin{} M.HyNone{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyNone{}), M.hy_result(M.HyMin{})) == True{} : Bool}, hh)
    case M.HyMin{} M.HyMin{}:
      {==}
    case M.HyMin{} M.HyNo11{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyNo11{}), M.hy_result(M.HyMin{})) == True{} : Bool}, hh)
    case M.HyMin{} M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}), M.hy_result(M.HyMin{})) == True{} : Bool}, hh)
    case M.HyNo11{} M.HyNone{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyNone{}), M.hy_result(M.HyNo11{})) == True{} : Bool}, hh)
    case M.HyNo11{} M.HyMin{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyMin{}), M.hy_result(M.HyNo11{})) == True{} : Bool}, hh)
    case M.HyNo11{} M.HyNo11{}:
      {==}
    case M.HyNo11{} M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}), M.hy_result(M.HyNo11{})) == True{} : Bool}, hh)
    case M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1} M.HyNone{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyNone{}), M.hy_result(M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1})) == True{} : Bool}, hh)
    case M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1} M.HyMin{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyMin{}), M.hy_result(M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1})) == True{} : Bool}, hh)
    case M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1} M.HyNo11{}:
      absurd_ft({Laws.at_least_and_pay(M.hy_result(M.HyNo11{}), M.hy_result(M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1})) == True{} : Bool}, hh)
    case M.HyFig{a1, b1, d1, h1, k1, l1, m1, f1} M.HyFig{a2, b2, d2, h2, k2, l2, m2, f2}:
      hh

def after_f_mono_s(+crr: Bool, +scope: M.Scheme, +info: M.Info, +c1: Nat, +c2: Nat, +h1: M.Hy, +h2: M.Hy, hc: {Nat.is_le(c1, c2) == True{} : Bool}, hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least_and_pay(M.res_of(M.after_f(crr, scope, info, c2, h2)), M.res_of(M.after_f(crr, scope, info, c1, h1))) == True{} : Bool}:
  match crr:
    case True{}:
      hc
    case False{}:
      hy_res_mono_s(h1, h2, hh)

def after_e_mono_s(+loss: Bool, +scope: M.Scheme, +redq: Bool, +info: M.Info, +crr: Bool, +c1: Nat, +c2: Nat, +h1: M.Hy, +h2: M.Hy, hc: {Nat.is_le(c1, c2) == True{} : Bool}, hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least_and_pay(M.res_of(M.after_e(loss, scope, redq, info, crr, c2, h2)), M.res_of(M.after_e(loss, scope, redq, info, crr, c1, h1))) == True{} : Bool}:
  match loss:
    case False{}:
      {==}
    case True{}:
      match redq:
        case True{}:
          {==}
        case False{}:
          after_f_mono_s(crr, scope, info, c1, c2, h1, h2, hc, hh)

def after_d_mono_s(+scope: M.Scheme, +redq: Bool, +info: M.Info, +crr: Bool, +c1: Nat, +c2: Nat, +h1: M.Hy, +h2: M.Hy, hc: {Nat.is_le(c1, c2) == True{} : Bool}, hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least_and_pay(M.res_of(M.after_d(scope, redq, info, crr, c2, h2)), M.res_of(M.after_d(scope, redq, info, crr, c1, h1))) == True{} : Bool}:
  match info:
    case M.Info{high, very, rel, und, unfair, loss}:
      after_e_mono_s(loss, scope, redq, M.Info{high, very, rel, und, unfair, loss}, crr, c1, c2, h1, h2, hc, hh)

def after_b_mono_s(+scope: M.Scheme, +nc: M.Nc, +liabq: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c1: Nat, +c2: Nat, +h1: M.Hy, +h2: M.Hy, hc: {Nat.is_le(c1, c2) == True{} : Bool}, hh: {Laws.hy_le(h1, h2) == True{} : Bool}) -> {Laws.at_least_and_pay(M.res_of(M.after_b(scope, nc, liabq, redq, info, crr, c2, h2)), M.res_of(M.after_b(scope, nc, liabq, redq, info, crr, c1, h1))) == True{} : Bool}:
  match nc:
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}
    case M.NcNone{}:
      match liabq:
        case True{}:
          {==}
        case False{}:
          after_d_mono_s(scope, redq, info, crr, c1, c2, h1, h2, hc, hh)

law core_mono_s:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +info: M.Info
  for +crr: Bool
  for +c1: Nat
  for +c2: Nat
  for +h1: M.Hy
  for +h2: M.Hy
  for +hc: {Nat.is_le(c1, c2) == True{} : Bool}
  for +hh: {Laws.hy_le(h1, h2) == True{} : Bool}
  {Laws.at_least_and_pay(M.res_of(M.core(scope, nc, s1q, liabq, redq, info, crr, c2, h2)), M.res_of(M.core(scope, nc, s1q, liabq, redq, info, crr, c1, h1))) == True{} : Bool}

def core_mono_s(scope, nc, s1q, liabq, redq, info, crr, c1, c2, h1, h2, hc, hh):
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred6{}:
      match s1q:
        case True{}:
          {==}
        case False{}:
          after_b_mono_s(M.Conred6{}, nc, liabq, redq, info, crr, c1, c2, h1, h2, hc, hh)
    case M.Conred5{}:
      after_b_mono_s(M.Conred5{}, nc, liabq, redq, info, crr, c1, c2, h1, h2, hc, hh)

law figures_eight_mono:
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
  for +nc: M.Nc
  for +info: M.Info
  for +crr: Bool
  {Laws.at_least_and_pay(M.res_of(M.assess_figures(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, by_year, True{}, nc, info, crr)), M.res_of(M.assess_figures(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, by_year, False{}, nc, info, crr))) == True{} : Bool}

def figures_eight_mono(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, by_year, nc, info, crr):
  core_mono_s(scope, nc, s1q, liabq, redq, info, crr,
    M.crr_amount(cf, comm, M.between(M.rates(), agree, redr)), M.crr_amount(cf, comm, M.between(M.rates_eight(), agree, redr)),
    M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.rates(), agree, redr)), M.over_payments(n, M.rates(), first, redr), M.cap3_of(cf, paid, credit, M.between(M.rates(), agree, redr))),
    M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.rates_eight(), agree, redr)), M.over_payments(n, M.rates_eight(), first, redr), M.cap3_of(cf, paid, credit, M.between(M.rates_eight(), agree, redr))),
    Laws.the_commission_repayment_never_falls_with_more_days_of_interest(cf, comm, M.between(M.rates(), agree, redr), M.between(M.rates_eight(), agree, redr), Laws.the_eight_percent_table_gives_no_fewer_units_between_two_dates(agree, redr)),
    Laws.the_hybrid_step_never_falls_when_the_interest_inputs_rise(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n,
      M.crr_amount(cf, comm, M.between(M.rates(), agree, redr)), M.crr_amount(cf, comm, M.between(M.rates_eight(), agree, redr)), M.over_payments(n, M.rates(), first, redr), M.over_payments(n, M.rates_eight(), first, redr),
      M.cap3_of(cf, paid, credit, M.between(M.rates(), agree, redr)), M.cap3_of(cf, paid, credit, M.between(M.rates_eight(), agree, redr)),
      Laws.the_commission_repayment_never_falls_with_more_days_of_interest(cf, comm, M.between(M.rates(), agree, redr), M.between(M.rates_eight(), agree, redr), Laws.the_eight_percent_table_gives_no_fewer_units_between_two_dates(agree, redr)),
      Laws.the_eight_percent_table_gives_no_fewer_units_over_all_the_payments(n, first, redr),
      Laws.cap_3_never_falls_with_more_days_of_interest(cf, paid, credit, M.between(M.rates(), agree, redr), M.between(M.rates_eight(), agree, redr), Laws.the_eight_percent_table_gives_no_fewer_units_between_two_dates(agree, redr))))

def Laws.the_eight_percent_answer_is_never_less_than_the_table_answer(cf, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year):
  figures_eight_mono(cf, M.scheme(agree), agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, by_year, M.nc_of(M.scheme(agree), M.not_regulated(M.scheme(agree), agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.scheme(agree), agree), credit))), M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.scheme(agree), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.scheme(agree), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)))

def Laws.assess_is_assess_with_the_scheme_of_the_agreement(cf, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight):
  {==}

def Laws.quashing_scheme_1_gives_no_figure_for_a_conred_6_agreement(cf, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, liabq, redq, high55, every, by_year, eight):
  {==}

def Laws.quashing_scheme_1_changes_nothing_for_other_agreements(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, liabq, redq, high55, every, by_year, eight, h):
  Laws.scheme_1_quashed_changes_nothing_for_other_agreements(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), h)

law hybrid_never_more_than_c:
  for +cf: M.Cfg
  for +minimal: Bool
  for +mo: M.Opt
  for +scope: M.Scheme
  for +year: Nat
  for +dca: M.Dca
  for +apr: Nat
  for +p: Nat
  for +n: Nat
  for +c: Nat
  for +g: Nat
  for +o: M.Opt
  {Laws.at_least(M.Pay{c}, M.hy_result(M.hybrid(cf, minimal, mo, scope, year, dca, apr, p, n, c, g, o))) == True{} : Bool}

def hybrid_never_more_than_c(cf, minimal, mo, scope, year, dca, apr, p, n, c, g, o):
  match minimal:
    case True{}:
      N.Nat.zero_le(c)
    case False{}:
      match mo:
        case M.Nope{}:
          {==}
        case M.Has{m}:
          Laws.the_hybrid_remedy_never_gives_more_than_commission_repayment(M.payment(cf, p, Nat.mul(apr, 1000n), n), M.payment(cf, p, M.adjusted(dca, apr, m), n),
            M.shortfall(cf, n, Nat.sub(M.payment(cf, p, Nat.mul(apr, 1000n), n), M.payment(cf, p, M.adjusted(dca, apr, m), n)), g),
            M.shortfall(cf, n, Nat.sub(M.payment(cf, p, Nat.mul(apr, 1000n), n), M.payment(cf, p, Nat.mul(M.p5(scope, year), 1000n), n)), g), c, o)

law core_liab_nc:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +redq: Bool
  for +info: M.Info
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  for +h0: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}
  for +hn: {nc == M.NcNone{} : M.Nc}
  {M.res_of(M.core(scope, nc, False{}, True{}, redq, info, crr, c, hy)) == M.NoFig{M.Liability{}} : M.Res}

def core_liab_nc(scope, nc, redq, info, crr, c, hy, h0, hn):
  %Equal.sym(M.Nc, nc, M.NcNone{}, hn) : {M.res_of(M.core(scope, _, False{}, True{}, redq, info, crr, c, hy)) == M.NoFig{M.Liability{}} : M.Res}
  Laws.liability_rules_quashed_gives_no_figure(scope, redq, info, crr, c, hy, h0)

law core_redress_loss:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +info: M.Info
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  for +h0: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}
  for +hn: {nc == M.NcNone{} : M.Nc}
  for +hl: {Laws.info_loss(info) == True{} : Bool}
  {M.res_of(M.core(scope, nc, False{}, False{}, True{}, info, crr, c, hy)) == M.NoFig{M.RedressRules{}} : M.Res}

def core_redress_loss(scope, nc, info, crr, c, hy, h0, hn, hl):
  match info:
    case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
      %Equal.sym(M.Nc, nc, M.NcNone{}, hn) : {M.res_of(M.core(scope, _, False{}, False{}, True{}, M.Info{high, very, rel, und, unfair, loss}, crr, c, hy)) == M.NoFig{M.RedressRules{}} : M.Res}
      %Equal.sym(Bool, loss, True{}, hl) : {M.res_of(M.core(scope, M.NcNone{}, False{}, False{}, True{}, M.Info{high, very, rel, und, unfair, _}, crr, c, hy)) == M.NoFig{M.RedressRules{}} : M.Res}
      Laws.redress_rules_quashed_gives_no_figure_where_there_is_loss(scope, high, very, rel, und, unfair, crr, c, hy, h0)

law core_redress_no_loss:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +s1q: Bool
  for +liabq: Bool
  for +info: M.Info
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  for +hl: {Laws.info_loss(info) == False{} : Bool}
  {M.core(scope, nc, s1q, liabq, True{}, info, crr, c, hy) == M.core(scope, nc, s1q, liabq, False{}, info, crr, c, hy) : M.Ans}

def core_redress_no_loss(scope, nc, s1q, liabq, info, crr, c, hy, hl):
  match info:
    case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
      %Equal.sym(Bool, loss, False{}, hl) : {M.core(scope, nc, s1q, liabq, True{}, M.Info{high, very, rel, und, unfair, _}, crr, c, hy) == M.core(scope, nc, s1q, liabq, False{}, M.Info{high, very, rel, und, unfair, _}, crr, c, hy) : M.Ans}
      Laws.redress_rules_quashed_changes_nothing_without_loss(scope, nc, s1q, liabq, high, very, rel, und, unfair, crr, c, hy)

law wider_b:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +liabq: Bool
  for +redq: Bool
  for +info1: M.Info
  for +info2: M.Info
  for +crr1: Bool
  for +crr2: Bool
  for +c: Nat
  for +hy: M.Hy
  for +h1: {Laws.imp(Laws.info_loss(info1), Laws.info_loss(info2)) == True{} : Bool}
  for +h2: {Laws.imp(crr1, crr2) == True{} : Bool}
  for +hb: {Laws.at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}
  {Laws.at_least(M.res_of(M.after_b(scope, nc, liabq, redq, info2, crr2, c, hy)), M.res_of(M.after_b(scope, nc, liabq, redq, info1, crr1, c, hy))) == True{} : Bool}

def wider_b(scope, nc, liabq, redq, info1, info2, crr1, crr2, c, hy, h1, h2, hb):
  match nc:
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}
    case M.NcNone{}:
      match liabq:
        case True{}:
          {==}
        case False{}:
          match info1 info2:
            case M.Info{+a1, +b1, +c1, +d1, +e1, +l1} M.Info{+a2, +b2, +c2, +d2, +e2, +l2}:
              Laws.a_wider_loss_and_a_wider_remedy_never_give_less(l1, l2, redq, crr1, crr2, scope, M.Info{a1, b1, c1, d1, e1, l1}, M.Info{a2, b2, c2, d2, e2, l2}, c, hy, h1, h2, hb)

law core_wider:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +info1: M.Info
  for +info2: M.Info
  for +crr1: Bool
  for +crr2: Bool
  for +c: Nat
  for +hy: M.Hy
  for +h1: {Laws.imp(Laws.info_loss(info1), Laws.info_loss(info2)) == True{} : Bool}
  for +h2: {Laws.imp(crr1, crr2) == True{} : Bool}
  for +hb: {Laws.at_least(M.Pay{c}, M.hy_result(hy)) == True{} : Bool}
  {Laws.at_least(M.res_of(M.core(scope, nc, s1q, liabq, redq, info2, crr2, c, hy)), M.res_of(M.core(scope, nc, s1q, liabq, redq, info1, crr1, c, hy))) == True{} : Bool}

def core_wider(scope, nc, s1q, liabq, redq, info1, info2, crr1, crr2, c, hy, h1, h2, hb):
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred6{}:
      match s1q:
        case True{}:
          {==}
        case False{}:
          wider_b(M.Conred6{}, nc, liabq, redq, info1, info2, crr1, crr2, c, hy, h1, h2, hb)
    case M.Conred5{}:
      wider_b(M.Conred5{}, nc, liabq, redq, info1, info2, crr1, crr2, c, hy, h1, h2, hb)

law imp_refl_loss:
  for +i: M.Info
  {Laws.imp(Laws.info_loss(i), Laws.info_loss(i)) == True{} : Bool}

def imp_refl_loss(i):
  imp_refl(Laws.info_loss(i))

law imp_every:
  for +und: M.Rel
  for +very: Bool
  {Laws.imp(M.repayment(False{}, und, very), M.repayment(True{}, und, very)) == True{} : Bool}

def imp_every(und, very):
  %Equal.sym(Bool, M.repayment(True{}, und, very), True{}, Laws.every_case_makes_every_case_a_commission_repayment_case(und, very)) : {Laws.imp(M.repayment(False{}, und, very), _) == True{} : Bool}
  imp_true_r(M.repayment(False{}, und, very))

def Laws.quashing_the_liability_rules_gives_no_figure(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, redq, high55, every, by_year, eight, h0, hn):
  core_liab_nc(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), h0, hn)

def Laws.quashing_the_redress_rules_gives_no_figure_where_there_is_loss(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, high55, every, by_year, eight, h0, hn, hl):
  core_redress_loss(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), h0, hn, hl)

def Laws.quashing_the_redress_rules_changes_nothing_without_loss(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, high55, every, by_year, eight, hl):
  core_redress_no_loss(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), s1q, liabq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), hl)

def Laws.every_case_never_gives_less_than_as_made_on_the_whole_answer(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, by_year, eight):
  ev_core_rep(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), hybrid_never_more_than_c(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))))

def Laws.the_55_and_26_answer_is_never_more_than_the_39_and_10_answer_on_the_whole_answer(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, every, by_year, eight):
  core_wider(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), s1q, liabq, redq, M.info_of(M.high(True{}, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(True{}, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.info_of(M.high(False{}, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(False{}, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(True{}, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(False{}, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), Laws.a_narrower_high_commission_test_never_finds_more_loss(unfair_rebut, M.excluded(scope, comm, apr), dca, tied, exc, d_dca, d_high, d_tied, rebut, M.high(True{}, comm, tcc, credit), M.high(False{}, comm, tcc, credit), Laws.high_on_55_and_26_is_high_on_39_and_10(comm, tcc, credit)), Laws.a_narrower_high_commission_test_never_calls_for_more_repayment(M.excluded(scope, comm, apr), dca, tied, exc, d_dca, d_high, d_tied, every, M.very_high(comm, tcc, credit), M.high(True{}, comm, tcc, credit), M.high(False{}, comm, tcc, credit), Laws.high_on_55_and_26_is_high_on_39_and_10(comm, tcc, credit)), hybrid_never_more_than_c(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))))

def Laws.the_payment_in_a_small_setup_no_interest():
  {==}

def Laws.the_payment_in_a_small_setup_one_in_ten():
  {==}

def Laws.the_payment_in_a_small_setup_three_payments():
  {==}

def Laws.the_payment_in_a_small_setup_top_bit_needed():
  {==}

def Laws.the_payment_in_a_small_setup_saturating():
  {==}

def Laws.the_multiplier_by_year_for_2017_is_no_higher_than_the_flat_830():
  {==}

def Laws.the_multiplier_by_year_for_2018_is_no_higher_than_the_flat_830():
  {==}

def Laws.the_multiplier_by_year_for_2019_is_no_lower_than_the_flat_830():
  {==}

def Laws.the_multiplier_by_year_for_2020_is_no_lower_than_the_flat_830():
  {==}


# Digits (claim 11): values of digit lists
# ----------------------------------------


def e_le_mul(+e: Nat, +bp: Nat) -> {Nat.is_le(e, Nat.mul(e, 1n+(1n+bp))) == True{} : Bool}:
  match e:
    case 0n:
      {==}
    case 1n+f:
      N.Nat.le_succ(f, Nat.add(bp, Nat.mul(f, 1n+(1n+bp))), N.Nat.le_add_left(f, bp, Nat.mul(f, 1n+(1n+bp)), e_le_mul(f, bp)))

def dvh(+d: Nat, +cp: Nat, +bp: Nat, h: {Nat.is_le(Nat.mul(d, 1n+(1n+bp)), 1n+cp) == True{} : Bool}) -> {Nat.is_le(d, cp) == True{} : Bool}:
  match d:
    case 0n:
      N.Nat.zero_le(cp)
    case 1n+e:
      N.Nat.le_trans(1n+e, 1n+Nat.add(bp, Nat.mul(e, 1n+(1n+bp))), cp, N.Nat.le_add_left(e, bp, Nat.mul(e, 1n+(1n+bp)), e_le_mul(e, bp)), h)

def dv_le(+cp: Nat, +bp: Nat) -> {Nat.is_le(Nat.div(1n+cp, 1n+(1n+bp)), cp) == True{} : Bool}:
  dvh(Nat.div(1n+cp, 1n+(1n+bp)), cp, bp, N.Nat.div_not_more(1n+cp, 1n+bp))

def split_eq(+c: Nat, +bp: Nat) -> {Nat.add(Nat.mod(c, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.div(c, 1n+(1n+bp)))) == c : Nat}:
  Equal.trans(Nat, Nat.add(Nat.mod(c, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.div(c, 1n+(1n+bp)))), Nat.add(Nat.mul(Nat.div(c, 1n+(1n+bp)), 1n+(1n+bp)), Nat.mod(c, 1n+(1n+bp))), c,
    Equal.trans(Nat, Nat.add(Nat.mod(c, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.div(c, 1n+(1n+bp)))), Nat.add(Nat.mod(c, 1n+(1n+bp)), Nat.mul(Nat.div(c, 1n+(1n+bp)), 1n+(1n+bp))), Nat.add(Nat.mul(Nat.div(c, 1n+(1n+bp)), 1n+(1n+bp)), Nat.mod(c, 1n+(1n+bp))),
      Equal.cong(Nat, Nat, x => Nat.add(Nat.mod(c, 1n+(1n+bp)), x), Nat.mul(1n+(1n+bp), Nat.div(c, 1n+(1n+bp))), Nat.mul(Nat.div(c, 1n+(1n+bp)), 1n+(1n+bp)), N.Nat.mul_comm(1n+(1n+bp), Nat.div(c, 1n+(1n+bp)))),
      N.Nat.add_comm(Nat.mod(c, 1n+(1n+bp)), Nat.mul(Nat.div(c, 1n+(1n+bp)), 1n+(1n+bp)))),
    N.Nat.div_mod(c, 1n+bp))

def spill_val(+f: Nat, +c: Nat, +bp: Nat, h: {Nat.is_le(c, f) == True{} : Bool}) -> {Laws.val(M.spill(f, c, 1n+(1n+bp)), 1n+(1n+bp)) == c : Nat}:
  match f:
    case 0n:
      match c:
        case 0n:
          {==}
        case 1n+cp:
          absurd_ft({Laws.val(M.spill(0n, 1n+cp, 1n+(1n+bp)), 1n+(1n+bp)) == 1n+cp : Nat}, h)
    case 1n+g:
      match c:
        case 0n:
          {==}
        case 1n+cp:
          %Equal.sym(Nat, Laws.val(M.spill(g, Nat.div(1n+cp, 1n+(1n+bp)), 1n+(1n+bp)), 1n+(1n+bp)), Nat.div(1n+cp, 1n+(1n+bp)), spill_val(g, Nat.div(1n+cp, 1n+(1n+bp)), bp, N.Nat.le_trans(Nat.div(1n+cp, 1n+(1n+bp)), cp, g, dv_le(cp, bp), h))) : {Nat.add(Nat.mod(1n+cp, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), _)) == 1n+cp : Nat}
          split_eq(1n+cp, bp)

def carry(+t: Nat, +w: Nat, +bp: Nat) -> {Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.add(w, Nat.div(t, 1n+(1n+bp))))) == Nat.add(t, Nat.mul(1n+(1n+bp), w)) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.add(w, Nat.div(t, 1n+(1n+bp))))), Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.add(Nat.mul(1n+(1n+bp), w), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp))))), Nat.add(t, Nat.mul(1n+(1n+bp), w)),
    Equal.cong(Nat, Nat, x => Nat.add(Nat.mod(t, 1n+(1n+bp)), x), Nat.mul(1n+(1n+bp), Nat.add(w, Nat.div(t, 1n+(1n+bp)))), Nat.add(Nat.mul(1n+(1n+bp), w), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp)))), N.Nat.mul_add_l(1n+(1n+bp), w, Nat.div(t, 1n+(1n+bp)))),
    Equal.trans(Nat, Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.add(Nat.mul(1n+(1n+bp), w), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp))))), Nat.add(Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp)))), Nat.mul(1n+(1n+bp), w)), Nat.add(t, Nat.mul(1n+(1n+bp), w)),
      Equal.trans(Nat, Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.add(Nat.mul(1n+(1n+bp), w), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp))))), Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.add(Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp))), Nat.mul(1n+(1n+bp), w))), Nat.add(Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp)))), Nat.mul(1n+(1n+bp), w)),
        Equal.cong(Nat, Nat, x => Nat.add(Nat.mod(t, 1n+(1n+bp)), x), Nat.add(Nat.mul(1n+(1n+bp), w), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp)))), Nat.add(Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp))), Nat.mul(1n+(1n+bp), w)), N.Nat.add_comm(Nat.mul(1n+(1n+bp), w), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp))))),
        Equal.sym(Nat, Nat.add(Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp)))), Nat.mul(1n+(1n+bp), w)), Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.add(Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp))), Nat.mul(1n+(1n+bp), w))), N.Nat.add_assoc(Nat.mod(t, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp))), Nat.mul(1n+(1n+bp), w)))),
      Equal.cong(Nat, Nat, x => Nat.add(x, Nat.mul(1n+(1n+bp), w)), Nat.add(Nat.mod(t, 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.div(t, 1n+(1n+bp)))), t, split_eq(t, bp))))

def eqt(+a: Nat, +b: Nat, +c: Nat, +d: Nat, p: {a == b : Nat}, q: {b == c : Nat}, r: {c == d : Nat}) -> {a == d : Nat}:
  Equal.trans(Nat, a, c, d, Equal.trans(Nat, a, b, c, p, q), r)

def alg_xy(+X: Nat, +y: Nat, +c: Nat, +P: Nat, +Q: Nat) -> {Nat.add(Nat.add(Nat.add(X, y), c), Nat.add(P, Q)) == Nat.add(Nat.add(Nat.add(X, P), Nat.add(y, Q)), c) : Nat}:
  eqt(Nat.add(Nat.add(Nat.add(X, y), c), Nat.add(P, Q)), Nat.add(Nat.add(Nat.add(X, y), Nat.add(P, Q)), c), Nat.add(Nat.add(X, Nat.add(y, Nat.add(P, Q))), c), Nat.add(Nat.add(Nat.add(X, P), Nat.add(y, Q)), c),
    N.Nat.add_right_swap(Nat.add(X, y), c, Nat.add(P, Q)),
    Equal.cong(Nat, Nat, z => Nat.add(z, c), Nat.add(Nat.add(X, y), Nat.add(P, Q)), Nat.add(X, Nat.add(y, Nat.add(P, Q))), N.Nat.add_assoc(X, y, Nat.add(P, Q))),
    Equal.cong(Nat, Nat, z => Nat.add(z, c), Nat.add(X, Nat.add(y, Nat.add(P, Q))), Nat.add(Nat.add(X, P), Nat.add(y, Q)),
      Equal.trans(Nat, Nat.add(X, Nat.add(y, Nat.add(P, Q))), Nat.add(X, Nat.add(P, Nat.add(y, Q))), Nat.add(Nat.add(X, P), Nat.add(y, Q)),
        Equal.cong(Nat, Nat, z => Nat.add(X, z), Nat.add(y, Nat.add(P, Q)), Nat.add(P, Nat.add(y, Q)), N.Nat.add_swap(y, P, Q)),
        Equal.sym(Nat, Nat.add(Nat.add(X, P), Nat.add(y, Q)), Nat.add(X, Nat.add(P, Nat.add(y, Q))), N.Nat.add_assoc(X, P, Nat.add(y, Q))))))

def alg_x0(+x: Nat, +xs: +List<Nat>, +m: Nat, +c: Nat, +bp: Nat) -> {Nat.add(Nat.add(Nat.mul(x, m), c), Nat.mul(1n+(1n+bp), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), 0n))) == Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), 0n), c) : Nat}:
  eqt(Nat.add(Nat.add(Nat.mul(x, m), c), Nat.mul(1n+(1n+bp), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), 0n))), Nat.add(Nat.add(Nat.mul(x, m), c), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))), Nat.add(Nat.add(Nat.mul(x, m), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))), c), Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), 0n), c),
    Equal.cong(Nat, Nat, z => Nat.add(Nat.add(Nat.mul(x, m), c), Nat.mul(1n+(1n+bp), z)), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), 0n), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), N.Nat.add_zero_r(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))),
    N.Nat.add_right_swap(Nat.mul(x, m), c, Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))),
    Equal.trans(Nat, Nat.add(Nat.add(Nat.mul(x, m), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))), c), Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), c), Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), 0n), c),
      Equal.cong(Nat, Nat, z => Nat.add(z, c), Nat.add(Nat.mul(x, m), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))), Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m),
        Equal.trans(Nat, Nat.add(Nat.mul(x, m), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))), Nat.add(Nat.mul(x, m), Nat.mul(Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m)), Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m),
          Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(x, m), z), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m)), Nat.mul(Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m), N.Nat.mul_assoc(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)), m)),
          Equal.sym(Nat, Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Nat.add(Nat.mul(x, m), Nat.mul(Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m)), N.Nat.mul_add_r(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m)))),
      Equal.cong(Nat, Nat, z => Nat.add(z, c), Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), 0n), Equal.sym(Nat, Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), 0n), Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), N.Nat.add_zero_r(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m))))))

def alg_xy2(+x: Nat, +y: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +m: Nat, +c: Nat, +bp: Nat) -> {Nat.add(Nat.add(Nat.add(Nat.mul(x, m), y), c), Nat.mul(1n+(1n+bp), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), Laws.val(ys, 1n+(1n+bp))))) == Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c) : Nat}:
  eqt(Nat.add(Nat.add(Nat.add(Nat.mul(x, m), y), c), Nat.mul(1n+(1n+bp), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), Laws.val(ys, 1n+(1n+bp))))), Nat.add(Nat.add(Nat.add(Nat.mul(x, m), y), c), Nat.add(Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m)), Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), Nat.add(Nat.add(Nat.add(Nat.mul(x, m), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c), Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c),
    Equal.cong(Nat, Nat, z => Nat.add(Nat.add(Nat.add(Nat.mul(x, m), y), c), z), Nat.mul(1n+(1n+bp), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), Laws.val(ys, 1n+(1n+bp)))), Nat.add(Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m)), Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp)))), N.Nat.mul_add_l(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), Laws.val(ys, 1n+(1n+bp)))),
    alg_xy(Nat.mul(x, m), y, c, Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m)), Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp)))),
    Equal.trans(Nat, Nat.add(Nat.add(Nat.add(Nat.mul(x, m), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m))), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c), Nat.add(Nat.add(Nat.add(Nat.mul(x, m), Nat.mul(Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m)), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c), Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c),
      Equal.cong(Nat, Nat, z => Nat.add(Nat.add(Nat.add(Nat.mul(x, m), z), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c), Nat.mul(1n+(1n+bp), Nat.mul(Laws.val(xs, 1n+(1n+bp)), m)), Nat.mul(Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m), N.Nat.mul_assoc(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)), m)),
      Equal.cong(Nat, Nat, z => Nat.add(Nat.add(z, Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c), Nat.add(Nat.mul(x, m), Nat.mul(Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m)), Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Equal.sym(Nat, Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Nat.add(Nat.mul(x, m), Nat.mul(Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m)), N.Nat.mul_add_r(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp))), m)))))


def muladd_val(+a: +List<Nat>, +m: Nat, +e: +List<Nat>, +c: Nat, +bp: Nat) -> {Laws.val(M.muladd(a, m, e, c, 1n+(1n+bp)), 1n+(1n+bp)) == Nat.add(Nat.add(Nat.mul(Laws.val(a, 1n+(1n+bp)), m), Laws.val(e, 1n+(1n+bp))), c) : Nat}:
  match a e:
    case Nil{} Nil{}:
      spill_val(c, c, bp, N.Nat.le_refl(c))
    case Nil{} y <> ys:
      %Equal.sym(Nat, Laws.val(M.muladd(Nil{}, m, ys, Nat.div(Nat.add(y, c), 1n+(1n+bp)), 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(0n, m), Laws.val(ys, 1n+(1n+bp))), Nat.div(Nat.add(y, c), 1n+(1n+bp))), muladd_val(Nil{}, m, ys, Nat.div(Nat.add(y, c), 1n+(1n+bp)), bp)) : {Nat.add(Nat.mod(Nat.add(y, c), 1n+(1n+bp)), Nat.mul(1n+(1n+bp), _)) == Nat.add(Nat.add(0n, Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c) : Nat}
      Equal.trans(Nat, Nat.add(Nat.mod(Nat.add(y, c), 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.add(Laws.val(ys, 1n+(1n+bp)), Nat.div(Nat.add(y, c), 1n+(1n+bp))))), Nat.add(Nat.add(y, c), Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp)))), Nat.add(Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp)))), c),
        carry(Nat.add(y, c), Laws.val(ys, 1n+(1n+bp)), bp),
        N.Nat.add_right_swap(y, c, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp)))))
    case x <> xs Nil{}:
      %Equal.sym(Nat, Laws.val(M.muladd(xs, m, Nil{}, Nat.div(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp)), 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), 0n), Nat.div(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp))), muladd_val(xs, m, Nil{}, Nat.div(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp)), bp)) : {Nat.add(Nat.mod(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp)), Nat.mul(1n+(1n+bp), _)) == Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), 0n), c) : Nat}
      Equal.trans(Nat, Nat.add(Nat.mod(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.add(Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), 0n), Nat.div(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp))))), Nat.add(Nat.add(Nat.mul(x, m), c), Nat.mul(1n+(1n+bp), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), 0n))), Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), 0n), c),
        carry(Nat.add(Nat.mul(x, m), c), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), 0n), bp),
        alg_x0(x, xs, m, c, bp))
    case x <> xs y <> ys:
      %Equal.sym(Nat, Laws.val(M.muladd(xs, m, ys, Nat.div(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp)), 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), Laws.val(ys, 1n+(1n+bp))), Nat.div(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp))), muladd_val(xs, m, ys, Nat.div(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp)), bp)) : {Nat.add(Nat.mod(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp)), Nat.mul(1n+(1n+bp), _)) == Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c) : Nat}
      Equal.trans(Nat, Nat.add(Nat.mod(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp)), Nat.mul(1n+(1n+bp), Nat.add(Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), Laws.val(ys, 1n+(1n+bp))), Nat.div(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp))))), Nat.add(Nat.add(Nat.add(Nat.mul(x, m), y), c), Nat.mul(1n+(1n+bp), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), Laws.val(ys, 1n+(1n+bp))))), Nat.add(Nat.add(Nat.mul(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), m), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), c),
        carry(Nat.add(Nat.add(Nat.mul(x, m), y), c), Nat.add(Nat.mul(Laws.val(xs, 1n+(1n+bp)), m), Laws.val(ys, 1n+(1n+bp))), bp),
        alg_xy2(x, y, xs, ys, m, c, bp))


def spill_small(+f: Nat, +c: Nat, +bp: Nat) -> {Laws.small(M.spill(f, c, 1n+(1n+bp)), 1n+bp) == True{} : Bool}:
  match f:
    case 0n:
      {==}
    case 1n+g:
      match c:
        case 0n:
          {==}
        case 1n+cp:
          N.Bool.and_true(Nat.is_le(Nat.mod(1n+cp, 1n+(1n+bp)), 1n+bp), Laws.small(M.spill(g, Nat.div(1n+cp, 1n+(1n+bp)), 1n+(1n+bp)), 1n+bp), N.Nat.mod_small(1n+cp, 1n+bp), spill_small(g, Nat.div(1n+cp, 1n+(1n+bp)), bp))

def muladd_small(+a: +List<Nat>, +m: Nat, +e: +List<Nat>, +c: Nat, +bp: Nat) -> {Laws.small(M.muladd(a, m, e, c, 1n+(1n+bp)), 1n+bp) == True{} : Bool}:
  match a e:
    case Nil{} Nil{}:
      spill_small(c, c, bp)
    case Nil{} y <> ys:
      N.Bool.and_true(Nat.is_le(Nat.mod(Nat.add(y, c), 1n+(1n+bp)), 1n+bp), Laws.small(M.muladd(Nil{}, m, ys, Nat.div(Nat.add(y, c), 1n+(1n+bp)), 1n+(1n+bp)), 1n+bp), N.Nat.mod_small(Nat.add(y, c), 1n+bp), muladd_small(Nil{}, m, ys, Nat.div(Nat.add(y, c), 1n+(1n+bp)), bp))
    case x <> xs Nil{}:
      N.Bool.and_true(Nat.is_le(Nat.mod(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp)), 1n+bp), Laws.small(M.muladd(xs, m, Nil{}, Nat.div(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp)), 1n+(1n+bp)), 1n+bp), N.Nat.mod_small(Nat.add(Nat.mul(x, m), c), 1n+bp), muladd_small(xs, m, Nil{}, Nat.div(Nat.add(Nat.mul(x, m), c), 1n+(1n+bp)), bp))
    case x <> xs y <> ys:
      N.Bool.and_true(Nat.is_le(Nat.mod(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp)), 1n+bp), Laws.small(M.muladd(xs, m, ys, Nat.div(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp)), 1n+(1n+bp)), 1n+bp), N.Nat.mod_small(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+bp), muladd_small(xs, m, ys, Nat.div(Nat.add(Nat.add(Nat.mul(x, m), y), c), 1n+(1n+bp)), bp))


# The powers and their sum





def pstep_power(+w: M.Pw, +q: Nat, +d: Nat, +bp: Nat) -> {Laws.val(Laws.pwp(M.powers_step(w, q, d, 1n+(1n+bp))), 1n+(1n+bp)) == Nat.mul(Laws.val(Laws.pwp(w), 1n+(1n+bp)), q) : Nat}:
  match w:
    case M.Pw{+power, +sum}:
      eqt(Laws.val(M.muladd(power, q, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(Laws.val(power, 1n+(1n+bp)), q), 0n), 0n), Nat.add(Nat.mul(Laws.val(power, 1n+(1n+bp)), q), 0n), Nat.mul(Laws.val(power, 1n+(1n+bp)), q),
        muladd_val(power, q, Nil{}, 0n, bp),
        N.Nat.add_zero_r(Nat.add(Nat.mul(Laws.val(power, 1n+(1n+bp)), q), 0n)),
        N.Nat.add_zero_r(Nat.mul(Laws.val(power, 1n+(1n+bp)), q)))

def pstep_sum(+w: M.Pw, +q: Nat, +d: Nat, +bp: Nat) -> {Laws.val(Laws.pws(M.powers_step(w, q, d, 1n+(1n+bp))), 1n+(1n+bp)) == Nat.add(Nat.mul(Laws.val(Laws.pws(w), 1n+(1n+bp)), d), Laws.val(Laws.pwp(w), 1n+(1n+bp))) : Nat}:
  match w:
    case M.Pw{+power, +sum}:
      eqt(Laws.val(M.muladd(sum, d, power, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(Laws.val(sum, 1n+(1n+bp)), d), Laws.val(power, 1n+(1n+bp))), 0n), Nat.add(Nat.mul(Laws.val(sum, 1n+(1n+bp)), d), Laws.val(power, 1n+(1n+bp))), Nat.add(Nat.mul(Laws.val(sum, 1n+(1n+bp)), d), Laws.val(power, 1n+(1n+bp))),
        muladd_val(sum, d, power, 0n, bp),
        N.Nat.add_zero_r(Nat.add(Nat.mul(Laws.val(sum, 1n+(1n+bp)), d), Laws.val(power, 1n+(1n+bp)))),
        {==})

def powers_val(+n: Nat, +q: Nat, +d: Nat, +bp: Nat) -> {Laws.val(Laws.pwp(M.powers(n, q, d, 1n+(1n+bp))), 1n+(1n+bp)) == Laws.qpow(q, n) : Nat}:
  match n:
    case 0n:
      Equal.cong(Nat, Nat, z => Nat.add(1n, z), Nat.mul(1n+(1n+bp), 0n), 0n, N.Nat.mul_zero_r(1n+(1n+bp)))
    case 1n+j:
      eqt(Laws.val(Laws.pwp(M.powers_step(M.powers(j, q, d, 1n+(1n+bp)), q, d, 1n+(1n+bp))), 1n+(1n+bp)), Nat.mul(Laws.val(Laws.pwp(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp)), q), Nat.mul(Laws.qpow(q, j), q), Laws.qpow(q, 1n+j),
        pstep_power(M.powers(j, q, d, 1n+(1n+bp)), q, d, bp),
        Equal.cong(Nat, Nat, z => Nat.mul(z, q), Laws.val(Laws.pwp(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp)), Laws.qpow(q, j), powers_val(j, q, d, bp)),
        {==})

def powers_sum_val(+n: Nat, +q: Nat, +d: Nat, +bp: Nat) -> {Laws.val(Laws.pws(M.powers(n, q, d, 1n+(1n+bp))), 1n+(1n+bp)) == Laws.tn(q, d, n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+j:
      eqt(Laws.val(Laws.pws(M.powers_step(M.powers(j, q, d, 1n+(1n+bp)), q, d, 1n+(1n+bp))), 1n+(1n+bp)), Nat.add(Nat.mul(Laws.val(Laws.pws(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp)), d), Laws.val(Laws.pwp(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp))), Nat.add(Nat.mul(Laws.tn(q, d, j), d), Laws.qpow(q, j)), Laws.tn(q, d, 1n+j),
        pstep_sum(M.powers(j, q, d, 1n+(1n+bp)), q, d, bp),
        Equal.trans(Nat, Nat.add(Nat.mul(Laws.val(Laws.pws(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp)), d), Laws.val(Laws.pwp(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp))), Nat.add(Nat.mul(Laws.tn(q, d, j), d), Laws.val(Laws.pwp(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp))), Nat.add(Nat.mul(Laws.tn(q, d, j), d), Laws.qpow(q, j)),
          Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(z, d), Laws.val(Laws.pwp(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp))), Laws.val(Laws.pws(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp)), Laws.tn(q, d, j), powers_sum_val(j, q, d, bp)),
          Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(Laws.tn(q, d, j), d), z), Laws.val(Laws.pwp(M.powers(j, q, d, 1n+(1n+bp))), 1n+(1n+bp)), Laws.qpow(q, j), powers_val(j, q, d, bp))),
        {==})


def match_step_p(+w: M.Pw, +q: Nat, +d: Nat, +bp: Nat) -> {Laws.small(Laws.pwp(M.powers_step(w, q, d, 1n+(1n+bp))), 1n+bp) == True{} : Bool}:
  match w:
    case M.Pw{+power, +sum}:
      muladd_small(power, q, Nil{}, 0n, bp)

def powers_small_p(+n: Nat, +q: Nat, +d: Nat, +bp: Nat) -> {Laws.small(Laws.pwp(M.powers(n, q, d, 1n+(1n+bp))), 1n+bp) == True{} : Bool}:
  match n:
    case 0n:
      N.Bool.and_true(Nat.is_le(1n, 1n+bp), Laws.small(Nil{}, 1n+bp), N.Nat.add_le_add(1n, 1n, 0n, bp, N.Nat.le_refl(1n), N.Nat.zero_le(bp)), {==})
    case 1n+j:
      match_step_p(M.powers(j, q, d, 1n+(1n+bp)), q, d, bp)

def match_step_s(+w: M.Pw, +q: Nat, +d: Nat, +bp: Nat) -> {Laws.small(Laws.pws(M.powers_step(w, q, d, 1n+(1n+bp))), 1n+bp) == True{} : Bool}:
  match w:
    case M.Pw{+power, +sum}:
      muladd_small(sum, d, power, 0n, bp)

def powers_small_s(+n: Nat, +q: Nat, +d: Nat, +bp: Nat) -> {Laws.small(Laws.pws(M.powers(n, q, d, 1n+(1n+bp))), 1n+bp) == True{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+j:
      match_step_s(M.powers(j, q, d, 1n+(1n+bp)), q, d, bp)

def absurd_cmp(-T: Type, e: {LT{} == EQ{} : Cmp}) -> T:
  absurd_ft(T, Equal.sym(Bool, True{}, False{}, Equal.cong(Cmp, Bool, c => Cmp.is_lt(c), LT{}, EQ{}, e)))

def absurd_cmp2(-T: Type, e: {GT{} == EQ{} : Cmp}) -> T:
  absurd_ft(T, Equal.sym(Bool, True{}, False{}, Equal.cong(Cmp, Bool, c => Cmp.is_gt(c), GT{}, EQ{}, e)))


# cmp on digit lists

def cmp_lt_of(+p: Nat, +q: Nat, h: {Nat.is_lt(p, q) == True{} : Bool}) -> {Nat.cmp(p, q) == LT{} : Cmp}:
  match p q:
    case 0n 0n:
      absurd_ft({Nat.cmp(0n, 0n) == LT{} : Cmp}, h)
    case 0n 1n+qp:
      {==}
    case 1n+pp 0n:
      absurd_ft({Nat.cmp(1n+pp, 0n) == LT{} : Cmp}, h)
    case 1n+pp 1n+qp:
      cmp_lt_of(pp, qp, h)

def cmp_gt_of(+p: Nat, +q: Nat, h: {Nat.is_lt(q, p) == True{} : Bool}) -> {Nat.cmp(p, q) == GT{} : Cmp}:
  match p q:
    case 0n 0n:
      absurd_ft({Nat.cmp(0n, 0n) == GT{} : Cmp}, h)
    case 0n 1n+qp:
      absurd_ft({Nat.cmp(0n, 1n+qp) == GT{} : Cmp}, h)
    case 1n+pp 0n:
      {==}
    case 1n+pp 1n+qp:
      cmp_gt_of(pp, qp, h)

def cmp_eq_of(+p: Nat, +q: Nat, h: {Nat.cmp(p, q) == EQ{} : Cmp}) -> {p == q : Nat}:
  match p q:
    case 0n 0n:
      {==}
    case 0n 1n+qp:
      absurd_cmp({0n == 1n+qp : Nat}, h)
    case 1n+pp 0n:
      absurd_cmp2({1n+pp == 0n : Nat}, h)
    case 1n+pp 1n+qp:
      Equal.cong(Nat, Nat, z => 1n+z, pp, qp, cmp_eq_of(pp, qp, h))

def cmp_cancel_l(+z: Nat, +x: Nat, +y: Nat) -> {Nat.cmp(Nat.add(z, x), Nat.add(z, y)) == Nat.cmp(x, y) : Cmp}:
  match z:
    case 0n:
      {==}
    case 1n+zp:
      cmp_cancel_l(zp, x, y)


def lt_pair(+X: Nat, +Y: Nat, +x: Nat, +y: Nat, +bp: Nat, hx: {Nat.is_le(x, 1n+bp) == True{} : Bool}, hlt: {Nat.is_lt(X, Y) == True{} : Bool}) -> {Nat.is_lt(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y))) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_lt(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y))), Nat.is_le(1n+Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y))), True{},
    Equal.sym(Bool, Nat.is_le(1n+Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y))), Nat.is_lt(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y))), N.Nat.lt_is_succ_le(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y)))),
    N.Nat.le_trans(1n+Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.mul(1n+(1n+bp), Y), Nat.add(y, Nat.mul(1n+(1n+bp), Y)),
      N.Nat.le_trans(1n+Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(1n+(1n+bp), Nat.mul(1n+(1n+bp), X)), Nat.mul(1n+(1n+bp), Y),
        N.Nat.add_le_add(1n+x, 1n+(1n+bp), Nat.mul(1n+(1n+bp), X), Nat.mul(1n+(1n+bp), X), hx, N.Nat.le_refl(Nat.mul(1n+(1n+bp), X))),
        %N.Nat.mul_succ_r(1n+(1n+bp), X) : {Nat.is_le(_, Nat.mul(1n+(1n+bp), Y)) == True{} : Bool}
        le_mul_l(1n+X, Y, 1n+(1n+bp), Equal.trans(Bool, Nat.is_le(1n+X, Y), Nat.is_lt(X, Y), True{}, N.Nat.lt_is_succ_le(X, Y), hlt))),
      N.Nat.le_add_left(Nat.mul(1n+(1n+bp), Y), y, Nat.mul(1n+(1n+bp), Y), N.Nat.le_refl(Nat.mul(1n+(1n+bp), Y)))))


def absurd_c3(-T: Type, e: {EQ{} == LT{} : Cmp}) -> T:
  absurd_ft(T, Equal.cong(Cmp, Bool, c => Cmp.is_lt(c), EQ{}, LT{}, e))

def absurd_c4(-T: Type, e: {GT{} == LT{} : Cmp}) -> T:
  absurd_ft(T, Equal.cong(Cmp, Bool, c => Cmp.is_lt(c), GT{}, LT{}, e))

def absurd_c5(-T: Type, e: {EQ{} == GT{} : Cmp}) -> T:
  absurd_ft(T, Equal.cong(Cmp, Bool, c => Cmp.is_gt(c), EQ{}, GT{}, e))

def absurd_c6(-T: Type, e: {LT{} == GT{} : Cmp}) -> T:
  absurd_ft(T, Equal.cong(Cmp, Bool, c => Cmp.is_gt(c), LT{}, GT{}, e))

def lt_of_cmp(+X: Nat, +Y: Nat, h: {Nat.cmp(X, Y) == LT{} : Cmp}) -> {Nat.is_lt(X, Y) == True{} : Bool}:
  match X Y:
    case 0n 0n:
      absurd_c3({Nat.is_lt(0n, 0n) == True{} : Bool}, h)
    case 0n 1n+qp:
      {==}
    case 1n+pp 0n:
      absurd_c4({Nat.is_lt(1n+pp, 0n) == True{} : Bool}, h)
    case 1n+pp 1n+qp:
      lt_of_cmp(pp, qp, h)

def gt_of_cmp(+X: Nat, +Y: Nat, h: {Nat.cmp(X, Y) == GT{} : Cmp}) -> {Nat.is_lt(Y, X) == True{} : Bool}:
  match X Y:
    case 0n 0n:
      absurd_c5({Nat.is_lt(0n, 0n) == True{} : Bool}, h)
    case 0n 1n+qp:
      absurd_c6({Nat.is_lt(1n+qp, 0n) == True{} : Bool}, h)
    case 1n+pp 0n:
      {==}
    case 1n+pp 1n+qp:
      gt_of_cmp(pp, qp, h)

def cmp_key(+t: Cmp, +X: Nat, +Y: Nat, +x: Nat, +y: Nat, +bp: Nat, hx: {Nat.is_le(x, 1n+bp) == True{} : Bool}, hy: {Nat.is_le(y, 1n+bp) == True{} : Bool}, h: {Nat.cmp(X, Y) == t : Cmp}) -> {M.fin(t, x, y) == Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y))) : Cmp}:
  match t:
    case LT{}:
      Equal.sym(Cmp, Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y))), LT{}, cmp_lt_of(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y)), lt_pair(X, Y, x, y, bp, hx, lt_of_cmp(X, Y, h))))
    case EQ{}:
      %cmp_eq_of(X, Y, h) : {Nat.cmp(x, y) == Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), _))) : Cmp}
      %N.Nat.add_comm(Nat.mul(1n+(1n+bp), X), x) : {Nat.cmp(x, y) == Nat.cmp(_, Nat.add(y, Nat.mul(1n+(1n+bp), X))) : Cmp}
      %N.Nat.add_comm(Nat.mul(1n+(1n+bp), X), y) : {Nat.cmp(x, y) == Nat.cmp(Nat.add(Nat.mul(1n+(1n+bp), X), x), _) : Cmp}
      Equal.sym(Cmp, Nat.cmp(Nat.add(Nat.mul(1n+(1n+bp), X), x), Nat.add(Nat.mul(1n+(1n+bp), X), y)), Nat.cmp(x, y), cmp_cancel_l(Nat.mul(1n+(1n+bp), X), x, y))
    case GT{}:
      Equal.sym(Cmp, Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y))), GT{}, cmp_gt_of(Nat.add(x, Nat.mul(1n+(1n+bp), X)), Nat.add(y, Nat.mul(1n+(1n+bp), Y)), lt_pair(Y, X, y, x, bp, hy, gt_of_cmp(X, Y, h))))


def cmp_val(+a: +List<Nat>, +b: +List<Nat>, +bp: Nat, +ha: {Laws.small(a, 1n+bp) == True{} : Bool}, +hb: {Laws.small(b, 1n+bp) == True{} : Bool}) -> {M.cmp(a, b) == Nat.cmp(Laws.val(a, 1n+(1n+bp)), Laws.val(b, 1n+(1n+bp))) : Cmp}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} y <> ys:
      %Equal.sym(Cmp, M.cmp(Nil{}, ys), Nat.cmp(0n, Laws.val(ys, 1n+(1n+bp))), cmp_val(Nil{}, ys, bp, {==}, N.Bool.and_r(Nat.is_le(y, 1n+bp), Laws.small(ys, 1n+bp), hb))) : {M.fin(_, 0n, y) == Nat.cmp(0n, Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))) : Cmp}
      Equal.trans(Cmp, M.fin(Nat.cmp(0n, Laws.val(ys, 1n+(1n+bp))), 0n, y), Nat.cmp(Nat.add(0n, Nat.mul(1n+(1n+bp), 0n)), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), Nat.cmp(0n, Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))),
        cmp_key(Nat.cmp(0n, Laws.val(ys, 1n+(1n+bp))), 0n, Laws.val(ys, 1n+(1n+bp)), 0n, y, bp, N.Nat.zero_le(1n+bp), N.Bool.and_l(Nat.is_le(y, 1n+bp), Laws.small(ys, 1n+bp), hb), {==}),
        Equal.cong(Nat, Cmp, z => Nat.cmp(z, Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))), Nat.add(0n, Nat.mul(1n+(1n+bp), 0n)), 0n, N.Nat.mul_zero_r(1n+(1n+bp))))
    case x <> xs Nil{}:
      %Equal.sym(Cmp, M.cmp(xs, Nil{}), Nat.cmp(Laws.val(xs, 1n+(1n+bp)), 0n), cmp_val(xs, Nil{}, bp, N.Bool.and_r(Nat.is_le(x, 1n+bp), Laws.small(xs, 1n+bp), ha), {==})) : {M.fin(_, x, 0n) == Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), 0n) : Cmp}
      Equal.trans(Cmp, M.fin(Nat.cmp(Laws.val(xs, 1n+(1n+bp)), 0n), x, 0n), Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), Nat.add(0n, Nat.mul(1n+(1n+bp), 0n))), Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), 0n),
        cmp_key(Nat.cmp(Laws.val(xs, 1n+(1n+bp)), 0n), Laws.val(xs, 1n+(1n+bp)), 0n, x, 0n, bp, N.Bool.and_l(Nat.is_le(x, 1n+bp), Laws.small(xs, 1n+bp), ha), N.Nat.zero_le(1n+bp), {==}),
        Equal.cong(Nat, Cmp, z => Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), z), Nat.add(0n, Nat.mul(1n+(1n+bp), 0n)), 0n, N.Nat.mul_zero_r(1n+(1n+bp))))
    case x <> xs y <> ys:
      %Equal.sym(Cmp, M.cmp(xs, ys), Nat.cmp(Laws.val(xs, 1n+(1n+bp)), Laws.val(ys, 1n+(1n+bp))), cmp_val(xs, ys, bp, N.Bool.and_r(Nat.is_le(x, 1n+bp), Laws.small(xs, 1n+bp), ha), N.Bool.and_r(Nat.is_le(y, 1n+bp), Laws.small(ys, 1n+bp), hb))) : {M.fin(_, x, y) == Nat.cmp(Nat.add(x, Nat.mul(1n+(1n+bp), Laws.val(xs, 1n+(1n+bp)))), Nat.add(y, Nat.mul(1n+(1n+bp), Laws.val(ys, 1n+(1n+bp))))) : Cmp}
      cmp_key(Nat.cmp(Laws.val(xs, 1n+(1n+bp)), Laws.val(ys, 1n+(1n+bp))), Laws.val(xs, 1n+(1n+bp)), Laws.val(ys, 1n+(1n+bp)), x, y, bp, N.Bool.and_l(Nat.is_le(x, 1n+bp), Laws.small(xs, 1n+bp), ha), N.Bool.and_l(Nat.is_le(y, 1n+bp), Laws.small(ys, 1n+bp), hb), {==})


# The quotient search


def pow2_is(+j: Nat) -> {M.pow2(j) == 1n+Laws.wk(j) : Nat}:
  match j:
    case 0n:
      {==}
    case 1n+i:
      %Equal.sym(Nat, M.pow2(i), 1n+Laws.wk(i), pow2_is(i)) : {Nat.mul(2n, _) == 1n+(1n+Nat.add(Laws.wk(i), Laws.wk(i))) : Nat}
      eqt(Nat.mul(2n, 1n+Laws.wk(i)), 1n+Nat.add(Laws.wk(i), Nat.add(1n+Laws.wk(i), 0n)), 1n+Nat.add(Laws.wk(i), 1n+Laws.wk(i)), 1n+(1n+Nat.add(Laws.wk(i), Laws.wk(i))),
        {==},
        Equal.cong(Nat, Nat, z => 1n+Nat.add(Laws.wk(i), z), Nat.add(1n+Laws.wk(i), 0n), 1n+Laws.wk(i), N.Nat.add_zero_r(1n+Laws.wk(i))),
        Equal.cong(Nat, Nat, z => 1n+z, Nat.add(Laws.wk(i), 1n+Laws.wk(i)), 1n+Nat.add(Laws.wk(i), Laws.wk(i)), N.Nat.add_succ_r(Laws.wk(i), Laws.wk(i))))

def le_to_contra(-T: Type, +x: Bool, h1: {x == True{} : Bool}, h2: {x == False{} : Bool}) -> T:
  absurd_ft(T, Equal.trans(Bool, False{}, x, True{}, Equal.sym(Bool, x, False{}, h2), h1))

def div_fwd(+c: Nat, +dp: Nat, +V: Nat, bb: Bool, h: {Nat.is_le(Nat.mul(c, 1n+dp), V) == True{} : Bool}, hb: {Nat.is_le(c, Nat.div(V, 1n+dp)) == bb : Bool}) -> {Nat.is_le(c, Nat.div(V, 1n+dp)) == True{} : Bool}:
  match bb:
    case True{}:
      hb
    case False{}:
      le_to_contra({Nat.is_le(c, Nat.div(V, 1n+dp)) == True{} : Bool}, Nat.is_le(Nat.mul(1n+Nat.div(V, 1n+dp), 1n+dp), V),
        N.Nat.le_trans(Nat.mul(1n+Nat.div(V, 1n+dp), 1n+dp), Nat.mul(c, 1n+dp), V,
          le_mul_r(1n+Nat.div(V, 1n+dp), c, 1n+dp, Equal.trans(Bool, Nat.is_le(1n+Nat.div(V, 1n+dp), c), Nat.is_lt(Nat.div(V, 1n+dp), c), True{}, N.Nat.lt_is_succ_le(Nat.div(V, 1n+dp), c), N.Nat.not_le_gives_lt(Nat.div(V, 1n+dp), c, hb))),
          h),
        N.Nat.lt_gives_not_le(V, Nat.mul(1n+Nat.div(V, 1n+dp), 1n+dp), N.Nat.div_not_one_fewer(V, dp)))

def div_bwd(+c: Nat, +dp: Nat, +V: Nat, h: {Nat.is_le(c, Nat.div(V, 1n+dp)) == True{} : Bool}) -> {Nat.is_le(Nat.mul(c, 1n+dp), V) == True{} : Bool}:
  N.Nat.le_trans(Nat.mul(c, 1n+dp), Nat.mul(Nat.div(V, 1n+dp), 1n+dp), V, le_mul_r(c, Nat.div(V, 1n+dp), 1n+dp, h), N.Nat.div_not_more(V, dp))

def div_iff_case(+t: Bool, +u: Bool, +c: Nat, +dp: Nat, +V: Nat, +ht: {Nat.is_le(Nat.mul(c, 1n+dp), V) == t : Bool}, +hu: {Nat.is_le(c, Nat.div(V, 1n+dp)) == u : Bool}) -> {t == u : Bool}:
  match t u:
    case True{} True{}:
      {==}
    case True{} False{}:
      le_to_contra({True{} == False{} : Bool}, Nat.is_le(c, Nat.div(V, 1n+dp)), div_fwd(c, dp, V, False{}, ht, hu), hu)
    case False{} True{}:
      le_to_contra({False{} == True{} : Bool}, Nat.is_le(Nat.mul(c, 1n+dp), V), div_bwd(c, dp, V, hu), ht)
    case False{} False{}:
      {==}

def div_iff(+c: Nat, +dp: Nat, +V: Nat) -> {Nat.is_le(Nat.mul(c, 1n+dp), V) == Nat.is_le(c, Nat.div(V, 1n+dp)) : Bool}:
  div_iff_case(Nat.is_le(Nat.mul(c, 1n+dp), V), Nat.is_le(c, Nat.div(V, 1n+dp)), c, dp, V, {==}, {==})


def mulshape(+up: Nat, +c: Nat) -> {Nat.mul(1n+up, Nat.mul(2n, c)) == Nat.mul(c, 1n+(1n+Nat.mul(up, 2n))) : Nat}:
  Equal.trans(Nat, Nat.mul(1n+up, Nat.mul(2n, c)), Nat.mul(Nat.mul(1n+up, 2n), c), Nat.mul(c, 1n+(1n+Nat.mul(up, 2n))),
    N.Nat.mul_assoc(1n+up, 2n, c),
    N.Nat.mul_comm(Nat.mul(1n+up, 2n), c))

def eqb(+a: Bool, +b: Bool, +c: Bool, +d: Bool, p: {a == b : Bool}, q: {b == c : Bool}, r: {c == d : Bool}) -> {a == d : Bool}:
  Equal.trans(Bool, a, c, d, Equal.trans(Bool, a, b, c, p, q), r)

def val_two(+s: +List<Nat>, +c: Nat, +bp: Nat, +up: Nat, hU: {Laws.val(s, 1n+(1n+bp)) == 1n+up : Nat}) -> {Laws.val(M.muladd(s, Nat.mul(2n, c), Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)) == Nat.mul(c, 1n+(1n+Nat.mul(up, 2n))) : Nat}:
  eqt(Laws.val(M.muladd(s, Nat.mul(2n, c), Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c)), 0n), 0n), Nat.mul(1n+up, Nat.mul(2n, c)), Nat.mul(c, 1n+(1n+Nat.mul(up, 2n))),
    Equal.trans(Nat, Laws.val(M.muladd(s, Nat.mul(2n, c), Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c)), 0n), 0n), Nat.add(Nat.add(Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c)), 0n), 0n), muladd_val(s, Nat.mul(2n, c), Nil{}, 0n, bp), {==}),
    Equal.trans(Nat, Nat.add(Nat.add(Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c)), 0n), 0n), Nat.add(Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c)), 0n), Nat.mul(1n+up, Nat.mul(2n, c)),
      N.Nat.add_zero_r(Nat.add(Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c)), 0n)),
      Equal.trans(Nat, Nat.add(Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c)), 0n), Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c)), Nat.mul(1n+up, Nat.mul(2n, c)),
        N.Nat.add_zero_r(Nat.mul(Laws.val(s, 1n+(1n+bp)), Nat.mul(2n, c))),
        Equal.cong(Nat, Nat, z => Nat.mul(z, Nat.mul(2n, c)), Laws.val(s, 1n+(1n+bp)), 1n+up, hU))),
    mulshape(up, c))


def test_is(+m: Nat, +j: Nat, +s: +List<Nat>, +n: +List<Nat>, +bp: Nat, +up: Nat, hs: {Laws.small(s, 1n+bp) == True{} : Bool}, hn: {Laws.small(n, 1n+bp) == True{} : Bool}, hU: {Laws.val(s, 1n+(1n+bp)) == 1n+up : Nat}) -> {M.no_more(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), n) == Nat.is_le(Nat.add(m, M.pow2(j)), Nat.div(Laws.val(n, 1n+(1n+bp)), 1n+(1n+Nat.mul(up, 2n)))) : Bool}:
  eqb(M.no_more(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), n), Nat.is_le(Laws.val(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Laws.val(n, 1n+(1n+bp))), Nat.is_le(Nat.mul(Nat.add(m, M.pow2(j)), 1n+(1n+Nat.mul(up, 2n))), Laws.val(n, 1n+(1n+bp))), Nat.is_le(Nat.add(m, M.pow2(j)), Nat.div(Laws.val(n, 1n+(1n+bp)), 1n+(1n+Nat.mul(up, 2n)))),
    Equal.cong(Cmp, Bool, z => Cmp.is_le(z), M.cmp(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), n), Nat.cmp(Laws.val(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Laws.val(n, 1n+(1n+bp))), cmp_val(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), n, bp, muladd_small(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, bp), hn)),
    Equal.cong(Nat, Bool, z => Nat.is_le(z, Laws.val(n, 1n+(1n+bp))), Laws.val(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.mul(Nat.add(m, M.pow2(j)), 1n+(1n+Nat.mul(up, 2n))), val_two(s, Nat.add(m, M.pow2(j)), bp, up, hU)),
    div_iff(Nat.add(m, M.pow2(j)), 1n+Nat.mul(up, 2n), Laws.val(n, 1n+(1n+bp))))



def qq(+n: +List<Nat>, +bp: Nat, +up: Nat) -> Nat:
  Nat.div(Laws.val(n, 1n+(1n+bp)), 1n+(1n+Nat.mul(up, 2n)))

def qtarget(+bm: Bool, +m: Nat, +w: Nat, +Q: Nat) -> Nat:
  match bm:
    case True{}:
      Nat.min(Nat.add(m, w), Q)
    case False{}:
      m

def topc(+k: Nat, +m: Nat, +Q: Nat) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n+j:
      Nat.is_le(Nat.add(m, M.pow2(j)), Q)

def nm_is(+bb: Bool, +m: Nat, +j: Nat, +s: +List<Nat>, +n: +List<Nat>, +bp: Nat, +up: Nat, hs: {Laws.small(s, 1n+bp) == True{} : Bool}, hn: {Laws.small(n, 1n+bp) == True{} : Bool}, hU: {Laws.val(s, 1n+(1n+bp)) == 1n+up : Nat}, hb: {Nat.is_le(Nat.add(m, M.pow2(j)), qq(n, bp, up)) == bb : Bool}) -> {M.next_m(m, j, s, n, 1n+(1n+bp)) == M.pick(bb, m, Nat.add(m, M.pow2(j))) : Nat}:
  Equal.cong(Bool, Nat, z => M.pick(z, m, Nat.add(m, M.pow2(j))), M.no_more(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), n), bb,
    Equal.trans(Bool, M.no_more(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), Nil{}, 0n, 1n+(1n+bp)), n), Nat.is_le(Nat.add(m, M.pow2(j)), qq(n, bp, up)), bb, test_is(m, j, s, n, bp, up, hs, hn, hU), hb))


def arith_tt(+m: Nat, +j: Nat) -> {Nat.add(Nat.add(m, M.pow2(j)), Laws.wk(j)) == Nat.add(m, Laws.wk(1n+j)) : Nat}:
  %Equal.sym(Nat, M.pow2(j), 1n+Laws.wk(j), pow2_is(j)) : {Nat.add(Nat.add(m, _), Laws.wk(j)) == Nat.add(m, Laws.wk(1n+j)) : Nat}
  N.Nat.add_assoc(m, 1n+Laws.wk(j), Laws.wk(j))

def qle1(+m: Nat, +j: Nat, +Q: Nat, hb: {Nat.is_le(Nat.add(m, M.pow2(j)), Q) == False{} : Bool}) -> {Nat.is_le(Q, Nat.add(m, Laws.wk(j))) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_le(1n+Q, 1n+Nat.add(m, Laws.wk(j))), Nat.is_lt(Q, 1n+Nat.add(m, Laws.wk(j))), True{},
    N.Nat.lt_is_succ_le(Q, 1n+Nat.add(m, Laws.wk(j))),
    Equal.trans(Bool, Nat.is_lt(Q, 1n+Nat.add(m, Laws.wk(j))), Nat.is_lt(Q, Nat.add(m, M.pow2(j))), True{},
      Equal.cong(Nat, Bool, z => Nat.is_lt(Q, z), 1n+Nat.add(m, Laws.wk(j)), Nat.add(m, M.pow2(j)),
        Equal.sym(Nat, Nat.add(m, M.pow2(j)), 1n+Nat.add(m, Laws.wk(j)),
          Equal.trans(Nat, Nat.add(m, M.pow2(j)), Nat.add(m, 1n+Laws.wk(j)), 1n+Nat.add(m, Laws.wk(j)),
            Equal.cong(Nat, Nat, z => Nat.add(m, z), M.pow2(j), 1n+Laws.wk(j), pow2_is(j)),
            N.Nat.add_succ_r(m, Laws.wk(j))))),
      N.Nat.not_le_gives_lt(Q, Nat.add(m, M.pow2(j)), hb)))

def qmin_ff(+m: Nat, +j: Nat, +Q: Nat, +hb: {Nat.is_le(Nat.add(m, M.pow2(j)), Q) == False{} : Bool}) -> {Nat.min(Nat.add(m, Laws.wk(j)), Q) == Nat.min(Nat.add(m, Laws.wk(1n+j)), Q) : Nat}:
  eqt(Nat.min(Nat.add(m, Laws.wk(j)), Q), Q, Q, Nat.min(Nat.add(m, Laws.wk(1n+j)), Q),
    N.Nat.min_when_ge(Nat.add(m, Laws.wk(j)), Q, qle1(m, j, Q, hb)),
    {==},
    Equal.sym(Nat, Nat.min(Nat.add(m, Laws.wk(1n+j)), Q), Q, N.Nat.min_when_ge(Nat.add(m, Laws.wk(1n+j)), Q,
      N.Nat.le_trans(Q, Nat.add(m, Laws.wk(j)), Nat.add(m, Laws.wk(1n+j)), qle1(m, j, Q, hb),
        N.Nat.add_le_add(m, m, Laws.wk(j), Laws.wk(1n+j), N.Nat.le_refl(m), N.Nat.le_succ(Laws.wk(j), Nat.add(Laws.wk(j), Laws.wk(j)), N.Nat.le_add_right(Laws.wk(j), Laws.wk(j), Laws.wk(j), N.Nat.le_refl(Laws.wk(j)))))))))



def quot_gen(+k: Nat, +m: Nat, +bm: Bool, +bb: Bool, +s: +List<Nat>, +n: +List<Nat>, +bp: Nat, +up: Nat, +hs: {Laws.small(s, 1n+bp) == True{} : Bool}, +hn: {Laws.small(n, 1n+bp) == True{} : Bool}, +hU: {Laws.val(s, 1n+(1n+bp)) == 1n+up : Nat}, +hm: {Nat.is_le(m, qq(n, bp, up)) == bm : Bool}, +hb: {topc(k, m, qq(n, bp, up)) == bb : Bool}) -> {M.quotient(k, m, s, n, 1n+(1n+bp)) == qtarget(bm, m, Laws.wk(k), qq(n, bp, up)) : Nat}:
  match k:
    case 0n:
      match bm:
        case True{}:
          Equal.sym(Nat, Nat.min(Nat.add(m, 0n), qq(n, bp, up)), m,
            eqt(Nat.min(Nat.add(m, 0n), qq(n, bp, up)), Nat.min(m, qq(n, bp, up)), m, m,
              Equal.cong(Nat, Nat, z => Nat.min(z, qq(n, bp, up)), Nat.add(m, 0n), m, N.Nat.add_zero_r(m)),
              N.Nat.min_when_le(m, qq(n, bp, up), hm),
              {==}))
        case False{}:
          {==}
    case 1n+j:
      match bm bb:
        case True{} True{}:
          %Equal.sym(Nat, M.next_m(m, j, s, n, 1n+(1n+bp)), M.pick(True{}, m, Nat.add(m, M.pow2(j))), nm_is(True{}, m, j, s, n, bp, up, hs, hn, hU, hb)) : {M.quotient(j, _, s, n, 1n+(1n+bp)) == qtarget(True{}, m, Laws.wk(1n+j), qq(n, bp, up)) : Nat}
          eqt(M.quotient(j, Nat.add(m, M.pow2(j)), s, n, 1n+(1n+bp)), Nat.min(Nat.add(Nat.add(m, M.pow2(j)), Laws.wk(j)), qq(n, bp, up)), Nat.min(Nat.add(m, Laws.wk(1n+j)), qq(n, bp, up)), Nat.min(Nat.add(m, Laws.wk(1n+j)), qq(n, bp, up)),
            quot_gen(j, Nat.add(m, M.pow2(j)), True{}, topc(j, Nat.add(m, M.pow2(j)), qq(n, bp, up)), s, n, bp, up, hs, hn, hU, hb, {==}),
            Equal.cong(Nat, Nat, z => Nat.min(z, qq(n, bp, up)), Nat.add(Nat.add(m, M.pow2(j)), Laws.wk(j)), Nat.add(m, Laws.wk(1n+j)), arith_tt(m, j)),
            {==})
        case True{} False{}:
          %Equal.sym(Nat, M.next_m(m, j, s, n, 1n+(1n+bp)), M.pick(False{}, m, Nat.add(m, M.pow2(j))), nm_is(False{}, m, j, s, n, bp, up, hs, hn, hU, hb)) : {M.quotient(j, _, s, n, 1n+(1n+bp)) == qtarget(True{}, m, Laws.wk(1n+j), qq(n, bp, up)) : Nat}
          eqt(M.quotient(j, m, s, n, 1n+(1n+bp)), Nat.min(Nat.add(m, Laws.wk(j)), qq(n, bp, up)), Nat.min(Nat.add(m, Laws.wk(1n+j)), qq(n, bp, up)), Nat.min(Nat.add(m, Laws.wk(1n+j)), qq(n, bp, up)),
            quot_gen(j, m, True{}, topc(j, m, qq(n, bp, up)), s, n, bp, up, hs, hn, hU, hm, {==}),
            qmin_ff(m, j, qq(n, bp, up), hb),
            {==})
        case False{} True{}:
          %Equal.sym(Nat, M.next_m(m, j, s, n, 1n+(1n+bp)), M.pick(True{}, m, Nat.add(m, M.pow2(j))), nm_is(True{}, m, j, s, n, bp, up, hs, hn, hU, hb)) : {M.quotient(j, _, s, n, 1n+(1n+bp)) == qtarget(False{}, m, Laws.wk(1n+j), qq(n, bp, up)) : Nat}
          le_to_contra({M.quotient(j, Nat.add(m, M.pow2(j)), s, n, 1n+(1n+bp)) == m : Nat}, Nat.is_le(m, qq(n, bp, up)),
            N.Nat.le_trans(m, Nat.add(m, M.pow2(j)), qq(n, bp, up), N.Nat.le_add_right(m, m, M.pow2(j), N.Nat.le_refl(m)), hb), hm)
        case False{} False{}:
          %Equal.sym(Nat, M.next_m(m, j, s, n, 1n+(1n+bp)), M.pick(False{}, m, Nat.add(m, M.pow2(j))), nm_is(False{}, m, j, s, n, bp, up, hs, hn, hU, hb)) : {M.quotient(j, _, s, n, 1n+(1n+bp)) == qtarget(False{}, m, Laws.wk(1n+j), qq(n, bp, up)) : Nat}
          quot_gen(j, m, False{}, topc(j, m, qq(n, bp, up)), s, n, bp, up, hs, hn, hU, hm, {==})

# Payment: positivity of the divisor

def qpow_pos(+q: Nat, +j: Nat, +hq: {Nat.is_le(1n, q) == True{} : Bool}) -> {Nat.is_le(1n, Laws.qpow(q, j)) == True{} : Bool}:
  match j:
    case 0n:
      {==}
    case 1n+i:
      mul_mono(1n, Laws.qpow(q, i), 1n, q, qpow_pos(q, i, hq), hq)

def tn_pos(+q: Nat, +d: Nat, +nn: Nat, +hq: {Nat.is_le(1n, q) == True{} : Bool}) -> {Nat.is_le(1n, Laws.tn(q, d, 1n+nn)) == True{} : Bool}:
  N.Nat.le_trans(1n, Laws.qpow(q, nn), Nat.add(Nat.mul(Laws.tn(q, d, nn), d), Laws.qpow(q, nn)),
    qpow_pos(q, nn, hq),
    %N.Nat.add_comm(Laws.qpow(q, nn), Nat.mul(Laws.tn(q, d, nn), d)) : {Nat.is_le(Laws.qpow(q, nn), _) == True{} : Bool}
    N.Nat.le_add_right(Laws.qpow(q, nn), Laws.qpow(q, nn), Nat.mul(Laws.tn(q, d, nn), d), N.Nat.le_refl(Laws.qpow(q, nn))))

def u_pos(+q: Nat, +d: Nat, +nn: Nat, +hq: {Nat.is_le(1n, q) == True{} : Bool}, +hd: {Nat.is_le(1n, d) == True{} : Bool}) -> {Nat.is_le(1n, Nat.mul(Laws.tn(q, d, 1n+nn), d)) == True{} : Bool}:
  mul_mono(1n, Laws.tn(q, d, 1n+nn), 1n, d, tn_pos(q, d, nn, hq), hd)

def u_succ(+U: Nat, +h: {Nat.is_le(1n, U) == True{} : Bool}) -> {U == 1n+Nat.sub(U, 1n) : Nat}:
  Equal.sym(Nat, 1n+Nat.sub(U, 1n), U, N.Nat.add_then_sub(U, 1n, h))


# Payment: the two lists the search works on

def valS(+dp: Nat, +bp: Nat, +x: Nat, +nn: Nat) -> {Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)) == Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp) : Nat}:
  eqt(Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(Laws.val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), 1n+dp), 0n), 0n), Nat.mul(Laws.val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), 1n+dp), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp),
    muladd_val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, bp),
    Equal.trans(Nat, Nat.add(Nat.add(Nat.mul(Laws.val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), 1n+dp), 0n), 0n), Nat.add(Nat.mul(Laws.val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), 1n+dp), 0n), Nat.mul(Laws.val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), 1n+dp),
      N.Nat.add_zero_r(Nat.add(Nat.mul(Laws.val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), 1n+dp), 0n)), N.Nat.add_zero_r(Nat.mul(Laws.val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), 1n+dp))),
    Equal.cong(Nat, Nat, z => Nat.mul(z, 1n+dp), Laws.val(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), powers_sum_val(1n+nn, Nat.add(1n+dp, x), 1n+dp, bp)))

def valNN(+p: Nat, +dp: Nat, +bp: Nat, +x: Nat, +nn: Nat) -> {Laws.val(M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), 1n+(1n+bp)) == Nat.add(Nat.mul(Laws.qpow(Nat.add(1n+dp, x), 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp)) : Nat}:
  eqt(Laws.val(M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(Nat.mul(Laws.val(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), Nat.mul(2n, p)), Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp))), 0n), Nat.add(Nat.mul(Laws.val(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), Nat.mul(2n, p)), Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp))), Nat.add(Nat.mul(Laws.qpow(Nat.add(1n+dp, x), 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp)),
    muladd_val(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, bp),
    N.Nat.add_zero_r(Nat.add(Nat.mul(Laws.val(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), Nat.mul(2n, p)), Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)))),
    Equal.trans(Nat, Nat.add(Nat.mul(Laws.val(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), Nat.mul(2n, p)), Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp))), Nat.add(Nat.mul(Laws.qpow(Nat.add(1n+dp, x), 1n+nn), Nat.mul(2n, p)), Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp))), Nat.add(Nat.mul(Laws.qpow(Nat.add(1n+dp, x), 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp)),
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(z, Nat.mul(2n, p)), Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp))), Laws.val(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+(1n+bp)), Laws.qpow(Nat.add(1n+dp, x), 1n+nn), powers_val(1n+nn, Nat.add(1n+dp, x), 1n+dp, bp)),
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(Laws.qpow(Nat.add(1n+dp, x), 1n+nn), Nat.mul(2n, p)), z), Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), valS(dp, bp, x, nn))))


def pay_unfold(+w: M.Pw, +bits: Nat, +p: Nat, +d: Nat, +bp: Nat) -> {M.payment_of(bits, p, w, d, 1n+(1n+bp)) == M.quotient(bits, 0n, M.muladd(Laws.pws(w), d, Nil{}, 0n, 1n+(1n+bp)), M.muladd(Laws.pwp(w), Nat.mul(2n, p), M.muladd(Laws.pws(w), d, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), 1n+(1n+bp)) : Nat}:
  match w:
    case M.Pw{+power, +sum}:
      {==}

def Laws.the_payment_is_the_rounded_annuity(steps, kp, dp, bp, bits, p, x, nn):
  eqt(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x, 1n+nn), M.quotient(bits, 0n, M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.min(Laws.wk(bits), Nat.div(Laws.val(M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.mul(1n+(Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n)), 2n))), Nat.min(Laws.wk(bits), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn)),
    pay_unfold(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp)), bits, p, 1n+dp, bp),
    quot_gen(bits, 0n, True{}, topc(bits, 0n, qq(M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), bp, Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n))), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), bp, Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n), muladd_small(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, bp), muladd_small(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, bp),
      Equal.trans(Nat, Laws.val(M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n+(Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n)), valS(dp, bp, x, nn), u_succ(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), u_pos(Nat.add(1n+dp, x), 1n+dp, nn, N.Nat.zero_le(Nat.add(dp, x)), N.Nat.zero_le(dp)))),
      N.Nat.zero_le(qq(M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), bp, Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n))), {==}),
    Equal.trans(Nat, Nat.min(Laws.wk(bits), Nat.div(Laws.val(M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.mul(1n+(Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n)), 2n))), Nat.min(Laws.wk(bits), Nat.div(Nat.add(Nat.mul(Laws.qpow(Nat.add(1n+dp, x), 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp)), Nat.mul(1n+(Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n)), 2n))), Nat.min(Laws.wk(bits), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn)),
      Equal.cong(Nat, Nat, z => Nat.min(Laws.wk(bits), Nat.div(z, Nat.mul(1n+(Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n)), 2n))), Laws.val(M.muladd(Laws.pwp(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), Nat.mul(2n, p), M.muladd(Laws.pws(M.powers(1n+nn, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp))), 1n+dp, Nil{}, 0n, 1n+(1n+bp)), 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.mul(Laws.qpow(Nat.add(1n+dp, x), 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp)), valNN(p, dp, bp, x, nn)),
      Equal.cong(Nat, Nat, z => Nat.min(Laws.wk(bits), Nat.div(Nat.add(Nat.mul(Laws.qpow(Nat.add(1n+dp, x), 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp)), Nat.mul(z, 2n))), 1n+(Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n)), Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), Equal.sym(Nat, Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n+(Nat.sub(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), 1n)), u_succ(Nat.mul(Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+dp), u_pos(Nat.add(1n+dp, x), 1n+dp, nn, N.Nat.zero_le(Nat.add(dp, x)), N.Nat.zero_le(dp)))))))

# Payment is monotone in the rate: the cross-multiplication

def swap3(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(Nat.mul(a, b), c) == Nat.mul(Nat.mul(a, c), b) : Nat}:
  eqt(Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), Nat.mul(a, Nat.mul(c, b)), Nat.mul(Nat.mul(a, c), b),
    Equal.sym(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), N.Nat.mul_assoc(a, b, c)),
    Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(b, c), Nat.mul(c, b), N.Nat.mul_comm(b, c)),
    N.Nat.mul_assoc(a, c, b))

def perm4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.mul(Nat.mul(a, b), Nat.mul(c, d)) == Nat.mul(Nat.mul(a, c), Nat.mul(b, d)) : Nat}:
  eqt(Nat.mul(Nat.mul(a, b), Nat.mul(c, d)), Nat.mul(Nat.mul(Nat.mul(a, b), c), d), Nat.mul(Nat.mul(Nat.mul(a, c), b), d), Nat.mul(Nat.mul(a, c), Nat.mul(b, d)),
    N.Nat.mul_assoc(Nat.mul(a, b), c, d),
    Equal.cong(Nat, Nat, z => Nat.mul(z, d), Nat.mul(Nat.mul(a, b), c), Nat.mul(Nat.mul(a, c), b), swap3(a, b, c)),
    Equal.sym(Nat, Nat.mul(Nat.mul(a, c), Nat.mul(b, d)), Nat.mul(Nat.mul(Nat.mul(a, c), b), d), N.Nat.mul_assoc(Nat.mul(a, c), b, d)))

# C5: q1^n T_n(q2) <= q2^n T_n(q1), for q1 <= q2
def c5(+q1: Nat, +q2: Nat, +d: Nat, +n: Nat, +hq: {Nat.is_le(q1, q2) == True{} : Bool}) -> {Nat.is_le(Nat.mul(Laws.qpow(q1, n), Laws.tn(q2, d, n)), Nat.mul(Laws.qpow(q2, n), Laws.tn(q1, d, n))) == True{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+j:
      %Equal.sym(Nat, Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Nat.add(Nat.mul(Laws.tn(q2, d, j), d), Laws.qpow(q2, j))), Nat.add(Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Nat.mul(Laws.tn(q2, d, j), d)), Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Laws.qpow(q2, j))), N.Nat.mul_add_l(Nat.mul(Laws.qpow(q1, j), q1), Nat.mul(Laws.tn(q2, d, j), d), Laws.qpow(q2, j))) : {Nat.is_le(_, Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Nat.add(Nat.mul(Laws.tn(q1, d, j), d), Laws.qpow(q1, j)))) == True{} : Bool}
      %Equal.sym(Nat, Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Nat.add(Nat.mul(Laws.tn(q1, d, j), d), Laws.qpow(q1, j))), Nat.add(Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Nat.mul(Laws.tn(q1, d, j), d)), Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Laws.qpow(q1, j))), N.Nat.mul_add_l(Nat.mul(Laws.qpow(q2, j), q2), Nat.mul(Laws.tn(q1, d, j), d), Laws.qpow(q1, j))) : {Nat.is_le(Nat.add(Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Nat.mul(Laws.tn(q2, d, j), d)), Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Laws.qpow(q2, j))), _) == True{} : Bool}
      N.Nat.add_le_add(Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Nat.mul(Laws.tn(q2, d, j), d)), Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Nat.mul(Laws.tn(q1, d, j), d)), Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Laws.qpow(q2, j)), Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Laws.qpow(q1, j)),
        %Equal.sym(Nat, Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Nat.mul(Laws.tn(q2, d, j), d)), Nat.mul(Nat.mul(Laws.qpow(q1, j), Laws.tn(q2, d, j)), Nat.mul(q1, d)), perm4(Laws.qpow(q1, j), q1, Laws.tn(q2, d, j), d)) : {Nat.is_le(_, Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Nat.mul(Laws.tn(q1, d, j), d))) == True{} : Bool}
        %Equal.sym(Nat, Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Nat.mul(Laws.tn(q1, d, j), d)), Nat.mul(Nat.mul(Laws.qpow(q2, j), Laws.tn(q1, d, j)), Nat.mul(q2, d)), perm4(Laws.qpow(q2, j), q2, Laws.tn(q1, d, j), d)) : {Nat.is_le(Nat.mul(Nat.mul(Laws.qpow(q1, j), Laws.tn(q2, d, j)), Nat.mul(q1, d)), _) == True{} : Bool}
        mul_mono(Nat.mul(Laws.qpow(q1, j), Laws.tn(q2, d, j)), Nat.mul(Laws.qpow(q2, j), Laws.tn(q1, d, j)), Nat.mul(q1, d), Nat.mul(q2, d), c5(q1, q2, d, j, hq), mul_mono(q1, q2, d, d, hq, N.Nat.le_refl(d))),
        %Equal.sym(Nat, Nat.mul(Nat.mul(Laws.qpow(q1, j), q1), Laws.qpow(q2, j)), Nat.mul(Nat.mul(Laws.qpow(q1, j), Laws.qpow(q2, j)), q1), swap3(Laws.qpow(q1, j), q1, Laws.qpow(q2, j))) : {Nat.is_le(_, Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Laws.qpow(q1, j))) == True{} : Bool}
        %Equal.sym(Nat, Nat.mul(Nat.mul(Laws.qpow(q2, j), q2), Laws.qpow(q1, j)), Nat.mul(Nat.mul(Laws.qpow(q2, j), Laws.qpow(q1, j)), q2), swap3(Laws.qpow(q2, j), q2, Laws.qpow(q1, j))) : {Nat.is_le(Nat.mul(Nat.mul(Laws.qpow(q1, j), Laws.qpow(q2, j)), q1), _) == True{} : Bool}
        %N.Nat.mul_comm(Laws.qpow(q1, j), Laws.qpow(q2, j)) : {Nat.is_le(Nat.mul(Nat.mul(Laws.qpow(q1, j), Laws.qpow(q2, j)), q1), Nat.mul(_, q2)) == True{} : Bool}
        le_mul_l(q1, q2, Nat.mul(Laws.qpow(q1, j), Laws.qpow(q2, j)), hq))


# C6: a1 b2 <= a2 b1 gives a1 div b1 <= a2 div b2
def le_conv(+X: Nat, +X2: Nat, +Y: Nat, +Y2: Nat, ex: {X2 == X : Nat}, ey: {Y2 == Y : Nat}, h: {Nat.is_le(X, Y) == True{} : Bool}) -> {Nat.is_le(X2, Y2) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_le(X2, Y2), Nat.is_le(X, Y2), True{},
    Equal.cong(Nat, Bool, z => Nat.is_le(z, Y2), X2, X, ex),
    Equal.trans(Bool, Nat.is_le(X, Y2), Nat.is_le(X, Y), True{}, Equal.cong(Nat, Bool, z => Nat.is_le(X, z), Y2, Y, ey), h))

def c6(+a1: Nat, +a2: Nat, +b1p: Nat, +b2p: Nat, +h: {Nat.is_le(Nat.mul(a1, 1n+b2p), Nat.mul(a2, 1n+b1p)) == True{} : Bool}) -> {Nat.is_le(Nat.div(a1, 1n+b1p), Nat.div(a2, 1n+b2p)) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_le(Nat.div(a1, 1n+b1p), Nat.div(a2, 1n+b2p)), Nat.is_le(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p), a2), True{},
    Equal.sym(Bool, Nat.is_le(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p), a2), Nat.is_le(Nat.div(a1, 1n+b1p), Nat.div(a2, 1n+b2p)), div_iff(Nat.div(a1, 1n+b1p), b2p, a2)),
    Equal.trans(Bool, Nat.is_le(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p), a2), Nat.is_le(Nat.mul(1n+b1p, Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p)), Nat.mul(1n+b1p, a2)), True{},
      Equal.sym(Bool, Nat.is_le(Nat.mul(1n+b1p, Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p)), Nat.mul(1n+b1p, a2)), Nat.is_le(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p), a2), N.Nat.le_cancel_mul(b1p, Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p), a2)),
      le_conv(Nat.mul(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b1p), 1n+b2p), Nat.mul(1n+b1p, Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p)), Nat.mul(a2, 1n+b1p), Nat.mul(1n+b1p, a2),
        Equal.trans(Nat, Nat.mul(1n+b1p, Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p)), Nat.mul(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p), 1n+b1p), Nat.mul(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b1p), 1n+b2p),
          N.Nat.mul_comm(1n+b1p, Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p)),
          Equal.sym(Nat, Nat.mul(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b1p), 1n+b2p), Nat.mul(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b2p), 1n+b1p), swap3(Nat.div(a1, 1n+b1p), 1n+b1p, 1n+b2p))),
        N.Nat.mul_comm(1n+b1p, a2),
        N.Nat.le_trans(Nat.mul(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b1p), 1n+b2p), Nat.mul(a1, 1n+b2p), Nat.mul(a2, 1n+b1p),
          le_mul_r(Nat.mul(Nat.div(a1, 1n+b1p), 1n+b1p), a1, 1n+b2p, N.Nat.div_not_more(a1, b1p)), h))))


# Payment is monotone in the rate: the annuity

def ann_denom(+q: Nat, +dp: Nat, +nn: Nat, +hq: {Nat.is_le(1n, q) == True{} : Bool}) -> {Nat.mul(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 2n) == 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)) : Nat}:
  Equal.cong(Nat, Nat, z => Nat.mul(z, 2n), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n+Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), u_succ(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), u_pos(q, 1n+dp, nn, hq, N.Nat.zero_le(dp))))

def le_eq(+a: Nat, +b: Nat, e: {a == b : Nat}) -> {Nat.is_le(a, b) == True{} : Bool}:
  %e : {Nat.is_le(a, _) == True{} : Bool}
  N.Nat.le_refl(a)

def cross(+p: Nat, +q1: Nat, +q2: Nat, +dp: Nat, +nn: Nat, +hq: {Nat.is_le(q1, q2) == True{} : Bool}) -> {Nat.is_le(Nat.mul(Nat.add(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n))) == True{} : Bool}:
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.add(Nat.mul(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n))), N.Nat.mul_add_r(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n))) : {Nat.is_le(_, Nat.mul(Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n))) == True{} : Bool}
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.add(Nat.mul(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n))), N.Nat.mul_add_r(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n))) : {Nat.is_le(Nat.add(Nat.mul(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n))), _) == True{} : Bool}
  N.Nat.add_le_add(Nat.mul(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)),
    le_conv(Nat.mul(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(2n, p), 2n)), Nat.mul(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(2n, p), 2n)), Nat.mul(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)),
      perm4(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n),
      perm4(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n),
      le_mul_r(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(2n, p), 2n),
        le_conv(Nat.mul(Nat.mul(Laws.qpow(q1, 1n+nn), Laws.tn(q2, 1n+dp, 1n+nn)), 1n+dp), Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.qpow(q2, 1n+nn), Laws.tn(q1, 1n+dp, 1n+nn)), 1n+dp), Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)),
          N.Nat.mul_assoc(Laws.qpow(q1, 1n+nn), Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp),
          N.Nat.mul_assoc(Laws.qpow(q2, 1n+nn), Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp),
          le_mul_r(Nat.mul(Laws.qpow(q1, 1n+nn), Laws.tn(q2, 1n+dp, 1n+nn)), Nat.mul(Laws.qpow(q2, 1n+nn), Laws.tn(q1, 1n+dp, 1n+nn)), 1n+dp, c5(q1, q2, 1n+dp, 1n+nn, hq))))),
    le_eq(Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)),
      Equal.trans(Nat, Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), 2n), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)),
        N.Nat.mul_assoc(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n),
        Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), 2n), Nat.mul(Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), 2n), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)),
          Equal.cong(Nat, Nat, z => Nat.mul(z, 2n), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), N.Nat.mul_comm(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp))),
          Equal.sym(Nat, Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), 2n), N.Nat.mul_assoc(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n))))))


def ann_mono(+p: Nat, +q1: Nat, +q2: Nat, +dp: Nat, +nn: Nat, +h1: {Nat.is_le(1n, q1) == True{} : Bool}, +h2: {Nat.is_le(1n, q2) == True{} : Bool}, +hq: {Nat.is_le(q1, q2) == True{} : Bool}) -> {Nat.is_le(Laws.annuity(p, q1, 1n+dp, 1n+nn), Laws.annuity(p, q2, 1n+dp, 1n+nn)) == True{} : Bool}:
  le_conv(Nat.div(Nat.add(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), Laws.annuity(p, q1, 1n+dp, 1n+nn), Nat.div(Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), Laws.annuity(p, q2, 1n+dp, 1n+nn),
    Equal.cong(Nat, Nat, z => Nat.div(Nat.add(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), z), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)), ann_denom(q1, dp, nn, h1)),
    Equal.cong(Nat, Nat, z => Nat.div(Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), z), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)), ann_denom(q2, dp, nn, h2)),
    c6(Nat.add(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), 1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 1n), 2n), 1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 1n), 2n),
      le_conv(Nat.mul(Nat.add(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.add(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), Nat.mul(Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.mul(Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))),
        Equal.cong(Nat, Nat, z => Nat.mul(Nat.add(Nat.mul(Laws.qpow(q1, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp)), z), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)), Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n), Equal.sym(Nat, Nat.mul(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 2n), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)), ann_denom(q2, dp, nn, h2))),
        Equal.cong(Nat, Nat, z => Nat.mul(Nat.add(Nat.mul(Laws.qpow(q2, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q2, 1n+dp, 1n+nn), 1n+dp)), z), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)), Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n), Equal.sym(Nat, Nat.mul(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 2n), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q1, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)), ann_denom(q1, dp, nn, h1))),
        cross(p, q1, q2, dp, nn, hq))))


def Laws.the_payment_never_falls_when_the_rate_rises(steps, kp, dp, bp, bits, p, x1, x2, nn, hx):
  le_conv(Nat.min(Laws.wk(bits), Laws.annuity(p, Nat.add(1n+dp, x1), 1n+dp, 1n+nn)), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x1, 1n+nn), Nat.min(Laws.wk(bits), Laws.annuity(p, Nat.add(1n+dp, x2), 1n+dp, 1n+nn)), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x2, 1n+nn),
    Laws.the_payment_is_the_rounded_annuity(steps, kp, dp, bp, bits, p, x1, nn),
    Laws.the_payment_is_the_rounded_annuity(steps, kp, dp, bp, bits, p, x2, nn),
    min_mono2(Laws.wk(bits), Laws.wk(bits), Laws.annuity(p, Nat.add(1n+dp, x1), 1n+dp, 1n+nn), Laws.annuity(p, Nat.add(1n+dp, x2), 1n+dp, 1n+nn), N.Nat.le_refl(Laws.wk(bits)),
      ann_mono(p, Nat.add(1n+dp, x1), Nat.add(1n+dp, x2), dp, nn, N.Nat.zero_le(Nat.add(dp, x1)), N.Nat.zero_le(Nat.add(dp, x2)),
        N.Nat.add_le_add(1n+dp, 1n+dp, x1, x2, N.Nat.le_refl(1n+dp), hx))))

def Laws.the_digits_of_the_power_add_up_to_q_to_the_n(n, q, d, bp):
  powers_val(n, q, d, bp)

def Laws.the_digits_of_the_sum_add_up_to_the_annuity_divisor(n, q, d, bp):
  powers_sum_val(n, q, d, bp)

def Laws.comparing_digit_lists_is_comparing_the_numbers(a, b, bp, ha, hb):
  cmp_val(a, b, bp, ha, hb)

# Round 4: claim 18 pieces
def max_ub(+a: Nat, +b: Nat, +z: Nat, ha: {Nat.is_le(a, z) == True{} : Bool}, hb: {Nat.is_le(b, z) == True{} : Bool}) -> {Nat.is_le(Nat.max(a, b), z) == True{} : Bool}:
  match a b z:
    case 0n _ _:
      hb
    case 1n+ap 0n _:
      ha
    case 1n+ap 1n+bp 0n:
      Empty.absurd({Nat.is_le(1n+Nat.max(ap, bp), 0n) == True{} : Bool}, N.Bool.false_is_not_true(ha))
    case 1n+ap 1n+bp 1n+zp:
      max_ub(ap, bp, zp, ha, hb)

def le_max_l(+a: Nat, +b: Nat) -> {Nat.is_le(a, Nat.max(a, b)) == True{} : Bool}:
  match a b:
    case 0n _:
      N.Nat.zero_le(b)
    case 1n+ap 0n:
      N.Nat.le_refl(1n+ap)
    case 1n+ap 1n+bp:
      le_max_l(ap, bp)

def le_max_r(+a: Nat, +b: Nat) -> {Nat.is_le(b, Nat.max(a, b)) == True{} : Bool}:
  match a b:
    case 0n _:
      N.Nat.le_refl(b)
    case 1n+ap 0n:
      {==}
    case 1n+ap 1n+bp:
      le_max_r(ap, bp)

def max_mono2(+a: Nat, +b: Nat, +c: Nat, +d: Nat, ha: {Nat.is_le(a, c) == True{} : Bool}, hb: {Nat.is_le(b, d) == True{} : Bool}) -> {Nat.is_le(Nat.max(a, b), Nat.max(c, d)) == True{} : Bool}:
  max_ub(a, b, Nat.max(c, d), N.Nat.le_trans(a, c, Nat.max(c, d), ha, le_max_l(c, d)), N.Nat.le_trans(b, d, Nat.max(c, d), hb, le_max_r(c, d)))

def adjusted_mono(+dca: M.Dca, +apr: Nat, +m1: Nat, +m2: Nat, +h: {Nat.is_le(m1, m2) == True{} : Bool}) -> {Nat.is_le(M.adjusted(dca, apr, m1), M.adjusted(dca, apr, m2)) == True{} : Bool}:
  match dca:
    case M.NoDca{}:
      le_mul_l(m1, m2, apr, h)
    case M.HasDca{+rate, +lowest}:
      max_mono2(Nat.mul(apr, m1), Nat.mul(1000n, lowest), Nat.mul(apr, m2), Nat.mul(1000n, lowest), le_mul_l(m1, m2, apr, h), N.Nat.le_refl(Nat.mul(1000n, lowest)))

def Laws.the_shortfall_never_falls_when_the_difference_rises(cf, n, diff1, diff2, g, hd):
  N.Nat.add_le_add(Nat.mul(n, diff1), Nat.mul(n, diff2), M.interest(cf, diff1, g), M.interest(cf, diff2, g), le_mul_l(diff1, diff2, n, hd),
    Laws.the_models_interest_is_never_less_for_a_larger_loan_or_more_days(cf, diff1, diff2, g, g, hd, N.Nat.le_refl(g)))

def opt_le_refl(+o: M.Opt) -> {Laws.opt_le(o, o) == True{} : Bool}:
  match o:
    case M.Nope{}:
      {==}
    case M.Has{+x}:
      N.Nat.le_refl(x)

def Laws.the_hybrid_step_never_falls_when_the_multiplier_falls(steps, kp, dp, bp, bits, minimal, mo1, mo2, scope, year, dca, apr, p, nn, c, g, o, ho):
  match minimal:
    case True{}:
      {==}
    case False{}:
      match mo1 mo2:
        case M.Nope{} M.Nope{}:
          {==}
        case M.Nope{} M.Has{+m2}:
          Empty.absurd({Laws.hy_le(M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, False{}, M.Has{m2}, scope, year, dca, apr, p, 1n+nn, c, g, o), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, False{}, M.Nope{}, scope, year, dca, apr, p, 1n+nn, c, g, o)) == True{} : Bool}, N.Bool.false_is_not_true(ho))
        case M.Has{+m1} M.Nope{}:
          Empty.absurd({Laws.hy_le(M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, False{}, M.Nope{}, scope, year, dca, apr, p, 1n+nn, c, g, o), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, False{}, M.Has{m1}, scope, year, dca, apr, p, 1n+nn, c, g, o)) == True{} : Bool}, N.Bool.false_is_not_true(ho))
        case M.Has{+m1} M.Has{+m2}:
          Laws.the_hybrid_figure_never_falls_when_the_interest_figures_rise(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, M.adjusted(dca, apr, m2), 1n+nn),
            M.shortfall(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, 1n+nn, Nat.sub(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, M.adjusted(dca, apr, m2), 1n+nn)), g), M.shortfall(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, 1n+nn, Nat.sub(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, M.adjusted(dca, apr, m1), 1n+nn)), g),
            M.shortfall(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, 1n+nn, Nat.sub(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(M.p5(scope, year), 1000n), 1n+nn)), g), M.shortfall(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, 1n+nn, Nat.sub(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(M.p5(scope, year), 1000n), 1n+nn)), g), c, c, o, o,
            Laws.the_shortfall_never_falls_when_the_difference_rises(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, 1n+nn, Nat.sub(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, M.adjusted(dca, apr, m2), 1n+nn)), Nat.sub(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, M.adjusted(dca, apr, m1), 1n+nn)), g,
              N.Nat.sub_le_anti(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, M.adjusted(dca, apr, m1), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, M.adjusted(dca, apr, m2), 1n+nn),
                Laws.the_payment_never_falls_when_the_rate_rises(steps, kp, dp, bp, bits, p, M.adjusted(dca, apr, m1), M.adjusted(dca, apr, m2), nn, adjusted_mono(dca, apr, m1, m2, ho)))),
            N.Nat.le_refl(M.shortfall(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, 1n+nn, Nat.sub(M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(apr, 1000n), 1n+nn), M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, Nat.mul(M.p5(scope, year), 1000n), 1n+nn)), g)), N.Nat.le_refl(c), opt_le_refl(o))

def Laws.the_by_year_answer_for_2017_is_never_less_than_the_flat_answer(steps, kp, dp, bp, bits, mo, da, first, nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, eight):
  core_mono(M.scheme(M.Date{2017n, mo, da}), M.nc_of(M.scheme(M.Date{2017n, mo, da}), M.not_regulated(M.scheme(M.Date{2017n, mo, da}), M.Date{2017n, mo, da}, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.scheme(M.Date{2017n, mo, da}), M.Date{2017n, mo, da}), credit))), s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.scheme(M.Date{2017n, mo, da}), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.scheme(M.Date{2017n, mo, da}), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2017n, mo, da}, redr)), M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2017n, mo, da}, redr)), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.minimal(M.scheme(M.Date{2017n, mo, da}), M.year_of(M.Date{2017n, mo, da}), apr), M.mult(M.scheme(M.Date{2017n, mo, da}), False{}, M.year_of(M.Date{2017n, mo, da})), M.scheme(M.Date{2017n, mo, da}), M.year_of(M.Date{2017n, mo, da}), dca, apr, credit, 1n+nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2017n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2017n, mo, da}, redr))), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.minimal(M.scheme(M.Date{2017n, mo, da}), M.year_of(M.Date{2017n, mo, da}), apr), M.mult(M.scheme(M.Date{2017n, mo, da}), True{}, M.year_of(M.Date{2017n, mo, da})), M.scheme(M.Date{2017n, mo, da}), M.year_of(M.Date{2017n, mo, da}), dca, apr, credit, 1n+nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2017n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2017n, mo, da}, redr))), N.Nat.le_refl(M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2017n, mo, da}, redr))), Laws.the_hybrid_step_never_falls_when_the_multiplier_falls(steps, kp, dp, bp, bits, M.minimal(M.scheme(M.Date{2017n, mo, da}), M.year_of(M.Date{2017n, mo, da}), apr), M.mult(M.scheme(M.Date{2017n, mo, da}), True{}, M.year_of(M.Date{2017n, mo, da})), M.mult(M.scheme(M.Date{2017n, mo, da}), False{}, M.year_of(M.Date{2017n, mo, da})), M.scheme(M.Date{2017n, mo, da}), M.year_of(M.Date{2017n, mo, da}), dca, apr, credit, nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2017n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2017n, mo, da}, redr)), {==}))

def Laws.the_by_year_answer_for_2018_is_never_less_than_the_flat_answer(steps, kp, dp, bp, bits, mo, da, first, nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, eight):
  core_mono(M.scheme(M.Date{2018n, mo, da}), M.nc_of(M.scheme(M.Date{2018n, mo, da}), M.not_regulated(M.scheme(M.Date{2018n, mo, da}), M.Date{2018n, mo, da}, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.scheme(M.Date{2018n, mo, da}), M.Date{2018n, mo, da}), credit))), s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.scheme(M.Date{2018n, mo, da}), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.scheme(M.Date{2018n, mo, da}), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2018n, mo, da}, redr)), M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2018n, mo, da}, redr)), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.minimal(M.scheme(M.Date{2018n, mo, da}), M.year_of(M.Date{2018n, mo, da}), apr), M.mult(M.scheme(M.Date{2018n, mo, da}), False{}, M.year_of(M.Date{2018n, mo, da})), M.scheme(M.Date{2018n, mo, da}), M.year_of(M.Date{2018n, mo, da}), dca, apr, credit, 1n+nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2018n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2018n, mo, da}, redr))), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.minimal(M.scheme(M.Date{2018n, mo, da}), M.year_of(M.Date{2018n, mo, da}), apr), M.mult(M.scheme(M.Date{2018n, mo, da}), True{}, M.year_of(M.Date{2018n, mo, da})), M.scheme(M.Date{2018n, mo, da}), M.year_of(M.Date{2018n, mo, da}), dca, apr, credit, 1n+nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2018n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2018n, mo, da}, redr))), N.Nat.le_refl(M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2018n, mo, da}, redr))), Laws.the_hybrid_step_never_falls_when_the_multiplier_falls(steps, kp, dp, bp, bits, M.minimal(M.scheme(M.Date{2018n, mo, da}), M.year_of(M.Date{2018n, mo, da}), apr), M.mult(M.scheme(M.Date{2018n, mo, da}), True{}, M.year_of(M.Date{2018n, mo, da})), M.mult(M.scheme(M.Date{2018n, mo, da}), False{}, M.year_of(M.Date{2018n, mo, da})), M.scheme(M.Date{2018n, mo, da}), M.year_of(M.Date{2018n, mo, da}), dca, apr, credit, nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2018n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2018n, mo, da}, redr)), {==}))

def Laws.the_by_year_answer_for_2019_is_never_more_than_the_flat_answer(steps, kp, dp, bp, bits, mo, da, first, nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, eight):
  core_mono(M.scheme(M.Date{2019n, mo, da}), M.nc_of(M.scheme(M.Date{2019n, mo, da}), M.not_regulated(M.scheme(M.Date{2019n, mo, da}), M.Date{2019n, mo, da}, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.scheme(M.Date{2019n, mo, da}), M.Date{2019n, mo, da}), credit))), s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.scheme(M.Date{2019n, mo, da}), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.scheme(M.Date{2019n, mo, da}), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2019n, mo, da}, redr)), M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2019n, mo, da}, redr)), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.minimal(M.scheme(M.Date{2019n, mo, da}), M.year_of(M.Date{2019n, mo, da}), apr), M.mult(M.scheme(M.Date{2019n, mo, da}), True{}, M.year_of(M.Date{2019n, mo, da})), M.scheme(M.Date{2019n, mo, da}), M.year_of(M.Date{2019n, mo, da}), dca, apr, credit, 1n+nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2019n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2019n, mo, da}, redr))), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.minimal(M.scheme(M.Date{2019n, mo, da}), M.year_of(M.Date{2019n, mo, da}), apr), M.mult(M.scheme(M.Date{2019n, mo, da}), False{}, M.year_of(M.Date{2019n, mo, da})), M.scheme(M.Date{2019n, mo, da}), M.year_of(M.Date{2019n, mo, da}), dca, apr, credit, 1n+nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2019n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2019n, mo, da}, redr))), N.Nat.le_refl(M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2019n, mo, da}, redr))), Laws.the_hybrid_step_never_falls_when_the_multiplier_falls(steps, kp, dp, bp, bits, M.minimal(M.scheme(M.Date{2019n, mo, da}), M.year_of(M.Date{2019n, mo, da}), apr), M.mult(M.scheme(M.Date{2019n, mo, da}), False{}, M.year_of(M.Date{2019n, mo, da})), M.mult(M.scheme(M.Date{2019n, mo, da}), True{}, M.year_of(M.Date{2019n, mo, da})), M.scheme(M.Date{2019n, mo, da}), M.year_of(M.Date{2019n, mo, da}), dca, apr, credit, nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2019n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2019n, mo, da}, redr)), {==}))

def Laws.the_by_year_answer_for_2020_is_never_more_than_the_flat_answer(steps, kp, dp, bp, bits, mo, da, first, nn, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, eight):
  core_mono(M.scheme(M.Date{2020n, mo, da}), M.nc_of(M.scheme(M.Date{2020n, mo, da}), M.not_regulated(M.scheme(M.Date{2020n, mo, da}), M.Date{2020n, mo, da}, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.scheme(M.Date{2020n, mo, da}), M.Date{2020n, mo, da}), credit))), s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.scheme(M.Date{2020n, mo, da}), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.scheme(M.Date{2020n, mo, da}), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2020n, mo, da}, redr)), M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2020n, mo, da}, redr)), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.minimal(M.scheme(M.Date{2020n, mo, da}), M.year_of(M.Date{2020n, mo, da}), apr), M.mult(M.scheme(M.Date{2020n, mo, da}), True{}, M.year_of(M.Date{2020n, mo, da})), M.scheme(M.Date{2020n, mo, da}), M.year_of(M.Date{2020n, mo, da}), dca, apr, credit, 1n+nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2020n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2020n, mo, da}, redr))), M.hybrid(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, M.minimal(M.scheme(M.Date{2020n, mo, da}), M.year_of(M.Date{2020n, mo, da}), apr), M.mult(M.scheme(M.Date{2020n, mo, da}), False{}, M.year_of(M.Date{2020n, mo, da})), M.scheme(M.Date{2020n, mo, da}), M.year_of(M.Date{2020n, mo, da}), dca, apr, credit, 1n+nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2020n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2020n, mo, da}, redr))), N.Nat.le_refl(M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2020n, mo, da}, redr))), Laws.the_hybrid_step_never_falls_when_the_multiplier_falls(steps, kp, dp, bp, bits, M.minimal(M.scheme(M.Date{2020n, mo, da}), M.year_of(M.Date{2020n, mo, da}), apr), M.mult(M.scheme(M.Date{2020n, mo, da}), False{}, M.year_of(M.Date{2020n, mo, da})), M.mult(M.scheme(M.Date{2020n, mo, da}), True{}, M.year_of(M.Date{2020n, mo, da})), M.scheme(M.Date{2020n, mo, da}), M.year_of(M.Date{2020n, mo, da}), dca, apr, credit, nn, M.crr_amount(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, comm, M.between(M.table(eight), M.Date{2020n, mo, da}, redr)), M.over_payments(1n+nn, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, paid, credit, M.between(M.table(eight), M.Date{2020n, mo, da}, redr)), {==}))


def Laws.the_rules_rate_divisor_is_one_more_than_its_predecessor():
  u_succ(M.dd(), N.Nat.zero_le(0n))

def Laws.the_rules_digit_base_is_two_more_than_its_second_predecessor():
  Equal.trans(Nat, M.base(), 1n+Nat.sub(M.base(), 1n), 1n+(1n+Nat.sub(M.base(), 2n)),
    u_succ(M.base(), N.Nat.zero_le(0n)),
    Equal.cong(Nat, Nat, z => 1n+z, Nat.sub(M.base(), 1n), 1n+Nat.sub(M.base(), 2n), u_succ(Nat.sub(M.base(), 1n), N.Nat.zero_le(0n))))

# Claim 11 (b), the cap: arithmetic
def cap_core(+Z: Nat, +U: Nat, +p: Nat, hz: {Nat.is_le(Z, Nat.mul(2n, U)) == True{} : Bool}, hu: {Nat.is_le(1n, U) == True{} : Bool}) -> {Nat.is_lt(Nat.add(Nat.mul(Z, Nat.mul(2n, p)), U), Nat.mul(1n+Nat.mul(2n, p), Nat.mul(U, 2n))) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_lt(Nat.add(Nat.mul(Z, Nat.mul(2n, p)), U), Nat.mul(1n+Nat.mul(2n, p), Nat.mul(U, 2n))), Nat.is_le(1n+Nat.add(Nat.mul(Z, Nat.mul(2n, p)), U), Nat.mul(1n+Nat.mul(2n, p), Nat.mul(U, 2n))), True{},
    Equal.sym(Bool, Nat.is_le(1n+Nat.add(Nat.mul(Z, Nat.mul(2n, p)), U), Nat.mul(1n+Nat.mul(2n, p), Nat.mul(U, 2n))), Nat.is_lt(Nat.add(Nat.mul(Z, Nat.mul(2n, p)), U), Nat.mul(1n+Nat.mul(2n, p), Nat.mul(U, 2n))), N.Nat.lt_is_succ_le(Nat.add(Nat.mul(Z, Nat.mul(2n, p)), U), Nat.mul(1n+Nat.mul(2n, p), Nat.mul(U, 2n)))),
    le_conv(Nat.add(Nat.mul(Z, Nat.mul(2n, p)), 1n+U), 1n+Nat.add(Nat.mul(Z, Nat.mul(2n, p)), U),
      Nat.add(Nat.mul(Nat.mul(2n, p), Nat.mul(2n, U)), Nat.mul(2n, U)), Nat.mul(1n+Nat.mul(2n, p), Nat.mul(U, 2n)),
      Equal.sym(Nat, Nat.add(Nat.mul(Z, Nat.mul(2n, p)), 1n+U), 1n+Nat.add(Nat.mul(Z, Nat.mul(2n, p)), U), N.Nat.add_succ_r(Nat.mul(Z, Nat.mul(2n, p)), U)),
      Equal.trans(Nat, Nat.mul(1n+Nat.mul(2n, p), Nat.mul(U, 2n)), Nat.add(Nat.mul(2n, U), Nat.mul(Nat.mul(2n, p), Nat.mul(2n, U))), Nat.add(Nat.mul(Nat.mul(2n, p), Nat.mul(2n, U)), Nat.mul(2n, U)),
        Equal.cong(Nat, Nat, z => Nat.add(z, Nat.mul(Nat.mul(2n, p), z)), Nat.mul(U, 2n), Nat.mul(2n, U), N.Nat.mul_comm(U, 2n)),
        N.Nat.add_comm(Nat.mul(2n, U), Nat.mul(Nat.mul(2n, p), Nat.mul(2n, U)))),
      N.Nat.add_le_add(Nat.mul(Z, Nat.mul(2n, p)), Nat.mul(Nat.mul(2n, p), Nat.mul(2n, U)), 1n+U, Nat.mul(2n, U),
        le_conv(Nat.mul(Z, Nat.mul(2n, p)), Nat.mul(Z, Nat.mul(2n, p)), Nat.mul(Nat.mul(2n, U), Nat.mul(2n, p)), Nat.mul(Nat.mul(2n, p), Nat.mul(2n, U)),
          {==}, N.Nat.mul_comm(Nat.mul(2n, p), Nat.mul(2n, U)),
          le_mul_r(Z, Nat.mul(2n, U), Nat.mul(2n, p), hz)),
        N.Nat.add_le_add(1n, U, U, Nat.add(U, 0n), hu, le_eq(U, Nat.add(U, 0n), Equal.sym(Nat, Nat.add(U, 0n), U, N.Nat.add_zero_r(U)))))))


def wd_le_u(+q: Nat, +dp: Nat, +nn: Nat) -> {Nat.is_le(Nat.mul(Laws.qpow(q, nn), 1n+dp), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)) == True{} : Bool}:
  le_conv(Nat.mul(Laws.qpow(q, nn), 1n+dp), Nat.mul(Laws.qpow(q, nn), 1n+dp), Nat.add(Nat.mul(Nat.mul(Laws.tn(q, 1n+dp, nn), 1n+dp), 1n+dp), Nat.mul(Laws.qpow(q, nn), 1n+dp)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp),
    {==},
    N.Nat.mul_add_r(Nat.mul(Laws.tn(q, 1n+dp, nn), 1n+dp), Laws.qpow(q, nn), 1n+dp),
    N.Nat.le_add_left(Nat.mul(Laws.qpow(q, nn), 1n+dp), Nat.mul(Nat.mul(Laws.tn(q, 1n+dp, nn), 1n+dp), 1n+dp), Nat.mul(Laws.qpow(q, nn), 1n+dp), N.Nat.le_refl(Nat.mul(Laws.qpow(q, nn), 1n+dp))))

def z_le_2u(+q: Nat, +dp: Nat, +nn: Nat, +hqd: {Nat.is_le(q, Nat.mul(2n, 1n+dp)) == True{} : Bool}) -> {Nat.is_le(Laws.qpow(q, 1n+nn), Nat.mul(2n, Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp))) == True{} : Bool}:
  N.Nat.le_trans(Laws.qpow(q, 1n+nn), Nat.mul(Laws.qpow(q, nn), Nat.mul(2n, 1n+dp)), Nat.mul(2n, Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)),
    le_mul_l(q, Nat.mul(2n, 1n+dp), Laws.qpow(q, nn), hqd),
    le_conv(Nat.mul(2n, Nat.mul(Laws.qpow(q, nn), 1n+dp)), Nat.mul(Laws.qpow(q, nn), Nat.mul(2n, 1n+dp)), Nat.mul(2n, Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(2n, Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)),
      Equal.trans(Nat, Nat.mul(Laws.qpow(q, nn), Nat.mul(2n, 1n+dp)), Nat.mul(Nat.mul(Laws.qpow(q, nn), 2n), 1n+dp), Nat.mul(2n, Nat.mul(Laws.qpow(q, nn), 1n+dp)),
        N.Nat.mul_assoc(Laws.qpow(q, nn), 2n, 1n+dp),
        Equal.trans(Nat, Nat.mul(Nat.mul(Laws.qpow(q, nn), 2n), 1n+dp), Nat.mul(Nat.mul(2n, Laws.qpow(q, nn)), 1n+dp), Nat.mul(2n, Nat.mul(Laws.qpow(q, nn), 1n+dp)),
          Equal.cong(Nat, Nat, z => Nat.mul(z, 1n+dp), Nat.mul(Laws.qpow(q, nn), 2n), Nat.mul(2n, Laws.qpow(q, nn)), N.Nat.mul_comm(Laws.qpow(q, nn), 2n)),
          Equal.sym(Nat, Nat.mul(2n, Nat.mul(Laws.qpow(q, nn), 1n+dp)), Nat.mul(Nat.mul(2n, Laws.qpow(q, nn)), 1n+dp), N.Nat.mul_assoc(2n, Laws.qpow(q, nn), 1n+dp)))),
      {==},
      le_mul_l(Nat.mul(Laws.qpow(q, nn), 1n+dp), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 2n, wd_le_u(q, dp, nn))))


# The payment never exceeds twice the loan, when the rate each period is at most 100%.
def ann_cap(+p: Nat, +q: Nat, +dp: Nat, +nn: Nat, +hq1: {Nat.is_le(1n, q) == True{} : Bool}, +hqd: {Nat.is_le(q, Nat.mul(2n, 1n+dp)) == True{} : Bool}) -> {Nat.is_le(Laws.annuity(p, q, 1n+dp, 1n+nn), Nat.mul(2n, p)) == True{} : Bool}:
  %Equal.sym(Nat, Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 2n)), Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), Equal.cong(Nat, Nat, z => Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), z), Nat.mul(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 2n), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)), ann_denom(q, dp, nn, hq1))) : {Nat.is_le(_, Nat.mul(2n, p)) == True{} : Bool}
  Equal.trans(Bool, Nat.is_le(Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), Nat.mul(2n, p)), Nat.is_lt(Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), 1n+Nat.mul(2n, p)), True{},
    N.Nat.lt_is_succ_le(Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), 1n+Nat.mul(2n, p)),
    N.Nat.not_le_gives_lt(Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), 1n+Nat.mul(2n, p),
      Equal.trans(Bool, Nat.is_le(1n+Nat.mul(2n, p), Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)))), Nat.is_le(Nat.mul(1n+Nat.mul(2n, p), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp))), False{},
        Equal.sym(Bool, Nat.is_le(Nat.mul(1n+Nat.mul(2n, p), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n))), Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp))), Nat.is_le(1n+Nat.mul(2n, p), Nat.div(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), 1n+(1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n)))), div_iff(1n+Nat.mul(2n, p), 1n+Nat.mul(Nat.sub(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 1n), 2n), Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)))),
        %ann_denom(q, dp, nn, hq1) : {Nat.is_le(Nat.mul(1n+Nat.mul(2n, p), _), Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp))) == False{} : Bool}
        N.Nat.lt_gives_not_le(Nat.add(Nat.mul(Laws.qpow(q, 1n+nn), Nat.mul(2n, p)), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp)), Nat.mul(1n+Nat.mul(2n, p), Nat.mul(Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), 2n)), cap_core(Laws.qpow(q, 1n+nn), Nat.mul(Laws.tn(q, 1n+dp, 1n+nn), 1n+dp), p, z_le_2u(q, dp, nn, hqd), u_pos(q, 1n+dp, nn, hq1, N.Nat.zero_le(dp)))))))


def ann_wk(+p: Nat, +x: Nat, +dp: Nat, +nn: Nat, +k: Nat, +hp: {Nat.is_le(p, Laws.wk(k)) == True{} : Bool}, +hx: {Nat.is_le(x, 1n+dp) == True{} : Bool}) -> {Nat.is_le(Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn), Laws.wk(1n+k)) == True{} : Bool}:
  N.Nat.le_trans(Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn), Nat.mul(2n, p), Laws.wk(1n+k),
    ann_cap(p, Nat.add(1n+dp, x), dp, nn, N.Nat.zero_le(Nat.add(dp, x)),
      N.Nat.le_trans(Nat.add(1n+dp, x), Nat.add(1n+dp, 1n+dp), Nat.mul(2n, 1n+dp),
        N.Nat.add_le_add(1n+dp, 1n+dp, x, 1n+dp, N.Nat.le_refl(1n+dp), hx),
        le_eq(Nat.add(1n+dp, 1n+dp), Nat.mul(2n, 1n+dp), Equal.cong(Nat, Nat, z => Nat.add(1n+dp, z), 1n+dp, Nat.add(1n+dp, 0n), Equal.sym(Nat, Nat.add(1n+dp, 0n), 1n+dp, N.Nat.add_zero_r(1n+dp)))))),
    N.Nat.le_succ(Nat.mul(2n, p), Nat.add(Laws.wk(k), Laws.wk(k)),
      N.Nat.le_trans(Nat.mul(2n, p), Nat.add(p, p), Nat.add(Laws.wk(k), Laws.wk(k)),
        le_eq(Nat.mul(2n, p), Nat.add(p, p), Equal.cong(Nat, Nat, z => Nat.add(p, z), Nat.add(p, 0n), p, N.Nat.add_zero_r(p))),
        N.Nat.add_le_add(p, Laws.wk(k), p, Laws.wk(k), hp, hp))))


def wk_up(+k: Nat) -> {Nat.is_le(Laws.wk(k), Laws.wk(1n+k)) == True{} : Bool}:
  N.Nat.le_succ(Laws.wk(k), Nat.add(Laws.wk(k), Laws.wk(k)), N.Nat.le_add_right(Laws.wk(k), Laws.wk(k), Laws.wk(k), N.Nat.le_refl(Laws.wk(k))))

def lt_pow_to_le(+a: Nat, +k: Nat, h: {Nat.is_lt(a, M.pow2(k)) == True{} : Bool}) -> {Nat.is_le(a, Laws.wk(k)) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_le(a, Laws.wk(k)), Nat.is_lt(a, M.pow2(k)), True{},
    Equal.trans(Bool, Nat.is_le(a, Laws.wk(k)), Nat.is_lt(a, 1n+Laws.wk(k)), Nat.is_lt(a, M.pow2(k)),
      N.Nat.lt_is_succ_le(a, 1n+Laws.wk(k)),
      Equal.cong(Nat, Bool, z => Nat.is_lt(a, z), 1n+Laws.wk(k), M.pow2(k), Equal.sym(Nat, M.pow2(k), 1n+Laws.wk(k), pow2_is(k)))),
    h)

def le_to_lt_pow(+a: Nat, +k: Nat, h: {Nat.is_le(a, Laws.wk(k)) == True{} : Bool}) -> {Nat.is_lt(a, M.pow2(k)) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_lt(a, M.pow2(k)), Nat.is_lt(a, 1n+Laws.wk(k)), True{},
    Equal.cong(Nat, Bool, z => Nat.is_lt(a, z), M.pow2(k), 1n+Laws.wk(k), pow2_is(k)),
    Equal.trans(Bool, Nat.is_lt(a, 1n+Laws.wk(k)), Nat.is_le(a, Laws.wk(k)), True{},
      Equal.sym(Bool, Nat.is_le(1n+a, 1n+Laws.wk(k)), Nat.is_lt(a, 1n+Laws.wk(k)), N.Nat.lt_is_succ_le(a, 1n+Laws.wk(k))),
      h))

def ann_pow(+p: Nat, +x: Nat, +dp: Nat, +nn: Nat, +k: Nat, +hp: {Nat.is_lt(p, M.pow2(k)) == True{} : Bool}, +hx: {Nat.is_le(x, 1n+dp) == True{} : Bool}) -> {Nat.is_lt(Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn), M.pow2(1n+(1n+(1n+k)))) == True{} : Bool}:
  le_to_lt_pow(Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn), 1n+(1n+(1n+k)),
    N.Nat.le_trans(Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn), Laws.wk(1n+k), Laws.wk(1n+(1n+(1n+k))),
      ann_wk(p, x, dp, nn, k, lt_pow_to_le(p, k, hp), hx),
      N.Nat.le_trans(Laws.wk(1n+k), Laws.wk(1n+(1n+k)), Laws.wk(1n+(1n+(1n+k))), wk_up(1n+k), wk_up(1n+(1n+k)))))


def Laws.the_payment_is_the_annuity_when_the_loan_is_below_two_to_the_k(steps, kp, dp, bp, p, x, nn, k, hp, hx):
  Equal.trans(Nat, M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), 1n+(1n+(1n+k))}, p, x, 1n+nn), Nat.min(Laws.wk(1n+(1n+(1n+k))), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn)), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn),
    Laws.the_payment_is_the_rounded_annuity(steps, kp, dp, bp, 1n+(1n+(1n+k)), p, x, nn),
    N.Nat.min_when_ge(Laws.wk(1n+(1n+(1n+k))), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn),
      N.Nat.le_trans(Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn), Laws.wk(1n+k), Laws.wk(1n+(1n+(1n+k))),
        ann_wk(p, x, dp, nn, k, lt_pow_to_le(p, k, hp), hx),
        N.Nat.le_trans(Laws.wk(1n+k), Laws.wk(1n+(1n+k)), Laws.wk(1n+(1n+(1n+k))), wk_up(1n+k), wk_up(1n+(1n+k))))))

def Laws.the_annuity_is_below_the_34_bit_cap_when_the_rate_is_at_most_the_rate_divisor(p, x, dp, nn, hp, hx):
  ann_pow(p, x, dp, nn, 31n, hp, hx)

def Laws.the_payment_is_the_annuity_itself_when_the_rate_is_at_most_the_rate_divisor(steps, kp, dp, bp, p, x, nn, hp, hx):
  Laws.the_payment_is_the_annuity_when_the_loan_is_below_two_to_the_k(steps, kp, dp, bp, p, x, nn, 31n, hp, hx)


# Scheme cases
def core_nothing_b(+scope: M.Scheme, +nc: M.Nc, +liabq: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hn: {Laws.nc_is_none(nc) == False{} : Bool}) -> {Laws.not_a_case(M.after_b(scope, nc, liabq, redq, info, crr, c, hy)) == True{} : Bool}:
  match nc:
    case M.NcNone{}:
      Empty.absurd({Laws.not_a_case(M.after_b(scope, M.NcNone{}, liabq, redq, info, crr, c, hy)) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, hn)))
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}

def core_nothing(+scope: M.Scheme, +nc: M.Nc, +s1q: Bool, +liabq: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hn: {Laws.nc_is_none(nc) == False{} : Bool}, hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}) -> {Laws.not_a_case(M.core(scope, nc, s1q, liabq, redq, info, crr, c, hy)) == True{} : Bool}:
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred6{}:
      match s1q:
        case True{}:
          Empty.absurd({Laws.not_a_case(M.core(M.Conred6{}, nc, True{}, liabq, redq, info, crr, c, hy)) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, hs)))
        case False{}:
          core_nothing_b(M.Conred6{}, nc, liabq, redq, info, crr, c, hy, hn)
    case M.Conred5{}:
      core_nothing_b(M.Conred5{}, nc, liabq, redq, info, crr, c, hy, hn)

def nf_not_none(+nr: Bool, +nocomm: Bool, +over: Bool, h: {Bool.or(nr, Bool.or(nocomm, over)) == True{} : Bool}) -> {Laws.nc_is_none(M.nc_from(nr, nocomm, over)) == False{} : Bool}:
  match nr:
    case True{}:
      {==}
    case False{}:
      match nocomm:
        case True{}:
          {==}
        case False{}:
          match over:
            case True{}:
              {==}
            case False{}:
              Empty.absurd({Laws.nc_is_none(M.nc_from(False{}, False{}, False{})) == False{} : Bool}, N.Bool.false_is_not_true(h))

def nf_none(+nr: Bool, +nocomm: Bool, +over: Bool, h1: {nr == False{} : Bool}, h2: {nocomm == False{} : Bool}, h3: {over == False{} : Bool}) -> {M.nc_from(nr, nocomm, over) == M.NcNone{} : M.Nc}:
  %Equal.sym(Bool, nr, False{}, h1) : {M.nc_from(_, nocomm, over) == M.NcNone{} : M.Nc}
  %Equal.sym(Bool, nocomm, False{}, h2) : {M.nc_from(False{}, _, over) == M.NcNone{} : M.Nc}
  %Equal.sym(Bool, over, False{}, h3) : {M.nc_from(False{}, False{}, _) == M.NcNone{} : M.Nc}
  {==}

def nc_of_not_none(+scope: M.Scheme, +nr: Bool, +nocomm: Bool, +over: Bool, h: {Bool.or(nr, Bool.or(nocomm, over)) == True{} : Bool}) -> {Laws.nc_is_none(M.nc_of(scope, nr, nocomm, over)) == False{} : Bool}:
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred5{}:
      nf_not_none(nr, nocomm, over, h)
    case M.Conred6{}:
      nf_not_none(nr, nocomm, over, h)

def or_t_1(+a: Bool, +b: Bool, +c: Bool, h: {a == True{} : Bool}) -> {Bool.or(a, Bool.or(b, c)) == True{} : Bool}:
  %Equal.sym(Bool, a, True{}, h) : {Bool.or(_, Bool.or(b, c)) == True{} : Bool}
  {==}

def or_t_2(+a: Bool, +b: Bool, +c: Bool, h: {b == True{} : Bool}) -> {Bool.or(a, Bool.or(b, c)) == True{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, b, True{}, h) : {Bool.or(False{}, Bool.or(_, c)) == True{} : Bool}
      {==}

def or_t_3(+a: Bool, +b: Bool, +c: Bool, h: {c == True{} : Bool}) -> {Bool.or(a, Bool.or(b, c)) == True{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      match b:
        case True{}:
          {==}
        case False{}:
          %Equal.sym(Bool, c, True{}, h) : {Bool.or(False{}, Bool.or(False{}, _)) == True{} : Bool}
          {==}

law an_assess_nothing:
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
  for h: {Bool.or(M.not_regulated(scope, agree, credit), Bool.or(Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit)))) == True{} : Bool}
  for hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}
  {Laws.not_a_case(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)) == True{} : Bool}

def an_assess_nothing(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, h, hs):
  core_nothing(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))),
    nc_of_not_none(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit)), h), hs)

def Laws.an_agreement_outside_both_schemes_is_not_a_case(cf, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight):
  {==}

def Laws.a_not_regulated_agreement_is_not_a_case(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, hn, hs):
  an_assess_nothing(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, or_t_1(M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit)), hn), hs)

def Laws.an_agreement_with_no_commission_is_not_a_case(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, hn, hs):
  an_assess_nothing(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, or_t_2(M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit)), hn), hs)

def Laws.an_agreement_with_credit_above_the_limit_is_not_a_case(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, hn, hs):
  an_assess_nothing(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, or_t_3(M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit)), hn), hs)

def scase_b(+scope: M.Scheme, +liabq: Bool, +info: M.Info, +redq: Bool, +crr: Bool, +c: Nat, +hy: M.Hy) -> {Laws.scase_of(M.after_b(scope, M.NcNone{}, liabq, redq, info, crr, c, hy)) == True{} : Bool}:
  match liabq:
    case True{}:
      {==}
    case False{}:
      match info:
        case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
          match loss:
            case False{}:
              {==}
            case True{}:
              match redq:
                case True{}:
                  {==}
                case False{}:
                  match crr:
                    case True{}:
                      {==}
                    case False{}:
                      {==}

def scase_core(+scope: M.Scheme, +s1q: Bool, +liabq: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, h0: {Nat.is_eq(M.scheme_tag(scope), 0n) == False{} : Bool}, hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}) -> {Laws.scase_of(M.core(scope, M.NcNone{}, s1q, liabq, redq, info, crr, c, hy)) == True{} : Bool}:
  match scope:
    case M.Outside{}:
      Empty.absurd({Laws.scase_of(M.core(M.Outside{}, M.NcNone{}, s1q, liabq, redq, info, crr, c, hy)) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h0)))
    case M.Conred6{}:
      match s1q:
        case True{}:
          Empty.absurd({Laws.scase_of(M.core(M.Conred6{}, M.NcNone{}, True{}, liabq, redq, info, crr, c, hy)) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, hs)))
        case False{}:
          scase_b(M.Conred6{}, liabq, info, redq, crr, c, hy)
    case M.Conred5{}:
      scase_b(M.Conred5{}, liabq, info, redq, crr, c, hy)

def Laws.an_agreement_with_none_of_these_is_a_scheme_case(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, h0, hn, hc, hl, hs):
  match scope:
    case M.Outside{}:
      Empty.absurd({Laws.scase_of(M.assess_with(cf, M.Outside{}, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h0)))
    case M.Conred5{}:
      %Equal.sym(M.Nc, M.nc_from(M.not_regulated(M.Conred5{}, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.Conred5{}, agree), credit))), M.NcNone{}, nf_none(M.not_regulated(M.Conred5{}, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.Conred5{}, agree), credit)), hn, hc, hl)) : {Laws.scase_of(M.core(M.Conred5{}, _, s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.Conred5{}, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.Conred5{}, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(M.Conred5{}, M.year_of(agree), apr), M.mult(M.Conred5{}, by_year, M.year_of(agree)), M.Conred5{}, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))))) == True{} : Bool}
      scase_core(M.Conred5{}, s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.Conred5{}, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.Conred5{}, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(M.Conred5{}, M.year_of(agree), apr), M.mult(M.Conred5{}, by_year, M.year_of(agree)), M.Conred5{}, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), h0, hs)
    case M.Conred6{}:
      %Equal.sym(M.Nc, M.nc_from(M.not_regulated(M.Conred6{}, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.Conred6{}, agree), credit))), M.NcNone{}, nf_none(M.not_regulated(M.Conred6{}, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.Conred6{}, agree), credit)), hn, hc, hl)) : {Laws.scase_of(M.core(M.Conred6{}, _, s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.Conred6{}, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.Conred6{}, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(M.Conred6{}, M.year_of(agree), apr), M.mult(M.Conred6{}, by_year, M.year_of(agree)), M.Conred6{}, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))))) == True{} : Bool}
      scase_core(M.Conred6{}, s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.Conred6{}, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(M.Conred6{}, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(M.Conred6{}, M.year_of(agree), apr), M.mult(M.Conred6{}, by_year, M.year_of(agree)), M.Conred6{}, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), h0, hs)

# Pence counting
def not_not_eq(+x: Bool) -> {Bool.not(Bool.not(x)) == x : Bool}:
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def le_not(+x: Nat, +k: Nat) -> {Nat.is_le(x, k) == Bool.not(Nat.is_le(1n+k, x)) : Bool}:
  Equal.trans(Bool, Nat.is_le(x, k), Bool.not(Bool.not(Nat.is_le(x, k))), Bool.not(Nat.is_le(1n+k, x)),
    Equal.sym(Bool, Bool.not(Bool.not(Nat.is_le(x, k))), Nat.is_le(x, k), not_not_eq(Nat.is_le(x, k))),
    Equal.cong(Bool, Bool, z => Bool.not(z), Bool.not(Nat.is_le(x, k)), Nat.is_le(1n+k, x),
      Equal.sym(Bool, Nat.is_le(1n+k, x), Bool.not(Nat.is_le(x, k)),
        Equal.trans(Bool, Nat.is_le(1n+k, x), Nat.is_lt(k, x), Bool.not(Nat.is_le(x, k)), N.Nat.lt_is_succ_le(k, x), N.Nat.lt_is_not_le(k, x)))))

def ceil_le(+a: Nat, +m: Nat, +k: Nat) -> {Nat.is_le(M.ceil_div(a, 1n+m), k) == Nat.is_le(a, Nat.mul(k, 1n+m)) : Bool}:
  Equal.trans(Bool, Nat.is_le(M.ceil_div(a, 1n+m), k), Nat.is_le(Nat.div(Nat.add(a, m), 1n+m), k), Nat.is_le(a, Nat.mul(k, 1n+m)),
    Equal.cong(Nat, Bool, z => Nat.is_le(Nat.div(Nat.add(a, z), 1n+m), k), Nat.sub(m, 0n), m, N.Nat.sub_zero(m)),
    Equal.trans(Bool, Nat.is_le(Nat.div(Nat.add(a, m), 1n+m), k), Bool.not(Nat.is_le(1n+k, Nat.div(Nat.add(a, m), 1n+m))), Nat.is_le(a, Nat.mul(k, 1n+m)),
      le_not(Nat.div(Nat.add(a, m), 1n+m), k),
      Equal.trans(Bool, Bool.not(Nat.is_le(1n+k, Nat.div(Nat.add(a, m), 1n+m))), Bool.not(Nat.is_le(Nat.mul(1n+k, 1n+m), Nat.add(a, m))), Nat.is_le(a, Nat.mul(k, 1n+m)),
        Equal.cong(Bool, Bool, z => Bool.not(z), Nat.is_le(1n+k, Nat.div(Nat.add(a, m), 1n+m)), Nat.is_le(Nat.mul(1n+k, 1n+m), Nat.add(a, m)),
          Equal.sym(Bool, Nat.is_le(Nat.mul(1n+k, 1n+m), Nat.add(a, m)), Nat.is_le(1n+k, Nat.div(Nat.add(a, m), 1n+m)), div_iff(1n+k, m, Nat.add(a, m)))),
        Equal.trans(Bool, Bool.not(Nat.is_le(Nat.mul(1n+k, 1n+m), Nat.add(a, m))), Bool.not(Nat.is_le(1n+Nat.mul(k, 1n+m), a)), Nat.is_le(a, Nat.mul(k, 1n+m)),
          Equal.cong(Bool, Bool, z => Bool.not(z), Nat.is_le(Nat.mul(1n+k, 1n+m), Nat.add(a, m)), Nat.is_le(1n+Nat.mul(k, 1n+m), a),
            Equal.trans(Bool, Nat.is_le(Nat.mul(1n+k, 1n+m), Nat.add(a, m)), Nat.is_le(Nat.add(m, 1n+Nat.mul(k, 1n+m)), Nat.add(m, a)), Nat.is_le(1n+Nat.mul(k, 1n+m), a),
              Equal.trans(Bool, Nat.is_le(Nat.mul(1n+k, 1n+m), Nat.add(a, m)), Nat.is_le(Nat.add(m, 1n+Nat.mul(k, 1n+m)), Nat.add(a, m)), Nat.is_le(Nat.add(m, 1n+Nat.mul(k, 1n+m)), Nat.add(m, a)),
                Equal.cong(Nat, Bool, z => Nat.is_le(z, Nat.add(a, m)), Nat.mul(1n+k, 1n+m), Nat.add(m, 1n+Nat.mul(k, 1n+m)), Equal.sym(Nat, Nat.add(m, 1n+Nat.mul(k, 1n+m)), Nat.mul(1n+k, 1n+m), N.Nat.add_succ_r(m, Nat.mul(k, 1n+m)))),
                Equal.cong(Nat, Bool, z => Nat.is_le(Nat.add(m, 1n+Nat.mul(k, 1n+m)), z), Nat.add(a, m), Nat.add(m, a), N.Nat.add_comm(a, m))),
              N.Nat.le_cancel_add(m, 1n+Nat.mul(k, 1n+m), a))),
          Equal.sym(Bool, Nat.is_le(a, Nat.mul(k, 1n+m)), Bool.not(Nat.is_le(1n+Nat.mul(k, 1n+m), a)), le_not(a, Nat.mul(k, 1n+m)))))))

def Laws.a_pounds_figure_is_at_most_n_when_the_pence_are_at_most_n_times_100(c, n):
  ceil_le(c, 99n, n)

def Laws.the_de_minimis_is_150_pounds_in_conred_5(c):
  {==}

def Laws.the_de_minimis_is_150_pounds_outside_both_schemes(c):
  {==}

def Laws.the_de_minimis_is_120_pounds_in_conred_6(c):
  {==}

def thousands_pence(+credit: Nat, +k: Nat) -> {Nat.is_le(M.thousands(credit), k) == Nat.is_le(credit, Nat.mul(Nat.mul(k, 1000n), 100n)) : Bool}:
  Equal.trans(Bool, Nat.is_le(M.thousands(credit), k), Nat.is_le(M.pounds_up(credit), Nat.mul(k, 1000n)), Nat.is_le(credit, Nat.mul(Nat.mul(k, 1000n), 100n)),
    ceil_le(M.pounds_up(credit), 999n, k),
    ceil_le(credit, 99n, Nat.mul(k, 1000n)))

def Laws.a_credit_is_within_k_thousand_pounds_when_its_pence_are_at_most_k_times_1000_times_100(credit, k):
  thousands_pence(credit, k)

def Laws.the_credit_limit_is_k_thousand_pounds_in_pence(credit, k):
  thousands_pence(credit, k)


def rq_gen_b(+scope: M.Scheme, +nc: M.Nc, +liabq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hq: {Bool.or(Bool.not(Laws.nc_is_none(nc)), Bool.or(liabq, Bool.not(Laws.info_loss(info)))) == True{} : Bool}) -> {M.after_b(scope, nc, liabq, True{}, info, crr, c, hy) == M.after_b(scope, nc, liabq, False{}, info, crr, c, hy) : M.Ans}:
  match nc:
    case M.NcNone{}:
      match liabq:
        case True{}:
          {==}
        case False{}:
          match info:
            case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
              match loss:
                case True{}:
                  Empty.absurd({M.after_b(scope, M.NcNone{}, False{}, True{}, M.Info{high, very, rel, und, unfair, True{}}, crr, c, hy) == M.after_b(scope, M.NcNone{}, False{}, False{}, M.Info{high, very, rel, und, unfair, True{}}, crr, c, hy) : M.Ans}, N.Bool.false_is_not_true(hq))
                case False{}:
                  {==}
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}

def rq_gen(+scope: M.Scheme, +nc: M.Nc, +s1q: Bool, +liabq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hq: {Bool.or(Bool.or(Nat.is_eq(M.scheme_tag(scope), 0n), Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q)), Bool.or(Bool.not(Laws.nc_is_none(nc)), Bool.or(liabq, Bool.not(Laws.info_loss(info))))) == True{} : Bool}) -> {M.core(scope, nc, s1q, liabq, True{}, info, crr, c, hy) == M.core(scope, nc, s1q, liabq, False{}, info, crr, c, hy) : M.Ans}:
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred5{}:
      rq_gen_b(M.Conred5{}, nc, liabq, info, crr, c, hy, hq)
    case M.Conred6{}:
      match s1q:
        case True{}:
          {==}
        case False{}:
          rq_gen_b(M.Conred6{}, nc, liabq, info, crr, c, hy, hq)

def Laws.quashing_the_redress_rules_changes_nothing_unless_the_rules_find_loss(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, high55, every, by_year, eight, hq):
  rq_gen(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), s1q, liabq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), hq)

# Hybrid wiring
def Laws.the_hybrid_figures_are_built_from_the_payments_the_rules_say(cf, a, b, e, n, c, g, cap3):
  {==}

def Laws.cap_3_lowers_the_figure_to_cap_3_when_there_is_one(m, x):
  {==}

def Laws.with_no_cap_3_the_figure_is_not_lowered(m):
  {==}

def Laws.the_hybrid_is_built_from_the_payments_at_the_apr_the_adjusted_rate_and_the_5th_percentile(cf, scope, year, dca, apr, p, n, c, g, m, cap3):
  {==}

def Laws.cap_3_is_what_was_paid_less_the_credit_plus_interest_on_that(cf, t, tac, g):
  {==}

def Laws.cap_3_is_absent_when_the_amount_paid_is_not_given(cf, tac, g):
  {==}

# Rebuttal
def and_false(+x: Bool) -> {Bool.and(x, False{}) == False{} : Bool}:
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def rebutted_no_loss(+high: Bool, +very: Bool, +rel: M.Rel, +d_dca: Bool, +d_high: Bool, +d_tied: Bool, +rebut: Bool) -> {Laws.info_loss(M.info_of(high, very, rel, d_dca, d_high, d_tied, True{}, rebut)) == False{} : Bool}:
  %Equal.sym(Bool, Bool.and(M.unfair(M.undisclosed(rel, d_dca, d_high, d_tied)), False{}), False{}, and_false(M.unfair(M.undisclosed(rel, d_dca, d_high, d_tied)))) : {Bool.and(_, Bool.not(Bool.and(rebut, Bool.not(M.dca_of(M.undisclosed(rel, d_dca, d_high, d_tied)))))) == False{} : Bool}
  {==}

def nr_b(+scope: M.Scheme, +nc: M.Nc, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hl: {Laws.info_loss(info) == False{} : Bool}) -> {Laws.no_redress(M.after_b(scope, nc, False{}, redq, info, crr, c, hy)) == True{} : Bool}:
  match nc:
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}
    case M.NcNone{}:
      match info:
        case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
          %Equal.sym(Bool, loss, False{}, hl) : {Laws.no_redress(M.after_b(scope, M.NcNone{}, False{}, redq, M.Info{high, very, rel, und, unfair, _}, crr, c, hy)) == True{} : Bool}
          {==}

def nr_core(+scope: M.Scheme, +nc: M.Nc, +s1q: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hl: {Laws.info_loss(info) == False{} : Bool}, hs: {Bool.and(Nat.is_eq(M.scheme_tag(scope), 6n), s1q) == False{} : Bool}) -> {Laws.no_redress(M.core(scope, nc, s1q, False{}, redq, info, crr, c, hy)) == True{} : Bool}:
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred6{}:
      match s1q:
        case True{}:
          Empty.absurd({Laws.no_redress(M.core(M.Conred6{}, nc, True{}, False{}, redq, info, crr, c, hy)) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, hs)))
        case False{}:
          nr_b(M.Conred6{}, nc, redq, info, crr, c, hy, hl)
    case M.Conred5{}:
      nr_b(M.Conred5{}, nc, redq, info, crr, c, hy, hl)

def Laws.a_rebutted_unfair_relationship_gives_no_redress(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, hl, hs):
  %Equal.sym(Bool, liabq, False{}, hl) : {Laws.no_redress(M.assess_with(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, True{}, rebut, paid, redr, s1q, _, redq, high55, every, by_year, eight)) == True{} : Bool}
  nr_core(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), s1q, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, True{}, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), rebutted_no_loss(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, rebut), hs)

# Interest walk
def Laws.one_day_inside_a_year_is_one_day_at_that_years_rate(r, rest):
  {==}

def Laws.the_last_day_of_a_year_is_counted_at_that_years_rate_not_the_next(r, t, rest):
  {==}

def Laws.the_last_day_of_a_leap_year_is_counted_at_that_years_rate(r, t, u, rest):
  {==}

def Laws.a_whole_leap_year_is_366_days(r, t, u, rest):
  {==}

def Laws.a_whole_non_leap_year_is_365_days(r, t, rest):
  {==}

# The rule's set-up
def Laws.the_rules_setup_has_48_steps():
  {==}

def Laws.the_rules_setup_has_34_bits():
  {==}

def Laws.the_rules_setup_has_the_digit_base():
  {==}

def Laws.the_rules_digit_base_is_64_times_64():
  {==}


# Unfair field under the rebuttal
def rebutted_not_unfair(+high: Bool, +very: Bool, +rel: M.Rel, +d_dca: Bool, +d_high: Bool, +d_tied: Bool, +rebut: Bool) -> {Laws.info_unfair(M.info_of(high, very, rel, d_dca, d_high, d_tied, True{}, rebut)) == False{} : Bool}:
  and_false(M.unfair(M.undisclosed(rel, d_dca, d_high, d_tied)))

def Laws.a_rebutted_unfair_relationship_is_found_not_unfair(high, very, rel, d_dca, d_high, d_tied, rebut):
  rebutted_not_unfair(high, very, rel, d_dca, d_high, d_tied, rebut)

def iu_b(+scope: M.Scheme, +nc: M.Nc, +liabq: Bool, +info: M.Info, +redq: Bool, +crr: Bool, +c: Nat, +hy: M.Hy, hu: {Laws.info_unfair(info) == False{} : Bool}) -> {Laws.info_unfair(Laws.ans_info(M.after_b(scope, nc, liabq, redq, info, crr, c, hy))) == False{} : Bool}:
  match nc:
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}
    case M.NcNone{}:
      match liabq:
        case True{}:
          {==}
        case False{}:
          match info:
            case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
              match unfair:
                case True{}:
                  Empty.absurd({Laws.info_unfair(Laws.ans_info(M.after_b(scope, M.NcNone{}, False{}, redq, M.Info{high, very, rel, und, True{}, loss}, crr, c, hy))) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, hu)))
                case False{}:
                  match loss:
                    case False{}:
                      {==}
                    case True{}:
                      match redq:
                        case True{}:
                          {==}
                        case False{}:
                          match crr:
                            case True{}:
                              {==}
                            case False{}:
                              {==}

def iu_core(+scope: M.Scheme, +nc: M.Nc, +s1q: Bool, +liabq: Bool, +redq: Bool, +info: M.Info, +crr: Bool, +c: Nat, +hy: M.Hy, hu: {Laws.info_unfair(info) == False{} : Bool}) -> {Laws.info_unfair(Laws.ans_info(M.core(scope, nc, s1q, liabq, redq, info, crr, c, hy))) == False{} : Bool}:
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred6{}:
      match s1q:
        case True{}:
          {==}
        case False{}:
          iu_b(M.Conred6{}, nc, liabq, info, redq, crr, c, hy, hu)
    case M.Conred5{}:
      iu_b(M.Conred5{}, nc, liabq, info, redq, crr, c, hy, hu)

def Laws.a_rebutted_unfair_relationship_is_reported_as_not_unfair_on_the_whole_answer(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight):
  iu_core(scope, M.nc_of(scope, M.not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(scope, agree), credit))), s1q, liabq, redq, M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, True{}, rebut), M.repayment(every, M.undisclosed(M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied), M.very_high(comm, tcc, credit)), M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.hybrid(cf, M.minimal(scope, M.year_of(agree), apr), M.mult(scope, by_year, M.year_of(agree)), scope, M.year_of(agree), dca, apr, credit, n, M.crr_amount(cf, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(cf, paid, credit, M.between(M.table(eight), agree, redr))), rebutted_not_unfair(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(scope, comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, rebut))

# Payment schedules: the carried interest
# ---------------------------------------

def Laws.one_walk_gives_the_same_quotient_and_remainder(steps, base, sent, dv):
  match steps:
    case 0n:
      {==}
    case 1n+fewer:
      %Equal.sym(M.Qr, M.both(fewer, Nat.div(base, 2n), sent, dv), M.Qr{M.times_over(fewer, Nat.div(base, 2n), sent, dv), M.left_over(fewer, Nat.div(base, 2n), sent, dv)}, Laws.one_walk_gives_the_same_quotient_and_remainder(fewer, Nat.div(base, 2n), sent, dv)) : {M.next_digit(_, Nat.mod(base, 2n), sent, dv) == M.Qr{M.times_over(1n+fewer, base, sent, dv), M.left_over(1n+fewer, base, sent, dv)} : M.Qr}
      {==}

# The model's long division is exact: quotient x divisor + remainder is the product.
law exact_split:
  for +st: Nat
  for +base: Nat
  for +sent: Nat
  for +dp: Nat
  {Nat.add(Nat.mul(M.times_over(st, base, sent, 1n+dp), 1n+dp), M.left_over(st, base, sent, 1n+dp)) == Nat.mul(base, sent) : Nat}

def exact_split(st, base, sent, dp):
  %Equal.sym(Nat, M.times_over(st, base, sent, 1n+dp), Nat.div(Nat.mul(base, sent), 1n+dp), to_exact(st, base, sent, dp)) : {Nat.add(Nat.mul(_, 1n+dp), M.left_over(st, base, sent, 1n+dp)) == Nat.mul(base, sent) : Nat}
  %Equal.sym(Nat, M.left_over(st, base, sent, 1n+dp), Nat.mod(Nat.mul(base, sent), 1n+dp), lo_exact(st, base, sent, dp)) : {Nat.add(Nat.mul(Nat.div(Nat.mul(base, sent), 1n+dp), 1n+dp), _) == Nat.mul(base, sent) : Nat}
  N.Nat.div_mod(Nat.mul(base, sent), dp)

# (w + (q + (l + r))) is (q + r) + (w + l).
law regroup:
  for +w: Nat
  for +q: Nat
  for +l: Nat
  for +r: Nat
  {Nat.add(w, Nat.add(q, Nat.add(l, r))) == Nat.add(Nat.add(q, r), Nat.add(w, l)) : Nat}

def regroup(w, q, l, r):
  %Equal.sym(Nat, Nat.add(Nat.add(q, r), Nat.add(w, l)), Nat.add(q, Nat.add(r, Nat.add(w, l))), N.Nat.add_assoc(q, r, Nat.add(w, l))) : {Nat.add(w, Nat.add(q, Nat.add(l, r))) == _ : Nat}
  %Equal.sym(Nat, Nat.add(r, Nat.add(w, l)), Nat.add(w, Nat.add(r, l)), N.Nat.add_swap(r, w, l)) : {Nat.add(w, Nat.add(q, Nat.add(l, r))) == Nat.add(q, _) : Nat}
  %Equal.sym(Nat, Nat.add(q, Nat.add(w, Nat.add(r, l))), Nat.add(w, Nat.add(q, Nat.add(r, l))), N.Nat.add_swap(q, w, Nat.add(r, l))) : {Nat.add(w, Nat.add(q, Nat.add(l, r))) == _ : Nat}
  %Equal.sym(Nat, Nat.add(r, l), Nat.add(l, r), N.Nat.add_comm(r, l)) : {Nat.add(w, Nat.add(q, Nat.add(l, r))) == Nat.add(w, Nat.add(q, _)) : Nat}
  {==}

# One step of the carry, with the line's quotient q and remainder r written as such.
law step_arith:
  for +w: Nat
  for +l: Nat
  for +x: Nat
  for +q: Nat
  for +r: Nat
  for +dp: Nat
  for +h: {Nat.add(Nat.mul(q, 1n+dp), r) == x : Nat}
  {Nat.add(Nat.mul(Nat.add(w, Nat.add(q, Nat.div(Nat.add(l, r), 1n+dp))), 1n+dp), Nat.mod(Nat.add(l, r), 1n+dp)) == Nat.add(x, Nat.add(Nat.mul(w, 1n+dp), l)) : Nat}

def step_arith(w, l, x, q, r, dp, h):
  %Equal.sym(Nat, Nat.mul(Nat.add(w, Nat.add(q, Nat.div(Nat.add(l, r), 1n+dp))), 1n+dp), Nat.add(Nat.mul(w, 1n+dp), Nat.mul(Nat.add(q, Nat.div(Nat.add(l, r), 1n+dp)), 1n+dp)), N.Nat.mul_add_r(w, Nat.add(q, Nat.div(Nat.add(l, r), 1n+dp)), 1n+dp)) : {Nat.add(_, Nat.mod(Nat.add(l, r), 1n+dp)) == Nat.add(x, Nat.add(Nat.mul(w, 1n+dp), l)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.add(q, Nat.div(Nat.add(l, r), 1n+dp)), 1n+dp), Nat.add(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(Nat.add(l, r), 1n+dp), 1n+dp)), N.Nat.mul_add_r(q, Nat.div(Nat.add(l, r), 1n+dp), 1n+dp)) : {Nat.add(Nat.add(Nat.mul(w, 1n+dp), _), Nat.mod(Nat.add(l, r), 1n+dp)) == Nat.add(x, Nat.add(Nat.mul(w, 1n+dp), l)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(w, 1n+dp), Nat.add(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(Nat.add(l, r), 1n+dp), 1n+dp))), Nat.mod(Nat.add(l, r), 1n+dp)), Nat.add(Nat.mul(w, 1n+dp), Nat.add(Nat.add(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(Nat.add(l, r), 1n+dp), 1n+dp)), Nat.mod(Nat.add(l, r), 1n+dp))), N.Nat.add_assoc(Nat.mul(w, 1n+dp), Nat.add(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(Nat.add(l, r), 1n+dp), 1n+dp)), Nat.mod(Nat.add(l, r), 1n+dp))) : {_ == Nat.add(x, Nat.add(Nat.mul(w, 1n+dp), l)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(Nat.add(l, r), 1n+dp), 1n+dp)), Nat.mod(Nat.add(l, r), 1n+dp)), Nat.add(Nat.mul(q, 1n+dp), Nat.add(Nat.mul(Nat.div(Nat.add(l, r), 1n+dp), 1n+dp), Nat.mod(Nat.add(l, r), 1n+dp))), N.Nat.add_assoc(Nat.mul(q, 1n+dp), Nat.mul(Nat.div(Nat.add(l, r), 1n+dp), 1n+dp), Nat.mod(Nat.add(l, r), 1n+dp))) : {Nat.add(Nat.mul(w, 1n+dp), _) == Nat.add(x, Nat.add(Nat.mul(w, 1n+dp), l)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.mul(Nat.div(Nat.add(l, r), 1n+dp), 1n+dp), Nat.mod(Nat.add(l, r), 1n+dp)), Nat.add(l, r), N.Nat.div_mod(Nat.add(l, r), dp)) : {Nat.add(Nat.mul(w, 1n+dp), Nat.add(Nat.mul(q, 1n+dp), _)) == Nat.add(x, Nat.add(Nat.mul(w, 1n+dp), l)) : Nat}
  %h : {Nat.add(Nat.mul(w, 1n+dp), Nat.add(Nat.mul(q, 1n+dp), Nat.add(l, r))) == Nat.add(_, Nat.add(Nat.mul(w, 1n+dp), l)) : Nat}
  regroup(Nat.mul(w, 1n+dp), Nat.mul(q, 1n+dp), l, r)

law add_qr_value:
  for +c: M.Carry
  for +q: Nat
  for +r: Nat
  for +x: Nat
  for +dp: Nat
  for +h: {Nat.add(Nat.mul(q, 1n+dp), r) == x : Nat}
  {Laws.value(M.add_qr(c, M.Qr{q, r}, 1n+dp), 1n+dp) == Nat.add(x, Laws.value(c, 1n+dp)) : Nat}

def add_qr_value(c, q, r, x, dp, h):
  match c:
    case M.Carry{+w, +l}:
      step_arith(w, l, x, q, r, dp, h)

def Laws.gathering_interest_adds_it_exactly(steps, dp, c, p, g):
  %Equal.sym(M.Qr, M.both(steps, p, Nat.mul(2n, g), 1n+dp), M.Qr{M.times_over(steps, p, Nat.mul(2n, g), 1n+dp), M.left_over(steps, p, Nat.mul(2n, g), 1n+dp)}, Laws.one_walk_gives_the_same_quotient_and_remainder(steps, p, Nat.mul(2n, g), 1n+dp)) : {Laws.value(M.add_qr(c, _, 1n+dp), 1n+dp) == Nat.add(Nat.mul(p, Nat.mul(2n, g)), Laws.value(c, 1n+dp)) : Nat}
  add_qr_value(c, M.times_over(steps, p, Nat.mul(2n, g), 1n+dp), M.left_over(steps, p, Nat.mul(2n, g), 1n+dp), Nat.mul(p, Nat.mul(2n, g)), dp, exact_split(steps, p, Nat.mul(2n, g), dp))

law add_qr_left:
  for +c: M.Carry
  for +qr: M.Qr
  for +dp: Nat
  {Nat.is_le(Laws.left_of(M.add_qr(c, qr, 1n+dp)), dp) == True{} : Bool}

def add_qr_left(c, qr, dp):
  match c:
    case M.Carry{w, +l}:
      match qr:
        case M.Qr{q, +r}:
          N.Nat.mod_small(Nat.add(l, r), dp)

def Laws.what_is_left_over_stays_below_the_divisor(steps, dp, c, p, g):
  add_qr_left(c, M.both(steps, p, Nat.mul(2n, g), 1n+dp), dp)

# Two carries that stand for the same figure, each with less than the divisor left over, are
# the same carry.
law carry_same:
  for +w1: Nat
  for +l1: Nat
  for +w2: Nat
  for +l2: Nat
  for +dp: Nat
  for +e: {Nat.add(Nat.mul(w1, 1n+dp), l1) == Nat.add(Nat.mul(w2, 1n+dp), l2) : Nat}
  for +h1: {Nat.is_le(l1, dp) == True{} : Bool}
  for +h2: {Nat.is_le(l2, dp) == True{} : Bool}
  {M.Carry{w1, l1} == M.Carry{w2, l2} : M.Carry}

def carry_same(w1, l1, w2, l2, dp, e, h1, h2):
  +x = Nat.add(Nat.mul(w2, 1n+dp), l2)
  +a = Equal.trans(Nat, w1, Nat.div(x, 1n+dp), w2, N.Nat.div_is(x, w1, l1, dp, e, h1), Equal.sym(Nat, w2, Nat.div(x, 1n+dp), N.Nat.div_is(x, w2, l2, dp, {==}, h2)))
  %Equal.sym(Nat, w1, w2, a) : {M.Carry{_, l1} == M.Carry{w2, l2} : M.Carry}
  Equal.cong(Nat, M.Carry, z => M.Carry{w2, z}, l1, l2, N.Nat.add_cancel(Nat.mul(w2, 1n+dp), l1, l2,
    Equal.trans(Nat, Nat.add(Nat.mul(w2, 1n+dp), l1), Nat.add(Nat.mul(w1, 1n+dp), l1), x,
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(z, 1n+dp), l1), w2, w1, Equal.sym(Nat, w1, w2, a)),
      e)))

law carry_eq:
  for +c: M.Carry
  for +d: M.Carry
  for +dp: Nat
  for +e: {Laws.value(c, 1n+dp) == Laws.value(d, 1n+dp) : Nat}
  for +h1: {Nat.is_le(Laws.left_of(c), dp) == True{} : Bool}
  for +h2: {Nat.is_le(Laws.left_of(d), dp) == True{} : Bool}
  {c == d : M.Carry}

def carry_eq(c, d, dp, e, h1, h2):
  match c:
    case M.Carry{+w1, +l1}:
      match d:
        case M.Carry{+w2, +l2}:
          carry_same(w1, l1, w2, l2, dp, e, h1, h2)

# Payment schedules: adding up over the lines
# -------------------------------------------

law short_is:
  for +nil: Bool
  for +paid: Nat
  for +other: Nat
  {M.short(nil, paid, other) == Laws.below_one(nil, paid, other) : Nat}

def short_is(nil, paid, other):
  match nil:
    case True{}:
      {==}
    case False{}:
      {==}

law tally_add_up:
  for +st: Nat
  for +dv: Nat
  for +t: M.Tally
  for +u: Nat
  for +d: Nat
  for +g: Nat
  {Laws.up_of(M.tally_add(st, dv, t, u, d, g)) == Nat.add(Laws.up_of(t), u) : Nat}

def tally_add_up(st, dv, t, u, d, g):
  match t:
    case M.Tally{tu, td, iu, id}:
      {==}

law tally_add_down:
  for +st: Nat
  for +dv: Nat
  for +t: M.Tally
  for +u: Nat
  for +d: Nat
  for +g: Nat
  {Laws.down_of(M.tally_add(st, dv, t, u, d, g)) == Nat.add(Laws.down_of(t), d) : Nat}

def tally_add_down(st, dv, t, u, d, g):
  match t:
    case M.Tally{tu, td, iu, id}:
      {==}

law tally_add_int_up:
  for +st: Nat
  for +dv: Nat
  for +t: M.Tally
  for +u: Nat
  for +d: Nat
  for +g: Nat
  {Laws.int_up_of(M.tally_add(st, dv, t, u, d, g)) == M.gather(st, dv, Laws.int_up_of(t), u, g) : M.Carry}

def tally_add_int_up(st, dv, t, u, d, g):
  match t:
    case M.Tally{tu, td, iu, id}:
      {==}

law tally_add_int_down:
  for +st: Nat
  for +dv: Nat
  for +t: M.Tally
  for +u: Nat
  for +d: Nat
  for +g: Nat
  {Laws.int_down_of(M.tally_add(st, dv, t, u, d, g)) == M.gather(st, dv, Laws.int_down_of(t), d, g) : M.Carry}

def tally_add_int_down(st, dv, t, u, d, g):
  match t:
    case M.Tally{tu, td, iu, id}:
      {==}

law tally_up:
  for +st: Nat
  for +dv: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  for +t: M.Tally
  {Laws.up_of(M.tally_of(st, dv, tbl, redr, nil, gaps, t)) == Nat.add(Laws.up_of(t), Laws.above(gaps)) : Nat}

def tally_up(st, dv, tbl, redr, nil, gaps, t):
  match gaps:
    case Nil{}:
      Equal.sym(Nat, Nat.add(Laws.up_of(t), 0n), Laws.up_of(t), N.Nat.add_zero_r(Laws.up_of(t)))
    case gap <> +rest:
      match gap:
        case M.Gap{+date, +paid, +other}:
          +next = M.tally_add(st, dv, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))
          eq_trans3(Nat, Laws.up_of(M.tally_of(st, dv, tbl, redr, nil, rest, next)), Nat.add(Laws.up_of(next), Laws.above(rest)), Nat.add(Nat.add(Laws.up_of(t), Nat.sub(paid, other)), Laws.above(rest)), Nat.add(Laws.up_of(t), Nat.add(Nat.sub(paid, other), Laws.above(rest))),
            tally_up(st, dv, tbl, redr, nil, rest, next),
            Equal.cong(Nat, Nat, z => Nat.add(z, Laws.above(rest)), Laws.up_of(next), Nat.add(Laws.up_of(t), Nat.sub(paid, other)), tally_add_up(st, dv, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))),
            N.Nat.add_assoc(Laws.up_of(t), Nat.sub(paid, other), Laws.above(rest)))

law tally_down:
  for +st: Nat
  for +dv: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  for +t: M.Tally
  {Laws.down_of(M.tally_of(st, dv, tbl, redr, nil, gaps, t)) == Nat.add(Laws.down_of(t), Laws.below(nil, gaps)) : Nat}

def tally_down(st, dv, tbl, redr, nil, gaps, t):
  match gaps:
    case Nil{}:
      Equal.sym(Nat, Nat.add(Laws.down_of(t), 0n), Laws.down_of(t), N.Nat.add_zero_r(Laws.down_of(t)))
    case gap <> +rest:
      match gap:
        case M.Gap{+date, +paid, +other}:
          +next = M.tally_add(st, dv, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))
          eq_trans3(Nat, Laws.down_of(M.tally_of(st, dv, tbl, redr, nil, rest, next)), Nat.add(Laws.down_of(next), Laws.below(nil, rest)), Nat.add(Nat.add(Laws.down_of(t), Laws.below_one(nil, paid, other)), Laws.below(nil, rest)), Nat.add(Laws.down_of(t), Nat.add(Laws.below_one(nil, paid, other), Laws.below(nil, rest))),
            tally_down(st, dv, tbl, redr, nil, rest, next),
            Equal.cong(Nat, Nat, z => Nat.add(z, Laws.below(nil, rest)), Laws.down_of(next), Nat.add(Laws.down_of(t), Laws.below_one(nil, paid, other)),
              Equal.trans(Nat, Laws.down_of(next), Nat.add(Laws.down_of(t), M.short(nil, paid, other)), Nat.add(Laws.down_of(t), Laws.below_one(nil, paid, other)),
                tally_add_down(st, dv, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr)),
                Equal.cong(Nat, Nat, z => Nat.add(Laws.down_of(t), z), M.short(nil, paid, other), Laws.below_one(nil, paid, other), short_is(nil, paid, other)))),
            N.Nat.add_assoc(Laws.down_of(t), Laws.below_one(nil, paid, other), Laws.below(nil, rest)))

# (x + v) + r is v + (x + r).
law shuffle_in:
  for +x: Nat
  for +v: Nat
  for +r: Nat
  {Nat.add(Nat.add(x, v), r) == Nat.add(v, Nat.add(x, r)) : Nat}

def shuffle_in(x, v, r):
  Equal.trans(Nat, Nat.add(Nat.add(x, v), r), Nat.add(x, Nat.add(v, r)), Nat.add(v, Nat.add(x, r)), N.Nat.add_assoc(x, v, r), N.Nat.add_swap(x, v, r))

law tally_value_up:
  for +st: Nat
  for +dp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  for +t: M.Tally
  {Laws.value(Laws.int_up_of(M.tally_of(st, 1n+dp, tbl, redr, nil, gaps, t)), 1n+dp) == Nat.add(Laws.value(Laws.int_up_of(t), 1n+dp), Laws.days_above(tbl, redr, gaps)) : Nat}

def tally_value_up(st, dp, tbl, redr, nil, gaps, t):
  match gaps:
    case Nil{}:
      Equal.sym(Nat, Nat.add(Laws.value(Laws.int_up_of(t), 1n+dp), 0n), Laws.value(Laws.int_up_of(t), 1n+dp), N.Nat.add_zero_r(Laws.value(Laws.int_up_of(t), 1n+dp)))
    case gap <> +rest:
      match gap:
        case M.Gap{+date, +paid, +other}:
          +next = M.tally_add(st, 1n+dp, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))
          +x = Nat.mul(Nat.sub(paid, other), Nat.mul(2n, M.between(tbl, date, redr)))
          eq_trans3(Nat, Laws.value(Laws.int_up_of(M.tally_of(st, 1n+dp, tbl, redr, nil, rest, next)), 1n+dp), Nat.add(Laws.value(Laws.int_up_of(next), 1n+dp), Laws.days_above(tbl, redr, rest)), Nat.add(Nat.add(x, Laws.value(Laws.int_up_of(t), 1n+dp)), Laws.days_above(tbl, redr, rest)), Nat.add(Laws.value(Laws.int_up_of(t), 1n+dp), Nat.add(x, Laws.days_above(tbl, redr, rest))),
            tally_value_up(st, dp, tbl, redr, nil, rest, next),
            Equal.cong(Nat, Nat, z => Nat.add(z, Laws.days_above(tbl, redr, rest)), Laws.value(Laws.int_up_of(next), 1n+dp), Nat.add(x, Laws.value(Laws.int_up_of(t), 1n+dp)),
              Equal.trans(Nat, Laws.value(Laws.int_up_of(next), 1n+dp), Laws.value(M.gather(st, 1n+dp, Laws.int_up_of(t), Nat.sub(paid, other), M.between(tbl, date, redr)), 1n+dp), Nat.add(x, Laws.value(Laws.int_up_of(t), 1n+dp)),
                Equal.cong(M.Carry, Nat, z => Laws.value(z, 1n+dp), Laws.int_up_of(next), M.gather(st, 1n+dp, Laws.int_up_of(t), Nat.sub(paid, other), M.between(tbl, date, redr)), tally_add_int_up(st, 1n+dp, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))),
                Laws.gathering_interest_adds_it_exactly(st, dp, Laws.int_up_of(t), Nat.sub(paid, other), M.between(tbl, date, redr)))),
            shuffle_in(x, Laws.value(Laws.int_up_of(t), 1n+dp), Laws.days_above(tbl, redr, rest)))

law tally_value_down:
  for +st: Nat
  for +dp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  for +t: M.Tally
  {Laws.value(Laws.int_down_of(M.tally_of(st, 1n+dp, tbl, redr, nil, gaps, t)), 1n+dp) == Nat.add(Laws.value(Laws.int_down_of(t), 1n+dp), Laws.days_below(nil, tbl, redr, gaps)) : Nat}

def tally_value_down(st, dp, tbl, redr, nil, gaps, t):
  match gaps:
    case Nil{}:
      Equal.sym(Nat, Nat.add(Laws.value(Laws.int_down_of(t), 1n+dp), 0n), Laws.value(Laws.int_down_of(t), 1n+dp), N.Nat.add_zero_r(Laws.value(Laws.int_down_of(t), 1n+dp)))
    case gap <> +rest:
      match gap:
        case M.Gap{+date, +paid, +other}:
          +next = M.tally_add(st, 1n+dp, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))
          +x = Nat.mul(Laws.below_one(nil, paid, other), Nat.mul(2n, M.between(tbl, date, redr)))
          eq_trans3(Nat, Laws.value(Laws.int_down_of(M.tally_of(st, 1n+dp, tbl, redr, nil, rest, next)), 1n+dp), Nat.add(Laws.value(Laws.int_down_of(next), 1n+dp), Laws.days_below(nil, tbl, redr, rest)), Nat.add(Nat.add(x, Laws.value(Laws.int_down_of(t), 1n+dp)), Laws.days_below(nil, tbl, redr, rest)), Nat.add(Laws.value(Laws.int_down_of(t), 1n+dp), Nat.add(x, Laws.days_below(nil, tbl, redr, rest))),
            tally_value_down(st, dp, tbl, redr, nil, rest, next),
            Equal.cong(Nat, Nat, z => Nat.add(z, Laws.days_below(nil, tbl, redr, rest)), Laws.value(Laws.int_down_of(next), 1n+dp), Nat.add(x, Laws.value(Laws.int_down_of(t), 1n+dp)),
              eq_trans3(Nat, Laws.value(Laws.int_down_of(next), 1n+dp), Laws.value(M.gather(st, 1n+dp, Laws.int_down_of(t), M.short(nil, paid, other), M.between(tbl, date, redr)), 1n+dp), Nat.add(Nat.mul(M.short(nil, paid, other), Nat.mul(2n, M.between(tbl, date, redr))), Laws.value(Laws.int_down_of(t), 1n+dp)), Nat.add(x, Laws.value(Laws.int_down_of(t), 1n+dp)),
                Equal.cong(M.Carry, Nat, z => Laws.value(z, 1n+dp), Laws.int_down_of(next), M.gather(st, 1n+dp, Laws.int_down_of(t), M.short(nil, paid, other), M.between(tbl, date, redr)), tally_add_int_down(st, 1n+dp, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))),
                Laws.gathering_interest_adds_it_exactly(st, dp, Laws.int_down_of(t), M.short(nil, paid, other), M.between(tbl, date, redr)),
                Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(z, Nat.mul(2n, M.between(tbl, date, redr))), Laws.value(Laws.int_down_of(t), 1n+dp)), M.short(nil, paid, other), Laws.below_one(nil, paid, other), short_is(nil, paid, other)))),
            shuffle_in(x, Laws.value(Laws.int_down_of(t), 1n+dp), Laws.days_below(nil, tbl, redr, rest)))

law tally_left_up:
  for +st: Nat
  for +dp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  for +t: M.Tally
  for +h: {Nat.is_le(Laws.left_of(Laws.int_up_of(t)), dp) == True{} : Bool}
  {Nat.is_le(Laws.left_of(Laws.int_up_of(M.tally_of(st, 1n+dp, tbl, redr, nil, gaps, t))), dp) == True{} : Bool}

def tally_left_up(st, dp, tbl, redr, nil, gaps, t, h):
  match gaps:
    case Nil{}:
      h
    case gap <> +rest:
      match gap:
        case M.Gap{+date, +paid, +other}:
          +next = M.tally_add(st, 1n+dp, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))
          tally_left_up(st, dp, tbl, redr, nil, rest, next,
            Equal.trans(Bool, Nat.is_le(Laws.left_of(Laws.int_up_of(next)), dp), Nat.is_le(Laws.left_of(M.gather(st, 1n+dp, Laws.int_up_of(t), Nat.sub(paid, other), M.between(tbl, date, redr))), dp), True{},
              Equal.cong(M.Carry, Bool, z => Nat.is_le(Laws.left_of(z), dp), Laws.int_up_of(next), M.gather(st, 1n+dp, Laws.int_up_of(t), Nat.sub(paid, other), M.between(tbl, date, redr)), tally_add_int_up(st, 1n+dp, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))),
              Laws.what_is_left_over_stays_below_the_divisor(st, dp, Laws.int_up_of(t), Nat.sub(paid, other), M.between(tbl, date, redr))))

law tally_left_down:
  for +st: Nat
  for +dp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +gaps: +List<M.Gap>
  for +t: M.Tally
  for +h: {Nat.is_le(Laws.left_of(Laws.int_down_of(t)), dp) == True{} : Bool}
  {Nat.is_le(Laws.left_of(Laws.int_down_of(M.tally_of(st, 1n+dp, tbl, redr, nil, gaps, t))), dp) == True{} : Bool}

def tally_left_down(st, dp, tbl, redr, nil, gaps, t, h):
  match gaps:
    case Nil{}:
      h
    case gap <> +rest:
      match gap:
        case M.Gap{+date, +paid, +other}:
          +next = M.tally_add(st, 1n+dp, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))
          tally_left_down(st, dp, tbl, redr, nil, rest, next,
            Equal.trans(Bool, Nat.is_le(Laws.left_of(Laws.int_down_of(next)), dp), Nat.is_le(Laws.left_of(M.gather(st, 1n+dp, Laws.int_down_of(t), M.short(nil, paid, other), M.between(tbl, date, redr))), dp), True{},
              Equal.cong(M.Carry, Bool, z => Nat.is_le(Laws.left_of(z), dp), Laws.int_down_of(next), M.gather(st, 1n+dp, Laws.int_down_of(t), M.short(nil, paid, other), M.between(tbl, date, redr)), tally_add_int_down(st, 1n+dp, t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))),
              Laws.what_is_left_over_stays_below_the_divisor(st, dp, Laws.int_down_of(t), M.short(nil, paid, other), M.between(tbl, date, redr))))

law two_nats:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for +p: {a == c : Nat}
  for +q: {b == d : Nat}
  {M.Tally{a, b, M.Carry{0n, 0n}, M.Carry{0n, 0n}} == M.Tally{c, d, M.Carry{0n, 0n}, M.Carry{0n, 0n}} : M.Tally}

def two_nats(a, b, c, d, p, q):
  %Equal.sym(Nat, a, c, p) : {M.Tally{_, b, M.Carry{0n, 0n}, M.Carry{0n, 0n}} == M.Tally{c, d, M.Carry{0n, 0n}, M.Carry{0n, 0n}} : M.Tally}
  Equal.cong(Nat, M.Tally, z => M.Tally{c, z, M.Carry{0n, 0n}, M.Carry{0n, 0n}}, b, d, q)

def Laws.the_differentials_are_added_up(steps, dv, tbl, redr, nil, gaps):
  two_nats(Laws.up_of(M.tally_of(steps, dv, tbl, redr, nil, gaps, M.nothing())), Laws.down_of(M.tally_of(steps, dv, tbl, redr, nil, gaps, M.nothing())), Laws.above(gaps), Laws.below(nil, gaps),
    tally_up(steps, dv, tbl, redr, nil, gaps, M.nothing()), tally_down(steps, dv, tbl, redr, nil, gaps, M.nothing()))

def Laws.the_interest_over_any_lines_is_the_exact_sum(steps, dp, tbl, redr, nil, gaps):
  two_nats(Laws.value(Laws.int_up_of(M.tally_of(steps, 1n+dp, tbl, redr, nil, gaps, M.nothing())), 1n+dp), Laws.value(Laws.int_down_of(M.tally_of(steps, 1n+dp, tbl, redr, nil, gaps, M.nothing())), 1n+dp), Laws.days_above(tbl, redr, gaps), Laws.days_below(nil, tbl, redr, gaps),
    tally_value_up(steps, dp, tbl, redr, nil, gaps, M.nothing()), tally_value_down(steps, dp, tbl, redr, nil, gaps, M.nothing()))

# Payment schedules: D and cap 2 are the exact figure rounded once
# ----------------------------------------------------------------

law sub_none:
  for +a: Nat
  for +b: Nat
  for +h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.sub(a, b) == 0n : Nat}

def sub_none(a, b, h):
  match a b:
    case 0n _:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.sub(1n+ap, 0n) == 0n : Nat}, N.Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      sub_none(ap, bp, h)

law short_side:
  for +n1: Nat
  for +n2: Nat
  for +y: Nat
  for +r: Nat
  for +dp: Nat
  for +hr: {Nat.is_le(r, dp) == True{} : Bool}
  for +e: {Nat.add(n1, Nat.add(1n+dp, y)) == Nat.add(n2, r) : Nat}
  {Nat.is_le(n1, n2) == True{} : Bool}

def short_side(n1, n2, y, r, dp, hr, e):
  +s = Nat.add(1n, Nat.add(n1, y))
  +e2 = Equal.trans(Nat, Nat.add(dp, s), Nat.add(n1, Nat.add(1n+dp, y)), Nat.add(n2, r),
    eq_trans3(Nat, Nat.add(dp, s), 1n+Nat.add(dp, Nat.add(n1, y)), Nat.add(1n+dp, Nat.add(n1, y)), Nat.add(n1, Nat.add(1n+dp, y)),
      N.Nat.add_succ_r(dp, Nat.add(n1, y)),
      {==},
      N.Nat.add_swap(1n+dp, n1, y)),
    e)
  +h1 = Equal.trans(Bool, Nat.is_le(Nat.add(dp, s), Nat.add(n2, dp)), Nat.is_le(Nat.add(n2, r), Nat.add(n2, dp)), True{},
    Equal.cong(Nat, Bool, z => Nat.is_le(z, Nat.add(n2, dp)), Nat.add(dp, s), Nat.add(n2, r), e2),
    N.Nat.add_le_add(n2, n2, r, dp, N.Nat.le_refl(n2), hr))
  +h2 = Equal.trans(Bool, Nat.is_le(s, n2), Nat.is_le(Nat.add(dp, s), Nat.add(dp, n2)), True{},
    Equal.sym(Bool, Nat.is_le(Nat.add(dp, s), Nat.add(dp, n2)), Nat.is_le(s, n2), N.Nat.le_cancel_add(dp, s, n2)),
    Equal.trans(Bool, Nat.is_le(Nat.add(dp, s), Nat.add(dp, n2)), Nat.is_le(Nat.add(dp, s), Nat.add(n2, dp)), True{},
      Equal.cong(Nat, Bool, z => Nat.is_le(Nat.add(dp, s), z), Nat.add(dp, n2), Nat.add(n2, dp), N.Nat.add_comm(dp, n2)),
      h1))
  N.Nat.le_trans(n1, s, n2, N.Nat.le_succ(n1, Nat.add(n1, y), N.Nat.le_add_right(n1, n1, y, N.Nat.le_refl(n1))), h2)

# If n1 + b d = n2 + a d + r with r below d, then a - b (never below nothing) is the quotient
# of n1 - n2 (never below nothing) by d.
law peel:
  for +n1: Nat
  for +n2: Nat
  for +a: Nat
  for +b: Nat
  for +r: Nat
  for +dp: Nat
  for +hr: {Nat.is_le(r, dp) == True{} : Bool}
  for +e: {Nat.add(n1, Nat.mul(b, 1n+dp)) == Nat.add(Nat.add(n2, Nat.mul(a, 1n+dp)), r) : Nat}
  {Nat.sub(a, b) == Nat.div(Nat.sub(n1, n2), 1n+dp) : Nat}

def peel(n1, n2, a, b, r, dp, hr, e):
  match a b:
    case 0n 0n:
      +en = eq_trans3(Nat, n1, Nat.add(n1, 0n), Nat.add(Nat.add(n2, 0n), r), Nat.add(n2, r),
        Equal.sym(Nat, Nat.add(n1, 0n), n1, N.Nat.add_zero_r(n1)),
        e,
        Equal.cong(Nat, Nat, z => Nat.add(z, r), Nat.add(n2, 0n), n2, N.Nat.add_zero_r(n2)))
      +es = Equal.trans(Nat, Nat.sub(n1, n2), Nat.sub(Nat.add(n2, r), n2), r,
        Equal.cong(Nat, Nat, z => Nat.sub(z, n2), n1, Nat.add(n2, r), en),
        N.Nat.sub_add_same(n2, r))
      %Equal.sym(Nat, Nat.sub(n1, n2), r, es) : {0n == Nat.div(_, 1n+dp) : Nat}
      N.Nat.div_is(r, 0n, r, dp, {==}, hr)
    case 1n+ap 1n+bp:
      +l = N.Nat.add_swap(n1, 1n+dp, Nat.mul(bp, 1n+dp))
      +rr = eq_trans3(Nat, Nat.add(Nat.add(n2, Nat.add(1n+dp, Nat.mul(ap, 1n+dp))), r), Nat.add(Nat.add(1n+dp, Nat.add(n2, Nat.mul(ap, 1n+dp))), r), Nat.add(1n+dp, Nat.add(Nat.add(n2, Nat.mul(ap, 1n+dp)), r)), Nat.add(1n+dp, Nat.add(Nat.add(n2, Nat.mul(ap, 1n+dp)), r)),
        Equal.cong(Nat, Nat, z => Nat.add(z, r), Nat.add(n2, Nat.add(1n+dp, Nat.mul(ap, 1n+dp))), Nat.add(1n+dp, Nat.add(n2, Nat.mul(ap, 1n+dp))), N.Nat.add_swap(n2, 1n+dp, Nat.mul(ap, 1n+dp))),
        N.Nat.add_assoc(1n+dp, Nat.add(n2, Nat.mul(ap, 1n+dp)), r),
        {==})
      +e2 = N.Nat.add_cancel(1n+dp, Nat.add(n1, Nat.mul(bp, 1n+dp)), Nat.add(Nat.add(n2, Nat.mul(ap, 1n+dp)), r),
        eq_trans3(Nat, Nat.add(1n+dp, Nat.add(n1, Nat.mul(bp, 1n+dp))), Nat.add(n1, Nat.add(1n+dp, Nat.mul(bp, 1n+dp))), Nat.add(Nat.add(n2, Nat.add(1n+dp, Nat.mul(ap, 1n+dp))), r), Nat.add(1n+dp, Nat.add(Nat.add(n2, Nat.mul(ap, 1n+dp)), r)),
          Equal.sym(Nat, Nat.add(n1, Nat.add(1n+dp, Nat.mul(bp, 1n+dp))), Nat.add(1n+dp, Nat.add(n1, Nat.mul(bp, 1n+dp))), l),
          e,
          rr))
      peel(n1, n2, ap, bp, r, dp, hr, e2)
    case 1n+ap 0n:
      +q = Nat.add(1n+dp, Nat.mul(ap, 1n+dp))
      +en = eq_trans3(Nat, n1, Nat.add(n1, 0n), Nat.add(Nat.add(n2, q), r), Nat.add(n2, Nat.add(q, r)),
        Equal.sym(Nat, Nat.add(n1, 0n), n1, N.Nat.add_zero_r(n1)),
        e,
        N.Nat.add_assoc(n2, q, r))
      +es = Equal.trans(Nat, Nat.sub(n1, n2), Nat.sub(Nat.add(n2, Nat.add(q, r)), n2), Nat.add(q, r),
        Equal.cong(Nat, Nat, z => Nat.sub(z, n2), n1, Nat.add(n2, Nat.add(q, r)), en),
        N.Nat.sub_add_same(n2, Nat.add(q, r)))
      %Equal.sym(Nat, Nat.sub(n1, n2), Nat.add(q, r), es) : {1n+ap == Nat.div(_, 1n+dp) : Nat}
      N.Nat.div_is(Nat.add(q, r), 1n+ap, r, dp, {==}, hr)
    case 0n 1n+bp:
      +e2 = Equal.trans(Nat, Nat.add(n1, Nat.add(1n+dp, Nat.mul(bp, 1n+dp))), Nat.add(Nat.add(n2, 0n), r), Nat.add(n2, r),
        e,
        Equal.cong(Nat, Nat, z => Nat.add(z, r), Nat.add(n2, 0n), n2, N.Nat.add_zero_r(n2)))
      +es = sub_none(n1, n2, short_side(n1, n2, Nat.mul(bp, 1n+dp), r, dp, hr, e2))
      %Equal.sym(Nat, Nat.sub(n1, n2), 0n, es) : {0n == Nat.div(_, 1n+dp) : Nat}
      {==}

# The shortfall once the rounded interest is known to be x - y, with
# iu + k + y d = id + x d + r.
law finish_net:
  for +up: Nat
  for +down: Nat
  for +x: Nat
  for +y: Nat
  for +iu: Nat
  for +id: Nat
  for +k: Nat
  for +r: Nat
  for +dp: Nat
  for +hr: {Nat.is_le(r, dp) == True{} : Bool}
  for +e: {Nat.add(Nat.add(iu, k), Nat.mul(y, 1n+dp)) == Nat.add(Nat.add(id, Nat.mul(x, 1n+dp)), r) : Nat}
  {Nat.sub(Nat.add(up, x), Nat.add(down, y)) == Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(up, 1n+dp), iu), k), Nat.add(Nat.mul(down, 1n+dp), id)), 1n+dp) : Nat}

def finish_net(up, down, x, y, iu, id, k, r, dp, hr, e):
  peel(Nat.add(Nat.add(Nat.mul(up, 1n+dp), iu), k), Nat.add(Nat.mul(down, 1n+dp), id), Nat.add(up, x), Nat.add(down, y), r, dp, hr,
    %Equal.sym(Nat, Nat.mul(Nat.add(down, y), 1n+dp), Nat.add(Nat.mul(down, 1n+dp), Nat.mul(y, 1n+dp)), N.Nat.mul_add_r(down, y, 1n+dp)) : {Nat.add(Nat.add(Nat.add(Nat.mul(up, 1n+dp), iu), k), _) == Nat.add(Nat.add(Nat.add(Nat.mul(down, 1n+dp), id), Nat.mul(Nat.add(up, x), 1n+dp)), r) : Nat}
    %Equal.sym(Nat, Nat.mul(Nat.add(up, x), 1n+dp), Nat.add(Nat.mul(up, 1n+dp), Nat.mul(x, 1n+dp)), N.Nat.mul_add_r(up, x, 1n+dp)) : {Nat.add(Nat.add(Nat.add(Nat.mul(up, 1n+dp), iu), k), Nat.add(Nat.mul(down, 1n+dp), Nat.mul(y, 1n+dp))) == Nat.add(Nat.add(Nat.add(Nat.mul(down, 1n+dp), id), _), r) : Nat}
    eq_trans3(Nat, Nat.add(Nat.add(Nat.add(Nat.mul(up, 1n+dp), iu), k), Nat.add(Nat.mul(down, 1n+dp), Nat.mul(y, 1n+dp))), Nat.add(Nat.add(Nat.mul(up, 1n+dp), Nat.mul(down, 1n+dp)), Nat.add(Nat.add(iu, k), Nat.mul(y, 1n+dp))), Nat.add(Nat.add(Nat.mul(up, 1n+dp), Nat.mul(down, 1n+dp)), Nat.add(Nat.add(id, Nat.mul(x, 1n+dp)), r)), Nat.add(Nat.add(Nat.add(Nat.mul(down, 1n+dp), id), Nat.add(Nat.mul(up, 1n+dp), Nat.mul(x, 1n+dp))), r),
      N.Ac.same([Nat.mul(up, 1n+dp), iu, k, Nat.mul(down, 1n+dp), Nat.mul(y, 1n+dp)],
        N.Plus{N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.At{2n}}, N.Plus{N.At{3n}, N.At{4n}}},
        N.Plus{N.Plus{N.At{0n}, N.At{3n}}, N.Plus{N.Plus{N.At{1n}, N.At{2n}}, N.At{4n}}},
        {==}),
      Equal.cong(Nat, Nat, z => Nat.add(Nat.add(Nat.mul(up, 1n+dp), Nat.mul(down, 1n+dp)), z), Nat.add(Nat.add(iu, k), Nat.mul(y, 1n+dp)), Nat.add(Nat.add(id, Nat.mul(x, 1n+dp)), r), e),
      N.Ac.same([Nat.mul(up, 1n+dp), Nat.mul(down, 1n+dp), id, Nat.mul(x, 1n+dp), r],
        N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.Plus{N.Plus{N.At{2n}, N.At{3n}}, N.At{4n}}},
        N.Plus{N.Plus{N.Plus{N.At{1n}, N.At{2n}}, N.Plus{N.At{0n}, N.At{3n}}}, N.At{4n}},
        {==})))

law signed_net:
  for +up: Nat
  for +down: Nat
  for +x: Nat
  for +y: Nat
  {Nat.sub(Nat.add(up, Nat.sub(x, y)), Nat.add(down, Nat.sub(y, x))) == Nat.sub(Nat.add(up, x), Nat.add(down, y)) : Nat}

def signed_net(up, down, x, y):
  match x y:
    case 0n 0n:
      {==}
    case 1n+xp 0n:
      {==}
    case 0n 1n+yp:
      {==}
    case 1n+xp 1n+yp:
      %Equal.sym(Nat, Nat.add(up, 1n+xp), 1n+Nat.add(up, xp), N.Nat.add_succ_r(up, xp)) : {Nat.sub(Nat.add(up, Nat.sub(xp, yp)), Nat.add(down, Nat.sub(yp, xp))) == Nat.sub(_, Nat.add(down, 1n+yp)) : Nat}
      %Equal.sym(Nat, Nat.add(down, 1n+yp), 1n+Nat.add(down, yp), N.Nat.add_succ_r(down, yp)) : {Nat.sub(Nat.add(up, Nat.sub(xp, yp)), Nat.add(down, Nat.sub(yp, xp))) == Nat.sub(1n+Nat.add(up, xp), _) : Nat}
      signed_net(up, down, xp, yp)

# The case where the part left over above is at least the part left over below.
law round_over:
  for +b: Bool
  for +kp: Nat
  for +up: Nat
  for +down: Nat
  for +wu: Nat
  for +lu: Nat
  for +wd: Nat
  for +ld: Nat
  for +hle: {Nat.is_le(ld, lu) == True{} : Bool}
  for +hb: {Nat.is_le(1n+kp, Nat.sub(lu, ld)) == b : Bool}
  for +hu: {Nat.is_le(lu, Nat.add(kp, 1n+kp)) == True{} : Bool}
  {Nat.sub(Nat.add(up, Nat.add(wu, M.bump(b))), Nat.add(down, wd)) == Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(up, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wu, 1n+Nat.add(kp, 1n+kp)), lu)), 1n+kp), Nat.add(Nat.mul(down, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wd, 1n+Nat.add(kp, 1n+kp)), ld))), 1n+Nat.add(kp, 1n+kp)) : Nat}

def round_over(b, kp, up, down, wu, lu, wd, ld, hle, hb, hu):
  match b:
    case True{}:
      +dp = Nat.add(kp, 1n+kp)
      +k = Nat.add(1n, kp)
      +bw = Nat.mul(wu, 1n+dp)
      +bd = Nat.mul(wd, 1n+dp)
      +m = Nat.sub(lu, ld)
      +elu = N.Nat.add_then_sub(lu, ld, hle)
      +hm = N.Nat.le_trans(m, lu, dp, N.Nat.sub_le(lu, ld), hu)
      +r = Nat.sub(m, k)
      +em = N.Nat.add_then_sub(m, k, hb)
      +elu2 = Equal.trans(Nat, lu, Nat.add(ld, m), Nat.add(ld, Nat.add(k, r)),
        Equal.sym(Nat, Nat.add(ld, m), lu, elu),
        Equal.cong(Nat, Nat, z => Nat.add(ld, z), m, Nat.add(k, r), Equal.sym(Nat, Nat.add(k, r), m, em)))
      finish_net(up, down, Nat.add(wu, 1n), wd, Nat.add(bw, lu), Nat.add(bd, ld), k, r, dp,
        N.Nat.le_trans(r, m, dp, N.Nat.sub_le(m, k), hm),
        %Equal.sym(Nat, Nat.mul(Nat.add(wu, 1n), 1n+dp), Nat.add(bw, Nat.mul(1n, 1n+dp)), N.Nat.mul_add_r(wu, 1n, 1n+dp)) : {Nat.add(Nat.add(Nat.add(bw, lu), k), bd) == Nat.add(Nat.add(Nat.add(bd, ld), _), r) : Nat}
        %Equal.sym(Nat, Nat.mul(1n, 1n+dp), Nat.add(k, k), N.Nat.add_zero_r(1n+dp)) : {Nat.add(Nat.add(Nat.add(bw, lu), k), bd) == Nat.add(Nat.add(Nat.add(bd, ld), Nat.add(bw, _)), r) : Nat}
        %Equal.sym(Nat, lu, Nat.add(ld, Nat.add(k, r)), elu2) : {Nat.add(Nat.add(Nat.add(bw, _), k), bd) == Nat.add(Nat.add(Nat.add(bd, ld), Nat.add(bw, Nat.add(k, k))), r) : Nat}
        N.Ac.same([bw, ld, k, r, bd],
          N.Plus{N.Plus{N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.Plus{N.At{2n}, N.At{3n}}}}, N.At{2n}}, N.At{4n}},
          N.Plus{N.Plus{N.Plus{N.At{4n}, N.At{1n}}, N.Plus{N.At{0n}, N.Plus{N.At{2n}, N.At{2n}}}}, N.At{3n}},
          {==}))
    case False{}:
      +dp = Nat.add(kp, 1n+kp)
      +k = Nat.add(1n, kp)
      +bw = Nat.mul(wu, 1n+dp)
      +bd = Nat.mul(wd, 1n+dp)
      +m = Nat.sub(lu, ld)
      +elu = N.Nat.add_then_sub(lu, ld, hle)
      +hm = N.Nat.le_trans(m, lu, dp, N.Nat.sub_le(lu, ld), hu)
      +r = Nat.add(m, k)
      +hmk = Equal.trans(Bool, Nat.is_le(1n+m, k), Nat.is_lt(m, k), True{}, N.Nat.lt_is_succ_le(m, k), N.Nat.not_le_gives_lt(m, k, hb))
      finish_net(up, down, Nat.add(wu, 0n), wd, Nat.add(bw, lu), Nat.add(bd, ld), k, r, dp,
        N.Nat.add_le_add(m, kp, k, k, hmk, N.Nat.le_refl(k)),
        %Equal.sym(Nat, Nat.add(wu, 0n), wu, N.Nat.add_zero_r(wu)) : {Nat.add(Nat.add(Nat.add(bw, lu), k), bd) == Nat.add(Nat.add(Nat.add(bd, ld), Nat.mul(_, 1n+dp)), r) : Nat}
        %elu : {Nat.add(Nat.add(Nat.add(bw, _), k), bd) == Nat.add(Nat.add(Nat.add(bd, ld), bw), r) : Nat}
        N.Ac.same([bw, ld, m, k, bd],
          N.Plus{N.Plus{N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.At{2n}}}, N.At{3n}}, N.At{4n}},
          N.Plus{N.Plus{N.Plus{N.At{4n}, N.At{1n}}, N.At{0n}}, N.Plus{N.At{2n}, N.At{3n}}},
          {==}))

# The case where the part left over below is the larger: one whole unit is borrowed.
law round_under:
  for +b: Bool
  for +kp: Nat
  for +up: Nat
  for +down: Nat
  for +wu: Nat
  for +lu: Nat
  for +wd: Nat
  for +ld: Nat
  for +hle: {Nat.is_le(lu, ld) == True{} : Bool}
  for +hb: {Nat.is_le(Nat.sub(ld, lu), 1n+kp) == b : Bool}
  for +hd: {Nat.is_le(ld, Nat.add(kp, 1n+kp)) == True{} : Bool}
  {Nat.sub(Nat.add(up, Nat.add(wu, M.bump(b))), Nat.add(down, Nat.add(wd, 1n))) == Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(up, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wu, 1n+Nat.add(kp, 1n+kp)), lu)), 1n+kp), Nat.add(Nat.mul(down, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wd, 1n+Nat.add(kp, 1n+kp)), ld))), 1n+Nat.add(kp, 1n+kp)) : Nat}

def round_under(b, kp, up, down, wu, lu, wd, ld, hle, hb, hd):
  match b:
    case True{}:
      +dp = Nat.add(kp, 1n+kp)
      +k = Nat.add(1n, kp)
      +bw = Nat.mul(wu, 1n+dp)
      +bd = Nat.mul(wd, 1n+dp)
      +m = Nat.sub(ld, lu)
      +eld = N.Nat.add_then_sub(ld, lu, hle)
      +hm = N.Nat.le_trans(m, ld, dp, N.Nat.sub_le(ld, lu), hd)
      +eyd = Equal.trans(Nat, Nat.mul(Nat.add(wd, 1n), 1n+dp), Nat.add(bd, Nat.mul(1n, 1n+dp)), Nat.add(bd, Nat.add(k, k)),
        N.Nat.mul_add_r(wd, 1n, 1n+dp),
        Equal.cong(Nat, Nat, z => Nat.add(bd, z), Nat.mul(1n, 1n+dp), Nat.add(k, k), N.Nat.add_zero_r(1n+dp)))
      +r = Nat.sub(k, m)
      +em = N.Nat.add_then_sub(k, m, hb)
      finish_net(up, down, Nat.add(wu, 1n), Nat.add(wd, 1n), Nat.add(bw, lu), Nat.add(bd, ld), k, r, dp,
        N.Nat.le_trans(r, k, dp, N.Nat.sub_le(k, m), N.Nat.le_add_left(k, kp, k, N.Nat.le_refl(k))),
        %Equal.sym(Nat, Nat.mul(Nat.add(wd, 1n), 1n+dp), Nat.add(bd, Nat.add(k, k)), eyd) : {Nat.add(Nat.add(Nat.add(bw, lu), k), _) == Nat.add(Nat.add(Nat.add(bd, ld), Nat.mul(Nat.add(wu, 1n), 1n+dp)), r) : Nat}
        %Equal.sym(Nat, Nat.mul(Nat.add(wu, 1n), 1n+dp), Nat.add(bw, Nat.mul(1n, 1n+dp)), N.Nat.mul_add_r(wu, 1n, 1n+dp)) : {Nat.add(Nat.add(Nat.add(bw, lu), k), Nat.add(bd, Nat.add(k, k))) == Nat.add(Nat.add(Nat.add(bd, ld), _), r) : Nat}
        %Equal.sym(Nat, Nat.mul(1n, 1n+dp), Nat.add(k, k), N.Nat.add_zero_r(1n+dp)) : {Nat.add(Nat.add(Nat.add(bw, lu), k), Nat.add(bd, Nat.add(k, k))) == Nat.add(Nat.add(Nat.add(bd, ld), Nat.add(bw, _)), r) : Nat}
        %eld : {Nat.add(Nat.add(Nat.add(bw, lu), k), Nat.add(bd, Nat.add(k, k))) == Nat.add(Nat.add(Nat.add(bd, _), Nat.add(bw, Nat.add(k, k))), r) : Nat}
        eq_trans3(Nat, Nat.add(Nat.add(Nat.add(bw, lu), k), Nat.add(bd, Nat.add(k, k))), Nat.add(Nat.add(bw, Nat.add(lu, Nat.add(bd, Nat.add(k, k)))), k), Nat.add(Nat.add(bw, Nat.add(lu, Nat.add(bd, Nat.add(k, k)))), Nat.add(m, r)), Nat.add(Nat.add(Nat.add(bd, Nat.add(lu, m)), Nat.add(bw, Nat.add(k, k))), r),
          N.Ac.same([bw, lu, k, bd],
            N.Plus{N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.At{2n}}, N.Plus{N.At{3n}, N.Plus{N.At{2n}, N.At{2n}}}},
            N.Plus{N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.Plus{N.At{3n}, N.Plus{N.At{2n}, N.At{2n}}}}}, N.At{2n}},
            {==}),
          Equal.cong(Nat, Nat, z => Nat.add(Nat.add(bw, Nat.add(lu, Nat.add(bd, Nat.add(k, k)))), z), k, Nat.add(m, r), Equal.sym(Nat, Nat.add(m, r), k, em)),
          N.Ac.same([bw, lu, bd, k, m, r],
            N.Plus{N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.Plus{N.At{2n}, N.Plus{N.At{3n}, N.At{3n}}}}}, N.Plus{N.At{4n}, N.At{5n}}},
            N.Plus{N.Plus{N.Plus{N.At{2n}, N.Plus{N.At{1n}, N.At{4n}}}, N.Plus{N.At{0n}, N.Plus{N.At{3n}, N.At{3n}}}}, N.At{5n}},
            {==})))
    case False{}:
      +dp = Nat.add(kp, 1n+kp)
      +k = Nat.add(1n, kp)
      +bw = Nat.mul(wu, 1n+dp)
      +bd = Nat.mul(wd, 1n+dp)
      +m = Nat.sub(ld, lu)
      +eld = N.Nat.add_then_sub(ld, lu, hle)
      +hm = N.Nat.le_trans(m, ld, dp, N.Nat.sub_le(ld, lu), hd)
      +eyd = Equal.trans(Nat, Nat.mul(Nat.add(wd, 1n), 1n+dp), Nat.add(bd, Nat.mul(1n, 1n+dp)), Nat.add(bd, Nat.add(k, k)),
        N.Nat.mul_add_r(wd, 1n, 1n+dp),
        Equal.cong(Nat, Nat, z => Nat.add(bd, z), Nat.mul(1n, 1n+dp), Nat.add(k, k), N.Nat.add_zero_r(1n+dp)))
      +r = Nat.sub(Nat.add(k, 1n+dp), m)
      +hmm = N.Nat.le_trans(m, dp, Nat.add(k, 1n+dp), hm, N.Nat.le_add_left(dp, k, 1n+dp, N.Nat.le_succ(dp, dp, N.Nat.le_refl(dp))))
      +em = N.Nat.add_then_sub(Nat.add(k, 1n+dp), m, hmm)
      +hkm = Equal.trans(Bool, Nat.is_le(1n+k, m), Nat.is_lt(k, m), True{}, N.Nat.lt_is_succ_le(k, m), N.Nat.not_le_gives_lt(k, m, hb))
      +hsum = Equal.trans(Bool, Nat.is_le(Nat.add(k, 1n+dp), Nat.add(m, dp)), Nat.is_le(1n+Nat.add(k, dp), Nat.add(m, dp)), True{},
        Equal.cong(Nat, Bool, z => Nat.is_le(z, Nat.add(m, dp)), Nat.add(k, 1n+dp), 1n+Nat.add(k, dp), N.Nat.add_succ_r(k, dp)),
        N.Nat.add_le_add(1n+k, m, dp, dp, hkm, N.Nat.le_refl(dp)))
      finish_net(up, down, Nat.add(wu, 0n), Nat.add(wd, 1n), Nat.add(bw, lu), Nat.add(bd, ld), k, r, dp,
        N.Nat.sub_le_when(Nat.add(k, 1n+dp), m, dp, hsum),
        %Equal.sym(Nat, Nat.mul(Nat.add(wd, 1n), 1n+dp), Nat.add(bd, Nat.add(k, k)), eyd) : {Nat.add(Nat.add(Nat.add(bw, lu), k), _) == Nat.add(Nat.add(Nat.add(bd, ld), Nat.mul(Nat.add(wu, 0n), 1n+dp)), r) : Nat}
        %Equal.sym(Nat, Nat.add(wu, 0n), wu, N.Nat.add_zero_r(wu)) : {Nat.add(Nat.add(Nat.add(bw, lu), k), Nat.add(bd, Nat.add(k, k))) == Nat.add(Nat.add(Nat.add(bd, ld), Nat.mul(_, 1n+dp)), r) : Nat}
        %eld : {Nat.add(Nat.add(Nat.add(bw, lu), k), Nat.add(bd, Nat.add(k, k))) == Nat.add(Nat.add(Nat.add(bd, _), bw), r) : Nat}
        eq_trans3(Nat, Nat.add(Nat.add(Nat.add(bw, lu), k), Nat.add(bd, Nat.add(k, k))), Nat.add(Nat.add(bw, Nat.add(lu, bd)), Nat.add(k, 1n+dp)), Nat.add(Nat.add(bw, Nat.add(lu, bd)), Nat.add(m, r)), Nat.add(Nat.add(Nat.add(bd, Nat.add(lu, m)), bw), r),
          N.Ac.same([bw, lu, k, bd],
            N.Plus{N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.At{2n}}, N.Plus{N.At{3n}, N.Plus{N.At{2n}, N.At{2n}}}},
            N.Plus{N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.At{3n}}}, N.Plus{N.At{2n}, N.Plus{N.At{2n}, N.At{2n}}}},
            {==}),
          Equal.cong(Nat, Nat, z => Nat.add(Nat.add(bw, Nat.add(lu, bd)), z), Nat.add(k, 1n+dp), Nat.add(m, r), Equal.sym(Nat, Nat.add(m, r), Nat.add(k, 1n+dp), em)),
          N.Ac.same([bw, lu, bd, m, r],
            N.Plus{N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.At{2n}}}, N.Plus{N.At{3n}, N.At{4n}}},
            N.Plus{N.Plus{N.Plus{N.At{2n}, N.Plus{N.At{1n}, N.At{3n}}}, N.At{0n}}, N.At{4n}},
            {==})))

law round_cases:
  for +b: Bool
  for +kp: Nat
  for +up: Nat
  for +down: Nat
  for +wu: Nat
  for +lu: Nat
  for +wd: Nat
  for +ld: Nat
  for +hb: {Nat.is_le(ld, lu) == b : Bool}
  for +hu: {Nat.is_le(lu, Nat.add(kp, 1n+kp)) == True{} : Bool}
  for +hd: {Nat.is_le(ld, Nat.add(kp, 1n+kp)) == True{} : Bool}
  {M.net_up(up, down, M.round_pair(b, 1n+kp, wu, lu, wd, ld)) == Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(up, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wu, 1n+Nat.add(kp, 1n+kp)), lu)), 1n+kp), Nat.add(Nat.mul(down, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wd, 1n+Nat.add(kp, 1n+kp)), ld))), 1n+Nat.add(kp, 1n+kp)) : Nat}

def round_cases(b, kp, up, down, wu, lu, wd, ld, hb, hu, hd):
  match b:
    case True{}:
      +x = Nat.add(wu, M.bump(Nat.is_le(1n+kp, Nat.sub(lu, ld))))
      Equal.trans(Nat, Nat.sub(Nat.add(up, Nat.sub(x, wd)), Nat.add(down, Nat.sub(wd, x))), Nat.sub(Nat.add(up, x), Nat.add(down, wd)), Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(up, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wu, 1n+Nat.add(kp, 1n+kp)), lu)), 1n+kp), Nat.add(Nat.mul(down, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wd, 1n+Nat.add(kp, 1n+kp)), ld))), 1n+Nat.add(kp, 1n+kp)),
        signed_net(up, down, x, wd),
        round_over(Nat.is_le(1n+kp, Nat.sub(lu, ld)), kp, up, down, wu, lu, wd, ld, hb, {==}, hu))
    case False{}:
      +x = Nat.add(wu, M.bump(Nat.is_le(Nat.sub(ld, lu), 1n+kp)))
      +y = Nat.add(wd, 1n)
      +hlt = N.Nat.not_le_gives_lt(lu, ld, hb)
      Equal.trans(Nat, Nat.sub(Nat.add(up, Nat.sub(x, y)), Nat.add(down, Nat.sub(y, x))), Nat.sub(Nat.add(up, x), Nat.add(down, y)), Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(up, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wu, 1n+Nat.add(kp, 1n+kp)), lu)), 1n+kp), Nat.add(Nat.mul(down, 1n+Nat.add(kp, 1n+kp)), Nat.add(Nat.mul(wd, 1n+Nat.add(kp, 1n+kp)), ld))), 1n+Nat.add(kp, 1n+kp)),
        signed_net(up, down, x, y),
        round_under(Nat.is_le(Nat.sub(ld, lu), 1n+kp), kp, up, down, wu, lu, wd, ld, N.Nat.lt_to_le(lu, ld, hlt), {==}, hd))

# D worked from the tally alone.
def exact_net(+kp: Nat, +up: Nat, +down: Nat, +vu: Nat, +vd: Nat) -> Nat:
  Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(up, 1n+Nat.add(kp, 1n+kp)), vu), 1n+kp), Nat.add(Nat.mul(down, 1n+Nat.add(kp, 1n+kp)), vd)), 1n+Nat.add(kp, 1n+kp))

law net_tally:
  for +kp: Nat
  for +t: M.Tally
  for +hu: {Nat.is_le(Laws.left_of(Laws.int_up_of(t)), Nat.add(kp, 1n+kp)) == True{} : Bool}
  for +hd: {Nat.is_le(Laws.left_of(Laws.int_down_of(t)), Nat.add(kp, 1n+kp)) == True{} : Bool}
  {M.net_of(1n+kp, t) == exact_net(kp, Laws.up_of(t), Laws.down_of(t), Laws.value(Laws.int_up_of(t), 1n+Nat.add(kp, 1n+kp)), Laws.value(Laws.int_down_of(t), 1n+Nat.add(kp, 1n+kp))) : Nat}

def net_tally(kp, t, hu, hd):
  match t:
    case M.Tally{+up, +down, +iu, +id}:
      match iu:
        case M.Carry{+wu, +lu}:
          match id:
            case M.Carry{+wd, +ld}:
              round_cases(Nat.is_le(ld, lu), kp, up, down, wu, lu, wd, ld, {==}, hu, hd)

law exact_of:
  for +kp: Nat
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for +a2: Nat
  for +b2: Nat
  for +c2: Nat
  for +d2: Nat
  for +ea: {a == a2 : Nat}
  for +eb: {b == b2 : Nat}
  for +ec: {c == c2 : Nat}
  for +ed: {d == d2 : Nat}
  {exact_net(kp, a, b, c, d) == exact_net(kp, a2, b2, c2, d2) : Nat}

def exact_of(kp, a, b, c, d, a2, b2, c2, d2, ea, eb, ec, ed):
  %ea : {exact_net(kp, a, b, c, d) == exact_net(kp, _, b2, c2, d2) : Nat}
  %eb : {exact_net(kp, a, b, c, d) == exact_net(kp, a, _, c2, d2) : Nat}
  %ec : {exact_net(kp, a, b, c, d) == exact_net(kp, a, b, _, d2) : Nat}
  %ed : {exact_net(kp, a, b, c, d) == exact_net(kp, a, b, c, _) : Nat}
  {==}

def Laws.the_shortfall_is_the_exact_figure_rounded_half_up_once(steps, kp, tbl, redr, nil, gaps):
  +dp = Nat.add(kp, 1n+kp)
  +t = M.tally_of(steps, 1n+dp, tbl, redr, nil, gaps, M.nothing())
  Equal.trans(Nat, M.net_of(1n+kp, t), exact_net(kp, Laws.up_of(t), Laws.down_of(t), Laws.value(Laws.int_up_of(t), 1n+dp), Laws.value(Laws.int_down_of(t), 1n+dp)), exact_net(kp, Laws.above(gaps), Laws.below(nil, gaps), Laws.days_above(tbl, redr, gaps), Laws.days_below(nil, tbl, redr, gaps)),
    net_tally(kp, t,
      tally_left_up(steps, dp, tbl, redr, nil, gaps, M.nothing(), N.Nat.zero_le(dp)),
      tally_left_down(steps, dp, tbl, redr, nil, gaps, M.nothing(), N.Nat.zero_le(dp))),
    exact_of(kp, Laws.up_of(t), Laws.down_of(t), Laws.value(Laws.int_up_of(t), 1n+dp), Laws.value(Laws.int_down_of(t), 1n+dp), Laws.above(gaps), Laws.below(nil, gaps), Laws.days_above(tbl, redr, gaps), Laws.days_below(nil, tbl, redr, gaps),
      tally_up(steps, 1n+dp, tbl, redr, nil, gaps, M.nothing()),
      tally_down(steps, 1n+dp, tbl, redr, nil, gaps, M.nothing()),
      tally_value_up(steps, dp, tbl, redr, nil, gaps, M.nothing()),
      tally_value_down(steps, dp, tbl, redr, nil, gaps, M.nothing())))

# Paying more, or less being due at the lower rate
# ------------------------------------------------

def net_gaps(+steps: Nat, +kp: Nat, +tbl: +List<Nat>, +redr: M.Date, +nil: Bool, +gaps: +List<M.Gap>) -> Nat:
  M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, gaps, M.nothing()))

law exact_mono:
  for +kp: Nat
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for +a2: Nat
  for +b2: Nat
  for +c2: Nat
  for +d2: Nat
  for +ha: {Nat.is_le(a, a2) == True{} : Bool}
  for +hb: {Nat.is_le(b2, b) == True{} : Bool}
  for +hc: {Nat.is_le(c, c2) == True{} : Bool}
  for +hd: {Nat.is_le(d2, d) == True{} : Bool}
  {Nat.is_le(exact_net(kp, a, b, c, d), exact_net(kp, a2, b2, c2, d2)) == True{} : Bool}

def exact_mono(kp, a, b, c, d, a2, b2, c2, d2, ha, hb, hc, hd):
  +w = Nat.add(1n, Nat.add(kp, 1n+kp))
  +p = Nat.add(Nat.add(Nat.mul(a, w), c), 1n+kp)
  +p2 = Nat.add(Nat.add(Nat.mul(a2, w), c2), 1n+kp)
  +q = Nat.add(Nat.mul(b, w), d)
  +q2 = Nat.add(Nat.mul(b2, w), d2)
  +hp = N.Nat.add_le_add(Nat.add(Nat.mul(a, w), c), Nat.add(Nat.mul(a2, w), c2), 1n+kp, 1n+kp,
    N.Nat.add_le_add(Nat.mul(a, w), Nat.mul(a2, w), c, c2, le_mul_r(a, a2, w, ha), hc), N.Nat.le_refl(1n+kp))
  +hq = N.Nat.add_le_add(Nat.mul(b2, w), Nat.mul(b, w), d2, d, le_mul_r(b2, b, w, hb), hd)
  Nat.div_mono(Nat.sub(p, q), Nat.sub(p2, q2), Nat.add(kp, 1n+kp),
    N.Nat.le_trans(Nat.sub(p, q), Nat.sub(p2, q), Nat.sub(p2, q2), N.Nat.sub_le_mono(p, p2, q, hp), N.Nat.sub_le_anti(p2, q2, q, hq)))

law more_over:
  for +paid: Nat
  for +other: Nat
  for +more: Nat
  for +less: Nat
  {Nat.is_le(Nat.sub(paid, other), Nat.sub(Nat.add(paid, more), Nat.sub(other, less))) == True{} : Bool}

def more_over(paid, other, more, less):
  N.Nat.le_trans(Nat.sub(paid, other), Nat.sub(Nat.add(paid, more), other), Nat.sub(Nat.add(paid, more), Nat.sub(other, less)),
    N.Nat.sub_le_mono(paid, Nat.add(paid, more), other, N.Nat.le_add_right(paid, paid, more, N.Nat.le_refl(paid))),
    N.Nat.sub_le_anti(Nat.add(paid, more), Nat.sub(other, less), other, N.Nat.sub_le(other, less)))

law more_under:
  for +nil: Bool
  for +paid: Nat
  for +other: Nat
  for +more: Nat
  for +less: Nat
  {Nat.is_le(Laws.below_one(nil, Nat.add(paid, more), Nat.sub(other, less)), Laws.below_one(nil, paid, other)) == True{} : Bool}

def more_under(nil, paid, other, more, less):
  match nil:
    case True{}:
      {==}
    case False{}:
      N.Nat.le_trans(Nat.sub(Nat.sub(other, less), Nat.add(paid, more)), Nat.sub(other, Nat.add(paid, more)), Nat.sub(other, paid),
        N.Nat.sub_le_mono(Nat.sub(other, less), other, Nat.add(paid, more), N.Nat.sub_le(other, less)),
        N.Nat.sub_le_anti(other, paid, Nat.add(paid, more), N.Nat.le_add_right(paid, paid, more, N.Nat.le_refl(paid))))

law above_mono:
  for +lines: +List<Laws.Shift>
  {Nat.is_le(Laws.above(Laws.as_it_was(lines)), Laws.above(Laws.with_more(lines))) == True{} : Bool}

def above_mono(lines):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case Laws.Shift{date, +paid, +other, +more, +less}:
          N.Nat.add_le_add(Nat.sub(paid, other), Nat.sub(Nat.add(paid, more), Nat.sub(other, less)), Laws.above(Laws.as_it_was(rest)), Laws.above(Laws.with_more(rest)),
            more_over(paid, other, more, less), above_mono(rest))

law below_mono:
  for +nil: Bool
  for +lines: +List<Laws.Shift>
  {Nat.is_le(Laws.below(nil, Laws.with_more(lines)), Laws.below(nil, Laws.as_it_was(lines))) == True{} : Bool}

def below_mono(nil, lines):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case Laws.Shift{date, +paid, +other, +more, +less}:
          N.Nat.add_le_add(Laws.below_one(nil, Nat.add(paid, more), Nat.sub(other, less)), Laws.below_one(nil, paid, other), Laws.below(nil, Laws.with_more(rest)), Laws.below(nil, Laws.as_it_was(rest)),
            more_under(nil, paid, other, more, less), below_mono(nil, rest))

law days_above_mono:
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +lines: +List<Laws.Shift>
  {Nat.is_le(Laws.days_above(tbl, redr, Laws.as_it_was(lines)), Laws.days_above(tbl, redr, Laws.with_more(lines))) == True{} : Bool}

def days_above_mono(tbl, redr, lines):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case Laws.Shift{+date, +paid, +other, +more, +less}:
          +g = Nat.mul(2n, M.between(tbl, date, redr))
          N.Nat.add_le_add(Nat.mul(Nat.sub(paid, other), g), Nat.mul(Nat.sub(Nat.add(paid, more), Nat.sub(other, less)), g), Laws.days_above(tbl, redr, Laws.as_it_was(rest)), Laws.days_above(tbl, redr, Laws.with_more(rest)),
            le_mul_r(Nat.sub(paid, other), Nat.sub(Nat.add(paid, more), Nat.sub(other, less)), g, more_over(paid, other, more, less)), days_above_mono(tbl, redr, rest))

law days_below_mono:
  for +nil: Bool
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +lines: +List<Laws.Shift>
  {Nat.is_le(Laws.days_below(nil, tbl, redr, Laws.with_more(lines)), Laws.days_below(nil, tbl, redr, Laws.as_it_was(lines))) == True{} : Bool}

def days_below_mono(nil, tbl, redr, lines):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case Laws.Shift{+date, +paid, +other, +more, +less}:
          +g = Nat.mul(2n, M.between(tbl, date, redr))
          N.Nat.add_le_add(Nat.mul(Laws.below_one(nil, Nat.add(paid, more), Nat.sub(other, less)), g), Nat.mul(Laws.below_one(nil, paid, other), g), Laws.days_below(nil, tbl, redr, Laws.with_more(rest)), Laws.days_below(nil, tbl, redr, Laws.as_it_was(rest)),
            le_mul_r(Laws.below_one(nil, Nat.add(paid, more), Nat.sub(other, less)), Laws.below_one(nil, paid, other), g, more_under(nil, paid, other, more, less)), days_below_mono(nil, tbl, redr, rest))

def Laws.paying_more_or_a_lower_rate_never_lowers_the_shortfall(steps, kp, tbl, redr, nil, lines):
  +was = Laws.as_it_was(lines)
  +now = Laws.with_more(lines)
  %Equal.sym(Nat, net_gaps(steps, kp, tbl, redr, nil, was), exact_net(kp, Laws.above(was), Laws.below(nil, was), Laws.days_above(tbl, redr, was), Laws.days_below(nil, tbl, redr, was)), Laws.the_shortfall_is_the_exact_figure_rounded_half_up_once(steps, kp, tbl, redr, nil, was)) : {Nat.is_le(_, net_gaps(steps, kp, tbl, redr, nil, now)) == True{} : Bool}
  %Equal.sym(Nat, net_gaps(steps, kp, tbl, redr, nil, now), exact_net(kp, Laws.above(now), Laws.below(nil, now), Laws.days_above(tbl, redr, now), Laws.days_below(nil, tbl, redr, now)), Laws.the_shortfall_is_the_exact_figure_rounded_half_up_once(steps, kp, tbl, redr, nil, now)) : {Nat.is_le(exact_net(kp, Laws.above(was), Laws.below(nil, was), Laws.days_above(tbl, redr, was), Laws.days_below(nil, tbl, redr, was)), _) == True{} : Bool}
  exact_mono(kp, Laws.above(was), Laws.below(nil, was), Laws.days_above(tbl, redr, was), Laws.days_below(nil, tbl, redr, was), Laws.above(now), Laws.below(nil, now), Laws.days_above(tbl, redr, now), Laws.days_below(nil, tbl, redr, now),
    above_mono(lines), below_mono(nil, lines), days_above_mono(tbl, redr, lines), days_below_mono(nil, tbl, redr, lines))

# The order of the lines
# ----------------------

law gathered_value:
  for +st: Nat
  for +dp: Nat
  for +c: M.Carry
  for +p1: Nat
  for +g1: Nat
  for +p2: Nat
  for +g2: Nat
  {Laws.value(M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p1, g1), p2, g2), 1n+dp) == Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), Laws.value(c, 1n+dp))) : Nat}

def gathered_value(st, dp, c, p1, g1, p2, g2):
  Equal.trans(Nat, Laws.value(M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p1, g1), p2, g2), 1n+dp), Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), Laws.value(M.gather(st, 1n+dp, c, p1, g1), 1n+dp)), Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), Laws.value(c, 1n+dp))),
    Laws.gathering_interest_adds_it_exactly(st, dp, M.gather(st, 1n+dp, c, p1, g1), p2, g2),
    Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), z), Laws.value(M.gather(st, 1n+dp, c, p1, g1), 1n+dp), Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), Laws.value(c, 1n+dp)), Laws.gathering_interest_adds_it_exactly(st, dp, c, p1, g1)))

law gather_swaps:
  for +st: Nat
  for +dp: Nat
  for +c: M.Carry
  for +p1: Nat
  for +g1: Nat
  for +p2: Nat
  for +g2: Nat
  {M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p1, g1), p2, g2) == M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p2, g2), p1, g1) : M.Carry}

def gather_swaps(st, dp, c, p1, g1, p2, g2):
  carry_eq(M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p1, g1), p2, g2), M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p2, g2), p1, g1), dp,
    eq_trans3(Nat, Laws.value(M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p1, g1), p2, g2), 1n+dp), Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), Laws.value(c, 1n+dp))), Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), Laws.value(c, 1n+dp))), Laws.value(M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p2, g2), p1, g1), 1n+dp),
      gathered_value(st, dp, c, p1, g1, p2, g2),
      N.Nat.add_swap(Nat.mul(p2, Nat.mul(2n, g2)), Nat.mul(p1, Nat.mul(2n, g1)), Laws.value(c, 1n+dp)),
      Equal.sym(Nat, Laws.value(M.gather(st, 1n+dp, M.gather(st, 1n+dp, c, p2, g2), p1, g1), 1n+dp), Nat.add(Nat.mul(p1, Nat.mul(2n, g1)), Nat.add(Nat.mul(p2, Nat.mul(2n, g2)), Laws.value(c, 1n+dp))), gathered_value(st, dp, c, p2, g2, p1, g1))),
    Laws.what_is_left_over_stays_below_the_divisor(st, dp, M.gather(st, 1n+dp, c, p1, g1), p2, g2),
    Laws.what_is_left_over_stays_below_the_divisor(st, dp, M.gather(st, 1n+dp, c, p2, g2), p1, g1))

law add_either:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.add(Nat.add(a, b), c) == Nat.add(Nat.add(a, c), b) : Nat}

def add_either(a, b, c):
  N.Ac.same([a, b, c], N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.At{2n}}, N.Plus{N.Plus{N.At{0n}, N.At{2n}}, N.At{1n}}, {==})

law four:
  for +a: Nat
  for +b: Nat
  for +c: M.Carry
  for +d: M.Carry
  for +a2: Nat
  for +b2: Nat
  for +c2: M.Carry
  for +d2: M.Carry
  for +ea: {a == a2 : Nat}
  for +eb: {b == b2 : Nat}
  for +ec: {c == c2 : M.Carry}
  for +ed: {d == d2 : M.Carry}
  {M.Tally{a, b, c, d} == M.Tally{a2, b2, c2, d2} : M.Tally}

def four(a, b, c, d, a2, b2, c2, d2, ea, eb, ec, ed):
  %ea : {M.Tally{a, b, c, d} == M.Tally{_, b2, c2, d2} : M.Tally}
  %eb : {M.Tally{a, b, c, d} == M.Tally{a, _, c2, d2} : M.Tally}
  %ec : {M.Tally{a, b, c, d} == M.Tally{a, b, _, d2} : M.Tally}
  %ed : {M.Tally{a, b, c, d} == M.Tally{a, b, c, _} : M.Tally}
  {==}

law adds_swap:
  for +st: Nat
  for +dp: Nat
  for +t: M.Tally
  for +u1: Nat
  for +d1: Nat
  for +g1: Nat
  for +u2: Nat
  for +d2: Nat
  for +g2: Nat
  {M.tally_add(st, 1n+dp, M.tally_add(st, 1n+dp, t, u1, d1, g1), u2, d2, g2) == M.tally_add(st, 1n+dp, M.tally_add(st, 1n+dp, t, u2, d2, g2), u1, d1, g1) : M.Tally}

def adds_swap(st, dp, t, u1, d1, g1, u2, d2, g2):
  match t:
    case M.Tally{+tu, +td, +iu, +id}:
      four(Nat.add(Nat.add(tu, u1), u2), Nat.add(Nat.add(td, d1), d2), M.gather(st, 1n+dp, M.gather(st, 1n+dp, iu, u1, g1), u2, g2), M.gather(st, 1n+dp, M.gather(st, 1n+dp, id, d1, g1), d2, g2),
        Nat.add(Nat.add(tu, u2), u1), Nat.add(Nat.add(td, d2), d1), M.gather(st, 1n+dp, M.gather(st, 1n+dp, iu, u2, g2), u1, g1), M.gather(st, 1n+dp, M.gather(st, 1n+dp, id, d2, g2), d1, g1),
        add_either(tu, u1, u2), add_either(td, d1, d2), gather_swaps(st, dp, iu, u1, g1, u2, g2), gather_swaps(st, dp, id, d1, g1, d2, g2))

def Laws.the_order_of_the_lines_makes_no_difference(steps, dp, tbl, redr, nil, first, second, rest, so_far):
  match first:
    case M.Gap{+d1, +p1, +o1}:
      match second:
        case M.Gap{+d2, +p2, +o2}:
          Equal.cong(M.Tally, M.Tally, z => M.tally_of(steps, 1n+dp, tbl, redr, nil, rest, z),
            M.tally_add(steps, 1n+dp, M.tally_add(steps, 1n+dp, so_far, Nat.sub(p1, o1), M.short(nil, p1, o1), M.between(tbl, d1, redr)), Nat.sub(p2, o2), M.short(nil, p2, o2), M.between(tbl, d2, redr)),
            M.tally_add(steps, 1n+dp, M.tally_add(steps, 1n+dp, so_far, Nat.sub(p2, o2), M.short(nil, p2, o2), M.between(tbl, d2, redr)), Nat.sub(p1, o1), M.short(nil, p1, o1), M.between(tbl, d1, redr)),
            adds_swap(steps, dp, so_far, Nat.sub(p1, o1), M.short(nil, p1, o1), M.between(tbl, d1, redr), Nat.sub(p2, o2), M.short(nil, p2, o2), M.between(tbl, d2, redr)))

# No change in any payment, and the netted differentials
# ------------------------------------------------------

law same_above:
  for +lines: +List<Laws.Shift>
  {Laws.above(Laws.unchanged(lines)) == 0n : Nat}

def same_above(lines):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case Laws.Shift{date, +paid, other, more, less}:
          %Equal.sym(Nat, Nat.sub(paid, paid), 0n, N.Nat.sub_same(paid)) : {Nat.add(_, Laws.above(Laws.unchanged(rest))) == 0n : Nat}
          same_above(rest)

law same_below:
  for +nil: Bool
  for +paid: Nat
  {Laws.below_one(nil, paid, paid) == 0n : Nat}

def same_below(nil, paid):
  match nil:
    case True{}:
      {==}
    case False{}:
      N.Nat.sub_same(paid)

law same_belows:
  for +nil: Bool
  for +lines: +List<Laws.Shift>
  {Laws.below(nil, Laws.unchanged(lines)) == 0n : Nat}

def same_belows(nil, lines):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case Laws.Shift{date, +paid, other, more, less}:
          %Equal.sym(Nat, Laws.below_one(nil, paid, paid), 0n, same_below(nil, paid)) : {Nat.add(_, Laws.below(nil, Laws.unchanged(rest))) == 0n : Nat}
          same_belows(nil, rest)

law same_days_above:
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +lines: +List<Laws.Shift>
  {Laws.days_above(tbl, redr, Laws.unchanged(lines)) == 0n : Nat}

def same_days_above(tbl, redr, lines):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case Laws.Shift{+date, +paid, other, more, less}:
          %Equal.sym(Nat, Nat.sub(paid, paid), 0n, N.Nat.sub_same(paid)) : {Nat.add(Nat.mul(_, Nat.mul(2n, M.between(tbl, date, redr))), Laws.days_above(tbl, redr, Laws.unchanged(rest))) == 0n : Nat}
          same_days_above(tbl, redr, rest)

law same_days_below:
  for +nil: Bool
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +lines: +List<Laws.Shift>
  {Laws.days_below(nil, tbl, redr, Laws.unchanged(lines)) == 0n : Nat}

def same_days_below(nil, tbl, redr, lines):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case Laws.Shift{+date, +paid, other, more, less}:
          %Equal.sym(Nat, Laws.below_one(nil, paid, paid), 0n, same_below(nil, paid)) : {Nat.add(Nat.mul(_, Nat.mul(2n, M.between(tbl, date, redr))), Laws.days_below(nil, tbl, redr, Laws.unchanged(rest))) == 0n : Nat}
          same_days_below(nil, tbl, redr, rest)

def Laws.no_change_in_any_payment_is_no_shortfall(steps, kp, tbl, redr, nil, lines):
  +g = Laws.unchanged(lines)
  eq_trans3(Nat, net_gaps(steps, kp, tbl, redr, nil, g), exact_net(kp, Laws.above(g), Laws.below(nil, g), Laws.days_above(tbl, redr, g), Laws.days_below(nil, tbl, redr, g)), exact_net(kp, 0n, 0n, 0n, 0n), 0n,
    Laws.the_shortfall_is_the_exact_figure_rounded_half_up_once(steps, kp, tbl, redr, nil, g),
    exact_of(kp, Laws.above(g), Laws.below(nil, g), Laws.days_above(tbl, redr, g), Laws.days_below(nil, tbl, redr, g), 0n, 0n, 0n, 0n,
      same_above(lines), same_belows(nil, lines), same_days_above(tbl, redr, lines), same_days_below(nil, tbl, redr, lines)),
    small_div(1n+kp, Nat.add(kp, 1n+kp), N.Nat.le_add_left(1n+kp, kp, 1n+kp, N.Nat.le_refl(1n+kp))))

# What one line adds on each side: the larger of the two figures, either way round.
law either_way:
  for +p: Nat
  for +o: Nat
  {Nat.add(Nat.sub(p, o), o) == Nat.add(Nat.sub(o, p), p) : Nat}

def either_way(p, o):
  match p o:
    case 0n 0n:
      {==}
    case 0n 1n+op:
      Equal.cong(Nat, Nat, z => 1n+z, op, Nat.add(op, 0n), Equal.sym(Nat, Nat.add(op, 0n), op, N.Nat.add_zero_r(op)))
    case 1n+pp 0n:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.add(pp, 0n), pp, N.Nat.add_zero_r(pp))
    case 1n+pp 1n+op:
      %Equal.sym(Nat, Nat.add(Nat.sub(pp, op), 1n+op), 1n+Nat.add(Nat.sub(pp, op), op), N.Nat.add_succ_r(Nat.sub(pp, op), op)) : {_ == Nat.add(Nat.sub(op, pp), 1n+pp) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.sub(op, pp), 1n+pp), 1n+Nat.add(Nat.sub(op, pp), pp), N.Nat.add_succ_r(Nat.sub(op, pp), pp)) : {1n+Nat.add(Nat.sub(pp, op), op) == _ : Nat}
      Equal.cong(Nat, Nat, z => 1n+z, Nat.add(Nat.sub(pp, op), op), Nat.add(Nat.sub(op, pp), pp), either_way(pp, op))

law netted_sums:
  for +gaps: +List<M.Gap>
  {Nat.add(Laws.above(gaps), Laws.total_other(gaps)) == Nat.add(Laws.below(False{}, gaps), Laws.total_paid(gaps)) : Nat}

def netted_sums(gaps):
  match gaps:
    case Nil{}:
      {==}
    case gap <> +rest:
      match gap:
        case M.Gap{date, +p, +o}:
          +a = Laws.above(rest)
          +b = Laws.below(False{}, rest)
          +to = Laws.total_other(rest)
          +tp = Laws.total_paid(rest)
          eq_trans3(Nat, Nat.add(Nat.add(Nat.sub(p, o), a), Nat.add(o, to)), Nat.add(Nat.add(Nat.sub(p, o), o), Nat.add(a, to)), Nat.add(Nat.add(Nat.sub(o, p), p), Nat.add(b, tp)), Nat.add(Nat.add(Nat.sub(o, p), b), Nat.add(p, tp)),
            N.Ac.same([Nat.sub(p, o), a, o, to], N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.Plus{N.At{2n}, N.At{3n}}}, N.Plus{N.Plus{N.At{0n}, N.At{2n}}, N.Plus{N.At{1n}, N.At{3n}}}, {==}),
            Equal.trans(Nat, Nat.add(Nat.add(Nat.sub(p, o), o), Nat.add(a, to)), Nat.add(Nat.add(Nat.sub(o, p), p), Nat.add(a, to)), Nat.add(Nat.add(Nat.sub(o, p), p), Nat.add(b, tp)),
              Equal.cong(Nat, Nat, z => Nat.add(z, Nat.add(a, to)), Nat.add(Nat.sub(p, o), o), Nat.add(Nat.sub(o, p), p), either_way(p, o)),
              Equal.cong(Nat, Nat, z => Nat.add(Nat.add(Nat.sub(o, p), p), z), Nat.add(a, to), Nat.add(b, tp), netted_sums(rest))),
            N.Ac.same([Nat.sub(o, p), p, b, tp], N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.Plus{N.At{2n}, N.At{3n}}}, N.Plus{N.Plus{N.At{0n}, N.At{2n}}, N.Plus{N.At{1n}, N.At{3n}}}, {==}))

def Laws.netted_differentials_are_all_paid_less_all_at_the_lower_rate(steps, dv, tbl, redr, gaps):
  +t = M.tally_of(steps, dv, tbl, redr, False{}, gaps, M.nothing())
  %Equal.sym(Nat, Laws.up_of(t), Laws.above(gaps), tally_up(steps, dv, tbl, redr, False{}, gaps, M.nothing())) : {Nat.add(_, Laws.total_other(gaps)) == Nat.add(Laws.down_of(t), Laws.total_paid(gaps)) : Nat}
  %Equal.sym(Nat, Laws.down_of(t), Laws.below(False{}, gaps), tally_down(steps, dv, tbl, redr, False{}, gaps, M.nothing())) : {Nat.add(Laws.above(gaps), Laws.total_other(gaps)) == Nat.add(_, Laws.total_paid(gaps)) : Nat}
  netted_sums(gaps)

# Option 3 line by line
# ---------------------

law built_level:
  for +n: Nat
  for +k: Nat
  for +alone: Bool
  for +first: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  {M.merged(False{}, True{}, alone, M.formula_rows(n, k, first, a, b, e), Nil{}, 0n, 0n) == Laws.level_lines(n, k, first, a, b, e) : +List<M.Line>}

def built_level(n, k, alone, first, a, b, e):
  match n:
    case 0n:
      {==}
    case 1n+rest:
      Equal.cong(+List<M.Line>, +List<M.Line>, z => M.Line{M.add_months(first, k), a, b, e} <> z,
        M.merged(False{}, True{}, alone, M.formula_rows(rest, 1n+k, first, a, b, e), Nil{}, 0n, 0n), Laws.level_lines(rest, 1n+k, first, a, b, e),
        built_level(rest, 1n+k, alone, first, a, b, e))

def Laws.the_formulas_rows_build_level_lines(n, alone, first, a, b, e):
  built_level(n, 0n, alone, first, a, b, e)

# The days of interest on the payments from the k-th on.
def days_of(n: Nat, +k: Nat, +tbl: +List<Nat>, +first: M.Date, +redr: M.Date) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+rest:
      Nat.add(M.between(tbl, M.add_months(first, k), redr), days_of(rest, 1n+k, tbl, first, redr))

law days_join:
  for +n: Nat
  for +k: Nat
  for +tbl: +List<Nat>
  for +first: M.Date
  for +redr: M.Date
  {Nat.add(M.over_payments(k, tbl, first, redr), days_of(n, k, tbl, first, redr)) == M.over_payments(Nat.add(k, n), tbl, first, redr) : Nat}

def days_join(n, k, tbl, first, redr):
  match n:
    case 0n:
      %Equal.sym(Nat, Nat.add(k, 0n), k, N.Nat.add_zero_r(k)) : {Nat.add(M.over_payments(k, tbl, first, redr), 0n) == M.over_payments(_, tbl, first, redr) : Nat}
      N.Nat.add_zero_r(M.over_payments(k, tbl, first, redr))
    case 1n+rest:
      +here = M.between(tbl, M.add_months(first, k), redr)
      +sofar = M.over_payments(k, tbl, first, redr)
      +later = days_of(rest, 1n+k, tbl, first, redr)
      %Equal.sym(Nat, Nat.add(k, 1n+rest), 1n+Nat.add(k, rest), N.Nat.add_succ_r(k, rest)) : {Nat.add(sofar, Nat.add(here, later)) == M.over_payments(_, tbl, first, redr) : Nat}
      Equal.trans(Nat, Nat.add(sofar, Nat.add(here, later)), Nat.add(Nat.add(here, sofar), later), M.over_payments(1n+Nat.add(k, rest), tbl, first, redr),
        N.Ac.same([sofar, here, later], N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.At{2n}}}, N.Plus{N.Plus{N.At{1n}, N.At{0n}}, N.At{2n}}, {==}),
        days_join(rest, 1n+k, tbl, first, redr))

law twice_split:
  for +p: Nat
  for +g: Nat
  for +h: Nat
  {Nat.add(Nat.mul(p, Nat.mul(2n, g)), Nat.mul(p, Nat.mul(2n, h))) == Nat.mul(p, Nat.mul(2n, Nat.add(g, h))) : Nat}

def twice_split(p, g, h):
  %Equal.sym(Nat, Nat.mul(2n, Nat.add(g, h)), Nat.add(Nat.mul(2n, g), Nat.mul(2n, h)), N.Nat.mul_add_l(2n, g, h)) : {Nat.add(Nat.mul(p, Nat.mul(2n, g)), Nat.mul(p, Nat.mul(2n, h))) == Nat.mul(p, _) : Nat}
  Equal.sym(Nat, Nat.mul(p, Nat.add(Nat.mul(2n, g), Nat.mul(2n, h))), Nat.add(Nat.mul(p, Nat.mul(2n, g)), Nat.mul(p, Nat.mul(2n, h))), N.Nat.mul_add_l(p, Nat.mul(2n, g), Nat.mul(2n, h)))

law no_days:
  for +p: Nat
  {0n == Nat.mul(p, Nat.mul(2n, 0n)) : Nat}

def no_days(p):
  Equal.sym(Nat, Nat.mul(p, 0n), 0n, N.Nat.mul_zero_r(p))

# What the sums come to over level lines set against x.
def level_gaps(n: Nat, +k: Nat, +first: M.Date, +a: Nat, +x: Nat) -> +List<M.Gap>:
  match n:
    case 0n:
      Nil{}
    case 1n+rest:
      M.Gap{M.add_months(first, k), a, x} <> level_gaps(rest, 1n+k, first, a, x)

law level_above:
  for +n: Nat
  for +k: Nat
  for +first: M.Date
  for +a: Nat
  for +x: Nat
  {Laws.above(level_gaps(n, k, first, a, x)) == Nat.mul(n, Nat.sub(a, x)) : Nat}

def level_above(n, k, first, a, x):
  match n:
    case 0n:
      {==}
    case 1n+rest:
      Equal.cong(Nat, Nat, z => Nat.add(Nat.sub(a, x), z), Laws.above(level_gaps(rest, 1n+k, first, a, x)), Nat.mul(rest, Nat.sub(a, x)), level_above(rest, 1n+k, first, a, x))

law level_below:
  for +nil: Bool
  for +n: Nat
  for +k: Nat
  for +first: M.Date
  for +a: Nat
  for +x: Nat
  {Laws.below(nil, level_gaps(n, k, first, a, x)) == Nat.mul(n, Laws.below_one(nil, a, x)) : Nat}

def level_below(nil, n, k, first, a, x):
  match n:
    case 0n:
      {==}
    case 1n+rest:
      Equal.cong(Nat, Nat, z => Nat.add(Laws.below_one(nil, a, x), z), Laws.below(nil, level_gaps(rest, 1n+k, first, a, x)), Nat.mul(rest, Laws.below_one(nil, a, x)), level_below(nil, rest, 1n+k, first, a, x))

law level_days_above:
  for +n: Nat
  for +k: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +first: M.Date
  for +a: Nat
  for +x: Nat
  {Laws.days_above(tbl, redr, level_gaps(n, k, first, a, x)) == Nat.mul(Nat.sub(a, x), Nat.mul(2n, days_of(n, k, tbl, first, redr))) : Nat}

def level_days_above(n, k, tbl, redr, first, a, x):
  match n:
    case 0n:
      no_days(Nat.sub(a, x))
    case 1n+rest:
      +here = M.between(tbl, M.add_months(first, k), redr)
      Equal.trans(Nat, Nat.add(Nat.mul(Nat.sub(a, x), Nat.mul(2n, here)), Laws.days_above(tbl, redr, level_gaps(rest, 1n+k, first, a, x))), Nat.add(Nat.mul(Nat.sub(a, x), Nat.mul(2n, here)), Nat.mul(Nat.sub(a, x), Nat.mul(2n, days_of(rest, 1n+k, tbl, first, redr)))), Nat.mul(Nat.sub(a, x), Nat.mul(2n, Nat.add(here, days_of(rest, 1n+k, tbl, first, redr)))),
        Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(Nat.sub(a, x), Nat.mul(2n, here)), z), Laws.days_above(tbl, redr, level_gaps(rest, 1n+k, first, a, x)), Nat.mul(Nat.sub(a, x), Nat.mul(2n, days_of(rest, 1n+k, tbl, first, redr))), level_days_above(rest, 1n+k, tbl, redr, first, a, x)),
        twice_split(Nat.sub(a, x), here, days_of(rest, 1n+k, tbl, first, redr)))

law level_days_below:
  for +nil: Bool
  for +n: Nat
  for +k: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +first: M.Date
  for +a: Nat
  for +x: Nat
  {Laws.days_below(nil, tbl, redr, level_gaps(n, k, first, a, x)) == Nat.mul(Laws.below_one(nil, a, x), Nat.mul(2n, days_of(n, k, tbl, first, redr))) : Nat}

def level_days_below(nil, n, k, tbl, redr, first, a, x):
  match n:
    case 0n:
      no_days(Laws.below_one(nil, a, x))
    case 1n+rest:
      +here = M.between(tbl, M.add_months(first, k), redr)
      +u = Laws.below_one(nil, a, x)
      Equal.trans(Nat, Nat.add(Nat.mul(u, Nat.mul(2n, here)), Laws.days_below(nil, tbl, redr, level_gaps(rest, 1n+k, first, a, x))), Nat.add(Nat.mul(u, Nat.mul(2n, here)), Nat.mul(u, Nat.mul(2n, days_of(rest, 1n+k, tbl, first, redr)))), Nat.mul(u, Nat.mul(2n, Nat.add(here, days_of(rest, 1n+k, tbl, first, redr)))),
        Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(u, Nat.mul(2n, here)), z), Laws.days_below(nil, tbl, redr, level_gaps(rest, 1n+k, first, a, x)), Nat.mul(u, Nat.mul(2n, days_of(rest, 1n+k, tbl, first, redr))), level_days_below(nil, rest, 1n+k, tbl, redr, first, a, x)),
        twice_split(u, here, days_of(rest, 1n+k, tbl, first, redr)))

# Nothing below: the differentials come out whole and only their interest is rounded.
law exact_level_over:
  for +steps: Nat
  for +kp: Nat
  for +n: Nat
  for +u: Nat
  for +g: Nat
  {exact_net(kp, Nat.mul(n, u), Nat.mul(n, 0n), Nat.mul(u, Nat.mul(2n, g)), Nat.mul(0n, Nat.mul(2n, g))) == Nat.add(Nat.mul(n, u), M.interest_div(steps, 1n+kp, u, g)) : Nat}

def exact_level_over(steps, kp, n, u, g):
  +dp = Nat.add(kp, 1n+kp)
  +top = Nat.mul(Nat.mul(n, u), 1n+dp)
  +x = Nat.mul(u, Nat.mul(2n, g))
  %Equal.sym(Nat, Nat.mul(n, 0n), 0n, N.Nat.mul_zero_r(n)) : {Nat.div(Nat.sub(Nat.add(Nat.add(top, x), 1n+kp), Nat.add(Nat.mul(_, 1n+dp), 0n)), 1n+dp) == Nat.add(Nat.mul(n, u), M.interest_div(steps, 1n+kp, u, g)) : Nat}
  %Equal.sym(Nat, Nat.sub(Nat.add(Nat.add(top, x), 1n+kp), 0n), Nat.add(Nat.add(top, x), 1n+kp), N.Nat.sub_zero(Nat.add(Nat.add(top, x), 1n+kp))) : {Nat.div(_, 1n+dp) == Nat.add(Nat.mul(n, u), M.interest_div(steps, 1n+kp, u, g)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(top, x), 1n+kp), Nat.add(top, Nat.add(x, 1n+kp)), N.Nat.add_assoc(top, x, 1n+kp)) : {Nat.div(_, 1n+dp) == Nat.add(Nat.mul(n, u), M.interest_div(steps, 1n+kp, u, g)) : Nat}
  %Equal.sym(Nat, Nat.div(Nat.add(top, Nat.add(x, 1n+kp)), 1n+dp), Nat.add(Nat.mul(n, u), Nat.div(Nat.add(x, 1n+kp), 1n+dp)), shift_div(Nat.mul(n, u), Nat.add(x, 1n+kp), dp)) : {_ == Nat.add(Nat.mul(n, u), M.interest_div(steps, 1n+kp, u, g)) : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(n, u), z), Nat.div(Nat.add(x, 1n+kp), 1n+dp), M.interest_div(steps, 1n+kp, u, g),
    Equal.sym(Nat, M.interest_div(steps, 1n+kp, u, g), Nat.div(Nat.add(x, 1n+kp), 1n+dp), Laws.interest_is_the_rounded_half_up_quotient(u, g, steps, kp)))

# Nothing above: whatever is below, there is no shortfall.
law exact_level_under:
  for +steps: Nat
  for +kp: Nat
  for +n: Nat
  for +w: Nat
  for +g: Nat
  {exact_net(kp, Nat.mul(n, 0n), Nat.mul(n, w), Nat.mul(0n, Nat.mul(2n, g)), Nat.mul(w, Nat.mul(2n, g))) == Nat.add(Nat.mul(n, 0n), M.interest_div(steps, 1n+kp, 0n, g)) : Nat}

def exact_level_under(steps, kp, n, w, g):
  +dp = Nat.add(kp, 1n+kp)
  +low = Nat.add(Nat.mul(Nat.mul(n, w), 1n+dp), Nat.mul(w, Nat.mul(2n, g)))
  +hk = N.Nat.le_add_left(1n+kp, kp, 1n+kp, N.Nat.le_refl(1n+kp))
  %Equal.sym(Nat, Nat.mul(n, 0n), 0n, N.Nat.mul_zero_r(n)) : {Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(_, 1n+dp), 0n), 1n+kp), low), 1n+dp) == Nat.add(_, M.interest_div(steps, 1n+kp, 0n, g)) : Nat}
  %Equal.sym(Nat, M.interest_div(steps, 1n+kp, 0n, g), Nat.div(1n+kp, 1n+dp), Laws.interest_is_the_rounded_half_up_quotient(0n, g, steps, kp)) : {Nat.div(Nat.sub(1n+kp, low), 1n+dp) == _ : Nat}
  %Equal.sym(Nat, Nat.div(1n+kp, 1n+dp), 0n, small_div(1n+kp, dp, hk)) : {Nat.div(Nat.sub(1n+kp, low), 1n+dp) == _ : Nat}
  small_div(Nat.sub(1n+kp, low), dp, N.Nat.le_trans(Nat.sub(1n+kp, low), 1n+kp, dp, N.Nat.sub_le(1n+kp, low), hk))

law short_none:
  for +nil: Bool
  for +a: Nat
  for +x: Nat
  for +h: {Nat.is_le(x, a) == True{} : Bool}
  {Laws.below_one(nil, a, x) == 0n : Nat}

def short_none(nil, a, x, h):
  match nil:
    case True{}:
      {==}
    case False{}:
      sub_none(x, a, h)

law exact_level:
  for +b: Bool
  for +steps: Nat
  for +kp: Nat
  for +n: Nat
  for +nil: Bool
  for +a: Nat
  for +x: Nat
  for +g: Nat
  for +hb: {Nat.is_le(x, a) == b : Bool}
  {exact_net(kp, Nat.mul(n, Nat.sub(a, x)), Nat.mul(n, Laws.below_one(nil, a, x)), Nat.mul(Nat.sub(a, x), Nat.mul(2n, g)), Nat.mul(Laws.below_one(nil, a, x), Nat.mul(2n, g))) == Nat.add(Nat.mul(n, Nat.sub(a, x)), M.interest_div(steps, 1n+kp, Nat.sub(a, x), g)) : Nat}

def exact_level(b, steps, kp, n, nil, a, x, g, hb):
  match b:
    case True{}:
      %Equal.sym(Nat, Laws.below_one(nil, a, x), 0n, short_none(nil, a, x, hb)) : {exact_net(kp, Nat.mul(n, Nat.sub(a, x)), Nat.mul(n, _), Nat.mul(Nat.sub(a, x), Nat.mul(2n, g)), Nat.mul(_, Nat.mul(2n, g))) == Nat.add(Nat.mul(n, Nat.sub(a, x)), M.interest_div(steps, 1n+kp, Nat.sub(a, x), g)) : Nat}
      exact_level_over(steps, kp, n, Nat.sub(a, x), g)
    case False{}:
      +ha = sub_none(a, x, N.Nat.lt_to_le(a, x, N.Nat.not_le_gives_lt(a, x, hb)))
      %Equal.sym(Nat, Nat.sub(a, x), 0n, ha) : {exact_net(kp, Nat.mul(n, _), Nat.mul(n, Laws.below_one(nil, a, x)), Nat.mul(_, Nat.mul(2n, g)), Nat.mul(Laws.below_one(nil, a, x), Nat.mul(2n, g))) == Nat.add(Nat.mul(n, _), M.interest_div(steps, 1n+kp, _, g)) : Nat}
      exact_level_under(steps, kp, n, Laws.below_one(nil, a, x), g)

law level_net:
  for +steps: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +n: Nat
  for +first: M.Date
  for +a: Nat
  for +x: Nat
  {net_gaps(steps, kp, tbl, redr, nil, level_gaps(n, 0n, first, a, x)) == Nat.add(Nat.mul(n, Nat.sub(a, x)), M.interest_div(steps, 1n+kp, Nat.sub(a, x), M.over_payments(n, tbl, first, redr))) : Nat}

def level_net(steps, kp, tbl, redr, nil, n, first, a, x):
  +gaps = level_gaps(n, 0n, first, a, x)
  +g = M.over_payments(n, tbl, first, redr)
  +hg = days_join(n, 0n, tbl, first, redr)
  eq_trans3(Nat, net_gaps(steps, kp, tbl, redr, nil, gaps), exact_net(kp, Laws.above(gaps), Laws.below(nil, gaps), Laws.days_above(tbl, redr, gaps), Laws.days_below(nil, tbl, redr, gaps)), exact_net(kp, Nat.mul(n, Nat.sub(a, x)), Nat.mul(n, Laws.below_one(nil, a, x)), Nat.mul(Nat.sub(a, x), Nat.mul(2n, g)), Nat.mul(Laws.below_one(nil, a, x), Nat.mul(2n, g))), Nat.add(Nat.mul(n, Nat.sub(a, x)), M.interest_div(steps, 1n+kp, Nat.sub(a, x), g)),
    Laws.the_shortfall_is_the_exact_figure_rounded_half_up_once(steps, kp, tbl, redr, nil, gaps),
    exact_of(kp, Laws.above(gaps), Laws.below(nil, gaps), Laws.days_above(tbl, redr, gaps), Laws.days_below(nil, tbl, redr, gaps), Nat.mul(n, Nat.sub(a, x)), Nat.mul(n, Laws.below_one(nil, a, x)), Nat.mul(Nat.sub(a, x), Nat.mul(2n, g)), Nat.mul(Laws.below_one(nil, a, x), Nat.mul(2n, g)),
      level_above(n, 0n, first, a, x),
      level_below(nil, n, 0n, first, a, x),
      Equal.trans(Nat, Laws.days_above(tbl, redr, gaps), Nat.mul(Nat.sub(a, x), Nat.mul(2n, days_of(n, 0n, tbl, first, redr))), Nat.mul(Nat.sub(a, x), Nat.mul(2n, g)),
        level_days_above(n, 0n, tbl, redr, first, a, x),
        Equal.cong(Nat, Nat, z => Nat.mul(Nat.sub(a, x), Nat.mul(2n, z)), days_of(n, 0n, tbl, first, redr), g, hg)),
      Equal.trans(Nat, Laws.days_below(nil, tbl, redr, gaps), Nat.mul(Laws.below_one(nil, a, x), Nat.mul(2n, days_of(n, 0n, tbl, first, redr))), Nat.mul(Laws.below_one(nil, a, x), Nat.mul(2n, g)),
        level_days_below(nil, n, 0n, tbl, redr, first, a, x),
        Equal.cong(Nat, Nat, z => Nat.mul(Laws.below_one(nil, a, x), Nat.mul(2n, z)), days_of(n, 0n, tbl, first, redr), g, hg))),
    exact_level(Nat.is_le(x, a), steps, kp, n, nil, a, x, g, {==}))

law adjusted_gaps:
  for +n: Nat
  for +k: Nat
  for +first: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  {M.against_adjusted(Laws.level_lines(n, k, first, a, b, e)) == level_gaps(n, k, first, a, b) : +List<M.Gap>}

def adjusted_gaps(n, k, first, a, b, e):
  match n:
    case 0n:
      {==}
    case 1n+rest:
      Equal.cong(+List<M.Gap>, +List<M.Gap>, z => M.Gap{M.add_months(first, k), a, b} <> z, M.against_adjusted(Laws.level_lines(rest, 1n+k, first, a, b, e)), level_gaps(rest, 1n+k, first, a, b), adjusted_gaps(rest, 1n+k, first, a, b, e))

law low_gaps:
  for +n: Nat
  for +k: Nat
  for +first: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  {M.against_low(Laws.level_lines(n, k, first, a, b, e)) == level_gaps(n, k, first, a, e) : +List<M.Gap>}

def low_gaps(n, k, first, a, b, e):
  match n:
    case 0n:
      {==}
    case 1n+rest:
      Equal.cong(+List<M.Gap>, +List<M.Gap>, z => M.Gap{M.add_months(first, k), a, e} <> z, M.against_low(Laws.level_lines(rest, 1n+k, first, a, b, e)), level_gaps(rest, 1n+k, first, a, e), low_gaps(rest, 1n+k, first, a, b, e))

def Laws.level_lines_give_the_formulas_shortfall(steps, kp, d, bb, bits, tbl, redr, nil, n, first, a, b, e):
  %Equal.sym(+List<M.Gap>, M.against_adjusted(Laws.level_lines(n, 0n, first, a, b, e)), level_gaps(n, 0n, first, a, b), adjusted_gaps(n, 0n, first, a, b, e)) : {net_gaps(steps, kp, tbl, redr, nil, _) == M.shortfall(M.Cfg{steps, kp, d, bb, bits}, n, Nat.sub(a, b), M.over_payments(n, tbl, first, redr)) : Nat}
  level_net(steps, kp, tbl, redr, nil, n, first, a, b)

def Laws.level_lines_give_the_formulas_second_cap(steps, kp, d, bb, bits, tbl, redr, nil, n, first, a, b, e):
  %Equal.sym(+List<M.Gap>, M.against_low(Laws.level_lines(n, 0n, first, a, b, e)), level_gaps(n, 0n, first, a, e), low_gaps(n, 0n, first, a, b, e)) : {net_gaps(steps, kp, tbl, redr, nil, _) == M.shortfall(M.Cfg{steps, kp, d, bb, bits}, n, Nat.sub(a, e), M.over_payments(n, tbl, first, redr)) : Nat}
  level_net(steps, kp, tbl, redr, nil, n, first, a, e)

# With no schedule, the whole answer is the formula's
# ---------------------------------------------------

def got_hy(g: M.Got) -> M.Hy:
  match g:
    case M.Got{bad, hy, work}:
      hy

law finished_ans:
  for +got: M.Got
  for +wanted: Bool
  for +ans: M.Ans
  for +option: Nat
  for +comm: Nat
  for +au: Bool
  for +su: Bool
  {Laws.ans_of(M.finished(got, wanted, False{}, ans, option, comm, au, su)) == M.apply_if(wanted, ans, got_hy(got)) : M.Ans}

def finished_ans(got, wanted, ans, option, comm, au, su):
  match got:
    case M.Got{bad, hy, work}:
      {==}

law figures_same:
  for +a: Nat
  for +b: Nat
  for +d1: Nat
  for +e1: Nat
  for +d2: Nat
  for +e2: Nat
  for +c: Nat
  for +cap3: M.Opt
  for +hd: {d1 == d2 : Nat}
  for +he: {e1 == e2 : Nat}
  {M.figures_from(a, b, d1, e1, c, cap3) == M.figures_from(a, b, d2, e2, c, cap3) : M.Hy}

def figures_same(a, b, d1, e1, d2, e2, c, cap3, hd, he):
  %hd : {M.figures_from(a, b, d1, e1, c, cap3) == M.figures_from(a, b, _, e2, c, cap3) : M.Hy}
  %he : {M.figures_from(a, b, d1, e1, c, cap3) == M.figures_from(a, b, d1, _, c, cap3) : M.Hy}
  {==}

# The working of a level schedule gives back the formula's figures.
law level_d:
  for +steps: Nat
  for +kp: Nat
  for +dd: Nat
  for +bb: Nat
  for +bits: Nat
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
  for +given: Bool
  for +twelfth: Bool
  for +part_alone: Bool
  for +floor_nil: Bool
  for +so_far: Bool
  for +fee: Nat
  for +show: Bool
  for +m: Nat
  {M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_adjusted(M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n)), M.nothing())) == M.shortfall(M.Cfg{steps, kp, dd, bb, bits}, n, Nat.sub(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n)), M.over_payments(n, M.table(eight), first, redr)) : Nat}

def level_d(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, m):
  Equal.trans(Nat, M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_adjusted(M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n)), M.nothing())), M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_adjusted(Laws.level_lines(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n))), M.nothing())), M.shortfall(M.Cfg{steps, kp, dd, bb, bits}, n, Nat.sub(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n)), M.over_payments(n, M.table(eight), first, redr)),
    Equal.cong(+List<M.Line>, Nat, z => M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_adjusted(z), M.nothing())), M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n), Laws.level_lines(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Laws.the_formulas_rows_build_level_lines(n, part_alone, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n))),
    Laws.level_lines_give_the_formulas_shortfall(steps, kp, dd, bb, bits, M.table(eight), redr, floor_nil, n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)))

law level_c:
  for +steps: Nat
  for +kp: Nat
  for +dd: Nat
  for +bb: Nat
  for +bits: Nat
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
  for +given: Bool
  for +twelfth: Bool
  for +part_alone: Bool
  for +floor_nil: Bool
  for +so_far: Bool
  for +fee: Nat
  for +show: Bool
  for +m: Nat
  {M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_low(M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n)), M.nothing())) == M.shortfall(M.Cfg{steps, kp, dd, bb, bits}, n, Nat.sub(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), M.over_payments(n, M.table(eight), first, redr)) : Nat}

def level_c(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, m):
  Equal.trans(Nat, M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_low(M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n)), M.nothing())), M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_low(Laws.level_lines(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n))), M.nothing())), M.shortfall(M.Cfg{steps, kp, dd, bb, bits}, n, Nat.sub(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), M.over_payments(n, M.table(eight), first, redr)),
    Equal.cong(+List<M.Line>, Nat, z => M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_low(z), M.nothing())), M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n), Laws.level_lines(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Laws.the_formulas_rows_build_level_lines(n, part_alone, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n))),
    Laws.level_lines_give_the_formulas_second_cap(steps, kp, dd, bb, bits, M.table(eight), redr, floor_nil, n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)))

law worked_level:
  for +steps: Nat
  for +kp: Nat
  for +dd: Nat
  for +bb: Nat
  for +bits: Nat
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
  for +given: Bool
  for +twelfth: Bool
  for +part_alone: Bool
  for +floor_nil: Bool
  for +so_far: Bool
  for +fee: Nat
  for +show: Bool
  for +m: Nat
  {got_hy(M.work_out(M.Cfg{steps, kp, dd, bb, bits}, M.Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, by_year, eight}, 3n, Nil{}, Nil{}, M.Setting{given, twelfth, part_alone, floor_nil, so_far, fee}, show, M.figures(M.Cfg{steps, kp, dd, bb, bits}, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n), n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))), M.Has{M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr))})) == M.figures(M.Cfg{steps, kp, dd, bb, bits}, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n), n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))) : M.Hy}

def worked_level(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, m):
  match paid:
    case M.Nope{}:
      figures_same(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_adjusted(M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n)), M.nothing())), M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_low(M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n)), M.nothing())), M.shortfall(M.Cfg{steps, kp, dd, bb, bits}, n, Nat.sub(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n)), M.over_payments(n, M.table(eight), first, redr)), M.shortfall(M.Cfg{steps, kp, dd, bb, bits}, n, Nat.sub(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), M.over_payments(n, M.table(eight), first, redr)), M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, M.Nope{}, credit, M.between(M.table(eight), agree, redr)), level_d(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, M.Nope{}, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, m), level_c(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, M.Nope{}, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, m))
    case M.Has{+t}:
      figures_same(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_adjusted(M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n)), M.nothing())), M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.table(eight), redr, floor_nil, M.against_low(M.merged(False{}, True{}, part_alone, M.formula_rows(n, 0n, first, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), Nil{}, 0n, 0n)), M.nothing())), M.shortfall(M.Cfg{steps, kp, dd, bb, bits}, n, Nat.sub(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n)), M.over_payments(n, M.table(eight), first, redr)), M.shortfall(M.Cfg{steps, kp, dd, bb, bits}, n, Nat.sub(M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n)), M.over_payments(n, M.table(eight), first, redr)), M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, M.Has{t}, credit, M.between(M.table(eight), agree, redr)), level_d(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, M.Has{t}, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, m), level_c(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, M.Has{t}, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, m))

law fix_hy:
  for +steps: Nat
  for +kp: Nat
  for +dd: Nat
  for +bb: Nat
  for +bits: Nat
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
  for +given: Bool
  for +twelfth: Bool
  for +part_alone: Bool
  for +floor_nil: Bool
  for +so_far: Bool
  for +fee: Nat
  for +show: Bool
  for +info: M.Info
  for +minimal: Bool
  for +mo: M.Opt
  {M.apply_if(Bool.and(M.is_fig(M.hybrid(M.Cfg{steps, kp, dd, bb, bits}, minimal, mo, M.scheme(agree), M.year_of(agree), dca, apr, credit, n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr)))), True{}), M.Ans{M.scheme(agree), True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr))}, M.hybrid(M.Cfg{steps, kp, dd, bb, bits}, minimal, mo, M.scheme(agree), M.year_of(agree), dca, apr, credit, n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))), M.hy_result(M.hybrid(M.Cfg{steps, kp, dd, bb, bits}, minimal, mo, M.scheme(agree), M.year_of(agree), dca, apr, credit, n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))))}, got_hy(M.got_if(Bool.and(M.is_fig(M.hybrid(M.Cfg{steps, kp, dd, bb, bits}, minimal, mo, M.scheme(agree), M.year_of(agree), dca, apr, credit, n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr)))), True{}), M.Cfg{steps, kp, dd, bb, bits}, M.Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, by_year, eight}, 3n, Nil{}, Nil{}, M.Setting{given, twelfth, part_alone, floor_nil, so_far, fee}, show, M.hybrid(M.Cfg{steps, kp, dd, bb, bits}, minimal, mo, M.scheme(agree), M.year_of(agree), dca, apr, credit, n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))), M.Has{M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr))}))) == M.Ans{M.scheme(agree), True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr))}, M.hybrid(M.Cfg{steps, kp, dd, bb, bits}, minimal, mo, M.scheme(agree), M.year_of(agree), dca, apr, credit, n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))), M.hy_result(M.hybrid(M.Cfg{steps, kp, dd, bb, bits}, minimal, mo, M.scheme(agree), M.year_of(agree), dca, apr, credit, n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))))} : M.Ans}

def fix_hy(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, info, minimal, mo):
  match minimal:
    case True{}:
      {==}
    case False{}:
      match mo:
        case M.Nope{}:
          {==}
        case M.Has{+m}:
          Equal.cong(M.Hy, M.Ans, z => M.Ans{M.scheme(agree), True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr))}, z, M.hy_result(z)}, got_hy(M.work_out(M.Cfg{steps, kp, dd, bb, bits}, M.Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, by_year, eight}, 3n, Nil{}, Nil{}, M.Setting{given, twelfth, part_alone, floor_nil, so_far, fee}, show, M.figures(M.Cfg{steps, kp, dd, bb, bits}, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n), n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))), M.Has{M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr))})), M.figures(M.Cfg{steps, kp, dd, bb, bits}, M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(apr, 1000n), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, M.adjusted(dca, apr, m), n), M.payment(M.Cfg{steps, kp, dd, bb, bits}, credit, Nat.mul(M.p5(M.scheme(agree), M.year_of(agree)), 1000n), n), n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))), worked_level(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, m))

# Down the decision tree: where the answer carries no figures nothing is worked, and where it
# does they come back unchanged (hy_kept).
law tree_f:
  for +crr: Bool
  for +scope: M.Scheme
  for +info: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +st: M.Setting
  for +show: Bool
  for +hy_kept: {M.apply_if(Bool.and(M.is_fig(hy), True{}), M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)}, got_hy(M.got_if(Bool.and(M.is_fig(hy), True{}), cf, facts, rd, 3n, Nil{}, Nil{}, st, show, hy, M.Has{c}))) == M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)} : M.Ans}
  {Laws.ans_of(M.over_schedule(M.after_f(crr, scope, info, c, hy), cf, facts, rd, 3n, False{}, Nil{}, Nil{}, st, show)) == M.after_f(crr, scope, info, c, hy) : M.Ans}

def tree_f(crr, scope, info, c, hy, cf, facts, rd, st, show, hy_kept):
  match crr:
    case True{}:
      {==}
    case False{}:
      Equal.trans(M.Ans, Laws.ans_of(M.over_schedule(M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)}, cf, facts, rd, 3n, False{}, Nil{}, Nil{}, st, show)), M.apply_if(Bool.and(M.is_fig(hy), True{}), M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)}, got_hy(M.got_if(Bool.and(M.is_fig(hy), True{}), cf, facts, rd, 3n, Nil{}, Nil{}, st, show, hy, M.Has{c}))), M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)},
        finished_ans(M.got_if(Bool.and(M.is_fig(hy), True{}), cf, facts, rd, 3n, Nil{}, Nil{}, st, show, hy, M.Has{c}), Bool.and(M.is_fig(hy), True{}), M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)}, 3n, M.comm_of(facts), False{}, False{}),
        hy_kept)

law tree_e:
  for +loss: Bool
  for +redq: Bool
  for +crr: Bool
  for +scope: M.Scheme
  for +info: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +st: M.Setting
  for +show: Bool
  for +hy_kept: {M.apply_if(Bool.and(M.is_fig(hy), True{}), M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)}, got_hy(M.got_if(Bool.and(M.is_fig(hy), True{}), cf, facts, rd, 3n, Nil{}, Nil{}, st, show, hy, M.Has{c}))) == M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)} : M.Ans}
  {Laws.ans_of(M.over_schedule(M.after_e(loss, scope, redq, info, crr, c, hy), cf, facts, rd, 3n, False{}, Nil{}, Nil{}, st, show)) == M.after_e(loss, scope, redq, info, crr, c, hy) : M.Ans}

def tree_e(loss, redq, crr, scope, info, c, hy, cf, facts, rd, st, show, hy_kept):
  match loss:
    case False{}:
      {==}
    case True{}:
      match redq:
        case True{}:
          {==}
        case False{}:
          tree_f(crr, scope, info, c, hy, cf, facts, rd, st, show, hy_kept)

law tree_c:
  for +liabq: Bool
  for +redq: Bool
  for +crr: Bool
  for +scope: M.Scheme
  for +info: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +st: M.Setting
  for +show: Bool
  for +hy_kept: {M.apply_if(Bool.and(M.is_fig(hy), True{}), M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)}, got_hy(M.got_if(Bool.and(M.is_fig(hy), True{}), cf, facts, rd, 3n, Nil{}, Nil{}, st, show, hy, M.Has{c}))) == M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)} : M.Ans}
  {Laws.ans_of(M.over_schedule(M.after_c(scope, liabq, redq, info, crr, c, hy), cf, facts, rd, 3n, False{}, Nil{}, Nil{}, st, show)) == M.after_c(scope, liabq, redq, info, crr, c, hy) : M.Ans}

def tree_c(liabq, redq, crr, scope, info, c, hy, cf, facts, rd, st, show, hy_kept):
  match liabq:
    case True{}:
      {==}
    case False{}:
      match info:
        case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
          tree_e(loss, redq, crr, scope, M.Info{high, very, rel, und, unfair, loss}, c, hy, cf, facts, rd, st, show, hy_kept)

law tree_b:
  for +nc: M.Nc
  for +liabq: Bool
  for +redq: Bool
  for +crr: Bool
  for +scope: M.Scheme
  for +info: M.Info
  for +c: Nat
  for +hy: M.Hy
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +st: M.Setting
  for +show: Bool
  for +hy_kept: {M.apply_if(Bool.and(M.is_fig(hy), True{}), M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)}, got_hy(M.got_if(Bool.and(M.is_fig(hy), True{}), cf, facts, rd, 3n, Nil{}, Nil{}, st, show, hy, M.Has{c}))) == M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)} : M.Ans}
  {Laws.ans_of(M.over_schedule(M.after_b(scope, nc, liabq, redq, info, crr, c, hy), cf, facts, rd, 3n, False{}, Nil{}, Nil{}, st, show)) == M.after_b(scope, nc, liabq, redq, info, crr, c, hy) : M.Ans}

def tree_b(nc, liabq, redq, crr, scope, info, c, hy, cf, facts, rd, st, show, hy_kept):
  match nc:
    case M.NcOutside{}:
      {==}
    case M.NcNoCommission{}:
      {==}
    case M.NcAboveLimit{}:
      {==}
    case M.NcNotRegulated{}:
      {==}
    case M.NcNone{}:
      tree_c(liabq, redq, crr, scope, info, c, hy, cf, facts, rd, st, show, hy_kept)

law tree:
  for +scope: M.Scheme
  for +nc: M.Nc
  for +s1q: Bool
  for +liabq: Bool
  for +redq: Bool
  for +info: M.Info
  for +crr: Bool
  for +c: Nat
  for +hy: M.Hy
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +st: M.Setting
  for +show: Bool
  for +hy_kept: {M.apply_if(Bool.and(M.is_fig(hy), True{}), M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)}, got_hy(M.got_if(Bool.and(M.is_fig(hy), True{}), cf, facts, rd, 3n, Nil{}, Nil{}, st, show, hy, M.Has{c}))) == M.Ans{scope, True{}, M.NcNone{}, info, M.Hybrid{}, M.Has{c}, hy, M.hy_result(hy)} : M.Ans}
  {Laws.ans_of(M.over_schedule(M.core(scope, nc, s1q, liabq, redq, info, crr, c, hy), cf, facts, rd, 3n, False{}, Nil{}, Nil{}, st, show)) == M.core(scope, nc, s1q, liabq, redq, info, crr, c, hy) : M.Ans}

def tree(scope, nc, s1q, liabq, redq, info, crr, c, hy, cf, facts, rd, st, show, hy_kept):
  match scope:
    case M.Outside{}:
      {==}
    case M.Conred6{}:
      match s1q:
        case True{}:
          {==}
        case False{}:
          tree_b(nc, liabq, redq, crr, M.Conred6{}, info, c, hy, cf, facts, rd, st, show, hy_kept)
    case M.Conred5{}:
      tree_b(nc, liabq, redq, crr, M.Conred5{}, info, c, hy, cf, facts, rd, st, show, hy_kept)

law at_info:
  for +steps: Nat
  for +kp: Nat
  for +dd: Nat
  for +bb: Nat
  for +bits: Nat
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
  for +given: Bool
  for +twelfth: Bool
  for +part_alone: Bool
  for +floor_nil: Bool
  for +so_far: Bool
  for +fee: Nat
  for +show: Bool
  for +nc: M.Nc
  for +info: M.Info
  {Laws.ans_of(M.over_schedule(M.assess_info(M.Cfg{steps, kp, dd, bb, bits}, M.scheme(agree), agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, every, by_year, eight, nc, info), M.Cfg{steps, kp, dd, bb, bits}, M.Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, by_year, eight}, 3n, False{}, Nil{}, Nil{}, M.Setting{given, twelfth, part_alone, floor_nil, so_far, fee}, show)) == M.assess_info(M.Cfg{steps, kp, dd, bb, bits}, M.scheme(agree), agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, every, by_year, eight, nc, info) : M.Ans}

def at_info(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, nc, info):
  match info:
    case M.Info{+high, +very, +rel, +und, +unfair, +loss}:
      tree(M.scheme(agree), nc, s1q, liabq, redq, M.Info{high, very, rel, und, unfair, loss}, M.crr_flag(M.scheme(agree), M.year_of(agree), apr, every, und, very), M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.hybrid(M.Cfg{steps, kp, dd, bb, bits}, M.minimal(M.scheme(agree), M.year_of(agree), apr), M.mult(M.scheme(agree), by_year, M.year_of(agree)), M.scheme(agree), M.year_of(agree), dca, apr, credit, n, M.crr_amount(M.Cfg{steps, kp, dd, bb, bits}, comm, M.between(M.table(eight), agree, redr)), M.over_payments(n, M.table(eight), first, redr), M.cap3_of(M.Cfg{steps, kp, dd, bb, bits}, paid, credit, M.between(M.table(eight), agree, redr))), M.Cfg{steps, kp, dd, bb, bits}, M.Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr}, M.Readings{s1q, liabq, redq, high55, every, by_year, eight}, M.Setting{given, twelfth, part_alone, floor_nil, so_far, fee}, show,
        fix_hy(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show, M.Info{high, very, rel, und, unfair, loss}, M.minimal(M.scheme(agree), M.year_of(agree), apr), M.mult(M.scheme(agree), by_year, M.year_of(agree))))

def Laws.with_no_schedule_the_answer_line_by_line_is_the_formulas(cf, facts, rd, st, show):
  match cf:
    case M.Cfg{+steps, +kp, +dd, +bb, +bits}:
      match facts:
        case M.Facts{+agree, +first, +n, +credit, +tcc, +comm, +apr, +dca, +tied, +exc, +adapted, +d_dca, +d_high, +d_tied, +unfair_rebut, +rebut, +paid, +redr}:
          match rd:
            case M.Readings{+s1q, +liabq, +redq, +high55, +every, +by_year, +eight}:
              match st:
                case M.Setting{+given, +twelfth, +part_alone, +floor_nil, +so_far, +fee}:
                  at_info(steps, kp, dd, bb, bits, agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight, given, twelfth, part_alone, floor_nil, so_far, fee, show,
                    M.nc_of(M.scheme(agree), M.not_regulated(M.scheme(agree), agree, credit), Nat.is_eq(comm, 0n), Bool.not(M.credit_ok(adapted, M.cap_of(M.scheme(agree), agree), credit))),
                    M.info_of(M.high(high55, comm, tcc, credit), M.very_high(comm, tcc, credit), M.relevant(M.excluded(M.scheme(agree), comm, apr), M.high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut))

# Early settlement
# ----------------

law mul_pos:
  for +a: Nat
  for +b: Nat
  for +ha: {Nat.is_le(1n, a) == True{} : Bool}
  for +hb: {Nat.is_le(1n, b) == True{} : Bool}
  {Nat.is_le(1n, Nat.mul(a, b)) == True{} : Bool}

def mul_pos(a, b, ha, hb):
  mul_mono(1n, a, 1n, b, ha, hb)

# Never evaluated: the checker cannot expand a thousand million.
law million_pos:
  {Nat.is_le(1n, M.million()) == True{} : Bool}

def million_pos():
  mul_pos(1000n, 1000n, {==}, {==})

law billion_pos:
  {Nat.is_le(1n, M.billion()) == True{} : Bool}

def billion_pos():
  mul_pos(1000n, M.million(), {==}, million_pos())

law val_one:
  for +b: Nat
  {Laws.val(1n <> Nil{}, b) == 1n : Nat}

def val_one(b):
  Equal.cong(Nat, Nat, z => 1n+z, Nat.mul(b, 0n), 0n, N.Nat.mul_zero_r(b))

law times_val:
  for +a: +List<Nat>
  for +m: Nat
  for +bp: Nat
  {Laws.val(M.muladd(a, m, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)) == Nat.mul(Laws.val(a, 1n+(1n+bp)), m) : Nat}

def times_val(a, m, bp):
  +x = Nat.mul(Laws.val(a, 1n+(1n+bp)), m)
  eq_trans3(Nat, Laws.val(M.muladd(a, m, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(Nat.add(x, 0n), 0n), Nat.add(x, 0n), x,
    muladd_val(a, m, Nil{}, 0n, bp), N.Nat.add_zero_r(Nat.add(x, 0n)), N.Nat.add_zero_r(x))

law plus_val:
  for +a: +List<Nat>
  for +m: Nat
  for +e: +List<Nat>
  for +bp: Nat
  {Laws.val(M.muladd(a, m, e, 0n, 1n+(1n+bp)), 1n+(1n+bp)) == Nat.add(Nat.mul(Laws.val(a, 1n+(1n+bp)), m), Laws.val(e, 1n+(1n+bp))) : Nat}

def plus_val(a, m, e, bp):
  +x = Nat.add(Nat.mul(Laws.val(a, 1n+(1n+bp)), m), Laws.val(e, 1n+(1n+bp)))
  Equal.trans(Nat, Laws.val(M.muladd(a, m, e, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Nat.add(x, 0n), x, muladd_val(a, m, e, 0n, bp), N.Nat.add_zero_r(x))

def ledger_of(bk: M.Books, +b: Nat) -> Laws.Ledger:
  match bk:
    case M.Books{credit, paid, den}:
      Laws.Ledger{Laws.val(credit, b), Laws.val(paid, b), Laws.val(den, b)}

law ledger_same:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +a2: Nat
  for +b2: Nat
  for +c2: Nat
  for +ea: {a == a2 : Nat}
  for +eb: {b == b2 : Nat}
  for +ec: {c == c2 : Nat}
  {Laws.Ledger{a, b, c} == Laws.Ledger{a2, b2, c2} : Laws.Ledger}

def ledger_same(a, b, c, a2, b2, c2, ea, eb, ec):
  %ea : {Laws.Ledger{a, b, c} == Laws.Ledger{_, b2, c2} : Laws.Ledger}
  %eb : {Laws.Ledger{a, b, c} == Laws.Ledger{a, _, c2} : Laws.Ledger}
  %ec : {Laws.Ledger{a, b, c} == Laws.Ledger{a, b, _} : Laws.Ledger}
  {==}

law part_booked:
  for +unit: Nat
  for +on: Bool
  for +bk: M.Books
  for +p: Nat
  for +f: Nat
  for +bp: Nat
  {ledger_of(M.book_part(on, bk, p, f, unit, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.part_in(unit, on, ledger_of(bk, 1n+(1n+bp)), p, f) : Laws.Ledger}

def part_booked(unit, on, bk, p, f, bp):
  match on:
    case False{}:
      {==}
    case True{}:
      match bk:
        case M.Books{+credit, +paid, +den}:
          +b = Nat.add(2n, bp)
          +dp = M.muladd(den, p, Nil{}, 0n, b)
          +dpb = M.muladd(dp, unit, Nil{}, 0n, b)
          +vp = Laws.val(paid, b)
          +vd = Laws.val(den, b)
          ledger_same(Laws.val(M.muladd(credit, f, Nil{}, 0n, b), b), Laws.val(M.muladd(paid, f, dpb, 0n, b), b), Laws.val(M.muladd(den, f, Nil{}, 0n, b), b),
            Nat.mul(Laws.val(credit, b), f), Nat.add(Nat.mul(vp, f), Nat.mul(Nat.mul(vd, p), unit)), Nat.mul(vd, f),
            times_val(credit, f, bp),
            Equal.trans(Nat, Laws.val(M.muladd(paid, f, dpb, 0n, b), b), Nat.add(Nat.mul(vp, f), Laws.val(dpb, b)), Nat.add(Nat.mul(vp, f), Nat.mul(Nat.mul(vd, p), unit)),
              plus_val(paid, f, dpb, bp),
              Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(vp, f), z), Laws.val(dpb, b), Nat.mul(Nat.mul(vd, p), unit),
                Equal.trans(Nat, Laws.val(dpb, b), Nat.mul(Laws.val(dp, b), unit), Nat.mul(Nat.mul(vd, p), unit),
                  times_val(dp, unit, bp),
                  Equal.cong(Nat, Nat, z => Nat.mul(z, unit), Laws.val(dp, b), Nat.mul(vd, p), times_val(den, p, bp))))),
            times_val(den, f, bp))

law parts_booked:
  for +unit: Nat
  for +parts: +List<M.Part>
  for +k: Nat
  for +bk: M.Books
  for +bp: Nat
  {ledger_of(M.book_parts(parts, k, bk, unit, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.parts_in(unit, parts, k, ledger_of(bk, 1n+(1n+bp))) : Laws.Ledger}

def parts_booked(unit, parts, k, bk, bp):
  match parts:
    case Nil{}:
      {==}
    case part <> +rest:
      match part:
        case M.Part{+at, +sum, +factor}:
          +next = M.book_part(Nat.is_eq(at, k), bk, sum, factor, unit, 1n+(1n+bp))
          Equal.trans(Laws.Ledger, ledger_of(M.book_parts(rest, k, next, unit, 1n+(1n+bp)), 1n+(1n+bp)), Laws.parts_in(unit, rest, k, ledger_of(next, 1n+(1n+bp))), Laws.parts_in(unit, rest, k, Laws.part_in(unit, Nat.is_eq(at, k), ledger_of(bk, 1n+(1n+bp)), sum, factor)),
            parts_booked(unit, rest, k, next, bp),
            Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.parts_in(unit, rest, k, z), ledger_of(next, 1n+(1n+bp)), Laws.part_in(unit, Nat.is_eq(at, k), ledger_of(bk, 1n+(1n+bp)), sum, factor), part_booked(unit, Nat.is_eq(at, k), bk, sum, factor, bp)))

law month_booked:
  for +bk: M.Books
  for +q: Nat
  for +d: Nat
  for +h: Nat
  for +bp: Nat
  {ledger_of(M.book_month(bk, q, d, h, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.month_in(ledger_of(bk, 1n+(1n+bp)), q, d, h) : Laws.Ledger}

def month_booked(bk, q, d, h, bp):
  match bk:
    case M.Books{+credit, +paid, +den}:
      +b = Nat.add(2n, bp)
      +next = M.muladd(den, d, Nil{}, 0n, b)
      +nh = M.muladd(next, h, Nil{}, 0n, b)
      +vp = Laws.val(paid, b)
      +vd = Laws.val(den, b)
      ledger_same(Laws.val(M.muladd(credit, q, Nil{}, 0n, b), b), Laws.val(M.muladd(paid, q, nh, 0n, b), b), Laws.val(next, b),
        Nat.mul(Laws.val(credit, b), q), Nat.add(Nat.mul(vp, q), Nat.mul(Nat.mul(vd, d), h)), Nat.mul(vd, d),
        times_val(credit, q, bp),
        Equal.trans(Nat, Laws.val(M.muladd(paid, q, nh, 0n, b), b), Nat.add(Nat.mul(vp, q), Laws.val(nh, b)), Nat.add(Nat.mul(vp, q), Nat.mul(Nat.mul(vd, d), h)),
          plus_val(paid, q, nh, bp),
          Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(vp, q), z), Laws.val(nh, b), Nat.mul(Nat.mul(vd, d), h),
            Equal.trans(Nat, Laws.val(nh, b), Nat.mul(Laws.val(next, b), h), Nat.mul(Nat.mul(vd, d), h),
              times_val(next, h, bp),
              Equal.cong(Nat, Nat, z => Nat.mul(z, h), Laws.val(next, b), Nat.mul(vd, d), times_val(den, d, bp))))),
        times_val(den, d, bp))

law months_booked:
  for +unit: Nat
  for +amounts: +List<Nat>
  for +parts: +List<M.Part>
  for +k: Nat
  for +bk: M.Books
  for +q: Nat
  for +d: Nat
  for +bp: Nat
  {ledger_of(M.books(amounts, parts, k, bk, q, d, unit, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.months_in(unit, amounts, parts, k, ledger_of(bk, 1n+(1n+bp)), q, d) : Laws.Ledger}

def months_booked(unit, amounts, parts, k, bk, q, d, bp):
  match amounts:
    case Nil{}:
      {==}
    case +h <> +rest:
      +b = Nat.add(2n, bp)
      +monthed = M.book_month(bk, q, d, h, b)
      +next = M.book_parts(parts, 1n+k, monthed, unit, b)
      +want = Laws.parts_in(unit, parts, 1n+k, Laws.month_in(ledger_of(bk, b), q, d, h))
      Equal.trans(Laws.Ledger, ledger_of(M.books(rest, parts, 1n+k, next, q, d, unit, b), b), Laws.months_in(unit, rest, parts, 1n+k, ledger_of(next, b), q, d), Laws.months_in(unit, rest, parts, 1n+k, want, q, d),
        months_booked(unit, rest, parts, 1n+k, next, q, d, bp),
        Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, rest, parts, 1n+k, z, q, d), ledger_of(next, b), want,
          Equal.trans(Laws.Ledger, ledger_of(next, b), Laws.parts_in(unit, parts, 1n+k, ledger_of(monthed, b)), want,
            parts_booked(unit, parts, 1n+k, monthed, bp),
            Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.parts_in(unit, parts, 1n+k, z), ledger_of(monthed, b), Laws.month_in(ledger_of(bk, b), q, d, h), month_booked(bk, q, d, h, bp)))))

# The search with a second term, f: m (2 s) + f no more than n.
law le_shift:
  for +f: Nat
  for +v: Nat
  for +x: Nat
  for +hx: {Nat.is_le(1n, x) == True{} : Bool}
  {Nat.is_le(Nat.add(x, f), v) == Nat.is_le(x, Nat.sub(v, f)) : Bool}

def le_shift(f, v, x, hx):
  match f:
    case 0n:
      %Equal.sym(Nat, Nat.add(x, 0n), x, N.Nat.add_zero_r(x)) : {Nat.is_le(_, v) == Nat.is_le(x, Nat.sub(v, 0n)) : Bool}
      %Equal.sym(Nat, Nat.sub(v, 0n), v, N.Nat.sub_zero(v)) : {Nat.is_le(x, v) == Nat.is_le(x, _) : Bool}
      {==}
    case 1n+g:
      match v:
        case 0n:
          match x:
            case 0n:
              Empty.absurd({Nat.is_le(Nat.add(0n, 1n+g), 0n) == Nat.is_le(0n, Nat.sub(0n, 1n+g)) : Bool}, N.Bool.false_is_not_true(hx))
            case 1n+y:
              {==}
        case 1n+w:
          %Equal.sym(Nat, Nat.add(x, 1n+g), 1n+Nat.add(x, g), N.Nat.add_succ_r(x, g)) : {Nat.is_le(_, 1n+w) == Nat.is_le(x, Nat.sub(1n+w, 1n+g)) : Bool}
          le_shift(g, w, x, hx)

law two_times:
  for +u: Nat
  {Nat.mul(u, 2n) == Nat.add(u, u) : Nat}

def two_times(u):
  match u:
    case 0n:
      {==}
    case 1n+v:
      %Equal.sym(Nat, Nat.add(v, 1n+v), 1n+Nat.add(v, v), N.Nat.add_succ_r(v, v)) : {1n+(1n+Nat.mul(v, 2n)) == 1n+_ : Nat}
      Equal.cong(Nat, Nat, z => 1n+(1n+z), Nat.mul(v, 2n), Nat.add(v, v), two_times(v))

law test_over:
  for +m: Nat
  for +j: Nat
  for +s: +List<Nat>
  for +f: +List<Nat>
  for +n: +List<Nat>
  for +bp: Nat
  for +up: Nat
  for +hn: {Laws.small(n, 1n+bp) == True{} : Bool}
  for +hU: {Laws.val(s, 1n+(1n+bp)) == 1n+up : Nat}
  {M.no_more(M.muladd(s, Nat.mul(2n, Nat.add(m, M.pow2(j))), f, 0n, 1n+(1n+bp)), n) == Nat.is_le(Nat.add(m, M.pow2(j)), Nat.div(Nat.sub(Laws.val(n, 1n+(1n+bp)), Laws.val(f, 1n+(1n+bp))), 1n+(1n+Nat.mul(up, 2n)))) : Bool}

def test_over(m, j, s, f, n, bp, up, hn, hU):
  +b = Nat.add(2n, bp)
  +c = Nat.add(m, M.pow2(j))
  +l = M.muladd(s, Nat.mul(2n, c), f, 0n, b)
  +vn = Laws.val(n, b)
  +vf = Laws.val(f, b)
  +x = Nat.mul(c, 1n+(1n+Nat.mul(up, 2n)))
  +el = eq_trans3(Nat, Laws.val(l, b), Nat.add(Nat.mul(Laws.val(s, b), Nat.mul(2n, c)), vf), Nat.add(Nat.mul(1n+up, Nat.mul(2n, c)), vf), Nat.add(x, vf),
    plus_val(s, Nat.mul(2n, c), f, bp),
    Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(z, Nat.mul(2n, c)), vf), Laws.val(s, b), 1n+up, hU),
    Equal.cong(Nat, Nat, z => Nat.add(z, vf), Nat.mul(1n+up, Nat.mul(2n, c)), x, mulshape(up, c)))
  +ec = Equal.trans(Nat, c, Nat.add(m, 1n+Laws.wk(j)), 1n+Nat.add(m, Laws.wk(j)),
    Equal.cong(Nat, Nat, z => Nat.add(m, z), M.pow2(j), 1n+Laws.wk(j), pow2_is(j)),
    N.Nat.add_succ_r(m, Laws.wk(j)))
  +hx = Equal.trans(Bool, Nat.is_le(1n, x), Nat.is_le(1n, Nat.mul(1n+Nat.add(m, Laws.wk(j)), 1n+(1n+Nat.mul(up, 2n)))), True{},
    Equal.cong(Nat, Bool, z => Nat.is_le(1n, Nat.mul(z, 1n+(1n+Nat.mul(up, 2n)))), c, 1n+Nat.add(m, Laws.wk(j)), ec),
    {==})
  eqb(M.no_more(l, n), Nat.is_le(Laws.val(l, b), vn), Nat.is_le(x, Nat.sub(vn, vf)), Nat.is_le(c, Nat.div(Nat.sub(vn, vf), 1n+(1n+Nat.mul(up, 2n)))),
    Equal.cong(Cmp, Bool, z => Cmp.is_le(z), M.cmp(l, n), Nat.cmp(Laws.val(l, b), vn), cmp_val(l, n, bp, muladd_small(s, Nat.mul(2n, c), f, 0n, bp), hn)),
    Equal.trans(Bool, Nat.is_le(Laws.val(l, b), vn), Nat.is_le(Nat.add(x, vf), vn), Nat.is_le(x, Nat.sub(vn, vf)),
      Equal.cong(Nat, Bool, z => Nat.is_le(z, vn), Laws.val(l, b), Nat.add(x, vf), el),
      le_shift(vf, vn, x, hx)),
    div_iff(c, 1n+Nat.mul(up, 2n), Nat.sub(vn, vf)))

law over_search:
  for +k: Nat
  for +m: Nat
  for +s: +List<Nat>
  for +f: +List<Nat>
  for +n: +List<Nat>
  for +n2: +List<Nat>
  for +bp: Nat
  for +up: Nat
  for +hs: {Laws.small(s, 1n+bp) == True{} : Bool}
  for +hn: {Laws.small(n, 1n+bp) == True{} : Bool}
  for +hn2: {Laws.small(n2, 1n+bp) == True{} : Bool}
  for +hU: {Laws.val(s, 1n+(1n+bp)) == 1n+up : Nat}
  for +hv: {Laws.val(n2, 1n+(1n+bp)) == Nat.sub(Laws.val(n, 1n+(1n+bp)), Laws.val(f, 1n+(1n+bp))) : Nat}
  {M.over_quotient(k, m, s, f, n, 1n+(1n+bp)) == M.quotient(k, m, s, n2, 1n+(1n+bp)) : Nat}

def over_search(k, m, s, f, n, n2, bp, up, hs, hn, hn2, hU, hv):
  match k:
    case 0n:
      {==}
    case 1n+j:
      +b = Nat.add(2n, bp)
      +c = Nat.add(m, M.pow2(j))
      +q2 = Nat.div(Laws.val(n2, b), 1n+(1n+Nat.mul(up, 2n)))
      +ours = M.no_more(M.muladd(s, Nat.mul(2n, c), f, 0n, b), n)
      +theirs = M.no_more(M.muladd(s, Nat.mul(2n, c), Nil{}, 0n, b), n2)
      +same = eq_trans3(Bool, ours, Nat.is_le(c, Nat.div(Nat.sub(Laws.val(n, b), Laws.val(f, b)), 1n+(1n+Nat.mul(up, 2n)))), Nat.is_le(c, q2), theirs,
        test_over(m, j, s, f, n, bp, up, hn, hU),
        Equal.cong(Nat, Bool, z => Nat.is_le(c, Nat.div(z, 1n+(1n+Nat.mul(up, 2n)))), Nat.sub(Laws.val(n, b), Laws.val(f, b)), Laws.val(n2, b), Equal.sym(Nat, Laws.val(n2, b), Nat.sub(Laws.val(n, b), Laws.val(f, b)), hv)),
        Equal.sym(Bool, theirs, Nat.is_le(c, q2), test_is(m, j, s, n2, bp, up, hs, hn2, hU)))
      +step = Equal.cong(Bool, Nat, z => M.pick(z, m, c), ours, theirs, same)
      %Equal.sym(Nat, M.next_over(m, j, s, f, n, b), M.next_m(m, j, s, n2, b), step) : {M.over_quotient(j, _, s, f, n, b) == M.quotient(1n+j, m, s, n2, b) : Nat}
      over_search(j, M.next_m(m, j, s, n2, b), s, f, n, n2, bp, up, hs, hn, hn2, hU, hv)

law search_case:
  for +t: Bool
  for +bits: Nat
  for +s: +List<Nat>
  for +f: +List<Nat>
  for +n: +List<Nat>
  for +bp: Nat
  for +q: Nat
  for +ht: {Nat.is_le(M.pow2(bits), q) == t : Bool}
  for +found: {M.over_quotient(bits, 0n, s, f, n, 1n+(1n+bp)) == Nat.min(Laws.wk(bits), q) : Nat}
  {M.search_if(t, bits, s, f, n, 1n+(1n+bp)) == Laws.unless_over(t, q) : M.Opt}

def search_case(t, bits, s, f, n, bp, q, ht, found):
  match t:
    case True{}:
      {==}
    case False{}:
      +under = Equal.trans(Bool, Nat.is_le(1n+q, 1n+Laws.wk(bits)), Nat.is_lt(q, 1n+Laws.wk(bits)), True{},
        N.Nat.lt_is_succ_le(q, 1n+Laws.wk(bits)),
        Equal.trans(Bool, Nat.is_lt(q, 1n+Laws.wk(bits)), Nat.is_lt(q, M.pow2(bits)), True{},
          Equal.cong(Nat, Bool, z => Nat.is_lt(q, z), 1n+Laws.wk(bits), M.pow2(bits), Equal.sym(Nat, M.pow2(bits), 1n+Laws.wk(bits), pow2_is(bits))),
          N.Nat.not_le_gives_lt(q, M.pow2(bits), ht)))
      Equal.cong(Nat, M.Opt, z => M.Has{z}, M.over_quotient(bits, 0n, s, f, n, 1n+(1n+bp)), q,
        Equal.trans(Nat, M.over_quotient(bits, 0n, s, f, n, 1n+(1n+bp)), Nat.min(Laws.wk(bits), q), q,
          found,
          N.Nat.min_when_ge(Laws.wk(bits), q, under)))

law bounded_val:
  for +s: +List<Nat>
  for +f: +List<Nat>
  for +n: +List<Nat>
  for +bits: Nat
  for +bp: Nat
  for +up: Nat
  for +q: Nat
  for +hs: {Laws.small(s, 1n+bp) == True{} : Bool}
  for +hn: {Laws.small(n, 1n+bp) == True{} : Bool}
  for +hU: {Laws.val(s, 1n+(1n+bp)) == 1n+up : Nat}
  for +hq: {Nat.div(Nat.sub(Laws.val(n, 1n+(1n+bp)), Laws.val(f, 1n+(1n+bp))), 1n+(1n+Nat.mul(up, 2n))) == q : Nat}
  {M.bounded(s, f, n, bits, 1n+(1n+bp)) == Laws.unless_over(Nat.is_le(M.pow2(bits), q), q) : M.Opt}

def bounded_val(s, f, n, bits, bp, up, q, hs, hn, hU, hq):
  +b = Nat.add(2n, bp)
  +nn = Nat.sub(Laws.val(n, b), Laws.val(f, b))
  +n2 = M.spill(nn, nn, b)
  +hv = spill_val(nn, nn, bp, N.Nat.le_refl(nn))
  +hn2 = spill_small(nn, nn, bp)
  +qn = Nat.div(Laws.val(n2, b), 1n+(1n+Nat.mul(up, 2n)))
  +eq2 = Equal.trans(Nat, qn, Nat.div(nn, 1n+(1n+Nat.mul(up, 2n))), q,
    Equal.cong(Nat, Nat, z => Nat.div(z, 1n+(1n+Nat.mul(up, 2n))), Laws.val(n2, b), nn, hv),
    hq)
  +found = eq_trans3(Nat, M.over_quotient(bits, 0n, s, f, n, b), M.quotient(bits, 0n, s, n2, b), Nat.min(Laws.wk(bits), qn), Nat.min(Laws.wk(bits), q),
    over_search(bits, 0n, s, f, n, n2, bp, up, hs, hn, hn2, hU, hv),
    quot_gen(bits, 0n, True{}, topc(bits, 0n, qn), s, n2, bp, up, hs, hn2, hU, N.Nat.zero_le(qn), {==}),
    Equal.cong(Nat, Nat, z => Nat.min(Laws.wk(bits), z), qn, q, eq2))
  +test = Equal.trans(Bool, M.no_more(M.muladd(s, Nat.mul(2n, M.pow2(bits)), f, 0n, b), n), Nat.is_le(M.pow2(bits), Nat.div(nn, 1n+(1n+Nat.mul(up, 2n)))), Nat.is_le(M.pow2(bits), q),
    test_over(0n, bits, s, f, n, bp, up, hn, hU),
    Equal.cong(Nat, Bool, z => Nat.is_le(M.pow2(bits), z), Nat.div(nn, 1n+(1n+Nat.mul(up, 2n))), q, hq))
  %Equal.sym(Bool, M.no_more(M.muladd(s, Nat.mul(2n, M.pow2(bits)), f, 0n, b), n), Nat.is_le(M.pow2(bits), q), test) : {M.search_if(_, bits, s, f, n, b) == Laws.unless_over(Nat.is_le(M.pow2(bits), q), q) : M.Opt}
  search_case(Nat.is_le(M.pow2(bits), q), bits, s, f, n, bp, q, {==}, found)

# A number of one or more is one more than the one before it.
law succ_of:
  for +w: Nat
  for +h: {Nat.is_le(1n, w) == True{} : Bool}
  {w == 1n+Nat.sub(w, 1n) : Nat}

def succ_of(w, h):
  match w:
    case 0n:
      Empty.absurd({0n == 1n+Nat.sub(0n, 1n) : Nat}, N.Bool.false_is_not_true(h))
    case 1n+v:
      Equal.cong(Nat, Nat, z => 1n+z, v, Nat.sub(v, 0n), Equal.sym(Nat, Nat.sub(v, 0n), v, N.Nat.sub_zero(v)))

law twice_of:
  for +w: Nat
  for +u: Nat
  for +e: {w == 1n+u : Nat}
  {1n+(1n+Nat.mul(u, 2n)) == Nat.add(w, w) : Nat}

def twice_of(w, u, e):
  %Equal.sym(Nat, w, 1n+u, e) : {1n+(1n+Nat.mul(u, 2n)) == Nat.add(_, _) : Nat}
  %Equal.sym(Nat, Nat.add(u, 1n+u), 1n+Nat.add(u, u), N.Nat.add_succ_r(u, u)) : {1n+(1n+Nat.mul(u, 2n)) == 1n+_ : Nat}
  Equal.cong(Nat, Nat, z => 1n+(1n+z), Nat.mul(u, 2n), Nat.add(u, u), two_times(u))

law close_val:
  for +unit: Nat
  for +bits: Nat
  for +bk: M.Books
  for +f: Nat
  for +bp: Nat
  for +hunit: {Nat.is_le(1n, unit) == True{} : Bool}
  for +hpos: {Nat.is_le(1n, Laws.val_den(ledger_of(bk, 1n+(1n+bp)))) == True{} : Bool}
  {M.owed_close(bk, f, unit, bits, 1n+(1n+bp)) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.balance(unit, ledger_of(bk, 1n+(1n+bp)), f)), Laws.balance(unit, ledger_of(bk, 1n+(1n+bp)), f)) : M.Opt}

def close_val(unit, bits, bk, f, bp, hunit, hpos):
  match bk:
    case M.Books{+credit, +paid, +den}:
      +b = Nat.add(2n, bp)
      +s = M.muladd(den, unit, Nil{}, 0n, b)
      +fl = M.muladd(paid, Nat.mul(2n, f), Nil{}, 0n, b)
      +nl = M.muladd(credit, Nat.mul(2n, f), s, 0n, b)
      +vc = Laws.val(credit, b)
      +vp = Laws.val(paid, b)
      +vd = Laws.val(den, b)
      +w = Nat.mul(vd, unit)
      +hw = mul_pos(vd, unit, hpos, hunit)
      +up = Nat.sub(w, 1n)
      +eu = succ_of(w, hw)
      +es = times_val(den, unit, bp)
      +hU = Equal.trans(Nat, Laws.val(s, b), w, 1n+up, es, eu)
      +en = Equal.trans(Nat, Laws.val(nl, b), Nat.add(Nat.mul(vc, Nat.mul(2n, f)), Laws.val(s, b)), Nat.add(Nat.mul(vc, Nat.mul(2n, f)), w),
        plus_val(credit, Nat.mul(2n, f), s, bp),
        Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(vc, Nat.mul(2n, f)), z), Laws.val(s, b), w, es))
      +ef = times_val(paid, Nat.mul(2n, f), bp)
      +q = Nat.div(Nat.sub(Nat.add(Nat.mul(vc, Nat.mul(2n, f)), w), Nat.mul(vp, Nat.mul(2n, f))), Nat.add(w, w))
      +hq = eq_trans3(Nat, Nat.div(Nat.sub(Laws.val(nl, b), Laws.val(fl, b)), 1n+(1n+Nat.mul(up, 2n))), Nat.div(Nat.sub(Nat.add(Nat.mul(vc, Nat.mul(2n, f)), w), Laws.val(fl, b)), 1n+(1n+Nat.mul(up, 2n))), Nat.div(Nat.sub(Nat.add(Nat.mul(vc, Nat.mul(2n, f)), w), Nat.mul(vp, Nat.mul(2n, f))), 1n+(1n+Nat.mul(up, 2n))), q,
        Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(z, Laws.val(fl, b)), 1n+(1n+Nat.mul(up, 2n))), Laws.val(nl, b), Nat.add(Nat.mul(vc, Nat.mul(2n, f)), w), en),
        Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(Nat.add(Nat.mul(vc, Nat.mul(2n, f)), w), z), 1n+(1n+Nat.mul(up, 2n))), Laws.val(fl, b), Nat.mul(vp, Nat.mul(2n, f)), ef),
        Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(Nat.add(Nat.mul(vc, Nat.mul(2n, f)), w), Nat.mul(vp, Nat.mul(2n, f))), z), 1n+(1n+Nat.mul(up, 2n)), Nat.add(w, w), twice_of(w, up, eu)))
      bounded_val(s, fl, nl, bits, bp, up, q, muladd_small(den, unit, Nil{}, 0n, bp), muladd_small(credit, Nat.mul(2n, f), s, 0n, bp), hU, hq)

# The denominator is never nothing.
law part_den:
  for +unit: Nat
  for +on: Bool
  for +led: Laws.Ledger
  for +sum: Nat
  for +factor: Nat
  for +hf: {Nat.is_le(1n, factor) == True{} : Bool}
  for +hd: {Nat.is_le(1n, Laws.val_den(led)) == True{} : Bool}
  {Nat.is_le(1n, Laws.val_den(Laws.part_in(unit, on, led, sum, factor))) == True{} : Bool}

def part_den(unit, on, led, sum, factor, hf, hd):
  match on:
    case False{}:
      hd
    case True{}:
      match led:
        case Laws.Ledger{c, p, +d}:
          mul_pos(d, factor, hd, hf)

law parts_den:
  for +unit: Nat
  for +parts: +List<M.Part>
  for +k: Nat
  for +led: Laws.Ledger
  for +hp: {Laws.factors_positive(parts) == True{} : Bool}
  for +hd: {Nat.is_le(1n, Laws.val_den(led)) == True{} : Bool}
  {Nat.is_le(1n, Laws.val_den(Laws.parts_in(unit, parts, k, led))) == True{} : Bool}

def parts_den(unit, parts, k, led, hp, hd):
  match parts:
    case Nil{}:
      hd
    case part <> +rest:
      match part:
        case M.Part{+at, +sum, +factor}:
          parts_den(unit, rest, k, Laws.part_in(unit, Nat.is_eq(at, k), led, sum, factor),
            N.Bool.and_r(Nat.is_le(1n, factor), Laws.factors_positive(rest), hp),
            part_den(unit, Nat.is_eq(at, k), led, sum, factor, N.Bool.and_l(Nat.is_le(1n, factor), Laws.factors_positive(rest), hp), hd))

law month_den:
  for +led: Laws.Ledger
  for +q: Nat
  for +d: Nat
  for +h: Nat
  for +hq: {Nat.is_le(1n, d) == True{} : Bool}
  for +hd: {Nat.is_le(1n, Laws.val_den(led)) == True{} : Bool}
  {Nat.is_le(1n, Laws.val_den(Laws.month_in(led, q, d, h))) == True{} : Bool}

def month_den(led, q, d, h, hq, hd):
  match led:
    case Laws.Ledger{c, p, +den}:
      mul_pos(den, d, hd, hq)

law months_den:
  for +unit: Nat
  for +amounts: +List<Nat>
  for +parts: +List<M.Part>
  for +k: Nat
  for +led: Laws.Ledger
  for +q: Nat
  for +d: Nat
  for +hq: {Nat.is_le(1n, d) == True{} : Bool}
  for +hp: {Laws.factors_positive(parts) == True{} : Bool}
  for +hd: {Nat.is_le(1n, Laws.val_den(led)) == True{} : Bool}
  {Nat.is_le(1n, Laws.val_den(Laws.months_in(unit, amounts, parts, k, led, q, d))) == True{} : Bool}

def months_den(unit, amounts, parts, k, led, q, d, hq, hp, hd):
  match amounts:
    case Nil{}:
      hd
    case +h <> +rest:
      months_den(unit, rest, parts, 1n+k, Laws.parts_in(unit, parts, 1n+k, Laws.month_in(led, q, d, h)), q, d, hq, hp,
        parts_den(unit, parts, 1n+k, Laws.month_in(led, q, d, h), hp, month_den(led, q, d, h, hq, hd)))

def opening(+p: Nat) -> Laws.Ledger:
  Laws.Ledger{p, 0n, 1n}

def open_books(+p: Nat, +b: Nat) -> M.Books:
  M.Books{M.muladd(1n <> Nil{}, p, Nil{}, 0n, b), Nil{}, 1n <> Nil{}}

law empty_booked:
  for +n: Nat
  for +unit: Nat
  for +parts: +List<M.Part>
  for +k: Nat
  for +bk: M.Books
  for +q: Nat
  for +d: Nat
  for +bp: Nat
  {ledger_of(M.book_empty(n, parts, k, bk, q, d, unit, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.months_in(unit, Laws.nothing_paid(n), parts, k, ledger_of(bk, 1n+(1n+bp)), q, d) : Laws.Ledger}

def empty_booked(n, unit, parts, k, bk, q, d, bp):
  match n:
    case 0n:
      {==}
    case 1n+j:
      +b = Nat.add(2n, bp)
      +monthed = M.book_month(bk, q, d, 0n, b)
      +next = M.book_parts(parts, 1n+k, monthed, unit, b)
      +want = Laws.parts_in(unit, parts, 1n+k, Laws.month_in(ledger_of(bk, b), q, d, 0n))
      Equal.trans(Laws.Ledger, ledger_of(M.book_empty(j, parts, 1n+k, next, q, d, unit, b), b), Laws.months_in(unit, Laws.nothing_paid(j), parts, 1n+k, ledger_of(next, b), q, d), Laws.months_in(unit, Laws.nothing_paid(j), parts, 1n+k, want, q, d),
        empty_booked(j, unit, parts, 1n+k, next, q, d, bp),
        Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, Laws.nothing_paid(j), parts, 1n+k, z, q, d), ledger_of(next, b), want,
          Equal.trans(Laws.Ledger, ledger_of(next, b), Laws.parts_in(unit, parts, 1n+k, ledger_of(monthed, b)), want,
            parts_booked(unit, parts, 1n+k, monthed, bp),
            Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.parts_in(unit, parts, 1n+k, z), ledger_of(monthed, b), Laws.month_in(ledger_of(bk, b), q, d, 0n), month_booked(bk, q, d, 0n, bp)))))

law first_booked:
  for +unit: Nat
  for +amounts: +List<Nat>
  for +parts: +List<M.Part>
  for +k: Nat
  for +bk: M.Books
  for +fq: Nat
  for +fd: Nat
  for +q: Nat
  for +d: Nat
  for +bp: Nat
  {ledger_of(M.books_first(amounts, parts, k, bk, fq, fd, q, d, unit, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.first_then_months(unit, amounts, parts, k, ledger_of(bk, 1n+(1n+bp)), fq, fd, q, d) : Laws.Ledger}

def first_booked(unit, amounts, parts, k, bk, fq, fd, q, d, bp):
  match amounts:
    case Nil{}:
      {==}
    case +h <> +rest:
      +b = Nat.add(2n, bp)
      +monthed = M.book_month(bk, fq, fd, h, b)
      +next = M.book_parts(parts, 1n+k, monthed, unit, b)
      +want = Laws.parts_in(unit, parts, 1n+k, Laws.month_in(ledger_of(bk, b), fq, fd, h))
      Equal.trans(Laws.Ledger, ledger_of(M.books(rest, parts, 1n+k, next, q, d, unit, b), b), Laws.months_in(unit, rest, parts, 1n+k, ledger_of(next, b), q, d), Laws.months_in(unit, rest, parts, 1n+k, want, q, d),
        months_booked(unit, rest, parts, 1n+k, next, q, d, bp),
        Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, rest, parts, 1n+k, z, q, d), ledger_of(next, b), want,
          Equal.trans(Laws.Ledger, ledger_of(next, b), Laws.parts_in(unit, parts, 1n+k, ledger_of(monthed, b)), want,
            parts_booked(unit, parts, 1n+k, monthed, bp),
            Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.parts_in(unit, parts, 1n+k, z), ledger_of(monthed, b), Laws.month_in(ledger_of(bk, b), fq, fd, h), month_booked(bk, fq, fd, h, bp)))))

law first_den:
  for +unit: Nat
  for +amounts: +List<Nat>
  for +parts: +List<M.Part>
  for +k: Nat
  for +led: Laws.Ledger
  for +fq: Nat
  for +fd: Nat
  for +q: Nat
  for +d: Nat
  for +hf: {Nat.is_le(1n, fd) == True{} : Bool}
  for +hq: {Nat.is_le(1n, d) == True{} : Bool}
  for +hp: {Laws.factors_positive(parts) == True{} : Bool}
  for +hd: {Nat.is_le(1n, Laws.val_den(led)) == True{} : Bool}
  {Nat.is_le(1n, Laws.val_den(Laws.first_then_months(unit, amounts, parts, k, led, fq, fd, q, d))) == True{} : Bool}

def first_den(unit, amounts, parts, k, led, fq, fd, q, d, hf, hq, hp, hd):
  match amounts:
    case Nil{}:
      hd
    case +h <> +rest:
      months_den(unit, rest, parts, 1n+k, Laws.months_in(unit, h <> Nil{}, parts, k, led, fq, fd), q, d, hq, hp,
        months_den(unit, h <> Nil{}, parts, k, led, fq, fd, hf, hp, hd))

def Laws.the_balance_is_the_regulations_formula_rounded_half_up_once(p, q, d, empty, fq, fd, amounts, parts, f, unit, bits, bp, some_months, some_first, some_unit, positive):
  +b = Nat.add(2n, bp)
  +open = open_books(p, b)
  +first = M.book_parts(parts, 0n, open, unit, b)
  +waited = M.book_empty(empty, parts, 0n, first, q, d, unit, b)
  +bk = M.books_first(amounts, parts, empty, waited, fq, fd, q, d, unit, b)
  +start = opening(p)
  +blank = Laws.months_in(unit, Laws.nothing_paid(empty), parts, 0n, Laws.parts_in(unit, parts, 0n, start), q, d)
  +want = Laws.account(unit, p, empty, fq, fd, amounts, parts, q, d)
  +eopen = ledger_same(Laws.val(M.muladd(1n <> Nil{}, p, Nil{}, 0n, b), b), 0n, Laws.val(1n <> Nil{}, b), p, 0n, 1n,
    eq_trans3(Nat, Laws.val(M.muladd(1n <> Nil{}, p, Nil{}, 0n, b), b), Nat.mul(Laws.val(1n <> Nil{}, b), p), Nat.mul(1n, p), p,
      times_val(1n <> Nil{}, p, bp),
      Equal.cong(Nat, Nat, z => Nat.mul(z, p), Laws.val(1n <> Nil{}, b), 1n, val_one(b)),
      N.Nat.add_zero_r(p)),
    {==},
    val_one(b))
  +efirst = Equal.trans(Laws.Ledger, ledger_of(first, b), Laws.parts_in(unit, parts, 0n, ledger_of(open, b)), Laws.parts_in(unit, parts, 0n, start),
    parts_booked(unit, parts, 0n, open, bp),
    Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.parts_in(unit, parts, 0n, z), ledger_of(open, b), start, eopen))
  +ewaited = Equal.trans(Laws.Ledger, ledger_of(waited, b), Laws.months_in(unit, Laws.nothing_paid(empty), parts, 0n, ledger_of(first, b), q, d), blank,
    empty_booked(empty, unit, parts, 0n, first, q, d, bp),
    Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, Laws.nothing_paid(empty), parts, 0n, z, q, d), ledger_of(first, b), Laws.parts_in(unit, parts, 0n, start), efirst))
  +ebk = Equal.trans(Laws.Ledger, ledger_of(bk, b), Laws.first_then_months(unit, amounts, parts, empty, ledger_of(waited, b), fq, fd, q, d), want,
    first_booked(unit, amounts, parts, empty, waited, fq, fd, q, d, bp),
    Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.first_then_months(unit, amounts, parts, empty, z, fq, fd, q, d), ledger_of(waited, b), blank, ewaited))
  +hpos = Equal.trans(Bool, Nat.is_le(1n, Laws.val_den(ledger_of(bk, b))), Nat.is_le(1n, Laws.val_den(want)), True{},
    Equal.cong(Laws.Ledger, Bool, z => Nat.is_le(1n, Laws.val_den(z)), ledger_of(bk, b), want, ebk),
    first_den(unit, amounts, parts, empty, blank, fq, fd, q, d, some_first, some_months, positive,
      months_den(unit, Laws.nothing_paid(empty), parts, 0n, Laws.parts_in(unit, parts, 0n, start), q, d, some_months, positive, parts_den(unit, parts, 0n, start, positive, {==}))))
  Equal.trans(M.Opt, M.owed_close(bk, f, unit, bits, b), Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.balance(unit, ledger_of(bk, b), f)), Laws.balance(unit, ledger_of(bk, b), f)), Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.balance(unit, want, f)), Laws.balance(unit, want, f)),
    close_val(unit, bits, bk, f, bp, some_unit, hpos),
    Equal.cong(Laws.Ledger, M.Opt, z => Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.balance(unit, z, f)), Laws.balance(unit, z, f)), ledger_of(bk, b), want, ebk))

# Repaying more
# -------------

law div_never_falls:
  for +a: Nat
  for +e: Nat
  for +d: Nat
  for +h: {Nat.is_le(a, e) == True{} : Bool}
  {Nat.is_le(Nat.div(a, d), Nat.div(e, d)) == True{} : Bool}

def div_never_falls(a, e, d, h):
  match d:
    case 0n:
      {==}
    case 1n+bp:
      Nat.div_mono(a, e, bp, h)

# Two accounts alike but that more has been repaid on the second.
law balance_falls:
  for +unit: Nat
  for +c: Nat
  for +p1: Nat
  for +p2: Nat
  for +d: Nat
  for +f: Nat
  for +h: {Nat.is_le(p1, p2) == True{} : Bool}
  {Nat.is_le(Laws.balance(unit, Laws.Ledger{c, p2, d}, f), Laws.balance(unit, Laws.Ledger{c, p1, d}, f)) == True{} : Bool}

def balance_falls(unit, c, p1, p2, d, f, h):
  +top = Nat.add(Nat.mul(c, Nat.mul(2n, f)), Nat.mul(d, unit))
  div_never_falls(Nat.sub(top, Nat.mul(p2, Nat.mul(2n, f))), Nat.sub(top, Nat.mul(p1, Nat.mul(2n, f))), Nat.add(Nat.mul(d, unit), Nat.mul(d, unit)),
    N.Nat.sub_le_anti(top, Nat.mul(p1, Nat.mul(2n, f)), Nat.mul(p2, Nat.mul(2n, f)), le_mul_r(p1, p2, Nat.mul(2n, f), h)))

law le_more:
  for +p1: Nat
  for +p2: Nat
  for +f: Nat
  for +x1: Nat
  for +x2: Nat
  for +hp: {Nat.is_le(p1, p2) == True{} : Bool}
  for +hx: {Nat.is_le(x1, x2) == True{} : Bool}
  {Nat.is_le(Nat.add(Nat.mul(p1, f), x1), Nat.add(Nat.mul(p2, f), x2)) == True{} : Bool}

def le_more(p1, p2, f, x1, x2, hp, hx):
  N.Nat.add_le_add(Nat.mul(p1, f), Nat.mul(p2, f), x1, x2, le_mul_r(p1, p2, f, hp), hx)

# Part sums on both accounts, the second never behind.
# The two accounts side by side: the same credit and denominator, p2 the one with more repaid.
type Two is Data:
  Two{c: Nat, p1: Nat, p2: Nat, d: Nat}

def lo(t: Two) -> Laws.Ledger:
  match t:
    case Two{c, p1, p2, d}:
      Laws.Ledger{c, p1, d}

def hi(t: Two) -> Laws.Ledger:
  match t:
    case Two{c, p1, p2, d}:
      Laws.Ledger{c, p2, d}

def behind(t: Two) -> Bool:
  match t:
    case Two{c, p1, p2, d}:
      Nat.is_le(p1, p2)

def two_part(+unit: Nat, on: Bool, t: Two, +sum: Nat, +extra: Nat, +factor: Nat) -> Two:
  match on:
    case False{}:
      t
    case True{}:
      match t:
        case Two{c, p1, p2, +d}:
          Two{Nat.mul(c, factor), Nat.add(Nat.mul(p1, factor), Nat.mul(Nat.mul(d, sum), unit)), Nat.add(Nat.mul(p2, factor), Nat.mul(Nat.mul(d, Nat.add(sum, extra)), unit)), Nat.mul(d, factor)}

def two_parts(+unit: Nat, xs: +List<Laws.RaisedPart>, +k: Nat, t: Two) -> Two:
  match xs:
    case Nil{}:
      t
    case x <> rest:
      match x:
        case Laws.RaisedPart{at, sum, extra, factor}:
          two_parts(unit, rest, k, two_part(unit, Nat.is_eq(at, k), t, sum, extra, factor))

def two_month(t: Two, +q: Nat, +m: Nat, +h: Nat, +extra: Nat) -> Two:
  match t:
    case Two{c, p1, p2, d}:
      +next = Nat.mul(d, m)
      Two{Nat.mul(c, q), Nat.add(Nat.mul(p1, q), Nat.mul(next, h)), Nat.add(Nat.mul(p2, q), Nat.mul(next, Nat.add(h, extra))), next}

def two_months(+unit: Nat, xs: +List<Laws.Raised>, +parts: +List<Laws.RaisedPart>, +k: Nat, t: Two, +q: Nat, +m: Nat) -> Two:
  match xs:
    case Nil{}:
      t
    case x <> rest:
      match x:
        case Laws.Raised{h, extra}:
          two_months(unit, rest, parts, 1n+k, two_parts(unit, parts, 1n+k, two_month(t, q, m, h, extra)), q, m)

law part_lo:
  for +unit: Nat
  for +on: Bool
  for +t: Two
  for +sum: Nat
  for +extra: Nat
  for +factor: Nat
  {Laws.part_in(unit, on, lo(t), sum, factor) == lo(two_part(unit, on, t, sum, extra, factor)) : Laws.Ledger}

def part_lo(unit, on, t, sum, extra, factor):
  match on:
    case False{}:
      {==}
    case True{}:
      match t:
        case Two{c, p1, p2, d}:
          {==}

law part_hi:
  for +unit: Nat
  for +on: Bool
  for +t: Two
  for +sum: Nat
  for +extra: Nat
  for +factor: Nat
  {Laws.part_in(unit, on, hi(t), Nat.add(sum, extra), factor) == hi(two_part(unit, on, t, sum, extra, factor)) : Laws.Ledger}

def part_hi(unit, on, t, sum, extra, factor):
  match on:
    case False{}:
      {==}
    case True{}:
      match t:
        case Two{c, p1, p2, d}:
          {==}

law part_behind:
  for +unit: Nat
  for +on: Bool
  for +t: Two
  for +sum: Nat
  for +extra: Nat
  for +factor: Nat
  for +h: {behind(t) == True{} : Bool}
  {behind(two_part(unit, on, t, sum, extra, factor)) == True{} : Bool}

def part_behind(unit, on, t, sum, extra, factor, h):
  match on:
    case False{}:
      h
    case True{}:
      match t:
        case Two{c, +p1, +p2, +d}:
          le_more(p1, p2, factor, Nat.mul(Nat.mul(d, sum), unit), Nat.mul(Nat.mul(d, Nat.add(sum, extra)), unit), h,
            le_mul_r(Nat.mul(d, sum), Nat.mul(d, Nat.add(sum, extra)), unit, le_mul_l(sum, Nat.add(sum, extra), d, N.Nat.le_add_right(sum, sum, extra, N.Nat.le_refl(sum)))))

law parts_lo:
  for +unit: Nat
  for +xs: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  {Laws.parts_in(unit, Laws.lower_parts(xs), k, lo(t)) == lo(two_parts(unit, xs, k, t)) : Laws.Ledger}

def parts_lo(unit, xs, k, t):
  match xs:
    case Nil{}:
      {==}
    case x <> +rest:
      match x:
        case Laws.RaisedPart{+at, +sum, +extra, +factor}:
          %Equal.sym(Laws.Ledger, Laws.part_in(unit, Nat.is_eq(at, k), lo(t), sum, factor), lo(two_part(unit, Nat.is_eq(at, k), t, sum, extra, factor)), part_lo(unit, Nat.is_eq(at, k), t, sum, extra, factor)) : {Laws.parts_in(unit, Laws.lower_parts(rest), k, _) == lo(two_parts(unit, rest, k, two_part(unit, Nat.is_eq(at, k), t, sum, extra, factor))) : Laws.Ledger}
          parts_lo(unit, rest, k, two_part(unit, Nat.is_eq(at, k), t, sum, extra, factor))

law parts_hi:
  for +unit: Nat
  for +xs: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  {Laws.parts_in(unit, Laws.higher_parts(xs), k, hi(t)) == hi(two_parts(unit, xs, k, t)) : Laws.Ledger}

def parts_hi(unit, xs, k, t):
  match xs:
    case Nil{}:
      {==}
    case x <> +rest:
      match x:
        case Laws.RaisedPart{+at, +sum, +extra, +factor}:
          %Equal.sym(Laws.Ledger, Laws.part_in(unit, Nat.is_eq(at, k), hi(t), Nat.add(sum, extra), factor), hi(two_part(unit, Nat.is_eq(at, k), t, sum, extra, factor)), part_hi(unit, Nat.is_eq(at, k), t, sum, extra, factor)) : {Laws.parts_in(unit, Laws.higher_parts(rest), k, _) == hi(two_parts(unit, rest, k, two_part(unit, Nat.is_eq(at, k), t, sum, extra, factor))) : Laws.Ledger}
          parts_hi(unit, rest, k, two_part(unit, Nat.is_eq(at, k), t, sum, extra, factor))

law parts_behind:
  for +unit: Nat
  for +xs: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  for +h: {behind(t) == True{} : Bool}
  {behind(two_parts(unit, xs, k, t)) == True{} : Bool}

def parts_behind(unit, xs, k, t, h):
  match xs:
    case Nil{}:
      h
    case x <> +rest:
      match x:
        case Laws.RaisedPart{+at, +sum, +extra, +factor}:
          parts_behind(unit, rest, k, two_part(unit, Nat.is_eq(at, k), t, sum, extra, factor), part_behind(unit, Nat.is_eq(at, k), t, sum, extra, factor, h))

law month_lo:
  for +t: Two
  for +q: Nat
  for +m: Nat
  for +h: Nat
  for +extra: Nat
  {Laws.month_in(lo(t), q, m, h) == lo(two_month(t, q, m, h, extra)) : Laws.Ledger}

def month_lo(t, q, m, h, extra):
  match t:
    case Two{c, p1, p2, d}:
      {==}

law month_hi:
  for +t: Two
  for +q: Nat
  for +m: Nat
  for +h: Nat
  for +extra: Nat
  {Laws.month_in(hi(t), q, m, Nat.add(h, extra)) == hi(two_month(t, q, m, h, extra)) : Laws.Ledger}

def month_hi(t, q, m, h, extra):
  match t:
    case Two{c, p1, p2, d}:
      {==}

law month_behind:
  for +t: Two
  for +q: Nat
  for +m: Nat
  for +h: Nat
  for +extra: Nat
  for +hb: {behind(t) == True{} : Bool}
  {behind(two_month(t, q, m, h, extra)) == True{} : Bool}

def month_behind(t, q, m, h, extra, hb):
  match t:
    case Two{c, +p1, +p2, +d}:
      le_more(p1, p2, q, Nat.mul(Nat.mul(d, m), h), Nat.mul(Nat.mul(d, m), Nat.add(h, extra)), hb,
        le_mul_l(h, Nat.add(h, extra), Nat.mul(d, m), N.Nat.le_add_right(h, h, extra, N.Nat.le_refl(h))))

law months_lo:
  for +unit: Nat
  for +xs: +List<Laws.Raised>
  for +parts: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  for +q: Nat
  for +m: Nat
  {Laws.months_in(unit, Laws.lower_sums(xs), Laws.lower_parts(parts), k, lo(t), q, m) == lo(two_months(unit, xs, parts, k, t, q, m)) : Laws.Ledger}

def months_lo(unit, xs, parts, k, t, q, m):
  match xs:
    case Nil{}:
      {==}
    case x <> +rest:
      match x:
        case Laws.Raised{+h, +extra}:
          +t1 = two_month(t, q, m, h, extra)
          +t2 = two_parts(unit, parts, 1n+k, t1)
          +step = Equal.trans(Laws.Ledger, Laws.parts_in(unit, Laws.lower_parts(parts), 1n+k, Laws.month_in(lo(t), q, m, h)), Laws.parts_in(unit, Laws.lower_parts(parts), 1n+k, lo(t1)), lo(t2),
            Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.parts_in(unit, Laws.lower_parts(parts), 1n+k, z), Laws.month_in(lo(t), q, m, h), lo(t1), month_lo(t, q, m, h, extra)),
            parts_lo(unit, parts, 1n+k, t1))
          %Equal.sym(Laws.Ledger, Laws.parts_in(unit, Laws.lower_parts(parts), 1n+k, Laws.month_in(lo(t), q, m, h)), lo(t2), step) : {Laws.months_in(unit, Laws.lower_sums(rest), Laws.lower_parts(parts), 1n+k, _, q, m) == lo(two_months(unit, rest, parts, 1n+k, t2, q, m)) : Laws.Ledger}
          months_lo(unit, rest, parts, 1n+k, t2, q, m)

law months_hi:
  for +unit: Nat
  for +xs: +List<Laws.Raised>
  for +parts: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  for +q: Nat
  for +m: Nat
  {Laws.months_in(unit, Laws.higher_sums(xs), Laws.higher_parts(parts), k, hi(t), q, m) == hi(two_months(unit, xs, parts, k, t, q, m)) : Laws.Ledger}

def months_hi(unit, xs, parts, k, t, q, m):
  match xs:
    case Nil{}:
      {==}
    case x <> +rest:
      match x:
        case Laws.Raised{+h, +extra}:
          +t1 = two_month(t, q, m, h, extra)
          +t2 = two_parts(unit, parts, 1n+k, t1)
          +step = Equal.trans(Laws.Ledger, Laws.parts_in(unit, Laws.higher_parts(parts), 1n+k, Laws.month_in(hi(t), q, m, Nat.add(h, extra))), Laws.parts_in(unit, Laws.higher_parts(parts), 1n+k, hi(t1)), hi(t2),
            Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.parts_in(unit, Laws.higher_parts(parts), 1n+k, z), Laws.month_in(hi(t), q, m, Nat.add(h, extra)), hi(t1), month_hi(t, q, m, h, extra)),
            parts_hi(unit, parts, 1n+k, t1))
          %Equal.sym(Laws.Ledger, Laws.parts_in(unit, Laws.higher_parts(parts), 1n+k, Laws.month_in(hi(t), q, m, Nat.add(h, extra))), hi(t2), step) : {Laws.months_in(unit, Laws.higher_sums(rest), Laws.higher_parts(parts), 1n+k, _, q, m) == hi(two_months(unit, rest, parts, 1n+k, t2, q, m)) : Laws.Ledger}
          months_hi(unit, rest, parts, 1n+k, t2, q, m)

law months_behind:
  for +unit: Nat
  for +xs: +List<Laws.Raised>
  for +parts: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  for +q: Nat
  for +m: Nat
  for +hb: {behind(t) == True{} : Bool}
  {behind(two_months(unit, xs, parts, k, t, q, m)) == True{} : Bool}

def months_behind(unit, xs, parts, k, t, q, m, hb):
  match xs:
    case Nil{}:
      hb
    case x <> +rest:
      match x:
        case Laws.Raised{+h, +extra}:
          months_behind(unit, rest, parts, 1n+k, two_parts(unit, parts, 1n+k, two_month(t, q, m, h, extra)), q, m,
            parts_behind(unit, parts, 1n+k, two_month(t, q, m, h, extra), month_behind(t, q, m, h, extra, hb)))

law two_balance:
  for +unit: Nat
  for +t: Two
  for +f: Nat
  for +h: {behind(t) == True{} : Bool}
  {Nat.is_le(Laws.balance(unit, hi(t), f), Laws.balance(unit, lo(t), f)) == True{} : Bool}

def two_balance(unit, t, f, h):
  match t:
    case Two{+c, +p1, +p2, +d}:
      balance_falls(unit, c, p1, p2, d, f, h)

def two_open(+p: Nat) -> Two:
  Two{p, 0n, 0n, 1n}

def raised_blank(n: Nat) -> +List<Laws.Raised>:
  match n:
    case 0n:
      Nil{}
    case 1n+j:
      Laws.Raised{0n, 0n} <> raised_blank(j)

law blank_lo:
  for +n: Nat
  {Laws.lower_sums(raised_blank(n)) == Laws.nothing_paid(n) : +List<Nat>}

def blank_lo(n):
  match n:
    case 0n:
      {==}
    case 1n+j:
      Equal.cong(+List<Nat>, +List<Nat>, z => 0n <> z, Laws.lower_sums(raised_blank(j)), Laws.nothing_paid(j), blank_lo(j))

law blank_hi:
  for +n: Nat
  {Laws.higher_sums(raised_blank(n)) == Laws.nothing_paid(n) : +List<Nat>}

def blank_hi(n):
  match n:
    case 0n:
      {==}
    case 1n+j:
      Equal.cong(+List<Nat>, +List<Nat>, z => 0n <> z, Laws.higher_sums(raised_blank(j)), Laws.nothing_paid(j), blank_hi(j))

def two_first(+unit: Nat, xs: +List<Laws.Raised>, +parts: +List<Laws.RaisedPart>, +k: Nat, t: Two, +fq: Nat, +fd: Nat, +q: Nat, +m: Nat) -> Two:
  match xs:
    case Nil{}:
      t
    case x <> rest:
      two_months(unit, rest, parts, 1n+k, two_months(unit, x <> Nil{}, parts, k, t, fq, fd), q, m)

def one_raised(h: Nat, extra: Nat) -> +List<Laws.Raised>:
  Laws.Raised{h, extra} <> Nil{}

law first_lo:
  for +unit: Nat
  for +xs: +List<Laws.Raised>
  for +parts: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  for +fq: Nat
  for +fd: Nat
  for +q: Nat
  for +m: Nat
  {Laws.first_then_months(unit, Laws.lower_sums(xs), Laws.lower_parts(parts), k, lo(t), fq, fd, q, m) == lo(two_first(unit, xs, parts, k, t, fq, fd, q, m)) : Laws.Ledger}

def first_lo(unit, xs, parts, k, t, fq, fd, q, m):
  match xs:
    case Nil{}:
      {==}
    case x <> +rest:
      match x:
        case Laws.Raised{+h, +extra}:
          +one = one_raised(h, extra)
          +next = two_months(unit, one, parts, k, t, fq, fd)
          +got = Laws.months_in(unit, h <> Nil{}, Laws.lower_parts(parts), k, lo(t), fq, fd)
          Equal.trans(Laws.Ledger, Laws.months_in(unit, Laws.lower_sums(rest), Laws.lower_parts(parts), 1n+k, got, q, m), Laws.months_in(unit, Laws.lower_sums(rest), Laws.lower_parts(parts), 1n+k, lo(next), q, m), lo(two_months(unit, rest, parts, 1n+k, next, q, m)),
            Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, Laws.lower_sums(rest), Laws.lower_parts(parts), 1n+k, z, q, m), got, lo(next), months_lo(unit, one, parts, k, t, fq, fd)),
            months_lo(unit, rest, parts, 1n+k, next, q, m))

law first_hi:
  for +unit: Nat
  for +xs: +List<Laws.Raised>
  for +parts: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  for +fq: Nat
  for +fd: Nat
  for +q: Nat
  for +m: Nat
  {Laws.first_then_months(unit, Laws.higher_sums(xs), Laws.higher_parts(parts), k, hi(t), fq, fd, q, m) == hi(two_first(unit, xs, parts, k, t, fq, fd, q, m)) : Laws.Ledger}

def first_hi(unit, xs, parts, k, t, fq, fd, q, m):
  match xs:
    case Nil{}:
      {==}
    case x <> +rest:
      match x:
        case Laws.Raised{+h, +extra}:
          +one = one_raised(h, extra)
          +next = two_months(unit, one, parts, k, t, fq, fd)
          +got = Laws.months_in(unit, Nat.add(h, extra) <> Nil{}, Laws.higher_parts(parts), k, hi(t), fq, fd)
          Equal.trans(Laws.Ledger, Laws.months_in(unit, Laws.higher_sums(rest), Laws.higher_parts(parts), 1n+k, got, q, m), Laws.months_in(unit, Laws.higher_sums(rest), Laws.higher_parts(parts), 1n+k, hi(next), q, m), hi(two_months(unit, rest, parts, 1n+k, next, q, m)),
            Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, Laws.higher_sums(rest), Laws.higher_parts(parts), 1n+k, z, q, m), got, hi(next), months_hi(unit, one, parts, k, t, fq, fd)),
            months_hi(unit, rest, parts, 1n+k, next, q, m))

law first_behind:
  for +unit: Nat
  for +xs: +List<Laws.Raised>
  for +parts: +List<Laws.RaisedPart>
  for +k: Nat
  for +t: Two
  for +fq: Nat
  for +fd: Nat
  for +q: Nat
  for +m: Nat
  for +hb: {behind(t) == True{} : Bool}
  {behind(two_first(unit, xs, parts, k, t, fq, fd, q, m)) == True{} : Bool}

def first_behind(unit, xs, parts, k, t, fq, fd, q, m, hb):
  match xs:
    case Nil{}:
      hb
    case +x <> +rest:
      months_behind(unit, rest, parts, 1n+k, two_months(unit, x <> Nil{}, parts, k, t, fq, fd), q, m,
        months_behind(unit, x <> Nil{}, parts, k, t, fq, fd, hb))

def Laws.repaying_more_never_leaves_more_owed(p, q, d, empty, fq, fd, instalments, parts, f, unit):
  +t0 = two_open(p)
  +t1 = two_parts(unit, parts, 0n, t0)
  +blank = raised_blank(empty)
  +t2 = two_months(unit, blank, parts, 0n, t1, q, d)
  +t3 = two_first(unit, instalments, parts, empty, t2, fq, fd, q, d)
  +low = Laws.account(unit, p, empty, fq, fd, Laws.lower_sums(instalments), Laws.lower_parts(parts), q, d)
  +high = Laws.account(unit, p, empty, fq, fd, Laws.higher_sums(instalments), Laws.higher_parts(parts), q, d)
  +blo = Laws.months_in(unit, Laws.nothing_paid(empty), Laws.lower_parts(parts), 0n, Laws.parts_in(unit, Laws.lower_parts(parts), 0n, lo(t0)), q, d)
  +bhi = Laws.months_in(unit, Laws.nothing_paid(empty), Laws.higher_parts(parts), 0n, Laws.parts_in(unit, Laws.higher_parts(parts), 0n, hi(t0)), q, d)
  +eblo = eq_trans3(Laws.Ledger, blo, Laws.months_in(unit, Laws.nothing_paid(empty), Laws.lower_parts(parts), 0n, lo(t1), q, d), Laws.months_in(unit, Laws.lower_sums(blank), Laws.lower_parts(parts), 0n, lo(t1), q, d), lo(t2),
    Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, Laws.nothing_paid(empty), Laws.lower_parts(parts), 0n, z, q, d), Laws.parts_in(unit, Laws.lower_parts(parts), 0n, lo(t0)), lo(t1), parts_lo(unit, parts, 0n, t0)),
    Equal.cong(+List<Nat>, Laws.Ledger, z => Laws.months_in(unit, z, Laws.lower_parts(parts), 0n, lo(t1), q, d), Laws.nothing_paid(empty), Laws.lower_sums(blank), Equal.sym(+List<Nat>, Laws.lower_sums(blank), Laws.nothing_paid(empty), blank_lo(empty))),
    months_lo(unit, blank, parts, 0n, t1, q, d))
  +ebhi = eq_trans3(Laws.Ledger, bhi, Laws.months_in(unit, Laws.nothing_paid(empty), Laws.higher_parts(parts), 0n, hi(t1), q, d), Laws.months_in(unit, Laws.higher_sums(blank), Laws.higher_parts(parts), 0n, hi(t1), q, d), hi(t2),
    Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, Laws.nothing_paid(empty), Laws.higher_parts(parts), 0n, z, q, d), Laws.parts_in(unit, Laws.higher_parts(parts), 0n, hi(t0)), hi(t1), parts_hi(unit, parts, 0n, t0)),
    Equal.cong(+List<Nat>, Laws.Ledger, z => Laws.months_in(unit, z, Laws.higher_parts(parts), 0n, hi(t1), q, d), Laws.nothing_paid(empty), Laws.higher_sums(blank), Equal.sym(+List<Nat>, Laws.higher_sums(blank), Laws.nothing_paid(empty), blank_hi(empty))),
    months_hi(unit, blank, parts, 0n, t1, q, d))
  +elo = Equal.trans(Laws.Ledger, low, Laws.first_then_months(unit, Laws.lower_sums(instalments), Laws.lower_parts(parts), empty, lo(t2), fq, fd, q, d), lo(t3),
    Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.first_then_months(unit, Laws.lower_sums(instalments), Laws.lower_parts(parts), empty, z, fq, fd, q, d), blo, lo(t2), eblo),
    first_lo(unit, instalments, parts, empty, t2, fq, fd, q, d))
  +ehi = Equal.trans(Laws.Ledger, high, Laws.first_then_months(unit, Laws.higher_sums(instalments), Laws.higher_parts(parts), empty, hi(t2), fq, fd, q, d), hi(t3),
    Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.first_then_months(unit, Laws.higher_sums(instalments), Laws.higher_parts(parts), empty, z, fq, fd, q, d), bhi, hi(t2), ebhi),
    first_hi(unit, instalments, parts, empty, t2, fq, fd, q, d))
  +behind2 = months_behind(unit, blank, parts, 0n, t1, q, d, parts_behind(unit, parts, 0n, t0, {==}))
  %Equal.sym(Laws.Ledger, high, hi(t3), ehi) : {Nat.is_le(Laws.balance(unit, _, f), Laws.balance(unit, low, f)) == True{} : Bool}
  %Equal.sym(Laws.Ledger, low, lo(t3), elo) : {Nat.is_le(Laws.balance(unit, hi(t3), f), Laws.balance(unit, _, f)) == True{} : Bool}
  two_balance(unit, t3, f, first_behind(unit, instalments, parts, empty, t2, fq, fd, q, d, behind2))

# No interest
# -----------

def opening_flat(+p: Nat) -> Laws.Ledger:
  Laws.Ledger{Nat.mul(p, 1n), Nat.mul(0n, 1n), 1n}

def flat_ledger(+p: Nat, +total: Nat, +dn: Nat) -> Laws.Ledger:
  Laws.Ledger{Nat.mul(p, dn), Nat.mul(total, dn), dn}

def flat_den(amounts: +List<Nat>, d: Nat, +m: Nat) -> Nat:
  match amounts:
    case Nil{}:
      d
    case h <> rest:
      flat_den(rest, Nat.mul(d, m), m)

law flat_month:
  for +p: Nat
  for +s: Nat
  for +d: Nat
  for +m: Nat
  for +h: Nat
  {Laws.month_in(Laws.Ledger{Nat.mul(p, d), Nat.mul(s, d), d}, m, m, h) == Laws.Ledger{Nat.mul(p, Nat.mul(d, m)), Nat.mul(Nat.add(s, h), Nat.mul(d, m)), Nat.mul(d, m)} : Laws.Ledger}

def flat_month(p, s, d, m, h):
  +dm = Nat.mul(d, m)
  ledger_same(Nat.mul(Nat.mul(p, d), m), Nat.add(Nat.mul(Nat.mul(s, d), m), Nat.mul(dm, h)), dm, Nat.mul(p, dm), Nat.mul(Nat.add(s, h), dm), dm,
    Equal.sym(Nat, Nat.mul(p, dm), Nat.mul(Nat.mul(p, d), m), N.Nat.mul_assoc(p, d, m)),
    eq_trans3(Nat, Nat.add(Nat.mul(Nat.mul(s, d), m), Nat.mul(dm, h)), Nat.add(Nat.mul(s, dm), Nat.mul(dm, h)), Nat.add(Nat.mul(s, dm), Nat.mul(h, dm)), Nat.mul(Nat.add(s, h), dm),
      Equal.cong(Nat, Nat, z => Nat.add(z, Nat.mul(dm, h)), Nat.mul(Nat.mul(s, d), m), Nat.mul(s, dm), Equal.sym(Nat, Nat.mul(s, dm), Nat.mul(Nat.mul(s, d), m), N.Nat.mul_assoc(s, d, m))),
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(s, dm), z), Nat.mul(dm, h), Nat.mul(h, dm), N.Nat.mul_comm(dm, h)),
      Equal.sym(Nat, Nat.mul(Nat.add(s, h), dm), Nat.add(Nat.mul(s, dm), Nat.mul(h, dm)), N.Nat.mul_add_r(s, h, dm))),
    {==})

law flat:
  for +unit: Nat
  for +amounts: +List<Nat>
  for +k: Nat
  for +p: Nat
  for +s: Nat
  for +d: Nat
  for +m: Nat
  {Laws.months_in(unit, amounts, Nil{}, k, Laws.Ledger{Nat.mul(p, d), Nat.mul(s, d), d}, m, m) == Laws.Ledger{Nat.mul(p, flat_den(amounts, d, m)), Nat.mul(Nat.add(s, Laws.all_of_them(amounts)), flat_den(amounts, d, m)), flat_den(amounts, d, m)} : Laws.Ledger}

def flat(unit, amounts, k, p, s, d, m):
  match amounts:
    case Nil{}:
      %Equal.sym(Nat, Nat.add(s, 0n), s, N.Nat.add_zero_r(s)) : {Laws.Ledger{Nat.mul(p, d), Nat.mul(s, d), d} == Laws.Ledger{Nat.mul(p, d), Nat.mul(_, d), d} : Laws.Ledger}
      {==}
    case +h <> +rest:
      +dm = Nat.mul(d, m)
      +dn = flat_den(rest, dm, m)
      %Equal.sym(Laws.Ledger, Laws.month_in(Laws.Ledger{Nat.mul(p, d), Nat.mul(s, d), d}, m, m, h), Laws.Ledger{Nat.mul(p, dm), Nat.mul(Nat.add(s, h), dm), dm}, flat_month(p, s, d, m, h)) : {Laws.months_in(unit, rest, Nil{}, 1n+k, _, m, m) == Laws.Ledger{Nat.mul(p, dn), Nat.mul(Nat.add(s, Nat.add(h, Laws.all_of_them(rest))), dn), dn} : Laws.Ledger}
      %N.Nat.add_assoc(s, h, Laws.all_of_them(rest)) : {Laws.months_in(unit, rest, Nil{}, 1n+k, Laws.Ledger{Nat.mul(p, dm), Nat.mul(Nat.add(s, h), dm), dm}, m, m) == Laws.Ledger{Nat.mul(p, dn), Nat.mul(_, dn), dn} : Laws.Ledger}
      flat(unit, rest, 1n+k, p, Nat.add(s, h), dm, m)

law flat_positive:
  for +amounts: +List<Nat>
  for +d: Nat
  for +m: Nat
  for +hm: {Nat.is_le(1n, m) == True{} : Bool}
  for +hd: {Nat.is_le(1n, d) == True{} : Bool}
  {Nat.is_le(1n, flat_den(amounts, d, m)) == True{} : Bool}

def flat_positive(amounts, d, m, hm, hd):
  match amounts:
    case Nil{}:
      hd
    case +h <> +rest:
      flat_positive(rest, Nat.mul(d, m), m, hm, mul_pos(d, m, hd, hm))

law flat_close:
  for +p: Nat
  for +t: Nat
  for +w: Nat
  for +hw: {Nat.is_le(1n, w) == True{} : Bool}
  {Nat.div(Nat.sub(Nat.add(Nat.mul(p, Nat.add(w, w)), w), Nat.mul(t, Nat.add(w, w))), Nat.add(w, w)) == Nat.sub(p, t) : Nat}

def flat_close(p, t, w, hw):
  match w:
    case 0n:
      Empty.absurd({Nat.div(Nat.sub(Nat.add(Nat.mul(p, Nat.add(0n, 0n)), 0n), Nat.mul(t, Nat.add(0n, 0n))), Nat.add(0n, 0n)) == Nat.sub(p, t) : Nat}, N.Bool.false_is_not_true(hw))
    case 1n+v:
      +dp = Nat.add(v, 1n+v)
      +n1 = Nat.add(Nat.mul(p, 1n+dp), Nat.add(1n, v))
      +n2 = Nat.mul(t, 1n+dp)
      Equal.sym(Nat, Nat.sub(p, t), Nat.div(Nat.sub(n1, n2), 1n+dp),
        peel(n1, n2, p, t, Nat.add(1n, v), dp, N.Nat.le_add_left(1n+v, v, 1n+v, N.Nat.le_refl(1n+v)),
          N.Ac.same([Nat.mul(p, 1n+dp), Nat.add(1n, v), Nat.mul(t, 1n+dp)],
            N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.At{2n}},
            N.Plus{N.Plus{N.At{2n}, N.At{0n}}, N.At{1n}},
            {==})))

law flat_side:
  for +x: Nat
  for +d: Nat
  for +bil: Nat
  {Nat.mul(Nat.mul(x, d), Nat.mul(2n, bil)) == Nat.mul(x, Nat.add(Nat.mul(d, bil), Nat.mul(d, bil))) : Nat}

def flat_side(x, d, bil):
  +two = Nat.mul(2n, bil)
  eq_trans3(Nat, Nat.mul(Nat.mul(x, d), two), Nat.mul(x, Nat.mul(d, two)), Nat.mul(x, Nat.mul(d, Nat.add(bil, bil))), Nat.mul(x, Nat.add(Nat.mul(d, bil), Nat.mul(d, bil))),
    Equal.sym(Nat, Nat.mul(x, Nat.mul(d, two)), Nat.mul(Nat.mul(x, d), two), N.Nat.mul_assoc(x, d, two)),
    Equal.cong(Nat, Nat, z => Nat.mul(x, Nat.mul(d, Nat.add(bil, z))), Nat.add(bil, 0n), bil, N.Nat.add_zero_r(bil)),
    Equal.cong(Nat, Nat, z => Nat.mul(x, z), Nat.mul(d, Nat.add(bil, bil)), Nat.add(Nat.mul(d, bil), Nat.mul(d, bil)), N.Nat.mul_add_l(d, bil, bil)))

law flat_balance:
  for +p: Nat
  for +t: Nat
  for +d: Nat
  for +bil: Nat
  for +hb: {Nat.is_le(1n, bil) == True{} : Bool}
  for +hd: {Nat.is_le(1n, d) == True{} : Bool}
  {Nat.div(Nat.sub(Nat.add(Nat.mul(Nat.mul(p, d), Nat.mul(2n, bil)), Nat.mul(d, bil)), Nat.mul(Nat.mul(t, d), Nat.mul(2n, bil))), Nat.add(Nat.mul(d, bil), Nat.mul(d, bil))) == Nat.sub(p, t) : Nat}

def flat_balance(p, t, d, bil, hb, hd):
  +w = Nat.mul(d, bil)
  %Equal.sym(Nat, Nat.mul(Nat.mul(p, d), Nat.mul(2n, bil)), Nat.mul(p, Nat.add(w, w)), flat_side(p, d, bil)) : {Nat.div(Nat.sub(Nat.add(_, w), Nat.mul(Nat.mul(t, d), Nat.mul(2n, bil))), Nat.add(w, w)) == Nat.sub(p, t) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(t, d), Nat.mul(2n, bil)), Nat.mul(t, Nat.add(w, w)), flat_side(t, d, bil)) : {Nat.div(Nat.sub(Nat.add(Nat.mul(p, Nat.add(w, w)), w), _), Nat.add(w, w)) == Nat.sub(p, t) : Nat}
  flat_close(p, t, w, mul_pos(d, bil, hd, hb))

law all_blank:
  for +n: Nat
  {Laws.all_of_them(Laws.nothing_paid(n)) == 0n : Nat}

def all_blank(n):
  match n:
    case 0n:
      {==}
    case 1n+j:
      all_blank(j)

# With no interest, from a ledger of nothing repaid over a divisor dn: the first step over fd,
# then each month over d.
law flat_first:
  for +unit: Nat
  for +amounts: +List<Nat>
  for +k: Nat
  for +p: Nat
  for +dn: Nat
  for +fd: Nat
  for +d: Nat
  for +bil: Nat
  for +hn: {Nat.is_le(1n, dn) == True{} : Bool}
  for +hf: {Nat.is_le(1n, fd) == True{} : Bool}
  for +hd: {Nat.is_le(1n, d) == True{} : Bool}
  for +hb: {Nat.is_le(1n, bil) == True{} : Bool}
  {Laws.balance(bil, Laws.first_then_months(unit, amounts, Nil{}, k, Laws.Ledger{Nat.mul(p, dn), Nat.mul(0n, dn), dn}, fd, fd, d, d), bil) == Nat.sub(p, Laws.all_of_them(amounts)) : Nat}

def flat_first(unit, amounts, k, p, dn, fd, d, bil, hn, hf, hd, hb):
  match amounts:
    case Nil{}:
      flat_balance(p, 0n, dn, bil, hb, hn)
    case +h <> +rest:
      +one = Nat.mul(dn, fd)
      +start = flat_ledger(p, 0n, dn)
      +after = Laws.months_in(unit, h <> Nil{}, Nil{}, k, start, fd, fd)
      +s = Nat.add(h, 0n)
      +stepped = flat_ledger(p, s, one)
      +e1 = flat(unit, h <> Nil{}, k, p, 0n, dn, fd)
      +last = flat_den(rest, one, d)
      +total = Laws.all_of_them(h <> rest)
      +es = Equal.cong(Nat, Nat, z => Nat.add(z, Laws.all_of_them(rest)), s, h, N.Nat.add_zero_r(h))
      +done = flat_ledger(p, total, last)
      +e2 = Equal.trans(Laws.Ledger, Laws.months_in(unit, rest, Nil{}, 1n+k, stepped, d, d), Laws.Ledger{Nat.mul(p, last), Nat.mul(Nat.add(s, Laws.all_of_them(rest)), last), last}, done,
        flat(unit, rest, 1n+k, p, s, one, d),
        Equal.cong(Nat, Laws.Ledger, z => Laws.Ledger{Nat.mul(p, last), Nat.mul(z, last), last}, Nat.add(s, Laws.all_of_them(rest)), total, es))
      +e3 = Equal.trans(Laws.Ledger, Laws.months_in(unit, rest, Nil{}, 1n+k, after, d, d), Laws.months_in(unit, rest, Nil{}, 1n+k, stepped, d, d), done,
        Equal.cong(Laws.Ledger, Laws.Ledger, z => Laws.months_in(unit, rest, Nil{}, 1n+k, z, d, d), after, stepped, e1),
        e2)
      %Equal.sym(Laws.Ledger, Laws.months_in(unit, rest, Nil{}, 1n+k, after, d, d), done, e3) : {Laws.balance(bil, _, bil) == Nat.sub(p, total) : Nat}
      flat_balance(p, total, last, bil, hb, flat_positive(rest, one, d, hd, mul_pos(dn, fd, hn, hf)))

def Laws.with_no_interest_the_balance_is_the_credit_less_what_was_repaid(p, d, empty, fd, amounts, unit, some_months, some_first, some_unit):
  +blank = Laws.nothing_paid(empty)
  +dn = flat_den(blank, 1n, d)
  +start = opening_flat(p)
  +ep = Equal.sym(Nat, Nat.mul(p, 1n), p,
    Equal.trans(Nat, Nat.mul(p, 1n), Nat.mul(1n, p), p, N.Nat.mul_comm(p, 1n), N.Nat.add_zero_r(p)))
  +from = Laws.months_in(unit, blank, Nil{}, 0n, Laws.Ledger{p, 0n, 1n}, d, d)
  +flatted = flat_ledger(p, 0n, dn)
  +el = eq_trans3(Laws.Ledger, from, Laws.months_in(unit, blank, Nil{}, 0n, start, d, d), Laws.Ledger{Nat.mul(p, dn), Nat.mul(Laws.all_of_them(blank), dn), dn}, flatted,
    Equal.cong(Nat, Laws.Ledger, z => Laws.months_in(unit, blank, Nil{}, 0n, Laws.Ledger{z, 0n, 1n}, d, d), p, Nat.mul(p, 1n), ep),
    flat(unit, blank, 0n, p, 0n, 1n, d),
    Equal.cong(Nat, Laws.Ledger, z => Laws.Ledger{Nat.mul(p, dn), Nat.mul(z, dn), dn}, Laws.all_of_them(blank), 0n, all_blank(empty)))
  %Equal.sym(Laws.Ledger, from, flatted, el) : {Laws.balance(unit, Laws.first_then_months(unit, amounts, Nil{}, empty, _, fd, fd, d, d), unit) == Nat.sub(p, Laws.all_of_them(amounts)) : Nat}
  flat_first(unit, amounts, empty, p, dn, fd, d, unit, flat_positive(blank, 1n, d, some_months, {==}), some_first, some_months, some_unit)

# Working the contract again
# --------------------------

law add_cong:
  for +a: Nat
  for +a2: Nat
  for +b: Nat
  for +b2: Nat
  for +ea: {a == a2 : Nat}
  for +eb: {b == b2 : Nat}
  {Nat.add(a, b) == Nat.add(a2, b2) : Nat}

def add_cong(a, a2, b, b2, ea, eb):
  Equal.trans(Nat, Nat.add(a, b), Nat.add(a2, b), Nat.add(a2, b2),
    Equal.cong(Nat, Nat, z => Nat.add(z, b), a, a2, ea),
    Equal.cong(Nat, Nat, z => Nat.add(a2, z), b, b2, eb))

# The two ways of building the same sum of powers.
law tn_flip:
  for +q: Nat
  for +d: Nat
  for +k: Nat
  {Nat.add(Nat.mul(Laws.tn(q, d, k), q), Laws.qpow(d, k)) == Nat.add(Nat.mul(Laws.tn(q, d, k), d), Laws.qpow(q, k)) : Nat}

def tn_flip(q, d, k):
  match k:
    case 0n:
      {==}
    case 1n+j:
      +a = Laws.tn(q, d, j)
      +qq = Laws.qpow(q, j)
      +dj = Laws.qpow(d, j)
      +t0 = Nat.mul(Nat.mul(a, q), d)
      +t1 = Nat.mul(qq, q)
      +t2 = Nat.mul(dj, d)
      +ih = tn_flip(q, d, j)
      +swap = eq_trans3(Nat, Nat.mul(Nat.mul(a, d), q), Nat.mul(a, Nat.mul(d, q)), Nat.mul(a, Nat.mul(q, d)), t0,
        Equal.sym(Nat, Nat.mul(a, Nat.mul(d, q)), Nat.mul(Nat.mul(a, d), q), N.Nat.mul_assoc(a, d, q)),
        Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(d, q), Nat.mul(q, d), N.Nat.mul_comm(d, q)),
        N.Nat.mul_assoc(a, q, d))
      +left = eq_trans3(Nat, Nat.add(Nat.mul(Nat.add(Nat.mul(a, d), qq), q), t2), Nat.add(Nat.add(Nat.mul(Nat.mul(a, d), q), t1), t2), Nat.add(Nat.add(t0, t1), t2), Nat.add(Nat.add(t0, t2), t1),
        Equal.cong(Nat, Nat, z => Nat.add(z, t2), Nat.mul(Nat.add(Nat.mul(a, d), qq), q), Nat.add(Nat.mul(Nat.mul(a, d), q), t1), N.Nat.mul_add_r(Nat.mul(a, d), qq, q)),
        Equal.cong(Nat, Nat, z => Nat.add(Nat.add(z, t1), t2), Nat.mul(Nat.mul(a, d), q), t0, swap),
        N.Ac.same([t0, t1, t2], N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.At{2n}}, N.Plus{N.Plus{N.At{0n}, N.At{2n}}, N.At{1n}}, {==}))
      +right = eq_trans3(Nat, Nat.add(Nat.mul(Nat.add(Nat.mul(a, d), qq), d), t1), Nat.add(Nat.mul(Nat.add(Nat.mul(a, q), dj), d), t1), Nat.add(Nat.add(t0, t2), t1), Nat.add(Nat.add(t0, t2), t1),
        Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(z, d), t1), Nat.add(Nat.mul(a, d), qq), Nat.add(Nat.mul(a, q), dj), Equal.sym(Nat, Nat.add(Nat.mul(a, q), dj), Nat.add(Nat.mul(a, d), qq), ih)),
        Equal.cong(Nat, Nat, z => Nat.add(z, t1), Nat.mul(Nat.add(Nat.mul(a, q), dj), d), Nat.add(t0, t2), N.Nat.mul_add_r(Nat.mul(a, q), dj, d)),
        {==})
      Equal.trans(Nat, Nat.add(Nat.mul(Nat.add(Nat.mul(a, d), qq), q), t2), Nat.add(Nat.add(t0, t2), t1), Nat.add(Nat.mul(Nat.add(Nat.mul(a, d), qq), d), t1),
        left,
        Equal.sym(Nat, Nat.add(Nat.mul(Nat.add(Nat.mul(a, d), qq), d), t1), Nat.add(Nat.add(t0, t2), t1), right))

# One more row on the sum the model keeps.
law ones_step:
  for +q: Nat
  for +d: Nat
  for +k: Nat
  {Nat.add(Nat.mul(Nat.mul(d, Laws.tn(q, d, k)), q), Nat.mul(Laws.qpow(d, k), d)) == Nat.mul(d, Laws.tn(q, d, 1n+k)) : Nat}

def ones_step(q, d, k):
  +a = Laws.tn(q, d, k)
  +dj = Laws.qpow(d, k)
  +qq = Laws.qpow(q, k)
  +one = eq_trans3(Nat, Nat.mul(Nat.mul(d, a), q), Nat.mul(d, Nat.mul(a, q)), Nat.mul(d, Nat.mul(a, q)), Nat.mul(d, Nat.mul(a, q)),
    Equal.sym(Nat, Nat.mul(d, Nat.mul(a, q)), Nat.mul(Nat.mul(d, a), q), N.Nat.mul_assoc(d, a, q)),
    {==},
    {==})
  +two = Equal.trans(Nat, Nat.add(Nat.mul(Nat.mul(d, a), q), Nat.mul(dj, d)), Nat.add(Nat.mul(d, Nat.mul(a, q)), Nat.mul(d, dj)), Nat.mul(d, Nat.add(Nat.mul(a, q), dj)),
    add_cong(Nat.mul(Nat.mul(d, a), q), Nat.mul(d, Nat.mul(a, q)), Nat.mul(dj, d), Nat.mul(d, dj), one, N.Nat.mul_comm(dj, d)),
    Equal.sym(Nat, Nat.mul(d, Nat.add(Nat.mul(a, q), dj)), Nat.add(Nat.mul(d, Nat.mul(a, q)), Nat.mul(d, dj)), N.Nat.mul_add_l(d, Nat.mul(a, q), dj)))
  Equal.trans(Nat, Nat.add(Nat.mul(Nat.mul(d, a), q), Nat.mul(dj, d)), Nat.mul(d, Nat.add(Nat.mul(a, q), dj)), Nat.mul(d, Nat.add(Nat.mul(a, d), qq)),
    two,
    Equal.cong(Nat, Nat, z => Nat.mul(d, z), Nat.add(Nat.mul(a, q), dj), Nat.add(Nat.mul(a, d), qq), tn_flip(q, d, k)))

law bank_close:
  for +p: Nat
  for +dp: Nat
  for +x: Nat
  for +bits: Nat
  for +bp: Nat
  for +kk: Nat
  for +power: +List<Nat>
  for +ones: +List<Nat>
  for +held: +List<Nat>
  for +hp: {Laws.val(power, 1n+(1n+bp)) == Laws.qpow(Nat.add(1n+dp, x), 1n+kk) : Nat}
  for +ho: {Laws.val(ones, 1n+(1n+bp)) == Nat.mul(1n+dp, Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+kk)) : Nat}
  for +hh: {Laws.val(held, 1n+(1n+bp)) == 0n : Nat}
  for +so: {Laws.small(ones, 1n+bp) == True{} : Bool}
  for +sh: {Laws.small(held, 1n+bp) == True{} : Bool}
  {M.level_if(M.no_more(held, M.muladd(power, p, Nil{}, 0n, 1n+(1n+bp))), bits, p, power, ones, held, 1n+(1n+bp)) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+kk)), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+kk)) : M.Opt}

def bank_close(p, dp, x, bits, bp, kk, power, ones, held, hp, ho, hh, so, sh):
  +b = Nat.add(2n, bp)
  +q = Nat.add(1n+dp, x)
  +d = Nat.add(1n, dp)
  +t = Laws.tn(q, d, 1n+kk)
  +w = Nat.mul(t, d)
  +mp = M.muladd(power, p, Nil{}, 0n, b)
  +test = Equal.trans(Bool, M.no_more(held, mp), Nat.is_le(Laws.val(held, b), Laws.val(mp, b)), True{},
    Equal.cong(Cmp, Bool, z => Cmp.is_le(z), M.cmp(held, mp), Nat.cmp(Laws.val(held, b), Laws.val(mp, b)), cmp_val(held, mp, bp, sh, muladd_small(power, p, Nil{}, 0n, bp))),
    Equal.trans(Bool, Nat.is_le(Laws.val(held, b), Laws.val(mp, b)), Nat.is_le(0n, Laws.val(mp, b)), True{},
      Equal.cong(Nat, Bool, z => Nat.is_le(z, Laws.val(mp, b)), Laws.val(held, b), 0n, hh),
      N.Nat.zero_le(Laws.val(mp, b))))
  +fl = M.muladd(held, 2n, Nil{}, 0n, b)
  +nl = M.muladd(power, Nat.mul(2n, p), ones, 0n, b)
  +q1 = Laws.qpow(q, 1n+kk)
  +hw = mul_pos(t, d, tn_pos(q, d, kk, N.Nat.zero_le(Nat.add(dp, x))), N.Nat.zero_le(dp))
  +up = Nat.sub(w, 1n)
  +eu = succ_of(w, hw)
  +es = Equal.trans(Nat, Laws.val(ones, b), Nat.mul(d, t), w, ho, N.Nat.mul_comm(d, t))
  +hU = Equal.trans(Nat, Laws.val(ones, b), w, 1n+up, es, eu)
  +en = Equal.trans(Nat, Laws.val(nl, b), Nat.add(Nat.mul(Laws.val(power, b), Nat.mul(2n, p)), Laws.val(ones, b)), Nat.add(Nat.mul(q1, Nat.mul(2n, p)), w),
    plus_val(power, Nat.mul(2n, p), ones, bp),
    add_cong(Nat.mul(Laws.val(power, b), Nat.mul(2n, p)), Nat.mul(q1, Nat.mul(2n, p)), Laws.val(ones, b), w,
      Equal.cong(Nat, Nat, z => Nat.mul(z, Nat.mul(2n, p)), Laws.val(power, b), q1, hp),
      es))
  +ef = Equal.trans(Nat, Laws.val(fl, b), Nat.mul(Laws.val(held, b), 2n), 0n,
    times_val(held, 2n, bp),
    Equal.cong(Nat, Nat, z => Nat.mul(z, 2n), Laws.val(held, b), 0n, hh))
  +top = Nat.add(Nat.mul(q1, Nat.mul(2n, p)), w)
  +ans = Nat.div(top, Nat.mul(w, 2n))
  +half = Equal.trans(Nat, 1n+(1n+Nat.mul(up, 2n)), Nat.mul(1n+up, 2n), Nat.mul(w, 2n),
    {==},
    Equal.cong(Nat, Nat, z => Nat.mul(z, 2n), 1n+up, w, Equal.sym(Nat, w, 1n+up, eu)))
  +hq = eq_trans3(Nat, Nat.div(Nat.sub(Laws.val(nl, b), Laws.val(fl, b)), 1n+(1n+Nat.mul(up, 2n))), Nat.div(Nat.sub(top, 0n), 1n+(1n+Nat.mul(up, 2n))), Nat.div(top, 1n+(1n+Nat.mul(up, 2n))), ans,
    Equal.cong(Nat, Nat, z => Nat.div(z, 1n+(1n+Nat.mul(up, 2n))), Nat.sub(Laws.val(nl, b), Laws.val(fl, b)), Nat.sub(top, 0n),
      Equal.trans(Nat, Nat.sub(Laws.val(nl, b), Laws.val(fl, b)), Nat.sub(top, Laws.val(fl, b)), Nat.sub(top, 0n),
        Equal.cong(Nat, Nat, z => Nat.sub(z, Laws.val(fl, b)), Laws.val(nl, b), top, en),
        Equal.cong(Nat, Nat, z => Nat.sub(top, z), Laws.val(fl, b), 0n, ef))),
    Equal.cong(Nat, Nat, z => Nat.div(z, 1n+(1n+Nat.mul(up, 2n))), Nat.sub(top, 0n), top, N.Nat.sub_zero(top)),
    Equal.cong(Nat, Nat, z => Nat.div(top, z), 1n+(1n+Nat.mul(up, 2n)), Nat.mul(w, 2n), half))
  %Equal.sym(Bool, M.no_more(held, mp), True{}, test) : {M.level_if(_, bits, p, power, ones, held, b) == Laws.unless_over(Nat.is_le(M.pow2(bits), ans), ans) : M.Opt}
  bounded_val(ones, fl, nl, bits, bp, up, ans, so, muladd_small(power, Nat.mul(2n, p), ones, 0n, bp), hU, hq)

# The bank over rows with no balloon, from kk rows already in.
def unit_list() -> +List<Nat>:
  1n <> Nil{}

law bank_all:
  for +rows: +List<M.Row>
  for +p: Nat
  for +dp: Nat
  for +x: Nat
  for +bits: Nat
  for +bp: Nat
  for +kk: Nat
  for +power: +List<Nat>
  for +dpow: +List<Nat>
  for +ones: +List<Nat>
  for +held: +List<Nat>
  for +hp: {Laws.val(power, 1n+(1n+bp)) == Laws.qpow(Nat.add(1n+dp, x), 1n+kk) : Nat}
  for +hd: {Laws.val(dpow, 1n+(1n+bp)) == Laws.qpow(1n+dp, 1n+kk) : Nat}
  for +ho: {Laws.val(ones, 1n+(1n+bp)) == Nat.mul(1n+dp, Laws.tn(Nat.add(1n+dp, x), 1n+dp, 1n+kk)) : Nat}
  for +hh: {Laws.val(held, 1n+(1n+bp)) == 0n : Nat}
  for +so: {Laws.small(ones, 1n+bp) == True{} : Bool}
  for +sh: {Laws.small(held, 1n+bp) == True{} : Bool}
  for +plain: {Laws.no_balloon(rows) == True{} : Bool}
  {M.level_from(M.bank(rows, M.Bank{power, dpow, ones, held}, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp)), bits, p, 1n+(1n+bp)) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+Nat.add(kk, Laws.how_many(rows)))), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+Nat.add(kk, Laws.how_many(rows)))) : M.Opt}

def bank_all(rows, p, dp, x, bits, bp, kk, power, dpow, ones, held, hp, hd, ho, hh, so, sh, plain):
  match rows:
    case Nil{}:
      %Equal.sym(Nat, Nat.add(kk, 0n), kk, N.Nat.add_zero_r(kk)) : {M.level_from(M.Bank{power, dpow, ones, held}, bits, p, 1n+(1n+bp)) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+_)), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+_)) : M.Opt}
      bank_close(p, dp, x, bits, bp, kk, power, ones, held, hp, ho, hh, so, sh)
    case row <> +rest:
      match row:
        case M.Row{due, pence, fixed, paid, gb, ge}:
          match fixed:
            case 1n+f:
              Empty.absurd({M.level_from(M.bank(M.Row{due, pence, 1n+f, paid, gb, ge} <> rest, M.Bank{power, dpow, ones, held}, Nat.add(1n+dp, x), 1n+dp, 1n+(1n+bp)), bits, p, 1n+(1n+bp)) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+Nat.add(kk, 1n+Laws.how_many(rest)))), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+Nat.add(kk, 1n+Laws.how_many(rest)))) : M.Opt}, N.Bool.false_is_not_true(N.Bool.and_l(Bool.and(False{}, Nat.is_lt(0n, pence)), Laws.no_balloon(rest), plain)))
            case 0n:
              +b = Nat.add(2n, bp)
              +q = Nat.add(1n+dp, x)
              +d = Nat.add(1n, dp)
              +turns = Nat.is_lt(0n, pence)
              +hturn = N.Bool.and_r(True{}, turns, N.Bool.and_l(Bool.and(True{}, turns), Laws.no_balloon(rest), plain))
              +restp = N.Bool.and_r(Bool.and(True{}, turns), Laws.no_balloon(rest), plain)
              +next = M.muladd(dpow, d, Nil{}, 0n, b)
              +power2 = M.muladd(power, q, Nil{}, 0n, b)
              +ones2 = M.muladd(ones, q, next, 0n, b)
              +inner = M.muladd(next, 0n, Nil{}, 0n, b)
              +held2 = M.muladd(held, q, inner, 0n, b)
              +ep = Equal.trans(Nat, Laws.val(power2, b), Nat.mul(Laws.val(power, b), q), Laws.qpow(q, 2n+kk),
                times_val(power, q, bp),
                Equal.cong(Nat, Nat, z => Nat.mul(z, q), Laws.val(power, b), Laws.qpow(q, 1n+kk), hp))
              +ed = Equal.trans(Nat, Laws.val(next, b), Nat.mul(Laws.val(dpow, b), d), Laws.qpow(d, 2n+kk),
                times_val(dpow, d, bp),
                Equal.cong(Nat, Nat, z => Nat.mul(z, d), Laws.val(dpow, b), Laws.qpow(d, 1n+kk), hd))
              +eo = eq_trans3(Nat, Laws.val(ones2, b), Nat.add(Nat.mul(Laws.val(ones, b), q), Laws.val(next, b)), Nat.add(Nat.mul(Nat.mul(d, Laws.tn(q, d, 1n+kk)), q), Nat.mul(Laws.qpow(d, 1n+kk), d)), Nat.mul(d, Laws.tn(q, d, 2n+kk)),
                plus_val(ones, q, next, bp),
                add_cong(Nat.mul(Laws.val(ones, b), q), Nat.mul(Nat.mul(d, Laws.tn(q, d, 1n+kk)), q), Laws.val(next, b), Nat.mul(Laws.qpow(d, 1n+kk), d),
                  Equal.cong(Nat, Nat, z => Nat.mul(z, q), Laws.val(ones, b), Nat.mul(d, Laws.tn(q, d, 1n+kk)), ho),
                  ed),
                ones_step(q, d, 1n+kk))
              +einner = Equal.trans(Nat, Laws.val(inner, b), Nat.mul(Laws.val(next, b), 0n), 0n,
                times_val(next, 0n, bp),
                N.Nat.mul_zero_r(Laws.val(next, b)))
              +eh = eq_trans3(Nat, Laws.val(held2, b), Nat.add(Nat.mul(Laws.val(held, b), q), Laws.val(inner, b)), Nat.add(Nat.mul(0n, q), 0n), 0n,
                plus_val(held, q, inner, bp),
                add_cong(Nat.mul(Laws.val(held, b), q), Nat.mul(0n, q), Laws.val(inner, b), 0n,
                  Equal.cong(Nat, Nat, z => Nat.mul(z, q), Laws.val(held, b), 0n, hh),
                  einner),
                {==})
              %Equal.sym(Nat, Nat.add(kk, 1n+Laws.how_many(rest)), 1n+Nat.add(kk, Laws.how_many(rest)), N.Nat.add_succ_r(kk, Laws.how_many(rest))) : {M.level_from(M.bank(rest, M.bank_step(M.Bank{power, dpow, ones, held}, q, d, turns, 0n, b), q, d, b), bits, p, b) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.annuity(p, q, d, 1n+_)), Laws.annuity(p, q, d, 1n+_)) : M.Opt}
              %Equal.sym(Bool, turns, True{}, hturn) : {M.level_from(M.bank(rest, M.bank_step(M.Bank{power, dpow, ones, held}, q, d, _, 0n, b), q, d, b), bits, p, b) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.annuity(p, q, d, 2n+Nat.add(kk, Laws.how_many(rest)))), Laws.annuity(p, q, d, 2n+Nat.add(kk, Laws.how_many(rest)))) : M.Opt}
              bank_all(rest, p, dp, x, bits, bp, 1n+kk, power2, next, ones2, held2, ep, ed, eo, eh, muladd_small(ones, q, next, 0n, bp), muladd_small(held, q, inner, 0n, bp), restp)

def Laws.with_no_balloon_the_reworked_instalment_is_the_annuity(steps, kp, dd, bp, bits, p, x, dp, unit, row, rows, plain):
  match row:
    case M.Row{due, pence, fixed, paid, gb, ge}:
      match fixed:
        case 1n+f:
          Empty.absurd({M.level_at(M.Cfg{steps, kp, dd, 1n+(1n+bp), bits}, p, x, 1n+dp, unit, M.Lead{1n, 0n}, M.Row{due, pence, 1n+f, paid, gb, ge} <> rows) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+Laws.how_many(rows))), Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+Laws.how_many(rows))) : M.Opt}, N.Bool.false_is_not_true(N.Bool.and_l(Bool.and(False{}, Nat.is_lt(0n, pence)), Laws.no_balloon(rows), plain)))
        case 0n:
          +b = Nat.add(2n, bp)
          +q = Nat.add(1n+dp, x)
          +d = Nat.add(1n, dp)
          +turns = Nat.is_lt(0n, pence)
          +hturn = N.Bool.and_r(True{}, turns, N.Bool.and_l(Bool.and(True{}, turns), Laws.no_balloon(rows), plain))
          +restp = N.Bool.and_r(Bool.and(True{}, turns), Laws.no_balloon(rows), plain)
          +one = unit_list()
          +next = M.muladd(one, d, Nil{}, 0n, b)
          +power1 = M.muladd(one, q, Nil{}, 0n, b)
          +ones1 = M.muladd(Nil{}, q, next, 0n, b)
          +inner = M.muladd(next, 0n, Nil{}, 0n, b)
          +held1 = M.muladd(Nil{}, q, inner, 0n, b)
          +ep = Equal.trans(Nat, Laws.val(power1, b), Nat.mul(Laws.val(one, b), q), Laws.qpow(q, 1n),
            times_val(one, q, bp),
            Equal.cong(Nat, Nat, z => Nat.mul(z, q), Laws.val(one, b), 1n, val_one(b)))
          +ed = Equal.trans(Nat, Laws.val(next, b), Nat.mul(Laws.val(one, b), d), Laws.qpow(d, 1n),
            times_val(one, d, bp),
            Equal.cong(Nat, Nat, z => Nat.mul(z, d), Laws.val(one, b), 1n, val_one(b)))
          +eo = eq_trans3(Nat, Laws.val(ones1, b), Laws.val(next, b), Laws.qpow(d, 1n), Nat.mul(d, Laws.tn(q, d, 1n)),
            plus_val(Nil{}, q, next, bp),
            ed,
            N.Nat.mul_comm(1n, d))
          +eh = eq_trans3(Nat, Laws.val(held1, b), Laws.val(inner, b), Nat.mul(Laws.val(next, b), 0n), 0n,
            plus_val(Nil{}, q, inner, bp),
            times_val(next, 0n, bp),
            N.Nat.mul_zero_r(Laws.val(next, b)))
          %Equal.sym(Bool, turns, True{}, hturn) : {M.level_from(M.bank(rows, M.bank_step(M.Bank{one, one, Nil{}, Nil{}}, q, d, _, 0n, b), q, d, b), bits, p, b) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.annuity(p, q, d, 1n+Laws.how_many(rows))), Laws.annuity(p, q, d, 1n+Laws.how_many(rows))) : M.Opt}
          bank_all(rows, p, dp, x, bits, bp, 0n, power1, next, ones1, held1, ep, ed, eo, eh, muladd_small(Nil{}, q, next, 0n, bp), muladd_small(Nil{}, q, inner, 0n, bp), restp)

def Laws.with_no_balloon_the_reworked_instalment_is_the_formulas_instalment(steps, kp, dd, bp, bits, p, x, dp, unit, row, rows, plain, fits):
  +nn = Laws.how_many(rows)
  +ans = Laws.annuity(p, Nat.add(1n+dp, x), 1n+dp, 1n+nn)
  +left = M.level_at(M.Cfg{steps, kp, dd, 1n+(1n+bp), bits}, p, x, 1n+dp, unit, M.Lead{1n, 0n}, row <> rows)
  +got = Equal.trans(M.Opt, left, Laws.unless_over(Nat.is_le(M.pow2(bits), ans), ans), M.Has{ans},
    Laws.with_no_balloon_the_reworked_instalment_is_the_annuity(steps, kp, dd, bp, bits, p, x, dp, unit, row, rows, plain),
    Equal.cong(Bool, M.Opt, z => Laws.unless_over(z, ans), Nat.is_le(M.pow2(bits), ans), False{}, fits))
  +under = Equal.trans(Bool, Nat.is_le(1n+ans, 1n+Laws.wk(bits)), Nat.is_lt(ans, 1n+Laws.wk(bits)), True{},
    N.Nat.lt_is_succ_le(ans, 1n+Laws.wk(bits)),
    Equal.trans(Bool, Nat.is_lt(ans, 1n+Laws.wk(bits)), Nat.is_lt(ans, M.pow2(bits)), True{},
      Equal.cong(Nat, Bool, z => Nat.is_lt(ans, z), 1n+Laws.wk(bits), M.pow2(bits), Equal.sym(Nat, M.pow2(bits), 1n+Laws.wk(bits), pow2_is(bits))),
      N.Nat.not_le_gives_lt(ans, M.pow2(bits), fits)))
  +pay = Equal.trans(Nat, M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x, 1n+nn), Nat.min(Laws.wk(bits), ans), ans,
    Laws.the_payment_is_the_rounded_annuity(steps, kp, dp, bp, bits, p, x, nn),
    N.Nat.min_when_ge(Laws.wk(bits), ans, under))
  Equal.trans(M.Opt, left, M.Has{ans}, M.Has{M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x, 1n+nn)},
    got,
    Equal.cong(Nat, M.Opt, z => M.Has{z}, ans, M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x, 1n+nn), Equal.sym(Nat, M.payment(M.Cfg{steps, kp, 1n+dp, 1n+(1n+bp), bits}, p, x, 1n+nn), ans, pay)))

law reworked_level:
  for +n: Nat
  for +k: Nat
  for +alone: Bool
  for +first: M.Date
  for +a: Nat
  for +gb: Nat
  for +ge: Nat
  for +b: Nat
  for +e: Nat
  {M.merged(False{}, False{}, alone, M.formula_rows(n, k, first, 1n+a, gb, ge), Nil{}, b, e) == Laws.level_lines(n, k, first, 1n+a, b, e) : +List<M.Line>}

def reworked_level(n, k, alone, first, a, gb, ge, b, e):
  match n:
    case 0n:
      {==}
    case 1n+rest:
      %Equal.sym(Nat, Nat.add(b, 0n), b, N.Nat.add_zero_r(b)) : {M.Line{M.add_months(first, k), 1n+a, _, Nat.add(e, 0n)} <> M.merged(False{}, False{}, alone, M.formula_rows(rest, 1n+k, first, 1n+a, gb, ge), Nil{}, b, e) == M.Line{M.add_months(first, k), 1n+a, b, e} <> Laws.level_lines(rest, 1n+k, first, 1n+a, b, e) : +List<M.Line>}
      %Equal.sym(Nat, Nat.add(e, 0n), e, N.Nat.add_zero_r(e)) : {M.Line{M.add_months(first, k), 1n+a, b, _} <> M.merged(False{}, False{}, alone, M.formula_rows(rest, 1n+k, first, 1n+a, gb, ge), Nil{}, b, e) == M.Line{M.add_months(first, k), 1n+a, b, e} <> Laws.level_lines(rest, 1n+k, first, 1n+a, b, e) : +List<M.Line>}
      Equal.cong(+List<M.Line>, +List<M.Line>, z => M.Line{M.add_months(first, k), 1n+a, b, e} <> z,
        M.merged(False{}, False{}, alone, M.formula_rows(rest, 1n+k, first, 1n+a, gb, ge), Nil{}, b, e),
        Laws.level_lines(rest, 1n+k, first, 1n+a, b, e),
        reworked_level(rest, 1n+k, alone, first, a, gb, ge, b, e))

def Laws.reworking_the_formulas_rows_gives_level_lines(n, alone, first, a, given_b, given_e, b, e):
  reworked_level(n, 0n, alone, first, a, given_b, given_e, b, e)

# The rows of the working
# -----------------------

law sub_cross:
  for +a: Nat
  for +b: Nat
  for +x: Nat
  for +y: Nat
  for +e: {Nat.add(a, y) == Nat.add(b, x) : Nat}
  {Nat.sub(a, b) == Nat.sub(x, y) : Nat}

def sub_cross(a, b, x, y, e):
  match a b:
    case 0n 0n:
      %Equal.sym(Nat, y, x, e) : {0n == Nat.sub(x, _) : Nat}
      Equal.sym(Nat, Nat.sub(x, x), 0n, N.Nat.sub_same(x))
    case 0n 1n+bm:
      %Equal.sym(Nat, y, Nat.add(1n+bm, x), e) : {0n == Nat.sub(x, _) : Nat}
      Equal.sym(Nat, Nat.sub(x, Nat.add(1n+bm, x)), 0n, sub_none(x, Nat.add(1n+bm, x), N.Nat.le_add_left(x, 1n+bm, x, N.Nat.le_refl(x))))
    case 1n+am 0n:
      %e : {1n+am == Nat.sub(_, y) : Nat}
      %N.Nat.add_comm(y, 1n+am) : {1n+am == Nat.sub(_, y) : Nat}
      Equal.sym(Nat, Nat.sub(Nat.add(y, 1n+am), y), 1n+am, N.Nat.sub_add_same(y, 1n+am))
    case 1n+am 1n+bm:
      sub_cross(am, bm, x, y, N.Nat.add_cancel(1n, Nat.add(am, y), Nat.add(bm, x), e))

law signed_balance:
  for +x: Nat
  for +y: Nat
  {Nat.add(Nat.sub(x, y), y) == Nat.add(Nat.sub(y, x), x) : Nat}

def signed_balance(x, y):
  match x y:
    case 0n 0n:
      {==}
    case 0n 1n+ym:
      Equal.sym(Nat, Nat.add(1n+ym, 0n), 1n+ym, N.Nat.add_zero_r(1n+ym))
    case 1n+xm 0n:
      N.Nat.add_zero_r(1n+xm)
    case 1n+xm 1n+ym:
      %Equal.sym(Nat, Nat.add(Nat.sub(xm, ym), 1n+ym), 1n+Nat.add(Nat.sub(xm, ym), ym), N.Nat.add_succ_r(Nat.sub(xm, ym), ym)) : {_ == Nat.add(Nat.sub(ym, xm), 1n+xm) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.sub(ym, xm), 1n+xm), 1n+Nat.add(Nat.sub(ym, xm), xm), N.Nat.add_succ_r(Nat.sub(ym, xm), xm)) : {1n+Nat.add(Nat.sub(xm, ym), ym) == _ : Nat}
      Equal.cong(Nat, Nat, z => 1n+z, Nat.add(Nat.sub(xm, ym), ym), Nat.add(Nat.sub(ym, xm), xm), signed_balance(xm, ym))

law taken:
  for +a: M.Signed
  for +b: M.Signed
  {Nat.add(Laws.over(M.signed_sub(a, b)), Nat.add(Laws.under(a), Laws.over(b))) == Nat.add(Laws.under(M.signed_sub(a, b)), Nat.add(Laws.over(a), Laws.under(b))) : Nat}

def taken(a, b):
  match a:
    case M.Signed{+au, +ad}:
      match b:
        case M.Signed{+bu, +bd}:
          signed_balance(Nat.add(au, bd), Nat.add(ad, bu))

# One row: what it shows is the change in the totals.
law row_eq:
  for +tu: Nat
  for +td: Nat
  for +x: Nat
  for +y: Nat
  for +a: M.Signed
  for +b: M.Signed
  {Nat.add(Nat.add(Nat.add(Nat.sub(x, y), Laws.over(M.signed_sub(a, b))), Nat.add(Nat.add(td, y), Laws.under(a))), Nat.add(tu, Laws.over(b))) == Nat.add(Nat.add(Nat.add(Nat.sub(y, x), Laws.under(M.signed_sub(a, b))), Nat.add(Nat.add(tu, x), Laws.over(a))), Nat.add(td, Laws.under(b))) : Nat}

def row_eq(tu, td, x, y, a, b):
  +du = Nat.sub(x, y)
  +dd = Nat.sub(y, x)
  +iu = Laws.over(M.signed_sub(a, b))
  +id = Laws.under(M.signed_sub(a, b))
  +au = Laws.over(a)
  +ad = Laws.under(a)
  +bu = Laws.over(b)
  +bd = Laws.under(b)
  +mid1 = Nat.add(Nat.add(Nat.add(du, y), Nat.add(iu, Nat.add(ad, bu))), Nat.add(td, tu))
  +mid2 = Nat.add(Nat.add(Nat.add(dd, x), Nat.add(id, Nat.add(au, bd))), Nat.add(td, tu))
  +left = N.Ac.same([du, iu, td, y, ad, tu, bu],
    N.Plus{N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.Plus{N.Plus{N.At{2n}, N.At{3n}}, N.At{4n}}}, N.Plus{N.At{5n}, N.At{6n}}},
    N.Plus{N.Plus{N.Plus{N.At{0n}, N.At{3n}}, N.Plus{N.At{1n}, N.Plus{N.At{4n}, N.At{6n}}}}, N.Plus{N.At{2n}, N.At{5n}}},
    {==})
  +right = N.Ac.same([dd, id, tu, x, au, td, bd],
    N.Plus{N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.Plus{N.Plus{N.At{2n}, N.At{3n}}, N.At{4n}}}, N.Plus{N.At{5n}, N.At{6n}}},
    N.Plus{N.Plus{N.Plus{N.At{0n}, N.At{3n}}, N.Plus{N.At{1n}, N.Plus{N.At{4n}, N.At{6n}}}}, N.Plus{N.At{5n}, N.At{2n}}},
    {==})
  +middle = add_cong(Nat.add(Nat.add(du, y), Nat.add(iu, Nat.add(ad, bu))), Nat.add(Nat.add(dd, x), Nat.add(id, Nat.add(au, bd))), Nat.add(td, tu), Nat.add(td, tu),
    add_cong(Nat.add(du, y), Nat.add(dd, x), Nat.add(iu, Nat.add(ad, bu)), Nat.add(id, Nat.add(au, bd)), signed_balance(x, y), taken(a, b)),
    {==})
  eq_trans3(Nat, Nat.add(Nat.add(Nat.add(du, iu), Nat.add(Nat.add(td, y), ad)), Nat.add(tu, bu)), mid1, mid2, Nat.add(Nat.add(Nat.add(dd, id), Nat.add(Nat.add(tu, x), au)), Nat.add(td, bd)),
    left,
    middle,
    Equal.sym(Nat, Nat.add(Nat.add(Nat.add(dd, id), Nat.add(Nat.add(tu, x), au)), Nat.add(td, bd)), mid2, right))

# The rows after the first, and the first, make all the rows.
law join_eq:
  for +ru: Nat
  for +rd: Nat
  for +su: Nat
  for +sd: Nat
  for +fu: Nat
  for +fd: Nat
  for +nu: Nat
  for +nd: Nat
  for +tu: Nat
  for +td: Nat
  for +e1: {Nat.add(Nat.add(su, fd), nu) == Nat.add(Nat.add(sd, fu), nd) : Nat}
  for +e2: {Nat.add(Nat.add(ru, nd), tu) == Nat.add(Nat.add(rd, nu), td) : Nat}
  {Nat.add(Nat.add(Nat.add(ru, su), fd), tu) == Nat.add(Nat.add(Nat.add(rd, sd), fu), td) : Nat}

def join_eq(ru, rd, su, sd, fu, fd, nu, nd, tu, td, e1, e2):
  +c = Nat.add(nu, nd)
  +lhs = Nat.add(Nat.add(Nat.add(ru, su), fd), tu)
  +rhs = Nat.add(Nat.add(Nat.add(rd, sd), fu), td)
  +ml = Nat.add(Nat.add(Nat.add(su, fd), nu), Nat.add(Nat.add(ru, nd), tu))
  +mr = Nat.add(Nat.add(Nat.add(sd, fu), nd), Nat.add(Nat.add(rd, nu), td))
  +left = N.Ac.same([nu, nd, ru, su, fd, tu],
    N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.Plus{N.Plus{N.Plus{N.At{2n}, N.At{3n}}, N.At{4n}}, N.At{5n}}},
    N.Plus{N.Plus{N.Plus{N.At{3n}, N.At{4n}}, N.At{0n}}, N.Plus{N.Plus{N.At{2n}, N.At{1n}}, N.At{5n}}},
    {==})
  +right = N.Ac.same([nu, nd, rd, sd, fu, td],
    N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.Plus{N.Plus{N.Plus{N.At{2n}, N.At{3n}}, N.At{4n}}, N.At{5n}}},
    N.Plus{N.Plus{N.Plus{N.At{3n}, N.At{4n}}, N.At{1n}}, N.Plus{N.Plus{N.At{2n}, N.At{0n}}, N.At{5n}}},
    {==})
  N.Nat.add_cancel(c, lhs, rhs,
    eq_trans3(Nat, Nat.add(c, lhs), ml, mr, Nat.add(c, rhs),
      left,
      add_cong(Nat.add(Nat.add(su, fd), nu), Nat.add(Nat.add(sd, fu), nd), Nat.add(Nat.add(ru, nd), tu), Nat.add(Nat.add(rd, nu), td), e1, e2),
      Equal.sym(Nat, Nat.add(c, rhs), mr, right)))

def v_up(+k: Nat, +t: M.Tally) -> Nat:
  Nat.add(Laws.up_of(t), Laws.over(M.int_of(k, t)))

def v_down(+k: Nat, +t: M.Tally) -> Nat:
  Nat.add(Laws.down_of(t), Laws.under(M.int_of(k, t)))

def step_of(+st: Nat, +kp: Nat, +tbl: +List<Nat>, +redr: M.Date, +nil: Bool, +t: M.Tally, +date: M.Date, +paid: Nat, +other: Nat) -> M.Tally:
  M.tally_add(st, Nat.add(1n+kp, 1n+kp), t, Nat.sub(paid, other), M.short(nil, paid, other), M.between(tbl, date, redr))

# One line's row against the change in the totals.
law line_eq:
  for +st: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +t: M.Tally
  for +date: M.Date
  for +paid: Nat
  for +other: Nat
  {Nat.add(Nat.add(Nat.add(Laws.over(M.signed(Nat.sub(paid, other), M.short(nil, paid, other))), Laws.over(M.signed_sub(M.int_of(1n+kp, step_of(st, kp, tbl, redr, nil, t, date, paid, other)), M.int_of(1n+kp, t)))), v_down(1n+kp, step_of(st, kp, tbl, redr, nil, t, date, paid, other))), v_up(1n+kp, t)) == Nat.add(Nat.add(Nat.add(Laws.under(M.signed(Nat.sub(paid, other), M.short(nil, paid, other))), Laws.under(M.signed_sub(M.int_of(1n+kp, step_of(st, kp, tbl, redr, nil, t, date, paid, other)), M.int_of(1n+kp, t)))), v_up(1n+kp, step_of(st, kp, tbl, redr, nil, t, date, paid, other))), v_down(1n+kp, t)) : Nat}

def line_eq(st, kp, tbl, redr, nil, t, date, paid, other):
  match t:
    case M.Tally{+tu, +td, +iu, +id}:
      row_eq(tu, td, Nat.sub(paid, other), M.short(nil, paid, other), M.int_of(1n+kp, step_of(st, kp, tbl, redr, nil, M.Tally{tu, td, iu, id}, date, paid, other)), M.int_of(1n+kp, M.Tally{tu, td, iu, id}))

def end_of(+st: Nat, +kp: Nat, +tbl: +List<Nat>, +redr: M.Date, +nil: Bool, +gaps: +List<M.Gap>, +t: M.Tally) -> M.Tally:
  M.tally_of(st, Nat.add(1n+kp, 1n+kp), tbl, redr, nil, gaps, t)

law shown_chain:
  for +st: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +lines: +List<M.Line>
  for +ta: M.Tally
  for +tl: M.Tally
  {Nat.add(Nat.add(Laws.shown_up(M.figs(st, 1n+kp, tbl, redr, nil, lines, ta, tl)), v_down(1n+kp, end_of(st, kp, tbl, redr, nil, M.against_adjusted(lines), ta))), v_up(1n+kp, ta)) == Nat.add(Nat.add(Laws.shown_down(M.figs(st, 1n+kp, tbl, redr, nil, lines, ta, tl)), v_up(1n+kp, end_of(st, kp, tbl, redr, nil, M.against_adjusted(lines), ta))), v_down(1n+kp, ta)) : Nat}

def shown_chain(st, kp, tbl, redr, nil, lines, ta, tl):
  match lines:
    case Nil{}:
      N.Nat.add_comm(v_down(1n+kp, ta), v_up(1n+kp, ta))
    case line <> +rest:
      match line:
        case M.Line{+date, +paid, +adjusted, +low}:
          +na = step_of(st, kp, tbl, redr, nil, ta, date, paid, adjusted)
          +nl = step_of(st, kp, tbl, redr, nil, tl, date, paid, low)
          +d = M.signed(Nat.sub(paid, adjusted), M.short(nil, paid, adjusted))
          +i = M.signed_sub(M.int_of(1n+kp, na), M.int_of(1n+kp, ta))
          +final = end_of(st, kp, tbl, redr, nil, M.against_adjusted(rest), na)
          join_eq(Nat.add(Laws.over(d), Laws.over(i)), Nat.add(Laws.under(d), Laws.under(i)),
            Laws.shown_up(M.figs(st, 1n+kp, tbl, redr, nil, rest, na, nl)), Laws.shown_down(M.figs(st, 1n+kp, tbl, redr, nil, rest, na, nl)),
            v_up(1n+kp, final), v_down(1n+kp, final), v_up(1n+kp, na), v_down(1n+kp, na), v_up(1n+kp, ta), v_down(1n+kp, ta),
            shown_chain(st, kp, tbl, redr, nil, rest, na, nl),
            line_eq(st, kp, tbl, redr, nil, ta, date, paid, adjusted))

law cap_chain:
  for +st: Nat
  for +kp: Nat
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +nil: Bool
  for +lines: +List<M.Line>
  for +ta: M.Tally
  for +tl: M.Tally
  {Nat.add(Nat.add(Laws.cap_up(M.figs(st, 1n+kp, tbl, redr, nil, lines, ta, tl)), v_down(1n+kp, end_of(st, kp, tbl, redr, nil, M.against_low(lines), tl))), v_up(1n+kp, tl)) == Nat.add(Nat.add(Laws.cap_down(M.figs(st, 1n+kp, tbl, redr, nil, lines, ta, tl)), v_up(1n+kp, end_of(st, kp, tbl, redr, nil, M.against_low(lines), tl))), v_down(1n+kp, tl)) : Nat}

def cap_chain(st, kp, tbl, redr, nil, lines, ta, tl):
  match lines:
    case Nil{}:
      N.Nat.add_comm(v_down(1n+kp, tl), v_up(1n+kp, tl))
    case line <> +rest:
      match line:
        case M.Line{+date, +paid, +adjusted, +low}:
          +na = step_of(st, kp, tbl, redr, nil, ta, date, paid, adjusted)
          +nl = step_of(st, kp, tbl, redr, nil, tl, date, paid, low)
          +d = M.signed(Nat.sub(paid, low), M.short(nil, paid, low))
          +i = M.signed_sub(M.int_of(1n+kp, nl), M.int_of(1n+kp, tl))
          +final = end_of(st, kp, tbl, redr, nil, M.against_low(rest), nl)
          join_eq(Nat.add(Laws.over(d), Laws.over(i)), Nat.add(Laws.under(d), Laws.under(i)),
            Laws.cap_up(M.figs(st, 1n+kp, tbl, redr, nil, rest, na, nl)), Laws.cap_down(M.figs(st, 1n+kp, tbl, redr, nil, rest, na, nl)),
            v_up(1n+kp, final), v_down(1n+kp, final), v_up(1n+kp, nl), v_down(1n+kp, nl), v_up(1n+kp, tl), v_down(1n+kp, tl),
            cap_chain(st, kp, tbl, redr, nil, rest, na, nl),
            line_eq(st, kp, tbl, redr, nil, tl, date, paid, low))

law net_is:
  for +up: Nat
  for +down: Nat
  for +i: M.Signed
  {Nat.sub(Nat.add(up, Laws.over(i)), Nat.add(down, Laws.under(i))) == M.net_up(up, down, i) : Nat}

def net_is(up, down, i):
  match i:
    case M.Signed{iu, id}:
      {==}

law net_of_is:
  for +k: Nat
  for +t: M.Tally
  {Nat.sub(v_up(k, t), v_down(k, t)) == M.net_of(k, t) : Nat}

def net_of_is(k, t):
  match t:
    case M.Tally{+up, +down, +iu, +id}:
      net_is(up, down, M.rounded_net(k, iu, id))

law add_up:
  for +su: Nat
  for +sd: Nat
  for +k: Nat
  for +final: M.Tally
  for +e: {Nat.add(Nat.add(su, v_down(k, final)), 0n) == Nat.add(Nat.add(sd, v_up(k, final)), 0n) : Nat}
  {Nat.sub(su, sd) == M.net_of(k, final) : Nat}

def add_up(su, sd, k, final, e):
  +e2 = eq_trans3(Nat, Nat.add(su, v_down(k, final)), Nat.add(Nat.add(su, v_down(k, final)), 0n), Nat.add(Nat.add(sd, v_up(k, final)), 0n), Nat.add(sd, v_up(k, final)),
    Equal.sym(Nat, Nat.add(Nat.add(su, v_down(k, final)), 0n), Nat.add(su, v_down(k, final)), N.Nat.add_zero_r(Nat.add(su, v_down(k, final)))),
    e,
    N.Nat.add_zero_r(Nat.add(sd, v_up(k, final))))
  Equal.trans(Nat, Nat.sub(su, sd), Nat.sub(v_up(k, final), v_down(k, final)), M.net_of(k, final),
    sub_cross(su, sd, v_up(k, final), v_down(k, final), e2),
    net_of_is(k, final))

def Laws.the_rows_of_the_working_add_up_to_the_shortfall(steps, kp, tbl, redr, nil, lines):
  add_up(Laws.shown_up(M.figs(steps, 1n+kp, tbl, redr, nil, lines, M.nothing(), M.nothing())), Laws.shown_down(M.figs(steps, 1n+kp, tbl, redr, nil, lines, M.nothing(), M.nothing())), 1n+kp,
    end_of(steps, kp, tbl, redr, nil, M.against_adjusted(lines), M.nothing()),
    shown_chain(steps, kp, tbl, redr, nil, lines, M.nothing(), M.nothing()))

def Laws.the_rows_of_the_working_add_up_to_the_second_cap(steps, kp, tbl, redr, nil, lines):
  add_up(Laws.cap_up(M.figs(steps, 1n+kp, tbl, redr, nil, lines, M.nothing(), M.nothing())), Laws.cap_down(M.figs(steps, 1n+kp, tbl, redr, nil, lines, M.nothing(), M.nothing())), 1n+kp,
    end_of(steps, kp, tbl, redr, nil, M.against_low(lines), M.nothing()),
    cap_chain(steps, kp, tbl, redr, nil, lines, M.nothing(), M.nothing()))

# Option 1
# --------

law over_join:
  for +xs: +List<M.Line>
  for +ys: +List<M.Line>
  for +hx: {Laws.none_over(xs) == True{} : Bool}
  for +hy: {Laws.none_over(ys) == True{} : Bool}
  {Laws.none_over(M.join(xs, ys)) == True{} : Bool}

def over_join(xs, ys, hx, hy):
  match xs:
    case Nil{}:
      hy
    case line <> +rest:
      match line:
        case M.Line{+date, +paid, +adjusted, +low}:
          N.Bool.and_true(Nat.is_le(adjusted, paid), Laws.none_over(M.join(rest, ys)),
            N.Bool.and_l(Nat.is_le(adjusted, paid), Laws.none_over(rest), hx),
            over_join(rest, ys, N.Bool.and_r(Nat.is_le(adjusted, paid), Laws.none_over(rest), hx), hy))

law over_part:
  for +on: Bool
  for +alone: Bool
  for +date: M.Date
  for +sum: Nat
  for +rest: +List<M.Line>
  for +h: {Laws.none_over(rest) == True{} : Bool}
  {Laws.none_over(M.keep_line(on, M.part_line(alone, date, sum), rest)) == True{} : Bool}

def over_part(on, alone, date, sum, rest, h):
  match on:
    case False{}:
      h
    case True{}:
      match alone:
        case False{}:
          N.Bool.and_true(Nat.is_le(sum, sum), Laws.none_over(rest), N.Nat.le_refl(sum), h)
        case True{}:
          N.Bool.and_true(Nat.is_le(0n, sum), Laws.none_over(rest), N.Nat.zero_le(sum), h)

law over_before:
  for +d: M.Date
  for +alone: Bool
  for +settles: +List<M.Settle>
  {Laws.none_over(M.parts_before(d, alone, settles)) == True{} : Bool}

def over_before(d, alone, settles):
  match settles:
    case Nil{}:
      {==}
    case settle <> +rest:
      match settle:
        case M.Settle{+date, +full, +paid, +paid_on}:
          over_part(Bool.and(Bool.not(full), M.earlier(date, d)), alone, date, M.value_of(paid), M.parts_before(d, alone, rest), over_before(d, alone, rest))

law over_all:
  for +alone: Bool
  for +settles: +List<M.Settle>
  {Laws.none_over(M.all_parts(alone, settles)) == True{} : Bool}

def over_all(alone, settles):
  match settles:
    case Nil{}:
      {==}
    case settle <> +rest:
      match settle:
        case M.Settle{+date, +full, +paid, +paid_on}:
          over_part(Bool.not(full), alone, date, M.value_of(paid), M.all_parts(alone, rest), over_all(alone, rest))

law over_actual:
  for +paid: M.Paid
  for +due: M.Date
  for +pence: Nat
  for +ab: Nat
  for +ae: Nat
  for +rest: +List<M.Line>
  for +h: {Laws.none_over(rest) == True{} : Bool}
  {Laws.none_over(M.actual_line(paid, due, pence, ab, ae) <> rest) == True{} : Bool}

def over_actual(paid, due, pence, ab, ae, rest, h):
  match paid:
    case M.Unpaid{}:
      N.Bool.and_true(Nat.is_le(Nat.min(ab, pence), pence), Laws.none_over(rest), N.Nat.min_le_r(ab, pence), h)
    case M.Paid{date, +got}:
      N.Bool.and_true(Nat.is_le(Nat.min(ab, got), got), Laws.none_over(rest), N.Nat.min_le_r(ab, got), h)

law over_option:
  for +given: Bool
  for +row: M.Row
  for +rb: Nat
  for +re: Nat
  for +rest: +List<M.Line>
  for +h: {Laws.none_over(rest) == True{} : Bool}
  {Laws.none_over(M.option_line(True{}, given, row, rb, re) <> rest) == True{} : Bool}

def over_option(given, row, rb, re, rest, h):
  match row:
    case M.Row{+due, +pence, +fixed, +paid, +gb, +ge}:
      over_actual(paid, due, pence, M.reworked(given, pence, fixed, rb, gb), M.reworked(given, pence, fixed, re, ge), rest, h)

law over_merged:
  for +given: Bool
  for +alone: Bool
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  for +rb: Nat
  for +re: Nat
  {Laws.none_over(M.merged(True{}, given, alone, rows, settles, rb, re)) == True{} : Bool}

def over_merged(given, alone, rows, settles, rb, re):
  match rows:
    case Nil{}:
      over_all(alone, settles)
    case +row <> +rest:
      over_join(M.parts_before(M.due_of(row), alone, settles),
        M.option_line(True{}, given, row, rb, re) <> M.merged(True{}, given, alone, rest, M.settles_from(M.due_of(row), settles), rb, re),
        over_before(M.due_of(row), alone, settles),
        over_option(given, row, rb, re, M.merged(True{}, given, alone, rest, M.settles_from(M.due_of(row), settles), rb, re),
          over_merged(given, alone, rest, M.settles_from(M.due_of(row), settles), rb, re)))

law over_sides:
  for +a: M.Opt
  for +b: M.Opt
  for +e: M.Opt
  for +date: M.Date
  for +paid: M.Opt
  for +day: M.Date
  for +body: +List<M.Line>
  for +before: Nat
  for +ia: Nat
  for +ib: Nat
  for +ie: Nat
  for +h: {Laws.none_over(body) == True{} : Bool}
  {Laws.none_over(Laws.lines_of(M.full_sides(a, b, e, True{}, date, paid, day, body, before, ia, ib, ie))) == True{} : Bool}

def over_sides(a, b, e, date, paid, day, body, before, ia, ib, ie, h):
  match a:
    case M.Nope{}:
      {==}
    case M.Has{+av}:
      match b:
        case M.Nope{}:
          {==}
        case M.Has{+bv}:
          match e:
            case M.Nope{}:
              {==}
            case M.Has{+ev}:
              over_join(body, M.Line{date, M.value_of(paid), Nat.min(bv, M.value_of(paid)), ev} <> Nil{}, h,
                N.Bool.and_true(Nat.is_le(Nat.min(bv, M.value_of(paid)), M.value_of(paid)), True{}, N.Nat.min_le_r(bv, M.value_of(paid)), {==}))

law over_worked:
  for +cf: M.Cfg
  for +alone: Bool
  for +settles: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +credit: Nat
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +history: +List<M.Line>
  for +body: +List<M.Line>
  for +before: Nat
  for +at: M.Spot
  for +ia: Nat
  for +ib: Nat
  for +ie: Nat
  for +h: {Laws.none_over(body) == True{} : Bool}
  {Laws.none_over(Laws.lines_of(M.full_worked(cf, True{}, alone, settles, agree, rows, credit, date, paid, paid_on, history, body, before, at, ia, ib, ie))) == True{} : Bool}

def over_worked(cf, alone, settles, agree, rows, credit, date, paid, paid_on, history, body, before, at, ia, ib, ie, h):
  over_sides(M.apr_side(True{}, cf, settles, agree, rows, credit, ia, M.paid_column(history), at, date),
    M.balance_on(cf, alone, settles, agree, rows, credit, ib, M.adjusted_column(history), at, date),
    M.balance_on(cf, alone, settles, agree, rows, credit, ie, M.low_column(history), at, date),
    paid_on, paid, date, body, before, ia, ib, ie, h)

law over_if:
  for +ok: Bool
  for +cf: M.Cfg
  for +sp: M.Spot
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
  {Laws.none_over(Laws.lines_of(M.full_if(ok, cf, sp, True{}, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low))) == True{} : Bool}

def over_if(ok, cf, sp, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low):
  match ok:
    case False{}:
      {==}
    case True{}:
      over_worked(cf, alone, settles, agree, rows, credit, date, paid, paid_on,
        M.schedule_lines(True{}, given, M.up_to(date, rows), rb, re),
        M.merged(True{}, given, alone, M.up_to(date, rows), settles, rb, re),
        M.spot_before(sp), sp, M.monthly(cf, xa), M.monthly(cf, xb), M.monthly(cf, Nat.mul(low, 1000n)),
        over_merged(given, alone, M.up_to(date, rows), settles, rb, re))

def Laws.under_option_one_no_adjusted_payment_is_more_than_was_paid(cf, full, given, alone, settles, agree, rows, credit, rb, re, xa, xb, low):
  match full:
    case M.NoFull{}:
      over_merged(given, alone, rows, settles, rb, re)
    case M.Full{+date, +paid, +paid_on}:
      +sp = M.spot(rows, date, agree, 0n)
      over_if(Bool.and(M.period_ok(sp), Bool.or(alone, M.parts_ok(settles, agree, rows))), cf, sp, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low)

law below_over:
  for +nil: Bool
  for +paid: Nat
  for +adjusted: Nat
  for +h: {Nat.is_le(adjusted, paid) == True{} : Bool}
  {Laws.below_one(nil, paid, adjusted) == 0n : Nat}

def below_over(nil, paid, adjusted, h):
  match nil:
    case True{}:
      {==}
    case False{}:
      sub_none(adjusted, paid, h)

def Laws.with_no_adjusted_payment_over_there_is_nothing_below(nil, lines, plain):
  match lines:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case M.Line{+date, +paid, +adjusted, +low}:
          add_cong(Laws.below_one(nil, paid, adjusted), 0n, Laws.below(nil, M.against_adjusted(rest)), 0n,
            below_over(nil, paid, adjusted, N.Bool.and_l(Nat.is_le(adjusted, paid), Laws.none_over(rest), plain)),
            Laws.with_no_adjusted_payment_over_there_is_nothing_below(nil, rest, N.Bool.and_r(Nat.is_le(adjusted, paid), Laws.none_over(rest), plain)))

# Which option
# ------------

law rows_known:
  for +rows: +List<M.Row>
  {M.has_rows(rows) == Laws.some_row(rows) : Bool}

def rows_known(rows):
  match rows:
    case Nil{}:
      {==}
    case row <> rest:
      {==}

law settle_known:
  for +settles: +List<M.Settle>
  {M.any_settle(settles) == Laws.some_settlement(settles) : Bool}

def settle_known(settles):
  match settles:
    case Nil{}:
      {==}
    case settle <> rest:
      {==}

law sums_known:
  for +settles: +List<M.Settle>
  {M.all_sums(settles) == Laws.every_sum_given(settles) : Bool}

def sums_known(settles):
  match settles:
    case Nil{}:
      {==}
    case settle <> +rest:
      match settle:
        case M.Settle{date, full, paid, paid_on}:
          match paid:
            case M.Nope{}:
              {==}
            case M.Has{sum}:
              sums_known(rest)

def pick_day(full: Bool, date: M.Date, other: M.Date) -> M.Date:
  match full:
    case True{}:
      date
    case False{}:
      other

law day_same:
  for +full: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +rest: +List<M.Settle>
  for +redr: M.Date
  {pick_day(full, date, Laws.settled_day(rest, redr)) == Laws.settled_day(M.Settle{date, full, paid, paid_on} <> rest, redr) : M.Date}

def day_same(full, date, paid, paid_on, rest, redr):
  match full:
    case True{}:
      {==}
    case False{}:
      {==}

law day_pick:
  for +full: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +rest: M.Full
  for +redr: M.Date
  for +other: M.Date
  for +h: {M.cut_off(rest, redr) == other : M.Date}
  {M.cut_off(M.full_pick(full, date, paid, paid_on, rest), redr) == pick_day(full, date, other) : M.Date}

def day_pick(full, date, paid, paid_on, rest, redr, other, h):
  match full:
    case True{}:
      {==}
    case False{}:
      h

law day_known:
  for +settles: +List<M.Settle>
  for +redr: M.Date
  {M.cut_off(M.full_of(settles), redr) == Laws.settled_day(settles, redr) : M.Date}

def day_known(settles, redr):
  match settles:
    case Nil{}:
      {==}
    case settle <> +rest:
      match settle:
        case M.Settle{+date, +full, +paid, +paid_on}:
          Equal.trans(M.Date, M.cut_off(M.full_pick(full, date, paid, paid_on, M.full_of(rest)), redr), pick_day(full, date, Laws.settled_day(rest, redr)), Laws.settled_day(M.Settle{date, full, paid, paid_on} <> rest, redr),
            day_pick(full, date, paid, paid_on, M.full_of(rest), redr, Laws.settled_day(rest, redr), day_known(rest, redr)),
            day_same(full, date, paid, paid_on, rest, redr))

law paid_shown:
  for +paid: M.Paid
  {M.was_paid(paid) == Laws.payment_shown(paid) : Bool}

def paid_shown(paid):
  match paid:
    case M.Unpaid{}:
      {==}
    case M.Paid{date, pence}:
      {==}

law payments_known:
  for +day: M.Date
  for +rows: +List<M.Row>
  {M.all_paid_to(day, rows) == Laws.every_payment_shown(day, rows) : Bool}

def payments_known(day, rows):
  match rows:
    case Nil{}:
      {==}
    case row <> +rest:
      match row:
        case M.Row{+due, pence, fixed, +paid, gb, ge}:
          %paid_shown(paid) : {Bool.and(Bool.or(Bool.not(M.no_later(due, day)), M.was_paid(paid)), M.all_paid_to(day, rest)) == Bool.and(Bool.or(Bool.not(M.no_later(due, day)), _), Laws.every_payment_shown(day, rest)) : Bool}
          Equal.cong(Bool, Bool, z => Bool.and(Bool.or(Bool.not(M.no_later(due, day)), M.was_paid(paid)), z), M.all_paid_to(day, rest), Laws.every_payment_shown(day, rest), payments_known(day, rest))

law one_two:
  for +both: Bool
  {M.option_pick(True{}, both) == Laws.one_or_two(both) : Nat}

def one_two(both):
  match both:
    case True{}:
      {==}
    case False{}:
      {==}

law picked:
  for +contract: Bool
  for +early: Bool
  for +actual: Bool
  {M.option_pick(contract, Bool.and(early, actual)) == Laws.which_option(contract, early, actual) : Nat}

def picked(contract, early, actual):
  match contract:
    case False{}:
      {==}
    case True{}:
      one_two(Bool.and(early, actual))

def Laws.the_option_is_the_one_the_rules_say(rows, settles, redr):
  +day = M.cut_off(M.full_of(settles), redr)
  +want = Laws.settled_day(settles, redr)
  %day_known(settles, redr) : {M.option_of(rows, settles, redr) == Laws.which_option(Laws.some_row(rows), Laws.some_settlement(settles), Bool.and(Laws.every_sum_given(settles), Laws.every_payment_shown(_, rows))) : Nat}
  %payments_known(day, rows) : {M.option_of(rows, settles, redr) == Laws.which_option(Laws.some_row(rows), Laws.some_settlement(settles), Bool.and(Laws.every_sum_given(settles), _)) : Nat}
  %sums_known(settles) : {M.option_of(rows, settles, redr) == Laws.which_option(Laws.some_row(rows), Laws.some_settlement(settles), Bool.and(_, M.all_paid_to(day, rows))) : Nat}
  %settle_known(settles) : {M.option_of(rows, settles, redr) == Laws.which_option(Laws.some_row(rows), _, Bool.and(M.all_sums(settles), M.all_paid_to(day, rows))) : Nat}
  %rows_known(rows) : {M.option_of(rows, settles, redr) == Laws.which_option(_, M.any_settle(settles), Bool.and(M.all_sums(settles), M.all_paid_to(day, rows))) : Nat}
  picked(M.has_rows(rows), M.any_settle(settles), Bool.and(M.all_sums(settles), M.all_paid_to(day, rows)))

# After a full settlement
# -----------------------

def due_flag(row: M.Row, day: M.Date) -> Bool:
  match row:
    case M.Row{due, pence, fixed, paid, gb, ge}:
      M.no_later(due, day)

law kept_due:
  for +on: Bool
  for +day: M.Date
  for +row: M.Row
  for +rest: +List<M.Row>
  for +hon: {due_flag(row, day) == on : Bool}
  for +h: {Laws.all_due_by(day, rest) == True{} : Bool}
  {Laws.all_due_by(day, M.keep_row(on, row, rest)) == True{} : Bool}

def kept_due(on, day, row, rest, hon, h):
  match on:
    case False{}:
      h
    case True{}:
      match row:
        case M.Row{+due, +pence, +fixed, +paid, +gb, +ge}:
          N.Bool.and_true(M.no_later(due, day), Laws.all_due_by(day, rest), hon, h)

def Laws.no_instalment_due_after_the_settlement_is_kept(day, rows):
  match rows:
    case Nil{}:
      {==}
    case row <> +rest:
      match row:
        case M.Row{+due, +pence, +fixed, +paid, +gb, +ge}:
          kept_due(M.no_later(due, day), day, M.Row{due, pence, fixed, paid, gb, ge}, M.up_to(day, rest), {==}, Laws.no_instalment_due_after_the_settlement_is_kept(day, rest))

law last_join:
  for +xs: +List<M.Line>
  for +date: M.Date
  for +paid: Nat
  for +adjusted: Nat
  for +low: Nat
  for +other: M.Date
  {Laws.last_day(M.join(xs, M.Line{date, paid, adjusted, low} <> Nil{}), other) == date : M.Date}

def last_join(xs, date, paid, adjusted, low, other):
  match xs:
    case Nil{}:
      {==}
    case line <> +rest:
      match line:
        case M.Line{+d, +p, +a, +l}:
          last_join(rest, date, paid, adjusted, low, d)

law but_last_join:
  for +xs: +List<M.Line>
  for +last: M.Line
  {Laws.all_but_last(M.join(xs, last <> Nil{})) == xs : +List<M.Line>}

def but_last_join(xs, last):
  match xs:
    case Nil{}:
      {==}
    case line <> +rest:
      match rest:
        case Nil{}:
          {==}
        case +next <> +more:
          Equal.cong(+List<M.Line>, +List<M.Line>, z => line <> z, Laws.all_but_last(M.join(next <> more, last <> Nil{})), next <> more, but_last_join(next <> more, last))

law last_line:
  for +actual: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +day: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  for +body: +List<M.Line>
  for +before: Nat
  for +ia: Nat
  for +ib: Nat
  for +ie: Nat
  {Laws.last_day(Laws.lines_of(M.full_made(M.full_line(actual, date, paid, a, b, e), day, body, before, ia, ib, ie)), date) == date : M.Date}

def last_line(actual, date, paid, day, a, b, e, body, before, ia, ib, ie):
  match actual:
    case True{}:
      last_join(body, date, M.value_of(paid), Nat.min(b, M.value_of(paid)), e, date)
    case False{}:
      last_join(body, date, a, b, e, date)

law last_sides:
  for +a: M.Opt
  for +b: M.Opt
  for +e: M.Opt
  for +actual: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +day: M.Date
  for +body: +List<M.Line>
  for +before: Nat
  for +ia: Nat
  for +ib: Nat
  for +ie: Nat
  {Laws.last_day(Laws.lines_of(M.full_sides(a, b, e, actual, date, paid, day, body, before, ia, ib, ie)), date) == date : M.Date}

def last_sides(a, b, e, actual, date, paid, day, body, before, ia, ib, ie):
  match a:
    case M.Nope{}:
      {==}
    case M.Has{+av}:
      match b:
        case M.Nope{}:
          {==}
        case M.Has{+bv}:
          match e:
            case M.Nope{}:
              {==}
            case M.Has{+ev}:
              last_line(actual, date, paid, day, av, bv, ev, body, before, ia, ib, ie)

law last_worked:
  for +cf: M.Cfg
  for +actual: Bool
  for +alone: Bool
  for +settles: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +credit: Nat
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +history: +List<M.Line>
  for +body: +List<M.Line>
  for +before: Nat
  for +at: M.Spot
  for +ia: Nat
  for +ib: Nat
  for +ie: Nat
  {Laws.last_day(Laws.lines_of(M.full_worked(cf, actual, alone, settles, agree, rows, credit, date, paid, paid_on, history, body, before, at, ia, ib, ie)), paid_on) == paid_on : M.Date}

def last_worked(cf, actual, alone, settles, agree, rows, credit, date, paid, paid_on, history, body, before, at, ia, ib, ie):
  last_sides(M.apr_side(actual, cf, settles, agree, rows, credit, ia, M.paid_column(history), at, date),
    M.balance_on(cf, alone, settles, agree, rows, credit, ib, M.adjusted_column(history), at, date),
    M.balance_on(cf, alone, settles, agree, rows, credit, ie, M.low_column(history), at, date),
    actual, paid_on, paid, date, body, before, ia, ib, ie)

law last_if:
  for +ok: Bool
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
  {Laws.last_day(Laws.lines_of(M.full_if(ok, cf, sp, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low)), paid_on) == paid_on : M.Date}

def last_if(ok, cf, sp, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low):
  match ok:
    case False{}:
      {==}
    case True{}:
      last_worked(cf, actual, alone, settles, agree, rows, credit, date, paid, paid_on,
        M.schedule_lines(actual, given, M.up_to(date, rows), rb, re),
        M.merged(actual, given, alone, M.up_to(date, rows), settles, rb, re),
        M.spot_before(sp), sp, M.monthly(cf, xa), M.monthly(cf, xb), M.monthly(cf, Nat.mul(low, 1000n)))

def Laws.a_full_settlement_is_the_last_line(cf, day, paid, on, actual, given, alone, settles, agree, rows, credit, rb, re, xa, xb, low):
  +sp = M.spot(rows, day, agree, 0n)
  last_if(Bool.and(M.period_ok(sp), Bool.or(alone, M.parts_ok(settles, agree, rows))), cf, sp, actual, given, alone, settles, agree, rows, credit, day, paid, on, rb, re, xa, xb, low)

law prior_line:
  for +actual: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +day: M.Date
  for +a: Nat
  for +b: Nat
  for +e: Nat
  for +body: +List<M.Line>
  for +before: Nat
  for +ia: Nat
  for +ib: Nat
  for +ie: Nat
  {Laws.all_but_last(Laws.lines_of(M.full_made(M.full_line(actual, date, paid, a, b, e), day, body, before, ia, ib, ie))) == body : +List<M.Line>}

def prior_line(actual, date, paid, day, a, b, e, body, before, ia, ib, ie):
  match actual:
    case True{}:
      but_last_join(body, M.Line{date, M.value_of(paid), Nat.min(b, M.value_of(paid)), e})
    case False{}:
      but_last_join(body, M.Line{date, a, b, e})

law prior_sides:
  for +a: M.Opt
  for +b: M.Opt
  for +e: M.Opt
  for +actual: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +day: M.Date
  for +body: +List<M.Line>
  for +before: Nat
  for +ia: Nat
  for +ib: Nat
  for +ie: Nat
  for +worked: {Laws.no_lines(Laws.lines_of(M.full_sides(a, b, e, actual, date, paid, day, body, before, ia, ib, ie))) == False{} : Bool}
  {Laws.all_but_last(Laws.lines_of(M.full_sides(a, b, e, actual, date, paid, day, body, before, ia, ib, ie))) == body : +List<M.Line>}

def prior_sides(a, b, e, actual, date, paid, day, body, before, ia, ib, ie, worked):
  match a:
    case M.Nope{}:
      Empty.absurd({Nil{} == body : +List<M.Line>}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, worked)))
    case M.Has{+av}:
      match b:
        case M.Nope{}:
          Empty.absurd({Nil{} == body : +List<M.Line>}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, worked)))
        case M.Has{+bv}:
          match e:
            case M.Nope{}:
              Empty.absurd({Nil{} == body : +List<M.Line>}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, worked)))
            case M.Has{+ev}:
              prior_line(actual, date, paid, day, av, bv, ev, body, before, ia, ib, ie)

law prior_worked:
  for +cf: M.Cfg
  for +actual: Bool
  for +alone: Bool
  for +settles: +List<M.Settle>
  for +agree: M.Date
  for +rows: +List<M.Row>
  for +credit: Nat
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +history: +List<M.Line>
  for +body: +List<M.Line>
  for +before: Nat
  for +at: M.Spot
  for +ia: Nat
  for +ib: Nat
  for +ie: Nat
  for +worked: {Laws.no_lines(Laws.lines_of(M.full_worked(cf, actual, alone, settles, agree, rows, credit, date, paid, paid_on, history, body, before, at, ia, ib, ie))) == False{} : Bool}
  {Laws.all_but_last(Laws.lines_of(M.full_worked(cf, actual, alone, settles, agree, rows, credit, date, paid, paid_on, history, body, before, at, ia, ib, ie))) == body : +List<M.Line>}

def prior_worked(cf, actual, alone, settles, agree, rows, credit, date, paid, paid_on, history, body, before, at, ia, ib, ie, worked):
  prior_sides(M.apr_side(actual, cf, settles, agree, rows, credit, ia, M.paid_column(history), at, date),
    M.balance_on(cf, alone, settles, agree, rows, credit, ib, M.adjusted_column(history), at, date),
    M.balance_on(cf, alone, settles, agree, rows, credit, ie, M.low_column(history), at, date),
    actual, paid_on, paid, date, body, before, ia, ib, ie, worked)

law prior_if:
  for +ok: Bool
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
  for +worked: {Laws.no_lines(Laws.lines_of(M.full_if(ok, cf, sp, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low))) == False{} : Bool}
  {Laws.all_but_last(Laws.lines_of(M.full_if(ok, cf, sp, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low))) == M.merged(actual, given, alone, M.up_to(date, rows), settles, rb, re) : +List<M.Line>}

def prior_if(ok, cf, sp, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low, worked):
  match ok:
    case False{}:
      Empty.absurd({Nil{} == M.merged(actual, given, alone, M.up_to(date, rows), settles, rb, re) : +List<M.Line>}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, worked)))
    case True{}:
      prior_worked(cf, actual, alone, settles, agree, rows, credit, date, paid, paid_on,
        M.schedule_lines(actual, given, M.up_to(date, rows), rb, re),
        M.merged(actual, given, alone, M.up_to(date, rows), settles, rb, re),
        M.spot_before(sp), sp, M.monthly(cf, xa), M.monthly(cf, xb), M.monthly(cf, Nat.mul(low, 1000n)), worked)

def Laws.before_a_full_settlement_come_only_the_instalments_due_by_it(cf, day, paid, on, actual, given, alone, settles, agree, rows, credit, rb, re, xa, xb, low, worked):
  +sp = M.spot(rows, day, agree, 0n)
  prior_if(Bool.and(M.period_ok(sp), Bool.or(alone, M.parts_ok(settles, agree, rows))), cf, sp, actual, given, alone, settles, agree, rows, credit, day, paid, on, rb, re, xa, xb, low, worked)

# The readings on a schedule
# --------------------------

law hy_keeps:
  for +wanted: Bool
  for +ans: M.Ans
  for +hy: M.Hy
  {Laws.decided(M.apply_if(wanted, ans, hy)) == Laws.decided(ans) : Laws.Decided}

def hy_keeps(wanted, ans, hy):
  match wanted:
    case False{}:
      {==}
    case True{}:
      match ans:
        case M.Ans{scope, scase, nc, info, remedy, c, old, res}:
          {==}

law finished_decided:
  for +got: M.Got
  for +wanted: Bool
  for +bad_part: Bool
  for +ans: M.Ans
  for +option: Nat
  for +comm: Nat
  for +au: Bool
  for +su: Bool
  {Laws.decided(Laws.ans_of(M.finished(got, wanted, bad_part, ans, option, comm, au, su))) == Laws.decided(ans) : Laws.Decided}

def finished_decided(got, wanted, bad_part, ans, option, comm, au, su):
  match got:
    case M.Got{+bad, +hy, +work}:
      match bad_part:
        case True{}:
          {==}
        case False{}:
          hy_keeps(wanted, ans, hy)

law over_decided:
  for +ans: M.Ans
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +option: Nat
  for +bad_part: Bool
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  for +st: M.Setting
  for +show: Bool
  {Laws.decided(Laws.ans_of(M.over_schedule(ans, cf, facts, rd, option, bad_part, rows, settles, st, show))) == Laws.decided(ans) : Laws.Decided}

def over_decided(ans, cf, facts, rd, option, bad_part, rows, settles, st, show):
  +wanted = Bool.and(M.is_fig(M.hy_of(ans)), Bool.not(bad_part))
  finished_decided(M.got_if(wanted, cf, facts, rd, option, rows, settles, st, show, M.hy_of(ans), M.c_of(ans)), wanted, bad_part, ans, option, M.comm_of(facts),
    Bool.and(Nat.is_eq(option, 2n), M.any_paid(rows)), Bool.and(Bool.not(Nat.is_eq(option, 1n)), M.any_sum(settles)))

def Laws.a_schedule_never_changes_what_is_decided(cf, facts, rd, rows, settles, st, show):
  +option = M.option_of(rows, settles, M.redress_of(facts))
  over_decided(M.assess_cf(cf, facts, rd), cf, facts, rd, option, Bool.and(M.any_part(settles), Bool.not(Nat.is_eq(option, 1n))), rows, settles, st, show)

law finished_unwanted:
  for +got: M.Got
  for +bad_part: Bool
  for +ans: M.Ans
  for +option: Nat
  for +comm: Nat
  for +au: Bool
  for +su: Bool
  {Laws.ans_of(M.finished(got, False{}, bad_part, ans, option, comm, au, su)) == ans : M.Ans}

def finished_unwanted(got, bad_part, ans, option, comm, au, su):
  match got:
    case M.Got{+bad, +hy, +work}:
      match bad_part:
        case True{}:
          {==}
        case False{}:
          {==}

law over_unwanted:
  for +ans: M.Ans
  for +cf: M.Cfg
  for +facts: M.Facts
  for +rd: M.Readings
  for +option: Nat
  for +bad_part: Bool
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  for +st: M.Setting
  for +show: Bool
  for +none: {M.is_fig(M.hy_of(ans)) == False{} : Bool}
  {Laws.ans_of(M.over_schedule(ans, cf, facts, rd, option, bad_part, rows, settles, st, show)) == ans : M.Ans}

def over_unwanted(ans, cf, facts, rd, option, bad_part, rows, settles, st, show, none):
  %Equal.sym(Bool, M.is_fig(M.hy_of(ans)), False{}, none) : {Laws.ans_of(M.finished(M.got_if(Bool.and(_, Bool.not(bad_part)), cf, facts, rd, option, rows, settles, st, show, M.hy_of(ans), M.c_of(ans)), Bool.and(_, Bool.not(bad_part)), bad_part, ans, option, M.comm_of(facts), Bool.and(Nat.is_eq(option, 2n), M.any_paid(rows)), Bool.and(Bool.not(Nat.is_eq(option, 1n)), M.any_sum(settles)))) == ans : M.Ans}
  finished_unwanted(M.got_if(False{}, cf, facts, rd, option, rows, settles, st, show, M.hy_of(ans), M.c_of(ans)), bad_part, ans, option, M.comm_of(facts),
    Bool.and(Nat.is_eq(option, 2n), M.any_paid(rows)), Bool.and(Bool.not(Nat.is_eq(option, 1n)), M.any_sum(settles)))

def Laws.where_the_formula_gives_no_hybrid_figure_a_schedule_changes_nothing(cf, facts, rd, rows, settles, st, show, none):
  +option = M.option_of(rows, settles, M.redress_of(facts))
  over_unwanted(M.assess_cf(cf, facts, rd), cf, facts, rd, option, Bool.and(M.any_part(settles), Bool.not(Nat.is_eq(option, 1n))), rows, settles, st, show, none)

# The 8% table
# ------------

law zero_left:
  for +a: Nat
  for +b: Nat
  for +h: {Nat.add(a, b) == 0n : Nat}
  {a == 0n : Nat}

def zero_left(a, b, h):
  match a:
    case 0n:
      {==}
    case 1n+x:
      Empty.absurd({1n+x == 0n : Nat}, N.Bool.false_is_not_true(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), Nat.add(1n+x, b), 0n, h)))

law zero_right:
  for +a: Nat
  for +b: Nat
  for +h: {Nat.add(a, b) == 0n : Nat}
  {b == 0n : Nat}

def zero_right(a, b, h):
  Equal.trans(Nat, b, Nat.add(a, b), 0n,
    Equal.cong(Nat, Nat, z => Nat.add(z, b), 0n, a, Equal.sym(Nat, a, 0n, zero_left(a, b, h))),
    h)

law none_below_days:
  for +nil: Bool
  for +tbl: +List<Nat>
  for +redr: M.Date
  for +gaps: +List<M.Gap>
  for +h: {Laws.below(nil, gaps) == 0n : Nat}
  {Laws.days_below(nil, tbl, redr, gaps) == 0n : Nat}

def none_below_days(nil, tbl, redr, gaps, h):
  match gaps:
    case Nil{}:
      {==}
    case gap <> +rest:
      match gap:
        case M.Gap{+date, +paid, +other}:
          +one = Laws.below_one(nil, paid, other)
          add_cong(Nat.mul(one, Nat.mul(2n, M.between(tbl, date, redr))), 0n, Laws.days_below(nil, tbl, redr, rest), 0n,
            Equal.cong(Nat, Nat, z => Nat.mul(z, Nat.mul(2n, M.between(tbl, date, redr))), one, 0n, zero_left(one, Laws.below(nil, rest), h)),
            none_below_days(nil, tbl, redr, rest, zero_right(one, Laws.below(nil, rest), h)))

law more_days:
  for +redr: M.Date
  for +gaps: +List<M.Gap>
  {Nat.is_le(Laws.days_above(M.rates(), redr, gaps), Laws.days_above(M.rates_eight(), redr, gaps)) == True{} : Bool}

def more_days(redr, gaps):
  match gaps:
    case Nil{}:
      {==}
    case gap <> +rest:
      match gap:
        case M.Gap{+date, +paid, +other}:
          +over = Nat.sub(paid, other)
          +low = M.between(M.rates(), date, redr)
          +high = M.between(M.rates_eight(), date, redr)
          N.Nat.add_le_add(Nat.mul(over, Nat.mul(2n, low)), Nat.mul(over, Nat.mul(2n, high)), Laws.days_above(M.rates(), redr, rest), Laws.days_above(M.rates_eight(), redr, rest),
            le_mul_l(Nat.mul(2n, low), Nat.mul(2n, high), over, le_mul_l(low, high, 2n, Laws.the_eight_percent_table_gives_no_fewer_units_between_two_dates(date, redr))),
            more_days(redr, rest))

def Laws.with_nothing_below_the_eight_percent_table_never_lowers_a_schedules_shortfall(steps, kp, redr, nil, gaps, none):
  +up = Laws.above(gaps)
  +down = Laws.below(nil, gaps)
  +c1 = Laws.days_above(M.rates(), redr, gaps)
  +d1 = Laws.days_below(nil, M.rates(), redr, gaps)
  +c2 = Laws.days_above(M.rates_eight(), redr, gaps)
  +d2 = Laws.days_below(nil, M.rates_eight(), redr, gaps)
  +n1 = M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.rates(), redr, nil, gaps, M.nothing()))
  +n2 = M.net_of(1n+kp, M.tally_of(steps, Nat.add(1n+kp, 1n+kp), M.rates_eight(), redr, nil, gaps, M.nothing()))
  +same = Equal.trans(Nat, d2, 0n, d1,
    none_below_days(nil, M.rates_eight(), redr, gaps, none),
    Equal.sym(Nat, d1, 0n, none_below_days(nil, M.rates(), redr, gaps, none)))
  +le = exact_mono(kp, up, down, c1, d1, up, down, c2, d2, N.Nat.le_refl(up), N.Nat.le_refl(down), more_days(redr, gaps),
    Equal.trans(Bool, Nat.is_le(d2, d1), Nat.is_le(d1, d1), True{},
      Equal.cong(Nat, Bool, z => Nat.is_le(z, d1), d2, d1, same),
      N.Nat.le_refl(d1)))
  %Equal.sym(Nat, n1, exact_net(kp, up, down, c1, d1), Laws.the_shortfall_is_the_exact_figure_rounded_half_up_once(steps, kp, M.rates(), redr, nil, gaps)) : {Nat.is_le(_, n2) == True{} : Bool}
  %Equal.sym(Nat, n2, exact_net(kp, up, down, c2, d2), Laws.the_shortfall_is_the_exact_figure_rounded_half_up_once(steps, kp, M.rates_eight(), redr, nil, gaps)) : {Nat.is_le(exact_net(kp, up, down, c1, d1), _) == True{} : Bool}
  le

# The lines each payment and settlement gives
# -------------------------------------------

def Laws.each_payment_gives_the_line_the_rules_say(actual, given, due, pence, fixed, paid, gb, ge, rb, re):
  match actual:
    case False{}:
      {==}
    case True{}:
      match paid:
        case M.Unpaid{}:
          {==}
        case M.Paid{date, got}:
          {==}

law held_if:
  for +on: Bool
  for +level: Nat
  for +fixed: Nat
  {Nat.add(M.pick(on, 0n, level), fixed) == Nat.add(Laws.turning_part(on, level), fixed) : Nat}

def held_if(on, level, fixed):
  match on:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.a_part_that_does_not_turn_on_the_rate_is_held(pence, fixed, level, own):
  held_if(Nat.is_lt(fixed, pence), level, fixed)

# The reworked instalment with any fixed parts
# --------------------------------------------

law list_if_val:
  for +turns: Bool
  for +next: +List<Nat>
  for +bp: Nat
  {Laws.val(M.list_if(turns, next), 1n+(1n+bp)) == Laws.one_if(turns, Laws.val(next, 1n+(1n+bp))) : Nat}

def list_if_val(turns, next, bp):
  match turns:
    case True{}:
      {==}
    case False{}:
      {==}

law rework_branch:
  for +fits: Bool
  for +bits: Nat
  for +p: Nat
  for +bp: Nat
  for +power: +List<Nat>
  for +ones: +List<Nat>
  for +held: +List<Nat>
  for +up: Nat
  for +figure: Nat
  for +so: {Laws.small(ones, 1n+bp) == True{} : Bool}
  for +hU: {Laws.val(ones, 1n+(1n+bp)) == 1n+up : Nat}
  for +hq: {Nat.div(Nat.sub(Laws.val(M.muladd(power, Nat.mul(2n, p), ones, 0n, 1n+(1n+bp)), 1n+(1n+bp)), Laws.val(M.muladd(held, 2n, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp))), 1n+(1n+Nat.mul(up, 2n))) == figure : Nat}
  {M.level_if(fits, bits, p, power, ones, held, 1n+(1n+bp)) == Laws.exact_rework(fits, bits, figure) : M.Opt}

def rework_branch(fits, bits, p, bp, power, ones, held, up, figure, so, hU, hq):
  match fits:
    case False{}:
      {==}
    case True{}:
      +b = Nat.add(2n, bp)
      bounded_val(ones, M.muladd(held, 2n, Nil{}, 0n, b), M.muladd(power, Nat.mul(2n, p), ones, 0n, b), bits, bp, up, figure, so, muladd_small(power, Nat.mul(2n, p), ones, 0n, bp), hU, hq)

law rework_close:
  for +p: Nat
  for +bits: Nat
  for +bp: Nat
  for +power: +List<Nat>
  for +ones: +List<Nat>
  for +held: +List<Nat>
  for +wp: Nat
  for +wd: Nat
  for +wo: Nat
  for +wh: Nat
  for +hp: {Laws.val(power, 1n+(1n+bp)) == wp : Nat}
  for +ho: {Laws.val(ones, 1n+(1n+bp)) == wo : Nat}
  for +hh: {Laws.val(held, 1n+(1n+bp)) == wh : Nat}
  for +so: {Laws.small(ones, 1n+bp) == True{} : Bool}
  for +sh: {Laws.small(held, 1n+bp) == True{} : Bool}
  for +some: {Nat.is_le(1n, wo) == True{} : Bool}
  {M.level_if(M.no_more(held, M.muladd(power, p, Nil{}, 0n, 1n+(1n+bp))), bits, p, power, ones, held, 1n+(1n+bp)) == Laws.exact_rework(Nat.is_le(wh, Nat.mul(wp, p)), bits, Nat.div(Nat.sub(Nat.add(Nat.mul(wp, Nat.mul(2n, p)), wo), Nat.mul(wh, 2n)), Nat.mul(wo, 2n))) : M.Opt}

def rework_close(p, bits, bp, power, ones, held, wp, wd, wo, wh, hp, ho, hh, so, sh, some):
  +b = Nat.add(2n, bp)
  +mp = M.muladd(power, p, Nil{}, 0n, b)
  +emp = Equal.trans(Nat, Laws.val(mp, b), Nat.mul(Laws.val(power, b), p), Nat.mul(wp, p),
    times_val(power, p, bp),
    Equal.cong(Nat, Nat, z => Nat.mul(z, p), Laws.val(power, b), wp, hp))
  +test = Equal.trans(Bool, M.no_more(held, mp), Nat.is_le(Laws.val(held, b), Laws.val(mp, b)), Nat.is_le(wh, Nat.mul(wp, p)),
    Equal.cong(Cmp, Bool, z => Cmp.is_le(z), M.cmp(held, mp), Nat.cmp(Laws.val(held, b), Laws.val(mp, b)), cmp_val(held, mp, bp, sh, muladd_small(power, p, Nil{}, 0n, bp))),
    Equal.trans(Bool, Nat.is_le(Laws.val(held, b), Laws.val(mp, b)), Nat.is_le(wh, Laws.val(mp, b)), Nat.is_le(wh, Nat.mul(wp, p)),
      Equal.cong(Nat, Bool, z => Nat.is_le(z, Laws.val(mp, b)), Laws.val(held, b), wh, hh),
      Equal.cong(Nat, Bool, z => Nat.is_le(wh, z), Laws.val(mp, b), Nat.mul(wp, p), emp)))
  +fl = M.muladd(held, 2n, Nil{}, 0n, b)
  +nl = M.muladd(power, Nat.mul(2n, p), ones, 0n, b)
  +up = Nat.sub(wo, 1n)
  +eu = succ_of(wo, some)
  +hU = Equal.trans(Nat, Laws.val(ones, b), wo, 1n+up, ho, eu)
  +en = Equal.trans(Nat, Laws.val(nl, b), Nat.add(Nat.mul(Laws.val(power, b), Nat.mul(2n, p)), Laws.val(ones, b)), Nat.add(Nat.mul(wp, Nat.mul(2n, p)), wo),
    plus_val(power, Nat.mul(2n, p), ones, bp),
    add_cong(Nat.mul(Laws.val(power, b), Nat.mul(2n, p)), Nat.mul(wp, Nat.mul(2n, p)), Laws.val(ones, b), wo,
      Equal.cong(Nat, Nat, z => Nat.mul(z, Nat.mul(2n, p)), Laws.val(power, b), wp, hp),
      ho))
  +ef = Equal.trans(Nat, Laws.val(fl, b), Nat.mul(Laws.val(held, b), 2n), Nat.mul(wh, 2n),
    times_val(held, 2n, bp),
    Equal.cong(Nat, Nat, z => Nat.mul(z, 2n), Laws.val(held, b), wh, hh))
  +top = Nat.add(Nat.mul(wp, Nat.mul(2n, p)), wo)
  +off = Nat.mul(wh, 2n)
  +half = Equal.trans(Nat, 1n+(1n+Nat.mul(up, 2n)), Nat.mul(1n+up, 2n), Nat.mul(wo, 2n),
    {==},
    Equal.cong(Nat, Nat, z => Nat.mul(z, 2n), 1n+up, wo, Equal.sym(Nat, wo, 1n+up, eu)))
  +hq = eq_trans3(Nat, Nat.div(Nat.sub(Laws.val(nl, b), Laws.val(fl, b)), 1n+(1n+Nat.mul(up, 2n))), Nat.div(Nat.sub(top, Laws.val(fl, b)), 1n+(1n+Nat.mul(up, 2n))), Nat.div(Nat.sub(top, off), 1n+(1n+Nat.mul(up, 2n))), Nat.div(Nat.sub(top, off), Nat.mul(wo, 2n)),
    Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(z, Laws.val(fl, b)), 1n+(1n+Nat.mul(up, 2n))), Laws.val(nl, b), top, en),
    Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(top, z), 1n+(1n+Nat.mul(up, 2n))), Laws.val(fl, b), off, ef),
    Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(top, off), z), 1n+(1n+Nat.mul(up, 2n)), Nat.mul(wo, 2n), half))
  %Equal.sym(Bool, M.no_more(held, mp), Nat.is_le(wh, Nat.mul(wp, p)), test) : {M.level_if(_, bits, p, power, ones, held, b) == Laws.exact_rework(Nat.is_le(wh, Nat.mul(wp, p)), bits, Nat.div(Nat.sub(top, off), Nat.mul(wo, 2n))) : M.Opt}
  rework_branch(Nat.is_le(wh, Nat.mul(wp, p)), bits, p, bp, power, ones, held, up, Nat.div(Nat.sub(top, off), Nat.mul(wo, 2n)), so, hU, hq)

law rework_all:
  for +rows: +List<M.Row>
  for +q: Nat
  for +d: Nat
  for +p: Nat
  for +bits: Nat
  for +bp: Nat
  for +power: +List<Nat>
  for +dpow: +List<Nat>
  for +ones: +List<Nat>
  for +held: +List<Nat>
  for +wp: Nat
  for +wd: Nat
  for +wo: Nat
  for +wh: Nat
  for +hp: {Laws.val(power, 1n+(1n+bp)) == wp : Nat}
  for +hd: {Laws.val(dpow, 1n+(1n+bp)) == wd : Nat}
  for +ho: {Laws.val(ones, 1n+(1n+bp)) == wo : Nat}
  for +hh: {Laws.val(held, 1n+(1n+bp)) == wh : Nat}
  for +so: {Laws.small(ones, 1n+bp) == True{} : Bool}
  for +sh: {Laws.small(held, 1n+bp) == True{} : Bool}
  for +some: {Nat.is_le(1n, Laws.ones_of(Laws.worth(rows, Laws.Worth{wp, wd, wo, wh}, q, d))) == True{} : Bool}
  {M.level_from(M.bank(rows, M.Bank{power, dpow, ones, held}, q, d, 1n+(1n+bp)), bits, p, 1n+(1n+bp)) == Laws.exact_rework(Laws.held_fits(Laws.worth(rows, Laws.Worth{wp, wd, wo, wh}, q, d), p), bits, Laws.reworked_figure(Laws.worth(rows, Laws.Worth{wp, wd, wo, wh}, q, d), p)) : M.Opt}

def rework_all(rows, q, d, p, bits, bp, power, dpow, ones, held, wp, wd, wo, wh, hp, hd, ho, hh, so, sh, some):
  match rows:
    case Nil{}:
      rework_close(p, bits, bp, power, ones, held, wp, wd, wo, wh, hp, ho, hh, so, sh, some)
    case row <> +rest:
      match row:
        case M.Row{due, pence, +fixed, paid, gb, ge}:
          +b = Nat.add(2n, bp)
          +turns = Nat.is_lt(fixed, pence)
          +next = M.muladd(dpow, d, Nil{}, 0n, b)
          +wnext = Nat.mul(wd, d)
          +hnext = Equal.trans(Nat, Laws.val(next, b), Nat.mul(Laws.val(dpow, b), d), wnext,
            times_val(dpow, d, bp),
            Equal.cong(Nat, Nat, z => Nat.mul(z, d), Laws.val(dpow, b), wd, hd))
          +hpower = Equal.trans(Nat, Laws.val(M.muladd(power, q, Nil{}, 0n, b), b), Nat.mul(Laws.val(power, b), q), Nat.mul(wp, q),
            times_val(power, q, bp),
            Equal.cong(Nat, Nat, z => Nat.mul(z, q), Laws.val(power, b), wp, hp))
          +ladd = M.list_if(turns, next)
          +hadd = Equal.trans(Nat, Laws.val(ladd, b), Laws.one_if(turns, Laws.val(next, b)), Laws.one_if(turns, wnext),
            list_if_val(turns, next, bp),
            Equal.cong(Nat, Nat, z => Laws.one_if(turns, z), Laws.val(next, b), wnext, hnext))
          +newones = M.muladd(ones, q, ladd, 0n, b)
          +hones = Equal.trans(Nat, Laws.val(newones, b), Nat.add(Nat.mul(Laws.val(ones, b), q), Laws.val(ladd, b)), Nat.add(Nat.mul(wo, q), Laws.one_if(turns, wnext)),
            plus_val(ones, q, ladd, bp),
            add_cong(Nat.mul(Laws.val(ones, b), q), Nat.mul(wo, q), Laws.val(ladd, b), Laws.one_if(turns, wnext),
              Equal.cong(Nat, Nat, z => Nat.mul(z, q), Laws.val(ones, b), wo, ho),
              hadd))
          +fix = M.muladd(next, fixed, Nil{}, 0n, b)
          +hfix = Equal.trans(Nat, Laws.val(fix, b), Nat.mul(Laws.val(next, b), fixed), Nat.mul(wnext, fixed),
            times_val(next, fixed, bp),
            Equal.cong(Nat, Nat, z => Nat.mul(z, fixed), Laws.val(next, b), wnext, hnext))
          +newheld = M.muladd(held, q, fix, 0n, b)
          +hheld = Equal.trans(Nat, Laws.val(newheld, b), Nat.add(Nat.mul(Laws.val(held, b), q), Laws.val(fix, b)), Nat.add(Nat.mul(wh, q), Nat.mul(wnext, fixed)),
            plus_val(held, q, fix, bp),
            add_cong(Nat.mul(Laws.val(held, b), q), Nat.mul(wh, q), Laws.val(fix, b), Nat.mul(wnext, fixed),
              Equal.cong(Nat, Nat, z => Nat.mul(z, q), Laws.val(held, b), wh, hh),
              hfix))
          rework_all(rest, q, d, p, bits, bp, M.muladd(power, q, Nil{}, 0n, b), next, newones, newheld,
            Nat.mul(wp, q), wnext, Nat.add(Nat.mul(wo, q), Laws.one_if(turns, wnext)), Nat.add(Nat.mul(wh, q), Nat.mul(wnext, fixed)),
            hpower, hnext, hones, hheld, muladd_small(ones, q, ladd, 0n, bp), muladd_small(held, q, fix, 0n, bp), some)

# A bank's four figures as numbers.
def worth_in(bk: M.Bank, +b: Nat) -> Laws.Worth:
  match bk:
    case M.Bank{power, dpow, ones, held}:
      Laws.Worth{Laws.val(power, b), Laws.val(dpow, b), Laws.val(ones, b), Laws.val(held, b)}

def bank_small(bk: M.Bank, +bp: Nat) -> Bool:
  match bk:
    case M.Bank{power, dpow, ones, held}:
      Bool.and(Laws.small(ones, 1n+bp), Laws.small(held, 1n+bp))

law worth_same:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for +a2: Nat
  for +b2: Nat
  for +c2: Nat
  for +d2: Nat
  for +ea: {a == a2 : Nat}
  for +eb: {b == b2 : Nat}
  for +ec: {c == c2 : Nat}
  for +ed: {d == d2 : Nat}
  {Laws.Worth{a, b, c, d} == Laws.Worth{a2, b2, c2, d2} : Laws.Worth}

def worth_same(a, b, c, d, a2, b2, c2, d2, ea, eb, ec, ed):
  %ea : {Laws.Worth{a, b, c, d} == Laws.Worth{_, b2, c2, d2} : Laws.Worth}
  %eb : {Laws.Worth{a, b, c, d} == Laws.Worth{a, _, c2, d2} : Laws.Worth}
  %ec : {Laws.Worth{a, b, c, d} == Laws.Worth{a, b, _, d2} : Laws.Worth}
  %ed : {Laws.Worth{a, b, c, d} == Laws.Worth{a, b, c, _} : Laws.Worth}
  {==}

law stepped_worth:
  for +bk: M.Bank
  for +q: Nat
  for +d: Nat
  for +turns: Bool
  for +fixed: Nat
  for +bp: Nat
  {worth_in(M.bank_step(bk, q, d, turns, fixed, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.worth_step(worth_in(bk, 1n+(1n+bp)), q, d, turns, fixed) : Laws.Worth}

def stepped_worth(bk, q, d, turns, fixed, bp):
  match bk:
    case M.Bank{+power, +dpow, +ones, +held}:
      +b = Nat.add(2n, bp)
      +next = M.muladd(dpow, d, Nil{}, 0n, b)
      +wnext = Nat.mul(Laws.val(dpow, b), d)
      +hnext = times_val(dpow, d, bp)
      +ladd = M.list_if(turns, next)
      +hadd = Equal.trans(Nat, Laws.val(ladd, b), Laws.one_if(turns, Laws.val(next, b)), Laws.one_if(turns, wnext),
        list_if_val(turns, next, bp),
        Equal.cong(Nat, Nat, z => Laws.one_if(turns, z), Laws.val(next, b), wnext, hnext))
      +fix = M.muladd(next, fixed, Nil{}, 0n, b)
      +hfix = Equal.trans(Nat, Laws.val(fix, b), Nat.mul(Laws.val(next, b), fixed), Nat.mul(wnext, fixed),
        times_val(next, fixed, bp),
        Equal.cong(Nat, Nat, z => Nat.mul(z, fixed), Laws.val(next, b), wnext, hnext))
      +newones = M.muladd(ones, q, ladd, 0n, b)
      +newheld = M.muladd(held, q, fix, 0n, b)
      worth_same(Laws.val(M.muladd(power, q, Nil{}, 0n, b), b), Laws.val(next, b), Laws.val(newones, b), Laws.val(newheld, b),
        Nat.mul(Laws.val(power, b), q), wnext, Nat.add(Nat.mul(Laws.val(ones, b), q), Laws.one_if(turns, wnext)), Nat.add(Nat.mul(Laws.val(held, b), q), Nat.mul(wnext, fixed)),
        times_val(power, q, bp),
        hnext,
        Equal.trans(Nat, Laws.val(newones, b), Nat.add(Nat.mul(Laws.val(ones, b), q), Laws.val(ladd, b)), Nat.add(Nat.mul(Laws.val(ones, b), q), Laws.one_if(turns, wnext)),
          plus_val(ones, q, ladd, bp),
          Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(Laws.val(ones, b), q), z), Laws.val(ladd, b), Laws.one_if(turns, wnext), hadd)),
        Equal.trans(Nat, Laws.val(newheld, b), Nat.add(Nat.mul(Laws.val(held, b), q), Laws.val(fix, b)), Nat.add(Nat.mul(Laws.val(held, b), q), Nat.mul(wnext, fixed)),
          plus_val(held, q, fix, bp),
          Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(Laws.val(held, b), q), z), Laws.val(fix, b), Nat.mul(wnext, fixed), hfix)))

law stepped_small:
  for +bk: M.Bank
  for +q: Nat
  for +d: Nat
  for +turns: Bool
  for +fixed: Nat
  for +bp: Nat
  {bank_small(M.bank_step(bk, q, d, turns, fixed, 1n+(1n+bp)), bp) == True{} : Bool}

def stepped_small(bk, q, d, turns, fixed, bp):
  match bk:
    case M.Bank{+power, +dpow, +ones, +held}:
      +b = Nat.add(2n, bp)
      +next = M.muladd(dpow, d, Nil{}, 0n, b)
      +ladd = M.list_if(turns, next)
      +fix = M.muladd(next, fixed, Nil{}, 0n, b)
      N.Bool.and_true(Laws.small(M.muladd(ones, q, ladd, 0n, b), 1n+bp), Laws.small(M.muladd(held, q, fix, 0n, b), 1n+bp),
        muladd_small(ones, q, ladd, 0n, bp), muladd_small(held, q, fix, 0n, bp))

law emptied_worth:
  for +n: Nat
  for +bk: M.Bank
  for +q: Nat
  for +d: Nat
  for +bp: Nat
  {worth_in(M.bank_empty(n, bk, q, d, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.blank_worth(n, worth_in(bk, 1n+(1n+bp)), q, d) : Laws.Worth}

def emptied_worth(n, bk, q, d, bp):
  match n:
    case 0n:
      {==}
    case 1n+j:
      +b = Nat.add(2n, bp)
      +next = M.bank_step(bk, q, d, False{}, 0n, b)
      Equal.trans(Laws.Worth, worth_in(M.bank_empty(j, next, q, d, b), b), Laws.blank_worth(j, worth_in(next, b), q, d), Laws.blank_worth(j, Laws.worth_step(worth_in(bk, b), q, d, False{}, 0n), q, d),
        emptied_worth(j, next, q, d, bp),
        Equal.cong(Laws.Worth, Laws.Worth, z => Laws.blank_worth(j, z, q, d), worth_in(next, b), Laws.worth_step(worth_in(bk, b), q, d, False{}, 0n), stepped_worth(bk, q, d, False{}, 0n, bp)))

law emptied_small:
  for +n: Nat
  for +bk: M.Bank
  for +q: Nat
  for +d: Nat
  for +bp: Nat
  for +h: {bank_small(bk, bp) == True{} : Bool}
  {bank_small(M.bank_empty(n, bk, q, d, 1n+(1n+bp)), bp) == True{} : Bool}

def emptied_small(n, bk, q, d, bp, h):
  match n:
    case 0n:
      h
    case 1n+j:
      emptied_small(j, M.bank_step(bk, q, d, False{}, 0n, 1n+(1n+bp)), q, d, bp, stepped_small(bk, q, d, False{}, 0n, bp))

# The rework from any bank whose figures are w.
law rework_from:
  for +rows: +List<M.Row>
  for +bk: M.Bank
  for +w: Laws.Worth
  for +q: Nat
  for +d: Nat
  for +p: Nat
  for +bits: Nat
  for +bp: Nat
  for +same: {worth_in(bk, 1n+(1n+bp)) == w : Laws.Worth}
  for +sm: {bank_small(bk, bp) == True{} : Bool}
  for +some: {Nat.is_le(1n, Laws.ones_of(Laws.worth(rows, w, q, d))) == True{} : Bool}
  {M.level_from(M.bank(rows, bk, q, d, 1n+(1n+bp)), bits, p, 1n+(1n+bp)) == Laws.exact_rework(Laws.held_fits(Laws.worth(rows, w, q, d), p), bits, Laws.reworked_figure(Laws.worth(rows, w, q, d), p)) : M.Opt}

def rework_from(rows, bk, w, q, d, p, bits, bp, same, sm, some):
  match bk:
    case M.Bank{+power, +dpow, +ones, +held}:
      +b = Nat.add(2n, bp)
      +mine = worth_in(M.Bank{power, dpow, ones, held}, b)
      +some2 = Equal.trans(Bool, Nat.is_le(1n, Laws.ones_of(Laws.worth(rows, mine, q, d))), Nat.is_le(1n, Laws.ones_of(Laws.worth(rows, w, q, d))), True{},
        Equal.cong(Laws.Worth, Bool, z => Nat.is_le(1n, Laws.ones_of(Laws.worth(rows, z, q, d))), mine, w, same),
        some)
      %same : {M.level_from(M.bank(rows, M.Bank{power, dpow, ones, held}, q, d, b), bits, p, b) == Laws.exact_rework(Laws.held_fits(Laws.worth(rows, _, q, d), p), bits, Laws.reworked_figure(Laws.worth(rows, _, q, d), p)) : M.Opt}
      rework_all(rows, q, d, p, bits, bp, power, dpow, ones, held, Laws.val(power, b), Laws.val(dpow, b), Laws.val(ones, b), Laws.val(held, b), {==}, {==}, {==}, {==},
        N.Bool.and_l(Laws.small(ones, 1n+bp), Laws.small(held, 1n+bp), sm),
        N.Bool.and_r(Laws.small(ones, 1n+bp), Laws.small(held, 1n+bp), sm),
        some2)

def nothing_worth() -> Laws.Worth:
  Laws.Worth{1n, 1n, 0n, 0n}

def unit_bank() -> M.Bank:
  M.Bank{1n <> Nil{}, 1n <> Nil{}, Nil{}, Nil{}}

law emptied_open:
  for +n: Nat
  for +q: Nat
  for +d: Nat
  for +bp: Nat
  {worth_in(M.bank_empty(n, unit_bank(), q, d, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.blank_worth(n, Laws.Worth{1n, 1n, 0n, 0n}, q, d) : Laws.Worth}

def emptied_open(n, q, d, bp):
  +b = Nat.add(2n, bp)
  +start = nothing_worth()
  +eopen = worth_same(Laws.val(1n <> Nil{}, b), Laws.val(1n <> Nil{}, b), 0n, 0n, 1n, 1n, 0n, 0n, val_one(b), val_one(b), {==}, {==})
  Equal.trans(Laws.Worth, worth_in(M.bank_empty(n, unit_bank(), q, d, b), b), Laws.blank_worth(n, worth_in(unit_bank(), b), q, d), Laws.blank_worth(n, start, q, d),
    emptied_worth(n, unit_bank(), q, d, bp),
    Equal.cong(Laws.Worth, Laws.Worth, z => Laws.blank_worth(n, z, q, d), worth_in(unit_bank(), b), start, eopen))

# The same over a first period: empty months, then a step of fq/fd to the first row.
law rework_first:
  for +rows: +List<M.Row>
  for +empty: Nat
  for +fq: Nat
  for +fd: Nat
  for +q: Nat
  for +d: Nat
  for +p: Nat
  for +bits: Nat
  for +bp: Nat
  for +some: {Nat.is_le(1n, Laws.ones_of(Laws.dated_worth(rows, empty, fq, fd, q, d))) == True{} : Bool}
  {M.level_from(M.bank_first(rows, M.bank_empty(empty, M.Bank{1n <> Nil{}, 1n <> Nil{}, Nil{}, Nil{}}, q, d, 1n+(1n+bp)), fq, fd, q, d, 1n+(1n+bp)), bits, p, 1n+(1n+bp)) == Laws.exact_rework(Laws.held_fits(Laws.dated_worth(rows, empty, fq, fd, q, d), p), bits, Laws.reworked_figure(Laws.dated_worth(rows, empty, fq, fd, q, d), p)) : M.Opt}

def rework_first(rows, empty, fq, fd, q, d, p, bits, bp, some):
  match rows:
    case Nil{}:
      rework_from(Nil{}, M.bank_empty(empty, unit_bank(), q, d, 1n+(1n+bp)), Laws.blank_worth(empty, Laws.Worth{1n, 1n, 0n, 0n}, q, d), q, d, p, bits, bp, emptied_open(empty, q, d, bp), emptied_small(empty, unit_bank(), q, d, bp, {==}), some)
    case row <> +rest:
      match row:
        case M.Row{due, pence, +fixed, paid, gb, ge}:
          +b = Nat.add(2n, bp)
          +turns = Nat.is_lt(fixed, pence)
          +bk = M.bank_empty(empty, unit_bank(), q, d, b)
          +blank = Laws.blank_worth(empty, Laws.Worth{1n, 1n, 0n, 0n}, q, d)
          +bk1 = M.bank_step(bk, fq, fd, turns, fixed, b)
          +w1 = Laws.worth_step(blank, fq, fd, turns, fixed)
          +e1 = Equal.trans(Laws.Worth, worth_in(bk1, b), Laws.worth_step(worth_in(bk, b), fq, fd, turns, fixed), w1,
            stepped_worth(bk, fq, fd, turns, fixed, bp),
            Equal.cong(Laws.Worth, Laws.Worth, z => Laws.worth_step(z, fq, fd, turns, fixed), worth_in(bk, b), blank, emptied_open(empty, q, d, bp)))
          rework_from(rest, bk1, w1, q, d, p, bits, bp, e1, stepped_small(bk, fq, fd, turns, fixed, bp), some)

def Laws.the_reworked_instalment_is_the_exact_figure_with_the_fixed_parts_held(steps, kp, dd, bp, bits, p, x, d, unit, lead, rows, some_turn):
  +b = Nat.add(2n, bp)
  rework_first(rows, M.empty_of(lead), M.first_q(M.whole_only(lead), x, d, M.over_of(lead), unit, bits, b), M.first_d(M.whole_only(lead), d, unit), Nat.add(d, x), d, p, bits, bp, some_turn)

def Laws.the_contract_is_worked_again_at_the_rate_asked_for(twelfth, cf, p, x, lead, rows):
  match twelfth:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.the_contract_is_worked_again_at_both_lower_rates(cf, twelfth, credit, xb, xe, lead, rows):
  {==}

def Laws.a_part_settlement_is_a_line_of_its_own(alone, date, sum):
  match alone:
    case False{}:
      {==}
    case True{}:
      {==}

# Nothing lost or counted twice
# -----------------------------

law join_paid:
  for +xs: +List<M.Line>
  for +ys: +List<M.Line>
  {Laws.paid_in_lines(M.join(xs, ys)) == Nat.add(Laws.paid_in_lines(xs), Laws.paid_in_lines(ys)) : Nat}

def join_paid(xs, ys):
  match xs:
    case Nil{}:
      {==}
    case x <> rest:
      match x:
        case M.Line{date, paid, adjusted, low}:
          +all = Laws.paid_in_lines(M.join(rest, ys))
          +r = Laws.paid_in_lines(rest)
          +y = Laws.paid_in_lines(ys)
          Equal.trans(Nat, Nat.add(paid, all), Nat.add(paid, Nat.add(r, y)), Nat.add(Nat.add(paid, r), y),
            Equal.cong(Nat, Nat, z => Nat.add(paid, z), all, Nat.add(r, y), join_paid(rest, ys)),
            N.Ac.same([paid, r, y], N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.At{2n}}}, N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.At{2n}}, {==}))

law part_line_paid:
  for +alone: Bool
  for +date: M.Date
  for +paid: M.Opt
  {Laws.paid_in_lines(M.part_line(alone, date, M.value_of(paid)) <> Nil{}) == Nat.add(Laws.part_sum(False{}, paid), 0n) : Nat}

def part_line_paid(alone, date, paid):
  match alone:
    case False{}:
      match paid:
        case M.Nope{}:
          {==}
        case M.Has{sum}:
          {==}
    case True{}:
      match paid:
        case M.Nope{}:
          {==}
        case M.Has{sum}:
          {==}

# One part line kept in front of the rest adds its sum.
law kept_paid:
  for +alone: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +rest: +List<M.Line>
  {Laws.paid_in_lines(M.part_line(alone, date, M.value_of(paid)) <> rest) == Nat.add(Laws.part_sum(False{}, paid), Laws.paid_in_lines(rest)) : Nat}

def kept_paid(alone, date, paid, rest):
  match alone:
    case False{}:
      match paid:
        case M.Nope{}:
          {==}
        case M.Has{sum}:
          {==}
    case True{}:
      match paid:
        case M.Nope{}:
          {==}
        case M.Has{sum}:
          {==}

law all_parts_paid:
  for +alone: Bool
  for +settles: +List<M.Settle>
  {Laws.paid_in_lines(M.all_parts(alone, settles)) == Laws.part_sums(settles) : Nat}

def all_parts_paid(alone, settles):
  match settles:
    case Nil{}:
      {==}
    case settle <> +rest:
      match settle:
        case M.Settle{+date, full, +paid, paid_on}:
          match full:
            case True{}:
              all_parts_paid(alone, rest)
            case False{}:
              Equal.trans(Nat, Laws.paid_in_lines(M.part_line(alone, date, M.value_of(paid)) <> M.all_parts(alone, rest)), Nat.add(Laws.part_sum(False{}, paid), Laws.paid_in_lines(M.all_parts(alone, rest))), Nat.add(Laws.part_sum(False{}, paid), Laws.part_sums(rest)),
                kept_paid(alone, date, paid, M.all_parts(alone, rest)),
                Equal.cong(Nat, Nat, z => Nat.add(Laws.part_sum(False{}, paid), z), Laws.paid_in_lines(M.all_parts(alone, rest)), Laws.part_sums(rest), all_parts_paid(alone, rest)))

law split_one:
  for +early: Bool
  for +full: Bool
  for +alone: Bool
  for +date: M.Date
  for +paid: M.Opt
  for +paid_on: M.Date
  for +before: +List<M.Line>
  for +after: +List<M.Settle>
  for +others: Nat
  for +ih: {Nat.add(Laws.paid_in_lines(before), Laws.part_sums(after)) == others : Nat}
  {Nat.add(Laws.paid_in_lines(M.keep_line(Bool.and(Bool.not(full), early), M.part_line(alone, date, M.value_of(paid)), before)), Laws.part_sums(M.keep_settle(Bool.not(early), M.Settle{date, full, paid, paid_on}, after))) == Nat.add(Laws.part_sum(full, paid), others) : Nat}

def split_one(early, full, alone, date, paid, paid_on, before, after, others, ih):
  match early:
    case True{}:
      match full:
        case True{}:
          ih
        case False{}:
          +bf = Laws.paid_in_lines(before)
          +af = Laws.part_sums(after)
          +own = Laws.part_sum(False{}, paid)
          eq_trans3(Nat, Nat.add(Laws.paid_in_lines(M.part_line(alone, date, M.value_of(paid)) <> before), af), Nat.add(Nat.add(own, bf), af), Nat.add(own, Nat.add(bf, af)), Nat.add(own, others),
            Equal.cong(Nat, Nat, z => Nat.add(z, af), Laws.paid_in_lines(M.part_line(alone, date, M.value_of(paid)) <> before), Nat.add(own, bf), kept_paid(alone, date, paid, before)),
            N.Ac.same([own, bf, af], N.Plus{N.Plus{N.At{0n}, N.At{1n}}, N.At{2n}}, N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.At{2n}}}, {==}),
            Equal.cong(Nat, Nat, z => Nat.add(own, z), Nat.add(bf, af), others, ih))
    case False{}:
      match full:
        case True{}:
          ih
        case False{}:
          +bf = Laws.paid_in_lines(before)
          +af = Laws.part_sums(after)
          +own = Laws.part_sum(False{}, paid)
          Equal.trans(Nat, Nat.add(bf, Nat.add(own, af)), Nat.add(own, Nat.add(bf, af)), Nat.add(own, others),
            N.Ac.same([own, bf, af], N.Plus{N.At{1n}, N.Plus{N.At{0n}, N.At{2n}}}, N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.At{2n}}}, {==}),
            Equal.cong(Nat, Nat, z => Nat.add(own, z), Nat.add(bf, af), others, ih))

law parts_split:
  for +d: M.Date
  for +alone: Bool
  for +settles: +List<M.Settle>
  {Nat.add(Laws.paid_in_lines(M.parts_before(d, alone, settles)), Laws.part_sums(M.settles_from(d, settles))) == Laws.part_sums(settles) : Nat}

def parts_split(d, alone, settles):
  match settles:
    case Nil{}:
      {==}
    case settle <> +rest:
      match settle:
        case M.Settle{+date, +full, +paid, +paid_on}:
          split_one(M.earlier(date, d), full, alone, date, paid, paid_on, M.parts_before(d, alone, rest), M.settles_from(d, rest), Laws.part_sums(rest), parts_split(d, alone, rest))

def line_paid(line: M.Line) -> Nat:
  match line:
    case M.Line{date, paid, adjusted, low}:
      paid

law cons_paid:
  for +line: M.Line
  for +rest: +List<M.Line>
  {Laws.paid_in_lines(line <> rest) == Nat.add(line_paid(line), Laws.paid_in_lines(rest)) : Nat}

def cons_paid(line, rest):
  match line:
    case M.Line{date, paid, adjusted, low}:
      {==}

law merged_paid:
  for +actual: Bool
  for +given: Bool
  for +alone: Bool
  for +rows: +List<M.Row>
  for +settles: +List<M.Settle>
  for +rb: Nat
  for +re: Nat
  {Laws.paid_in_lines(M.merged(actual, given, alone, rows, settles, rb, re)) == Nat.add(Laws.paid_in_lines(M.schedule_lines(actual, given, rows, rb, re)), Laws.part_sums(settles)) : Nat}

def merged_paid(actual, given, alone, rows, settles, rb, re):
  match rows:
    case Nil{}:
      all_parts_paid(alone, settles)
    case row <> +rest:
      +d = M.due_of(row)
      +line = M.option_line(actual, given, row, rb, re)
      +front = M.parts_before(d, alone, settles)
      +later = M.settles_from(d, settles)
      +tail = M.merged(actual, given, alone, rest, later, rb, re)
      +a = Laws.paid_in_lines(front)
      +o = line_paid(line)
      +t = Laws.paid_in_lines(tail)
      +s = Laws.paid_in_lines(M.schedule_lines(actual, given, rest, rb, re))
      +l = Laws.part_sums(later)
      +all = Laws.part_sums(settles)
      +one = Equal.trans(Nat, Laws.paid_in_lines(M.join(front, line <> tail)), Nat.add(a, Laws.paid_in_lines(line <> tail)), Nat.add(a, Nat.add(o, t)),
        join_paid(front, line <> tail),
        Equal.cong(Nat, Nat, z => Nat.add(a, z), Laws.paid_in_lines(line <> tail), Nat.add(o, t), cons_paid(line, tail)))
      +two = Equal.cong(Nat, Nat, z => Nat.add(a, Nat.add(o, z)), t, Nat.add(s, l), merged_paid(actual, given, alone, rest, later, rb, re))
      +three = N.Ac.same([a, o, s, l], N.Plus{N.At{0n}, N.Plus{N.At{1n}, N.Plus{N.At{2n}, N.At{3n}}}}, N.Plus{N.Plus{N.At{1n}, N.At{2n}}, N.Plus{N.At{0n}, N.At{3n}}}, {==})
      +four = Equal.cong(Nat, Nat, z => Nat.add(Nat.add(o, s), z), Nat.add(a, l), all, parts_split(d, alone, settles))
      +five = Equal.cong(Nat, Nat, z => Nat.add(z, all), Nat.add(o, s), Laws.paid_in_lines(line <> M.schedule_lines(actual, given, rest, rb, re)),
        Equal.sym(Nat, Laws.paid_in_lines(line <> M.schedule_lines(actual, given, rest, rb, re)), Nat.add(o, s), cons_paid(line, M.schedule_lines(actual, given, rest, rb, re))))
      Equal.trans(Nat, Laws.paid_in_lines(M.join(front, line <> tail)), Nat.add(a, Nat.add(o, t)), Nat.add(Laws.paid_in_lines(line <> M.schedule_lines(actual, given, rest, rb, re)), all),
        one,
        Equal.trans(Nat, Nat.add(a, Nat.add(o, t)), Nat.add(a, Nat.add(o, Nat.add(s, l))), Nat.add(Laws.paid_in_lines(line <> M.schedule_lines(actual, given, rest, rb, re)), all),
          two,
          eq_trans3(Nat, Nat.add(a, Nat.add(o, Nat.add(s, l))), Nat.add(Nat.add(o, s), Nat.add(a, l)), Nat.add(Nat.add(o, s), all), Nat.add(Laws.paid_in_lines(line <> M.schedule_lines(actual, given, rest, rb, re)), all),
            three, four, five)))

def Laws.no_payment_is_lost_or_counted_twice(actual, given, alone, rows, settles, rb, re):
  merged_paid(actual, given, alone, rows, settles, rb, re)

law kept_count:
  for +on: Bool
  for +row: M.Row
  for +rest: +List<M.Row>
  for +day: M.Date
  for +due: M.Date
  for +n: Nat
  for +was: {M.no_later(due, day) == on : Bool}
  for +own: {M.due_of(row) == due : M.Date}
  for +ih: {Laws.due_by(day, rest) == n : Nat}
  {Laws.due_by(day, M.keep_row(on, row, rest)) == Laws.due_count(on, n) : Nat}

def kept_count(on, row, rest, day, due, n, was, own, ih):
  match on:
    case False{}:
      ih
    case True{}:
      match row:
        case M.Row{d2, pence, fixed, paid, gb, ge}:
          %Equal.sym(M.Date, d2, due, own) : {Laws.due_count(M.no_later(_, day), Laws.due_by(day, rest)) == 1n+n : Nat}
          %Equal.sym(Bool, M.no_later(due, day), True{}, was) : {Laws.due_count(_, Laws.due_by(day, rest)) == 1n+n : Nat}
          Equal.cong(Nat, Nat, z => 1n+z, Laws.due_by(day, rest), n, ih)

law due_all:
  for +day: M.Date
  for +rows: +List<M.Row>
  {Laws.due_by(day, M.up_to(day, rows)) == Laws.due_by(day, rows) : Nat}

def due_all(day, rows):
  match rows:
    case Nil{}:
      {==}
    case row <> +rest:
      match row:
        case M.Row{+due, +pence, +fixed, +paid, +gb, +ge}:
          kept_count(M.no_later(due, day), M.Row{due, pence, fixed, paid, gb, ge}, M.up_to(day, rest), day, due, Laws.due_by(day, rest), {==}, {==}, due_all(day, rest))

def Laws.no_instalment_due_by_the_settlement_is_left_out(day, rows):
  due_all(day, rows)

def Laws.a_settlement_is_worked_from_what_fell_due_by_it_at_each_sides_rate(cf, sp, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low):
  {==}

def Laws.the_settlement_line_is_the_one_the_rules_say(actual, date, paid, day, a, b, e, body, before, rate, adjusted_rate, low_rate):
  match actual:
    case False{}:
      {==}
    case True{}:
      match paid:
        case M.Nope{}:
          {==}
        case M.Has{sum}:
          {==}

# Cap 3's total
# -------------

law paid_total_same:
  for +rows: +List<M.Row>
  {M.paid_total(rows) == Laws.payments_made(rows) : Nat}

def paid_total_same(rows):
  match rows:
    case Nil{}:
      {==}
    case row <> +rest:
      match row:
        case M.Row{due, pence, fixed, paid, gb, ge}:
          match paid:
            case M.Unpaid{}:
              paid_total_same(rest)
            case M.Paid{date, got}:
              Equal.cong(Nat, Nat, z => Nat.add(got, z), M.paid_total(rest), Laws.payments_made(rest), paid_total_same(rest))

law sums_same:
  for +settles: +List<M.Settle>
  {M.sums(settles) == Laws.sums_paid(settles) : Nat}

def sums_same(settles):
  match settles:
    case Nil{}:
      {==}
    case settle <> +rest:
      match settle:
        case M.Settle{date, full, paid, paid_on}:
          match paid:
            case M.Nope{}:
              sums_same(rest)
            case M.Has{sum}:
              Equal.cong(Nat, Nat, z => Nat.add(sum, z), M.sums(rest), Laws.sums_paid(rest), sums_same(rest))

law full_same:
  for +settles: +List<M.Settle>
  {M.is_full(M.full_of(settles)) == Laws.settled_in_full(settles) : Bool}

def full_same(settles):
  match settles:
    case Nil{}:
      {==}
    case settle <> +rest:
      match settle:
        case M.Settle{date, full, paid, paid_on}:
          match full:
            case True{}:
              {==}
            case False{}:
              full_same(rest)

law counted_one:
  for +early: Bool
  for +paid: M.Paid
  for +pence: Nat
  {M.pick(Bool.and(early, Bool.not(M.was_paid(paid))), 0n, pence) == Laws.counted_if(Bool.and(early, Laws.not_paid(paid)), pence) : Nat}

def counted_one(early, paid, pence):
  match early:
    case False{}:
      {==}
    case True{}:
      match paid:
        case M.Unpaid{}:
          {==}
        case M.Paid{date, got}:
          {==}

law still_same:
  for +redr: M.Date
  for +rows: +List<M.Row>
  {M.still_due(redr, rows) == Laws.yet_to_fall_due(redr, rows) : Nat}

def still_same(redr, rows):
  match rows:
    case Nil{}:
      {==}
    case row <> +rest:
      match row:
        case M.Row{+due, +pence, fixed, +paid, gb, ge}:
          add_cong(M.pick(Bool.and(M.earlier(redr, due), Bool.not(M.was_paid(paid))), 0n, pence), Laws.counted_if(Bool.and(M.earlier(redr, due), Laws.not_paid(paid)), pence), M.still_due(redr, rest), Laws.yet_to_fall_due(redr, rest),
            counted_one(M.earlier(redr, due), paid, pence),
            still_same(redr, rest))

law more_same:
  for +stop: Bool
  for +redr: M.Date
  for +rows: +List<M.Row>
  {M.pick(stop, M.still_due(redr, rows), 0n) == Laws.to_come(stop, redr, rows) : Nat}

def more_same(stop, redr, rows):
  match stop:
    case True{}:
      {==}
    case False{}:
      still_same(redr, rows)

def Laws.cap_3_counts_what_was_actually_paid(so_far, redr, rows, settles):
  +stop = Bool.or(so_far, M.is_full(M.full_of(settles)))
  +stop2 = Bool.or(so_far, Laws.settled_in_full(settles))
  +more = M.pick(stop, M.still_due(redr, rows), 0n)
  +more2 = Laws.to_come(stop2, redr, rows)
  +em = Equal.trans(Nat, more, M.pick(stop2, M.still_due(redr, rows), 0n), more2,
    Equal.cong(Bool, Nat, z => M.pick(Bool.or(so_far, z), M.still_due(redr, rows), 0n), M.is_full(M.full_of(settles)), Laws.settled_in_full(settles), full_same(settles)),
    more_same(stop2, redr, rows))
  Equal.cong(Nat, M.Opt, z => M.Has{z}, Nat.add(Nat.add(M.paid_total(rows), M.sums(settles)), more), Nat.add(Nat.add(Laws.payments_made(rows), Laws.sums_paid(settles)), more2),
    add_cong(Nat.add(M.paid_total(rows), M.sums(settles)), Nat.add(Laws.payments_made(rows), Laws.sums_paid(settles)), more, more2,
      add_cong(M.paid_total(rows), Laws.payments_made(rows), M.sums(settles), Laws.sums_paid(settles), paid_total_same(rows), sums_same(settles)),
      em))

def Laws.a_total_given_for_cap_3_is_used_as_given(total, actual, so_far, redr, rows, settles):
  {==}

def Laws.with_no_total_given_there_is_no_cap_3_without_the_actual_payments(so_far, redr, rows, settles):
  {==}

# The figure named as limiting the redress
# ----------------------------------------

# A figure that is the redress cannot test unequal to it.
def not_it(+a: Nat, +figure: Nat, +same: {figure == a : Nat}, +ne: {Nat.is_eq(a, figure) == False{} : Bool}) -> Empty:
  N.Bool.false_is_not_true(Equal.trans(Bool, False{}, Nat.is_eq(a, figure), True{},
    Equal.sym(Bool, Nat.is_eq(a, figure), False{}, ne),
    Equal.trans(Bool, Nat.is_eq(a, figure), Nat.is_eq(a, a), True{},
      Equal.cong(Nat, Bool, z => Nat.is_eq(a, z), figure, a, same),
      N.Nat.is_eq_refl(a))))

def not_a_cap(+first: Bool, +m: Nat, +cap1: Nat, +cap2: Nat, +figure: Nat, +em: {figure == m : Nat}, +was: {Nat.is_eq(m, cap1) == first : Bool}, +one: {Bool.or(first, Nat.is_eq(m, cap2)) == True{} : Bool}, +e2: {Nat.is_eq(cap1, figure) == False{} : Bool}, +e3: {Nat.is_eq(cap2, figure) == False{} : Bool}) -> Empty:
  match first:
    case True{}:
      not_it(cap1, figure, Equal.trans(Nat, figure, m, cap1, em, N.Nat.is_eq_true(m, cap1, was)), e2)
    case False{}:
      not_it(cap2, figure, Equal.trans(Nat, figure, m, cap2, em, N.Nat.is_eq_true(m, cap2, one)), e3)

def not_the_least(+first: Bool, +h: Nat, +cap1: Nat, +cap2: Nat, +figure: Nat, +em: {figure == Nat.min(h, Nat.min(cap1, cap2)) : Nat}, +was: {Nat.is_eq(Nat.min(h, Nat.min(cap1, cap2)), h) == first : Bool}, +one: {Bool.or(first, Nat.is_eq(Nat.min(h, Nat.min(cap1, cap2)), Nat.min(cap1, cap2))) == True{} : Bool}, +e1: {Nat.is_eq(h, figure) == False{} : Bool}, +e2: {Nat.is_eq(cap1, figure) == False{} : Bool}, +e3: {Nat.is_eq(cap2, figure) == False{} : Bool}) -> Empty:
  match first:
    case True{}:
      +m = Nat.min(h, Nat.min(cap1, cap2))
      not_it(h, figure, Equal.trans(Nat, figure, m, h, em, N.Nat.is_eq_true(m, h, was)), e1)
    case False{}:
      +m = Nat.min(h, Nat.min(cap1, cap2))
      +n = Nat.min(cap1, cap2)
      +emn = Equal.trans(Nat, figure, m, n, em, N.Nat.is_eq_true(m, n, one))
      not_a_cap(Nat.is_eq(n, cap1), n, cap1, cap2, figure, emn, {==}, min_is_one(cap1, cap2), e2, e3)

law or_nothing:
  for +a: Bool
  {Bool.or(a, False{}) == a : Bool}

def or_nothing(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law either_end:
  for +second: Bool
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +x: Nat
  for +was: {Nat.is_eq(Nat.min(Nat.min(h, Nat.min(cap1, cap2)), x), x) == second : Bool}
  for +one: {Bool.or(Nat.is_eq(Nat.min(Nat.min(h, Nat.min(cap1, cap2)), x), Nat.min(h, Nat.min(cap1, cap2))), second) == True{} : Bool}
  for +e1: {Nat.is_eq(h, Nat.min(Nat.min(h, Nat.min(cap1, cap2)), x)) == False{} : Bool}
  for +e2: {Nat.is_eq(cap1, Nat.min(Nat.min(h, Nat.min(cap1, cap2)), x)) == False{} : Bool}
  for +e3: {Nat.is_eq(cap2, Nat.min(Nat.min(h, Nat.min(cap1, cap2)), x)) == False{} : Bool}
  {Nat.is_eq(x, Nat.min(Nat.min(h, Nat.min(cap1, cap2)), x)) == True{} : Bool}

def either_end(second, h, cap1, cap2, x, was, one, e1, e2, e3):
  match second:
    case True{}:
      +m = Nat.min(h, Nat.min(cap1, cap2))
      +figure = Nat.min(m, x)
      +same = N.Nat.is_eq_true(figure, x, was)
      Equal.trans(Bool, Nat.is_eq(x, figure), Nat.is_eq(x, x), True{},
        Equal.cong(Nat, Bool, z => Nat.is_eq(x, z), figure, x, same),
        N.Nat.is_eq_refl(x))
    case False{}:
      +m = Nat.min(h, Nat.min(cap1, cap2))
      +figure = Nat.min(m, x)
      +isleast = N.Nat.is_eq_true(figure, m, Equal.trans(Bool, Nat.is_eq(figure, m), Bool.or(Nat.is_eq(figure, m), False{}), True{},
        Equal.sym(Bool, Bool.or(Nat.is_eq(figure, m), False{}), Nat.is_eq(figure, m), or_nothing(Nat.is_eq(figure, m))),
        one))
      Empty.absurd({Nat.is_eq(x, figure) == True{} : Bool}, not_the_least(Nat.is_eq(m, h), h, cap1, cap2, figure, isleast, {==}, min_is_one(h, Nat.min(cap1, cap2)), e1, e2, e3))

law total_is_it:
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +cap3: M.Opt
  for +e1: {Nat.is_eq(h, M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3)) == False{} : Bool}
  for +e2: {Nat.is_eq(cap1, M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3)) == False{} : Bool}
  for +e3: {Nat.is_eq(cap2, M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3)) == False{} : Bool}
  {Laws.is_the_total(cap3, M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3)) == True{} : Bool}

def total_is_it(h, cap1, cap2, cap3, e1, e2, e3):
  match cap3:
    case M.Nope{}:
      +m = Nat.min(h, Nat.min(cap1, cap2))
      Empty.absurd({False{} == True{} : Bool}, not_the_least(Nat.is_eq(m, h), h, cap1, cap2, m, {==}, {==}, min_is_one(h, Nat.min(cap1, cap2)), e1, e2, e3))
    case M.Has{+x}:
      +m = Nat.min(h, Nat.min(cap1, cap2))
      either_end(Nat.is_eq(Nat.min(m, x), x), h, cap1, cap2, x, {==}, min_is_one(m, x), e1, e2, e3)

law named_one:
  for +f1: Bool
  for +f2: Bool
  for +f3: Bool
  for +h: Nat
  for +cap1: Nat
  for +cap2: Nat
  for +cap3: M.Opt
  for +figure: Nat
  for +e1: {Nat.is_eq(h, figure) == f1 : Bool}
  for +e2: {Nat.is_eq(cap1, figure) == f2 : Bool}
  for +e3: {Nat.is_eq(cap2, figure) == f3 : Bool}
  for +ef: {figure == M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3) : Nat}
  {Laws.is_that_figure(M.limit_pick(f1, f2, f3), h, cap1, cap2, cap3, figure) == True{} : Bool}

def named_one(f1, f2, f3, h, cap1, cap2, cap3, figure, e1, e2, e3, ef):
  match f1:
    case True{}:
      e1
    case False{}:
      match f2:
        case True{}:
          e2
        case False{}:
          match f3:
            case True{}:
              e3
            case False{}:
              +built = M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3)
              +t1 = Equal.trans(Bool, Nat.is_eq(h, built), Nat.is_eq(h, figure), False{}, Equal.cong(Nat, Bool, z => Nat.is_eq(h, z), built, figure, Equal.sym(Nat, figure, built, ef)), e1)
              +t2 = Equal.trans(Bool, Nat.is_eq(cap1, built), Nat.is_eq(cap1, figure), False{}, Equal.cong(Nat, Bool, z => Nat.is_eq(cap1, z), built, figure, Equal.sym(Nat, figure, built, ef)), e2)
              +t3 = Equal.trans(Bool, Nat.is_eq(cap2, built), Nat.is_eq(cap2, figure), False{}, Equal.cong(Nat, Bool, z => Nat.is_eq(cap2, z), built, figure, Equal.sym(Nat, figure, built, ef)), e3)
              Equal.trans(Bool, Laws.is_the_total(cap3, figure), Laws.is_the_total(cap3, built), True{},
                Equal.cong(Nat, Bool, z => Laws.is_the_total(cap3, z), figure, built, ef),
                total_is_it(h, cap1, cap2, cap3, t1, t2, t3))

def Laws.the_limit_named_is_a_figure_the_redress_equals(a, b, d, h, cap1, cap2, cap3):
  +figure = M.lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3)
  named_one(Nat.is_eq(h, figure), Nat.is_eq(cap1, figure), Nat.is_eq(cap2, figure), h, cap1, cap2, cap3, figure, {==}, {==}, {==}, {==})

# The first period, from the agreement to the first payment
# --------------------------------------------------------

def Laws.the_first_period_runs_from_the_agreement_to_the_first_row(agree, due, pence, fixed, paid, given_b, given_e, rows):
  {==}

def Laws.a_first_period_of_a_month_has_no_days_over():
  {==}

def Laws.a_first_period_of_45_days_is_a_month_and_14_days():
  {==}

def Laws.a_first_period_of_61_days_is_two_months():
  {==}

def Laws.a_first_period_under_a_month_is_all_days():
  {==}

def Laws.a_month_from_the_31st_of_january_ends_february():
  {==}

def Laws.a_first_period_over_a_new_year_counts_its_months():
  {==}

def Laws.a_first_payment_on_the_day_of_the_agreement_is_run_as_no_days(x, d, unit, bits, b):
  {==}

def Laws.a_first_period_of_whole_months_ends_in_a_month_like_the_rest(n, x, d, unit, bits, b):
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

def Laws.a_first_period_with_days_over_ends_in_those_days(n, days, x, d, unit, bits, b):
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

# The series' four figures as numbers.
def sum_in(st: M.Series, +b: Nat) -> Laws.Sum:
  match st:
    case M.Series{last, den, up, down}:
      Laws.Sum{Laws.val(last, b), Laws.val(den, b), Laws.val(up, b), Laws.val(down, b)}

def den_small(st: M.Series, +bp: Nat) -> Bool:
  match st:
    case M.Series{last, den, up, down}:
      Laws.small(den, 1n+bp)

def sum_den(s: Laws.Sum) -> Nat:
  match s:
    case Laws.Sum{last, den, up, down}:
      den

law sum_same:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for +a2: Nat
  for +b2: Nat
  for +c2: Nat
  for +d2: Nat
  for +ea: {a == a2 : Nat}
  for +eb: {b == b2 : Nat}
  for +ec: {c == c2 : Nat}
  for +ed: {d == d2 : Nat}
  {Laws.Sum{a, b, c, d} == Laws.Sum{a2, b2, c2, d2} : Laws.Sum}

def sum_same(a, b, c, d, a2, b2, c2, d2, ea, eb, ec, ed):
  %ea : {Laws.Sum{a, b, c, d} == Laws.Sum{_, b2, c2, d2} : Laws.Sum}
  %eb : {Laws.Sum{a, b, c, d} == Laws.Sum{a, _, c2, d2} : Laws.Sum}
  %ec : {Laws.Sum{a, b, c, d} == Laws.Sum{a, b, _, d2} : Laws.Sum}
  %ed : {Laws.Sum{a, b, c, d} == Laws.Sum{a, b, c, _} : Laws.Sum}
  {==}

# x times d times m, in digits and as numbers.
law twice_times:
  for +l: +List<Nat>
  for +x: Nat
  for +y: Nat
  for +bp: Nat
  {Laws.val(M.muladd(M.muladd(l, x, Nil{}, 0n, 1n+(1n+bp)), y, Nil{}, 0n, 1n+(1n+bp)), 1n+(1n+bp)) == Nat.mul(Nat.mul(Laws.val(l, 1n+(1n+bp)), x), y) : Nat}

def twice_times(l, x, y, bp):
  +b = Nat.add(2n, bp)
  +one = M.muladd(l, x, Nil{}, 0n, b)
  Equal.trans(Nat, Laws.val(M.muladd(one, y, Nil{}, 0n, b), b), Nat.mul(Laws.val(one, b), y), Nat.mul(Nat.mul(Laws.val(l, b), x), y),
    times_val(one, y, bp),
    Equal.cong(Nat, Nat, z => Nat.mul(z, y), Laws.val(one, b), Nat.mul(Laws.val(l, b), x), times_val(l, x, bp)))

# The same with a term added, if there is one this turn.
law term_added:
  for +l: +List<Nat>
  for +d: Nat
  for +m: Nat
  for +on: Bool
  for +next: +List<Nat>
  for +n: Nat
  for +bp: Nat
  for +h: {Laws.val(next, 1n+(1n+bp)) == n : Nat}
  {Laws.val(M.muladd(M.muladd(l, d, Nil{}, 0n, 1n+(1n+bp)), m, M.list_if(on, next), 0n, 1n+(1n+bp)), 1n+(1n+bp)) == Nat.add(Nat.mul(Nat.mul(Laws.val(l, 1n+(1n+bp)), d), m), Laws.one_if(on, n)) : Nat}

def term_added(l, d, m, on, next, n, bp, h):
  +b = Nat.add(2n, bp)
  +one = M.muladd(l, d, Nil{}, 0n, b)
  +add = M.list_if(on, next)
  +hadd = Equal.trans(Nat, Laws.val(add, b), Laws.one_if(on, Laws.val(next, b)), Laws.one_if(on, n),
    list_if_val(on, next, bp),
    Equal.cong(Nat, Nat, z => Laws.one_if(on, z), Laws.val(next, b), n, h))
  Equal.trans(Nat, Laws.val(M.muladd(one, m, add, 0n, b), b), Nat.add(Nat.mul(Laws.val(one, b), m), Laws.val(add, b)), Nat.add(Nat.mul(Nat.mul(Laws.val(l, b), d), m), Laws.one_if(on, n)),
    plus_val(one, m, add, bp),
    add_cong(Nat.mul(Laws.val(one, b), m), Nat.mul(Nat.mul(Laws.val(l, b), d), m), Laws.val(add, b), Laws.one_if(on, n),
      Equal.cong(Nat, Nat, z => Nat.mul(z, m), Laws.val(one, b), Nat.mul(Laws.val(l, b), d), times_val(l, d, bp)),
      hadd))

law series_step_val:
  for +st: M.Series
  for +x: Nat
  for +d: Nat
  for +a: Nat
  for +m: Nat
  for +off: Bool
  for +bp: Nat
  {sum_in(M.series_step(st, x, d, a, m, off, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.term_step(sum_in(st, 1n+(1n+bp)), x, d, a, m, off) : Laws.Sum}

def series_step_val(st, x, d, a, m, off, bp):
  match st:
    case M.Series{+last, +den, +up, +down}:
      +b = Nat.add(2n, bp)
      +next = M.muladd(M.muladd(last, x, Nil{}, 0n, b), a, Nil{}, 0n, b)
      +n = Nat.mul(Nat.mul(Laws.val(last, b), x), a)
      +hn = twice_times(last, x, a, bp)
      sum_same(Laws.val(next, b), Laws.val(M.muladd(M.muladd(den, d, Nil{}, 0n, b), m, Nil{}, 0n, b), b),
        Laws.val(M.muladd(M.muladd(up, d, Nil{}, 0n, b), m, M.list_if(Bool.not(off), next), 0n, b), b),
        Laws.val(M.muladd(M.muladd(down, d, Nil{}, 0n, b), m, M.list_if(off, next), 0n, b), b),
        n, Nat.mul(Nat.mul(Laws.val(den, b), d), m),
        Nat.add(Nat.mul(Nat.mul(Laws.val(up, b), d), m), Laws.one_if(Bool.not(off), n)),
        Nat.add(Nat.mul(Nat.mul(Laws.val(down, b), d), m), Laws.one_if(off, n)),
        hn,
        twice_times(den, d, m, bp),
        term_added(up, d, m, Bool.not(off), next, n, bp, hn),
        term_added(down, d, m, off, next, n, bp, hn))

law series_step_small:
  for +st: M.Series
  for +x: Nat
  for +d: Nat
  for +a: Nat
  for +m: Nat
  for +off: Bool
  for +bp: Nat
  {den_small(M.series_step(st, x, d, a, m, off, 1n+(1n+bp)), bp) == True{} : Bool}

def series_step_small(st, x, d, a, m, off, bp):
  match st:
    case M.Series{last, +den, up, down}:
      muladd_small(M.muladd(den, d, Nil{}, 0n, 1n+(1n+bp)), m, Nil{}, 0n, bp)

law series_val:
  for +fuel: Nat
  for +j: Nat
  for +off: Bool
  for +st: M.Series
  for +x: Nat
  for +d: Nat
  for +p: Nat
  for +bp: Nat
  {sum_in(M.series(fuel, j, off, st, x, d, p, 1n+(1n+bp)), 1n+(1n+bp)) == Laws.terms(fuel, j, off, sum_in(st, 1n+(1n+bp)), x, d, p) : Laws.Sum}

def series_val(fuel, j, off, st, x, d, p, bp):
  match fuel:
    case 0n:
      {==}
    case 1n+f:
      +b = Nat.add(2n, bp)
      +a = Nat.sub(Nat.mul(j, 365n), p)
      +m = Nat.mul(1n+j, 365n)
      +next = M.series_step(st, x, d, a, m, off, b)
      +want = Laws.term_step(sum_in(st, b), x, d, a, m, off)
      Equal.trans(Laws.Sum, sum_in(M.series(f, 1n+j, Bool.not(off), next, x, d, p, b), b), Laws.terms(f, 1n+j, Bool.not(off), sum_in(next, b), x, d, p), Laws.terms(f, 1n+j, Bool.not(off), want, x, d, p),
        series_val(f, 1n+j, Bool.not(off), next, x, d, p, bp),
        Equal.cong(Laws.Sum, Laws.Sum, z => Laws.terms(f, 1n+j, Bool.not(off), z, x, d, p), sum_in(next, b), want, series_step_val(st, x, d, a, m, off, bp)))

law series_small:
  for +fuel: Nat
  for +j: Nat
  for +off: Bool
  for +st: M.Series
  for +x: Nat
  for +d: Nat
  for +p: Nat
  for +bp: Nat
  for +h: {den_small(st, bp) == True{} : Bool}
  {den_small(M.series(fuel, j, off, st, x, d, p, 1n+(1n+bp)), bp) == True{} : Bool}

def series_small(fuel, j, off, st, x, d, p, bp, h):
  match fuel:
    case 0n:
      h
    case 1n+f:
      +a = Nat.sub(Nat.mul(j, 365n), p)
      +m = Nat.mul(1n+j, 365n)
      series_small(f, 1n+j, Bool.not(off), M.series_step(st, x, d, a, m, off, 1n+(1n+bp)), x, d, p, bp, series_step_small(st, x, d, a, m, off, bp))

law term_step_den:
  for +s: Laws.Sum
  for +x: Nat
  for +d: Nat
  for +a: Nat
  for +m: Nat
  for +off: Bool
  for +hd: {Nat.is_le(1n, d) == True{} : Bool}
  for +hm: {Nat.is_le(1n, m) == True{} : Bool}
  for +hs: {Nat.is_le(1n, sum_den(s)) == True{} : Bool}
  {Nat.is_le(1n, sum_den(Laws.term_step(s, x, d, a, m, off))) == True{} : Bool}

def term_step_den(s, x, d, a, m, off, hd, hm, hs):
  match s:
    case Laws.Sum{last, +den, up, down}:
      mul_pos(Nat.mul(den, d), m, mul_pos(den, d, hs, hd), hm)

law terms_den:
  for +fuel: Nat
  for +j: Nat
  for +off: Bool
  for +s: Laws.Sum
  for +x: Nat
  for +d: Nat
  for +p: Nat
  for +hd: {Nat.is_le(1n, d) == True{} : Bool}
  for +hs: {Nat.is_le(1n, sum_den(s)) == True{} : Bool}
  {Nat.is_le(1n, sum_den(Laws.terms(fuel, j, off, s, x, d, p))) == True{} : Bool}

def terms_den(fuel, j, off, s, x, d, p, hd, hs):
  match fuel:
    case 0n:
      hs
    case 1n+f:
      +a = Nat.sub(Nat.mul(j, 365n), p)
      +m = Nat.mul(1n+j, 365n)
      terms_den(f, 1n+j, Bool.not(off), Laws.term_step(s, x, d, a, m, off), x, d, p, hd,
        term_step_den(s, x, d, a, m, off, hd, mul_pos(1n+j, 365n, N.Nat.zero_le(j), {==}), hs))

# The close of a series whose figures are s.
law series_closed:
  for +st: M.Series
  for +s: Laws.Sum
  for +unit: Nat
  for +bits: Nat
  for +bp: Nat
  for +same: {sum_in(st, 1n+(1n+bp)) == s : Laws.Sum}
  for +sm: {den_small(st, bp) == True{} : Bool}
  for +hs: {Nat.is_le(1n, sum_den(s)) == True{} : Bool}
  {M.series_close(st, unit, bits, 1n+(1n+bp)) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.cut_to(s, unit)), Laws.cut_to(s, unit)) : M.Opt}

def series_closed(st, s, unit, bits, bp, same, sm, hs):
  match st:
    case M.Series{+last, +den, +up, +down}:
      +b = Nat.add(2n, bp)
      +mine = sum_in(M.Series{last, den, up, down}, b)
      +vd = Laws.val(den, b)
      +hd = Equal.trans(Bool, Nat.is_le(1n, sum_den(mine)), Nat.is_le(1n, sum_den(s)), True{},
        Equal.cong(Laws.Sum, Bool, z => Nat.is_le(1n, sum_den(z)), mine, s, same),
        hs)
      +fl = M.muladd(down, Nat.mul(2n, unit), Nil{}, 0n, b)
      +nl = M.muladd(up, Nat.mul(2n, unit), Nil{}, 0n, b)
      +upd = Nat.sub(vd, 1n)
      +eu = succ_of(vd, hd)
      +q = Laws.cut_to(mine, unit)
      +top = Nat.mul(Laws.val(up, b), Nat.mul(2n, unit))
      +off = Nat.mul(Laws.val(down, b), Nat.mul(2n, unit))
      +hq = eq_trans3(Nat, Nat.div(Nat.sub(Laws.val(nl, b), Laws.val(fl, b)), 1n+(1n+Nat.mul(upd, 2n))), Nat.div(Nat.sub(top, Laws.val(fl, b)), 1n+(1n+Nat.mul(upd, 2n))), Nat.div(Nat.sub(top, off), 1n+(1n+Nat.mul(upd, 2n))), q,
        Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(z, Laws.val(fl, b)), 1n+(1n+Nat.mul(upd, 2n))), Laws.val(nl, b), top, times_val(up, Nat.mul(2n, unit), bp)),
        Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(top, z), 1n+(1n+Nat.mul(upd, 2n))), Laws.val(fl, b), off, times_val(down, Nat.mul(2n, unit), bp)),
        Equal.cong(Nat, Nat, z => Nat.div(Nat.sub(top, off), z), 1n+(1n+Nat.mul(upd, 2n)), Nat.add(vd, vd), twice_of(vd, upd, eu)))
      %same : {M.series_close(M.Series{last, den, up, down}, unit, bits, b) == Laws.unless_over(Nat.is_le(M.pow2(bits), Laws.cut_to(_, unit)), Laws.cut_to(_, unit)) : M.Opt}
      bounded_val(den, fl, nl, bits, bp, upd, q, sm, muladd_small(up, Nat.mul(2n, unit), Nil{}, 0n, bp), eu, hq)

def one_series_sum() -> Laws.Sum:
  Laws.Sum{1n, 1n, 1n, 0n}

law one_series_val:
  for +bp: Nat
  {sum_in(M.series_one(), 1n+(1n+bp)) == one_series_sum() : Laws.Sum}

def one_series_val(bp):
  +b = Nat.add(2n, bp)
  sum_same(Laws.val(1n <> Nil{}, b), Laws.val(1n <> Nil{}, b), Laws.val(1n <> Nil{}, b), 0n, 1n, 1n, 1n, 0n, val_one(b), val_one(b), val_one(b), {==})

def Laws.the_days_left_over_grow_a_sum_by_twelve_terms_of_the_binomial_series(x, d, days, unit, bits, bp, some, fits):
  +b = Nat.add(2n, bp)
  +p = Nat.mul(12n, days)
  +first = M.series_step(M.series_one(), x, d, p, 365n, False{}, b)
  +wfirst = Laws.term_step(one_series_sum(), x, d, p, 365n, False{})
  +efirst = Equal.trans(Laws.Sum, sum_in(first, b), Laws.term_step(sum_in(M.series_one(), b), x, d, p, 365n, False{}), wfirst,
    series_step_val(M.series_one(), x, d, p, 365n, False{}, bp),
    Equal.cong(Laws.Sum, Laws.Sum, z => Laws.term_step(z, x, d, p, 365n, False{}), sum_in(M.series_one(), b), one_series_sum(), one_series_val(bp)))
  +st = M.series(11n, 1n, True{}, first, x, d, p, b)
  +s = Laws.series_of(11n, x, d, days)
  +same = Equal.trans(Laws.Sum, sum_in(st, b), Laws.terms(11n, 1n, True{}, sum_in(first, b), x, d, p), s,
    series_val(11n, 1n, True{}, first, x, d, p, bp),
    Equal.cong(Laws.Sum, Laws.Sum, z => Laws.terms(11n, 1n, True{}, z, x, d, p), sum_in(first, b), wfirst, efirst))
  +sm = series_small(11n, 1n, True{}, first, x, d, p, bp, series_step_small(M.series_one(), x, d, p, 365n, False{}, bp))
  +hs = terms_den(11n, 1n, True{}, wfirst, x, d, p, some, term_step_den(one_series_sum(), x, d, p, 365n, False{}, some, {==}, {==}))
  +q = Laws.cut_to(s, unit)
  +closed = Equal.trans(M.Opt, M.series_close(st, unit, bits, b), Laws.unless_over(Nat.is_le(M.pow2(bits), q), q), M.Has{q},
    series_closed(st, s, unit, bits, bp, same, sm, hs),
    Equal.cong(Bool, M.Opt, z => Laws.unless_over(z, q), Nat.is_le(M.pow2(bits), q), False{}, fits))
  Equal.cong(M.Opt, Nat, z => M.value_of(z), M.series_close(st, unit, bits, b), M.Has{q}, closed)

# With no days, every term after the first is nothing.
def nothing_more(+den: Nat) -> Laws.Sum:
  Laws.Sum{0n, den, den, 0n}

def later_den(fuel: Nat, +j: Nat, den: Nat, +d: Nat) -> Nat:
  match fuel:
    case 0n:
      den
    case 1n+f:
      later_den(f, 1n+j, Nat.mul(Nat.mul(den, d), Nat.mul(1n+j, 365n)), d)

law nothing_step:
  for +off: Bool
  for +den: Nat
  for +x: Nat
  for +d: Nat
  for +a: Nat
  for +m: Nat
  {Laws.term_step(nothing_more(den), x, d, a, m, off) == nothing_more(Nat.mul(Nat.mul(den, d), m)) : Laws.Sum}

def nothing_step(off, den, x, d, a, m):
  match off:
    case True{}:
      sum_same(0n, Nat.mul(Nat.mul(den, d), m), Nat.add(Nat.mul(Nat.mul(den, d), m), 0n), 0n, 0n, Nat.mul(Nat.mul(den, d), m), Nat.mul(Nat.mul(den, d), m), 0n, {==}, {==}, N.Nat.add_zero_r(Nat.mul(Nat.mul(den, d), m)), {==})
    case False{}:
      sum_same(0n, Nat.mul(Nat.mul(den, d), m), Nat.add(Nat.mul(Nat.mul(den, d), m), 0n), 0n, 0n, Nat.mul(Nat.mul(den, d), m), Nat.mul(Nat.mul(den, d), m), 0n, {==}, {==}, N.Nat.add_zero_r(Nat.mul(Nat.mul(den, d), m)), {==})

law nothing_terms:
  for +fuel: Nat
  for +j: Nat
  for +off: Bool
  for +den: Nat
  for +x: Nat
  for +d: Nat
  for +p: Nat
  {Laws.terms(fuel, j, off, nothing_more(den), x, d, p) == nothing_more(later_den(fuel, j, den, d)) : Laws.Sum}

def nothing_terms(fuel, j, off, den, x, d, p):
  match fuel:
    case 0n:
      {==}
    case 1n+f:
      +a = Nat.sub(Nat.mul(j, 365n), p)
      +m = Nat.mul(1n+j, 365n)
      +next = Nat.mul(Nat.mul(den, d), m)
      Equal.trans(Laws.Sum, Laws.terms(f, 1n+j, Bool.not(off), Laws.term_step(nothing_more(den), x, d, a, m, off), x, d, p), Laws.terms(f, 1n+j, Bool.not(off), nothing_more(next), x, d, p), nothing_more(later_den(f, 1n+j, next, d)),
        Equal.cong(Laws.Sum, Laws.Sum, z => Laws.terms(f, 1n+j, Bool.not(off), z, x, d, p), Laws.term_step(nothing_more(den), x, d, a, m, off), nothing_more(next), nothing_step(off, den, x, d, a, m)),
        nothing_terms(f, 1n+j, Bool.not(off), next, x, d, p))

# Twice the divisor times the unit is the unit times twice the divisor.
law unit_back:
  for +den: Nat
  for +unit: Nat
  {Nat.mul(unit, Nat.add(den, den)) == Nat.mul(den, Nat.mul(2n, unit)) : Nat}

def unit_back(den, unit):
  +both = Nat.add(Nat.mul(unit, den), Nat.mul(unit, den))
  +two = Nat.mul(2n, unit)
  +e2 = Equal.cong(Nat, Nat, z => Nat.add(unit, z), Nat.add(unit, 0n), unit, N.Nat.add_zero_r(unit))
  +right = eq_trans3(Nat, Nat.mul(den, two), Nat.mul(den, Nat.add(unit, unit)), Nat.mul(Nat.add(unit, unit), den), both,
    Equal.cong(Nat, Nat, z => Nat.mul(den, z), two, Nat.add(unit, unit), e2),
    N.Nat.mul_comm(den, Nat.add(unit, unit)),
    N.Nat.mul_add_r(unit, unit, den))
  Equal.trans(Nat, Nat.mul(unit, Nat.add(den, den)), both, Nat.mul(den, two),
    N.Nat.mul_add_l(unit, den, den),
    Equal.sym(Nat, Nat.mul(den, two), both, right))

law nothing_cut:
  for +den: Nat
  for +unit: Nat
  for +h: {Nat.is_le(1n, den) == True{} : Bool}
  {Laws.cut_to(nothing_more(den), unit) == unit : Nat}

def nothing_cut(den, unit, h):
  +w = Nat.add(den, den)
  +hw = N.Nat.le_add_left(1n, den, den, h)
  +dp = Nat.sub(w, 1n)
  +ew = succ_of(w, hw)
  +top = Nat.mul(den, Nat.mul(2n, unit))
  +n = Nat.sub(top, 0n)
  +e1 = Equal.trans(Nat, Nat.add(Nat.mul(unit, 1n+dp), 0n), Nat.mul(unit, 1n+dp), n,
    N.Nat.add_zero_r(Nat.mul(unit, 1n+dp)),
    eq_trans3(Nat, Nat.mul(unit, 1n+dp), Nat.mul(unit, w), top, n,
      Equal.cong(Nat, Nat, z => Nat.mul(unit, z), 1n+dp, w, Equal.sym(Nat, w, 1n+dp, ew)),
      unit_back(den, unit),
      Equal.sym(Nat, n, top, N.Nat.sub_zero(top))))
  +q = N.Nat.div_is(n, unit, 0n, dp, e1, N.Nat.zero_le(dp))
  Equal.trans(Nat, Nat.div(n, w), Nat.div(n, 1n+dp), unit,
    Equal.cong(Nat, Nat, z => Nat.div(n, z), w, 1n+dp, ew),
    Equal.sym(Nat, unit, Nat.div(n, 1n+dp), q))

law no_days_series:
  for +x: Nat
  for +d: Nat
  for +unit: Nat
  for +some: {Nat.is_le(1n, d) == True{} : Bool}
  {Laws.cut_to(Laws.series_of(11n, x, d, 0n), unit) == unit : Nat}

def no_days_series(x, d, unit, some):
  +next = Nat.mul(Nat.mul(1n, x), 0n)
  +den = Nat.mul(Nat.mul(1n, d), 365n)
  +first = Laws.term_step(one_series_sum(), x, d, 0n, 365n, False{})
  +efirst = sum_same(next, den, Nat.add(den, next), 0n, 0n, den, den, 0n,
    N.Nat.mul_zero_r(Nat.mul(1n, x)),
    {==},
    Equal.trans(Nat, Nat.add(den, next), Nat.add(den, 0n), den,
      Equal.cong(Nat, Nat, z => Nat.add(den, z), next, 0n, N.Nat.mul_zero_r(Nat.mul(1n, x))),
      N.Nat.add_zero_r(den)),
    {==})
  +last = later_den(11n, 1n, den, d)
  +es = Equal.trans(Laws.Sum, Laws.terms(11n, 1n, True{}, first, x, d, 0n), Laws.terms(11n, 1n, True{}, nothing_more(den), x, d, 0n), nothing_more(last),
    Equal.cong(Laws.Sum, Laws.Sum, z => Laws.terms(11n, 1n, True{}, z, x, d, 0n), first, nothing_more(den), efirst),
    nothing_terms(11n, 1n, True{}, den, x, d, 0n))
  +hlast = Equal.trans(Bool, Nat.is_le(1n, last), Nat.is_le(1n, sum_den(Laws.terms(11n, 1n, True{}, first, x, d, 0n))), True{},
    Equal.cong(Laws.Sum, Bool, z => Nat.is_le(1n, sum_den(z)), nothing_more(last), Laws.terms(11n, 1n, True{}, first, x, d, 0n), Equal.sym(Laws.Sum, Laws.terms(11n, 1n, True{}, first, x, d, 0n), nothing_more(last), es)),
    terms_den(11n, 1n, True{}, first, x, d, 0n, some, term_step_den(one_series_sum(), x, d, 0n, 365n, False{}, some, {==}, {==})))
  Equal.trans(Nat, Laws.cut_to(Laws.series_of(11n, x, d, 0n), unit), Laws.cut_to(nothing_more(last), unit), unit,
    Equal.cong(Laws.Sum, Nat, z => Laws.cut_to(z, unit), Laws.terms(11n, 1n, True{}, first, x, d, 0n), nothing_more(last), es),
    nothing_cut(last, unit, hlast))

def Laws.no_days_grow_nothing(x, d, unit, bits, bp, some, fits):
  +b = Nat.add(2n, bp)
  +q = Laws.cut_to(Laws.series_of(11n, x, d, 0n), unit)
  +eq = no_days_series(x, d, unit, some)
  +under = Equal.trans(Bool, Nat.is_le(M.pow2(bits), q), Nat.is_le(M.pow2(bits), unit), False{},
    Equal.cong(Nat, Bool, z => Nat.is_le(M.pow2(bits), z), q, unit, eq),
    fits)
  Equal.trans(Nat, M.day_factor(x, d, 0n, unit, bits, b), q, unit,
    Laws.the_days_left_over_grow_a_sum_by_twelve_terms_of_the_binomial_series(x, d, 0n, unit, bits, bp, some, under),
    eq)

def Laws.from_the_first_instalment_a_day_falls_after_those_due(due, from, to, agree, date, lead, i, cf):
  {==}

def Laws.before_it_a_day_in_a_whole_month_counts_that_months_days(from, to, agree, date, lead, i, cf, w, over, gone, within):
  %Equal.sym(M.Lead, M.lead_of(agree, date), M.Lead{w, over}, gone) : {M.early_place(_, agree, M.months_of(lead), i, cf) == M.Place{w, M.part_factor(i, over, M.days(M.add_months(agree, w), M.add_months(agree, 1n+w)))} : M.Place}
  %Equal.sym(Bool, Nat.is_lt(w, M.months_of(lead)), True{}, within) : {M.Place{w, M.early_factor(_, agree, w, over, i, cf)} == M.Place{w, M.part_factor(i, over, M.days(M.add_months(agree, w), M.add_months(agree, 1n+w)))} : M.Place}
  {==}

def Laws.before_it_a_day_after_the_whole_months_counts_in_days_of_365(from, to, agree, date, lead, i, cf, w, over, gone, past):
  %Equal.sym(M.Lead, M.lead_of(agree, date), M.Lead{w, over}, gone) : {M.early_place(_, agree, M.months_of(lead), i, cf) == M.Place{w, M.day_factor(i, M.month_of(cf), over, M.unit_of(cf), M.bits_of(cf), M.base_of(cf))} : M.Place}
  %Equal.sym(Bool, Nat.is_lt(w, M.months_of(lead)), False{}, past) : {M.Place{w, M.early_factor(_, agree, w, over, i, cf)} == M.Place{w, M.day_factor(i, M.month_of(cf), over, M.unit_of(cf), M.bits_of(cf), M.base_of(cf))} : M.Place}
  {==}

def Laws.a_part_settlement_counts_where_its_day_falls(date, paid, paid_on, rest, agree, rows, i, cf):
  {==}

def Laws.a_balance_is_worked_from_where_its_day_falls_in_the_first_period(cf, alone, settles, agree, rows, credit, i, column, sp, date):
  {==}

def Laws.a_balance_runs_the_first_period_as_the_contract_does(gone, factor, lead, credit, i, column, parts, month, unit, bits, b):
  {==}

def Laws.before_the_first_instalment_the_92_days_do_not_apply(from, to):
  {==}

def Laws.the_contract_is_worked_again_over_its_own_first_period(cf, twelfth, credit, xb, xe, agree, rows):
  {==}

# Where compensatory interest starts
# ---------------------------------

def Laws.interest_starts_at_the_agreement_and_at_each_instalment(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, by_year, eight, nc, info, crr):
  {==}

def Laws.each_instalments_interest_starts_on_its_due_day(j, tbl, first, r):
  {==}

# A fee paid at signing
# ---------------------

def Laws.a_fee_at_signing_comes_off_the_credit_worked_again(cf, given, twelfth, part_alone, floor_nil, so_far, fee, n, first, credit, xb, xe, agree, rows, a, b):
  {==}

def Laws.a_fee_at_signing_comes_off_a_settlement_balance(cf, given, twelfth, part_alone, floor_nil, so_far, fee, show, actual, agree, redr, credit, c, g_ac, tbl, paid, xa, xb, low, settles, own, rows, rb, re):
  {==}

def Laws.the_totals_over_a_schedule_count_a_fee_at_signing(lines, settled, cf, given, twelfth, part_alone, floor_nil, so_far, fee, show, actual, agree, redr, credit, c, g_ac, tbl, paid, xa, xb, low, settles, rows, monthly, other):
  {==}

def Laws.a_fee_at_signing_is_added_to_the_payments_added_up(fee, total):
  {==}

def Laws.a_fee_at_signing_is_not_added_to_a_total_given(actual, total, fee, counted):
  match actual:
    case True{}:
      {==}
    case False{}:
      {==}

# The day a settlement was paid
# -----------------------------

def Laws.a_full_settlement_keeps_its_day_and_the_day_it_was_paid(date, paid, paid_on, rest):
  {==}

# The two searches, the day counts and what counts as level
# --------------------------------------------------------

def Laws.a_months_rate_is_tried_against_the_twelfth_power_half_up(i, x, m, tm, b):
  {==}

# One step of the search keeps what it holds passing the test, or nothing.
law step_passes:
  for +fits: Bool
  for +i: Nat
  for +up: Nat
  for +x: Nat
  for +m: Nat
  for +tm: Nat
  for +b: Nat
  for +h: {Bool.or(Nat.is_eq(i, 0n), M.rate_fits(i, x, m, tm, b)) == True{} : Bool}
  for +e: {M.rate_fits(up, x, m, tm, b) == fits : Bool}
  {Bool.or(Nat.is_eq(M.pick(fits, i, up), 0n), M.rate_fits(M.pick(fits, i, up), x, m, tm, b)) == True{} : Bool}

def step_passes(fits, i, up, x, m, tm, b, h, e):
  match fits:
    case False{}:
      h
    case True{}:
      N.Bool.or_r(Nat.is_eq(up, 0n), M.rate_fits(up, x, m, tm, b), e)

law search_passes:
  for +k: Nat
  for +i: Nat
  for +x: Nat
  for +m: Nat
  for +tm: Nat
  for +b: Nat
  for +h: {Bool.or(Nat.is_eq(i, 0n), M.rate_fits(i, x, m, tm, b)) == True{} : Bool}
  {Bool.or(Nat.is_eq(M.rate_search(k, i, x, m, tm, b), 0n), M.rate_fits(M.rate_search(k, i, x, m, tm, b), x, m, tm, b)) == True{} : Bool}

def search_passes(k, i, x, m, tm, b, h):
  match k:
    case 0n:
      h
    case 1n+j:
      +up = Nat.add(i, M.pow2(j))
      search_passes(j, M.pick(M.rate_fits(up, x, m, tm, b), i, up), x, m, tm, b, step_passes(M.rate_fits(up, x, m, tm, b), i, up, x, m, tm, b, h, {==}))

def Laws.the_rate_the_search_finds_passes_its_test(k, x, m, tm, b):
  search_passes(k, 0n, x, m, tm, b, {==})

# Two steps of a power of two are one of the next.
law twice_on:
  for +i: Nat
  for +p: Nat
  {Nat.add(Nat.add(i, p), p) == Nat.add(i, Nat.mul(2n, p)) : Nat}

def twice_on(i, p):
  Equal.trans(Nat, Nat.add(Nat.add(i, p), p), Nat.add(i, Nat.add(p, p)), Nat.add(i, Nat.add(p, Nat.add(p, 0n))),
    N.Nat.add_assoc(i, p, p),
    Equal.cong(Nat, Nat, z => Nat.add(i, Nat.add(p, z)), p, Nat.add(p, 0n), Equal.sym(Nat, Nat.add(p, 0n), p, N.Nat.add_zero_r(p))))

# One step keeps the rate a step beyond what it holds failing the test.
law step_stops:
  for +fits: Bool
  for +i: Nat
  for +p: Nat
  for +x: Nat
  for +m: Nat
  for +tm: Nat
  for +b: Nat
  for +h: {M.rate_fits(Nat.add(i, Nat.mul(2n, p)), x, m, tm, b) == False{} : Bool}
  for +e: {M.rate_fits(Nat.add(i, p), x, m, tm, b) == fits : Bool}
  {M.rate_fits(Nat.add(M.pick(fits, i, Nat.add(i, p)), p), x, m, tm, b) == False{} : Bool}

def step_stops(fits, i, p, x, m, tm, b, h, e):
  match fits:
    case False{}:
      e
    case True{}:
      Equal.trans(Bool, M.rate_fits(Nat.add(Nat.add(i, p), p), x, m, tm, b), M.rate_fits(Nat.add(i, Nat.mul(2n, p)), x, m, tm, b), False{},
        Equal.cong(Nat, Bool, z => M.rate_fits(z, x, m, tm, b), Nat.add(Nat.add(i, p), p), Nat.add(i, Nat.mul(2n, p)), twice_on(i, p)),
        h)

law search_stops:
  for +k: Nat
  for +i: Nat
  for +x: Nat
  for +m: Nat
  for +tm: Nat
  for +b: Nat
  for +h: {M.rate_fits(Nat.add(i, M.pow2(k)), x, m, tm, b) == False{} : Bool}
  {M.rate_fits(Nat.add(M.rate_search(k, i, x, m, tm, b), 1n), x, m, tm, b) == False{} : Bool}

def search_stops(k, i, x, m, tm, b, h):
  match k:
    case 0n:
      h
    case 1n+j:
      +p = M.pow2(j)
      +up = Nat.add(i, p)
      search_stops(j, M.pick(M.rate_fits(up, x, m, tm, b), i, up), x, m, tm, b, step_stops(M.rate_fits(up, x, m, tm, b), i, p, x, m, tm, b, h, {==}))

def Laws.and_the_next_rate_fails_it(k, x, m, tm, b, h):
  search_stops(k, 0n, x, m, tm, b, h)

def Laws.a_months_rate_is_searched_for_to_17_bits():
  {==}

law step_stops_part:
  for +fits: Bool
  for +i: Nat
  for +p: Nat
  for +one: Nat
  for +e: Nat
  for +len: Nat
  for +right: +List<Nat>
  for +m: Nat
  for +b: Nat
  for +h: {M.factor_fits(Nat.add(one, Nat.add(i, Nat.mul(2n, p))), e, len, right, m, b) == False{} : Bool}
  for +q: {M.factor_fits(Nat.add(one, Nat.add(i, p)), e, len, right, m, b) == fits : Bool}
  {M.factor_fits(Nat.add(one, Nat.add(M.pick(fits, i, Nat.add(i, p)), p)), e, len, right, m, b) == False{} : Bool}

def step_stops_part(fits, i, p, one, e, len, right, m, b, h, q):
  match fits:
    case False{}:
      q
    case True{}:
      Equal.trans(Bool, M.factor_fits(Nat.add(one, Nat.add(Nat.add(i, p), p)), e, len, right, m, b), M.factor_fits(Nat.add(one, Nat.add(i, Nat.mul(2n, p))), e, len, right, m, b), False{},
        Equal.cong(Nat, Bool, z => M.factor_fits(Nat.add(one, z), e, len, right, m, b), Nat.add(Nat.add(i, p), p), Nat.add(i, Nat.mul(2n, p)), twice_on(i, p)),
        h)

# The factor the search holds is `one` and a part; the one after it fails.
law part_search_stops:
  for +k: Nat
  for +i: Nat
  for +one: Nat
  for +e: Nat
  for +len: Nat
  for +right: +List<Nat>
  for +m: Nat
  for +b: Nat
  for +h: {M.factor_fits(Nat.add(one, Nat.add(i, M.pow2(k))), e, len, right, m, b) == False{} : Bool}
  {M.factor_fits(Nat.add(M.factor_search(k, i, one, e, len, right, m, b), 1n), e, len, right, m, b) == False{} : Bool}

def part_search_stops(k, i, one, e, len, right, m, b, h):
  match k:
    case 0n:
      Equal.trans(Bool, M.factor_fits(Nat.add(Nat.add(one, i), 1n), e, len, right, m, b), M.factor_fits(Nat.add(one, Nat.add(i, 1n)), e, len, right, m, b), False{},
        Equal.cong(Nat, Bool, z => M.factor_fits(z, e, len, right, m, b), Nat.add(Nat.add(one, i), 1n), Nat.add(one, Nat.add(i, 1n)), N.Nat.add_assoc(one, i, 1n)),
        h)
    case 1n+j:
      +p = M.pow2(j)
      +up = Nat.add(i, p)
      part_search_stops(j, M.pick(M.factor_fits(Nat.add(one, up), e, len, right, m, b), i, up), one, e, len, right, m, b, step_stops_part(M.factor_fits(Nat.add(one, up), e, len, right, m, b), i, p, one, e, len, right, m, b, h, {==}))

def Laws.and_the_next_factor_fails_it(k, one, e, len, right, m, b, h):
  part_search_stops(k, 0n, one, e, len, right, m, b, h)

# One step of the factor's search keeps what it holds passing the test.
law step_passes_part:
  for +fits: Bool
  for +i: Nat
  for +up: Nat
  for +one: Nat
  for +e: Nat
  for +len: Nat
  for +right: +List<Nat>
  for +m: Nat
  for +b: Nat
  for +h: {M.factor_fits(Nat.add(one, i), e, len, right, m, b) == True{} : Bool}
  for +q: {M.factor_fits(Nat.add(one, up), e, len, right, m, b) == fits : Bool}
  {M.factor_fits(Nat.add(one, M.pick(fits, i, up)), e, len, right, m, b) == True{} : Bool}

def step_passes_part(fits, i, up, one, e, len, right, m, b, h, q):
  match fits:
    case False{}:
      h
    case True{}:
      q

law part_search_passes:
  for +k: Nat
  for +i: Nat
  for +one: Nat
  for +e: Nat
  for +len: Nat
  for +right: +List<Nat>
  for +m: Nat
  for +b: Nat
  for +h: {M.factor_fits(Nat.add(one, i), e, len, right, m, b) == True{} : Bool}
  {M.factor_fits(M.factor_search(k, i, one, e, len, right, m, b), e, len, right, m, b) == True{} : Bool}

def part_search_passes(k, i, one, e, len, right, m, b, h):
  match k:
    case 0n:
      h
    case 1n+j:
      +up = Nat.add(i, M.pow2(j))
      part_search_passes(j, M.pick(M.factor_fits(Nat.add(one, up), e, len, right, m, b), i, up), one, e, len, right, m, b, step_passes_part(M.factor_fits(Nat.add(one, up), e, len, right, m, b), i, up, one, e, len, right, m, b, h, {==}))

def Laws.the_factor_the_search_finds_passes_its_test(k, one, e, len, right, m, b, h):
  part_search_passes(k, 0n, one, e, len, right, m, b, h)

def Laws.the_part_factor_is_searched_for_to_26_bits():
  {==}

def Laws.the_days_of_a_leap_year_are_366():
  {==}

def Laws.the_days_of_an_ordinary_year_are_365():
  {==}

def Laws.instalments_a_pound_apart_are_level():
  {==}

def Laws.and_a_penny_more_apart_are_not():
  {==}
