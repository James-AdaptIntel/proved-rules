# Proofs of LAWS.bend over MODEL.bend.
# `bend PROOF.bend` checks them; `bend PROOF.bend --verdict` rechecks them
# with the Lean-proven kernel. Arithmetic and Boolean lemmas are imported
# from ../../base/NAT.bend and ../../base/BOOL.bend. Every proof is total and checked.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ../../base/NAT.bend as N
import ../../base/BOOL.bend as B

# Core equivalence & Boolean helper lemmas
# ----------------------------------------

law hold_bits_eq:
  for +pd: Bool
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  for +art20: Bool
  {M.destruction_hold(pd, M.Holds{eca, olaf, legal, art20}) == Laws.spec_hold_bits(pd, eca, olaf, legal, art20) : Bool}

def hold_bits_eq(pd, eca, olaf, legal, art20):
  match eca:
    case True{}:
      {==}
    case False{}:
      match olaf:
        case True{}:
          {==}
        case False{}:
          match legal:
            case True{}:
              {==}
            case False{}:
              {==}

law open_hold_bits_eq:
  for +holds_blk: Bool
  for +pd: Bool
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  for +art20: Bool
  {M.opening_hold(holds_blk, pd, M.Holds{eca, olaf, legal, art20}) == Laws.spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20) : Bool}

def open_hold_bits_eq(holds_blk, pd, eca, olaf, legal, art20):
  match holds_blk:
    case True{}:
      hold_bits_eq(pd, eca, olaf, legal, art20)
    case False{}:
      {==}

law opening_pick_eq:
  for +open_held: Bool
  for +clr: M.Clearance
  {M.opening_candidate_pick(open_held, clr) == Laws.spec_opening_pick(open_held, clr) : M.Verdict}

def opening_pick_eq(open_held, clr):
  match open_held clr:
    case True{} _:
      {==}
    case False{} M.ReviewPending{}:
      {==}
    case False{} M.BlockedException{}:
      {==}
    case False{} M.PartialRedactionRequired{}:
      {==}
    case False{} M.ClearedForOpening{}:
      {==}

law pre30_eq:
  for +dest_held: Bool
  for +closed: Bool
  for +arch_wait: Bool
  for +lt_ret: Bool
  {M.hold_or_open_or_closed(dest_held, closed, M.pick_archive_pre30(arch_wait, lt_ret)) == Laws.spec_selected_pre30(dest_held, closed, arch_wait, lt_ret) : M.Verdict}

def pre30_eq(dest_held, closed, arch_wait, lt_ret):
  match dest_held closed arch_wait lt_ret:
    case True{} _ _ _:
      {==}
    case False{} False{} _ _:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} _:
      {==}

law false_closed_pre30_eq:
  for +dest_held: Bool
  for +arch_wait: Bool
  for +lt_ret: Bool
  {M.hold_or_open_or_closed(dest_held, False{}, M.RetainActive{}) == Laws.spec_selected_pre30(dest_held, False{}, arch_wait, lt_ret) : M.Verdict}

def false_closed_pre30_eq(dest_held, arch_wait, lt_ret):
  match dest_held:
    case True{}:
      {==}
    case False{}:
      {==}

law unappraised_eq:
  for +dest_held: Bool
  for +closed: Bool
  for +lt_ret: Bool
  {M.hold_or_open_or_closed(dest_held, closed, M.pick_within_or(lt_ret, M.AppraisalRequired{})) == Laws.spec_unappraised(dest_held, closed, lt_ret) : M.Verdict}

def unappraised_eq(dest_held, closed, lt_ret):
  match dest_held closed lt_ret:
    case True{} _ _:
      {==}
    case False{} False{} _:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}

law not_selected_eq:
  for +dest_held: Bool
  for +closed: Bool
  for +lt_ret: Bool
  for +pd: Bool
  for +req_erase: Bool
  {M.hold_or_open_or_closed(dest_held, closed, M.pick_within_or(lt_ret, M.expired_non_archive(pd, req_erase))) == Laws.spec_not_selected(dest_held, closed, lt_ret, pd, req_erase) : M.Verdict}

def not_selected_eq(dest_held, closed, lt_ret, pd, req_erase):
  match dest_held closed lt_ret pd req_erase:
    case True{} _ _ _ _:
      {==}
    case False{} False{} _ _ _:
      {==}
    case False{} True{} True{} _ _:
      {==}
    case False{} True{} False{} False{} _:
      {==}
    case False{} True{} False{} True{} True{}:
      {==}
    case False{} True{} False{} True{} False{}:
      {==}

law selected_eq_gen:
  for +lt_30: Bool
  for +closed: Bool
  for +open_blk: Bool
  for +holds_blk: Bool
  for +arch_wait: Bool
  for +pd: Bool
  for +lt_ret: Bool
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  for +art20: Bool
  for +clr: M.Clearance
  {M.pick_selected_archive(lt_30, closed, open_blk, arch_wait, lt_ret, M.opening_hold(holds_blk, pd, M.Holds{eca, olaf, legal, art20}), M.destruction_hold(pd, M.Holds{eca, olaf, legal, art20}), clr) == Laws.spec_selected_archive(lt_30, closed, open_blk, holds_blk, arch_wait, pd, lt_ret, eca, olaf, legal, art20, clr) : M.Verdict}

def selected_eq_gen(lt_30, closed, open_blk, holds_blk, arch_wait, pd, lt_ret, eca, olaf, legal, art20, clr):
  match lt_30 closed open_blk:
    case False{} True{} _:
      %Equal.sym(Bool, M.opening_hold(holds_blk, pd, M.Holds{eca, olaf, legal, art20}), Laws.spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20), open_hold_bits_eq(holds_blk, pd, eca, olaf, legal, art20)) :
        {M.opening_candidate_pick(_, clr) == Laws.spec_opening_pick(Laws.spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20), clr) : M.Verdict}
      opening_pick_eq(Laws.spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20), clr)
    case False{} False{} False{}:
      %Equal.sym(Bool, M.opening_hold(holds_blk, pd, M.Holds{eca, olaf, legal, art20}), Laws.spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20), open_hold_bits_eq(holds_blk, pd, eca, olaf, legal, art20)) :
        {M.opening_candidate_pick(_, clr) == Laws.spec_opening_pick(Laws.spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20), clr) : M.Verdict}
      opening_pick_eq(Laws.spec_open_hold_bits(holds_blk, pd, eca, olaf, legal, art20), clr)
    case False{} False{} True{}:
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{eca, olaf, legal, art20}), Laws.spec_hold_bits(pd, eca, olaf, legal, art20), hold_bits_eq(pd, eca, olaf, legal, art20)) :
        {M.hold_or_open_or_closed(_, False{}, M.RetainActive{}) == Laws.spec_selected_pre30(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), False{}, arch_wait, lt_ret) : M.Verdict}
      false_closed_pre30_eq(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), arch_wait, lt_ret)
    case True{} False{} True{}:
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{eca, olaf, legal, art20}), Laws.spec_hold_bits(pd, eca, olaf, legal, art20), hold_bits_eq(pd, eca, olaf, legal, art20)) :
        {M.hold_or_open_or_closed(_, False{}, M.RetainActive{}) == Laws.spec_selected_pre30(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), False{}, arch_wait, lt_ret) : M.Verdict}
      false_closed_pre30_eq(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), arch_wait, lt_ret)
    case True{} False{} False{}:
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{eca, olaf, legal, art20}), Laws.spec_hold_bits(pd, eca, olaf, legal, art20), hold_bits_eq(pd, eca, olaf, legal, art20)) :
        {M.hold_or_open_or_closed(_, False{}, M.RetainActive{}) == Laws.spec_selected_pre30(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), False{}, arch_wait, lt_ret) : M.Verdict}
      false_closed_pre30_eq(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), arch_wait, lt_ret)
    case True{} True{} _:
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{eca, olaf, legal, art20}), Laws.spec_hold_bits(pd, eca, olaf, legal, art20), hold_bits_eq(pd, eca, olaf, legal, art20)) :
        {M.hold_or_open_or_closed(_, True{}, M.pick_archive_pre30(arch_wait, lt_ret)) == Laws.spec_selected_pre30(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), True{}, arch_wait, lt_ret) : M.Verdict}
      pre30_eq(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), True{}, arch_wait, lt_ret)

def Laws.model_matches_full_spec(r, rec):
  match r rec:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Record{pd, closed, ret_y, el_y, M.Holds{eca, olaf, legal, art20}, M.Unappraised{}, yao, clr}:
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{eca, olaf, legal, art20}), Laws.spec_hold_bits(pd, eca, olaf, legal, art20), hold_bits_eq(pd, eca, olaf, legal, art20)) :
        {M.hold_or_open_or_closed(_, closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{})) == Laws.spec_unappraised(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), closed, Nat.is_lt(el_y, ret_y)) : M.Verdict}
      unappraised_eq(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), closed, Nat.is_lt(el_y, ret_y))
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Record{pd, closed, ret_y, el_y, M.Holds{eca, olaf, legal, art20}, M.NotSelected{}, yao, clr}:
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{eca, olaf, legal, art20}), Laws.spec_hold_bits(pd, eca, olaf, legal, art20), hold_bits_eq(pd, eca, olaf, legal, art20)) :
        {M.hold_or_open_or_closed(_, closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.expired_non_archive(pd, req_erase))) == Laws.spec_not_selected(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), closed, Nat.is_lt(el_y, ret_y), pd, req_erase) : M.Verdict}
      not_selected_eq(Laws.spec_hold_bits(pd, eca, olaf, legal, art20), closed, Nat.is_lt(el_y, ret_y), pd, req_erase)
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Record{pd, closed, ret_y, el_y, M.Holds{eca, olaf, legal, art20}, M.SelectedArchive{}, yao, clr}:
      selected_eq_gen(Nat.is_lt(yao, 30n), closed, open_blk, holds_blk, arch_wait, pd, Nat.is_lt(el_y, ret_y), eca, olaf, legal, art20, clr)

# Shared safety & monotonicity lemmas
# -----------------------------------

law open_cand_never_destroys:
  for +open_held: Bool
  for +clr: M.Clearance
  {Laws.is_destruction(M.opening_candidate_pick(open_held, clr)) == False{} : Bool}

def open_cand_never_destroys(open_held, clr):
  match open_held clr:
    case True{} _:
      {==}
    case False{} M.ReviewPending{}:
      {==}
    case False{} M.BlockedException{}:
      {==}
    case False{} M.PartialRedactionRequired{}:
      {==}
    case False{} M.ClearedForOpening{}:
      {==}

law selected_dest_hold_never_destroys:
  for +u30: Bool
  for +closed: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +within_ret: Bool
  for +open_held: Bool
  for +clr: M.Clearance
  {Laws.is_destruction(M.pick_selected_archive(u30, closed, open_blk, arch_wait, within_ret, open_held, True{}, clr)) == False{} : Bool}

def selected_dest_hold_never_destroys(u30, closed, open_blk, arch_wait, within_ret, open_held, clr):
  match u30 closed open_blk:
    case False{} True{} _:
      open_cand_never_destroys(open_held, clr)
    case False{} False{} False{}:
      open_cand_never_destroys(open_held, clr)
    case _ False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case True{} True{} _:
      {==}

law hold_never_destroys_helper:
  for +r: M.Readings
  for +pd: Bool
  for +closed: Bool
  for +ret_y: Nat
  for +el_y: Nat
  for +h: M.Holds
  for +hdest: {M.destruction_hold(pd, h) == True{} : Bool}
  for +app: M.Appraisal
  for +yao: Nat
  for +clr: M.Clearance
  {Laws.is_destruction(M.disposition_with(r, M.Record{pd, closed, ret_y, el_y, h, app, yao, clr})) == False{} : Bool}

def hold_never_destroys_helper(r, pd, closed, ret_y, el_y, h, hdest, app, yao, clr):
  match r app:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Unappraised{}:
      %Equal.sym(Bool, M.destruction_hold(pd, h), True{}, hdest) :
        {Laws.is_destruction(M.hold_or_open_or_closed(_, closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{}))) == False{} : Bool}
      {==}
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.NotSelected{}:
      %Equal.sym(Bool, M.destruction_hold(pd, h), True{}, hdest) :
        {Laws.is_destruction(M.hold_or_open_or_closed(_, closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.expired_non_archive(pd, req_erase)))) == False{} : Bool}
      {==}
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.SelectedArchive{}:
      %Equal.sym(Bool, M.destruction_hold(pd, h), True{}, hdest) :
        {Laws.is_destruction(M.pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), _, clr)) == False{} : Bool}
      selected_dest_hold_never_destroys(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), clr)

law hold_bits_olaf_true:
  for +eca: Bool
  for +legal: Bool
  for +pd: Bool
  for +art20: Bool
  {Bool.or(eca, Bool.or(True{}, Bool.or(legal, Bool.and(pd, art20)))) == True{} : Bool}

def hold_bits_olaf_true(eca, legal, pd, art20):
  B.Bool.or_true_r(eca)

law hold_bits_legal_true:
  for +eca: Bool
  for +olaf: Bool
  for +pd: Bool
  for +art20: Bool
  {Bool.or(eca, Bool.or(olaf, Bool.or(True{}, Bool.and(pd, art20)))) == True{} : Bool}

def hold_bits_legal_true(eca, olaf, pd, art20):
  %Equal.sym(Bool, Bool.or(olaf, True{}), True{}, B.Bool.or_true_r(olaf)) :
    {Bool.or(eca, _) == True{} : Bool}
  B.Bool.or_true_r(eca)

law hold_bits_art20_pd_true:
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  {Bool.or(eca, Bool.or(olaf, Bool.or(legal, Bool.and(True{}, True{})))) == True{} : Bool}

def hold_bits_art20_pd_true(eca, olaf, legal):
  %Equal.sym(Bool, Bool.or(legal, True{}), True{}, B.Bool.or_true_r(legal)) :
    {Bool.or(eca, Bool.or(olaf, _)) == True{} : Bool}
  %Equal.sym(Bool, Bool.or(olaf, True{}), True{}, B.Bool.or_true_r(olaf)) :
    {Bool.or(eca, _) == True{} : Bool}
  B.Bool.or_true_r(eca)

# Group B proofs: Destruction safety across all 16 reading combinations
# ---------------------------------------------------------------------

def Laws.all_readings_eca_hold_never_destroys(r, pd, closed, ret_y, el_y, olaf, legal, art20, app, yao, clr):
  hold_never_destroys_helper(r, pd, closed, ret_y, el_y, M.Holds{True{}, olaf, legal, art20}, {==}, app, yao, clr)

def Laws.all_readings_olaf_hold_never_destroys(r, pd, closed, ret_y, el_y, eca, legal, art20, app, yao, clr):
  hold_never_destroys_helper(r, pd, closed, ret_y, el_y, M.Holds{eca, True{}, legal, art20}, hold_bits_olaf_true(eca, legal, pd, art20), app, yao, clr)

def Laws.all_readings_legal_claim_hold_never_destroys(r, pd, closed, ret_y, el_y, eca, olaf, art20, app, yao, clr):
  hold_never_destroys_helper(r, pd, closed, ret_y, el_y, M.Holds{eca, olaf, True{}, art20}, hold_bits_legal_true(eca, olaf, pd, art20), app, yao, clr)

def Laws.all_readings_art20_on_pd_never_destroys(r, closed, ret_y, el_y, eca, olaf, legal, app, yao, clr):
  hold_never_destroys_helper(r, True{}, closed, ret_y, el_y, M.Holds{eca, olaf, legal, True{}}, hold_bits_art20_pd_true(eca, olaf, legal), app, yao, clr)

law open_case_helper:
  for +u30: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +within_ret: Bool
  for +open_held: Bool
  for +dest_held: Bool
  for +clr: M.Clearance
  {Laws.is_destruction(M.pick_selected_archive(u30, False{}, open_blk, arch_wait, within_ret, open_held, dest_held, clr)) == False{} : Bool}

def open_case_helper(u30, open_blk, arch_wait, within_ret, open_held, dest_held, clr):
  match u30 open_blk dest_held:
    case False{} False{} _:
      open_cand_never_destroys(open_held, clr)
    case _ True{} True{}:
      {==}
    case _ True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}

law hold_or_open_never_destroys_when_open:
  for +dest_held: Bool
  for +v: M.Verdict
  {Laws.is_destruction(M.hold_or_open_or_closed(dest_held, False{}, v)) == False{} : Bool}

def hold_or_open_never_destroys_when_open(dest_held, v):
  match dest_held:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.all_readings_open_case_never_destroys(r, pd, ret_y, el_y, h, app, yao, clr):
  match r app:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Unappraised{}:
      hold_or_open_never_destroys_when_open(M.destruction_hold(pd, h), M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{}))
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.NotSelected{}:
      hold_or_open_never_destroys_when_open(M.destruction_hold(pd, h), M.pick_within_or(Nat.is_lt(el_y, ret_y), M.expired_non_archive(pd, req_erase)))
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.SelectedArchive{}:
      open_case_helper(Nat.is_lt(yao, 30n), open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), M.destruction_hold(pd, h), clr)

law selected_never_destroys_gen:
  for +u30: Bool
  for +closed: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +within_ret: Bool
  for +open_held: Bool
  for +dest_held: Bool
  for +clr: M.Clearance
  {Laws.is_destruction(M.pick_selected_archive(u30, closed, open_blk, arch_wait, within_ret, open_held, dest_held, clr)) == False{} : Bool}

def selected_never_destroys_gen(u30, closed, open_blk, arch_wait, within_ret, open_held, dest_held, clr):
  match u30 closed open_blk arch_wait within_ret dest_held:
    case False{} True{} _ _ _ _:
      open_cand_never_destroys(open_held, clr)
    case False{} False{} False{} _ _ _:
      open_cand_never_destroys(open_held, clr)
    case _ False{} True{} _ _ True{}:
      {==}
    case _ False{} True{} _ _ False{}:
      {==}
    case True{} False{} False{} _ _ True{}:
      {==}
    case True{} False{} False{} _ _ False{}:
      {==}
    case True{} True{} _ _ _ True{}:
      {==}
    case True{} True{} _ True{} True{} False{}:
      {==}
    case True{} True{} _ True{} False{} False{}:
      {==}
    case True{} True{} _ False{} _ False{}:
      {==}

law within_ret_hold_or_open_never_destroys:
  for +dest_held: Bool
  for +closed: Bool
  for +v: M.Verdict
  {Laws.is_destruction(M.hold_or_open_or_closed(dest_held, closed, M.pick_within_or(True{}, v))) == False{} : Bool}

def within_ret_hold_or_open_never_destroys(dest_held, closed, v):
  match dest_held closed:
    case True{} _:
      {==}
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}

def Laws.all_readings_within_retention_never_destroys(r, pd, closed, ret_y, el_y, lt, h, app, yao, clr):
  match r app:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Unappraised{}:
      %Equal.sym(Bool, Nat.is_lt(el_y, ret_y), True{}, lt) :
        {Laws.is_destruction(M.hold_or_open_or_closed(M.destruction_hold(pd, h), closed, M.pick_within_or(_, M.AppraisalRequired{}))) == False{} : Bool}
      within_ret_hold_or_open_never_destroys(M.destruction_hold(pd, h), closed, M.AppraisalRequired{})
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.NotSelected{}:
      %Equal.sym(Bool, Nat.is_lt(el_y, ret_y), True{}, lt) :
        {Laws.is_destruction(M.hold_or_open_or_closed(M.destruction_hold(pd, h), closed, M.pick_within_or(_, M.expired_non_archive(pd, req_erase)))) == False{} : Bool}
      within_ret_hold_or_open_never_destroys(M.destruction_hold(pd, h), closed, M.expired_non_archive(pd, req_erase))
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.SelectedArchive{}:
      selected_never_destroys_gen(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), M.destruction_hold(pd, h), clr)

law unappraised_never_destroys_helper:
  for +dest_held: Bool
  for +closed: Bool
  for +within_ret: Bool
  {Laws.is_destruction(M.hold_or_open_or_closed(dest_held, closed, M.pick_within_or(within_ret, M.AppraisalRequired{}))) == False{} : Bool}

def unappraised_never_destroys_helper(dest_held, closed, within_ret):
  match dest_held closed within_ret:
    case True{} _ _:
      {==}
    case False{} False{} _:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}

def Laws.all_readings_unappraised_never_destroys(r, pd, closed, ret_y, el_y, h, yao, clr):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      unappraised_never_destroys_helper(M.destruction_hold(pd, h), closed, Nat.is_lt(el_y, ret_y))

def Laws.all_readings_selected_archive_never_destroys(r, pd, closed, ret_y, el_y, h, yao, clr):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      selected_never_destroys_gen(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), M.destruction_hold(pd, h), clr)

# Group C proofs: Archival opening safety across all 16 reading combinations
# --------------------------------------------------------------------------

law hold_or_open_unappraised_never_opens:
  for +dest_held: Bool
  for +closed: Bool
  for +within_ret: Bool
  {Laws.is_public_opening(M.hold_or_open_or_closed(dest_held, closed, M.pick_within_or(within_ret, M.AppraisalRequired{}))) == False{} : Bool}

def hold_or_open_unappraised_never_opens(dest_held, closed, within_ret):
  match dest_held closed within_ret:
    case True{} _ _:
      {==}
    case False{} False{} _:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}

def Laws.all_readings_unappraised_never_opens_haeu(r, pd, closed, ret_y, el_y, h, yao, clr):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      hold_or_open_unappraised_never_opens(M.destruction_hold(pd, h), closed, Nat.is_lt(el_y, ret_y))

law hold_or_open_not_selected_never_opens:
  for +dest_held: Bool
  for +closed: Bool
  for +within_ret: Bool
  for +pd: Bool
  for +req_erase: Bool
  {Laws.is_public_opening(M.hold_or_open_or_closed(dest_held, closed, M.pick_within_or(within_ret, M.expired_non_archive(pd, req_erase)))) == False{} : Bool}

def hold_or_open_not_selected_never_opens(dest_held, closed, within_ret, pd, req_erase):
  match dest_held closed within_ret pd req_erase:
    case True{} _ _ _ _:
      {==}
    case False{} False{} _ _ _:
      {==}
    case False{} True{} True{} _ _:
      {==}
    case False{} True{} False{} False{} _:
      {==}
    case False{} True{} False{} True{} True{}:
      {==}
    case False{} True{} False{} True{} False{}:
      {==}

def Laws.all_readings_not_selected_never_opens_haeu(r, pd, closed, ret_y, el_y, h, yao, clr):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      hold_or_open_not_selected_never_opens(M.destruction_hold(pd, h), closed, Nat.is_lt(el_y, ret_y), pd, req_erase)

law under30_selected_never_opens:
  for +closed: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +within_ret: Bool
  for +open_held: Bool
  for +dest_held: Bool
  for +clr: M.Clearance
  {Laws.is_public_opening(M.pick_selected_archive(True{}, closed, open_blk, arch_wait, within_ret, open_held, dest_held, clr)) == False{} : Bool}

def under30_selected_never_opens(closed, open_blk, arch_wait, within_ret, open_held, dest_held, clr):
  match closed open_blk arch_wait within_ret dest_held:
    case False{} True{} _ _ True{}:
      {==}
    case False{} True{} _ _ False{}:
      {==}
    case False{} False{} _ _ True{}:
      {==}
    case False{} False{} _ _ False{}:
      {==}
    case True{} _ _ _ True{}:
      {==}
    case True{} _ True{} True{} False{}:
      {==}
    case True{} _ True{} False{} False{}:
      {==}
    case True{} _ False{} _ False{}:
      {==}

def Laws.all_readings_archive_under_30_never_opens_haeu(r, pd, closed, ret_y, el_y, h, yao, u30, clr):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      %Equal.sym(Bool, Nat.is_lt(yao, 30n), True{}, u30) :
        {Laws.is_public_opening(M.pick_selected_archive(_, closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), M.destruction_hold(pd, h), clr)) == False{} : Bool}
      under30_selected_never_opens(closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), M.destruction_hold(pd, h), clr)

law selected_with_clr_never_opens:
  for +u30: Bool
  for +closed: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +within_ret: Bool
  for +open_held: Bool
  for +dest_held: Bool
  for +clr: M.Clearance
  for +hclr: {Laws.is_public_opening(M.clearance_verdict(clr)) == False{} : Bool}
  {Laws.is_public_opening(M.pick_selected_archive(u30, closed, open_blk, arch_wait, within_ret, open_held, dest_held, clr)) == False{} : Bool}

def selected_with_clr_never_opens(u30, closed, open_blk, arch_wait, within_ret, open_held, dest_held, clr, hclr):
  match u30 closed open_blk arch_wait within_ret open_held dest_held:
    case False{} True{} _ _ _ True{} _:
      {==}
    case False{} True{} _ _ _ False{} _:
      hclr
    case False{} False{} False{} _ _ True{} _:
      {==}
    case False{} False{} False{} _ _ False{} _:
      hclr
    case _ False{} True{} _ _ _ True{}:
      {==}
    case _ False{} True{} _ _ _ False{}:
      {==}
    case True{} False{} False{} _ _ _ True{}:
      {==}
    case True{} False{} False{} _ _ _ False{}:
      {==}
    case True{} True{} _ _ _ _ True{}:
      {==}
    case True{} True{} _ True{} True{} _ False{}:
      {==}
    case True{} True{} _ True{} False{} _ False{}:
      {==}
    case True{} True{} _ False{} _ _ False{}:
      {==}

def Laws.all_readings_archive_review_pending_never_opens_haeu(r, pd, closed, ret_y, el_y, h, yao):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      selected_with_clr_never_opens(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), M.destruction_hold(pd, h), M.ReviewPending{}, {==})

def Laws.all_readings_archive_exception_never_opens_haeu(r, pd, closed, ret_y, el_y, h, yao):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      selected_with_clr_never_opens(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), M.destruction_hold(pd, h), M.BlockedException{}, {==})

def Laws.all_readings_archive_partial_never_opens_haeu(r, pd, closed, ret_y, el_y, h, yao):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      selected_with_clr_never_opens(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h), M.destruction_hold(pd, h), M.PartialRedactionRequired{}, {==})

law open_held_selected_never_opens:
  for +u30: Bool
  for +closed: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +within_ret: Bool
  for +dest_held: Bool
  for +clr: M.Clearance
  {Laws.is_public_opening(M.pick_selected_archive(u30, closed, open_blk, arch_wait, within_ret, True{}, dest_held, clr)) == False{} : Bool}

def open_held_selected_never_opens(u30, closed, open_blk, arch_wait, within_ret, dest_held, clr):
  match u30 closed open_blk arch_wait within_ret dest_held:
    case False{} True{} _ _ _ _:
      {==}
    case False{} False{} False{} _ _ _:
      {==}
    case _ False{} True{} _ _ True{}:
      {==}
    case _ False{} True{} _ _ False{}:
      {==}
    case True{} False{} False{} _ _ True{}:
      {==}
    case True{} False{} False{} _ _ False{}:
      {==}
    case True{} True{} _ _ _ True{}:
      {==}
    case True{} True{} _ True{} True{} False{}:
      {==}
    case True{} True{} _ True{} False{} False{}:
      {==}
    case True{} True{} _ False{} _ False{}:
      {==}

law opening_hold_art20_pd_true:
  for +holds_blk: Bool
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  {M.opening_hold(holds_blk, True{}, M.Holds{eca, olaf, legal, True{}}) == True{} : Bool}

def opening_hold_art20_pd_true(holds_blk, eca, olaf, legal):
  match holds_blk:
    case True{}:
      hold_bits_art20_pd_true(eca, olaf, legal)
    case False{}:
      {==}

def Laws.all_readings_art20_on_pd_never_opens_haeu(r, closed, ret_y, el_y, eca, olaf, legal, app, yao, clr):
  match r app:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Unappraised{}:
      hold_or_open_unappraised_never_opens(M.destruction_hold(True{}, M.Holds{eca, olaf, legal, True{}}), closed, Nat.is_lt(el_y, ret_y))
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.NotSelected{}:
      hold_or_open_not_selected_never_opens(M.destruction_hold(True{}, M.Holds{eca, olaf, legal, True{}}), closed, Nat.is_lt(el_y, ret_y), True{}, req_erase)
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.SelectedArchive{}:
      %Equal.sym(Bool, M.opening_hold(holds_blk, True{}, M.Holds{eca, olaf, legal, True{}}), True{}, opening_hold_art20_pd_true(holds_blk, eca, olaf, legal)) :
        {Laws.is_public_opening(M.pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), _, M.destruction_hold(True{}, M.Holds{eca, olaf, legal, True{}}), clr)) == False{} : Bool}
      open_held_selected_never_opens(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.destruction_hold(True{}, M.Holds{eca, olaf, legal, True{}}), clr)

# Group D proofs: Monotonicity & Art. 20 personal-data scope
# ----------------------------------------------------------

law bool_le_and_right:
  for +p: Bool
  for +a: Bool
  for +b: Bool
  for +hab: {Laws.bool_le(a, b) == True{} : Bool}
  {Laws.bool_le(Bool.and(p, a), Bool.and(p, b)) == True{} : Bool}

def bool_le_and_right(p, a, b, hab):
  match p a b:
    case False{} _ _:
      {==}
    case True{} False{} _:
      {==}
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      Empty.absurd({Laws.bool_le(True{}, False{}) == True{} : Bool}, B.Bool.false_is_not_true(hab))

law bool_le_or:
  for +a1: Bool
  for +a2: Bool
  for +b1: Bool
  for +b2: Bool
  for +ha: {Laws.bool_le(a1, a2) == True{} : Bool}
  for +hb: {Laws.bool_le(b1, b2) == True{} : Bool}
  {Laws.bool_le(Bool.or(a1, b1), Bool.or(a2, b2)) == True{} : Bool}

def bool_le_or(a1, a2, b1, b2, ha, hb):
  match a1 a2 b1 b2:
    case False{} _ False{} _:
      {==}
    case False{} _ True{} True{}:
      %Equal.sym(Bool, Bool.or(a2, True{}), True{}, B.Bool.or_true_r(a2)) :
        {Laws.bool_le(True{}, _) == True{} : Bool}
      {==}
    case False{} _ True{} False{}:
      Empty.absurd({Laws.bool_le(True{}, Bool.or(a2, False{})) == True{} : Bool}, B.Bool.false_is_not_true(hb))
    case True{} True{} _ _:
      {==}
    case True{} False{} _ _:
      Empty.absurd({Laws.bool_le(True{}, Bool.or(False{}, b2)) == True{} : Bool}, B.Bool.false_is_not_true(ha))

law holds_le_dest_le:
  for +pd: Bool
  for +h1: M.Holds
  for +h2: M.Holds
  for +hle: {Laws.holds_le(h1, h2) == True{} : Bool}
  {Laws.bool_le(M.destruction_hold(pd, h1), M.destruction_hold(pd, h2)) == True{} : Bool}

def holds_le_dest_le(pd, h1, h2, hle):
  match h1 h2:
    case M.Holds{e1, o1, l1, a1} M.Holds{e2, o2, l2, a2}:
      +he = B.Bool.and_l(Laws.bool_le(e1, e2), Bool.and(Laws.bool_le(o1, o2), Bool.and(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2))), hle)
      +hr1 = B.Bool.and_r(Laws.bool_le(e1, e2), Bool.and(Laws.bool_le(o1, o2), Bool.and(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2))), hle)
      +ho = B.Bool.and_l(Laws.bool_le(o1, o2), Bool.and(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2)), hr1)
      +hr2 = B.Bool.and_r(Laws.bool_le(o1, o2), Bool.and(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2)), hr1)
      +hl = B.Bool.and_l(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2), hr2)
      +ha = B.Bool.and_r(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2), hr2)
      bool_le_or(e1, e2, Bool.or(o1, Bool.or(l1, Bool.and(pd, a1))), Bool.or(o2, Bool.or(l2, Bool.and(pd, a2))), he,
        bool_le_or(o1, o2, Bool.or(l1, Bool.and(pd, a1)), Bool.or(l2, Bool.and(pd, a2)), ho,
          bool_le_or(l1, l2, Bool.and(pd, a1), Bool.and(pd, a2), hl,
            bool_le_and_right(pd, a1, a2, ha))))

law holds_le_open_le:
  for +holds_blk: Bool
  for +pd: Bool
  for +h1: M.Holds
  for +h2: M.Holds
  for +hle: {Laws.holds_le(h1, h2) == True{} : Bool}
  {Laws.bool_le(M.opening_hold(holds_blk, pd, h1), M.opening_hold(holds_blk, pd, h2)) == True{} : Bool}

def holds_le_open_le(holds_blk, pd, h1, h2, hle):
  match holds_blk:
    case True{}:
      holds_le_dest_le(pd, h1, h2, hle)
    case False{}:
      match h1 h2:
        case M.Holds{e1, o1, l1, a1} M.Holds{e2, o2, l2, a2}:
          +hr1 = B.Bool.and_r(Laws.bool_le(e1, e2), Bool.and(Laws.bool_le(o1, o2), Bool.and(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2))), hle)
          +hr2 = B.Bool.and_r(Laws.bool_le(o1, o2), Bool.and(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2)), hr1)
          +ha = B.Bool.and_r(Laws.bool_le(l1, l2), Laws.bool_le(a1, a2), hr2)
          bool_le_and_right(pd, a1, a2, ha)

law not_selected_hold_mono_dest:
  for +d1: Bool
  for +d2: Bool
  for +hd: {Laws.bool_le(d1, d2) == True{} : Bool}
  for +closed: Bool
  for +within_ret: Bool
  for +pd: Bool
  for +req_erase: Bool
  {Laws.bool_le(Laws.is_destruction(M.hold_or_open_or_closed(d2, closed, M.pick_within_or(within_ret, M.expired_non_archive(pd, req_erase)))), Laws.is_destruction(M.hold_or_open_or_closed(d1, closed, M.pick_within_or(within_ret, M.expired_non_archive(pd, req_erase))))) == True{} : Bool}

def not_selected_hold_mono_dest(d1, d2, hd, closed, within_ret, pd, req_erase):
  match d1 d2 closed within_ret pd req_erase:
    case False{} False{} False{} _ _ _:
      {==}
    case False{} False{} True{} True{} _ _:
      {==}
    case False{} False{} True{} False{} False{} _:
      {==}
    case False{} False{} True{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{} True{} False{}:
      {==}
    case False{} True{} _ _ _ _:
      {==}
    case True{} True{} _ _ _ _:
      {==}
    case True{} False{} _ _ _ _:
      Empty.absurd({Laws.bool_le(Laws.is_destruction(M.hold_or_open_or_closed(False{}, closed, M.pick_within_or(within_ret, M.expired_non_archive(pd, req_erase)))), False{}) == True{} : Bool}, B.Bool.false_is_not_true(hd))

def Laws.all_readings_hold_monotonicity_destruction(r, pd, closed, ret_y, el_y, h1, h2, hle, app, yao, clr):
  match r app:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Unappraised{}:
      +n2 = unappraised_never_destroys_helper(M.destruction_hold(pd, h2), closed, Nat.is_lt(el_y, ret_y))
      %Equal.sym(Bool, Laws.is_destruction(M.hold_or_open_or_closed(M.destruction_hold(pd, h2), closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{}))), False{}, n2) :
        {Laws.bool_le(_, Laws.is_destruction(M.hold_or_open_or_closed(M.destruction_hold(pd, h1), closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{})))) == True{} : Bool}
      {==}
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.SelectedArchive{}:
      +n2 = selected_never_destroys_gen(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h2), M.destruction_hold(pd, h2), clr)
      %Equal.sym(Bool, Laws.is_destruction(M.pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h2), M.destruction_hold(pd, h2), clr)), False{}, n2) :
        {Laws.bool_le(_, Laws.is_destruction(M.pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h1), M.destruction_hold(pd, h1), clr))) == True{} : Bool}
      {==}
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.NotSelected{}:
      not_selected_hold_mono_dest(M.destruction_hold(pd, h1), M.destruction_hold(pd, h2), holds_le_dest_le(pd, h1, h2, hle), closed, Nat.is_lt(el_y, ret_y), pd, req_erase)

law selected_hold_mono_open:
  for +u30: Bool
  for +closed: Bool
  for +open_blk: Bool
  for +arch_wait: Bool
  for +within_ret: Bool
  for +o1: Bool
  for +o2: Bool
  for +ho: {Laws.bool_le(o1, o2) == True{} : Bool}
  for +d1: Bool
  for +d2: Bool
  for +clr: M.Clearance
  {Laws.bool_le(Laws.is_public_opening(M.pick_selected_archive(u30, closed, open_blk, arch_wait, within_ret, o2, d2, clr)), Laws.is_public_opening(M.pick_selected_archive(u30, closed, open_blk, arch_wait, within_ret, o1, d1, clr))) == True{} : Bool}

def selected_hold_mono_open(u30, closed, open_blk, arch_wait, within_ret, o1, o2, ho, d1, d2, clr):
  match u30 closed open_blk o1 o2:
    case False{} True{} _ False{} False{}:
      match clr:
        case M.ReviewPending{}:
          {==}
        case M.BlockedException{}:
          {==}
        case M.PartialRedactionRequired{}:
          {==}
        case M.ClearedForOpening{}:
          {==}
    case False{} True{} _ _ True{}:
      {==}
    case False{} True{} _ True{} False{}:
      Empty.absurd({Laws.bool_le(Laws.is_public_opening(M.clearance_verdict(clr)), False{}) == True{} : Bool}, B.Bool.false_is_not_true(ho))
    case False{} False{} False{} False{} False{}:
      match clr:
        case M.ReviewPending{}:
          {==}
        case M.BlockedException{}:
          {==}
        case M.PartialRedactionRequired{}:
          {==}
        case M.ClearedForOpening{}:
          {==}
    case False{} False{} False{} _ True{}:
      {==}
    case False{} False{} False{} True{} False{}:
      Empty.absurd({Laws.bool_le(Laws.is_public_opening(M.clearance_verdict(clr)), False{}) == True{} : Bool}, B.Bool.false_is_not_true(ho))
    case _ False{} True{} _ _:
      +n2 = under30_selected_never_opens(False{}, True{}, arch_wait, within_ret, o2, d2, clr)
      %Equal.sym(Bool, Laws.is_public_opening(M.pick_selected_archive(u30, False{}, True{}, arch_wait, within_ret, o2, d2, clr)), False{}, n2) :
        {Laws.bool_le(_, Laws.is_public_opening(M.pick_selected_archive(u30, False{}, True{}, arch_wait, within_ret, o1, d1, clr))) == True{} : Bool}
      {==}
    case True{} False{} False{} _ _:
      +n2 = under30_selected_never_opens(False{}, False{}, arch_wait, within_ret, o2, d2, clr)
      %Equal.sym(Bool, Laws.is_public_opening(M.pick_selected_archive(True{}, False{}, False{}, arch_wait, within_ret, o2, d2, clr)), False{}, n2) :
        {Laws.bool_le(_, Laws.is_public_opening(M.pick_selected_archive(True{}, False{}, False{}, arch_wait, within_ret, o1, d1, clr))) == True{} : Bool}
      {==}
    case True{} True{} _ _ _:
      +n2 = under30_selected_never_opens(True{}, open_blk, arch_wait, within_ret, o2, d2, clr)
      %Equal.sym(Bool, Laws.is_public_opening(M.pick_selected_archive(True{}, True{}, open_blk, arch_wait, within_ret, o2, d2, clr)), False{}, n2) :
        {Laws.bool_le(_, Laws.is_public_opening(M.pick_selected_archive(True{}, True{}, open_blk, arch_wait, within_ret, o1, d1, clr))) == True{} : Bool}
      {==}

def Laws.all_readings_hold_monotonicity_opening(r, pd, closed, ret_y, el_y, h1, h2, hle, app, yao, clr):
  match r app:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Unappraised{}:
      +n2 = hold_or_open_unappraised_never_opens(M.destruction_hold(pd, h2), closed, Nat.is_lt(el_y, ret_y))
      %Equal.sym(Bool, Laws.is_public_opening(M.hold_or_open_or_closed(M.destruction_hold(pd, h2), closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{}))), False{}, n2) :
        {Laws.bool_le(_, Laws.is_public_opening(M.hold_or_open_or_closed(M.destruction_hold(pd, h1), closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{})))) == True{} : Bool}
      {==}
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.NotSelected{}:
      +n2 = hold_or_open_not_selected_never_opens(M.destruction_hold(pd, h2), closed, Nat.is_lt(el_y, ret_y), pd, req_erase)
      %Equal.sym(Bool, Laws.is_public_opening(M.hold_or_open_or_closed(M.destruction_hold(pd, h2), closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.expired_non_archive(pd, req_erase)))), False{}, n2) :
        {Laws.bool_le(_, Laws.is_public_opening(M.hold_or_open_or_closed(M.destruction_hold(pd, h1), closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.expired_non_archive(pd, req_erase))))) == True{} : Bool}
      {==}
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.SelectedArchive{}:
      selected_hold_mono_open(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, h1), M.opening_hold(holds_blk, pd, h2), holds_le_open_le(holds_blk, pd, h1, h2, hle), M.destruction_hold(pd, h1), M.destruction_hold(pd, h2), clr)

law art20_false_pd_dest_eq:
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  for +art20: Bool
  {M.destruction_hold(False{}, M.Holds{eca, olaf, legal, art20}) == M.destruction_hold(False{}, M.Holds{eca, olaf, legal, False{}}) : Bool}

def art20_false_pd_dest_eq(eca, olaf, legal, art20):
  %Equal.sym(Bool, Bool.or(legal, False{}), legal, B.Bool.or_false_r(legal)) :
    {Bool.or(eca, Bool.or(olaf, _)) == Bool.or(eca, Bool.or(olaf, Bool.or(legal, False{}))) : Bool}
  %Equal.sym(Bool, Bool.or(legal, False{}), legal, B.Bool.or_false_r(legal)) :
    {Bool.or(eca, Bool.or(olaf, legal)) == Bool.or(eca, Bool.or(olaf, _)) : Bool}
  {==}

law art20_false_pd_open_eq:
  for +holds_blk: Bool
  for +eca: Bool
  for +olaf: Bool
  for +legal: Bool
  for +art20: Bool
  {M.opening_hold(holds_blk, False{}, M.Holds{eca, olaf, legal, art20}) == M.opening_hold(holds_blk, False{}, M.Holds{eca, olaf, legal, False{}}) : Bool}

def art20_false_pd_open_eq(holds_blk, eca, olaf, legal, art20):
  match holds_blk:
    case True{}:
      art20_false_pd_dest_eq(eca, olaf, legal, art20)
    case False{}:
      {==}

def Laws.all_readings_art20_ignored_without_personal_data(r, closed, ret_y, el_y, eca, olaf, legal, art20, app, yao, clr):
  match r app:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.Unappraised{}:
      %Equal.sym(Bool, M.destruction_hold(False{}, M.Holds{eca, olaf, legal, art20}), M.destruction_hold(False{}, M.Holds{eca, olaf, legal, False{}}), art20_false_pd_dest_eq(eca, olaf, legal, art20)) :
        {M.hold_or_open_or_closed(_, closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{})) == M.hold_or_open_or_closed(M.destruction_hold(False{}, M.Holds{eca, olaf, legal, False{}}), closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{})) : M.Verdict}
      {==}
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.NotSelected{}:
      %Equal.sym(Bool, M.destruction_hold(False{}, M.Holds{eca, olaf, legal, art20}), M.destruction_hold(False{}, M.Holds{eca, olaf, legal, False{}}), art20_false_pd_dest_eq(eca, olaf, legal, art20)) :
        {M.hold_or_open_or_closed(_, closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.expired_non_archive(False{}, req_erase))) == M.hold_or_open_or_closed(M.destruction_hold(False{}, M.Holds{eca, olaf, legal, False{}}), closed, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.expired_non_archive(False{}, req_erase))) : M.Verdict}
      {==}
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait} M.SelectedArchive{}:
      %Equal.sym(Bool, M.opening_hold(holds_blk, False{}, M.Holds{eca, olaf, legal, art20}), M.opening_hold(holds_blk, False{}, M.Holds{eca, olaf, legal, False{}}), art20_false_pd_open_eq(holds_blk, eca, olaf, legal, art20)) :
        {M.pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), _, M.destruction_hold(False{}, M.Holds{eca, olaf, legal, art20}), clr) == M.pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, False{}, M.Holds{eca, olaf, legal, False{}}), M.destruction_hold(False{}, M.Holds{eca, olaf, legal, False{}}), clr) : M.Verdict}
      %Equal.sym(Bool, M.destruction_hold(False{}, M.Holds{eca, olaf, legal, art20}), M.destruction_hold(False{}, M.Holds{eca, olaf, legal, False{}}), art20_false_pd_dest_eq(eca, olaf, legal, art20)) :
        {M.pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, False{}, M.Holds{eca, olaf, legal, False{}}), _, clr) == M.pick_selected_archive(Nat.is_lt(yao, 30n), closed, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, False{}, M.Holds{eca, olaf, legal, False{}}), M.destruction_hold(False{}, M.Holds{eca, olaf, legal, False{}}), clr) : M.Verdict}
      {==}

# Group E proofs: Outcomes and exact year boundaries across all 16 readings
# -------------------------------------------------------------------------

law no_holds_dest_false:
  for +pd: Bool
  {M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}) == False{} : Bool}

def no_holds_dest_false(pd):
  B.Bool.and_false_r(pd)

law no_holds_opening_false:
  for +holds_blk: Bool
  for +pd: Bool
  {M.opening_hold(holds_blk, pd, M.Holds{False{}, False{}, False{}, False{}}) == False{} : Bool}

def no_holds_opening_false(holds_blk, pd):
  match holds_blk:
    case True{}:
      B.Bool.and_false_r(pd)
    case False{}:
      B.Bool.and_false_r(pd)

def Laws.all_readings_unappraised_expired_requires_appraisal(r, pd, ret_y, el_y, ge, yao, clr):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_dest_false(pd)) :
        {M.hold_or_open_or_closed(_, True{}, M.pick_within_or(Nat.is_lt(el_y, ret_y), M.AppraisalRequired{})) == M.AppraisalRequired{} : M.Verdict}
      %Equal.sym(Bool, Nat.is_lt(el_y, ret_y), False{}, N.Nat.le_gives_not_lt(ret_y, el_y, ge)) :
        {M.hold_or_open_or_closed(False{}, True{}, M.pick_within_or(_, M.AppraisalRequired{})) == M.AppraisalRequired{} : M.Verdict}
      {==}

def Laws.all_readings_expired_pd_erasure_when_proactive(holds_blk, open_blk, arch_wait, ret_y, el_y, ge, yao, clr):
  %Equal.sym(Bool, Nat.is_lt(el_y, ret_y), False{}, N.Nat.le_gives_not_lt(ret_y, el_y, ge)) :
    {M.hold_or_open_or_closed(False{}, True{}, M.pick_within_or(_, M.DeleteRequired1725{})) == M.DeleteRequired1725{} : M.Verdict}
  {==}

def Laws.all_readings_expired_pd_review_when_periodic(holds_blk, open_blk, arch_wait, ret_y, el_y, ge, yao, clr):
  %Equal.sym(Bool, Nat.is_lt(el_y, ret_y), False{}, N.Nat.le_gives_not_lt(ret_y, el_y, ge)) :
    {M.hold_or_open_or_closed(False{}, True{}, M.pick_within_or(_, M.ReviewPeriodic1725{})) == M.ReviewPeriodic1725{} : M.Verdict}
  {==}

def Laws.all_readings_expired_non_pd_disposes_standard(r, ret_y, el_y, ge, yao, clr):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      %Equal.sym(Bool, Nat.is_lt(el_y, ret_y), False{}, N.Nat.le_gives_not_lt(ret_y, el_y, ge)) :
        {M.hold_or_open_or_closed(False{}, True{}, M.pick_within_or(_, M.DisposeStandard{})) == M.DisposeStandard{} : M.Verdict}
      {==}

def Laws.all_readings_cleared_archive_at_30_opens_when_unheld(r, pd, ret_y, el_y, yao, ge30):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      %Equal.sym(Bool, M.opening_hold(holds_blk, pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_opening_false(holds_blk, pd)) :
        {M.pick_selected_archive(Nat.is_lt(yao, 30n), True{}, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), _, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), M.ClearedForOpening{}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_dest_false(pd)) :
        {M.pick_selected_archive(Nat.is_lt(yao, 30n), True{}, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), False{}, _, M.ClearedForOpening{}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
      %Equal.sym(Bool, Nat.is_lt(yao, 30n), False{}, N.Nat.le_gives_not_lt(30n, yao, ge30)) :
        {M.pick_selected_archive(_, True{}, open_blk, arch_wait, Nat.is_lt(el_y, ret_y), False{}, False{}, M.ClearedForOpening{}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
      {==}

def Laws.all_readings_retention_boundary_before(r, pd, n, yao, clr):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_dest_false(pd)) :
        {M.hold_or_open_or_closed(_, True{}, M.pick_within_or(Nat.is_lt(n, (1n + n : Nat)), M.expired_non_archive(pd, req_erase))) == M.RetainActive{} : M.Verdict}
      %Equal.sym(Bool, Nat.is_lt(n, (1n + n : Nat)), True{}, N.Nat.lt_succ(n)) :
        {M.hold_or_open_or_closed(False{}, True{}, M.pick_within_or(_, M.expired_non_archive(pd, req_erase))) == M.RetainActive{} : M.Verdict}
      {==}

def Laws.all_readings_retention_boundary_at_erasure(holds_blk, open_blk, arch_wait, n, yao, clr):
  %Equal.sym(Bool, Nat.is_lt(n, n), False{}, N.Nat.le_gives_not_lt(n, n, N.Nat.le_refl(n))) :
    {M.hold_or_open_or_closed(False{}, True{}, M.pick_within_or(_, M.DeleteRequired1725{})) == M.DeleteRequired1725{} : M.Verdict}
  {==}

def Laws.all_readings_archive_boundary_29(holds_blk, req_erase, open_blk, pd, ret_y, el_y, clr):
  %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_dest_false(pd)) :
    {M.hold_or_open_or_closed(_, True{}, M.ArchiveRetainInternal{}) == M.ArchiveRetainInternal{} : M.Verdict}
  {==}

def Laws.all_readings_archive_boundary_30(r, pd, ret_y, el_y):
  match r:
    case M.Readings{holds_blk, req_erase, open_blk, arch_wait}:
      %Equal.sym(Bool, M.opening_hold(holds_blk, pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_opening_false(holds_blk, pd)) :
        {M.opening_candidate_pick(_, M.ClearedForOpening{}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
      {==}

# Group F proofs: Exact switch effects & archive-30 frame guarantees
# ------------------------------------------------------------------

def Laws.switch_holds_block_opening_true_suspends(req_erase, open_blk, arch_wait, pd, ret_y, el_y, olaf, legal, art20, clr):
  {==}

def Laws.switch_holds_block_opening_false_opens_cleared_archive(req_erase, open_blk, arch_wait, pd, ret_y, el_y, eca, olaf, legal):
  %Equal.sym(Bool, Bool.and(pd, False{}), False{}, B.Bool.and_false_r(pd)) :
    {M.opening_candidate_pick(_, M.ClearedForOpening{}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
  {==}

law open_file_blocks_helper:
  for +u30: Bool
  for +arch_wait: Bool
  for +within_ret: Bool
  for +open_held: Bool
  for +clr: M.Clearance
  {M.pick_selected_archive(u30, False{}, True{}, arch_wait, within_ret, open_held, False{}, clr) == M.RetainActive{} : M.Verdict}

def open_file_blocks_helper(u30, arch_wait, within_ret, open_held, clr):
  match u30:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.switch_open_file_blocks_at_30(holds_blk, req_erase, arch_wait, pd, ret_y, el_y, yao, clr):
  %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_dest_false(pd)) :
    {M.pick_selected_archive(Nat.is_lt(yao, 30n), False{}, True{}, arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, M.Holds{False{}, False{}, False{}, False{}}), _, clr) == M.RetainActive{} : M.Verdict}
  open_file_blocks_helper(Nat.is_lt(yao, 30n), arch_wait, Nat.is_lt(el_y, ret_y), M.opening_hold(holds_blk, pd, M.Holds{False{}, False{}, False{}, False{}}), clr)

def Laws.switch_open_file_allows_archive_at_30(holds_blk, req_erase, arch_wait, pd, ret_y, el_y, yao, ge30):
  %Equal.sym(Bool, M.opening_hold(holds_blk, pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_opening_false(holds_blk, pd)) :
    {M.pick_selected_archive(Nat.is_lt(yao, 30n), False{}, False{}, arch_wait, Nat.is_lt(el_y, ret_y), _, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), M.ClearedForOpening{}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
  %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_dest_false(pd)) :
    {M.pick_selected_archive(Nat.is_lt(yao, 30n), False{}, False{}, arch_wait, Nat.is_lt(el_y, ret_y), False{}, _, M.ClearedForOpening{}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
  %Equal.sym(Bool, Nat.is_lt(yao, 30n), False{}, N.Nat.le_gives_not_lt(30n, yao, ge30)) :
    {M.pick_selected_archive(_, False{}, False{}, arch_wait, Nat.is_lt(el_y, ret_y), False{}, False{}, M.ClearedForOpening{}) == M.ArchiveOpenDepositHaeu{} : M.Verdict}
  {==}

def Laws.switch_archive_wait_for_retention_under_30(holds_blk, req_erase, open_blk, pd, ret_y, el_y, lt_ret, yao, u30, clr):
  %Equal.sym(Bool, M.opening_hold(holds_blk, pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_opening_false(holds_blk, pd)) :
    {M.pick_selected_archive(Nat.is_lt(yao, 30n), True{}, open_blk, True{}, Nat.is_lt(el_y, ret_y), _, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), clr) == M.RetainActive{} : M.Verdict}
  %Equal.sym(Bool, M.destruction_hold(pd, M.Holds{False{}, False{}, False{}, False{}}), False{}, no_holds_dest_false(pd)) :
    {M.pick_selected_archive(Nat.is_lt(yao, 30n), True{}, open_blk, True{}, Nat.is_lt(el_y, ret_y), False{}, _, clr) == M.RetainActive{} : M.Verdict}
  %Equal.sym(Bool, Nat.is_lt(yao, 30n), True{}, u30) :
    {M.pick_selected_archive(_, True{}, open_blk, True{}, Nat.is_lt(el_y, ret_y), False{}, False{}, clr) == M.RetainActive{} : M.Verdict}
  %Equal.sym(Bool, Nat.is_lt(el_y, ret_y), True{}, lt_ret) :
    {M.pick_selected_archive(True{}, True{}, open_blk, True{}, _, False{}, False{}, clr) == M.RetainActive{} : M.Verdict}
  {==}

def Laws.switch_archive_wait_never_delays_at_30(r, pd, ret_y, el_y, lt_ret, yao, ge30):
  Laws.all_readings_cleared_archive_at_30_opens_when_unheld(r, pd, ret_y, el_y, yao, ge30)
