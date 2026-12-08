# Arithmetic and Boolean lemmas the proofs need. Nothing here is about benefits.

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

# Addition
# --------

law Nat.add_zero_r:
  for +a: Nat
  {Nat.add(a, 0n) == a : Nat}

def Nat.add_zero_r(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(p, 0n), p, Nat.add_zero_r(p))

law Nat.add_succ_r:
  for +a: Nat
  for +b: Nat
  {Nat.add(a, 1n+b) == 1n+Nat.add(a, b) : Nat}

def Nat.add_succ_r(a, b):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(p, 1n+b), 1n+Nat.add(p, b), Nat.add_succ_r(p, b))

law Nat.add_assoc:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.add(Nat.add(a, b), c) == Nat.add(a, Nat.add(b, c)) : Nat}

def Nat.add_assoc(a, b, c):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(Nat.add(p, b), c), Nat.add(p, Nat.add(b, c)), Nat.add_assoc(p, b, c))

# a + (b + c) == b + (a + c)
law Nat.add_swap:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}

def Nat.add_swap(a, b, c):
  match a:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, Nat.add(b, 1n+Nat.add(p, c)), 1n+Nat.add(b, Nat.add(p, c)), Nat.add_succ_r(b, Nat.add(p, c))) :
        {1n+Nat.add(p, Nat.add(b, c)) == _ : Nat}
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(p, Nat.add(b, c)), Nat.add(b, Nat.add(p, c)), Nat.add_swap(p, b, c))

# Order
# -----

law Nat.le_refl:
  for +a: Nat
  {Nat.is_le(a, a) == True{} : Bool}

def Nat.le_refl(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.le_refl(p)

law Nat.zero_le:
  for a: Nat
  {Nat.is_le(0n, a) == True{} : Bool}

def Nat.zero_le(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

# "a < b" is "not b <= a".
law Nat.lt_is_not_le:
  for +a: Nat
  for +b: Nat
  {Nat.is_lt(a, b) == Bool.not(Nat.is_le(b, a)) : Bool}

def Nat.lt_is_not_le(a, b):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      {==}
    case 1n+ap 1n+bp:
      Nat.lt_is_not_le(ap, bp)

# "a < b" is "a + 1 <= b".
law Nat.lt_is_succ_le:
  for +a: Nat
  for +b: Nat
  {Nat.is_le(1n+a, b) == Nat.is_lt(a, b) : Bool}

def Nat.lt_is_succ_le(a, b):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      match bp:
        case 0n:
          {==}
        case 1n+q:
          {==}
    case 1n+ap 0n:
      {==}
    case 1n+ap 1n+bp:
      Nat.lt_is_succ_le(ap, bp)

law Nat.le_gives_not_lt:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_lt(b, a) == False{} : Bool}

def Nat.le_gives_not_lt(a, b, h):
  %Equal.sym(Bool, Nat.is_lt(b, a), Bool.not(Nat.is_le(a, b)), Nat.lt_is_not_le(b, a)) :
    {_ == False{} : Bool}
  %Equal.sym(Bool, Nat.is_le(a, b), True{}, h) : {Bool.not(_) == False{} : Bool}
  {==}

law Nat.lt_gives_not_le:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_lt(a, b) == True{} : Bool}
  {Nat.is_le(b, a) == False{} : Bool}

def Nat.lt_gives_not_le(a, b, h):
  match a b:
    case 0n 0n:
      Empty.absurd({Nat.is_le(0n, 0n) == False{} : Bool}, Bool.false_is_not_true(h))
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(0n, 1n+ap) == False{} : Bool}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      Nat.lt_gives_not_le(ap, bp, h)

law Nat.not_le_gives_lt:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_le(b, a) == False{} : Bool}
  {Nat.is_lt(a, b) == True{} : Bool}

def Nat.not_le_gives_lt(a, b, h):
  %Equal.sym(Bool, Nat.is_lt(a, b), Bool.not(Nat.is_le(b, a)), Nat.lt_is_not_le(a, b)) :
    {_ == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(b, a), False{}, h) : {Bool.not(_) == True{} : Bool}
  {==}

# c + a <= c + b exactly when a <= b, and the same for <.
law Nat.le_cancel_add:
  for +c: Nat
  for +a: Nat
  for +b: Nat
  {Nat.is_le(Nat.add(c, a), Nat.add(c, b)) == Nat.is_le(a, b) : Bool}

def Nat.le_cancel_add(c, a, b):
  match c:
    case 0n:
      {==}
    case 1n+p:
      Nat.le_cancel_add(p, a, b)

law Nat.lt_cancel_add:
  for +c: Nat
  for +a: Nat
  for +b: Nat
  {Nat.is_lt(Nat.add(c, a), Nat.add(c, b)) == Nat.is_lt(a, b) : Bool}

def Nat.lt_cancel_add(c, a, b):
  match c:
    case 0n:
      {==}
    case 1n+p:
      Nat.lt_cancel_add(p, a, b)

law Nat.le_succ:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(a, 1n+b) == True{} : Bool}

def Nat.le_succ(a, b, h):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(1n+ap, 1n) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      Nat.le_succ(ap, bp, h)

# a <= b gives a <= b + c
law Nat.le_add_right:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(a, Nat.add(b, c)) == True{} : Bool}

def Nat.le_add_right(a, b, c, h):
  match a b:
    case 0n _:
      Nat.zero_le(Nat.add(b, c))
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(1n+ap, c) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      Nat.le_add_right(ap, bp, c, h)

# c <= d gives c <= b + d
law Nat.le_add_left:
  for +c: Nat
  for +b: Nat
  for +d: Nat
  for h: {Nat.is_le(c, d) == True{} : Bool}
  {Nat.is_le(c, Nat.add(b, d)) == True{} : Bool}

def Nat.le_add_left(c, b, d, h):
  match b:
    case 0n:
      h
    case 1n+p:
      Nat.le_succ(c, Nat.add(p, d), Nat.le_add_left(c, p, d, h))

law Nat.add_le_add:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for h1: {Nat.is_le(a, b) == True{} : Bool}
  for h2: {Nat.is_le(c, d) == True{} : Bool}
  {Nat.is_le(Nat.add(a, c), Nat.add(b, d)) == True{} : Bool}

def Nat.add_le_add(a, b, c, d, h1, h2):
  match a b:
    case 0n _:
      Nat.le_add_left(c, b, d, h2)
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(1n+Nat.add(ap, c), d) == True{} : Bool}, Bool.false_is_not_true(h1))
    case 1n+ap 1n+bp:
      Nat.add_le_add(ap, bp, c, d, h1, h2)

# a < b and c <= d give a + c < b + d
law Nat.add_lt_add:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for h1: {Nat.is_lt(a, b) == True{} : Bool}
  for h2: {Nat.is_le(c, d) == True{} : Bool}
  {Nat.is_lt(Nat.add(a, c), Nat.add(b, d)) == True{} : Bool}

def Nat.add_lt_add(a, b, c, d, h1, h2):
  %Nat.lt_is_succ_le(Nat.add(a, c), Nat.add(b, d)) : {_ == True{} : Bool}
  Nat.add_le_add(1n+a, b, c, d, Equal.trans(Bool, Nat.is_le(1n+a, b), Nat.is_lt(a, b), True{}, Nat.lt_is_succ_le(a, b), h1), h2)

# Multiplication
# --------------

law Nat.mul_zero_r:
  for +a: Nat
  {Nat.mul(a, 0n) == 0n : Nat}

def Nat.mul_zero_r(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.mul_zero_r(p)

law Nat.mul_succ_r:
  for +a: Nat
  for +b: Nat
  {Nat.mul(a, 1n+b) == Nat.add(a, Nat.mul(a, b)) : Nat}

def Nat.mul_succ_r(a, b):
  match a:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, Nat.mul(p, 1n+b), Nat.add(p, Nat.mul(p, b)), Nat.mul_succ_r(p, b)) :
        {1n+Nat.add(b, _) == 1n+Nat.add(p, Nat.add(b, Nat.mul(p, b))) : Nat}
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(b, Nat.add(p, Nat.mul(p, b))), Nat.add(p, Nat.add(b, Nat.mul(p, b))), Nat.add_swap(b, p, Nat.mul(p, b)))

# (a + b) * c == a * c + b * c
law Nat.mul_add_r:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.mul(Nat.add(a, b), c) == Nat.add(Nat.mul(a, c), Nat.mul(b, c)) : Nat}

def Nat.mul_add_r(a, b, c):
  match a:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, Nat.mul(Nat.add(p, b), c), Nat.add(Nat.mul(p, c), Nat.mul(b, c)), Nat.mul_add_r(p, b, c)) :
        {Nat.add(c, _) == Nat.add(Nat.add(c, Nat.mul(p, c)), Nat.mul(b, c)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(c, Nat.mul(p, c)), Nat.mul(b, c)), Nat.add(c, Nat.add(Nat.mul(p, c), Nat.mul(b, c))), Nat.add_assoc(c, Nat.mul(p, c), Nat.mul(b, c)))

# a * (b * c) == (a * b) * c
law Nat.mul_assoc:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(Nat.mul(a, b), c) : Nat}

def Nat.mul_assoc(a, b, c):
  match a:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, Nat.mul(Nat.add(b, Nat.mul(p, b)), c), Nat.add(Nat.mul(b, c), Nat.mul(Nat.mul(p, b), c)), Nat.mul_add_r(b, Nat.mul(p, b), c)) :
        {Nat.add(Nat.mul(b, c), Nat.mul(p, Nat.mul(b, c))) == _ : Nat}
      Equal.cong(Nat, Nat, x => Nat.add(Nat.mul(b, c), x), Nat.mul(p, Nat.mul(b, c)), Nat.mul(Nat.mul(p, b), c), Nat.mul_assoc(p, b, c))

# a * (b + c) == a * b + a * c
law Nat.mul_add_l:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.mul(a, Nat.add(b, c)) == Nat.add(Nat.mul(a, b), Nat.mul(a, c)) : Nat}

def Nat.mul_add_l(a, b, c):
  match a:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, Nat.mul(p, Nat.add(b, c)), Nat.add(Nat.mul(p, b), Nat.mul(p, c)), Nat.mul_add_l(p, b, c)) :
        {Nat.add(Nat.add(b, c), _) == Nat.add(Nat.add(b, Nat.mul(p, b)), Nat.add(c, Nat.mul(p, c))) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.add(b, c), Nat.add(Nat.mul(p, b), Nat.mul(p, c))), Nat.add(b, Nat.add(c, Nat.add(Nat.mul(p, b), Nat.mul(p, c)))), Nat.add_assoc(b, c, Nat.add(Nat.mul(p, b), Nat.mul(p, c)))) :
        {_ == Nat.add(Nat.add(b, Nat.mul(p, b)), Nat.add(c, Nat.mul(p, c))) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.add(b, Nat.mul(p, b)), Nat.add(c, Nat.mul(p, c))), Nat.add(b, Nat.add(Nat.mul(p, b), Nat.add(c, Nat.mul(p, c)))), Nat.add_assoc(b, Nat.mul(p, b), Nat.add(c, Nat.mul(p, c)))) :
        {Nat.add(b, Nat.add(c, Nat.add(Nat.mul(p, b), Nat.mul(p, c)))) == _ : Nat}
      Equal.cong(Nat, Nat, x => Nat.add(b, x), Nat.add(c, Nat.add(Nat.mul(p, b), Nat.mul(p, c))), Nat.add(Nat.mul(p, b), Nat.add(c, Nat.mul(p, c))), Nat.add_swap(c, Nat.mul(p, b), Nat.mul(p, c)))

# Multiplying both sides by a positive number changes no comparison.
law Nat.le_cancel_mul:
  for +m: Nat
  for +a: Nat
  for +b: Nat
  {Nat.is_le(Nat.mul(1n+m, a), Nat.mul(1n+m, b)) == Nat.is_le(a, b) : Bool}

def Nat.le_cancel_mul(m, a, b):
  match a b:
    case 0n 0n:
      %Equal.sym(Nat, Nat.mul(1n+m, 0n), 0n, Nat.mul_zero_r(1n+m)) : {Nat.is_le(_, _) == True{} : Bool}
      {==}
    case 0n 1n+bp:
      %Equal.sym(Nat, Nat.mul(1n+m, 0n), 0n, Nat.mul_zero_r(1n+m)) : {Nat.is_le(_, Nat.mul(1n+m, 1n+bp)) == True{} : Bool}
      Nat.zero_le(Nat.mul(1n+m, 1n+bp))
    case 1n+ap 0n:
      %Equal.sym(Nat, Nat.mul(1n+m, 0n), 0n, Nat.mul_zero_r(1n+m)) : {Nat.is_le(Nat.mul(1n+m, 1n+ap), _) == False{} : Bool}
      {==}
    case 1n+ap 1n+bp:
      %Equal.sym(Nat, Nat.mul(1n+m, 1n+ap), Nat.add(1n+m, Nat.mul(1n+m, ap)), Nat.mul_succ_r(1n+m, ap)) :
        {Nat.is_le(_, Nat.mul(1n+m, 1n+bp)) == Nat.is_le(ap, bp) : Bool}
      %Equal.sym(Nat, Nat.mul(1n+m, 1n+bp), Nat.add(1n+m, Nat.mul(1n+m, bp)), Nat.mul_succ_r(1n+m, bp)) :
        {Nat.is_le(Nat.add(1n+m, Nat.mul(1n+m, ap)), _) == Nat.is_le(ap, bp) : Bool}
      %Equal.sym(Bool, Nat.is_le(Nat.add(1n+m, Nat.mul(1n+m, ap)), Nat.add(1n+m, Nat.mul(1n+m, bp))), Nat.is_le(Nat.mul(1n+m, ap), Nat.mul(1n+m, bp)), Nat.le_cancel_add(1n+m, Nat.mul(1n+m, ap), Nat.mul(1n+m, bp))) :
        {_ == Nat.is_le(ap, bp) : Bool}
      Nat.le_cancel_mul(m, ap, bp)

# Smaller facts about "<"
# -----------------------

law Nat.lt_to_le:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_lt(a, b) == True{} : Bool}
  {Nat.is_le(a, b) == True{} : Bool}

def Nat.lt_to_le(a, b, h):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_le(1n+ap, 0n) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      Nat.lt_to_le(ap, bp, h)

law Nat.lt_le_trans:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h1: {Nat.is_lt(a, b) == True{} : Bool}
  for h2: {Nat.is_le(b, c) == True{} : Bool}
  {Nat.is_lt(a, c) == True{} : Bool}

def Nat.lt_le_trans(a, b, c, h1, h2):
  match a b c:
    case 0n 0n _:
      Empty.absurd({Nat.is_lt(0n, c) == True{} : Bool}, Bool.false_is_not_true(h1))
    case 0n 1n+bp 0n:
      Empty.absurd({Nat.is_lt(0n, 0n) == True{} : Bool}, Bool.false_is_not_true(h2))
    case 0n 1n+bp 1n+cp:
      {==}
    case 1n+ap 0n _:
      Empty.absurd({Nat.is_lt(1n+ap, c) == True{} : Bool}, Bool.false_is_not_true(h1))
    case 1n+ap 1n+bp 0n:
      Empty.absurd({Nat.is_lt(1n+ap, 0n) == True{} : Bool}, Bool.false_is_not_true(h2))
    case 1n+ap 1n+bp 1n+cp:
      Nat.lt_le_trans(ap, bp, cp, h1, h2)

# a < a + 1 + e
law Nat.lt_succ_add:
  for +a: Nat
  for +e: Nat
  {Nat.is_lt(a, 1n+Nat.add(a, e)) == True{} : Bool}

def Nat.lt_succ_add(a, e):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.lt_succ_add(p, e)

law Nat.lt_succ:
  for +a: Nat
  {Nat.is_lt(a, 1n+a) == True{} : Bool}

def Nat.lt_succ(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.lt_succ(p)

# a + 1 < a + 2 + r
law Nat.lt_penny:
  for +a: Nat
  for +r: Nat
  {Nat.is_lt(1n+a, Nat.add(a, Nat.add(2n, r))) == True{} : Bool}

def Nat.lt_penny(a, r):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.lt_penny(p, r)

# A common factor drops out of a comparison.
law Nat.le_rescale:
  for +g: Nat
  for +c: Nat
  for +d: Nat
  for +x: Nat
  for +y: Nat
  {Nat.is_le(Nat.mul(Nat.mul(1n+g, c), x), Nat.mul(Nat.mul(1n+g, d), y)) == Nat.is_le(Nat.mul(c, x), Nat.mul(d, y)) : Bool}

def Nat.le_rescale(g, c, d, x, y):
  %Nat.mul_assoc(1n+g, c, x) : {Nat.is_le(_, Nat.mul(Nat.mul(1n+g, d), y)) == Nat.is_le(Nat.mul(c, x), Nat.mul(d, y)) : Bool}
  %Nat.mul_assoc(1n+g, d, y) : {Nat.is_le(Nat.mul(1n+g, Nat.mul(c, x)), _) == Nat.is_le(Nat.mul(c, x), Nat.mul(d, y)) : Bool}
  Nat.le_cancel_mul(g, Nat.mul(c, x), Nat.mul(d, y))
