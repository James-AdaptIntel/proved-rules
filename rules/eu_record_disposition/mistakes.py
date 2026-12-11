"""Planted mistakes against MODEL.bend, each paired with a proved law in LAWS.bend.

Run with ``python3 mutation_check.py rules/eu_record_disposition`` from the top of the library.
Covers single-branch flips, argument swaps, precedence reorders, switch-threading
errors, archive_wait_for_retention ignoring < 30n, and Art. 20 personal-data scope guards.
"""

MUTANTS: list[tuple[str, str, str, str]] = [
    (
        "drop eca hold from destruction_hold",
        "    case Holds{eca, olaf, legal, art20}:\n      Bool.or(eca, Bool.or(olaf, Bool.or(legal, Bool.and(contains_personal_data, art20))))",
        "    case Holds{eca, olaf, legal, art20}:\n      Bool.or(olaf, Bool.or(legal, Bool.and(contains_personal_data, art20)))",
        "all_readings_eca_hold_never_destroys",
    ),
    (
        "drop olaf hold from destruction_hold",
        "      Bool.or(eca, Bool.or(olaf, Bool.or(legal, Bool.and(contains_personal_data, art20))))",
        "      Bool.or(eca, Bool.or(legal, Bool.and(contains_personal_data, art20)))",
        "all_readings_olaf_hold_never_destroys",
    ),
    (
        "drop legal claim hold from destruction_hold",
        "      Bool.or(eca, Bool.or(olaf, Bool.or(legal, Bool.and(contains_personal_data, art20))))",
        "      Bool.or(eca, Bool.or(olaf, Bool.and(contains_personal_data, art20)))",
        "all_readings_legal_claim_hold_never_destroys",
    ),
    (
        "invert contains_personal_data check on art20 restriction",
        "      Bool.and(contains_personal_data, art20)\n\ndef destruction_hold",
        "      Bool.and(Bool.not(contains_personal_data), art20)\n\ndef destruction_hold",
        "all_readings_art20_ignored_without_personal_data",
    ),
    (
        "drop art20 restriction from destruction_hold",
        "      Bool.or(eca, Bool.or(olaf, Bool.or(legal, Bool.and(contains_personal_data, art20))))",
        "      Bool.or(eca, Bool.or(olaf, legal))",
        "all_readings_art20_on_pd_never_destroys",
    ),
    (
        "ignore art20 during archival opening when allow_opening_except_art20 is active",
        "    case False{}:\n      effective_art20(contains_personal_data, h)",
        "    case False{}:\n      False{}",
        "all_readings_art20_on_pd_never_opens_haeu",
    ),
    (
        "allow holds during 30y opening under default suspend_opening",
        "    case True{}:\n      destruction_hold(contains_personal_data, h)",
        "    case True{}:\n      False{}",
        "switch_holds_block_opening_true_suspends",
    ),
    (
        "block opening on non-art20 holds even under allow_opening_except_art20",
        "def opening_hold(holds_block_public_opening: Bool, contains_personal_data: Bool, h: Holds) -> Bool:\n  match holds_block_public_opening:\n    case True{}:\n      destruction_hold(contains_personal_data, h)\n    case False{}:\n      effective_art20(contains_personal_data, h)",
        "def opening_hold(holds_block_public_opening: Bool, contains_personal_data: Bool, h: Holds) -> Bool:\n  destruction_hold(contains_personal_data, h)",
        "switch_holds_block_opening_false_opens_cleared_archive",
    ),
    (
        "unclosed open case falls through to expired verdict",
        "    case False{} False{}:\n      RetainActive{}",
        "    case False{} False{}:\n      closed_verdict",
        "all_readings_open_case_never_destroys",
    ),
    (
        "ignore operational retention window protection",
        "def pick_within_or(within_ret: Bool, expired_verdict: Verdict) -> Verdict:\n  match within_ret:\n    case True{}:\n      RetainActive{}\n    case False{}:\n      expired_verdict",
        "def pick_within_or(within_ret: Bool, expired_verdict: Verdict) -> Verdict:\n  expired_verdict",
        "all_readings_within_retention_never_destroys",
    ),
    (
        "use <= instead of < on operational retention boundary",
        "    case NotSelected{}:\n      hold_or_open_or_closed(destruction_hold(pd, h), closed, pick_within_or(Nat.is_lt(el_y, ret_y), expired_non_archive(pd, req_erase)))",
        "    case NotSelected{}:\n      hold_or_open_or_closed(destruction_hold(pd, h), closed, pick_within_or(Nat.is_le(el_y, ret_y), expired_non_archive(pd, req_erase)))",
        "all_readings_retention_boundary_at_erasure",
    ),
    (
        "skip Art. 7 appraisal gate on unappraised expired files",
        "    case Unappraised{}:\n      hold_or_open_or_closed(destruction_hold(pd, h), closed, pick_within_or(Nat.is_lt(el_y, ret_y), AppraisalRequired{}))",
        "    case Unappraised{}:\n      hold_or_open_or_closed(destruction_hold(pd, h), closed, pick_within_or(Nat.is_lt(el_y, ret_y), expired_non_archive(pd, req_erase)))",
        "all_readings_unappraised_expired_requires_appraisal",
    ),
    (
        "ignore expiry_requires_erasure = periodic_review switch",
        "    case True{} False{}:\n      ReviewPeriodic1725{}",
        "    case True{} False{}:\n      DeleteRequired1725{}",
        "all_readings_expired_pd_review_when_periodic",
    ),
    (
        "apply Reg. 2018/1725 erasure to non-personal expired records",
        "    case False{} _:\n      DisposeStandard{}",
        "    case False{} _:\n      DeleteRequired1725{}",
        "all_readings_expired_non_pd_disposes_standard",
    ),
    (
        "allow 30y opening on closed selected archive at year 29",
        "    case False{} True{} _:\n      opening_candidate_pick(open_held, clearance)",
        "    case _ True{} _:\n      opening_candidate_pick(open_held, clearance)",
        "all_readings_archive_under_30_never_opens_haeu",
    ),
    (
        "lower 30-year statutory threshold to 29n",
        "      pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), opening_hold(holds_blk, pd, h), destruction_hold(pd, h), clr)",
        "      pick_selected_archive(Nat.is_lt(yao, 29n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), opening_hold(holds_blk, pd, h), destruction_hold(pd, h), clr)",
        "all_readings_archive_boundary_29",
    ),
    (
        "swap elapsed_years for years_since_archival_origin on selected archive",
        "      pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), opening_hold(holds_blk, pd, h), destruction_hold(pd, h), clr)",
        "      pick_selected_archive(Nat.is_lt(el_y, 30n), closed, open_blk, arch_wait, Nat.is_lt(yao, ret_y), opening_hold(holds_blk, pd, h), destruction_hold(pd, h), clr)",
        "all_readings_archive_boundary_30",
    ),
    (
        "release unreviewed archives past year 30 directly to HAEU",
        "    case ReviewPending{}:\n      ArchiveReviewRequired{}",
        "    case ReviewPending{}:\n      ArchiveOpenDepositHaeu{}",
        "all_readings_archive_review_pending_never_opens_haeu",
    ),
    (
        "release exception-blocked archives directly to HAEU",
        "    case BlockedException{}:\n      ArchiveWithholdException{}",
        "    case BlockedException{}:\n      ArchiveOpenDepositHaeu{}",
        "all_readings_archive_exception_never_opens_haeu",
    ),
    (
        "release records needing partial access copy directly to HAEU",
        "    case PartialRedactionRequired{}:\n      ArchivePartialAccessCopy{}",
        "    case PartialRedactionRequired{}:\n      ArchiveOpenDepositHaeu{}",
        "all_readings_archive_partial_never_opens_haeu",
    ),
    (
        "ignore open_file_blocks_archival_opening = creation_date_clock switch",
        "    case False{} False{} False{}:\n      opening_candidate_pick(open_held, clearance)",
        "    case False{} False{} False{}:\n      RetainActive{}",
        "switch_open_file_allows_archive_at_30",
    ),
    (
        "let archive_wait_for_retention delay 30-year opening when retention_years > 30",
        "    case False{} True{} _:\n      opening_candidate_pick(open_held, clearance)",
        "    case False{} True{} _:\n      hold_or_open_or_closed(dest_held, True{}, pick_archive_pre30(arch_wait, within_ret))",
        "switch_archive_wait_never_delays_at_30",
    ),
    (
        "ignore archive_wait_for_retention = after_retention_window under 30 years",
        "def pick_archive_pre30(arch_wait: Bool, within_ret: Bool) -> Verdict:\n  match arch_wait within_ret:\n    case True{} True{}:\n      RetainActive{}\n    case _ _:\n      ArchiveRetainInternal{}",
        "def pick_archive_pre30(arch_wait: Bool, within_ret: Bool) -> Verdict:\n  ArchiveRetainInternal{}",
        "switch_archive_wait_for_retention_under_30",
    ),
]
