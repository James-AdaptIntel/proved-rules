# Boolean lemmas the proofs need, shared by every rule. Nothing here is about any one rule.
# A lemma is added here only when two rules need it.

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

law Bool.and_l:
  for a: Bool
  for b: Bool
  for h: {Bool.and(a, b) == True{} : Bool}
  {a == True{} : Bool}

def Bool.and_l(a, b, h):
  match a:
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, Bool.false_is_not_true(h))
    case True{}:
      {==}

law Bool.and_r:
  for a: Bool
  for b: Bool
  for h: {Bool.and(a, b) == True{} : Bool}
  {b == True{} : Bool}

def Bool.and_r(a, b, h):
  match a:
    case False{}:
      Empty.absurd({b == True{} : Bool}, Bool.false_is_not_true(h))
    case True{}:
      h

law Bool.and_true:
  for a: Bool
  for b: Bool
  for ha: {a == True{} : Bool}
  for hb: {b == True{} : Bool}
  {Bool.and(a, b) == True{} : Bool}

def Bool.and_true(a, b, ha, hb):
  match a:
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, Bool.false_is_not_true(ha))
    case True{}:
      hb

law Bool.not_true:
  for a: Bool
  for h: {Bool.not(a) == True{} : Bool}
  {a == False{} : Bool}

def Bool.not_true(a, h):
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, Bool.false_is_not_true(h))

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

law Bool.not_or_r:
  for a: Bool
  for b: Bool
  for h: {b == True{} : Bool}
  {Bool.not(Bool.or(a, b)) == False{} : Bool}

def Bool.not_or_r(a, b, h):
  match a:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, b, True{}, h) : {Bool.not(_) == False{} : Bool}
      {==}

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

law Bool.not_not:
  for +x: Bool
  for h: {Bool.not(x) == False{} : Bool}
  {x == True{} : Bool}

def Bool.not_not(x, h):
  match x:
    case True{}:
      {==}
    case False{}:
      Equal.sym(Bool, True{}, False{}, h)

law Bool.and_false_r:
  for a: Bool
  {Bool.and(a, False{}) == False{} : Bool}

def Bool.and_false_r(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law Bool.and_true_r:
  for a: Bool
  {Bool.and(a, True{}) == a : Bool}

def Bool.and_true_r(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

law Bool.not_and_self:
  for a: Bool
  {Bool.and(Bool.not(a), a) == False{} : Bool}

def Bool.not_and_self(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# A third thing that is true whenever the middle one is adds nothing to an "or".
law Bool.or_absorbs:
  for +a: Bool
  for +n: Bool
  for +r: Bool
  for imp: {n == True{} : Bool} -> {Bool.or(a, r) == True{} : Bool}
  {Bool.or(a, Bool.or(n, r)) == Bool.or(a, r) : Bool}

def Bool.or_absorbs(a, n, r, imp):
  match n:
    case False{}:
      {==}
    case True{}:
      Equal.trans(Bool, Bool.or(a, True{}), True{}, Bool.or(a, r), Bool.or_true_r(a),
        Equal.sym(Bool, Bool.or(a, r), True{}, imp({==})))

law Bool.or_l:
  for a: Bool
  for b: Bool
  for h: {a == True{} : Bool}
  {Bool.or(a, b) == True{} : Bool}

def Bool.or_l(a, b, h):
  %Equal.sym(Bool, a, True{}, h) : {Bool.or(_, b) == True{} : Bool}
  {==}

law Bool.or_false_l:
  for a: Bool
  for b: Bool
  for e: {a == False{} : Bool}
  for h: {Bool.or(a, b) == True{} : Bool}
  {b == True{} : Bool}

def Bool.or_false_l(a, b, e, h):
  match a:
    case False{}:
      h
    case True{}:
      Empty.absurd({b == True{} : Bool}, Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, e)))

law Bool.or_gives_false_l:
  for a: Bool
  for b: Bool
  for h: {Bool.or(a, b) == False{} : Bool}
  {a == False{} : Bool}

def Bool.or_gives_false_l(a, b, h):
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h)))

law Bool.or_gives_false_r:
  for a: Bool
  for b: Bool
  for h: {Bool.or(a, b) == False{} : Bool}
  {b == False{} : Bool}

def Bool.or_gives_false_r(a, b, h):
  match a:
    case False{}:
      h
    case True{}:
      Empty.absurd({b == False{} : Bool}, Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h)))
