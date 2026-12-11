# Statutory and institutional claims proved over MODEL.bend.
# Every claim uses literal numbers and independent predicates defined here rather
# than borrowing helpers from MODEL.bend. Read alongside README.md.

import Base
import ./MODEL.bend as M

# Independent predicates for verdict classification
# -------------------------------------------------

def is_destruction(v: M.Verdict) -> Bool:
  match v:
    case M.DeleteRequired1725{}:
      True{}
    case M.DisposeStandard{}:
      True{}
    case _:
      False{}

def is_public_opening(v: M.Verdict) -> Bool:
  match v:
    case M.ArchiveOpenDepositHaeu{}:
      True{}
    case _:
      False{}

def bool_le(a: Bool, b: Bool) -> Bool:
  match a b:
    case False{} _:
      True{}
    case True{} True{}:
      True{}
    case True{} False{}:
      False{}

def holds_le(h1: M.Holds, h2: M.Holds) -> Bool:
  match h1 h2:
    case M.Holds{e1, o1, l1, a1} M.Holds{e2, o2, l2, a2}:
      Bool.and(bool_le(e1, e2), Bool.and(bool_le(o1, o2), Bool.and(bool_le(l1, l2), bool_le(a1, a2))))

def verdict_eq(a: M.Verdict, b: M.Verdict) -> Bool:
  match a b:
    case M.HoldSuspendDisposal{} M.HoldSuspendDisposal{}:
      True{}
    case M.RetainActive{} M.RetainActive{}:
      True{}
    case M.AppraisalRequired{} M.AppraisalRequired{}:
      True{}
    case M.ArchiveRetainInternal{} M.ArchiveRetainInternal{}:
      True{}
    case M.ArchiveReviewRequired{} M.ArchiveReviewRequired{}:
      True{}
    case M.ArchiveWithholdException{} M.ArchiveWithholdException{}:
      True{}
    case M.ArchivePartialAccessCopy{} M.ArchivePartialAccessCopy{}:
      True{}
    case M.ArchiveOpenDepositHaeu{} M.ArchiveOpenDepositHaeu{}:
      True{}
    case M.ReviewPeriodic1725{} M.ReviewPeriodic1725{}:
      True{}
    case M.DeleteRequired1725{} M.DeleteRequired1725{}:
      True{}
    case M.DisposeStandard{} M.DisposeStandard{}:
      True{}
    case _ _:
      False{}

# Independent flat decision-table specification (all 16 Readings combinations)
# ----------------------------------------------------------------------------

def spec_opening_outcome(clr: M.Clearance) -> M.Verdict:
  match clr:
    case M.ReviewPending{}:
      M.ArchiveReviewRequired{}
    case M.BlockedException{}:
      M.ArchiveWithholdException{}
    case M.PartialRedactionRequired{}:
      M.ArchivePartialAccessCopy{}
    case M.ClearedForOpening{}:
      M.ArchiveOpenDepositHaeu{}

def spec_hold_bits(pd: Bool, eca: Bool, olaf: Bool, legal: Bool, art20: Bool) -> Bool:
  match eca:
    case True{}:
      True{}
    case False{}:
      match olaf:
        case True{}:
          True{}
        case False{}:
          match legal:
            case True{}:
              True{}
            case False{}:
              Bool.and(pd, art20)

def spec_open_hold_bits(holds_blk: Bool, pd: Bool, eca: Bool, olaf: Bool, legal: Bool, art20: Bool) -> Bool:
  match holds_blk:
    case True{}:
      spec_hold_bits(pd, eca, olaf, legal, art20)
    case False{}:
      Bool.and(pd, art20)

def spec_opening_pick(open_held: Bool, clr: M.Clearance) -> M.Verdict:
  match open_held:
    case True{}:
      M.HoldSuspendDisposal{}
    case False{}:
      spec_opening_outcome(clr)

def spec_unappraised(dest_held: Bool, closed: Bool, lt_ret: Bool) -> M.Verdict:
  match dest_held:
    case True{}:
      M.HoldSuspendDisposal{}
    case False{}:
      match closed lt_ret:
        case False{} _:
          M.RetainActive{}
        case True{} True{}:
          M.RetainActive{}
        case True{} False{}:
          M.AppraisalRequired{}

def spec_not_selected(dest_held: Bool, closed: Bool, lt_ret: Bool, pd: Bool, req_erase: Bool) -> M.Verdict:
  match dest_held:
    case True{}:
      M.HoldSuspendDisposal{}
    case False{}:
      match closed lt_ret:
        case False{} _:
          M.RetainActive{}
        case True{} True{}:
          M.RetainActive{}
        case True{} False{}:
          match pd req_erase:
            case False{} _:
              M.DisposeStandard{}
            case True{} True{}:
              M.DeleteRequired1725{}
            case True{} False{}:
              M.ReviewPeriodic1725{}

def spec_selected_pre30(dest_held: Bool, closed: Bool, arch_wait: Bool, lt_ret: Bool) -> M.Verdict:
  match dest_held:
    case True{}:
      M.HoldSuspendDisposal{}
    case False{}:
      match closed arch_wait lt_ret:
        case False{} _ _:
          M.RetainActive{}
        case True{} True{} True{}:
          M.RetainActive{}
        case True{} _ _:
          M.ArchiveRetainInternal{}

def spec_selected_archive(lt_30: Bool, +closed: Bool, open_blk: Bool, holds_blk: Bool, arch_wait: Bool, +pd: Bool, lt_ret: Bool, eca: Bool, olaf: Bool, legal: Bool, art20: Bool, clr: M.Clearance) -> M.Verdict:
  match lt_30 closed open_blk:
    case False{} True{} _:
      spec_opening_pick(spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20), clr)
    case False{} False{} False{}:
      spec_opening_pick(spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20), clr)
    case True{} _ _:
      spec_selected_pre30(spec_hold_bits(pd, eca, olaf, legal, art20), closed, arch_wait, lt_ret)
    case False{} False{} True{}:
      spec_selected_pre30(spec_hold_bits(pd, eca, olaf, legal, art20), False{}, arch_wait, lt_ret)

def spec_eval(holds_blk: Bool, req_erase: Bool, open_blk: Bool, arch_wait: Bool, +pd: Bool, +closed: Bool, lt_ret: Bool, lt_30: Bool, h: M.Holds, app: M.Appraisal, clr: M.Clearance) -> M.Verdict:
  match h app:
    case M.Holds{eca, olaf, legal, art20} M.Unappraised{}:
      spec_unappraised(spec_hold_bits(pd, eca, olaf, legal, art20), closed, lt_ret)
    case M.Holds{eca, olaf, legal, art20} M.NotSelected{}:
      spec_not_selected(spec_hold_bits(pd, eca, olaf, legal, art20), closed, lt_ret, pd, req_erase)
    case M.Holds{eca, olaf, legal, art20} M.SelectedArchive{}:
      spec_selected_archive(lt_30, closed, open_blk, holds_blk, arch_wait, pd, lt_ret, eca, olaf, legal, art20, clr)

def spec_disposition(r: M.Readings, rec: M.Record) -> M.Verdict:
  match r rec:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Record{pd, closed, ret_y, el_y, h, app, yao, clr}:
      spec_eval(holds_blk, req_erase, open_blk, arch_wait, pd, closed, Nat.is_lt(el_y, ret_y), Nat.is_lt(yao, 30n), h, app, clr)

# Group A: Full-specification equivalence across all 16 reading combinations
# ---------------------------------------------------------------------------

law model_matches_full_spec:
  for +r: M.Readings
  for +rec: M.Record
  {M.disposition_with(r, rec) == spec_disposition(r, rec) : M.Verdict}

# Group B: Destruction safety across all 16 reading combinations
# --------------------------------------------------------------

law all_readings_eca_hold_never_destroys:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +olaf: Bool
  for +legal: Bool
  for +art20: Bool
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, M.Holds{True{}, olaf, legal, art20}, app, yao, clr})) == False{} : Bool}

law all_readings_olaf_hold_never_destroys:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +eca: Bool
  for +legal: Bool
  for +art20: Bool
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, M.Holds{eca, True{}, legal, art20}, app, yao, clr})) == False{} : Bool}

law all_readings_legal_claim_hold_never_destroys:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +eca: Bool
  for +olaf: Bool
  for +art20: Bool
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, M.Holds{eca, olaf, True{}, art20}, app, yao, clr})) == False{} : Bool}

law all_readings_art20_on_pd_never_destroys:
  for +r: M.Readings
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {is_destruction(M.disposition_with(r, M.Record{True{}, closed, ret_y, el_y, M.Holds{eca, olaf, legal, True{}}, app, yao, clr})) == False{} : Bool}

law all_readings_open_case_never_destroys:
  for +r: M.Readings
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {is_destruction(M.disposition_with(r, M.Record{pd, False{}, ret_y, el_y, h, app, yao, clr})) == False{} : Bool}

law all_readings_within_retention_never_destroys:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for lt: {Nat.is_lt(el_y, ret_y) == True{} : Bool}
  for +h: M.Holds
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, app, yao, clr})) == False{} : Bool}

law all_readings_unappraised_never_destroys:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +yao: Nat
  for +clr: M.Clearance
  {is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, M.Unappraised{}, yao, clr})) == False{} : Bool}

law all_readings_selected_archive_never_destroys:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +yao: Nat
  for +clr: M.Clearance
  {is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, M.SelectedArchive{}, yao, clr})) == False{} : Bool}

# Group C: Archival opening safety across all 16 reading combinations
# -------------------------------------------------------------------

law all_readings_unappraised_never_opens_haeu:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +yao: Nat
  for +clr: M.Clearance
  {is_public_opening(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, M.Unappraised{}, yao, clr})) == False{} : Bool}

law all_readings_not_selected_never_opens_haeu:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +yao: Nat
  for +clr: M.Clearance
  {is_public_opening(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, M.NotSelected{}, yao, clr})) == False{} : Bool}

law all_readings_archive_under_30_never_opens_haeu:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +yao: Nat
  for u30: {Nat.is_lt(yao, 30n) == True{} : Bool}
  for +clr: M.Clearance
  {is_public_opening(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, M.SelectedArchive{}, yao, clr})) == False{} : Bool}

law all_readings_archive_review_pending_never_opens_haeu:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +yao: Nat
  {is_public_opening(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, M.SelectedArchive{}, yao, M.ReviewPending{}})) == False{} : Bool}

law all_readings_archive_exception_never_opens_haeu:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +yao: Nat
  {is_public_opening(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, M.SelectedArchive{}, yao, M.BlockedException{}})) == False{} : Bool}

law all_readings_archive_partial_never_opens_haeu:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +yao: Nat
  {is_public_opening(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, M.SelectedArchive{}, yao, M.PartialRedactionRequired{}})) == False{} : Bool}

law all_readings_art20_on_pd_never_opens_haeu:
  for +r: M.Readings
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {is_public_opening(M.disposition_with(r, M.Record{True{}, closed, ret_y, el_y, M.Holds{eca, olaf, legal, True{}}, app, yao, clr})) == False{} : Bool}

# Group D: All-readings hold monotonicity & Art. 20 personal-data scope
# ---------------------------------------------------------------------

law all_readings_hold_monotonicity_destruction:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h1: M.Holds
  for +h2: M.Holds
  for hle: {holds_le(h1, h2) == True{} : Bool}
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {bool_le(is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h2, app, yao, clr})), is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h1, app, yao, clr}))) == True{} : Bool}

law all_readings_hold_monotonicity_opening:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h1: M.Holds
  for +h2: M.Holds
  for hle: {holds_le(h1, h2) == True{} : Bool}
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {bool_le(is_public_opening(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h2, app, yao, clr})), is_public_opening(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h1, app, yao, clr}))) == True{} : Bool}

law all_readings_art20_ignored_without_personal_data:
  for +r: M.Readings
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  for +art20: Bool
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {M.disposition_with(r, M.Record{False{}, closed, ret_y, el_y, M.Holds{eca, olaf, legal, art20}, app, yao, clr}) == M.disposition_with(r, M.Record{False{}, closed, ret_y, el_y, M.Holds{eca, olaf, legal, False{}}, app, yao, clr}) : M.Verdict}

# Group E: All-readings outcome and exact year-boundary laws
# ----------------------------------------------------------

law all_readings_unappraised_expired_requires_appraisal:
  for +r: M.Readings
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for ge: {Nat.is_le(ret_y, el_y) == True{} : Bool}
  for +yao: Nat
  for +clr: M.Clearance
  {M.disposition_with(r, M.Record{pd, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.Unappraised{}, yao, clr}) == M.AppraisalRequired{} : M.Verdict}

law all_readings_expired_pd_erasure_when_proactive:
  for +holds_blk: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for ge: {Nat.is_le(ret_y, el_y) == True{} : Bool}
  for +yao: Nat
  for +clr: M.Clearance
  {M.disposition_with(M.Readings{holds_blk, True{}, open_blk, arch_wait}, M.Record{True{}, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.NotSelected{}, yao, clr}) == M.DeleteRequired1725{} : M.Verdict}

law all_readings_expired_pd_review_when_periodic:
  for +holds_blk: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for ge: {Nat.is_le(ret_y, el_y) == True{} : Bool}
  for +yao: Nat
  for +clr: M.Clearance
  {M.disposition_with(M.Readings{holds_blk, False{}, open_blk, arch_wait}, M.Record{True{}, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.NotSelected{}, yao, clr}) == M.ReviewPeriodic1725{} : M.Verdict}

law all_readings_expired_non_pd_disposes_standard:
  for +r: M.Readings
  for +ret_y: Nat
  for +el_y: Nat
  for ge: {Nat.is_le(ret_y, el_y) == True{} : Bool}
  for +yao: Nat
  for +clr: M.Clearance
  {M.disposition_with(r, M.Record{False{}, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.NotSelected{}, yao, clr}) == M.DisposeStandard{} : M.Verdict}

law all_readings_cleared_archive_at_30_opens_when_unheld:
  for +r: M.Readings
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +yao: Nat
  for ge30: {Nat.is_le(30n, yao) == True{} : Bool}
  {M.disposition_with(r, M.Record{pd, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.SelectedArchive{}, yao, M.ClearedForOpening{}}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}

law all_readings_retention_boundary_before:
  for +r: M.Readings
  for +pd: Bool
  for +n: Nat
  for +yao: Nat
  for +clr: M.Clearance
  {M.disposition_with(r, M.Record{pd, True{}, (1n + n : Nat), n, M.Holds{False{}, False{}, False{}, False{}}, M.NotSelected{}, yao, clr}) == M.RetainActive{} : M.Verdict}

law all_readings_retention_boundary_at_erasure:
  for +holds_blk: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +n: Nat
  for +yao: Nat
  for +clr: M.Clearance
  {M.disposition_with(M.Readings{holds_blk, True{}, open_blk, arch_wait}, M.Record{True{}, True{}, n, n, M.Holds{False{}, False{}, False{}, False{}}, M.NotSelected{}, yao, clr}) == M.DeleteRequired1725{} : M.Verdict}

law all_readings_archive_boundary_29:
  for +holds_blk: Bool
  for +req_erase: Bool
  for +open_blk: Bool
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +clr: M.Clearance
  {M.disposition_with(M.Readings{holds_blk, req_erase, open_blk, False{}}, M.Record{pd, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.SelectedArchive{}, 29n, clr}) == M.ArchiveRetainInternal{} : M.Verdict}

law all_readings_archive_boundary_30:
  for +r: M.Readings
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  {M.disposition_with(r, M.Record{pd, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.SelectedArchive{}, 30n, M.ClearedForOpening{}}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}

# Group F: Exact reading switch effects & archive-30 frame guarantees
# ------------------------------------------------------------------

law switch_holds_block_opening_true_suspends:
  for +req_erase: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +olaf: Bool
  for +legal: Bool
  for +art20: Bool
  for +clr: M.Clearance
  {M.disposition_with(M.Readings{True{}, req_erase, open_blk, arch_wait}, M.Record{pd, True{}, ret_y, el_y, M.Holds{True{}, olaf, legal, art20}, M.SelectedArchive{}, 30n, clr}) == M.HoldSuspendDisposal{} : M.Verdict}

law switch_holds_block_opening_false_opens_cleared_archive:
  for +req_erase: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  {M.disposition_with(M.Readings{False{}, req_erase, open_blk, arch_wait}, M.Record{pd, True{}, ret_y, el_y, M.Holds{eca, olaf, legal, False{}}, M.SelectedArchive{}, 30n, M.ClearedForOpening{}}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}

law switch_open_file_blocks_at_30:
  for +holds_blk: Bool
  for +req_erase: Bool
  for +arch_wait: Bool
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +yao: Nat
  for +clr: M.Clearance
  {M.disposition_with(M.Readings{holds_blk, req_erase, True{}, arch_wait}, M.Record{pd, False{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.SelectedArchive{}, yao, clr}) == M.RetainActive{} : M.Verdict}

law switch_open_file_allows_archive_at_30:
  for +holds_blk: Bool
  for +req_erase: Bool
  for +arch_wait: Bool
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +yao: Nat
  for ge30: {Nat.is_le(30n, yao) == True{} : Bool}
  {M.disposition_with(M.Readings{holds_blk, req_erase, False{}, arch_wait}, M.Record{pd, False{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.SelectedArchive{}, yao, M.ClearedForOpening{}}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}

law switch_archive_wait_for_retention_under_30:
  for +holds_blk: Bool
  for +req_erase: Bool
  for +open_blk: Bool
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for lt_ret: {Nat.is_lt(el_y, ret_y) == True{} : Bool}
  for +yao: Nat
  for u30: {Nat.is_lt(yao, 30n) == True{} : Bool}
  for +clr: M.Clearance
  {M.disposition_with(M.Readings{holds_blk, req_erase, open_blk, True{}}, M.Record{pd, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.SelectedArchive{}, yao, clr}) == M.RetainActive{} : M.Verdict}

law switch_archive_wait_never_delays_at_30:
  for +r: M.Readings
  for +pd: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for lt_ret: {Nat.is_lt(el_y, ret_y) == True{} : Bool}
  for +yao: Nat
  for ge30: {Nat.is_le(30n, yao) == True{} : Bool}
  {M.disposition_with(r, M.Record{pd, True{}, ret_y, el_y, M.Holds{False{}, False{}, False{}, False{}}, M.SelectedArchive{}, yao, M.ClearedForOpening{}}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
