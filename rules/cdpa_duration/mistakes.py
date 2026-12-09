"""The mistakes planted in this rule to show that its claims and worked examples catch them.

Run them with ``python3 mutation_check.py rules/cdpa_duration`` from the top of the library, which
says what "caught" means.
"""

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    ("69 years for 70", "Nat.add(70n, year)", "Nat.add(69n, year)", "one_known_author"),
    ("first joint author to die", "Died{Nat.max(x, y)}", "Died{Nat.min(x, y)}", "covers_every_known_author"),
    (
        "unidentified deaths counted",
        "          Died{0n}\n        case Some{year}:\n          life",
        "          life\n        case Some{year}:\n          life",
        "unidentified_death_is_ignored",
    ),
    (
        "late publication still extends",
        "    case False{}:\n      seventy_years_from(made)\n",
        "    case False{}:\n      seventy_years_from(first)\n",
        "made_available_too_late",
    ),
    ("foreign term longer than ours", "EndOfYear{Nat.min(x, y)}", "EndOfYear{x}", "never_longer_for_a_foreign_work"),
    ("foreign work expired in year 0", "EndOfYear{Nat.min(x, y)}", "EndOfYear{0n}", "foreign_work_gets_the_shorter_term"),
    (
        "UK co-author ignored",
        "Bool.or(uk_origin, Authors.any_uk(authors))",
        "uk_origin",
        "one_uk_author_removes_the_foreign_limit",
    ),
    ("70 years for computer-generated", "Nat.add(50n, year)", "Nat.add(70n, year)", "computer_generated_fifty_years"),
    ("a late name counted", "      Nat.is_le(year, period_end)", "      True{}", "identified_too_late"),
    (
        "foreign limit ignored",
        "      Term.shorter(origin_term, ends_first, here)",
        "      here",
        "foreign_work_gets_the_shorter_term",
    ),
    (
        "early home date left undated",
        "Term.under_floor(ends_first, x)",
        "NotYetFixed{}",
        "living_author_early_home_date_applies",
    ),
    (
        "late home date taken as fixed",
        "Term.under_floor(ends_first, x)",
        "EndOfYear{x}",
        "living_author_late_home_date_waits",
    ),
    (
        "only the year made holds the term up, not a recorded death",
        "Bool.or(Nat.is_le(x, seventy_years_from(made)), Authors.any_death_reaches(authors, x))",
        "Nat.is_le(x, seventy_years_from(made))",
        "a_coauthor_who_died_in_2025_fixes_the_home_date_2080",
    ),
    (
        "any recorded death fixes the home date",
        "      Nat.is_le(year, seventy_years_from(died))",
        "      True{}",
        "a_coauthor_who_died_in_2000_leaves_no_date",
    ),
    (
        "an unidentified author's death fixes the home date",
        "        case None{}:\n          False{}\n        case Some{known}:\n          Life.death_reaches(life, year)",
        "        case None{}:\n          Life.death_reaches(life, year)\n        case Some{known}:\n          Life.death_reaches(life, year)",
        "unidentified_death_is_ignored",
    ),
]
