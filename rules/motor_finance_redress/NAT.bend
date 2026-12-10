# Arithmetic and Boolean lemmas the proofs need. Nothing here is about payments.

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

# a < b is: not b <= a.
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

# a < b is: a + 1 <= b.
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

# Smaller facts about less-than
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

# More addition and multiplication
# --------------------------------

law Nat.add_comm:
  for +a: Nat
  for +b: Nat
  {Nat.add(a, b) == Nat.add(b, a) : Nat}

def Nat.add_comm(a, b):
  match a:
    case 0n:
      Equal.sym(Nat, Nat.add(b, 0n), b, Nat.add_zero_r(b))
    case 1n+p:
      %Equal.sym(Nat, Nat.add(b, 1n+p), 1n+Nat.add(b, p), Nat.add_succ_r(b, p)) : {1n+Nat.add(p, b) == _ : Nat}
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(p, b), Nat.add(b, p), Nat.add_comm(p, b))

law Nat.mul_comm:
  for +a: Nat
  for +b: Nat
  {Nat.mul(a, b) == Nat.mul(b, a) : Nat}

def Nat.mul_comm(a, b):
  match a:
    case 0n:
      Equal.sym(Nat, Nat.mul(b, 0n), 0n, Nat.mul_zero_r(b))
    case 1n+p:
      %Equal.sym(Nat, Nat.mul(b, 1n+p), Nat.add(b, Nat.mul(b, p)), Nat.mul_succ_r(b, p)) : {Nat.add(b, Nat.mul(p, b)) == _ : Nat}
      Equal.cong(Nat, Nat, x => Nat.add(b, x), Nat.mul(p, b), Nat.mul(b, p), Nat.mul_comm(p, b))

law Nat.le_trans:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h1: {Nat.is_le(a, b) == True{} : Bool}
  for h2: {Nat.is_le(b, c) == True{} : Bool}
  {Nat.is_le(a, c) == True{} : Bool}

def Nat.le_trans(a, b, c, h1, h2):
  match a b c:
    case 0n _ _:
      Nat.zero_le(c)
    case 1n+ap 0n _:
      Empty.absurd({Nat.is_le(1n+ap, c) == True{} : Bool}, Bool.false_is_not_true(h1))
    case 1n+ap 1n+bp 0n:
      Empty.absurd({Nat.is_le(1n+ap, 0n) == True{} : Bool}, Bool.false_is_not_true(h2))
    case 1n+ap 1n+bp 1n+cp:
      Nat.le_trans(ap, bp, cp, h1, h2)

# Division
# --------

# 1 + ((r + x) + n) == x + (r + (1 + n))
law Nat.div_shuffle:
  for +x: Nat
  for +r: Nat
  for +n: Nat
  {1n+Nat.add(Nat.add(r, x), n) == Nat.add(x, Nat.add(r, 1n+n)) : Nat}

def Nat.div_shuffle(x, r, n):
  %Equal.sym(Nat, Nat.add(r, 1n+n), 1n+Nat.add(r, n), Nat.add_succ_r(r, n)) : {1n+Nat.add(Nat.add(r, x), n) == Nat.add(x, _) : Nat}
  %Equal.sym(Nat, Nat.add(x, 1n+Nat.add(r, n)), 1n+Nat.add(x, Nat.add(r, n)), Nat.add_succ_r(x, Nat.add(r, n))) : {1n+Nat.add(Nat.add(r, x), n) == _ : Nat}
  Equal.cong(Nat, Nat, y => 1n+y, Nat.add(Nat.add(r, x), n), Nat.add(x, Nat.add(r, n)),
    Equal.trans(Nat, Nat.add(Nat.add(r, x), n), Nat.add(r, Nat.add(x, n)), Nat.add(x, Nat.add(r, n)),
      Nat.add_assoc(r, x, n), Nat.add_swap(r, x, n)))

# Bend's own division, by its definition: with m + r == bp, the quotient q and remainder s
# that Nat.divmod.go(n, m, d, r) returns satisfy q * (1 + bp) + s == d * (1 + bp) + r + n.
law Nat.divmod_go_sum:
  for +n: Nat
  for +m: Nat
  for +d: Nat
  for +r: Nat
  for +bp: Nat
  for e: {Nat.add(m, r) == bp : Nat}
  {Nat.add(Nat.mul(Pair.fst(Nat, Nat, Nat.divmod.go(n, m, d, r)), 1n+bp), Pair.snd(Nat, Nat, Nat.divmod.go(n, m, d, r)))
    == Nat.add(Nat.mul(d, 1n+bp), Nat.add(r, n)) : Nat}

def Nat.divmod_go_sum(n, m, d, r, bp, e):
  match n:
    case 0n:
      %Equal.sym(Nat, Nat.add(r, 0n), r, Nat.add_zero_r(r)) : {Nat.add(Nat.mul(d, 1n+bp), r) == Nat.add(Nat.mul(d, 1n+bp), _) : Nat}
      {==}
    case 1n+np:
      match m:
        case 0n:
          +e = e
          %Equal.sym(Nat, r, bp, e) :
            {Nat.add(Nat.mul(Pair.fst(Nat, Nat, Nat.divmod.go(np, r, 1n+d, 0n)), 1n+bp), Pair.snd(Nat, Nat, Nat.divmod.go(np, r, 1n+d, 0n)))
              == Nat.add(Nat.mul(d, 1n+bp), Nat.add(_, 1n+np)) : Nat}
          Equal.trans(Nat,
            Nat.add(Nat.mul(Pair.fst(Nat, Nat, Nat.divmod.go(np, r, 1n+d, 0n)), 1n+bp), Pair.snd(Nat, Nat, Nat.divmod.go(np, r, 1n+d, 0n))),
            1n+Nat.add(Nat.add(bp, Nat.mul(d, 1n+bp)), np),
            Nat.add(Nat.mul(d, 1n+bp), Nat.add(bp, 1n+np)),
            Nat.divmod_go_sum(np, r, 1n+d, 0n, bp, Equal.trans(Nat, Nat.add(r, 0n), r, bp, Nat.add_zero_r(r), e)),
            Nat.div_shuffle(Nat.mul(d, 1n+bp), bp, np))
        case 1n+mp:
          %Equal.sym(Nat, Nat.add(r, 1n+np), 1n+Nat.add(r, np), Nat.add_succ_r(r, np)) :
            {Nat.add(Nat.mul(Pair.fst(Nat, Nat, Nat.divmod.go(np, mp, d, 1n+r)), 1n+bp), Pair.snd(Nat, Nat, Nat.divmod.go(np, mp, d, 1n+r)))
              == Nat.add(Nat.mul(d, 1n+bp), _) : Nat}
          Nat.divmod_go_sum(np, mp, d, 1n+r, bp, Equal.trans(Nat, Nat.add(mp, 1n+r), 1n+Nat.add(mp, r), bp, Nat.add_succ_r(mp, r), e))

# ... and the remainder is at most bp.
law Nat.divmod_go_rem:
  for +n: Nat
  for +m: Nat
  for +d: Nat
  for +r: Nat
  for +bp: Nat
  for e: {Nat.add(m, r) == bp : Nat}
  {Nat.is_le(Pair.snd(Nat, Nat, Nat.divmod.go(n, m, d, r)), bp) == True{} : Bool}

def Nat.divmod_go_rem(n, m, d, r, bp, e):
  match n:
    case 0n:
      %e : {Nat.is_le(r, _) == True{} : Bool}
      Nat.le_add_left(r, m, r, Nat.le_refl(r))
    case 1n+np:
      match m:
        case 0n:
          Nat.divmod_go_rem(np, r, 1n+d, 0n, bp, Equal.trans(Nat, Nat.add(r, 0n), r, bp, Nat.add_zero_r(r), e))
        case 1n+mp:
          Nat.divmod_go_rem(np, mp, d, 1n+r, bp, Equal.trans(Nat, Nat.add(mp, 1n+r), 1n+Nat.add(mp, r), bp, Nat.add_succ_r(mp, r), e))

# (a / b) * b + (a mod b) == a, for b = 1 + bp.
law Nat.div_mod:
  for +a: Nat
  for +bp: Nat
  {Nat.add(Nat.mul(Nat.div(a, 1n+bp), 1n+bp), Nat.mod(a, 1n+bp)) == a : Nat}

def Nat.div_mod(a, bp):
  Nat.divmod_go_sum(a, bp, 0n, 0n, bp, Nat.add_zero_r(bp))

law Nat.mod_small:
  for +a: Nat
  for +bp: Nat
  {Nat.is_le(Nat.mod(a, 1n+bp), bp) == True{} : Bool}

def Nat.mod_small(a, bp):
  Nat.divmod_go_rem(a, bp, 0n, 0n, bp, Nat.add_zero_r(bp))

# Rounded down: (a / b) * b <= a ...
law Nat.div_not_more:
  for +a: Nat
  for +bp: Nat
  {Nat.is_le(Nat.mul(Nat.div(a, 1n+bp), 1n+bp), a) == True{} : Bool}

def Nat.div_not_more(a, bp):
  %Nat.div_mod(a, bp) : {Nat.is_le(Nat.mul(Nat.div(a, 1n+bp), 1n+bp), _) == True{} : Bool}
  Nat.le_add_right(Nat.mul(Nat.div(a, 1n+bp), 1n+bp), Nat.mul(Nat.div(a, 1n+bp), 1n+bp), Nat.mod(a, 1n+bp),
    Nat.le_refl(Nat.mul(Nat.div(a, 1n+bp), 1n+bp)))

# ... and a < (a / b + 1) * b.
law Nat.div_not_one_fewer:
  for +a: Nat
  for +bp: Nat
  {Nat.is_lt(a, Nat.mul(1n+Nat.div(a, 1n+bp), 1n+bp)) == True{} : Bool}

def Nat.div_not_one_fewer(a, bp):
  %Nat.lt_is_succ_le(a, Nat.mul(1n+Nat.div(a, 1n+bp), 1n+bp)) : {_ == True{} : Bool}
  %Nat.div_mod(a, bp) : {Nat.is_le(_, Nat.add(bp, Nat.mul(Nat.div(a, 1n+bp), 1n+bp))) == True{} : Bool}
  %Nat.add_comm(Nat.mod(a, 1n+bp), Nat.mul(Nat.div(a, 1n+bp), 1n+bp)) :
    {Nat.is_le(_, Nat.add(bp, Nat.mul(Nat.div(a, 1n+bp), 1n+bp))) == True{} : Bool}
  Nat.add_le_add(Nat.mod(a, 1n+bp), bp, Nat.mul(Nat.div(a, 1n+bp), 1n+bp), Nat.mul(Nat.div(a, 1n+bp), 1n+bp),
    Nat.mod_small(a, bp), Nat.le_refl(Nat.mul(Nat.div(a, 1n+bp), 1n+bp)))

law Nat.div_zero:
  for b: Nat
  {Nat.div(0n, b) == 0n : Nat}

def Nat.div_zero(b):
  match b:
    case 0n:
      {==}
    case 1n+bp:
      {==}

# The lower of two amounts, and taking one amount from another
# -------------------------------------------------------------

law Nat.min_zero_r:
  for a: Nat
  {Nat.min(a, 0n) == 0n : Nat}

def Nat.min_zero_r(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

law Nat.min_same:
  for +a: Nat
  {Nat.min(a, a) == a : Nat}

def Nat.min_same(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.min(p, p), p, Nat.min_same(p))

law Nat.min_le_l:
  for +a: Nat
  for +b: Nat
  {Nat.is_le(Nat.min(a, b), a) == True{} : Bool}

def Nat.min_le_l(a, b):
  match a b:
    case 0n _:
      {==}
    case 1n+ap 0n:
      {==}
    case 1n+ap 1n+bp:
      Nat.min_le_l(ap, bp)

law Nat.min_le_r:
  for +a: Nat
  for +b: Nat
  {Nat.is_le(Nat.min(a, b), b) == True{} : Bool}

def Nat.min_le_r(a, b):
  match a b:
    case 0n _:
      Nat.zero_le(b)
    case 1n+ap 0n:
      {==}
    case 1n+ap 1n+bp:
      Nat.min_le_r(ap, bp)

law Nat.min_when_le:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.min(a, b) == a : Nat}

def Nat.min_when_le(a, b, h):
  match a b:
    case 0n _:
      {==}
    case 1n+ap 0n:
      Empty.absurd({0n == 1n+ap : Nat}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.min(ap, bp), ap, Nat.min_when_le(ap, bp, h))

law Nat.min_when_ge:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_le(b, a) == True{} : Bool}
  {Nat.min(a, b) == b : Nat}

def Nat.min_when_ge(a, b, h):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      Empty.absurd({0n == 1n+bp : Nat}, Bool.false_is_not_true(h))
    case 1n+ap 0n:
      {==}
    case 1n+ap 1n+bp:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.min(ap, bp), bp, Nat.min_when_ge(ap, bp, h))

law Nat.min_le_mono:
  for +a: Nat
  for +b: Nat
  for +m: Nat
  for h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(Nat.min(a, m), Nat.min(b, m)) == True{} : Bool}

def Nat.min_le_mono(a, b, m, h):
  match a b m:
    case 0n _ _:
      Nat.zero_le(Nat.min(b, m))
    case 1n+ap 0n _:
      Empty.absurd({Nat.is_le(Nat.min(1n+ap, m), 0n) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp 0n:
      {==}
    case 1n+ap 1n+bp 1n+mp:
      Nat.min_le_mono(ap, bp, mp, h)

law Nat.sub_zero:
  for a: Nat
  {Nat.sub(a, 0n) == a : Nat}

def Nat.sub_zero(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

law Nat.sub_le:
  for +a: Nat
  for +b: Nat
  {Nat.is_le(Nat.sub(a, b), a) == True{} : Bool}

def Nat.sub_le(a, b):
  match a b:
    case 0n _:
      {==}
    case 1n+ap 0n:
      Nat.le_refl(ap)
    case 1n+ap 1n+bp:
      Nat.le_succ(Nat.sub(ap, bp), ap, Nat.sub_le(ap, bp))

# (a - b) + min(b, a) == a: what is taken off and what is left make the whole.
law Nat.sub_add_min:
  for +a: Nat
  for +b: Nat
  {Nat.add(Nat.sub(a, b), Nat.min(b, a)) == a : Nat}

def Nat.sub_add_min(a, b):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(ap, 0n), ap, Nat.add_zero_r(ap))
    case 1n+ap 1n+bp:
      %Equal.sym(Nat, Nat.add(Nat.sub(ap, bp), 1n+Nat.min(bp, ap)), 1n+Nat.add(Nat.sub(ap, bp), Nat.min(bp, ap)), Nat.add_succ_r(Nat.sub(ap, bp), Nat.min(bp, ap))) :
        {_ == 1n+ap : Nat}
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(Nat.sub(ap, bp), Nat.min(bp, ap)), ap, Nat.sub_add_min(ap, bp))

# min(a, b) + (a - b) == a
law Nat.min_add_sub:
  for +a: Nat
  for +b: Nat
  {Nat.add(Nat.min(a, b), Nat.sub(a, b)) == a : Nat}

def Nat.min_add_sub(a, b):
  match a b:
    case 0n _:
      {==}
    case 1n+ap 0n:
      {==}
    case 1n+ap 1n+bp:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(Nat.min(ap, bp), Nat.sub(ap, bp)), ap, Nat.min_add_sub(ap, bp))

# min(a, b) - c == min(a - c, b - c)
law Nat.sub_min:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.sub(Nat.min(a, b), c) == Nat.min(Nat.sub(a, c), Nat.sub(b, c)) : Nat}

def Nat.sub_min(a, b, c):
  match a b c:
    case 0n _ _:
      {==}
    case 1n+ap 0n _:
      Equal.sym(Nat, Nat.min(Nat.sub(1n+ap, c), 0n), 0n, Nat.min_zero_r(Nat.sub(1n+ap, c)))
    case 1n+ap 1n+bp 0n:
      {==}
    case 1n+ap 1n+bp 1n+cp:
      Nat.sub_min(ap, bp, cp)

# a <= b gives a - e <= b - e
law Nat.sub_le_mono:
  for +a: Nat
  for +b: Nat
  for +e: Nat
  for h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(Nat.sub(a, e), Nat.sub(b, e)) == True{} : Bool}

def Nat.sub_le_mono(a, b, e, h):
  match a b e:
    case 0n _ _:
      Nat.zero_le(Nat.sub(b, e))
    case 1n+ap 0n _:
      Empty.absurd({Nat.is_le(Nat.sub(1n+ap, e), 0n) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp 0n:
      h
    case 1n+ap 1n+bp 1n+ep:
      Nat.sub_le_mono(ap, bp, ep, h)

# e <= f gives c - f <= c - e
law Nat.sub_le_anti:
  for +c: Nat
  for +e: Nat
  for +f: Nat
  for h: {Nat.is_le(e, f) == True{} : Bool}
  {Nat.is_le(Nat.sub(c, f), Nat.sub(c, e)) == True{} : Bool}

def Nat.sub_le_anti(c, e, f, h):
  match c e f:
    case 0n _ _:
      {==}
    case 1n+cp 0n _:
      Nat.sub_le(1n+cp, f)
    case 1n+cp 1n+ep 0n:
      Empty.absurd({Nat.is_le(1n+cp, Nat.sub(cp, ep)) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+cp 1n+ep 1n+fp:
      Nat.sub_le_anti(cp, ep, fp, h)

# More about Bool
# ---------------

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

# c * (2 * w) == w * (2 * c)
law Nat.two_shuffle:
  for +c: Nat
  for +w: Nat
  {Nat.mul(c, Nat.mul(2n, w)) == Nat.mul(w, Nat.mul(2n, c)) : Nat}

def Nat.two_shuffle(c, w):
  Equal.trans(Nat, Nat.mul(c, Nat.mul(2n, w)), Nat.mul(Nat.mul(c, 2n), w), Nat.mul(w, Nat.mul(2n, c)),
    Nat.mul_assoc(c, 2n, w),
    Equal.trans(Nat, Nat.mul(Nat.mul(c, 2n), w), Nat.mul(w, Nat.mul(c, 2n)), Nat.mul(w, Nat.mul(2n, c)),
      Nat.mul_comm(Nat.mul(c, 2n), w),
      Equal.cong(Nat, Nat, x => Nat.mul(w, x), Nat.mul(c, 2n), Nat.mul(2n, c), Nat.mul_comm(c, 2n))))

# Two numbers that test equal are the same number.
law Nat.is_eq_refl:
  for +a: Nat
  {Nat.is_eq(a, a) == True{} : Bool}

def Nat.is_eq_refl(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.is_eq_refl(p)

law Nat.is_eq_true:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_eq(a, b) == True{} : Bool}
  {a == b : Nat}

def Nat.is_eq_true(a, b, h):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      Empty.absurd({0n == 1n+bp : Nat}, Bool.false_is_not_true(h))
    case 1n+ap 0n:
      Empty.absurd({1n+ap == 0n : Nat}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      Equal.cong(Nat, Nat, x => 1n+x, ap, bp, Nat.is_eq_true(ap, bp, h))

# One quotient
# ------------

def Nat.before(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      p

law Nat.not_le_past:
  for +a: Nat
  for +x: Nat
  {Nat.is_le(1n+Nat.add(a, x), a) == False{} : Bool}

def Nat.not_le_past(a, x):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.not_le_past(p, x)

law Nat.add_cancel:
  for +c: Nat
  for +a: Nat
  for +b: Nat
  for h: {Nat.add(c, a) == Nat.add(c, b) : Nat}
  {a == b : Nat}

def Nat.add_cancel(c, a, b, h):
  match c:
    case 0n:
      h
    case 1n+p:
      Nat.add_cancel(p, a, b, Equal.cong(Nat, Nat, x => Nat.before(x), 1n+Nat.add(p, a), 1n+Nat.add(p, b), h))

law Nat.too_big.turned:
  for +r: Nat
  for +dp: Nat
  for +m: Nat
  for +t: Nat
  for e: {r == 1n+Nat.add(Nat.add(dp, m), t) : Nat}
  for h: {Nat.is_le(r, dp) == True{} : Bool}
  {Nat.is_le(1n+Nat.add(dp, Nat.add(m, t)), dp) == True{} : Bool}

def Nat.too_big.turned(r, dp, m, t, e, h):
  %Nat.add_assoc(dp, m, t) : {Nat.is_le(1n+_, dp) == True{} : Bool}
  %e : {Nat.is_le(_, dp) == True{} : Bool}
  h

# r == 1 + ((dp + m) + t) cannot be at most dp.
law Nat.too_big:
  for +r: Nat
  for +dp: Nat
  for +m: Nat
  for +t: Nat
  for e: {r == 1n+Nat.add(Nat.add(dp, m), t) : Nat}
  for h: {Nat.is_le(r, dp) == True{} : Bool}
  Empty

def Nat.too_big(r, dp, m, t, e, h):
  Bool.false_is_not_true(
    Equal.trans(Bool, False{}, Nat.is_le(1n+Nat.add(dp, Nat.add(m, t)), dp), True{},
      Equal.sym(Bool, Nat.is_le(1n+Nat.add(dp, Nat.add(m, t)), dp), False{}, Nat.not_le_past(dp, Nat.add(m, t))),
      Nat.too_big.turned(r, dp, m, t, e, h)))

# (c + a) + r == (c + b) + t gives a + r == b + t.
law Nat.add_cancel_inner:
  for +c: Nat
  for +a: Nat
  for +r: Nat
  for +b: Nat
  for +t: Nat
  for e: {Nat.add(Nat.add(c, a), r) == Nat.add(Nat.add(c, b), t) : Nat}
  {Nat.add(a, r) == Nat.add(b, t) : Nat}

def Nat.add_cancel_inner(c, a, r, b, t, e):
  Nat.add_cancel(c, Nat.add(a, r), Nat.add(b, t),
    Equal.trans(Nat, Nat.add(c, Nat.add(a, r)), Nat.add(Nat.add(c, a), r), Nat.add(c, Nat.add(b, t)),
      Equal.sym(Nat, Nat.add(Nat.add(c, a), r), Nat.add(c, Nat.add(a, r)), Nat.add_assoc(c, a, r)),
      Equal.trans(Nat, Nat.add(Nat.add(c, a), r), Nat.add(Nat.add(c, b), t), Nat.add(c, Nat.add(b, t)), e, Nat.add_assoc(c, b, t))))

# Dividing by 1 + dp has one answer: if q * (1 + dp) + r and k * (1 + dp) + t are the same
# number and both r and t are at most dp, then q is k.
law Nat.one_quotient:
  for +q: Nat
  for +k: Nat
  for +r: Nat
  for +t: Nat
  for +dp: Nat
  for e: {Nat.add(Nat.mul(q, 1n+dp), r) == Nat.add(Nat.mul(k, 1n+dp), t) : Nat}
  for hr: {Nat.is_le(r, dp) == True{} : Bool}
  for ht: {Nat.is_le(t, dp) == True{} : Bool}
  {q == k : Nat}

def Nat.one_quotient(q, k, r, t, dp, e, hr, ht):
  match q k:
    case 0n 0n:
      {==}
    case 0n 1n+kp:
      Empty.absurd({0n == 1n+kp : Nat}, Nat.too_big(r, dp, Nat.mul(kp, 1n+dp), t, e, hr))
    case 1n+qp 0n:
      Empty.absurd({1n+qp == 0n : Nat}, Nat.too_big(t, dp, Nat.mul(qp, 1n+dp), r,
        Equal.sym(Nat, 1n+Nat.add(Nat.add(dp, Nat.mul(qp, 1n+dp)), r), t, e), ht))
    case 1n+qp 1n+kp:
      Equal.cong(Nat, Nat, x => 1n+x, qp, kp,
        Nat.one_quotient(qp, kp, r, t, dp,
          Nat.add_cancel_inner(dp, Nat.mul(qp, 1n+dp), r, Nat.mul(kp, 1n+dp), t,
            Equal.cong(Nat, Nat, x => Nat.before(x),
              1n+Nat.add(Nat.add(dp, Nat.mul(qp, 1n+dp)), r),
              1n+Nat.add(Nat.add(dp, Nat.mul(kp, 1n+dp)), t), e)),
          hr, ht))

# So a number written as q * (1 + dp) + r with r at most dp has q for its quotient.
law Nat.div_is:
  for +n: Nat
  for +q: Nat
  for +r: Nat
  for +dp: Nat
  for e: {Nat.add(Nat.mul(q, 1n+dp), r) == n : Nat}
  for hr: {Nat.is_le(r, dp) == True{} : Bool}
  {q == Nat.div(n, 1n+dp) : Nat}

def Nat.div_is(n, q, r, dp, e, hr):
  Nat.one_quotient(q, Nat.div(n, 1n+dp), r, Nat.mod(n, 1n+dp), dp,
    Equal.trans(Nat, Nat.add(Nat.mul(q, 1n+dp), r), n, Nat.add(Nat.mul(Nat.div(n, 1n+dp), 1n+dp), Nat.mod(n, 1n+dp)),
      e, Equal.sym(Nat, Nat.add(Nat.mul(Nat.div(n, 1n+dp), 1n+dp), Nat.mod(n, 1n+dp)), n, Nat.div_mod(n, dp))),
    hr, Nat.mod_small(n, dp))

# More about order and truth values
# ---------------------------------

law Nat.not_le_succ:
  for +a: Nat
  {Nat.is_le(1n+a, a) == False{} : Bool}

def Nat.not_le_succ(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.not_le_succ(p)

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

law Nat.not_lt_gives_le:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_lt(a, b) == False{} : Bool}
  {Nat.is_le(b, a) == True{} : Bool}

def Nat.not_lt_gives_le(a, b, h):
  Bool.not_not(Nat.is_le(b, a),
    Equal.trans(Bool, Bool.not(Nat.is_le(b, a)), Nat.is_lt(a, b), False{},
      Equal.sym(Bool, Nat.is_lt(a, b), Bool.not(Nat.is_le(b, a)), Nat.lt_is_not_le(a, b)), h))

law Nat.lt_irrefl:
  for +a: Nat
  {Nat.is_lt(a, a) == False{} : Bool}

def Nat.lt_irrefl(a):
  Nat.le_gives_not_lt(a, a, Nat.le_refl(a))

law Nat.lt_gives_not_eq:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_lt(a, b) == True{} : Bool}
  {Nat.is_eq(b, a) == False{} : Bool}

def Nat.lt_gives_not_eq(a, b, h):
  match a b:
    case 0n 0n:
      Empty.absurd({Nat.is_eq(0n, 0n) == False{} : Bool}, Bool.false_is_not_true(h))
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_eq(0n, 1n+ap) == False{} : Bool}, Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      Nat.lt_gives_not_eq(ap, bp, h)

law Nat.le_not_eq_gives_lt:
  for +a: Nat
  for +b: Nat
  for h1: {Nat.is_le(a, b) == True{} : Bool}
  for h2: {Nat.is_eq(b, a) == False{} : Bool}
  {Nat.is_lt(a, b) == True{} : Bool}

def Nat.le_not_eq_gives_lt(a, b, h1, h2):
  match a b:
    case 0n 0n:
      Empty.absurd({Nat.is_lt(0n, 0n) == True{} : Bool}, Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h2)))
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_lt(1n+ap, 0n) == True{} : Bool}, Bool.false_is_not_true(h1))
    case 1n+ap 1n+bp:
      Nat.le_not_eq_gives_lt(ap, bp, h1, h2)

# Facts for linked claims and for money recovered
# -----------------------------------------------

# (b + a) - b == a
law Nat.sub_add_same:
  for +b: Nat
  for a: Nat
  {Nat.sub(Nat.add(b, a), b) == a : Nat}

def Nat.sub_add_same(b, a):
  match b:
    case 0n:
      Nat.sub_zero(a)
    case 1n+bp:
      Nat.sub_add_same(bp, a)

# a - a == 0
law Nat.sub_same:
  for +a: Nat
  {Nat.sub(a, a) == 0n : Nat}

def Nat.sub_same(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.sub_same(p)

# What is taken off and what is left make the whole, when there is enough to take it from.
law Nat.add_then_sub:
  for +x: Nat
  for +t: Nat
  for h: {Nat.is_le(t, x) == True{} : Bool}
  {Nat.add(t, Nat.sub(x, t)) == x : Nat}

def Nat.add_then_sub(x, t, h):
  %Nat.min_when_ge(x, t, h) :
    {Nat.add(_, Nat.sub(x, t)) == x : Nat}
  Nat.min_add_sub(x, t)

# (a + b) + c == (a + c) + b
law Nat.add_right_swap:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.add(Nat.add(a, b), c) == Nat.add(Nat.add(a, c), b) : Nat}

def Nat.add_right_swap(a, b, c):
  match a:
    case 0n:
      Nat.add_comm(b, c)
    case 1n+p:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(Nat.add(p, b), c), Nat.add(Nat.add(p, c), b), Nat.add_right_swap(p, b, c))

# min(u + v, u + w) == u + min(v, w)
law Nat.min_add_same:
  for +u: Nat
  for +v: Nat
  for +w: Nat
  {Nat.min(Nat.add(u, v), Nat.add(u, w)) == Nat.add(u, Nat.min(v, w)) : Nat}

def Nat.min_add_same(u, v, w):
  match u:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.min(Nat.add(p, v), Nat.add(p, w)), Nat.add(p, Nat.min(v, w)), Nat.min_add_same(p, v, w))

# (r - c) - (q - c) == r - q, when c is within q.
law Nat.sub_sub_cancel:
  for +c: Nat
  for +q: Nat
  for +r: Nat
  for h: {Nat.is_le(c, q) == True{} : Bool}
  {Nat.sub(Nat.sub(r, c), Nat.sub(q, c)) == Nat.sub(r, q) : Nat}

def Nat.sub_sub_cancel(c, q, r, h):
  match c q r:
    case 0n _ _:
      %Equal.sym(Nat, Nat.sub(r, 0n), r, Nat.sub_zero(r)) :
        {Nat.sub(_, Nat.sub(q, 0n)) == Nat.sub(r, q) : Nat}
      %Equal.sym(Nat, Nat.sub(q, 0n), q, Nat.sub_zero(q)) :
        {Nat.sub(r, _) == Nat.sub(r, q) : Nat}
      {==}
    case 1n+cp 0n _:
      Empty.absurd({Nat.sub(Nat.sub(r, 1n+cp), 0n) == Nat.sub(r, 0n) : Nat}, Bool.false_is_not_true(h))
    case 1n+cp 1n+qp 0n:
      {==}
    case 1n+cp 1n+qp 1n+rp:
      Nat.sub_sub_cancel(cp, qp, rp, h)

# Twice a number, written as a sum.
law Nat.twice:
  for +a: Nat
  {Nat.mul(2n, a) == Nat.add(a, a) : Nat}

def Nat.twice(a):
  Equal.cong(Nat, Nat, x => Nat.add(a, x), Nat.add(a, 0n), a, Nat.add_zero_r(a))

# A number is within twice itself.
law Nat.le_twice:
  for +a: Nat
  {Nat.is_le(a, Nat.mul(2n, a)) == True{} : Bool}

def Nat.le_twice(a):
  Nat.le_add_right(a, a, Nat.add(a, 0n), Nat.le_refl(a))

# Twice half a number is within the number ...
law Nat.twice_half_le:
  for +a: Nat
  {Nat.is_le(Nat.mul(2n, Nat.div(a, 2n)), a) == True{} : Bool}

def Nat.twice_half_le(a):
  %Nat.mul_comm(Nat.div(a, 2n), 2n) :
    {Nat.is_le(_, a) == True{} : Bool}
  Nat.div_not_more(a, 1n)

# ... so half a number is within the number.
law Nat.half_le:
  for +a: Nat
  {Nat.is_le(Nat.div(a, 2n), a) == True{} : Bool}

def Nat.half_le(a):
  Nat.le_trans(Nat.div(a, 2n), Nat.mul(2n, Nat.div(a, 2n)), a, Nat.le_twice(Nat.div(a, 2n)), Nat.twice_half_le(a))

# A number is less than twice one more than its half.
law Nat.lt_twice_next_half:
  for +a: Nat
  {Nat.is_lt(a, Nat.mul(2n, 1n+Nat.div(a, 2n))) == True{} : Bool}

def Nat.lt_twice_next_half(a):
  %Nat.mul_comm(1n+Nat.div(a, 2n), 2n) :
    {Nat.is_lt(a, _) == True{} : Bool}
  Nat.div_not_one_fewer(a, 1n)

# If twice c is within a, then c is within half of a.
law Nat.le_half.either:
  for +b: Bool
  for +c: Nat
  for +a: Nat
  for e: {Nat.is_le(c, Nat.div(a, 2n)) == b : Bool}
  for h: {Nat.is_le(Nat.mul(2n, c), a) == True{} : Bool}
  {b == True{} : Bool}

def Nat.le_half.either(b, c, a, e, h):
  match b:
    case True{}:
      {==}
    case False{}:
      Equal.trans(Bool, False{}, Nat.is_le(Nat.mul(2n, 1n+Nat.div(a, 2n)), a), True{},
        Equal.sym(Bool, Nat.is_le(Nat.mul(2n, 1n+Nat.div(a, 2n)), a), False{},
          Nat.lt_gives_not_le(a, Nat.mul(2n, 1n+Nat.div(a, 2n)), Nat.lt_twice_next_half(a))),
        Nat.le_trans(Nat.mul(2n, 1n+Nat.div(a, 2n)), Nat.mul(2n, c), a,
          Equal.trans(Bool, Nat.is_le(Nat.mul(2n, 1n+Nat.div(a, 2n)), Nat.mul(2n, c)), Nat.is_le(1n+Nat.div(a, 2n), c), True{},
            Nat.le_cancel_mul(1n, 1n+Nat.div(a, 2n), c),
            Equal.trans(Bool, Nat.is_le(1n+Nat.div(a, 2n), c), Nat.is_lt(Nat.div(a, 2n), c), True{},
              Nat.lt_is_succ_le(Nat.div(a, 2n), c),
              Nat.not_le_gives_lt(Nat.div(a, 2n), c, e))),
          h))

law Nat.le_half:
  for +c: Nat
  for +a: Nat
  for h: {Nat.is_le(Nat.mul(2n, c), a) == True{} : Bool}
  {Nat.is_le(c, Nat.div(a, 2n)) == True{} : Bool}

def Nat.le_half(c, a, h):
  Nat.le_half.either(Nat.is_le(c, Nat.div(a, 2n)), c, a, {==}, h)

# If a is within twice c, then half of a is within c.
law Nat.half_le_when:
  for +a: Nat
  for +c: Nat
  for h: {Nat.is_le(a, Nat.mul(2n, c)) == True{} : Bool}
  {Nat.is_le(Nat.div(a, 2n), c) == True{} : Bool}

def Nat.half_le_when(a, c, h):
  Equal.trans(Bool, Nat.is_le(Nat.div(a, 2n), c), Nat.is_le(Nat.mul(2n, Nat.div(a, 2n)), Nat.mul(2n, c)), True{},
    Equal.sym(Bool, Nat.is_le(Nat.mul(2n, Nat.div(a, 2n)), Nat.mul(2n, c)), Nat.is_le(Nat.div(a, 2n), c), Nat.le_cancel_mul(1n, Nat.div(a, 2n), c)),
    Nat.le_trans(Nat.mul(2n, Nat.div(a, 2n)), a, Nat.mul(2n, c), Nat.twice_half_le(a), h))

# If a is within b + c, then a - b is within c.
law Nat.sub_le_when:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h: {Nat.is_le(a, Nat.add(b, c)) == True{} : Bool}
  {Nat.is_le(Nat.sub(a, b), c) == True{} : Bool}

def Nat.sub_le_when(a, b, c, h):
  %Nat.sub_add_same(b, c) :
    {Nat.is_le(Nat.sub(a, b), _) == True{} : Bool}
  Nat.sub_le_mono(a, Nat.add(b, c), b, h)

# A number is within its half and one more than its half.
law Nat.le_half_and_next:
  for +a: Nat
  {Nat.is_le(a, Nat.add(Nat.div(a, 2n), 1n+Nat.div(a, 2n))) == True{} : Bool}

def Nat.le_half_and_next(a):
  %Nat.add_zero_r(Nat.div(a, 2n)) :
    {Nat.is_le(a, Nat.add(Nat.div(a, 2n), 1n+_)) == True{} : Bool}
  Equal.trans(Bool, Nat.is_le(1n+a, Nat.mul(2n, 1n+Nat.div(a, 2n))), Nat.is_lt(a, Nat.mul(2n, 1n+Nat.div(a, 2n))), True{},
    Nat.lt_is_succ_le(a, Nat.mul(2n, 1n+Nat.div(a, 2n))),
    Nat.lt_twice_next_half(a))

# If half of a is less than c, then what is left of a after its half is within c.
law Nat.rest_after_half:
  for +a: Nat
  for +c: Nat
  for h: {Nat.is_lt(Nat.div(a, 2n), c) == True{} : Bool}
  {Nat.is_le(Nat.sub(a, Nat.div(a, 2n)), c) == True{} : Bool}

def Nat.rest_after_half(a, c, h):
  Nat.sub_le_when(a, Nat.div(a, 2n), c,
    Nat.le_trans(a, Nat.add(Nat.div(a, 2n), 1n+Nat.div(a, 2n)), Nat.add(Nat.div(a, 2n), c),
      Nat.le_half_and_next(a),
      Equal.trans(Bool, Nat.is_le(Nat.add(Nat.div(a, 2n), 1n+Nat.div(a, 2n)), Nat.add(Nat.div(a, 2n), c)), Nat.is_le(1n+Nat.div(a, 2n), c), True{},
        Nat.le_cancel_add(Nat.div(a, 2n), 1n+Nat.div(a, 2n), c),
        Equal.trans(Bool, Nat.is_le(1n+Nat.div(a, 2n), c), Nat.is_lt(Nat.div(a, 2n), c), True{},
          Nat.lt_is_succ_le(Nat.div(a, 2n), c),
          h))))

# Two sums of the same terms are the same, however they are bracketed and ordered
# -------------------------------------------------------------------------------
# `Ac.same(terms, a, b, {==})`: a and b name the terms by their place in the list; the
# checker sorts the places and compares them.

type Sum is Data:
  At{i: Nat}
  Plus{a: Sum, b: Sum}

def Ac.at(env: +List<Nat>, i: Nat) -> Nat:
  match env:
    case Nil{}:
      0n
    case x <> rest:
      match i:
        case 0n:
          x
        case 1n+p:
          Ac.at(rest, p)

def Ac.eval(+env: +List<Nat>, e: Sum) -> Nat:
  match e:
    case At{i}:
      Ac.at(env, i)
    case Plus{a, b}:
      Nat.add(Ac.eval(env, a), Ac.eval(env, b))

def Ac.flat(e: Sum, tail: +List<Nat>) -> +List<Nat>:
  match e:
    case At{i}:
      i <> tail
    case Plus{a, b}:
      Ac.flat(a, Ac.flat(b, tail))

def Ac.total(+env: +List<Nat>, l: +List<Nat>) -> Nat:
  match l:
    case Nil{}:
      0n
    case i <> rest:
      Nat.add(Ac.at(env, i), Ac.total(env, rest))

def Ac.pick(b: Bool, x: +List<Nat>, y: +List<Nat>) -> +List<Nat>:
  match b:
    case True{}:
      x
    case False{}:
      y

def Ac.insert(+i: Nat, l: +List<Nat>) -> +List<Nat>:
  match l:
    case Nil{}:
      i <> Nil{}
    case +j <> +rest:
      Ac.pick(Nat.is_le(i, j), i <> j <> rest, j <> Ac.insert(i, rest))

def Ac.sort(l: +List<Nat>) -> +List<Nat>:
  match l:
    case Nil{}:
      Nil{}
    case i <> rest:
      Ac.insert(i, Ac.sort(rest))

def Ac.pick_total(+env: +List<Nat>, b: Bool, +i: Nat, +j: Nat, +rest: +List<Nat>, +h: {Ac.total(env, Ac.insert(i, rest)) == Nat.add(Ac.at(env, i), Ac.total(env, rest)) : Nat}) -> {Ac.total(env, Ac.pick(b, i <> j <> rest, j <> Ac.insert(i, rest))) == Nat.add(Ac.at(env, i), Nat.add(Ac.at(env, j), Ac.total(env, rest))) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Nat, Ac.total(env, Ac.insert(i, rest)), Nat.add(Ac.at(env, i), Ac.total(env, rest)), h) : {Nat.add(Ac.at(env, j), _) == Nat.add(Ac.at(env, i), Nat.add(Ac.at(env, j), Ac.total(env, rest))) : Nat}
      Nat.add_swap(Ac.at(env, j), Ac.at(env, i), Ac.total(env, rest))

def Ac.insert_total(+env: +List<Nat>, +i: Nat, +l: +List<Nat>) -> {Ac.total(env, Ac.insert(i, l)) == Nat.add(Ac.at(env, i), Ac.total(env, l)) : Nat}:
  match l:
    case Nil{}:
      {==}
    case +j <> +rest:
      Ac.pick_total(env, Nat.is_le(i, j), i, j, rest, Ac.insert_total(env, i, rest))

def Ac.sort_total(+env: +List<Nat>, +l: +List<Nat>) -> {Ac.total(env, Ac.sort(l)) == Ac.total(env, l) : Nat}:
  match l:
    case Nil{}:
      {==}
    case +i <> +rest:
      Equal.trans(Nat, Ac.total(env, Ac.insert(i, Ac.sort(rest))), Nat.add(Ac.at(env, i), Ac.total(env, Ac.sort(rest))), Nat.add(Ac.at(env, i), Ac.total(env, rest)),
        Ac.insert_total(env, i, Ac.sort(rest)),
        Equal.cong(Nat, Nat, z => Nat.add(Ac.at(env, i), z), Ac.total(env, Ac.sort(rest)), Ac.total(env, rest), Ac.sort_total(env, rest)))

def Ac.flat_total(+env: +List<Nat>, +e: Sum, +tail: +List<Nat>) -> {Nat.add(Ac.eval(env, e), Ac.total(env, tail)) == Ac.total(env, Ac.flat(e, tail)) : Nat}:
  match e:
    case At{i}:
      {==}
    case Plus{+a, +b}:
      Equal.trans(Nat, Nat.add(Nat.add(Ac.eval(env, a), Ac.eval(env, b)), Ac.total(env, tail)), Nat.add(Ac.eval(env, a), Nat.add(Ac.eval(env, b), Ac.total(env, tail))), Ac.total(env, Ac.flat(a, Ac.flat(b, tail))),
        Nat.add_assoc(Ac.eval(env, a), Ac.eval(env, b), Ac.total(env, tail)),
        Equal.trans(Nat, Nat.add(Ac.eval(env, a), Nat.add(Ac.eval(env, b), Ac.total(env, tail))), Nat.add(Ac.eval(env, a), Ac.total(env, Ac.flat(b, tail))), Ac.total(env, Ac.flat(a, Ac.flat(b, tail))),
          Equal.cong(Nat, Nat, z => Nat.add(Ac.eval(env, a), z), Nat.add(Ac.eval(env, b), Ac.total(env, tail)), Ac.total(env, Ac.flat(b, tail)), Ac.flat_total(env, b, tail)),
          Ac.flat_total(env, a, Ac.flat(b, tail))))

def Ac.sorted(+env: +List<Nat>, +e: Sum) -> {Ac.eval(env, e) == Ac.total(env, Ac.sort(Ac.flat(e, Nil{}))) : Nat}:
  Equal.trans(Nat, Ac.eval(env, e), Ac.total(env, Ac.flat(e, Nil{})), Ac.total(env, Ac.sort(Ac.flat(e, Nil{}))),
    Equal.trans(Nat, Ac.eval(env, e), Nat.add(Ac.eval(env, e), 0n), Ac.total(env, Ac.flat(e, Nil{})),
      Equal.sym(Nat, Nat.add(Ac.eval(env, e), 0n), Ac.eval(env, e), Nat.add_zero_r(Ac.eval(env, e))),
      Ac.flat_total(env, e, Nil{})),
    Equal.sym(Nat, Ac.total(env, Ac.sort(Ac.flat(e, Nil{}))), Ac.total(env, Ac.flat(e, Nil{})), Ac.sort_total(env, Ac.flat(e, Nil{}))))

def Ac.same(+env: +List<Nat>, +a: Sum, +b: Sum, h: {Ac.sort(Ac.flat(a, Nil{})) == Ac.sort(Ac.flat(b, Nil{})) : +List<Nat>}) -> {Ac.eval(env, a) == Ac.eval(env, b) : Nat}:
  Equal.trans(Nat, Ac.eval(env, a), Ac.total(env, Ac.sort(Ac.flat(a, Nil{}))), Ac.eval(env, b),
    Ac.sorted(env, a),
    Equal.trans(Nat, Ac.total(env, Ac.sort(Ac.flat(a, Nil{}))), Ac.total(env, Ac.sort(Ac.flat(b, Nil{}))), Ac.eval(env, b),
      Equal.cong(+List<Nat>, Nat, z => Ac.total(env, z), Ac.sort(Ac.flat(a, Nil{})), Ac.sort(Ac.flat(b, Nil{})), h),
      Equal.sym(Nat, Ac.eval(env, b), Ac.total(env, Ac.sort(Ac.flat(b, Nil{}))), Ac.sorted(env, b))))
