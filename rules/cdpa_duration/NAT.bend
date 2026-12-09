# Arithmetic and Boolean lemmas the proofs need. Nothing here is about copyright.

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

law Bool.or_true_r:
  for a: Bool
  {Bool.or(a, True{}) == True{} : Bool}

def Bool.or_true_r(a):
  match a:
    case False{}:
      {==}
    case True{}:
      {==}

law Bool.or_left_swap:
  for +a: Bool
  for +b: Bool
  for +c: Bool
  {Bool.or(a, Bool.or(b, c)) == Bool.or(b, Bool.or(a, c)) : Bool}

def Bool.or_left_swap(a, b, c):
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      {==}

law Nat.le_refl:
  for +a: Nat
  {Nat.is_le(a, a) == True{} : Bool}

def Nat.le_refl(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.le_refl(p)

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

# m <= k + m
law Nat.le_add_left:
  for +k: Nat
  for +m: Nat
  {Nat.is_le(m, Nat.add(k, m)) == True{} : Bool}

def Nat.le_add_left(k, m):
  match k:
    case 0n:
      Nat.le_refl(m)
    case 1n+p:
      Nat.le_succ(m, Nat.add(p, m), Nat.le_add_left(p, m))

law Nat.max_zero_r:
  for +a: Nat
  {Nat.max(a, 0n) == a : Nat}

def Nat.max_zero_r(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

law Nat.max_comm:
  for +a: Nat
  for +b: Nat
  {Nat.max(a, b) == Nat.max(b, a) : Nat}

def Nat.max_comm(a, b):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      {==}
    case 1n+ap 1n+bp:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.max(ap, bp), Nat.max(bp, ap), Nat.max_comm(ap, bp))

law Nat.max_left_swap:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  {Nat.max(a, Nat.max(b, c)) == Nat.max(b, Nat.max(a, c)) : Nat}

def Nat.max_left_swap(a, b, c):
  match a b c:
    case 0n _ _:
      {==}
    case 1n+ap 0n _:
      {==}
    case 1n+ap 1n+bp 0n:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.max(ap, bp), Nat.max(bp, ap), Nat.max_comm(ap, bp))
    case 1n+ap 1n+bp 1n+cp:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.max(ap, Nat.max(bp, cp)), Nat.max(bp, Nat.max(ap, cp)), Nat.max_left_swap(ap, bp, cp))

# a <= max(a, b)
law Nat.le_max_left:
  for +a: Nat
  for +b: Nat
  {Nat.is_le(a, Nat.max(a, b)) == True{} : Bool}

def Nat.le_max_left(a, b):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Nat.le_refl(ap)
    case 1n+ap 1n+bp:
      Nat.le_max_left(ap, bp)

# x <= y gives x <= max(c, y)
law Nat.le_max_right:
  for +x: Nat
  for +c: Nat
  for +y: Nat
  for h: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.is_le(x, Nat.max(c, y)) == True{} : Bool}

def Nat.le_max_right(x, c, y, h):
  match x c y:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n+yp:
      {==}
    case 0n 1n+cp 0n:
      {==}
    case 0n 1n+cp 1n+yp:
      {==}
    case 1n+xp 0n _:
      h
    case 1n+xp 1n+cp 0n:
      Empty.absurd({Nat.is_le(1n+xp, 1n+cp) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+xp 1n+cp 1n+yp:
      Nat.le_max_right(xp, cp, yp, h)

# x <= y gives max(c, x) <= max(c, y)
law Nat.max_mono_right:
  for +c: Nat
  for +x: Nat
  for +y: Nat
  for h: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.is_le(Nat.max(c, x), Nat.max(c, y)) == True{} : Bool}

def Nat.max_mono_right(c, x, y, h):
  match c x y:
    case 0n _ _:
      h
    case 1n+cp 0n 0n:
      Nat.le_refl(cp)
    case 1n+cp 0n 1n+yp:
      Nat.le_max_left(cp, yp)
    case 1n+cp 1n+xp 0n:
      Empty.absurd({Nat.is_le(1n+Nat.max(cp, xp), 1n+cp) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+cp 1n+xp 1n+yp:
      Nat.max_mono_right(cp, xp, yp, h)

# x <= y gives max(x, c) <= max(y, c)
law Nat.max_mono_left:
  for +x: Nat
  for +y: Nat
  for +c: Nat
  for h: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.is_le(Nat.max(x, c), Nat.max(y, c)) == True{} : Bool}

def Nat.max_mono_left(x, y, c, h):
  %Nat.max_comm(c, x) : {Nat.is_le(_, Nat.max(y, c)) == True{} : Bool}
  %Nat.max_comm(c, y) : {Nat.is_le(Nat.max(c, x), _) == True{} : Bool}
  Nat.max_mono_right(c, x, y, h)

# x <= y gives max(x, y) == y
law Nat.max_absorb:
  for +x: Nat
  for +y: Nat
  for h: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.max(x, y) == y : Nat}

def Nat.max_absorb(x, y, h):
  match x y:
    case 0n _:
      {==}
    case 1n+xp 0n:
      Empty.absurd({Nat.max(1n+xp, 0n) == 0n : Nat}, Bool.false_is_not_true(h))
    case 1n+xp 1n+yp:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.max(xp, yp), yp, Nat.max_absorb(xp, yp, h))

# x <= y gives min(c, x) <= min(c, y)
law Nat.min_mono_right:
  for +c: Nat
  for +x: Nat
  for +y: Nat
  for h: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.is_le(Nat.min(c, x), Nat.min(c, y)) == True{} : Bool}

def Nat.min_mono_right(c, x, y, h):
  match c x y:
    case 0n _ _:
      {==}
    case 1n+cp 0n 0n:
      {==}
    case 1n+cp 0n 1n+yp:
      {==}
    case 1n+cp 1n+xp 0n:
      Empty.absurd({Nat.is_le(1n+Nat.min(cp, xp), 0n) == True{} : Bool}, Bool.false_is_not_true(h))
    case 1n+cp 1n+xp 1n+yp:
      Nat.min_mono_right(cp, xp, yp, h)

# min(c, y) <= y
law Nat.min_le_right:
  for +c: Nat
  for +y: Nat
  {Nat.is_le(Nat.min(c, y), y) == True{} : Bool}

def Nat.min_le_right(c, y):
  match c y:
    case 0n 0n:
      {==}
    case 0n 1n+yp:
      {==}
    case 1n+cp 0n:
      {==}
    case 1n+cp 1n+yp:
      Nat.min_le_right(cp, yp)

# min(x, c) <= x
law Nat.min_le_left:
  for +x: Nat
  for +c: Nat
  {Nat.is_le(Nat.min(x, c), x) == True{} : Bool}

def Nat.min_le_left(x, c):
  match x c:
    case 0n _:
      {==}
    case 1n+xp 0n:
      {==}
    case 1n+xp 1n+cp:
      Nat.min_le_left(xp, cp)

law Nat.zero_le:
  for +a: Nat
  {Nat.is_le(0n, a) == True{} : Bool}

def Nat.zero_le(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

# x <= z and y <= z give max(x, y) <= z
law Nat.max_within:
  for +x: Nat
  for +y: Nat
  for +z: Nat
  for hx: {Nat.is_le(x, z) == True{} : Bool}
  for hy: {Nat.is_le(y, z) == True{} : Bool}
  {Nat.is_le(Nat.max(x, y), z) == True{} : Bool}

def Nat.max_within(x, y, z, hx, hy):
  match x y z:
    case 0n _ _:
      hy
    case 1n+xp 0n _:
      hx
    case 1n+xp 1n+yp 0n:
      Empty.absurd({Nat.is_le(1n+Nat.max(xp, yp), 0n) == True{} : Bool}, Bool.false_is_not_true(hx))
    case 1n+xp 1n+yp 1n+zp:
      Nat.max_within(xp, yp, zp, hx, hy)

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

law Nat.is_eq_refl:
  for +a: Nat
  {Nat.is_eq(a, a) == True{} : Bool}

def Nat.is_eq_refl(a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      Nat.is_eq_refl(p)
