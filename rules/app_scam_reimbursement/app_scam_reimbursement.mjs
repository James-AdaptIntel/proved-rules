function word_to_u32(w) {
  let x = 0;
  for (let i = 0; w.$ === "WCon"; i++) {
    x |= Number(w.head) << i;
    w = w.tail;
  }
  return x >>> 0;
}

function u32_to_word(x) {
  let w = {$: "WNil"};
  for (let i = 31; i >= 0; i--) {
    w = {$: "WCon", head: ((x >>> i) & 1) === 1, tail: w};
  }
  return w;
}

function cmp_new(a, b) {
  return {$: a < b ? "LT" : a === b ? "EQ" : "GT"};
}

function tup_new(a, b) {
  return {$: "Tuple", fst: a, snd: b};
}

function nat_divmod(a, b) {
  return tup_new(b && Math.trunc(a / b), b ? a % b : a);
}

function nat_chk(n) {
  if (n > 281474976710655) {
    throw "bend: a Nat past the largest immediate 2^48-1";
  }
  return n;
}

function nat_in(n) {
  if (!Number.isInteger(n) || n < 0 || n > 2 ** 53) {
    throw "bend: expected a Nat host number: an integer from 0 to 2^53";
  }
  return n;
}

function f32_show(x) {
  let s = "nan";
  for (let p = 1; x === x && p <= 9 && f32_round(s) !== x; p += 1) {
    s = String(Number(x.toExponential(p - 1)));
  }
  return (Object.is(x, -0) ? "-0" : s).replace("Infinity", "inf");
}

function f32_bits(x) {
  return new Uint32Array(new Float32Array([x]).buffer)[0];
}

function f32_from_bits(u) {
  return new Float32Array(new Uint32Array([u]).buffer)[0];
}

function f32_read(s) {
  const re = /^[\t\n\v\f\r ]*[+-]?((\d+(?:\.\d*)?|\.\d+)(e[+-]?\d+)?|inf(inity)?|nan)$/i;
  return re.test(s) ? {$: "Some", value: f32_round(
    s.replace(/inf\w*/i, "Infinity"))} : {$: "None"};
}

const f32_round = function f32_round(s) {
  const d = Number(s), a = Math.abs(d), f = Math.fround(a), g = 2 * a - Math.min(f, 340282366920938500000000000000000000000);
  if (g === f || Math.fround(g) !== g || g === 1 / 0)
    return Math.sign(d) * f;
  let k = 0;
  while (a * 2 ** k % 1 !== 0)
    k += 1;
  const [, i, r, e] = /(\d*)\.?(\d*)(?:e([+-]?\d+))?$/i.exec(s), n = Number(e ?? 0) - r.length, x = BigInt(i + r) * 2n ** BigInt(k) * 10n ** BigInt(Math.max(n, 0)), y = BigInt(a * 2 ** k) * 10n ** BigInt(Math.max(-n, 0));
  return Math.sign(d) * (x === y || x > y !== g > f ? f : g);
};

const char_new = function char_new(c) {
  return c < 55296 || c >= 57344 && c <= 1114111 ? String.fromCodePoint(c) : String.fromCharCode(56320, c >>> 22, c >>> 11 & 2047, c & 2047);
};

function char_len(s, at = 0) {
  return s[at] === "\uDC00" ? 4 : s.codePointAt(at) > 0xFFFF ? 2 : 1;
}

function char_code(s) {
  return s.length < 4 ? s.codePointAt(0)
    : (s.charCodeAt(1) << 22 | s.charCodeAt(2) << 11 | s.charCodeAt(3)) >>> 0;
}

function string_contains(s, p) {
  // A match starts at a Char, not inside a packed U32 code.
  for (let at = 0; at <= s.length; at += char_len(s, at)) {
    if (s.startsWith(p, at)) {
      return true;
    }
  }
  return false;
}

function str_out(s) {
  return s.replace(/\uDC00[^]{3}/gu, "\uFFFD");
}

function str_in(s) {
  return s.replace(/\p{Cs}/gu, "\uFFFD");
}

// Array
// =====

function array_new(d, v, lgs) {
  if (d > 31 - lgs) {
    throw "bend: an array past the deepest block class 31 (depth + log2 words per cell)";
  }
  return Array(2 ** d).fill(v);
}

function array_node(a, b) {
  if (a.length !== b.length) {
    throw "bend: runtime fail-stop";
  }
  return a.concat(b);
}

function array_rmw(a, i, f) {
  const old = a[i %= a.length];
  a[i] = f(old);
  return tup_new(a, old);
}

// Run
// ===

function run_tail(f, x) {
  return {$: "$JMP", f: f.j?.f === f ? f.j : f, x};
}

function run_clo(j) {
  const f = (x) => run_loop(j(x));
  f.j = j;
  j.f = f;
  return f;
}

function run_loop(r) {
  while (r !== null && typeof r === "object" && r.$ === "$JMP") {
    r = r.f(r.x);
  }
  return r;
}

function run_lib(f, n) {
  return (...a) => a.length < n ? run_lib((...b) => f(...a, ...b), n - a.length)
    : run_loop(f(...a));
}

// Effect
// ======

const $0eff = Object.create(null);
const io_file_append = new Set();

function io_eff(k, run) {
  if (arguments.length > 2) {
    throw new Error("bend: " + k + " takes no need: an effect that waits parks itself");
  }
  if (k in $0eff) {
    throw new Error("bend: two effects register " + k);
  }
  $0eff[k] = run;
}
// Program
// =======

function $caution_exception(_negligent_0, _vulnerable_0) {
  return $Bool_and(_negligent_0, $$Bool_not(_vulnerable_0));
}

function $reimbursable(_found_0) {
  const _vulnerable_0 = _found_0["vulnerable"];
  const _negligent_0 = _found_0["negligent"];
  const _fraud_0 = _found_0["fraud"];
  const _dispute_0 = _found_0["dispute"];
  const _unlawful_0 = _found_0["unlawful"];
  const _late_0 = _found_0["late"];
  const _x_0 = (_unlawful_0 || _late_0);
  const _x_1 = (_dispute_0 || _x_0);
  const _x_2 = $$caution_exception(_negligent_0, _vulnerable_0);
  const _x_3 = (_fraud_0 || _x_1);
  return $Bool_not((_x_2 || _x_3));
}

function $total(_sent_0) {
  if (_sent_0.$ === "Nil") {
    return 0;
  } else {
    const _s_0 = _sent_0["head"];
    const _rest_0 = _sent_0["tail"];
    const _x_0 = $$total(_rest_0);
    return nat_chk(_s_0 + _x_0);
  }
}

function $capped(_maximum_0, _value_0) {
  return (_value_0 < _maximum_0 ? _value_0 : _maximum_0);
}

function $above_maximum(_maximum_0, _value_0) {
  return (_value_0 < _maximum_0 ? 0 : _value_0 - _maximum_0);
}

function $excess_allowed(_vulnerable_0, _maximum_excess_0, _chosen_0) {
  if (_vulnerable_0) {
    return 0;
  } else {
    return (_chosen_0 < _maximum_excess_0 ? _chosen_0 : _maximum_excess_0);
  }
}

function $amount(_vulnerable_0, _maximum_0, _maximum_excess_0, _chosen_0, _value_0) {
  const _x_0 = $$capped(_maximum_0, _value_0);
  const _x_1 = $$excess_allowed(_vulnerable_0, _maximum_excess_0, _chosen_0);
  return (_x_0 < _x_1 ? 0 : _x_0 - _x_1);
}

function $shared(_vulnerable_0, _maximum_0, _maximum_excess_0, _value_0) {
  return $amount(_vulnerable_0, _maximum_0, _maximum_excess_0, _maximum_excess_0, _value_0);
}

function $proportion(_whole_0, _base_0, _value_0, _sent_0) {
  if (_whole_0) {
    return $Nat_div(_base_0, 2);
  } else {
    return $Nat_div(nat_chk(_base_0 * _sent_0), nat_chk(2 * _value_0));
  }
}

function $of_a_claim(_base_0, _v_0, _sent_0) {
  return $proportion($$Nat_is_eq(_sent_0, nat_chk(_v_0 + 1)), _base_0, nat_chk(_v_0 + 1), _sent_0);
}

function $contribution(_base_0, _value_0, _sent_0) {
  if (_value_0 == 0) {
    return 0;
  } else {
    const _v_0 = (_value_0 - 1);
    return $of_a_claim(_base_0, _v_0, _sent_0);
  }
}

function $contributions(_base_0, _value_0, _sent_0) {
  if (_sent_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _s_0 = _sent_0["head"];
    const _rest_0 = _sent_0["tail"];
    return {$: "Con", "head": $$contribution(_base_0, _value_0, _s_0), "tail": $$contributions(_base_0, _value_0, _rest_0)};
  }
}

function $if_reimbursable(_ok_0, _pence_0) {
  if (_ok_0) {
    return _pence_0;
  } else {
    return 0;
  }
}

function $required(_found_0, _maximum_0, _maximum_excess_0, _chosen_0, _sent_0) {
  const _vulnerable_0 = _found_0["vulnerable"];
  const _negligent_0 = _found_0["negligent"];
  const _fraud_0 = _found_0["fraud"];
  const _dispute_0 = _found_0["dispute"];
  const _unlawful_0 = _found_0["unlawful"];
  const _late_0 = _found_0["late"];
  return $if_reimbursable($$reimbursable({$: "Found", "vulnerable": _vulnerable_0, "negligent": _negligent_0, "fraud": _fraud_0, "dispute": _dispute_0, "unlawful": _unlawful_0, "late": _late_0}), $$amount(_vulnerable_0, _maximum_0, _maximum_excess_0, _chosen_0, $$total(_sent_0)));
}

function $excess_taken(_found_0, _maximum_0, _maximum_excess_0, _chosen_0, _sent_0) {
  const _vulnerable_0 = _found_0["vulnerable"];
  const _negligent_0 = _found_0["negligent"];
  const _fraud_0 = _found_0["fraud"];
  const _dispute_0 = _found_0["dispute"];
  const _unlawful_0 = _found_0["unlawful"];
  const _late_0 = _found_0["late"];
  const _x_0 = $$excess_allowed(_vulnerable_0, _maximum_excess_0, _chosen_0);
  const _x_1 = $$capped(_maximum_0, $$total(_sent_0));
  return $if_reimbursable($$reimbursable({$: "Found", "vulnerable": _vulnerable_0, "negligent": _negligent_0, "fraud": _fraud_0, "dispute": _dispute_0, "unlawful": _unlawful_0, "late": _late_0}), (_x_0 < _x_1 ? _x_0 : _x_1));
}

function $over_maximum(_found_0, _maximum_0, _sent_0) {
  return $if_reimbursable($$reimbursable(_found_0), $$above_maximum(_maximum_0, $$total(_sent_0)));
}

function $owed(_found_0, _maximum_0, _maximum_excess_0, _sent_0) {
  const _vulnerable_0 = _found_0["vulnerable"];
  const _negligent_0 = _found_0["negligent"];
  const _fraud_0 = _found_0["fraud"];
  const _dispute_0 = _found_0["dispute"];
  const _unlawful_0 = _found_0["unlawful"];
  const _late_0 = _found_0["late"];
  return $contributions($$if_reimbursable($$reimbursable({$: "Found", "vulnerable": _vulnerable_0, "negligent": _negligent_0, "fraud": _fraud_0, "dispute": _dispute_0, "unlawful": _unlawful_0, "late": _late_0}), $$shared(_vulnerable_0, _maximum_0, _maximum_excess_0, $$total(_sent_0))), $$total(_sent_0), _sent_0);
}

function $borne(_found_0, _maximum_0, _maximum_excess_0, _chosen_0, _sent_0) {
  const _x_0 = $$required(_found_0, _maximum_0, _maximum_excess_0, _chosen_0, _sent_0);
  const _x_1 = $$total($$owed(_found_0, _maximum_0, _maximum_excess_0, _sent_0));
  return (_x_0 < _x_1 ? 0 : _x_0 - _x_1);
}

function $Bool_and(_a_0, _b_0) {
  if (!_a_0) {
    return false;
  } else {
    return _b_0;
  }
}

function $Bool_not(_b_0) {
  if (!_b_0) {
    return true;
  } else {
    return false;
  }
}

function $Nat_div(_a_0, _b_0) {
  return $Pair_fst(nat_divmod(_a_0, _b_0));
}

function $Nat_is_eq(_a_0, _b_0) {
  return $Cmp_is_eq(cmp_new(_a_0, _b_0));
}

function $Pair_fst(_p_0) {
  const _a_0 = _p_0["fst"];
  return _a_0;
}

function $Cmp_is_eq(_c_0) {
  if (_c_0.$ === "EQ") {
    return true;
  } else {
    return false;
  }
}

const $$Bool_not = $Bool_not;
const $$caution_exception = $caution_exception;
const $$total = $total;
const $$capped = $capped;
const $$excess_allowed = $excess_allowed;
const $$Nat_is_eq = $Nat_is_eq;
const $$contribution = $contribution;
const $$contributions = $contributions;
const $$reimbursable = $reimbursable;
const $$amount = $amount;
const $$above_maximum = $above_maximum;
const $$shared = $shared;
const $$if_reimbursable = $if_reimbursable;
const $$required = $required;
const $$owed = $owed;export default {
  "caution_exception": run_lib((a0,a1) => run_loop($caution_exception(a0,a1)), 2),
  "reimbursable": run_lib((a0) => run_loop($reimbursable(a0)), 1),
  "total": run_lib((a0) => run_loop($total(a0)), 1),
  "capped": run_lib((a0,a1) => run_loop($capped(nat_in(a0),nat_in(a1))), 2),
  "above_maximum": run_lib((a0,a1) => run_loop($above_maximum(nat_in(a0),nat_in(a1))), 2),
  "excess_allowed": run_lib((a0,a1,a2) => run_loop($excess_allowed(a0,nat_in(a1),nat_in(a2))), 3),
  "amount": run_lib((a0,a1,a2,a3,a4) => run_loop($amount(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "shared": run_lib((a0,a1,a2,a3) => run_loop($shared(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "proportion": run_lib((a0,a1,a2,a3) => run_loop($proportion(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "of_a_claim": run_lib((a0,a1,a2) => run_loop($of_a_claim(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "contribution": run_lib((a0,a1,a2) => run_loop($contribution(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "contributions": run_lib((a0,a1,a2) => run_loop($contributions(nat_in(a0),nat_in(a1),a2)), 3),
  "if_reimbursable": run_lib((a0,a1) => run_loop($if_reimbursable(a0,nat_in(a1))), 2),
  "required": run_lib((a0,a1,a2,a3,a4) => run_loop($required(a0,nat_in(a1),nat_in(a2),nat_in(a3),a4)), 5),
  "excess_taken": run_lib((a0,a1,a2,a3,a4) => run_loop($excess_taken(a0,nat_in(a1),nat_in(a2),nat_in(a3),a4)), 5),
  "over_maximum": run_lib((a0,a1,a2) => run_loop($over_maximum(a0,nat_in(a1),a2)), 3),
  "owed": run_lib((a0,a1,a2,a3) => run_loop($owed(a0,nat_in(a1),nat_in(a2),a3)), 4),
  "borne": run_lib((a0,a1,a2,a3,a4) => run_loop($borne(a0,nat_in(a1),nat_in(a2),nat_in(a3),a4)), 5),
};
