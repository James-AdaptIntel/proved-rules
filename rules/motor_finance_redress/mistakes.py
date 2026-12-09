"""The mistakes planted in this rule to show that its claims and worked examples catch them.

Run them with ``python3 mutation_check.py rules/motor_finance_redress`` from the top of the library,
which says what "caught" means. No planted number is 3000 or more.
"""

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # Which scheme
    (
        "CONRED 6 starting a day late, on 7 April 2007",
        "earlier(d, Date{2007n, 4n, 6n})",
        "earlier(d, Date{2007n, 4n, 7n})",
        "the_edges_of_the_two_schemes",
    ),
    (
        "CONRED 5 starting a day late, on 2 April 2014",
        "earlier(d, Date{2014n, 4n, 1n})",
        "earlier(d, Date{2014n, 4n, 2n})",
        "the_edges_of_the_two_schemes",
    ),
    (
        "CONRED 5 running a day too long, to 2 November 2024",
        "earlier(d, Date{2024n, 11n, 2n})",
        "earlier(d, Date{2024n, 11n, 3n})",
        "the_edges_of_the_two_schemes",
    ),
    # Thresholds and tables
    (
        "the CONRED 5 de minimis commission taken as 160 pounds",
        "    case Conred5{}:\n      Nat.is_le(pounds_up(comm), 150n)",
        "    case Conred5{}:\n      Nat.is_le(pounds_up(comm), 160n)",
        "commission_above_150_pounds_is_not_excluded_conred_5",
    ),
    (
        "the CONRED 6 de minimis commission taken as 130 pounds",
        "      Nat.is_le(pounds_up(comm), 120n)",
        "      Nat.is_le(pounds_up(comm), 130n)",
        "commission_above_120_pounds_is_not_excluded_conred_6",
    ),
    (
        "pence rounded down to pounds",
        "def pounds_up(c: Nat) -> Nat:\n  ceil_div(c, 100n)",
        "def pounds_up(c: Nat) -> Nat:\n  Nat.div(c, 100n)",
        "pence_are_counted_up_to_pounds_and_thousands",
    ),
    (
        "pounds rounded down to thousands in the credit limit",
        "ceil_div(pounds_up(p), 1000n)",
        "Nat.div(pounds_up(p), 1000n)",
        "credit_is_counted_in_whole_thousands_of_pounds",
    ),
    (
        "very high commission at 45% of the charge for credit",
        "Nat.mul(50n, tcc)",
        "Nat.mul(45n, tcc)",
        "very_high_commission_is_50_percent_of_the_charge_and_22_and_a_half_percent_of_the_credit",
    ),
    (
        "very high commission at 25% of the credit",
        "Nat.mul(225n, tac)",
        "Nat.mul(250n, tac)",
        "very_high_commission_is_50_percent_of_the_charge_and_22_and_a_half_percent_of_the_credit",
    ),
    (
        "high commission at 40% of the charge for credit",
        "Nat.mul(39n, tcc)",
        "Nat.mul(40n, tcc)",
        "high_commission_is_39_percent_of_the_charge_and_10_percent_of_the_credit",
    ),
    (
        "high commission tested on one limit: the 10% of the credit test dropped",
        "Bool.and(Nat.is_le(Nat.mul(39n, tcc), Nat.mul(100n, c)), Nat.is_le(tac, Nat.mul(10n, c)))",
        "Nat.is_le(Nat.mul(39n, tcc), Nat.mul(100n, c))",
        "high_commission_is_39_percent_of_the_charge_and_10_percent_of_the_credit",
    ),
    (
        "high commission needing the commission to be 100% of the credit in place of 10%, which very high no longer implies",
        "Nat.is_le(tac, Nat.mul(10n, c))",
        "Nat.is_le(tac, Nat.mul(1n, c))",
        "very_high_commission_is_high_under_39_and_10",
    ),
    (
        "the challenged high commission test at 60% of the charge",
        "Nat.mul(55n, tcc)",
        "Nat.mul(60n, tcc)",
        "high_commission_challenged_is_55_percent_and_26_percent",
    ),
    (
        "the challenged high commission test at 25% of the credit",
        "Nat.mul(26n, tac)",
        "Nat.mul(25n, tac)",
        "high_commission_challenged_is_55_percent_and_26_percent",
    ),
    (
        "a 5th percentile APR of 4.36 in place of 4.26 for a 2015 CONRED 5 agreement",
        "420n <> 426n",
        "420n <> 436n",
        "the_5th_percentile_for_conred_5_in_2015",
    ),
    (
        "a 5th percentile APR of 5.80 in place of 5.90 for a 2009 CONRED 6 agreement",
        "690n <> 590n <> 590n",
        "690n <> 590n <> 580n",
        "the_5th_percentile_for_conred_6_in_2009",
    ),
    (
        "an APR equal to the 5th percentile taken as above it",
        "Nat.is_le(apr, p5(scope, year))",
        "Nat.is_lt(apr, p5(scope, year))",
        "the_5th_percentile_for_conred_5_in_2014",
    ),
    (
        "a CONRED 5 credit limit of 62 thousand pounds for 2016",
        "56n <> 60n <> 61n",
        "56n <> 60n <> 62n",
        "the_credit_limit_for_conred_5_in_2016",
    ),
    (
        "a CONRED 6 credit limit of 44 thousand pounds for 2010",
        "38n <> 39n <> 43n",
        "38n <> 39n <> 44n",
        "the_credit_limit_for_conred_6_in_2010",
    ),
    (
        "the CONRED 6 credit limit starting a day late, on 7 April 2008",
        "cap6_from(earlier(d, Date{2008n, 4n, 6n}), d)",
        "cap6_from(earlier(d, Date{2008n, 4n, 7n}), d)",
        "the_credit_limit_for_conred_6_in_6_april_2008",
    ),
    (
        "an adapted vehicle held to the credit limit",
        "def credit_ok(adapted: Bool, cap: Cap, credit: Nat) -> Bool:\n  match adapted:\n    case True{}:\n      True{}",
        "def credit_ok(adapted: Bool, cap: Cap, credit: Nat) -> Bool:\n  match adapted:\n    case True{}:\n      False{}",
        "an_adapted_vehicle_has_no_credit_limit",
    ),
    (
        "a credit exactly at the limit taken as above it",
        "          Nat.is_le(thousands(credit), k)",
        "          Nat.is_lt(thousands(credit), k)",
        "credit_within_a_limit_is_allowed",
    ),
    # Multipliers
    (
        "the CONRED 5 multiplier 840 in place of 830",
        "        case False{}:\n          Has{830n}",
        "        case False{}:\n          Has{840n}",
        "the_flat_multiplier_for_conred_5_is_830",
    ),
    (
        "the CONRED 6 multiplier 780 in place of 790",
        "mult_flat(by_year, 790n)",
        "mult_flat(by_year, 780n)",
        "the_flat_multiplier_for_conred_6_is_790",
    ),
    (
        "table 11 giving 759 for 2017",
        "758n <> 807n",
        "759n <> 807n",
        "table_11_for_2017",
    ),
    (
        "table 11 reaching back to 2016",
        "Nat.is_le(2017n, year)",
        "Nat.is_le(2016n, year)",
        "table_11_has_no_row_before_2017",
    ),
    (
        "table 11 reaching on to 2021",
        "Nat.is_le(year, 2020n)",
        "Nat.is_le(year, 2021n)",
        "table_11_has_no_row_after_2020",
    ),
    (
        "the discretionary commission floor taken as the lower of the two figures",
        "Nat.max(Nat.mul(apr, m), Nat.mul(1000n, lowest))",
        "Nat.min(Nat.mul(apr, m), Nat.mul(1000n, lowest))",
        "the_adjusted_rate_with_a_discretionary_commission_arrangement",
    ),
    # The rate table and the calendar
    (
        "a 2007 rate of 6.61 in place of 6.51",
        "651n <> 568n",
        "661n <> 568n",
        "the_compensatory_rates_for_2007_to_2010",
    ),
    (
        "a 2024 rate of 6.10 in place of 6.11",
        "568n <> 611n <> 525n",
        "568n <> 610n <> 525n",
        "the_compensatory_rates_for_2023_to_2025",
    ),
    (
        "the eight_percent reading at 7%",
        "rep(22n, 800n, Nil{})",
        "rep(22n, 700n, Nil{})",
        "the_eight_percent_rate_is_800_every_year",
    ),
    (
        "a leap year divided by 365 days in place of 366",
        "def factor(leap: Bool) -> Nat:\n  match leap:\n    case True{}:\n      365n",
        "def factor(leap: Bool) -> Nat:\n  match leap:\n    case True{}:\n      366n",
        "whole_calendar_years_are_counted_by_their_own_length",
    ),
    (
        "a leap year given 365 days",
        "def year_length(leap: Bool) -> Nat:\n  match leap:\n    case True{}:\n      366n",
        "def year_length(leap: Bool) -> Nat:\n  match leap:\n    case True{}:\n      365n",
        "a_whole_leap_year_is_366_days",
    ),
    # "Every fourth year a leap year" is not planted. The rule counts days only from 2007 to
    # 2028, where it is the same rule, so no answer the rule gives could show it.
    (
        "the day of the year counted from the month, not the months before it",
        "Nat.add(day, before(from_zero(month), leap(year)))",
        "Nat.add(day, before(month, leap(year)))",
        "the_day_of_the_year",
    ),
    (
        "a month on from the 31st landing past the end of a short month",
        "Nat.min(day, month_length(month, leap(year)))",
        "day",
        "months_on_from_a_date",
    ),
    (
        "the same day of the same month taken as earlier",
        "Nat.is_lt(day_a, day_b)",
        "Nat.is_le(day_a, day_b)",
        "which_date_is_earlier",
    ),
    # Relevant arrangements, disclosure, loss and the remedy
    (
        "a discretionary commission at the lowest rate taken as relevant",
        "Bool.and(Bool.not(excl), Bool.not(Nat.is_eq(rate, lowest)))",
        "Bool.not(excl)",
        "a_discretionary_commission_at_the_lowest_rate_is_not_relevant",
    ),
    (
        "a tie relevant even where the exception is shown",
        "Bool.and(tied, Bool.not(exception))",
        "tied",
        "a_tie_is_relevant_unless_the_exception_is_shown",
    ),
    (
        "a tie never treated as disclosed",
        "Bool.and(tied, Bool.not(d_tied))",
        "tied",
        "all_disclosed_means_no_unfair_relationship",
    ),
    (
        "the loss rebuttal allowed on an undisclosed discretionary commission arrangement",
        "Bool.and(unfair, Bool.not(Bool.and(rebut, Bool.not(undisclosed_dca))))",
        "Bool.and(unfair, Bool.not(rebut))",
        "an_undisclosed_dca_cannot_be_rebutted",
    ),
    (
        "commission repayment where the commission is very high or the arrangement is tied, and not both",
        "Bool.or(every, Bool.and(high, Bool.and(very, Bool.or(tied, dca))))",
        "Bool.or(every, Bool.and(high, Bool.or(very, Bool.or(tied, dca))))",
        "the_remedy_is_the_hybrid_otherwise",
    ),
    (
        "every_case no longer making every case a commission repayment case",
        "Bool.or(every, Bool.and(high, Bool.and(very, Bool.or(tied, dca))))",
        "Bool.and(every, Bool.and(high, Bool.and(very, Bool.or(tied, dca))))",
        "every_case_makes_every_case_a_commission_repayment_case",
    ),
    (
        "the 90% cap applied to commission repayment",
        "Ans{scope, True{}, NcNone{}, info, CommissionRepayment{}, Has{c}, HyNone{}, Pay{c}}",
        "Ans{scope, True{}, NcNone{}, info, CommissionRepayment{}, Has{c}, HyNone{}, Pay{Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n)}}",
        "a_commission_repayment_case_gets_c_exactly",
    ),
    (
        "the 5th percentile cut-off applied to commission repayment",
        "def crr_flag(scope: Scheme, year: Nat, apr: Nat, every: Bool, und: Rel, very: Bool) -> Bool:\n  repayment(every, und, very)",
        "def crr_flag(scope: Scheme, year: Nat, apr: Nat, every: Bool, und: Rel, very: Bool) -> Bool:\n  Bool.and(repayment(every, und, very), Bool.not(minimal(scope, year, apr)))",
        "the_5th_percentile_test_never_applies_to_commission_repayment",
    ),
    (
        "only the commission above a threshold repaid",
        "def crr_from(+comm: Nat, i: Nat) -> Nat:\n  Nat.add(comm, i)",
        "def crr_from(+comm: Nat, i: Nat) -> Nat:\n  Nat.add(Nat.sub(comm, Nat.mul(10n, 12n)), i)",
        "the_commission_repayment_is_commission_plus_interest",
    ),
    # The hybrid figures
    (
        "half a penny rounding down in H",
        "Nat.div(Nat.add(Nat.add(c, d), 1n), 2n)",
        "Nat.div(Nat.add(c, d), 2n)",
        "the_hybrid_figures_are_built_as_the_rules_say",
    ),
    (
        "cap 1 as 100% of C",
        "Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n)",
        "Nat.div(Nat.add(Nat.mul(10n, c), 5n), 10n)",
        "the_hybrid_figures_are_built_as_the_rules_say",
    ),
    (
        "cap 1 rounding down",
        "Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n)",
        "Nat.div(Nat.mul(9n, c), 10n)",
        "the_hybrid_figures_are_built_as_the_rules_say",
    ),
    (
        "cap 2 left out of the hybrid redress",
        "lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3)",
        "lessen(Nat.min(h, cap1), cap3)",
        "the_hybrid_redress_is_no_more_than_cap_2",
    ),
    (
        "cap 3 ignored when the payments made are given",
        "    case Has{x}:\n      Nat.min(m, x)",
        "    case Has{x}:\n      m",
        "the_hybrid_redress_is_no_more_than_cap_3_when_given",
    ),
    (
        "the interest on the shortfall left out of cap 2 and D",
        "Nat.add(Nat.mul(n, diff), i)",
        "Nat.mul(n, diff)",
        "the_shortfall_is_n_times_the_difference_and_interest",
    ),
    (
        "a minimal cost of credit leaving no figure",
        "  match minimal:\n    case True{}:\n      HyMin{}",
        "  match minimal:\n    case True{}:\n      HyNo11{}",
        "an_apr_at_or_below_the_5th_percentile_gives_nothing",
    ),
    # The steps and the switches
    (
        "no commission taken as a credit above the limit",
        "        case True{}:\n          NcNoCommission{}",
        "        case True{}:\n          NcAboveLimit{}",
        "no_commission_is_not_covered_in_conred_5",
    ),
    (
        "scheme_1 quashed leaving a CONRED 6 agreement with a figure of 0",
        "NoRemedy{}, Nope{}, HyNone{}, NoFig{Scheme1{}}}",
        "NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}",
        "scheme_1_quashed_gives_no_figure_for_conred_6",
    ),
    (
        "liability_rules quashed leaving a figure of 0",
        "NoRemedy{}, Nope{}, HyNone{}, NoFig{Liability{}}}",
        "NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}",
        "liability_rules_quashed_gives_no_figure",
    ),
    (
        "redress_rules quashed leaving a figure of 0",
        "NoRemedy{}, Nope{}, HyNone{}, NoFig{RedressRules{}}}",
        "NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}",
        "redress_rules_quashed_gives_no_figure_where_there_is_loss",
    ),
    # Interest and the payment
    (
        "interest computed with the carry dropped at each halving step",
        "Nat.div(Nat.add(Nat.mul(left_over(fewer, Nat.div(base, 2n), sent, divisor), 2n), Nat.mul(Nat.mod(base, 2n), sent)), divisor))",
        "0n)",
        "interest_is_the_rounded_half_up_quotient",
    ),
    (
        "the 8 percent table at 5 percent in 2008",
        "rep(22n, 800n, Nil{})",
        "800n <> 500n <> rep(20n, 800n, Nil{})",
        "the_eight_percent_table_is_no_lower_than_the_table",
    ),
    (
        "the payment's sum built with the next power instead of the current one",
        "Pw{muladd(power, q, Nil{}, 0n, b), muladd(sum, d, power, 0n, b)}",
        "Pw{muladd(power, q, Nil{}, 0n, b), muladd(sum, d, muladd(power, q, Nil{}, 0n, b), 0n, b)}",
        "the_payment_in_a_small_setup_one_in_ten",
    ),
    (
        "the payment's bit search one bit short: the lowest bit is never tried",
        "    case 1n+j:\n      quotient(j, next_m(m, j, s, n, b), s, n, b)",
        "    case 1n+j:\n      match j:\n        case 0n:\n          m\n        case 1n+jj:\n          quotient(j, next_m(m, j, s, n, b), s, n, b)",
        "the_payment_in_a_small_setup_no_interest",
    ),
    # The payment's digit arithmetic
    (
        "comparing two digit lists by their lowest digit only",
        "fin(cmp(xs, ys), x, y)",
        "fin(Nat.cmp(x, y), 0n, 0n)",
        "comparing_digit_lists_is_comparing_the_numbers",
    ),
    (
        "the divisor sum leaving out the newest power each step",
        "Pw{muladd(power, q, Nil{}, 0n, b), muladd(sum, d, power, 0n, b)}",
        "Pw{muladd(power, q, Nil{}, 0n, b), muladd(sum, d, Nil{}, 0n, b)}",
        "the_digits_of_the_sum_add_up_to_the_annuity_divisor",
    ),
    (
        "the by-year multiplier for 2018 taken above the flat 830, as 840",
        "758n <> 807n <> 852n <> 889n",
        "758n <> 840n <> 852n <> 889n",
        "the_by_year_answer_for_2018_is_never_less_than_the_flat_answer",
    ),
    # The scope of the scheme, the rebuttal and the figures wired together
    (
        "no 25 thousand pound limit on a CONRED 6 agreement before 6 April 2008",
        "Bool.and(earlier(d, Date{2008n, 4n, 6n}), Bool.not(Nat.is_le(thousands(credit), 25n)))",
        "False{}",
        "conred_6_not_regulated_is_before_6_april_2008_and_over_25_thousand_pounds",
    ),
    (
        "a limit of nothing, in place of no table limit, before 6 April 2008",
        "      NoCap{}\n    case False{}:",
        "      Cap{0n}\n    case False{}:",
        "there_is_no_table_limit_for_conred_6_in_2007",
    ),
    (
        "an adapted vehicle lifting the 25 thousand pound limit before 6 April 2008",
        "nc_of(scope, not_regulated(scope, agree, credit),",
        "nc_of(scope, Bool.and(Bool.not(adapted), not_regulated(scope, agree, credit)),",
        "a_not_regulated_agreement_is_not_a_case",
    ),
    (
        "the unfairness rebuttal ignored",
        "def not_rebutted(unfair_rebut: Bool, und: Rel) -> Bool:\n  Bool.and(unfair(und), Bool.not(unfair_rebut))",
        "def not_rebutted(unfair_rebut: Bool, und: Rel) -> Bool:\n  unfair(und)",
        "a_rebutted_unfair_relationship_gives_no_redress",
    ),
    (
        "the unfairness rebuttal working only where exactly one arrangement was undisclosed",
        "def not_rebutted(unfair_rebut: Bool, und: Rel) -> Bool:\n  Bool.and(unfair(und), Bool.not(unfair_rebut))",
        "def not_rebutted(unfair_rebut: Bool, und: Rel) -> Bool:\n  match und:\n    case Rel{+dca, +high, +tied}:\n      Bool.and(Bool.or(dca, Bool.or(high, tied)), Bool.not(Bool.and(unfair_rebut, Bool.or(Bool.and(dca, Bool.not(Bool.or(high, tied))), Bool.or(Bool.and(high, Bool.not(Bool.or(dca, tied))), Bool.and(tied, Bool.not(Bool.or(dca, high))))))))",
        "a_rebutted_unfair_relationship_gives_no_redress",
    ),
    (
        "cap 2 taken from the payments at the adjusted rate and the 5th percentile, not the APR and the 5th percentile",
        "shortfall(cf, n, Nat.sub(a, e), g_all)",
        "shortfall(cf, n, Nat.sub(b, e), g_all)",
        "the_hybrid_figures_are_built_from_the_payments_the_rules_say",
    ),
    (
        "D taken from the payments at the APR and the 5th percentile, not the APR and the adjusted rate",
        "shortfall(cf, n, Nat.sub(a, b), g_all)",
        "shortfall(cf, n, Nat.sub(a, e), g_all)",
        "the_hybrid_figures_are_built_from_the_payments_the_rules_say",
    ),
    (
        "the payments at the APR and the adjusted rate passed in the wrong order",
        "figures(cf, payment(cf, p, Nat.mul(apr, 1000n), n), payment(cf, p, adjusted(dca, apr, m), n),",
        "figures(cf, payment(cf, p, adjusted(dca, apr, m), n), payment(cf, p, Nat.mul(apr, 1000n), n),",
        "the_hybrid_is_built_from_the_payments_at_the_apr_the_adjusted_rate_and_the_5th_percentile",
    ),
    (
        "cap 3 not taking the credit off what was paid",
        "cap3_from(cf, Nat.sub(t, tac), g_ac)",
        "cap3_from(cf, t, g_ac)",
        "cap_3_is_what_was_paid_less_the_credit_plus_interest_on_that",
    ),
    (
        "table 11 read a year late",
        "at(Nat.sub(year, 2017n), 758n",
        "at(Nat.sub(year, 2016n), 758n",
        "table_11_for_2017",
    ),
    (
        "the interest walk counting the last day and not the first",
        "      Nat.add(segment(head(tbl), Nat.add(Nat.sub(year_length(leap(y)), os), 1n), leap(y)), walk(k, tail(tbl), 1n+y, 1n, oe))",
        "      Nat.add(segment(head(tbl), Nat.sub(year_length(leap(y)), os), leap(y)), walk(k, tail(tbl), 1n+y, 0n, oe))",
        "the_last_day_of_a_year_is_counted_at_that_years_rate_not_the_next",
    ),
    # Rebuttal reported, and the rounding of the interest and the payment
    (
        "an unfairness rebuttal leaving the finding reported as an unfair relationship",
        "Info{high, very, rel, und, not_rebutted(unfair_rebut, und), loss(not_rebutted(unfair_rebut, und), rebut, dca_of(und))}",
        "Info{high, very, rel, und, unfair(und), loss(not_rebutted(unfair_rebut, und), rebut, dca_of(und))}",
        "a_rebutted_unfair_relationship_is_found_not_unfair",
    ),
    (
        "the interest rounded down in place of half up",
        "def bump(up: Bool) -> Nat:\n  match up:\n    case True{}:\n      1n",
        "def bump(up: Bool) -> Nat:\n  match up:\n    case True{}:\n      0n",
        "interest_is_the_rounded_half_up_quotient",
    ),
    (
        "the monthly payment rounded down in place of half up",
        "quotient(bits, 0n, s, muladd(power, Nat.mul(2n, p), s, 0n, b), b)",
        "quotient(bits, 0n, s, muladd(power, Nat.mul(2n, p), Nil{}, 0n, b), b)",
        "the_payment_is_the_rounded_annuity",
    ),
]
