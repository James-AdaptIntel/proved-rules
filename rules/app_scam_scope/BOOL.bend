# Boolean lemmas the proofs need, as in app_scam_reimbursement's NAT.bend. Nothing here is
# about payments.

import Base

# A Bool equation False == True is a contradiction.
def Bool.disc(b: Bool) -> Type:
  match b:
    case False{}:
      Unit
    case True{}:
      Empty

def Bool.false_is_not_true(e: {False{} == True{} : Bool}) -> Empty:
  %e : Bool.disc(_)
  Unit{}

law Bool.or_r:
  for a: Bool
  for b: Bool
  for h: {b == True{} : Bool}
  {Bool.or(a, b) == True{} : Bool}

def Bool.or_r(a, b, h):
  match a:
    case True{}:
      {==}
    case False{}:
      h

law Bool.or_false_r:
  for a: Bool
  {Bool.or(a, False{}) == a : Bool}

def Bool.or_false_r(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law Bool.or_true_r:
  for a: Bool
  {Bool.or(a, True{}) == True{} : Bool}

def Bool.or_true_r(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law Bool.and_false_r:
  for a: Bool
  {Bool.and(a, False{}) == False{} : Bool}

def Bool.and_false_r(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law Bool.or_swap:
  for a: Bool
  for b: Bool
  for c: Bool
  {Bool.or(a, Bool.or(b, c)) == Bool.or(b, Bool.or(a, c)) : Bool}

def Bool.or_swap(a, b, c):
  match a:
    case True{}:
      match b:
        case True{}:
          {==}
        case False{}:
          {==}
    case False{}:
      {==}

# Whatever is in scope or reimbursable, a payment that is reimbursable is in scope: i is
# whether it is in scope, and Bool.and(a, Bool.and(i, g)) whether it is reimbursable.
law Bool.or_absorbs:
  for i: Bool
  for s: Bool
  for a: Bool
  for g: Bool
  for t: Bool
  for ih: {Bool.or(s, t) == s : Bool}
  {Bool.or(Bool.or(i, s), Bool.or(Bool.and(a, Bool.and(i, g)), t)) == Bool.or(i, s) : Bool}

def Bool.or_absorbs(i, s, a, g, t, ih):
  match i:
    case True{}:
      {==}
    case False{}:
      match a:
        case True{}:
          ih
        case False{}:
          ih
