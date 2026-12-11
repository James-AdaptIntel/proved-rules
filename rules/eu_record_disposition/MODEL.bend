# EU and EIB record disposition and hold gating, with switchable open readings.
#
# Models disposition and hold-gating decisions under Regulation (EU) 2018/1725,
# Council Regulation (EEC, Euratom) No 354/83 (as amended by Council Regulations
# (EC, Euratom) No 1700/2003 and (EU) 2015/496), and the published EIB Historical
# Archives information page and Data Protection Statement.
#
# README.md quotes the statutory and policy text beside each part, lists every
# reading choice (including the four formal switches in Readings below), and states
# what is left out. This is not legal advice and decides no real record's
# disposition. No internal EIB per-document-type retention schedule is embedded:
# retention_years is supplied explicitly by the caller.

import Base

# Facts and reading switches
# --------------------------

# Active legal, audit, investigative, or Article 20 restriction holds.
# Retention authority for ECA, OLAF, and legal-claim holds rests on external
# EU law / litigation holds alongside Regulation (EU) 2018/1725 Article 19(3)(b),
# not Article 25. Under Article 2(1), art20_restriction is effective only when
# contains_personal_data is True{}.
type Holds is Data:
  Holds{eca_audit: Bool, olaf_investigation: Bool, legal_claim: Bool, art20_restriction: Bool}

# Tri-state archival appraisal status under Regulation (EEC, Euratom) No 354/83 Art. 7:
# - Unappraised{}: operational schedule expired without historical-archives appraisal.
# - NotSelected{}: appraised and not selected for permanent historical preservation.
# - SelectedArchive{}: selected for permanent historical preservation.
type Appraisal is Data:
  Unappraised{}
  NotSelected{}
  SelectedArchive{}

# Per-outcome opening / declassification review state after the 30-year threshold
# (Reg. 354/83 Arts. 1(1), 2(1)-(4), 3, 5; EIB Historical Archives Q&A & DPS s. 9):
# - ReviewPending{}: 25-year / 5-year review or 30-year clearance not yet completed.
# - BlockedException{}: withheld under an institutional classification, Euratom Art. 3,
#     commercial-interest, or privacy/sensitive exception (no partial release).
# - PartialRedactionRequired{}: partial opening possible via redacted access copy
#     (Reg. 354/83 Art. 2(1) / Annex pt. 3; Reg. 2018/1725 Arts. 4, 5, 9, 13).
# - ClearedForOpening{}: declassification and personal-data review cleared for HAEU.
type Clearance is Data:
  ReviewPending{}
  BlockedException{}
  PartialRedactionRequired{}
  ClearedForOpening{}

# Four open legal/policy reading choices (default_readings() = True, True, True, False):
# - holds_block_public_opening: True{} = active ECA/OLAF/legal-claim/Art.20 holds suspend
#     30-year archival opening as well as destruction; False{} = only active Article 20 on
#     personal data suspends 30-year opening (destruction still blocked by all holds).
# - expiry_requires_erasure: True{} = Art. 19(1)(a) mandatory erasure at schedule expiry;
#     False{} = Recital (20) periodic review gate (ReviewPeriodic1725{}).
# - open_file_blocks_archival_opening: True{} = EIB closure-prerequisite reading keeps
#     active files RETAIN_ACTIVE; False{} = Reg. 354/83 Art. 1(1) creation-clock reading opens
#     selected archives once years_since_archival_origin >= 30 even if file remains open.
# - archive_wait_for_retention: False{} = closed selected archives < 30y enter internal
#     archival custody immediately; True{} = remain RETAIN_ACTIVE while elapsed_years <
#     retention_years (never delays opening once years_since_archival_origin >= 30).
type Readings is Data:
  Readings{holds_block_public_opening: Bool, expiry_requires_erasure: Bool, open_file_blocks_archival_opening: Bool, archive_wait_for_retention: Bool}

def default_readings() -> Readings:
  Readings{True{}, True{}, True{}, False{}}

# One record's concrete disposition facts, all supplied upstream.
type Record is Data:
  Record{contains_personal_data: Bool, trigger_closed: Bool, retention_years: Nat, elapsed_years: Nat, holds: Holds, appraisal: Appraisal, years_since_archival_origin: Nat, clearance: Clearance}

# The eleven mutually exclusive disposition verdicts.
type Verdict is Data:
  HoldSuspendDisposal{}
  RetainActive{}
  AppraisalRequired{}
  ArchiveRetainInternal{}
  ArchiveReviewRequired{}
  ArchiveWithholdException{}
  ArchivePartialAccessCopy{}
  ArchiveOpenDepositHaeu{}
  ReviewPeriodic1725{}
  DeleteRequired1725{}
  DisposeStandard{}

# Hold evaluation
# ---------------

def effective_art20(contains_personal_data: Bool, h: Holds) -> Bool:
  match h:
    case Holds{_, _, _, art20}:
      Bool.and(contains_personal_data, art20)

def destruction_hold(contains_personal_data: Bool, h: Holds) -> Bool:
  match h:
    case Holds{eca, olaf, legal, art20}:
      Bool.or(eca, Bool.or(olaf, Bool.or(legal, Bool.and(contains_personal_data, art20))))

def opening_hold(holds_block_public_opening: Bool, contains_personal_data: Bool, h: Holds) -> Bool:
  match holds_block_public_opening:
    case True{}:
      destruction_hold(contains_personal_data, h)
    case False{}:
      effective_art20(contains_personal_data, h)

# Archival 30-year opening gate (Reg. 354/83 Arts. 1(1), 2, 3, 5, 8)
# ------------------------------------------------------------------

def clearance_verdict(clearance: Clearance) -> Verdict:
  match clearance:
    case ReviewPending{}:
      ArchiveReviewRequired{}
    case BlockedException{}:
      ArchiveWithholdException{}
    case PartialRedactionRequired{}:
      ArchivePartialAccessCopy{}
    case ClearedForOpening{}:
      ArchiveOpenDepositHaeu{}

def opening_candidate_pick(open_held: Bool, clearance: Clearance) -> Verdict:
  match open_held:
    case True{}:
      HoldSuspendDisposal{}
    case False{}:
      clearance_verdict(clearance)

def expired_non_archive(contains_personal_data: Bool, expiry_requires_erasure: Bool) -> Verdict:
  match contains_personal_data expiry_requires_erasure:
    case True{} True{}:
      DeleteRequired1725{}
    case True{} False{}:
      ReviewPeriodic1725{}
    case False{} _:
      DisposeStandard{}

def hold_or_open_or_closed(dest_held: Bool, closed: Bool, closed_verdict: Verdict) -> Verdict:
  match dest_held closed:
    case True{} _:
      HoldSuspendDisposal{}
    case False{} False{}:
      RetainActive{}
    case False{} True{}:
      closed_verdict

def pick_within_or(within_ret: Bool, expired_verdict: Verdict) -> Verdict:
  match within_ret:
    case True{}:
      RetainActive{}
    case False{}:
      expired_verdict

def pick_archive_pre30(arch_wait: Bool, within_ret: Bool) -> Verdict:
  match arch_wait within_ret:
    case True{} True{}:
      RetainActive{}
    case _ _:
      ArchiveRetainInternal{}

def pick_selected_archive(under30: Bool, closed: Bool, open_blk: Bool, arch_wait: Bool, within_ret: Bool, open_held: Bool, dest_held: Bool, clearance: Clearance) -> Verdict:
  match under30 closed open_blk:
    case False{} True{} _:
      opening_candidate_pick(open_held, clearance)
    case False{} False{} False{}:
      opening_candidate_pick(open_held, clearance)
    case _ False{} True{}:
      hold_or_open_or_closed(dest_held, False{}, RetainActive{})
    case True{} False{} False{}:
      hold_or_open_or_closed(dest_held, False{}, RetainActive{})
    case True{} True{} _:
      hold_or_open_or_closed(dest_held, True{}, pick_archive_pre30(arch_wait, within_ret))

def decide_by_appraisal(app: Appraisal, holds_blk: Bool, req_erase: Bool, open_blk: Bool, arch_wait: Bool, +pd: Bool, closed: Bool, ret_y: Nat, el_y: Nat, +h: Holds, yao: Nat, clr: Clearance) -> Verdict:
  match app:
    case Unappraised{}:
      hold_or_open_or_closed(destruction_hold(pd, h), closed, pick_within_or(Nat.is_lt(el_y, ret_y), AppraisalRequired{}))
    case NotSelected{}:
      hold_or_open_or_closed(destruction_hold(pd, h), closed, pick_within_or(Nat.is_lt(el_y, ret_y), expired_non_archive(pd, req_erase)))
    case SelectedArchive{}:
      pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), opening_hold(holds_blk, pd, h), destruction_hold(pd, h), clr)

def disposition_with(r: Readings, rec: Record) -> Verdict:
  match r rec:
    case Readings{holds_blk, req_erase, open_blk, arch_wait} Record{pd, closed, ret_y, el_y, h, app, yao, clr}:
      decide_by_appraisal(app, holds_blk, req_erase, open_blk, arch_wait, pd, closed, ret_y, el_y, h, yao, clr)

def disposition(rec: Record) -> Verdict:
  disposition_with(default_readings(), rec)
