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
  return c < 55296 ? String.fromCharCode(c) : c >= 57344 && c <= 1114111 ? String.fromCodePoint(c) : String.fromCharCode(56320, c >>> 22, c >>> 11 & 2047, c & 2047);
};

function char_len(s, at = 0) {
  const c = s.codePointAt(at);
  return c === 0xDC00 ? 4 : c > 0xFFFF ? 2 : 1;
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

function array_swap(a, i, v) {
  const old = a[i &= a.length - 1];
  a[i] = v;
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

function $leap(_year_0) {
  const _x_0 = $$Nat_is_eq($$Nat_mod(_year_0, (400 )), 0);
  const _x_1 = $$Bool_and($$Nat_is_eq($$Nat_mod(_year_0, 4), 0), $$Bool_not($$Nat_is_eq($$Nat_mod(_year_0, 100), 0)));
  return (_x_0 || _x_1);
}

function $february(_leap_0) {
  if (_leap_0) {
    return 29;
  } else {
    return 28;
  }
}

function $earlier(_a_0, _b_0) {
  const _year_a_0 = _a_0["year"];
  const _month_a_0 = _a_0["month"];
  const _day_a_0 = _a_0["day"];
  const _year_b_0 = _b_0["year"];
  const _month_b_0 = _b_0["month"];
  const _day_b_0 = _b_0["day"];
  const _x_0 = (_month_a_0 < _month_b_0);
  const _x_1 = $$Bool_and($$Nat_is_eq(_month_a_0, _month_b_0), (_day_a_0 < _day_b_0));
  const _x_2 = (_year_a_0 < _year_b_0);
  const _x_3 = $$Bool_and($$Nat_is_eq(_year_a_0, _year_b_0), (_x_0 || _x_1));
  return (_x_2 || _x_3);
}

function $from_zero(_month_0) {
  if (_month_0 == 0) {
    return 0;
  } else {
    const _earlier_0 = (_month_0 - 1);
    return _earlier_0;
  }
}

function $month_length(_month_0, _leap_0) {
  if (_month_0 == 0) {
    return 31;
  } else if (_month_0 == 1) {
    return $february(_leap_0);
  } else if (_month_0 == 2) {
    return 31;
  } else if (_month_0 == 3) {
    return 30;
  } else if (_month_0 == 4) {
    return 31;
  } else if (_month_0 == 5) {
    return 30;
  } else if (_month_0 == 6) {
    return 31;
  } else if (_month_0 == 7) {
    return 31;
  } else if (_month_0 == 8) {
    return 30;
  } else if (_month_0 == 9) {
    return 31;
  } else if (_month_0 == 10) {
    return 30;
  } else {
    return 31;
  }
}

function $before(_month_0, _leap_0) {
  if (_month_0 == 0) {
    return 0;
  } else {
    const _earlier_0 = (_month_0 - 1);
    const _x_0 = $$month_length(_earlier_0, _leap_0);
    const _x_1 = $$before(_earlier_0, _leap_0);
    return nat_chk(_x_0 + _x_1);
  }
}

function $ordinal(_date_0) {
  const _year_0 = _date_0["year"];
  const _month_0 = _date_0["month"];
  const _day_0 = _date_0["day"];
  const _x_0 = $$before($$from_zero(_month_0), $$leap(_year_0));
  return nat_chk(_day_0 + _x_0);
}

function $year_length(_leap_0) {
  if (_leap_0) {
    return (366 );
  } else {
    return (365 );
  }
}

function $no_later(_a_0, _b_0) {
  return $Bool_not($$earlier(_b_0, _a_0));
}

function $add_months_in(_month_0, _year_0, _day_0) {
  const _x_0 = $$month_length(_month_0, $$leap(_year_0));
  return {$: "Date", "year": _year_0, "month": nat_chk(_month_0 + 1), "day": (_day_0 < _x_0 ? _day_0 : _x_0)};
}

function $add_months_to(_total_0, _year_0, _day_0) {
  const _x_0 = $$Nat_div(_total_0, 12);
  return $add_months_in($$Nat_mod(_total_0, 12), nat_chk(_year_0 + _x_0), _day_0);
}

function $add_months(_d_0, _k_0) {
  const _year_0 = _d_0["year"];
  const _month_0 = _d_0["month"];
  const _day_0 = _d_0["day"];
  const _x_0 = $$from_zero(_month_0);
  return $add_months_to(nat_chk(_x_0 + _k_0), _year_0, _day_0);
}

function $choose(_before_2014_0, _before_2007_0, _before_2024_0) {
  if (_before_2014_0) {
    if (_before_2007_0) {
      return {$: "Outside"};
    } else {
      return {$: "Conred6"};
    }
  } else {
    if (_before_2024_0) {
      return {$: "Conred5"};
    } else {
      return {$: "Outside"};
    }
  }
}

function $scheme_tag(_s_0) {
  if (_s_0.$ === "Outside") {
    return 0;
  } else if (_s_0.$ === "Conred5") {
    return 5;
  } else {
    return 6;
  }
}

function $scheme(_d_0) {
  return $choose($$earlier(_d_0, {$: "Date", "year": (2014 ), "month": 4, "day": 1}), $$earlier(_d_0, {$: "Date", "year": (2007 ), "month": 4, "day": 6}), $$earlier(_d_0, {$: "Date", "year": (2024 ), "month": 11, "day": 2}));
}

function $at($0, $1, $2) {
  for (;;) {
    {
      const _idx_0 = $0;
      const _xs_0 = $1;
      const _dflt_0 = $2;
      if (_idx_0 == 0) {
        if (_xs_0.$ === "Nil") {
          return _dflt_0;
        } else {
          const _h_0 = _xs_0["head"];
          return _h_0;
        }
      } else {
        const _j_0 = (_idx_0 - 1);
        if (_xs_0.$ === "Nil") {
          return _dflt_0;
        } else {
          const _t_1 = _xs_0["tail"];
          $0 = _j_0;
          $1 = _t_1;
          $2 = _dflt_0;
          continue;
        }
      }
    }
  }
}

function $cap5(_year_0) {
  const _x_0 = (2014 );
  return $at((_year_0 < _x_0 ? 0 : _year_0 - _x_0), {$: "Con", "head": 56, "tail": {$: "Con", "head": 60, "tail": {$: "Con", "head": 61, "tail": {$: "Con", "head": 65, "tail": {$: "Con", "head": 68, "tail": {$: "Con", "head": 70, "tail": {$: "Con", "head": 73, "tail": {$: "Con", "head": 75, "tail": {$: "Con", "head": 80, "tail": {$: "Con", "head": 82, "tail": {$: "Con", "head": 82, "tail": {$: "Nil"}}}}}}}}}}}}, 0);
}

function $cap6(_year_0) {
  const _x_0 = (2008 );
  return $at((_year_0 < _x_0 ? 0 : _year_0 - _x_0), {$: "Con", "head": 38, "tail": {$: "Con", "head": 39, "tail": {$: "Con", "head": 43, "tail": {$: "Con", "head": 45, "tail": {$: "Con", "head": 47, "tail": {$: "Con", "head": 51, "tail": {$: "Con", "head": 56, "tail": {$: "Nil"}}}}}}}}, 0);
}

function $ceil_div(_a_0, _m_0) {
  const _x_0 = (_m_0 < 1 ? 0 : _m_0 - 1);
  return $Nat_div(nat_chk(_a_0 + _x_0), _m_0);
}

function $pounds_up(_c_0) {
  return $ceil_div(_c_0, 100);
}

function $thousands(_p_0) {
  return $ceil_div($$pounds_up(_p_0), (1000 ));
}

function $cap6_from(_before_2008_0, _d_0) {
  if (_before_2008_0) {
    return {$: "NoCap"};
  } else {
    const _year_0 = _d_0["year"];
    return {$: "Cap", "thousands": $$cap6(_year_0)};
  }
}

function $cap_value(_c_0) {
  if (_c_0.$ === "NoCap") {
    return 0;
  } else {
    const _k_0 = _c_0["thousands"];
    return _k_0;
  }
}

function $cap_of(_scope_0, _d_0) {
  if (_scope_0.$ === "Outside") {
    return {$: "NoCap"};
  } else if (_scope_0.$ === "Conred5") {
    const _year_0 = _d_0["year"];
    return {$: "Cap", "thousands": $$cap5(_year_0)};
  } else {
    return $cap6_from($$earlier(_d_0, {$: "Date", "year": (2008 ), "month": 4, "day": 6}), _d_0);
  }
}

function $not_regulated(_scope_0, _d_0, _credit_0) {
  if (_scope_0.$ === "Outside") {
    return false;
  } else if (_scope_0.$ === "Conred5") {
    return false;
  } else {
    return $Bool_and($$earlier(_d_0, {$: "Date", "year": (2008 ), "month": 4, "day": 6}), $$Bool_not($$Nat_is_le($$thousands(_credit_0), 25)));
  }
}

function $credit_ok(_adapted_0, _cap_0, _credit_0) {
  if (_adapted_0) {
    return true;
  } else {
    if (_cap_0.$ === "NoCap") {
      return true;
    } else {
      const _k_0 = _cap_0["thousands"];
      return $Nat_is_le($$thousands(_credit_0), _k_0);
    }
  }
}

function $p5(_scope_0, _year_0) {
  if (_scope_0.$ === "Outside") {
    return 0;
  } else if (_scope_0.$ === "Conred5") {
    const _x_0 = (2014 );
    return $at((_year_0 < _x_0 ? 0 : _year_0 - _x_0), {$: "Con", "head": (420 ), "tail": {$: "Con", "head": (426 ), "tail": {$: "Con", "head": (290 ), "tail": {$: "Con", "head": (320 ), "tail": {$: "Con", "head": (292 ), "tail": {$: "Con", "head": (390 ), "tail": {$: "Con", "head": (390 ), "tail": {$: "Con", "head": (310 ), "tail": {$: "Con", "head": (390 ), "tail": {$: "Con", "head": (491 ), "tail": {$: "Con", "head": (390 ), "tail": {$: "Nil"}}}}}}}}}}}}, 0);
  } else {
    const _x_1 = (2007 );
    return $at((_year_0 < _x_1 ? 0 : _year_0 - _x_1), {$: "Con", "head": (690 ), "tail": {$: "Con", "head": (590 ), "tail": {$: "Con", "head": (590 ), "tail": {$: "Con", "head": (566 ), "tail": {$: "Con", "head": (490 ), "tail": {$: "Con", "head": (473 ), "tail": {$: "Con", "head": (480 ), "tail": {$: "Con", "head": (420 ), "tail": {$: "Nil"}}}}}}}}}, 0);
  }
}

function $minimal(_scope_0, _year_0, _apr_0) {
  return $Nat_is_le(_apr_0, $$p5(_scope_0, _year_0));
}

function $de_minimis(_scope_0, _comm_0) {
  if (_scope_0.$ === "Outside") {
    return $Nat_is_le($$pounds_up(_comm_0), 150);
  } else if (_scope_0.$ === "Conred5") {
    return $Nat_is_le($$pounds_up(_comm_0), 150);
  } else {
    return $Nat_is_le($$pounds_up(_comm_0), 120);
  }
}

function $high(_high55_0, _c_0, _tcc_0, _tac_0) {
  if (!_high55_0) {
    return $Bool_and($$Nat_is_le(nat_chk(39 * _tcc_0), nat_chk(100 * _c_0)), $$Nat_is_le(_tac_0, nat_chk(10 * _c_0)));
  } else {
    return $Bool_and($$Nat_is_le(nat_chk(55 * _tcc_0), nat_chk(100 * _c_0)), $$Nat_is_le(nat_chk(26 * _tac_0), nat_chk(100 * _c_0)));
  }
}

function $very_high(_c_0, _tcc_0, _tac_0) {
  const _x_0 = (1000 );
  return $Bool_and($$Nat_is_le(nat_chk(50 * _tcc_0), nat_chk(100 * _c_0)), $$Nat_is_le(nat_chk(225 * _tac_0), nat_chk(_x_0 * _c_0)));
}

function $excluded(_scope_0, _comm_0, _apr_0) {
  const _x_0 = $$de_minimis(_scope_0, _comm_0);
  const _x_1 = $$Nat_is_eq(_apr_0, 0);
  return (_x_0 || _x_1);
}

function $dca_candidate(_excl_0, _dca_0) {
  if (_dca_0.$ === "NoDca") {
    return false;
  } else {
    const _rate_0 = _dca_0["rate"];
    const _lowest_0 = _dca_0["lowest"];
    return $Bool_and($$Bool_not(_excl_0), $$Bool_not($$Nat_is_eq(_rate_0, _lowest_0)));
  }
}

function $relevant(_excl_0, _high_0, _dca_0, _tied_0, _exception_0) {
  return {$: "Rel", "dca": $$dca_candidate(_excl_0, _dca_0), "high": $$Bool_and($$Bool_not(_excl_0), _high_0), "tied": $$Bool_and($$Bool_not(_excl_0), $$Bool_and(_tied_0, $$Bool_not(_exception_0)))};
}

function $undisclosed(_rel_0, _d_dca_0, _d_high_0, _d_tied_0) {
  const _dca_0 = _rel_0["dca"];
  const _high_0 = _rel_0["high"];
  const _tied_0 = _rel_0["tied"];
  return {$: "Rel", "dca": $$Bool_and(_dca_0, $$Bool_not(_d_dca_0)), "high": $$Bool_and(_high_0, $$Bool_not(_d_high_0)), "tied": $$Bool_and(_tied_0, $$Bool_not(_d_tied_0))};
}

function $unfair(_und_0) {
  const _dca_0 = _und_0["dca"];
  const _high_0 = _und_0["high"];
  const _tied_0 = _und_0["tied"];
  const _x_0 = (_high_0 || _tied_0);
  return (_dca_0 || _x_0);
}

function $loss(_unfair_0, _rebut_0, _undisclosed_dca_0) {
  return $Bool_and(_unfair_0, $$Bool_not($$Bool_and(_rebut_0, $$Bool_not(_undisclosed_dca_0))));
}

function $dca_of(_rel_0) {
  const _dca_0 = _rel_0["dca"];
  return _dca_0;
}

function $no_info() {
  return {$: "Info", "high": false, "very": false, "rel": {$: "Rel", "dca": false, "high": false, "tied": false}, "und": {$: "Rel", "dca": false, "high": false, "tied": false}, "unfair": false, "loss": false};
}

function $not_rebutted(_unfair_rebut_0, _und_0) {
  return $Bool_and($$unfair(_und_0), $$Bool_not(_unfair_rebut_0));
}

function $info_from(_high_0, _very_0, _rel_0, _und_0, _unfair_rebut_0, _rebut_0) {
  return {$: "Info", "high": _high_0, "very": _very_0, "rel": _rel_0, "und": _und_0, "unfair": $$not_rebutted(_unfair_rebut_0, _und_0), "loss": $$loss($$not_rebutted(_unfair_rebut_0, _und_0), _rebut_0, $$dca_of(_und_0))};
}

function $info_of(_high_0, _very_0, _rel_0, _d_dca_0, _d_high_0, _d_tied_0, _unfair_rebut_0, _rebut_0) {
  return $info_from(_high_0, _very_0, _rel_0, $$undisclosed(_rel_0, _d_dca_0, _d_high_0, _d_tied_0), _unfair_rebut_0, _rebut_0);
}

function $repayment(_every_0, _und_0, _very_0) {
  const _dca_0 = _und_0["dca"];
  const _high_0 = _und_0["high"];
  const _tied_0 = _und_0["tied"];
  const _x_0 = $$Bool_and(_high_0, $$Bool_and(_very_0, (_tied_0 || _dca_0)));
  return (_every_0 || _x_0);
}

function $rep(_n_0, _v_0, _rest_0) {
  if (_n_0 == 0) {
    return _rest_0;
  } else {
    const _k_0 = (_n_0 - 1);
    return {$: "Con", "head": _v_0, "tail": $$rep(_k_0, _v_0, _rest_0)};
  }
}

function $rates() {
  return {$: "Con", "head": (651 ), "tail": {$: "Con", "head": (568 ), "tail": $$rep(14, (300 ), {$: "Con", "head": (568 ), "tail": {$: "Con", "head": (611 ), "tail": {$: "Con", "head": (525 ), "tail": {$: "Con", "head": (449 ), "tail": {$: "Con", "head": (440 ), "tail": {$: "Con", "head": (460 ), "tail": {$: "Nil"}}}}}}})}};
}

function $rates_eight() {
  return $rep(22, (800 ), {$: "Nil"});
}

function $table(_eight_0) {
  if (_eight_0) {
    return $rates_eight();
  } else {
    return $rates();
  }
}

function $head(_tbl_0) {
  if (_tbl_0.$ === "Nil") {
    return 0;
  } else {
    const _r_0 = _tbl_0["head"];
    return _r_0;
  }
}

function $tail(_tbl_0) {
  if (_tbl_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _rest_0 = _tbl_0["tail"];
    return _rest_0;
  }
}

function $skip($0, $1) {
  for (;;) {
    {
      const _n_0 = $0;
      const _tbl_0 = $1;
      if (_n_0 == 0) {
        return _tbl_0;
      } else {
        const _j_0 = (_n_0 - 1);
        $0 = _j_0;
        $1 = $$tail(_tbl_0);
        continue;
      }
    }
  }
}

function $factor(_leap_0) {
  if (_leap_0) {
    return (365 );
  } else {
    return (366 );
  }
}

function $segment(_rate_0, _days_0, _leap_0) {
  const _x_0 = nat_chk(_rate_0 * _days_0);
  const _x_1 = $$factor(_leap_0);
  return nat_chk(_x_0 * _x_1);
}

function $walk(_steps_0, _tbl_0, _y_0, _os_0, _oe_0) {
  if (_steps_0 == 0) {
    return $segment($$head(_tbl_0), (_oe_0 < _os_0 ? 0 : _oe_0 - _os_0), $$leap(_y_0));
  } else {
    const _k_0 = (_steps_0 - 1);
    const _x_0 = $$year_length($$leap(_y_0));
    const _x_1 = (_x_0 < _os_0 ? 0 : _x_0 - _os_0);
    const _x_2 = $$segment($$head(_tbl_0), nat_chk(_x_1 + 1), $$leap(_y_0));
    const _x_3 = $$walk(_k_0, $$tail(_tbl_0), nat_chk(_y_0 + 1), 1, _oe_0);
    return nat_chk(_x_2 + _x_3);
  }
}

function $between_dates(_tbl_0, _s_0, _e_0) {
  const _ys_0 = _s_0["year"];
  const _ms_0 = _s_0["month"];
  const _ds_0 = _s_0["day"];
  const _ye_0 = _e_0["year"];
  const _me_0 = _e_0["month"];
  const _de_0 = _e_0["day"];
  const _x_0 = (2007 );
  return $walk((_ye_0 < _ys_0 ? 0 : _ye_0 - _ys_0), $$skip((_ys_0 < _x_0 ? 0 : _ys_0 - _x_0), _tbl_0), _ys_0, $$ordinal({$: "Date", "year": _ys_0, "month": _ms_0, "day": _ds_0}), $$ordinal({$: "Date", "year": _ye_0, "month": _me_0, "day": _de_0}));
}

function $between_if(_lt_0, _tbl_0, _s_0, _e_0) {
  if (!_lt_0) {
    return 0;
  } else {
    return $between_dates(_tbl_0, _s_0, _e_0);
  }
}

function $between(_tbl_0, _s_0, _e_0) {
  return $between_if($$earlier(_s_0, _e_0), _tbl_0, _s_0, _e_0);
}

function $over_payments(_n_0, _tbl_0, _first_0, _r_0) {
  if (_n_0 == 0) {
    return 0;
  } else {
    const _j_0 = (_n_0 - 1);
    const _x_0 = $$between(_tbl_0, $$add_months(_first_0, _j_0), _r_0);
    const _x_1 = $$over_payments(_j_0, _tbl_0, _first_0, _r_0);
    return nat_chk(_x_0 + _x_1);
  }
}

function $kk_pred() {
  const _x_0 = $$factor(false);
  const _x_1 = $$factor(true);
  const _x_2 = nat_chk(100 * 100);
  const _x_3 = nat_chk(_x_0 * _x_1);
  const _x_4 = nat_chk(_x_2 * _x_3);
  return (_x_4 < 1 ? 0 : _x_4 - 1);
}

function $base() {
  return nat_chk(64 * 64);
}

function $dd() {
  const _x_0 = (1000 );
  const _x_1 = nat_chk(12 * _x_0);
  const _x_2 = nat_chk(100 * 100);
  return nat_chk(_x_1 * _x_2);
}

function $cfg() {
  return {$: "Cfg", "steps": 48, "kp": $$kk_pred(), "d": $$dd(), "b": $$base(), "bits": 34};
}

function $left_over(_steps_0, _base_0, _sent_0, _divisor_0) {
  if (_steps_0 == 0) {
    return $Nat_mod(nat_chk(_base_0 * _sent_0), _divisor_0);
  } else {
    const _fewer_0 = (_steps_0 - 1);
    const _x_0 = $$left_over(_fewer_0, $$Nat_div(_base_0, 2), _sent_0, _divisor_0);
    const _x_1 = $$Nat_mod(_base_0, 2);
    const _x_2 = nat_chk(_x_0 * 2);
    const _x_3 = nat_chk(_x_1 * _sent_0);
    return $Nat_mod(nat_chk(_x_2 + _x_3), _divisor_0);
  }
}

function $times_over(_steps_0, _base_0, _sent_0, _divisor_0) {
  if (_steps_0 == 0) {
    return $Nat_div(nat_chk(_base_0 * _sent_0), _divisor_0);
  } else {
    const _fewer_0 = (_steps_0 - 1);
    const _x_0 = $$times_over(_fewer_0, $$Nat_div(_base_0, 2), _sent_0, _divisor_0);
    const _x_1 = $$left_over(_fewer_0, $$Nat_div(_base_0, 2), _sent_0, _divisor_0);
    const _x_2 = $$Nat_mod(_base_0, 2);
    const _x_3 = nat_chk(_x_1 * 2);
    const _x_4 = nat_chk(_x_2 * _sent_0);
    const _x_5 = nat_chk(_x_0 * 2);
    const _x_6 = $$Nat_div(nat_chk(_x_3 + _x_4), _divisor_0);
    return nat_chk(_x_5 + _x_6);
  }
}

function $bump(_up_0) {
  if (_up_0) {
    return 1;
  } else {
    return 0;
  }
}

function $interest_div(_st_0, _k_0, _p_0, _g_0) {
  const _x_0 = $$times_over(_st_0, _p_0, nat_chk(2 * _g_0), nat_chk(_k_0 + _k_0));
  const _x_1 = $$bump($$Nat_is_le(_k_0, $$left_over(_st_0, _p_0, nat_chk(2 * _g_0), nat_chk(_k_0 + _k_0))));
  return nat_chk(_x_0 + _x_1);
}

function $interest(_cf_0, _p_0, _g_0) {
  const _steps_0 = _cf_0["steps"];
  const _kp_0 = _cf_0["kp"];
  return $interest_div(_steps_0, nat_chk(_kp_0 + 1), _p_0, _g_0);
}

function $spill(_fuel_0, _c_0, _b_0) {
  if (_fuel_0 == 0) {
    return {$: "Nil"};
  } else {
    const _f_0 = (_fuel_0 - 1);
    if (_c_0 == 0) {
      return {$: "Nil"};
    } else {
      return {$: "Con", "head": $$Nat_mod(_c_0, _b_0), "tail": $$spill(_f_0, $$Nat_div(_c_0, _b_0), _b_0)};
    }
  }
}

function $muladd(_a_0, _m_0, _e_0, _c_0, _b_0) {
  if (_a_0.$ === "Nil") {
    if (_e_0.$ === "Nil") {
      return $spill(_c_0, _c_0, _b_0);
    } else {
      const _y_0 = _e_0["head"];
      const _ys_0 = _e_0["tail"];
      const _t_0 = nat_chk(_y_0 + _c_0);
      return {$: "Con", "head": $$Nat_mod(_t_0, _b_0), "tail": $$muladd({$: "Nil"}, _m_0, _ys_0, $$Nat_div(_t_0, _b_0), _b_0)};
    }
  } else {
    const _x_0 = _a_0["head"];
    const _xs_0 = _a_0["tail"];
    if (_e_0.$ === "Nil") {
      const _x_1 = nat_chk(_x_0 * _m_0);
      const _t_1 = nat_chk(_x_1 + _c_0);
      return {$: "Con", "head": $$Nat_mod(_t_1, _b_0), "tail": $$muladd(_xs_0, _m_0, {$: "Nil"}, $$Nat_div(_t_1, _b_0), _b_0)};
    } else {
      const _y_1 = _e_0["head"];
      const _ys_1 = _e_0["tail"];
      const _x_2 = nat_chk(_x_0 * _m_0);
      const _x_3 = nat_chk(_x_2 + _y_1);
      const _t_2 = nat_chk(_x_3 + _c_0);
      return {$: "Con", "head": $$Nat_mod(_t_2, _b_0), "tail": $$muladd(_xs_0, _m_0, _ys_1, $$Nat_div(_t_2, _b_0), _b_0)};
    }
  }
}

function $fin(_t_0, _x_0, _y_0) {
  if (_t_0.$ === "LT") {
    return {$: "LT"};
  } else if (_t_0.$ === "EQ") {
    return cmp_new(_x_0, _y_0);
  } else {
    return {$: "GT"};
  }
}

function $cmp(_a_0, _b_0) {
  if (_a_0.$ === "Nil") {
    if (_b_0.$ === "Nil") {
      return {$: "EQ"};
    } else {
      const _y_0 = _b_0["head"];
      const _ys_0 = _b_0["tail"];
      return $fin($$cmp({$: "Nil"}, _ys_0), 0, _y_0);
    }
  } else {
    const _x_0 = _a_0["head"];
    const _xs_0 = _a_0["tail"];
    if (_b_0.$ === "Nil") {
      return $fin($$cmp(_xs_0, {$: "Nil"}), _x_0, 0);
    } else {
      const _y_1 = _b_0["head"];
      const _ys_1 = _b_0["tail"];
      return $fin($$cmp(_xs_0, _ys_1), _x_0, _y_1);
    }
  }
}

function $no_more(_a_0, _b_0) {
  return $Cmp_is_le($$cmp(_a_0, _b_0));
}

function $powers_step(_pw_0, _q_0, _d_0, _b_0) {
  const _power_0 = _pw_0["power"];
  const _sum_0 = _pw_0["sum"];
  return {$: "Pw", "power": $$muladd(_power_0, _q_0, {$: "Nil"}, 0, _b_0), "sum": $$muladd(_sum_0, _d_0, _power_0, 0, _b_0)};
}

function $powers(_n_0, _q_0, _d_0, _b_0) {
  if (_n_0 == 0) {
    return {$: "Pw", "power": {$: "Con", "head": 1, "tail": {$: "Nil"}}, "sum": {$: "Nil"}};
  } else {
    const _j_0 = (_n_0 - 1);
    return $powers_step($$powers(_j_0, _q_0, _d_0, _b_0), _q_0, _d_0, _b_0);
  }
}

function $pow2(_k_0) {
  if (_k_0 == 0) {
    return 1;
  } else {
    const _j_0 = (_k_0 - 1);
    const _x_0 = $$pow2(_j_0);
    return nat_chk(2 * _x_0);
  }
}

function $pick(_up_0, _m0_0, _m1_0) {
  if (_up_0) {
    return _m1_0;
  } else {
    return _m0_0;
  }
}

function $next_m(_m_0, _j_0, _s_0, _n_0, _b_0) {
  const _x_0 = $$pow2(_j_0);
  const _x_1 = nat_chk(_m_0 + _x_0);
  const _x_2 = $$pow2(_j_0);
  return $pick($$no_more($$muladd(_s_0, nat_chk(2 * _x_1), {$: "Nil"}, 0, _b_0), _n_0), _m_0, nat_chk(_m_0 + _x_2));
}

function $quotient($0, $1, $2, $3, $4) {
  for (;;) {
    {
      const _k_0 = $0;
      const _m_0 = $1;
      const _s_0 = $2;
      const _n_0 = $3;
      const _b_0 = $4;
      if (_k_0 == 0) {
        return _m_0;
      } else {
        const _j_0 = (_k_0 - 1);
        $0 = _j_0;
        $1 = $$next_m(_m_0, _j_0, _s_0, _n_0, _b_0);
        $2 = _s_0;
        $3 = _n_0;
        $4 = _b_0;
        continue;
      }
    }
  }
}

function $payment_from(_bits_0, _p_0, _power_0, _s_0, _b_0) {
  return $quotient(_bits_0, 0, _s_0, $$muladd(_power_0, nat_chk(2 * _p_0), _s_0, 0, _b_0), _b_0);
}

function $payment_of(_bits_0, _p_0, _pw_0, _d_0, _b_0) {
  const _power_0 = _pw_0["power"];
  const _sum_0 = _pw_0["sum"];
  return $payment_from(_bits_0, _p_0, _power_0, $$muladd(_sum_0, _d_0, {$: "Nil"}, 0, _b_0), _b_0);
}

function $payment(_cf_0, _p_0, _x_0, _n_0) {
  const _d_0 = _cf_0["d"];
  const _b_0 = _cf_0["b"];
  const _bits_0 = _cf_0["bits"];
  return $payment_of(_bits_0, _p_0, $$powers(_n_0, nat_chk(_d_0 + _x_0), _d_0, _b_0), _d_0, _b_0);
}

function $window(_lo_0, _hi_0, _v_0) {
  if (!_lo_0) {
    return {$: "Nope"};
  } else {
    if (!_hi_0) {
      return {$: "Nope"};
    } else {
      return {$: "Has", "value": _v_0};
    }
  }
}

function $table11(_year_0) {
  const _x_0 = (2017 );
  return $window($$Nat_is_le((2017 ), _year_0), $$Nat_is_le(_year_0, (2020 )), $$at((_year_0 < _x_0 ? 0 : _year_0 - _x_0), {$: "Con", "head": (758 ), "tail": {$: "Con", "head": (807 ), "tail": {$: "Con", "head": (852 ), "tail": {$: "Con", "head": (889 ), "tail": {$: "Nil"}}}}}, 0));
}

function $mult_flat(_by_year_0, _v_0) {
  if (!_by_year_0) {
    return {$: "Has", "value": _v_0};
  } else {
    return {$: "Nope"};
  }
}

function $mult(_scope_0, _by_year_0, _year_0) {
  if (_scope_0.$ === "Outside") {
    return $mult_flat(_by_year_0, (830 ));
  } else if (_scope_0.$ === "Conred5") {
    if (!_by_year_0) {
      return {$: "Has", "value": (830 )};
    } else {
      return $table11(_year_0);
    }
  } else {
    return $mult_flat(_by_year_0, (790 ));
  }
}

function $adjusted(_dca_0, _apr_0, _m_0) {
  if (_dca_0.$ === "NoDca") {
    return nat_chk(_apr_0 * _m_0);
  } else {
    const _lowest_0 = _dca_0["lowest"];
    const _x_0 = (1000 );
    const _x_1 = nat_chk(_apr_0 * _m_0);
    const _x_2 = nat_chk(_x_0 * _lowest_0);
    return (_x_1 > _x_2 ? _x_1 : _x_2);
  }
}

function $cap3_from(_cf_0, _x_0, _g_ac_0) {
  const _x_1 = $$interest(_cf_0, _x_0, _g_ac_0);
  return {$: "Has", "value": nat_chk(_x_0 + _x_1)};
}

function $cap3_of(_cf_0, _paid_0, _tac_0, _g_ac_0) {
  if (_paid_0.$ === "Nope") {
    return {$: "Nope"};
  } else {
    const _t_0 = _paid_0["value"];
    return $cap3_from(_cf_0, (_t_0 < _tac_0 ? 0 : _t_0 - _tac_0), _g_ac_0);
  }
}

function $crr_from(_comm_0, _i_0) {
  return nat_chk(_comm_0 + _i_0);
}

function $crr_amount(_cf_0, _comm_0, _g_ac_0) {
  return $crr_from(_comm_0, $$interest(_cf_0, _comm_0, _g_ac_0));
}

function $lessen(_m_0, _cap3_0) {
  if (_cap3_0.$ === "Nope") {
    return _m_0;
  } else {
    const _x_0 = _cap3_0["value"];
    return (_m_0 < _x_0 ? _m_0 : _x_0);
  }
}

function $shortfall_from(_n_0, _diff_0, _i_0) {
  const _x_0 = nat_chk(_n_0 * _diff_0);
  return nat_chk(_x_0 + _i_0);
}

function $shortfall(_cf_0, _n_0, _diff_0, _g_all_0) {
  return $shortfall_from(_n_0, _diff_0, $$interest(_cf_0, _diff_0, _g_all_0));
}

function $figures_final(_a_0, _b_0, _d_0, _h_0, _cap1_0, _cap2_0, _cap3_0) {
  const _x_0 = (_cap1_0 < _cap2_0 ? _cap1_0 : _cap2_0);
  return {$: "HyFig", "a": _a_0, "b": _b_0, "d": _d_0, "h": _h_0, "cap1": _cap1_0, "cap2": _cap2_0, "cap3": _cap3_0, "fig": $$lessen((_h_0 < _x_0 ? _h_0 : _x_0), _cap3_0)};
}

function $figures_from(_a_0, _b_0, _d_0, _cap2_0, _c_0, _cap3_0) {
  const _x_0 = nat_chk(_c_0 + _d_0);
  const _x_1 = nat_chk(9 * _c_0);
  return $figures_final(_a_0, _b_0, _d_0, $$Nat_div(nat_chk(_x_0 + 1), 2), $$Nat_div(nat_chk(_x_1 + 5), 10), _cap2_0, _cap3_0);
}

function $figures(_cf_0, _a_0, _b_0, _e_0, _n_0, _c_0, _g_all_0, _cap3_0) {
  return $figures_from(_a_0, _b_0, $$shortfall(_cf_0, _n_0, (_a_0 < _b_0 ? 0 : _a_0 - _b_0), _g_all_0), $$shortfall(_cf_0, _n_0, (_a_0 < _e_0 ? 0 : _a_0 - _e_0), _g_all_0), _c_0, _cap3_0);
}

function $hybrid(_cf_0, _minimal_0, _mo_0, _scope_0, _year_0, _dca_0, _apr_0, _p_0, _n_0, _c_0, _g_all_0, _cap3_0) {
  if (_minimal_0) {
    return {$: "HyMin"};
  } else {
    if (_mo_0.$ === "Nope") {
      return {$: "HyNo11"};
    } else {
      const _m_0 = _mo_0["value"];
      const _x_0 = (1000 );
      const _x_1 = $$p5(_scope_0, _year_0);
      const _x_2 = (1000 );
      return $figures(_cf_0, $$payment(_cf_0, _p_0, nat_chk(_apr_0 * _x_0), _n_0), $$payment(_cf_0, _p_0, $$adjusted(_dca_0, _apr_0, _m_0), _n_0), $$payment(_cf_0, _p_0, nat_chk(_x_1 * _x_2), _n_0), _n_0, _c_0, _g_all_0, _cap3_0);
    }
  }
}

function $nc_from(_not_reg_0, _no_comm_0, _over_0) {
  if (_not_reg_0) {
    return {$: "NcNotRegulated"};
  } else {
    if (_no_comm_0) {
      return {$: "NcNoCommission"};
    } else {
      if (_over_0) {
        return {$: "NcAboveLimit"};
      } else {
        return {$: "NcNone"};
      }
    }
  }
}

function $nc_of(_scope_0, _not_reg_0, _no_comm_0, _over_0) {
  if (_scope_0.$ === "Outside") {
    return {$: "NcOutside"};
  } else if (_scope_0.$ === "Conred5") {
    return $nc_from(_not_reg_0, _no_comm_0, _over_0);
  } else {
    return $nc_from(_not_reg_0, _no_comm_0, _over_0);
  }
}

function $fig_of(_hy_0) {
  if (_hy_0.$ === "HyNone") {
    return 0;
  } else if (_hy_0.$ === "HyMin") {
    return 0;
  } else if (_hy_0.$ === "HyNo11") {
    return 0;
  } else {
    const _fig_0 = _hy_0["fig"];
    return _fig_0;
  }
}

function $res_of(_a_0) {
  const _res_0 = _a_0["res"];
  return _res_0;
}

function $hy_result(_hy_0) {
  if (_hy_0.$ === "HyNone") {
    return {$: "Pay", "pence": 0};
  } else if (_hy_0.$ === "HyMin") {
    return {$: "Pay", "pence": 0};
  } else if (_hy_0.$ === "HyNo11") {
    return {$: "NoFig", "why": {$: "Table11"}};
  } else {
    const _fig_0 = _hy_0["fig"];
    return {$: "Pay", "pence": _fig_0};
  }
}

function $after_f(_crr_0, _scope_0, _info_0, _c_0, _hy_0) {
  if (_crr_0) {
    return {$: "Ans", "scope": _scope_0, "scase": true, "nc": {$: "NcNone"}, "info": _info_0, "remedy": {$: "CommissionRepayment"}, "c": {$: "Has", "value": _c_0}, "hy": {$: "HyNone"}, "res": {$: "Pay", "pence": _c_0}};
  } else {
    return {$: "Ans", "scope": _scope_0, "scase": true, "nc": {$: "NcNone"}, "info": _info_0, "remedy": {$: "Hybrid"}, "c": {$: "Has", "value": _c_0}, "hy": _hy_0, "res": $$hy_result(_hy_0)};
  }
}

function $after_e(_loss_0, _scope_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0) {
  if (!_loss_0) {
    return {$: "Ans", "scope": _scope_0, "scase": true, "nc": {$: "NcNone"}, "info": _info_0, "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "Pay", "pence": 0}};
  } else {
    if (_redq_0) {
      return {$: "Ans", "scope": _scope_0, "scase": true, "nc": {$: "NcNone"}, "info": _info_0, "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "NoFig", "why": {$: "RedressRules"}}};
    } else {
      return $after_f(_crr_0, _scope_0, _info_0, _c_0, _hy_0);
    }
  }
}

function $after_d(_scope_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0) {
  const _high_0 = _info_0["high"];
  const _very_0 = _info_0["very"];
  const _rel_0 = _info_0["rel"];
  const _und_0 = _info_0["und"];
  const _unfair_0 = _info_0["unfair"];
  const _loss_0 = _info_0["loss"];
  return $after_e(_loss_0, _scope_0, _redq_0, {$: "Info", "high": _high_0, "very": _very_0, "rel": _rel_0, "und": _und_0, "unfair": _unfair_0, "loss": _loss_0}, _crr_0, _c_0, _hy_0);
}

function $after_c(_scope_0, _liabq_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0) {
  if (_liabq_0) {
    return {$: "Ans", "scope": _scope_0, "scase": true, "nc": {$: "NcNone"}, "info": $$no_info(), "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "NoFig", "why": {$: "Liability"}}};
  } else {
    return $after_d(_scope_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0);
  }
}

function $after_b(_scope_0, _nc_0, _liabq_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0) {
  if (_nc_0.$ === "NcOutside") {
    return {$: "Ans", "scope": _scope_0, "scase": false, "nc": {$: "NcOutside"}, "info": $$no_info(), "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "Pay", "pence": 0}};
  } else if (_nc_0.$ === "NcNoCommission") {
    return {$: "Ans", "scope": _scope_0, "scase": false, "nc": {$: "NcNoCommission"}, "info": $$no_info(), "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "Pay", "pence": 0}};
  } else if (_nc_0.$ === "NcAboveLimit") {
    return {$: "Ans", "scope": _scope_0, "scase": false, "nc": {$: "NcAboveLimit"}, "info": $$no_info(), "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "Pay", "pence": 0}};
  } else if (_nc_0.$ === "NcNotRegulated") {
    return {$: "Ans", "scope": _scope_0, "scase": false, "nc": {$: "NcNotRegulated"}, "info": $$no_info(), "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "Pay", "pence": 0}};
  } else {
    return $after_c(_scope_0, _liabq_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0);
  }
}

function $core(_scope_0, _nc_0, _s1q_0, _liabq_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0) {
  if (_scope_0.$ === "Outside") {
    return {$: "Ans", "scope": {$: "Outside"}, "scase": false, "nc": _nc_0, "info": $$no_info(), "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "Pay", "pence": 0}};
  } else if (_scope_0.$ === "Conred6") {
    if (_s1q_0) {
      return {$: "Ans", "scope": {$: "Conred6"}, "scase": false, "nc": {$: "NcNone"}, "info": $$no_info(), "remedy": {$: "NoRemedy"}, "c": {$: "Nope"}, "hy": {$: "HyNone"}, "res": {$: "NoFig", "why": {$: "Scheme1"}}};
    } else {
      return $after_b({$: "Conred6"}, _nc_0, _liabq_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0);
    }
  } else {
    return $after_b({$: "Conred5"}, _nc_0, _liabq_0, _redq_0, _info_0, _crr_0, _c_0, _hy_0);
  }
}

function $year_of(_d_0) {
  const _year_0 = _d_0["year"];
  return _year_0;
}

function $crr_flag(_scope_0, _year_0, _apr_0, _every_0, _und_0, _very_0) {
  return $repayment(_every_0, _und_0, _very_0);
}

function $assess_final(_cf_0, _scope_0, _agree_0, _first_0, _n_0, _credit_0, _tcc_0, _comm_0, _apr_0, _dca_0, _paid_0, _redr_0, _s1q_0, _liabq_0, _redq_0, _by_year_0, _tbl_0, _nc_0, _info_0, _crr_0, _g_ac_0) {
  return $core(_scope_0, _nc_0, _s1q_0, _liabq_0, _redq_0, _info_0, _crr_0, $$crr_amount(_cf_0, _comm_0, _g_ac_0), $$hybrid(_cf_0, $$minimal(_scope_0, $$year_of(_agree_0), _apr_0), $$mult(_scope_0, _by_year_0, $$year_of(_agree_0)), _scope_0, $$year_of(_agree_0), _dca_0, _apr_0, _credit_0, _n_0, $$crr_amount(_cf_0, _comm_0, _g_ac_0), $$over_payments(_n_0, _tbl_0, _first_0, _redr_0), $$cap3_of(_cf_0, _paid_0, _credit_0, _g_ac_0)));
}

function $assess_figures(_cf_0, _scope_0, _agree_0, _first_0, _n_0, _credit_0, _tcc_0, _comm_0, _apr_0, _dca_0, _paid_0, _redr_0, _s1q_0, _liabq_0, _redq_0, _by_year_0, _eight_0, _nc_0, _info_0, _crr_0) {
  return $assess_final(_cf_0, _scope_0, _agree_0, _first_0, _n_0, _credit_0, _tcc_0, _comm_0, _apr_0, _dca_0, _paid_0, _redr_0, _s1q_0, _liabq_0, _redq_0, _by_year_0, $$table(_eight_0), _nc_0, _info_0, _crr_0, $$between($$table(_eight_0), _agree_0, _redr_0));
}

function $assess_info(_cf_0, _scope_0, _agree_0, _first_0, _n_0, _credit_0, _tcc_0, _comm_0, _apr_0, _dca_0, _paid_0, _redr_0, _s1q_0, _liabq_0, _redq_0, _every_0, _by_year_0, _eight_0, _nc_0, _info_0) {
  const _high_0 = _info_0["high"];
  const _very_0 = _info_0["very"];
  const _rel_0 = _info_0["rel"];
  const _und_0 = _info_0["und"];
  const _unfair_0 = _info_0["unfair"];
  const _loss_0 = _info_0["loss"];
  return $assess_figures(_cf_0, _scope_0, _agree_0, _first_0, _n_0, _credit_0, _tcc_0, _comm_0, _apr_0, _dca_0, _paid_0, _redr_0, _s1q_0, _liabq_0, _redq_0, _by_year_0, _eight_0, _nc_0, {$: "Info", "high": _high_0, "very": _very_0, "rel": _rel_0, "und": _und_0, "unfair": _unfair_0, "loss": _loss_0}, $$crr_flag(_scope_0, $$year_of(_agree_0), _apr_0, _every_0, _und_0, _very_0));
}

function $assess_with(_cf_0, _scope_0, _agree_0, _first_0, _n_0, _credit_0, _tcc_0, _comm_0, _apr_0, _dca_0, _tied_0, _exc_0, _adapted_0, _d_dca_0, _d_high_0, _d_tied_0, _unfair_rebut_0, _rebut_0, _paid_0, _redr_0, _s1q_0, _liabq_0, _redq_0, _high55_0, _every_0, _by_year_0, _eight_0) {
  return $assess_info(_cf_0, _scope_0, _agree_0, _first_0, _n_0, _credit_0, _tcc_0, _comm_0, _apr_0, _dca_0, _paid_0, _redr_0, _s1q_0, _liabq_0, _redq_0, _every_0, _by_year_0, _eight_0, $$nc_of(_scope_0, $$not_regulated(_scope_0, _agree_0, _credit_0), $$Nat_is_eq(_comm_0, 0), $$Bool_not($$credit_ok(_adapted_0, $$cap_of(_scope_0, _agree_0), _credit_0))), $$info_of($$high(_high55_0, _comm_0, _tcc_0, _credit_0), $$very_high(_comm_0, _tcc_0, _credit_0), $$relevant($$excluded(_scope_0, _comm_0, _apr_0), $$high(_high55_0, _comm_0, _tcc_0, _credit_0), _dca_0, _tied_0, _exc_0), _d_dca_0, _d_high_0, _d_tied_0, _unfair_rebut_0, _rebut_0));
}

function $assess_cf(_cf_0, _facts_0, _rd_0) {
  const _agree_0 = _facts_0["agree"];
  const _first_0 = _facts_0["first"];
  const _n_0 = _facts_0["n"];
  const _credit_0 = _facts_0["credit"];
  const _tcc_0 = _facts_0["tcc"];
  const _comm_0 = _facts_0["comm"];
  const _apr_0 = _facts_0["apr"];
  const _dca_0 = _facts_0["dca"];
  const _tied_0 = _facts_0["tied"];
  const _exc_0 = _facts_0["exc"];
  const _adapted_0 = _facts_0["adapted"];
  const _d_dca_0 = _facts_0["d_dca"];
  const _d_high_0 = _facts_0["d_high"];
  const _d_tied_0 = _facts_0["d_tied"];
  const _unfair_rebut_0 = _facts_0["unfair_rebut"];
  const _rebut_0 = _facts_0["rebut"];
  const _paid_0 = _facts_0["paid"];
  const _redr_0 = _facts_0["redress"];
  const _s1q_0 = _rd_0["s1q"];
  const _liabq_0 = _rd_0["liabq"];
  const _redq_0 = _rd_0["redq"];
  const _high55_0 = _rd_0["high55"];
  const _every_0 = _rd_0["every"];
  const _by_year_0 = _rd_0["by_year"];
  const _eight_0 = _rd_0["eight"];
  return $assess_with(_cf_0, $$scheme(_agree_0), _agree_0, _first_0, _n_0, _credit_0, _tcc_0, _comm_0, _apr_0, _dca_0, _tied_0, _exc_0, _adapted_0, _d_dca_0, _d_high_0, _d_tied_0, _unfair_rebut_0, _rebut_0, _paid_0, _redr_0, _s1q_0, _liabq_0, _redq_0, _high55_0, _every_0, _by_year_0, _eight_0);
}

function $assess(_facts_0, _rd_0) {
  return $assess_cf($$cfg(), _facts_0, _rd_0);
}

function $million() {
  const _x_0 = (1000 );
  const _x_1 = (1000 );
  return nat_chk(_x_0 * _x_1);
}

function $ten_million() {
  const _x_0 = $$million();
  return nat_chk(10 * _x_0);
}

function $billion() {
  const _x_0 = (1000 );
  const _x_1 = $$million();
  return nat_chk(_x_0 * _x_1);
}

function $signed(_x_0, _y_0) {
  return {$: "Signed", "up": (_x_0 < _y_0 ? 0 : _x_0 - _y_0), "down": (_y_0 < _x_0 ? 0 : _y_0 - _x_0)};
}

function $signed_sub(_a_0, _b_0) {
  const _au_0 = _a_0["up"];
  const _ad_0 = _a_0["down"];
  const _bu_0 = _b_0["up"];
  const _bd_0 = _b_0["down"];
  return $signed(nat_chk(_au_0 + _bd_0), nat_chk(_ad_0 + _bu_0));
}

function $next_digit(_qr_0, _bit_0, _sent_0, _dv_0) {
  const _quot_0 = _qr_0["quot"];
  const _rem_0 = _qr_0["rem"];
  const _x_0 = nat_chk(_rem_0 * 2);
  const _x_1 = nat_chk(_bit_0 * _sent_0);
  const _t_0 = nat_chk(_x_0 + _x_1);
  const _x_2 = nat_chk(_quot_0 * 2);
  const _x_3 = $$Nat_div(_t_0, _dv_0);
  return {$: "Qr", "quot": nat_chk(_x_2 + _x_3), "rem": $$Nat_mod(_t_0, _dv_0)};
}

function $both(_steps_0, _base_0, _sent_0, _dv_0) {
  if (_steps_0 == 0) {
    return {$: "Qr", "quot": $$Nat_div(nat_chk(_base_0 * _sent_0), _dv_0), "rem": $$Nat_mod(nat_chk(_base_0 * _sent_0), _dv_0)};
  } else {
    const _fewer_0 = (_steps_0 - 1);
    return $next_digit($$both(_fewer_0, $$Nat_div(_base_0, 2), _sent_0, _dv_0), $$Nat_mod(_base_0, 2), _sent_0, _dv_0);
  }
}

function $add_qr(_c_0, _qr_0, _dv_0) {
  const _whole_0 = _c_0["whole"];
  const _left_0 = _c_0["left"];
  const _quot_0 = _qr_0["quot"];
  const _rem_0 = _qr_0["rem"];
  const _t_0 = nat_chk(_left_0 + _rem_0);
  const _x_0 = $$Nat_div(_t_0, _dv_0);
  const _x_1 = nat_chk(_quot_0 + _x_0);
  return {$: "Carry", "whole": nat_chk(_whole_0 + _x_1), "left": $$Nat_mod(_t_0, _dv_0)};
}

function $gather(_st_0, _dv_0, _c_0, _p_0, _g_0) {
  return $add_qr(_c_0, $$both(_st_0, _p_0, nat_chk(2 * _g_0), _dv_0), _dv_0);
}

function $short(_floor_nil_0, _paid_0, _other_0) {
  if (_floor_nil_0) {
    return 0;
  } else {
    return (_other_0 < _paid_0 ? 0 : _other_0 - _paid_0);
  }
}

function $nothing() {
  return {$: "Tally", "up": 0, "down": 0, "int_up": {$: "Carry", "whole": 0, "left": 0}, "int_down": {$: "Carry", "whole": 0, "left": 0}};
}

function $tally_add(_st_0, _dv_0, _t_0, _up_0, _down_0, _g_0) {
  const _tu_0 = _t_0["up"];
  const _td_0 = _t_0["down"];
  const _iu_0 = _t_0["int_up"];
  const _id_0 = _t_0["int_down"];
  return {$: "Tally", "up": nat_chk(_tu_0 + _up_0), "down": nat_chk(_td_0 + _down_0), "int_up": $$gather(_st_0, _dv_0, _iu_0, _up_0, _g_0), "int_down": $$gather(_st_0, _dv_0, _id_0, _down_0, _g_0)};
}

function $tally_of($0, $1, $2, $3, $4, $5, $6) {
  for (;;) {
    {
      const _st_0 = $0;
      const _dv_0 = $1;
      const _tbl_0 = $2;
      const _redr_0 = $3;
      const _floor_nil_0 = $4;
      const _gaps_0 = $5;
      const _t_0 = $6;
      if (_gaps_0.$ === "Nil") {
        return _t_0;
      } else {
        const _t_1 = _gaps_0["head"];
        const _date_0 = _t_1["date"];
        const _paid_0 = _t_1["paid"];
        const _other_0 = _t_1["other"];
        const _rest_0 = _gaps_0["tail"];
        $0 = _st_0;
        $1 = _dv_0;
        $2 = _tbl_0;
        $3 = _redr_0;
        $4 = _floor_nil_0;
        $5 = _rest_0;
        $6 = $$tally_add(_st_0, _dv_0, _t_0, (_paid_0 < _other_0 ? 0 : _paid_0 - _other_0), $$short(_floor_nil_0, _paid_0, _other_0), $$between(_tbl_0, _date_0, _redr_0));
        continue;
      }
    }
  }
}

function $round_pair(_ge_0, _k_0, _wu_0, _lu_0, _wd_0, _ld_0) {
  if (_ge_0) {
    const _x_0 = $$bump($$Nat_is_le(_k_0, (_lu_0 < _ld_0 ? 0 : _lu_0 - _ld_0)));
    return $signed(nat_chk(_wu_0 + _x_0), _wd_0);
  } else {
    const _x_1 = $$bump($$Nat_is_le((_ld_0 < _lu_0 ? 0 : _ld_0 - _lu_0), _k_0));
    return $signed(nat_chk(_wu_0 + _x_1), nat_chk(_wd_0 + 1));
  }
}

function $rounded_net(_k_0, _up_0, _down_0) {
  const _wu_0 = _up_0["whole"];
  const _lu_0 = _up_0["left"];
  const _wd_0 = _down_0["whole"];
  const _ld_0 = _down_0["left"];
  return $round_pair($$Nat_is_le(_ld_0, _lu_0), _k_0, _wu_0, _lu_0, _wd_0, _ld_0);
}

function $int_of(_k_0, _t_0) {
  const _iu_0 = _t_0["int_up"];
  const _id_0 = _t_0["int_down"];
  return $rounded_net(_k_0, _iu_0, _id_0);
}

function $diff_of(_t_0) {
  const _up_0 = _t_0["up"];
  const _down_0 = _t_0["down"];
  return $signed(_up_0, _down_0);
}

function $net_up(_up_0, _down_0, _i_0) {
  const _iu_0 = _i_0["up"];
  const _id_0 = _i_0["down"];
  const _x_0 = nat_chk(_up_0 + _iu_0);
  const _x_1 = nat_chk(_down_0 + _id_0);
  return (_x_0 < _x_1 ? 0 : _x_0 - _x_1);
}

function $net_of(_k_0, _t_0) {
  const _up_0 = _t_0["up"];
  const _down_0 = _t_0["down"];
  const _iu_0 = _t_0["int_up"];
  const _id_0 = _t_0["int_down"];
  return $net_up(_up_0, _down_0, $$rounded_net(_k_0, _iu_0, _id_0));
}

function $against_adjusted(_lines_0) {
  if (_lines_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _lines_0["head"];
    const _date_0 = _t_0["date"];
    const _paid_0 = _t_0["paid"];
    const _adjusted_0 = _t_0["adjusted"];
    const _rest_0 = _lines_0["tail"];
    return {$: "Con", "head": {$: "Gap", "date": _date_0, "paid": _paid_0, "other": _adjusted_0}, "tail": $$against_adjusted(_rest_0)};
  }
}

function $against_low(_lines_0) {
  if (_lines_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _lines_0["head"];
    const _date_0 = _t_0["date"];
    const _paid_0 = _t_0["paid"];
    const _low_0 = _t_0["low"];
    const _rest_0 = _lines_0["tail"];
    return {$: "Con", "head": {$: "Gap", "date": _date_0, "paid": _paid_0, "other": _low_0}, "tail": $$against_low(_rest_0)};
  }
}

function $figs(_st_0, _k_0, _tbl_0, _redr_0, _floor_nil_0, _lines_0, _ta_0, _tl_0) {
  if (_lines_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _lines_0["head"];
    const _date_0 = _t_0["date"];
    const _paid_0 = _t_0["paid"];
    const _adjusted_0 = _t_0["adjusted"];
    const _low_0 = _t_0["low"];
    const _rest_0 = _lines_0["tail"];
    const _na_0 = $$tally_add(_st_0, nat_chk(_k_0 + _k_0), _ta_0, (_paid_0 < _adjusted_0 ? 0 : _paid_0 - _adjusted_0), $$short(_floor_nil_0, _paid_0, _adjusted_0), $$between(_tbl_0, _date_0, _redr_0));
    const _nl_0 = $$tally_add(_st_0, nat_chk(_k_0 + _k_0), _tl_0, (_paid_0 < _low_0 ? 0 : _paid_0 - _low_0), $$short(_floor_nil_0, _paid_0, _low_0), $$between(_tbl_0, _date_0, _redr_0));
    return {$: "Con", "head": {$: "Fig", "date": _date_0, "paid": _paid_0, "adjusted": _adjusted_0, "diff": $$signed((_paid_0 < _adjusted_0 ? 0 : _paid_0 - _adjusted_0), $$short(_floor_nil_0, _paid_0, _adjusted_0)), "interest": $$signed_sub($$int_of(_k_0, _na_0), $$int_of(_k_0, _ta_0)), "low": _low_0, "cap_diff": $$signed((_paid_0 < _low_0 ? 0 : _paid_0 - _low_0), $$short(_floor_nil_0, _paid_0, _low_0)), "cap_interest": $$signed_sub($$int_of(_k_0, _nl_0), $$int_of(_k_0, _tl_0))}, "tail": $$figs(_st_0, _k_0, _tbl_0, _redr_0, _floor_nil_0, _rest_0, _na_0, _nl_0)};
  }
}

function $fee_of(_st_0) {
  const _fee_0 = _st_0["fee"];
  return _fee_0;
}

function $value_of(_o_0) {
  if (_o_0.$ === "Nope") {
    return 0;
  } else {
    const _v_0 = _o_0["value"];
    return _v_0;
  }
}

function $known(_o_0) {
  if (_o_0.$ === "Nope") {
    return false;
  } else {
    return true;
  }
}

function $was_paid(_p_0) {
  if (_p_0.$ === "Unpaid") {
    return false;
  } else {
    return true;
  }
}

function $paid_pence(_p_0) {
  if (_p_0.$ === "Unpaid") {
    return 0;
  } else {
    const _pence_0 = _p_0["pence"];
    return _pence_0;
  }
}

function $join(_xs_0, _ys_0) {
  if (_xs_0.$ === "Nil") {
    return _ys_0;
  } else {
    const _x_0 = _xs_0["head"];
    const _rest_0 = _xs_0["tail"];
    return {$: "Con", "head": _x_0, "tail": $$join(_rest_0, _ys_0)};
  }
}

function $many(_rows_0) {
  if (_rows_0.$ === "Nil") {
    return 0;
  } else {
    const _rest_0 = _rows_0["tail"];
    return nat_chk($$many(_rest_0) + 1);
  }
}

function $keep_row(_on_0, _row_0, _rest_0) {
  if (_on_0) {
    return {$: "Con", "head": _row_0, "tail": _rest_0};
  } else {
    return _rest_0;
  }
}

function $up_to(_s_0, _rows_0) {
  if (_rows_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _rows_0["head"];
    const _due_0 = _t_0["due"];
    const _pence_0 = _t_0["pence"];
    const _fixed_0 = _t_0["fixed"];
    const _paid_0 = _t_0["paid"];
    const _gb_0 = _t_0["given_b"];
    const _ge_0 = _t_0["given_e"];
    const _rest_0 = _rows_0["tail"];
    return $keep_row($$no_later(_due_0, _s_0), {$: "Row", "due": _due_0, "pence": _pence_0, "fixed": _fixed_0, "paid": _paid_0, "given_b": _gb_0, "given_e": _ge_0}, $$up_to(_s_0, _rest_0));
  }
}

function $formula_rows(_fuel_0, _k_0, _first_0, _a_0, _b_0, _e_0) {
  if (_fuel_0 == 0) {
    return {$: "Nil"};
  } else {
    const _f_0 = (_fuel_0 - 1);
    return {$: "Con", "head": {$: "Row", "due": $$add_months(_first_0, _k_0), "pence": _a_0, "fixed": 0, "paid": {$: "Unpaid"}, "given_b": _b_0, "given_e": _e_0}, "tail": $$formula_rows(_f_0, nat_chk(_k_0 + 1), _first_0, _a_0, _b_0, _e_0)};
  }
}

function $reworked(_given_0, _pence_0, _fixed_0, _level_0, _own_0) {
  if (_given_0) {
    return _own_0;
  } else {
    const _x_0 = $$pick((_fixed_0 < _pence_0), 0, _level_0);
    return nat_chk(_x_0 + _fixed_0);
  }
}

function $contract_line(_given_0, _row_0, _rb_0, _re_0) {
  const _due_0 = _row_0["due"];
  const _pence_0 = _row_0["pence"];
  const _fixed_0 = _row_0["fixed"];
  const _gb_0 = _row_0["given_b"];
  const _ge_0 = _row_0["given_e"];
  return {$: "Line", "date": _due_0, "paid": _pence_0, "adjusted": $$reworked(_given_0, _pence_0, _fixed_0, _rb_0, _gb_0), "low": $$reworked(_given_0, _pence_0, _fixed_0, _re_0, _ge_0)};
}

function $actual_line(_paid_0, _due_0, _pence_0, _ab_0, _ae_0) {
  if (_paid_0.$ === "Unpaid") {
    return {$: "Line", "date": _due_0, "paid": _pence_0, "adjusted": (_ab_0 < _pence_0 ? _ab_0 : _pence_0), "low": _ae_0};
  } else {
    const _date_0 = _paid_0["date"];
    const _got_0 = _paid_0["pence"];
    return {$: "Line", "date": _date_0, "paid": _got_0, "adjusted": (_ab_0 < _got_0 ? _ab_0 : _got_0), "low": _ae_0};
  }
}

function $option_line(_actual_0, _given_0, _row_0, _rb_0, _re_0) {
  if (!_actual_0) {
    return $contract_line(_given_0, _row_0, _rb_0, _re_0);
  } else {
    const _due_0 = _row_0["due"];
    const _pence_0 = _row_0["pence"];
    const _fixed_0 = _row_0["fixed"];
    const _paid_0 = _row_0["paid"];
    const _gb_0 = _row_0["given_b"];
    const _ge_0 = _row_0["given_e"];
    return $actual_line(_paid_0, _due_0, _pence_0, $$reworked(_given_0, _pence_0, _fixed_0, _rb_0, _gb_0), $$reworked(_given_0, _pence_0, _fixed_0, _re_0, _ge_0));
  }
}

function $schedule_lines(_actual_0, _given_0, _rows_0, _rb_0, _re_0) {
  if (_rows_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _row_0 = _rows_0["head"];
    const _rest_0 = _rows_0["tail"];
    return {$: "Con", "head": $$option_line(_actual_0, _given_0, _row_0, _rb_0, _re_0), "tail": $$schedule_lines(_actual_0, _given_0, _rest_0, _rb_0, _re_0)};
  }
}

function $part_line(_alone_0, _date_0, _sum_0) {
  if (!_alone_0) {
    return {$: "Line", "date": _date_0, "paid": _sum_0, "adjusted": _sum_0, "low": _sum_0};
  } else {
    return {$: "Line", "date": _date_0, "paid": _sum_0, "adjusted": 0, "low": 0};
  }
}

function $keep_line(_on_0, _line_0, _rest_0) {
  if (_on_0) {
    return {$: "Con", "head": _line_0, "tail": _rest_0};
  } else {
    return _rest_0;
  }
}

function $parts_before(_d_0, _alone_0, _settles_0) {
  if (_settles_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _settles_0["head"];
    const _date_0 = _t_0["date"];
    const _full_0 = _t_0["full"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _settles_0["tail"];
    return $keep_line($$Bool_and($$Bool_not(_full_0), $$earlier(_date_0, _d_0)), $$part_line(_alone_0, _date_0, $$value_of(_paid_0)), $$parts_before(_d_0, _alone_0, _rest_0));
  }
}

function $keep_settle(_on_0, _settle_0, _rest_0) {
  if (_on_0) {
    return {$: "Con", "head": _settle_0, "tail": _rest_0};
  } else {
    return _rest_0;
  }
}

function $settles_from(_d_0, _settles_0) {
  if (_settles_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _settles_0["head"];
    const _date_0 = _t_0["date"];
    const _full_0 = _t_0["full"];
    const _paid_0 = _t_0["paid"];
    const _paid_on_0 = _t_0["paid_on"];
    const _rest_0 = _settles_0["tail"];
    return $keep_settle($$Bool_not($$earlier(_date_0, _d_0)), {$: "Settle", "date": _date_0, "full": _full_0, "paid": _paid_0, "paid_on": _paid_on_0}, $$settles_from(_d_0, _rest_0));
  }
}

function $all_parts(_alone_0, _settles_0) {
  if (_settles_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _settles_0["head"];
    const _date_0 = _t_0["date"];
    const _full_0 = _t_0["full"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _settles_0["tail"];
    return $keep_line($$Bool_not(_full_0), $$part_line(_alone_0, _date_0, $$value_of(_paid_0)), $$all_parts(_alone_0, _rest_0));
  }
}

function $due_of(_row_0) {
  const _due_0 = _row_0["due"];
  return _due_0;
}

function $merged(_actual_0, _given_0, _alone_0, _rows_0, _settles_0, _rb_0, _re_0) {
  if (_rows_0.$ === "Nil") {
    return $all_parts(_alone_0, _settles_0);
  } else {
    const _row_0 = _rows_0["head"];
    const _rest_0 = _rows_0["tail"];
    return $join($$parts_before($$due_of(_row_0), _alone_0, _settles_0), {$: "Con", "head": $$option_line(_actual_0, _given_0, _row_0, _rb_0, _re_0), "tail": $$merged(_actual_0, _given_0, _alone_0, _rest_0, $$settles_from($$due_of(_row_0), _settles_0), _rb_0, _re_0)});
  }
}

function $list_if(_on_0, _xs_0) {
  if (_on_0) {
    return _xs_0;
  } else {
    return {$: "Nil"};
  }
}

function $bank_step(_bk_0, _q_0, _d_0, _turns_0, _fixed_0, _b_0) {
  const _power_0 = _bk_0["power"];
  const _dpow_0 = _bk_0["dpow"];
  const _ones_0 = _bk_0["ones"];
  const _held_0 = _bk_0["held"];
  const _next_0 = $$muladd(_dpow_0, _d_0, {$: "Nil"}, 0, _b_0);
  return {$: "Bank", "power": $$muladd(_power_0, _q_0, {$: "Nil"}, 0, _b_0), "dpow": _next_0, "ones": $$muladd(_ones_0, _q_0, $$list_if(_turns_0, _next_0), 0, _b_0), "held": $$muladd(_held_0, _q_0, $$muladd(_next_0, _fixed_0, {$: "Nil"}, 0, _b_0), 0, _b_0)};
}

function $bank($0, $1, $2, $3, $4) {
  for (;;) {
    {
      const _rows_0 = $0;
      const _bk_0 = $1;
      const _q_0 = $2;
      const _d_0 = $3;
      const _b_0 = $4;
      if (_rows_0.$ === "Nil") {
        return _bk_0;
      } else {
        const _t_0 = _rows_0["head"];
        const _pence_0 = _t_0["pence"];
        const _fixed_0 = _t_0["fixed"];
        const _rest_0 = _rows_0["tail"];
        $0 = _rest_0;
        $1 = $$bank_step(_bk_0, _q_0, _d_0, (_fixed_0 < _pence_0), _fixed_0, _b_0);
        $2 = _q_0;
        $3 = _d_0;
        $4 = _b_0;
        continue;
      }
    }
  }
}

function $months_of(_lead_0) {
  const _months_0 = _lead_0["months"];
  return _months_0;
}

function $over_of(_lead_0) {
  const _over_0 = _lead_0["over"];
  return _over_0;
}

function $whole_only(_lead_0) {
  const _months_0 = _lead_0["months"];
  const _over_0 = _lead_0["over"];
  return $Bool_and($$Nat_is_eq(_over_0, 0), $$Nat_is_le(1, _months_0));
}

function $empty_of(_lead_0) {
  const _x_0 = $$months_of(_lead_0);
  const _x_1 = $$pick($$whole_only(_lead_0), 0, 1);
  return (_x_0 < _x_1 ? 0 : _x_0 - _x_1);
}

function $bank_empty($0, $1, $2, $3, $4) {
  for (;;) {
    {
      const _n_0 = $0;
      const _bk_0 = $1;
      const _q_0 = $2;
      const _d_0 = $3;
      const _b_0 = $4;
      if (_n_0 == 0) {
        return _bk_0;
      } else {
        const _j_0 = (_n_0 - 1);
        $0 = _j_0;
        $1 = $$bank_step(_bk_0, _q_0, _d_0, false, 0, _b_0);
        $2 = _q_0;
        $3 = _d_0;
        $4 = _b_0;
        continue;
      }
    }
  }
}

function $bank_first(_rows_0, _bk_0, _fq_0, _fd_0, _q_0, _d_0, _b_0) {
  if (_rows_0.$ === "Nil") {
    return _bk_0;
  } else {
    const _t_0 = _rows_0["head"];
    const _pence_0 = _t_0["pence"];
    const _fixed_0 = _t_0["fixed"];
    const _rest_0 = _rows_0["tail"];
    return $bank(_rest_0, $$bank_step(_bk_0, _fq_0, _fd_0, (_fixed_0 < _pence_0), _fixed_0, _b_0), _q_0, _d_0, _b_0);
  }
}

function $next_over(_m_0, _j_0, _s_0, _f_0, _n_0, _b_0) {
  const _x_0 = $$pow2(_j_0);
  const _x_1 = nat_chk(_m_0 + _x_0);
  const _x_2 = $$pow2(_j_0);
  return $pick($$no_more($$muladd(_s_0, nat_chk(2 * _x_1), _f_0, 0, _b_0), _n_0), _m_0, nat_chk(_m_0 + _x_2));
}

function $over_quotient($0, $1, $2, $3, $4, $5) {
  for (;;) {
    {
      const _k_0 = $0;
      const _m_0 = $1;
      const _s_0 = $2;
      const _f_0 = $3;
      const _n_0 = $4;
      const _b_0 = $5;
      if (_k_0 == 0) {
        return _m_0;
      } else {
        const _j_0 = (_k_0 - 1);
        $0 = _j_0;
        $1 = $$next_over(_m_0, _j_0, _s_0, _f_0, _n_0, _b_0);
        $2 = _s_0;
        $3 = _f_0;
        $4 = _n_0;
        $5 = _b_0;
        continue;
      }
    }
  }
}

function $search_if(_too_big_0, _bits_0, _s_0, _f_0, _n_0, _b_0) {
  if (_too_big_0) {
    return {$: "Nope"};
  } else {
    return {$: "Has", "value": $$over_quotient(_bits_0, 0, _s_0, _f_0, _n_0, _b_0)};
  }
}

function $bounded(_s_0, _f_0, _n_0, _bits_0, _b_0) {
  const _x_0 = $$pow2(_bits_0);
  return $search_if($$no_more($$muladd(_s_0, nat_chk(2 * _x_0), _f_0, 0, _b_0), _n_0), _bits_0, _s_0, _f_0, _n_0, _b_0);
}

function $series_one() {
  return {$: "Series", "last": {$: "Con", "head": 1, "tail": {$: "Nil"}}, "den": {$: "Con", "head": 1, "tail": {$: "Nil"}}, "up": {$: "Con", "head": 1, "tail": {$: "Nil"}}, "down": {$: "Nil"}};
}

function $series_step(_st_0, _x_0, _d_0, _a_0, _m_0, _off_0, _b_0) {
  const _last_0 = _st_0["last"];
  const _den_0 = _st_0["den"];
  const _up_0 = _st_0["up"];
  const _down_0 = _st_0["down"];
  const _next_0 = $$muladd($$muladd(_last_0, _x_0, {$: "Nil"}, 0, _b_0), _a_0, {$: "Nil"}, 0, _b_0);
  return {$: "Series", "last": _next_0, "den": $$muladd($$muladd(_den_0, _d_0, {$: "Nil"}, 0, _b_0), _m_0, {$: "Nil"}, 0, _b_0), "up": $$muladd($$muladd(_up_0, _d_0, {$: "Nil"}, 0, _b_0), _m_0, $$list_if($$Bool_not(_off_0), _next_0), 0, _b_0), "down": $$muladd($$muladd(_down_0, _d_0, {$: "Nil"}, 0, _b_0), _m_0, $$list_if(_off_0, _next_0), 0, _b_0)};
}

function $series($0, $1, $2, $3, $4, $5, $6, $7) {
  for (;;) {
    {
      const _fuel_0 = $0;
      const _j_0 = $1;
      const _off_0 = $2;
      const _st_0 = $3;
      const _x_0 = $4;
      const _d_0 = $5;
      const _p_0 = $6;
      const _b_0 = $7;
      if (_fuel_0 == 0) {
        return _st_0;
      } else {
        const _f_0 = (_fuel_0 - 1);
        const _x_1 = (365 );
        const _x_2 = nat_chk(_j_0 * _x_1);
        const _x_3 = nat_chk(_j_0 + 1);
        const _x_4 = (365 );
        $0 = _f_0;
        $1 = nat_chk(_j_0 + 1);
        $2 = $$Bool_not(_off_0);
        $3 = $$series_step(_st_0, _x_0, _d_0, (_x_2 < _p_0 ? 0 : _x_2 - _p_0), nat_chk(_x_3 * _x_4), _off_0, _b_0);
        $4 = _x_0;
        $5 = _d_0;
        $6 = _p_0;
        $7 = _b_0;
        continue;
      }
    }
  }
}

function $series_close(_st_0, _unit_0, _bits_0, _b_0) {
  const _den_0 = _st_0["den"];
  const _up_0 = _st_0["up"];
  const _down_0 = _st_0["down"];
  return $bounded(_den_0, $$muladd(_down_0, nat_chk(2 * _unit_0), {$: "Nil"}, 0, _b_0), $$muladd(_up_0, nat_chk(2 * _unit_0), {$: "Nil"}, 0, _b_0), _bits_0, _b_0);
}

function $day_factor(_x_0, _d_0, _over_0, _unit_0, _bits_0, _b_0) {
  return $value_of($$series_close($$series(11, 1, true, $$series_step($$series_one(), _x_0, _d_0, nat_chk(12 * _over_0), (365 ), false, _b_0), _x_0, _d_0, nat_chk(12 * _over_0), _b_0), _unit_0, _bits_0, _b_0));
}

function $first_q(_whole_0, _x_0, _d_0, _over_0, _unit_0, _bits_0, _b_0) {
  if (_whole_0) {
    return nat_chk(_d_0 + _x_0);
  } else {
    return $day_factor(_x_0, _d_0, _over_0, _unit_0, _bits_0, _b_0);
  }
}

function $first_d(_whole_0, _d_0, _unit_0) {
  if (_whole_0) {
    return _d_0;
  } else {
    return _unit_0;
  }
}

function $level_if(_held_fits_0, _bits_0, _p_0, _power_0, _ones_0, _held_0, _b_0) {
  if (!_held_fits_0) {
    return {$: "Nope"};
  } else {
    return $bounded(_ones_0, $$muladd(_held_0, 2, {$: "Nil"}, 0, _b_0), $$muladd(_power_0, nat_chk(2 * _p_0), _ones_0, 0, _b_0), _bits_0, _b_0);
  }
}

function $level_from(_bk_0, _bits_0, _p_0, _b_0) {
  const _power_0 = _bk_0["power"];
  const _ones_0 = _bk_0["ones"];
  const _held_0 = _bk_0["held"];
  return $level_if($$no_more(_held_0, $$muladd(_power_0, _p_0, {$: "Nil"}, 0, _b_0)), _bits_0, _p_0, _power_0, _ones_0, _held_0, _b_0);
}

function $level_at(_cf_0, _p_0, _x_0, _d_0, _unit_0, _lead_0, _rows_0) {
  const _b_0 = _cf_0["b"];
  const _bits_0 = _cf_0["bits"];
  return $level_from($$bank_first(_rows_0, $$bank_empty($$empty_of(_lead_0), {$: "Bank", "power": {$: "Con", "head": 1, "tail": {$: "Nil"}}, "dpow": {$: "Con", "head": 1, "tail": {$: "Nil"}}, "ones": {$: "Nil"}, "held": {$: "Nil"}}, nat_chk(_d_0 + _x_0), _d_0, _b_0), $$first_q($$whole_only(_lead_0), _x_0, _d_0, $$over_of(_lead_0), _unit_0, _bits_0, _b_0), $$first_d($$whole_only(_lead_0), _d_0, _unit_0), nat_chk(_d_0 + _x_0), _d_0, _b_0), _bits_0, _p_0, _b_0);
}

function $pow_big(_n_0, _q_0, _b_0) {
  if (_n_0 == 0) {
    return {$: "Con", "head": 1, "tail": {$: "Nil"}};
  } else {
    const _j_0 = (_n_0 - 1);
    return $muladd($$pow_big(_j_0, _q_0, _b_0), _q_0, {$: "Nil"}, 0, _b_0);
  }
}

function $rate_fits(_i_0, _x_0, _m_0, _tm_0, _b_0) {
  const _x_1 = nat_chk(2 * _m_0);
  const _x_2 = nat_chk(2 * _i_0);
  const _x_3 = nat_chk(_x_1 + _x_2);
  return $no_more($$muladd($$pow_big(12, (_x_3 < 1 ? 0 : _x_3 - 1), _b_0), _tm_0, {$: "Nil"}, 0, _b_0), $$muladd($$pow_big(12, nat_chk(2 * _m_0), _b_0), nat_chk(_tm_0 + _x_0), {$: "Nil"}, 0, _b_0));
}

function $rate_search($0, $1, $2, $3, $4, $5) {
  for (;;) {
    {
      const _k_0 = $0;
      const _i_0 = $1;
      const _x_0 = $2;
      const _m_0 = $3;
      const _tm_0 = $4;
      const _b_0 = $5;
      if (_k_0 == 0) {
        return _i_0;
      } else {
        const _j_0 = (_k_0 - 1);
        const _x_1 = $$pow2(_j_0);
        const _up_0 = nat_chk(_i_0 + _x_1);
        $0 = _j_0;
        $1 = $$pick($$rate_fits(_up_0, _x_0, _m_0, _tm_0, _b_0), _i_0, _up_0);
        $2 = _x_0;
        $3 = _m_0;
        $4 = _tm_0;
        $5 = _b_0;
        continue;
      }
    }
  }
}

function $month_of(_cf_0) {
  return $million();
}

function $twelfth_of(_cf_0) {
  const _d_0 = _cf_0["d"];
  return _d_0;
}

function $unit_of(_cf_0) {
  return $billion();
}

function $bits_of(_cf_0) {
  const _bits_0 = _cf_0["bits"];
  return _bits_0;
}

function $base_of(_cf_0) {
  const _b_0 = _cf_0["b"];
  return _b_0;
}

function $rate_bits() {
  return 17;
}

function $monthly(_cf_0, _x_0) {
  const _b_0 = _cf_0["b"];
  return $rate_search($$rate_bits(), 0, _x_0, $$million(), $$ten_million(), _b_0);
}

function $level_rework(_twelfth_0, _cf_0, _p_0, _x_0, _lead_0, _rows_0) {
  if (_twelfth_0) {
    return $level_at(_cf_0, _p_0, _x_0, $$twelfth_of(_cf_0), $$unit_of(_cf_0), _lead_0, _rows_0);
  } else {
    return $level_at(_cf_0, _p_0, $$monthly(_cf_0, _x_0), $$month_of(_cf_0), $$unit_of(_cf_0), _lead_0, _rows_0);
  }
}

function $has_turning(_rows_0) {
  if (_rows_0.$ === "Nil") {
    return false;
  } else {
    const _t_0 = _rows_0["head"];
    const _pence_0 = _t_0["pence"];
    const _fixed_0 = _t_0["fixed"];
    const _rest_0 = _rows_0["tail"];
    const _x_0 = (_fixed_0 < _pence_0);
    const _x_1 = $$has_turning(_rest_0);
    return (_x_0 || _x_1);
  }
}

function $first_turning(_rows_0) {
  if (_rows_0.$ === "Nil") {
    return 0;
  } else {
    const _t_0 = _rows_0["head"];
    const _pence_0 = _t_0["pence"];
    const _fixed_0 = _t_0["fixed"];
    const _rest_0 = _rows_0["tail"];
    return $pick((_fixed_0 < _pence_0), $$first_turning(_rest_0), (_pence_0 < _fixed_0 ? 0 : _pence_0 - _fixed_0));
  }
}

function $near(_x_0, _y_0) {
  return $Bool_and($$Nat_is_le((_x_0 < _y_0 ? 0 : _x_0 - _y_0), 100), $$Nat_is_le((_y_0 < _x_0 ? 0 : _y_0 - _x_0), 100));
}

function $level_here(_turns_0, _later_0, _part_0, _c_0, _rest_0) {
  if (!_turns_0) {
    return _rest_0;
  } else {
    if (_later_0) {
      return $Bool_and($$Nat_is_eq(_part_0, _c_0), _rest_0);
    } else {
      return $Bool_and($$near(_part_0, _c_0), _rest_0);
    }
  }
}

function $level_ok(_c_0, _rows_0) {
  if (_rows_0.$ === "Nil") {
    return true;
  } else {
    const _t_0 = _rows_0["head"];
    const _pence_0 = _t_0["pence"];
    const _fixed_0 = _t_0["fixed"];
    const _rest_0 = _rows_0["tail"];
    return $level_here((_fixed_0 < _pence_0), $$has_turning(_rest_0), (_pence_0 < _fixed_0 ? 0 : _pence_0 - _fixed_0), _c_0, $$level_ok(_c_0, _rest_0));
  }
}

function $days_from(_steps_0, _y_0, _os_0, _oe_0) {
  if (_steps_0 == 0) {
    return (_oe_0 < _os_0 ? 0 : _oe_0 - _os_0);
  } else {
    const _k_0 = (_steps_0 - 1);
    const _x_0 = $$year_length($$leap(_y_0));
    const _x_1 = (_x_0 < _os_0 ? 0 : _x_0 - _os_0);
    const _x_2 = $$days_from(_k_0, nat_chk(_y_0 + 1), 0, _oe_0);
    return nat_chk(_x_1 + _x_2);
  }
}

function $days(_s_0, _e_0) {
  const _ys_0 = _s_0["year"];
  const _ms_0 = _s_0["month"];
  const _ds_0 = _s_0["day"];
  const _ye_0 = _e_0["year"];
  const _me_0 = _e_0["month"];
  const _de_0 = _e_0["day"];
  return $days_from((_ye_0 < _ys_0 ? 0 : _ye_0 - _ys_0), _ys_0, $$ordinal({$: "Date", "year": _ys_0, "month": _ms_0, "day": _ds_0}), $$ordinal({$: "Date", "year": _ye_0, "month": _me_0, "day": _de_0}));
}

function $spot_pick(_past_0, _further_0, _here_0) {
  if (_past_0) {
    return _further_0;
  } else {
    return _here_0;
  }
}

function $spot(_rows_0, _u_0, _from_0, _n_0) {
  if (_rows_0.$ === "Nil") {
    return {$: "Spot", "before": _n_0, "from": _from_0, "to": _from_0};
  } else {
    const _t_0 = _rows_0["head"];
    const _due_0 = _t_0["due"];
    const _rest_0 = _rows_0["tail"];
    return $spot_pick($$no_later(_due_0, _u_0), $$spot(_rest_0, _u_0, _due_0, nat_chk(_n_0 + 1)), {$: "Spot", "before": _n_0, "from": _from_0, "to": _due_0});
  }
}

function $spot_days(_sp_0, _u_0) {
  const _from_0 = _sp_0["from"];
  return $days(_from_0, _u_0);
}

function $spot_length(_sp_0) {
  const _from_0 = _sp_0["from"];
  const _to_0 = _sp_0["to"];
  return $days(_from_0, _to_0);
}

function $spot_before(_sp_0) {
  const _before_0 = _sp_0["before"];
  return _before_0;
}

function $times_big($0, $1, $2, $3) {
  for (;;) {
    {
      const _n_0 = $0;
      const _m_0 = $1;
      const _xs_0 = $2;
      const _b_0 = $3;
      if (_n_0 == 0) {
        return _xs_0;
      } else {
        const _j_0 = (_n_0 - 1);
        $0 = _j_0;
        $1 = _m_0;
        $2 = $$muladd(_xs_0, _m_0, {$: "Nil"}, 0, _b_0);
        $3 = _b_0;
        continue;
      }
    }
  }
}

function $factor_fits(_f_0, _e_0, _len_0, _right_0, _m_0, _b_0) {
  return $no_more($$times_big(_e_0, _m_0, $$pow_big(_len_0, _f_0, _b_0), _b_0), _right_0);
}

function $factor_search($0, $1, $2, $3, $4, $5, $6, $7) {
  for (;;) {
    {
      const _k_0 = $0;
      const _delta_0 = $1;
      const _one_0 = $2;
      const _e_0 = $3;
      const _len_0 = $4;
      const _right_0 = $5;
      const _m_0 = $6;
      const _b_0 = $7;
      if (_k_0 == 0) {
        return nat_chk(_one_0 + _delta_0);
      } else {
        const _j_0 = (_k_0 - 1);
        const _x_0 = $$pow2(_j_0);
        const _up_0 = nat_chk(_delta_0 + _x_0);
        $0 = _j_0;
        $1 = $$pick($$factor_fits(nat_chk(_one_0 + _up_0), _e_0, _len_0, _right_0, _m_0, _b_0), _delta_0, _up_0);
        $2 = _one_0;
        $3 = _e_0;
        $4 = _len_0;
        $5 = _right_0;
        $6 = _m_0;
        $7 = _b_0;
        continue;
      }
    }
  }
}

function $part_bits() {
  return 26;
}

function $factor_if(_none_0, _i_0, _e_0, _len_0, _b_0) {
  if (_none_0) {
    return $billion();
  } else {
    const _x_0 = $$million();
    return $factor_search($$part_bits(), 0, $$billion(), _e_0, _len_0, $$times_big(_len_0, $$billion(), $$pow_big(_e_0, nat_chk(_x_0 + _i_0), _b_0), _b_0), $$million(), _b_0);
  }
}

function $part_factor(_i_0, _e_0, _len_0) {
  return $factor_if($$Nat_is_eq(_e_0, 0), _i_0, _e_0, _len_0, $$base());
}

function $paid_column(_lines_0) {
  if (_lines_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _lines_0["head"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _lines_0["tail"];
    return {$: "Con", "head": _paid_0, "tail": $$paid_column(_rest_0)};
  }
}

function $adjusted_column(_lines_0) {
  if (_lines_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _lines_0["head"];
    const _adjusted_0 = _t_0["adjusted"];
    const _rest_0 = _lines_0["tail"];
    return {$: "Con", "head": _adjusted_0, "tail": $$adjusted_column(_rest_0)};
  }
}

function $low_column(_lines_0) {
  if (_lines_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _lines_0["head"];
    const _low_0 = _t_0["low"];
    const _rest_0 = _lines_0["tail"];
    return {$: "Con", "head": _low_0, "tail": $$low_column(_rest_0)};
  }
}

function $months_apart(_a_0, _b_0) {
  const _year_a_0 = _a_0["year"];
  const _month_a_0 = _a_0["month"];
  const _year_b_0 = _b_0["year"];
  const _month_b_0 = _b_0["month"];
  const _x_0 = (_year_b_0 < _year_a_0 ? 0 : _year_b_0 - _year_a_0);
  const _x_1 = nat_chk(_x_0 * 12);
  const _x_2 = nat_chk(_x_1 + _month_b_0);
  return (_x_2 < _month_a_0 ? 0 : _x_2 - _month_a_0);
}

function $lead_back(_agree_0, _date_0, _m_0) {
  const _k_0 = $$pick($$no_later($$add_months(_agree_0, _m_0), _date_0), (_m_0 < 1 ? 0 : _m_0 - 1), _m_0);
  return {$: "Lead", "months": _k_0, "over": $$days($$add_months(_agree_0, _k_0), _date_0)};
}

function $lead_of(_agree_0, _date_0) {
  return $lead_back(_agree_0, _date_0, $$months_apart(_agree_0, _date_0));
}

function $lead_rows(_agree_0, _rows_0) {
  if (_rows_0.$ === "Nil") {
    return {$: "Lead", "months": 1, "over": 0};
  } else {
    const _t_0 = _rows_0["head"];
    const _due_0 = _t_0["due"];
    return $lead_of(_agree_0, _due_0);
  }
}

function $early_factor(_in_month_0, _agree_0, _w_0, _over_0, _i_0, _cf_0) {
  if (_in_month_0) {
    return $part_factor(_i_0, _over_0, $$days($$add_months(_agree_0, _w_0), $$add_months(_agree_0, nat_chk(_w_0 + 1))));
  } else {
    return $day_factor(_i_0, $$month_of(_cf_0), _over_0, $$unit_of(_cf_0), $$bits_of(_cf_0), $$base_of(_cf_0));
  }
}

function $early_place(_gone_0, _agree_0, _months_0, _i_0, _cf_0) {
  const _w_0 = _gone_0["months"];
  const _over_0 = _gone_0["over"];
  return {$: "Place", "steps": _w_0, "factor": $$early_factor((_w_0 < _months_0), _agree_0, _w_0, _over_0, _i_0, _cf_0)};
}

function $place_of(_sp_0, _agree_0, _date_0, _lead_0, _i_0, _cf_0) {
  const _t_0 = _sp_0["before"];
  if (_t_0 == 0) {
    return $early_place($$lead_of(_agree_0, _date_0), _agree_0, $$months_of(_lead_0), _i_0, _cf_0);
  } else {
    const _from_1 = _sp_0["from"];
    const _to_1 = _sp_0["to"];
    const _x_0 = $$empty_of(_lead_0);
    return {$: "Place", "steps": nat_chk(_x_0 + _t_0), "factor": $$part_factor(_i_0, $$days(_from_1, _date_0), $$days(_from_1, _to_1))};
  }
}

function $part_at(_pl_0, _sum_0) {
  const _steps_0 = _pl_0["steps"];
  const _factor_0 = _pl_0["factor"];
  return {$: "Part", "at": _steps_0, "sum": _sum_0, "factor": _factor_0};
}

function $keep_part(_full_0, _part_0, _rest_0) {
  if (_full_0) {
    return _rest_0;
  } else {
    return {$: "Con", "head": _part_0, "tail": _rest_0};
  }
}

function $parts_of(_settles_0, _agree_0, _rows_0, _i_0, _cf_0) {
  if (_settles_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _settles_0["head"];
    const _date_0 = _t_0["date"];
    const _full_0 = _t_0["full"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _settles_0["tail"];
    return $keep_part(_full_0, $$part_at($$place_of($$spot(_rows_0, _date_0, _agree_0, 0), _agree_0, _date_0, $$lead_rows(_agree_0, _rows_0), _i_0, _cf_0), $$value_of(_paid_0)), $$parts_of(_rest_0, _agree_0, _rows_0, _i_0, _cf_0));
  }
}

function $book_part(_on_0, _bk_0, _p_0, _f_0, _unit_0, _b_0) {
  if (!_on_0) {
    return _bk_0;
  } else {
    const _credit_0 = _bk_0["credit"];
    const _paid_0 = _bk_0["paid"];
    const _den_0 = _bk_0["den"];
    return {$: "Books", "credit": $$muladd(_credit_0, _f_0, {$: "Nil"}, 0, _b_0), "paid": $$muladd(_paid_0, _f_0, $$muladd($$muladd(_den_0, _p_0, {$: "Nil"}, 0, _b_0), _unit_0, {$: "Nil"}, 0, _b_0), 0, _b_0), "den": $$muladd(_den_0, _f_0, {$: "Nil"}, 0, _b_0)};
  }
}

function $book_parts($0, $1, $2, $3, $4) {
  for (;;) {
    {
      const _parts_0 = $0;
      const _k_0 = $1;
      const _bk_0 = $2;
      const _unit_0 = $3;
      const _b_0 = $4;
      if (_parts_0.$ === "Nil") {
        return _bk_0;
      } else {
        const _t_0 = _parts_0["head"];
        const _at_0 = _t_0["at"];
        const _sum_0 = _t_0["sum"];
        const _factor_0 = _t_0["factor"];
        const _rest_0 = _parts_0["tail"];
        $0 = _rest_0;
        $1 = _k_0;
        $2 = $$book_part($$Nat_is_eq(_at_0, _k_0), _bk_0, _sum_0, _factor_0, _unit_0, _b_0);
        $3 = _unit_0;
        $4 = _b_0;
        continue;
      }
    }
  }
}

function $book_month(_bk_0, _q_0, _d_0, _h_0, _b_0) {
  const _credit_0 = _bk_0["credit"];
  const _paid_0 = _bk_0["paid"];
  const _den_0 = _bk_0["den"];
  const _next_0 = $$muladd(_den_0, _d_0, {$: "Nil"}, 0, _b_0);
  return {$: "Books", "credit": $$muladd(_credit_0, _q_0, {$: "Nil"}, 0, _b_0), "paid": $$muladd(_paid_0, _q_0, $$muladd(_next_0, _h_0, {$: "Nil"}, 0, _b_0), 0, _b_0), "den": _next_0};
}

function $books($0, $1, $2, $3, $4, $5, $6, $7) {
  for (;;) {
    {
      const _amounts_0 = $0;
      const _parts_0 = $1;
      const _k_0 = $2;
      const _bk_0 = $3;
      const _q_0 = $4;
      const _d_0 = $5;
      const _unit_0 = $6;
      const _b_0 = $7;
      if (_amounts_0.$ === "Nil") {
        return _bk_0;
      } else {
        const _h_0 = _amounts_0["head"];
        const _rest_0 = _amounts_0["tail"];
        $0 = _rest_0;
        $1 = _parts_0;
        $2 = nat_chk(_k_0 + 1);
        $3 = $$book_parts(_parts_0, nat_chk(_k_0 + 1), $$book_month(_bk_0, _q_0, _d_0, _h_0, _b_0), _unit_0, _b_0);
        $4 = _q_0;
        $5 = _d_0;
        $6 = _unit_0;
        $7 = _b_0;
        continue;
      }
    }
  }
}

function $book_empty($0, $1, $2, $3, $4, $5, $6, $7) {
  for (;;) {
    {
      const _n_0 = $0;
      const _parts_0 = $1;
      const _k_0 = $2;
      const _bk_0 = $3;
      const _q_0 = $4;
      const _d_0 = $5;
      const _unit_0 = $6;
      const _b_0 = $7;
      if (_n_0 == 0) {
        return _bk_0;
      } else {
        const _j_0 = (_n_0 - 1);
        $0 = _j_0;
        $1 = _parts_0;
        $2 = nat_chk(_k_0 + 1);
        $3 = $$book_parts(_parts_0, nat_chk(_k_0 + 1), $$book_month(_bk_0, _q_0, _d_0, 0, _b_0), _unit_0, _b_0);
        $4 = _q_0;
        $5 = _d_0;
        $6 = _unit_0;
        $7 = _b_0;
        continue;
      }
    }
  }
}

function $books_first(_amounts_0, _parts_0, _k_0, _bk_0, _fq_0, _fd_0, _q_0, _d_0, _unit_0, _b_0) {
  if (_amounts_0.$ === "Nil") {
    return _bk_0;
  } else {
    const _h_0 = _amounts_0["head"];
    const _rest_0 = _amounts_0["tail"];
    return $books(_rest_0, _parts_0, nat_chk(_k_0 + 1), $$book_parts(_parts_0, nat_chk(_k_0 + 1), $$book_month(_bk_0, _fq_0, _fd_0, _h_0, _b_0), _unit_0, _b_0), _q_0, _d_0, _unit_0, _b_0);
  }
}

function $owed_close(_bk_0, _f_0, _unit_0, _bits_0, _b_0) {
  const _credit_0 = _bk_0["credit"];
  const _paid_0 = _bk_0["paid"];
  const _den_0 = _bk_0["den"];
  const _s_0 = $$muladd(_den_0, _unit_0, {$: "Nil"}, 0, _b_0);
  return $bounded(_s_0, $$muladd(_paid_0, nat_chk(2 * _f_0), {$: "Nil"}, 0, _b_0), $$muladd(_credit_0, nat_chk(2 * _f_0), _s_0, 0, _b_0), _bits_0, _b_0);
}

function $owed_in(_p_0, _q_0, _d_0, _empty_0, _fq_0, _fd_0, _amounts_0, _parts_0, _f_0, _unit_0, _bits_0, _b_0) {
  return $owed_close($$books_first(_amounts_0, _parts_0, _empty_0, $$book_empty(_empty_0, _parts_0, 0, $$book_parts(_parts_0, 0, {$: "Books", "credit": $$muladd({$: "Con", "head": 1, "tail": {$: "Nil"}}, _p_0, {$: "Nil"}, 0, _b_0), "paid": {$: "Nil"}, "den": {$: "Con", "head": 1, "tail": {$: "Nil"}}}, _unit_0, _b_0), _q_0, _d_0, _unit_0, _b_0), _fq_0, _fd_0, _q_0, _d_0, _unit_0, _b_0), _f_0, _unit_0, _bits_0, _b_0);
}

function $any_settle(_settles_0) {
  if (_settles_0.$ === "Nil") {
    return false;
  } else {
    return true;
  }
}

function $any_part(_settles_0) {
  if (_settles_0.$ === "Nil") {
    return false;
  } else {
    const _t_0 = _settles_0["head"];
    const _full_0 = _t_0["full"];
    const _rest_0 = _settles_0["tail"];
    const _x_0 = $$Bool_not(_full_0);
    const _x_1 = $$any_part(_rest_0);
    return (_x_0 || _x_1);
  }
}

function $all_sums(_settles_0) {
  if (_settles_0.$ === "Nil") {
    return true;
  } else {
    const _t_0 = _settles_0["head"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _settles_0["tail"];
    return $Bool_and($$known(_paid_0), $$all_sums(_rest_0));
  }
}

function $any_sum(_settles_0) {
  if (_settles_0.$ === "Nil") {
    return false;
  } else {
    const _t_0 = _settles_0["head"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _settles_0["tail"];
    const _x_0 = $$known(_paid_0);
    const _x_1 = $$any_sum(_rest_0);
    return (_x_0 || _x_1);
  }
}

function $sums(_settles_0) {
  if (_settles_0.$ === "Nil") {
    return 0;
  } else {
    const _t_0 = _settles_0["head"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _settles_0["tail"];
    const _x_0 = $$value_of(_paid_0);
    const _x_1 = $$sums(_rest_0);
    return nat_chk(_x_0 + _x_1);
  }
}

function $full_pick(_full_0, _date_0, _paid_0, _paid_on_0, _rest_0) {
  if (_full_0) {
    return {$: "Full", "date": _date_0, "paid": _paid_0, "paid_on": _paid_on_0};
  } else {
    return _rest_0;
  }
}

function $full_of(_settles_0) {
  if (_settles_0.$ === "Nil") {
    return {$: "NoFull"};
  } else {
    const _t_0 = _settles_0["head"];
    const _date_0 = _t_0["date"];
    const _full_0 = _t_0["full"];
    const _paid_0 = _t_0["paid"];
    const _paid_on_0 = _t_0["paid_on"];
    const _rest_0 = _settles_0["tail"];
    return $full_pick(_full_0, _date_0, _paid_0, _paid_on_0, $$full_of(_rest_0));
  }
}

function $is_full(_f_0) {
  if (_f_0.$ === "NoFull") {
    return false;
  } else {
    return true;
  }
}

function $cut_off(_f_0, _redr_0) {
  if (_f_0.$ === "NoFull") {
    return _redr_0;
  } else {
    const _date_0 = _f_0["date"];
    return _date_0;
  }
}

function $all_paid_to(_cut_0, _rows_0) {
  if (_rows_0.$ === "Nil") {
    return true;
  } else {
    const _t_0 = _rows_0["head"];
    const _due_0 = _t_0["due"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _rows_0["tail"];
    const _x_0 = $$Bool_not($$no_later(_due_0, _cut_0));
    const _x_1 = $$was_paid(_paid_0);
    return $Bool_and((_x_0 || _x_1), $$all_paid_to(_cut_0, _rest_0));
  }
}

function $any_paid(_rows_0) {
  if (_rows_0.$ === "Nil") {
    return false;
  } else {
    const _t_0 = _rows_0["head"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _rows_0["tail"];
    const _x_0 = $$was_paid(_paid_0);
    const _x_1 = $$any_paid(_rest_0);
    return (_x_0 || _x_1);
  }
}

function $paid_total(_rows_0) {
  if (_rows_0.$ === "Nil") {
    return 0;
  } else {
    const _t_0 = _rows_0["head"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _rows_0["tail"];
    const _x_0 = $$paid_pence(_paid_0);
    const _x_1 = $$paid_total(_rest_0);
    return nat_chk(_x_0 + _x_1);
  }
}

function $still_due(_redr_0, _rows_0) {
  if (_rows_0.$ === "Nil") {
    return 0;
  } else {
    const _t_0 = _rows_0["head"];
    const _due_0 = _t_0["due"];
    const _pence_0 = _t_0["pence"];
    const _paid_0 = _t_0["paid"];
    const _rest_0 = _rows_0["tail"];
    const _x_0 = $$pick($$Bool_and($$earlier(_redr_0, _due_0), $$Bool_not($$was_paid(_paid_0))), 0, _pence_0);
    const _x_1 = $$still_due(_redr_0, _rest_0);
    return nat_chk(_x_0 + _x_1);
  }
}

function $option_pick(_contract_0, _actual_0) {
  if (!_contract_0) {
    return 3;
  } else {
    if (_actual_0) {
      return 1;
    } else {
      return 2;
    }
  }
}

function $has_rows(_rows_0) {
  if (_rows_0.$ === "Nil") {
    return false;
  } else {
    return true;
  }
}

function $option_of(_rows_0, _settles_0, _redr_0) {
  return $option_pick($$has_rows(_rows_0), $$Bool_and($$any_settle(_settles_0), $$Bool_and($$all_sums(_settles_0), $$all_paid_to($$cut_off($$full_of(_settles_0), _redr_0), _rows_0))));
}

function $refused(_bad_0) {
  return {$: "Got", "bad": _bad_0, "hy": {$: "HyNone"}, "work": {$: "NoWork"}};
}

function $prep_bad(_bad_0) {
  return {$: "Prep", "bad": _bad_0, "rows": {$: "Nil"}, "given": true, "rb": 0, "re": 0, "monthly": {$: "Nope"}, "other": {$: "Nope"}};
}

function $prep_levels(_b_0, _e_0, _rows_0, _monthly_0) {
  if (_b_0.$ === "Nope") {
    return $prep_bad({$: "BadFixed"});
  } else {
    const _rb_0 = _b_0["value"];
    if (_e_0.$ === "Nope") {
      return $prep_bad({$: "BadFixed"});
    } else {
      const _re_0 = _e_0["value"];
      return {$: "Prep", "bad": {$: "BadNone"}, "rows": _rows_0, "given": false, "rb": _rb_0, "re": _re_0, "monthly": {$: "Has", "value": _monthly_0}, "other": {$: "Has", "value": _rb_0}};
    }
  }
}

function $prep_even(_ok_0, _cf_0, _twelfth_0, _credit_0, _xb_0, _xe_0, _lead_0, _rows_0) {
  if (!_ok_0) {
    return $prep_bad({$: "BadUneven"});
  } else {
    return $prep_levels($$level_rework(_twelfth_0, _cf_0, _credit_0, _xb_0, _lead_0, _rows_0), $$level_rework(_twelfth_0, _cf_0, _credit_0, _xe_0, _lead_0, _rows_0), _rows_0, $$first_turning(_rows_0));
  }
}

function $prep_rows(_given_0, _cf_0, _twelfth_0, _credit_0, _xb_0, _xe_0, _agree_0, _rows_0) {
  if (_given_0) {
    return {$: "Prep", "bad": {$: "BadNone"}, "rows": _rows_0, "given": true, "rb": 0, "re": 0, "monthly": {$: "Nope"}, "other": {$: "Nope"}};
  } else {
    return $prep_even($$Bool_and($$has_turning(_rows_0), $$level_ok($$first_turning(_rows_0), _rows_0)), _cf_0, _twelfth_0, _credit_0, _xb_0, _xe_0, $$lead_rows(_agree_0, _rows_0), _rows_0);
  }
}

function $made_bad(_bad_0) {
  return {$: "Made", "bad": _bad_0, "lines": {$: "Nil"}, "settled": {$: "NoSettled"}};
}

function $period_ok(_sp_0) {
  const _x_0 = $$Nat_is_eq($$spot_before(_sp_0), 0);
  const _x_1 = $$Nat_is_le($$spot_length(_sp_0), 92);
  return (_x_0 || _x_1);
}

function $parts_ok(_settles_0, _agree_0, _rows_0) {
  if (_settles_0.$ === "Nil") {
    return true;
  } else {
    const _t_0 = _settles_0["head"];
    const _date_0 = _t_0["date"];
    const _full_0 = _t_0["full"];
    const _rest_0 = _settles_0["tail"];
    const _x_0 = $$period_ok($$spot(_rows_0, _date_0, _agree_0, 0));
    return $Bool_and((_full_0 || _x_0), $$parts_ok(_rest_0, _agree_0, _rows_0));
  }
}

function $counted_parts(_alone_0, _settles_0, _agree_0, _rows_0, _i_0, _cf_0) {
  if (_alone_0) {
    return {$: "Nil"};
  } else {
    return $parts_of(_settles_0, _agree_0, _rows_0, _i_0, _cf_0);
  }
}

function $balance_with(_pl_0, _lead_0, _credit_0, _i_0, _column_0, _parts_0, _month_0, _unit_0, _bits_0, _b_0) {
  const _steps_0 = _pl_0["steps"];
  const _factor_0 = _pl_0["factor"];
  const _x_0 = $$empty_of(_lead_0);
  return $owed_in(_credit_0, nat_chk(_month_0 + _i_0), _month_0, (_steps_0 < _x_0 ? _steps_0 : _x_0), $$first_q($$whole_only(_lead_0), _i_0, _month_0, $$over_of(_lead_0), _unit_0, _bits_0, _b_0), $$first_d($$whole_only(_lead_0), _month_0, _unit_0), _column_0, _parts_0, _factor_0, _unit_0, _bits_0, _b_0);
}

function $balance_on(_cf_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _i_0, _column_0, _sp_0, _date_0) {
  return $balance_with($$place_of(_sp_0, _agree_0, _date_0, $$lead_rows(_agree_0, _rows_0), _i_0, _cf_0), $$lead_rows(_agree_0, _rows_0), _credit_0, _i_0, _column_0, $$counted_parts(_alone_0, _settles_0, _agree_0, _rows_0, _i_0, _cf_0), $$month_of(_cf_0), $$unit_of(_cf_0), $$bits_of(_cf_0), $$base_of(_cf_0));
}

function $apr_side(_actual_0, _cf_0, _settles_0, _agree_0, _rows_0, _credit_0, _i_0, _column_0, _sp_0, _date_0) {
  if (_actual_0) {
    return {$: "Has", "value": 0};
  } else {
    return $balance_on(_cf_0, true, _settles_0, _agree_0, _rows_0, _credit_0, _i_0, _column_0, _sp_0, _date_0);
  }
}

function $full_line(_actual_0, _date_0, _paid_0, _a_0, _b_0, _e_0) {
  if (_actual_0) {
    const _got_0 = $$value_of(_paid_0);
    return {$: "Line", "date": _date_0, "paid": _got_0, "adjusted": (_b_0 < _got_0 ? _b_0 : _got_0), "low": _e_0};
  } else {
    return {$: "Line", "date": _date_0, "paid": _a_0, "adjusted": _b_0, "low": _e_0};
  }
}

function $full_made(_line_0, _day_0, _body_0, _before_0, _ia_0, _ib_0, _ie_0) {
  const _date_0 = _line_0["date"];
  const _paid_0 = _line_0["paid"];
  const _adjusted_0 = _line_0["adjusted"];
  const _low_0 = _line_0["low"];
  return {$: "Made", "bad": {$: "BadNone"}, "lines": $$join(_body_0, {$: "Con", "head": {$: "Line", "date": _date_0, "paid": _paid_0, "adjusted": _adjusted_0, "low": _low_0}, "tail": {$: "Nil"}}), "settled": {$: "Settled", "date": _day_0, "before": _before_0, "paid": _paid_0, "adjusted": _adjusted_0, "low": _low_0, "rate": _ia_0, "adjusted_rate": _ib_0, "low_rate": _ie_0}};
}

function $full_sides(_a_0, _b_0, _e_0, _actual_0, _date_0, _paid_0, _day_0, _body_0, _before_0, _ia_0, _ib_0, _ie_0) {
  if (_a_0.$ === "Nope") {
    return $made_bad({$: "BadBalance"});
  } else {
    const _av_0 = _a_0["value"];
    if (_b_0.$ === "Nope") {
      return $made_bad({$: "BadBalance"});
    } else {
      const _bv_0 = _b_0["value"];
      if (_e_0.$ === "Nope") {
        return $made_bad({$: "BadBalance"});
      } else {
        const _ev_0 = _e_0["value"];
        return $full_made($$full_line(_actual_0, _date_0, _paid_0, _av_0, _bv_0, _ev_0), _day_0, _body_0, _before_0, _ia_0, _ib_0, _ie_0);
      }
    }
  }
}

function $full_worked(_cf_0, _actual_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _date_0, _paid_0, _paid_on_0, _history_0, _body_0, _before_0, _sp_0, _ia_0, _ib_0, _ie_0) {
  return $full_sides($$apr_side(_actual_0, _cf_0, _settles_0, _agree_0, _rows_0, _credit_0, _ia_0, $$paid_column(_history_0), _sp_0, _date_0), $$balance_on(_cf_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _ib_0, $$adjusted_column(_history_0), _sp_0, _date_0), $$balance_on(_cf_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _ie_0, $$low_column(_history_0), _sp_0, _date_0), _actual_0, _paid_on_0, _paid_0, _date_0, _body_0, _before_0, _ia_0, _ib_0, _ie_0);
}

function $full_if(_ok_0, _cf_0, _sp_0, _actual_0, _given_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _date_0, _paid_0, _paid_on_0, _rb_0, _re_0, _xa_0, _xb_0, _low_0) {
  if (!_ok_0) {
    return $made_bad({$: "BadPeriod"});
  } else {
    const _x_0 = (1000 );
    return $full_worked(_cf_0, _actual_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _date_0, _paid_0, _paid_on_0, $$schedule_lines(_actual_0, _given_0, $$up_to(_date_0, _rows_0), _rb_0, _re_0), $$merged(_actual_0, _given_0, _alone_0, $$up_to(_date_0, _rows_0), _settles_0, _rb_0, _re_0), $$spot_before(_sp_0), _sp_0, $$monthly(_cf_0, _xa_0), $$monthly(_cf_0, _xb_0), $$monthly(_cf_0, nat_chk(_low_0 * _x_0)));
  }
}

function $full_at(_sp_0, _cf_0, _actual_0, _given_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _date_0, _paid_0, _paid_on_0, _rb_0, _re_0, _xa_0, _xb_0, _low_0) {
  const _x_0 = $$parts_ok(_settles_0, _agree_0, _rows_0);
  return $full_if($$Bool_and($$period_ok(_sp_0), (_alone_0 || _x_0)), _cf_0, _sp_0, _actual_0, _given_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _date_0, _paid_0, _paid_on_0, _rb_0, _re_0, _xa_0, _xb_0, _low_0);
}

function $made_from(_full_0, _cf_0, _actual_0, _given_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _rb_0, _re_0, _xa_0, _xb_0, _low_0) {
  if (_full_0.$ === "NoFull") {
    return {$: "Made", "bad": {$: "BadNone"}, "lines": $$merged(_actual_0, _given_0, _alone_0, _rows_0, _settles_0, _rb_0, _re_0), "settled": {$: "NoSettled"}};
  } else {
    const _date_0 = _full_0["date"];
    const _paid_0 = _full_0["paid"];
    const _paid_on_0 = _full_0["paid_on"];
    return $full_at($$spot(_rows_0, _date_0, _agree_0, 0), _cf_0, _actual_0, _given_0, _alone_0, _settles_0, _agree_0, _rows_0, _credit_0, _date_0, _paid_0, _paid_on_0, _rb_0, _re_0, _xa_0, _xb_0, _low_0);
  }
}

function $counted_of(_paid_0, _actual_0, _so_far_0, _redr_0, _rows_0, _settles_0) {
  if (_paid_0.$ === "Has") {
    const _t_0 = _paid_0["value"];
    return {$: "Has", "value": _t_0};
  } else {
    if (!_actual_0) {
      return {$: "Nope"};
    } else {
      const _x_0 = $$paid_total(_rows_0);
      const _x_1 = $$sums(_settles_0);
      const _x_2 = $$is_full($$full_of(_settles_0));
      const _x_3 = nat_chk(_x_0 + _x_1);
      const _x_4 = $$pick((_so_far_0 || _x_2), $$still_due(_redr_0, _rows_0), 0);
      return {$: "Has", "value": nat_chk(_x_3 + _x_4)};
    }
  }
}

function $plus_opt(_more_0, _o_0) {
  if (_o_0.$ === "Nope") {
    return {$: "Nope"};
  } else {
    const _t_0 = _o_0["value"];
    return {$: "Has", "value": nat_chk(_more_0 + _t_0)};
  }
}

function $with_fee(_actual_0, _paid_0, _fee_0, _counted_0) {
  if (!_actual_0) {
    return _counted_0;
  } else {
    if (_paid_0.$ === "Has") {
      return _counted_0;
    } else {
      return $plus_opt(_fee_0, _counted_0);
    }
  }
}

function $total_short(_paid_0, _actual_0, _paid_sum_0) {
  if (_paid_0.$ === "Nope") {
    return false;
  } else {
    const _t_0 = _paid_0["value"];
    return $Bool_and(_actual_0, (_t_0 < _paid_sum_0));
  }
}

function $working_rows(_show_0, _st_0, _k_0, _tbl_0, _redr_0, _floor_nil_0, _lines_0) {
  if (!_show_0) {
    return {$: "Nil"};
  } else {
    return $figs(_st_0, _k_0, _tbl_0, _redr_0, _floor_nil_0, _lines_0, $$nothing(), $$nothing());
  }
}

function $tallied(_k_0, _ta_0, _tl_0, _rows_0, _monthly_0, _other_0, _c_0, _cf_0, _counted_0, _credit_0, _g_ac_0, _xb_0, _low_0, _settled_0) {
  return {$: "Got", "bad": {$: "BadNone"}, "hy": $$figures_from($$value_of(_monthly_0), $$value_of(_other_0), $$net_of(_k_0, _ta_0), $$net_of(_k_0, _tl_0), _c_0, $$cap3_of(_cf_0, _counted_0, _credit_0, _g_ac_0)), "work": {$: "Work", "monthly": _monthly_0, "other": _other_0, "rows": _rows_0, "diff": $$diff_of(_ta_0), "interest": $$int_of(_k_0, _ta_0), "cap_diff": $$diff_of(_tl_0), "cap_interest": $$int_of(_k_0, _tl_0), "adjusted_apr": _xb_0, "low_apr": _low_0, "settled": _settled_0, "counted": _counted_0}};
}

function $summed(_short_total_0, _cf_0, _floor_nil_0, _show_0, _tbl_0, _redr_0, _lines_0, _monthly_0, _other_0, _c_0, _counted_0, _credit_0, _g_ac_0, _xb_0, _low_0, _settled_0) {
  if (_short_total_0) {
    return $refused({$: "BadTotal"});
  } else {
    const _steps_0 = _cf_0["steps"];
    const _kp_0 = _cf_0["kp"];
    const _d_0 = _cf_0["d"];
    const _b_0 = _cf_0["b"];
    const _bits_0 = _cf_0["bits"];
    const _x_0 = nat_chk(_kp_0 + 1);
    const _x_1 = nat_chk(_kp_0 + 1);
    const _x_2 = nat_chk(_kp_0 + 1);
    const _x_3 = nat_chk(_kp_0 + 1);
    return $tallied(nat_chk(_kp_0 + 1), $$tally_of(_steps_0, nat_chk(_x_0 + _x_1), _tbl_0, _redr_0, _floor_nil_0, $$against_adjusted(_lines_0), $$nothing()), $$tally_of(_steps_0, nat_chk(_x_2 + _x_3), _tbl_0, _redr_0, _floor_nil_0, $$against_low(_lines_0), $$nothing()), $$working_rows(_show_0, _steps_0, nat_chk(_kp_0 + 1), _tbl_0, _redr_0, _floor_nil_0, _lines_0), _monthly_0, _other_0, _c_0, {$: "Cfg", "steps": _steps_0, "kp": _kp_0, "d": _d_0, "b": _b_0, "bits": _bits_0}, _counted_0, _credit_0, _g_ac_0, _xb_0, _low_0, _settled_0);
  }
}

function $of_made(_made_0, _ctx_0, _rows_0, _monthly_0, _other_0) {
  const _t_0 = _made_0["bad"];
  if (_t_0.$ === "BadNone") {
    const _lines_0 = _made_0["lines"];
    const _settled_0 = _made_0["settled"];
    const _cf_0 = _ctx_0["cf"];
    const _t_1 = _ctx_0["st"];
    const _floor_nil_0 = _t_1["floor_nil"];
    const _so_far_0 = _t_1["so_far"];
    const _fee_0 = _t_1["fee"];
    const _show_0 = _ctx_0["show"];
    const _actual_0 = _ctx_0["actual"];
    const _redr_0 = _ctx_0["redr"];
    const _credit_0 = _ctx_0["credit"];
    const _c_0 = _ctx_0["c"];
    const _g_ac_0 = _ctx_0["g_ac"];
    const _tbl_0 = _ctx_0["tbl"];
    const _paid_0 = _ctx_0["paid"];
    const _xb_0 = _ctx_0["xb"];
    const _low_0 = _ctx_0["low"];
    const _settles_0 = _ctx_0["settles"];
    const _x_0 = $$paid_total(_rows_0);
    const _x_1 = $$sums(_settles_0);
    const _x_2 = nat_chk(_x_0 + _x_1);
    return $summed($$total_short(_paid_0, _actual_0, nat_chk(_fee_0 + _x_2)), _cf_0, _floor_nil_0, _show_0, _tbl_0, _redr_0, _lines_0, _monthly_0, _other_0, _c_0, $$with_fee(_actual_0, _paid_0, _fee_0, $$counted_of(_paid_0, _actual_0, _so_far_0, _redr_0, _rows_0, _settles_0)), _credit_0, _g_ac_0, _xb_0, _low_0, _settled_0);
  } else if (_t_0.$ === "BadPart") {
    return $refused({$: "BadPart"});
  } else if (_t_0.$ === "BadUneven") {
    return $refused({$: "BadUneven"});
  } else if (_t_0.$ === "BadFixed") {
    return $refused({$: "BadFixed"});
  } else if (_t_0.$ === "BadPeriod") {
    return $refused({$: "BadPeriod"});
  } else if (_t_0.$ === "BadBalance") {
    return $refused({$: "BadBalance"});
  } else {
    return $refused({$: "BadTotal"});
  }
}

function $part_alone_of(_st_0) {
  const _part_alone_0 = _st_0["part_alone"];
  return _part_alone_0;
}

function $made_of(_ctx_0, _given_0, _rows_0, _rb_0, _re_0) {
  const _cf_0 = _ctx_0["cf"];
  const _st_0 = _ctx_0["st"];
  const _actual_0 = _ctx_0["actual"];
  const _agree_0 = _ctx_0["agree"];
  const _credit_0 = _ctx_0["credit"];
  const _xa_0 = _ctx_0["xa"];
  const _xb_0 = _ctx_0["xb"];
  const _low_0 = _ctx_0["low"];
  const _settles_0 = _ctx_0["settles"];
  const _x_0 = $$fee_of(_st_0);
  return $made_from($$full_of(_settles_0), _cf_0, _actual_0, _given_0, $$part_alone_of(_st_0), _settles_0, _agree_0, _rows_0, (_credit_0 < _x_0 ? 0 : _credit_0 - _x_0), _rb_0, _re_0, _xa_0, _xb_0, _low_0);
}

function $of_prep(_prep_0, _ctx_0) {
  const _t_0 = _prep_0["bad"];
  if (_t_0.$ === "BadNone") {
    const _rows_0 = _prep_0["rows"];
    const _given_0 = _prep_0["given"];
    const _rb_0 = _prep_0["rb"];
    const _re_0 = _prep_0["re"];
    const _monthly_0 = _prep_0["monthly"];
    const _other_0 = _prep_0["other"];
    return $of_made($$made_of(_ctx_0, _given_0, _rows_0, _rb_0, _re_0), _ctx_0, _rows_0, _monthly_0, _other_0);
  } else if (_t_0.$ === "BadPart") {
    return $refused({$: "BadPart"});
  } else if (_t_0.$ === "BadUneven") {
    return $refused({$: "BadUneven"});
  } else if (_t_0.$ === "BadFixed") {
    return $refused({$: "BadFixed"});
  } else if (_t_0.$ === "BadPeriod") {
    return $refused({$: "BadPeriod"});
  } else if (_t_0.$ === "BadBalance") {
    return $refused({$: "BadBalance"});
  } else {
    return $refused({$: "BadTotal"});
  }
}

function $prep_option(_formula_0, _cf_0, _st_0, _n_0, _first_0, _credit_0, _xb_0, _xe_0, _agree_0, _rows_0, _a_0, _b_0) {
  if (_formula_0) {
    return {$: "Prep", "bad": {$: "BadNone"}, "rows": $$formula_rows(_n_0, 0, _first_0, _a_0, _b_0, $$payment(_cf_0, _credit_0, _xe_0, _n_0)), "given": true, "rb": 0, "re": 0, "monthly": {$: "Has", "value": _a_0}, "other": {$: "Has", "value": _b_0}};
  } else {
    const _given_0 = _st_0["given"];
    const _twelfth_0 = _st_0["twelfth"];
    const _fee_0 = _st_0["fee"];
    return $prep_rows(_given_0, _cf_0, _twelfth_0, (_credit_0 < _fee_0 ? 0 : _credit_0 - _fee_0), _xb_0, _xe_0, _agree_0, _rows_0);
  }
}

function $fig_a(_hy_0) {
  if (_hy_0.$ === "HyNone") {
    return 0;
  } else if (_hy_0.$ === "HyMin") {
    return 0;
  } else if (_hy_0.$ === "HyNo11") {
    return 0;
  } else {
    const _a_0 = _hy_0["a"];
    return _a_0;
  }
}

function $fig_b(_hy_0) {
  if (_hy_0.$ === "HyNone") {
    return 0;
  } else if (_hy_0.$ === "HyMin") {
    return 0;
  } else if (_hy_0.$ === "HyNo11") {
    return 0;
  } else {
    const _b_0 = _hy_0["b"];
    return _b_0;
  }
}

function $is_fig(_hy_0) {
  if (_hy_0.$ === "HyNone") {
    return false;
  } else if (_hy_0.$ === "HyMin") {
    return false;
  } else if (_hy_0.$ === "HyNo11") {
    return false;
  } else {
    return true;
  }
}

function $hy_of(_a_0) {
  const _hy_0 = _a_0["hy"];
  return _hy_0;
}

function $c_of(_a_0) {
  const _c_0 = _a_0["c"];
  return _c_0;
}

function $market_rate(_dca_0, _apr_0, _mo_0) {
  return $adjusted(_dca_0, _apr_0, $$value_of(_mo_0));
}

function $work_out(_cf_0, _facts_0, _rd_0, _option_0, _rows_0, _settles_0, _st_0, _show_0, _old_0, _c_0) {
  const _agree_0 = _facts_0["agree"];
  const _first_0 = _facts_0["first"];
  const _n_0 = _facts_0["n"];
  const _credit_0 = _facts_0["credit"];
  const _apr_0 = _facts_0["apr"];
  const _dca_0 = _facts_0["dca"];
  const _paid_0 = _facts_0["paid"];
  const _redr_0 = _facts_0["redress"];
  const _by_year_0 = _rd_0["by_year"];
  const _eight_0 = _rd_0["eight"];
  const _xb_0 = $$market_rate(_dca_0, _apr_0, $$mult($$scheme(_agree_0), _by_year_0, $$year_of(_agree_0)));
  const _low_0 = $$p5($$scheme(_agree_0), $$year_of(_agree_0));
  const _x_0 = (1000 );
  const _x_1 = (1000 );
  return $of_prep($$prep_option($$Nat_is_eq(_option_0, 3), _cf_0, _st_0, _n_0, _first_0, _credit_0, _xb_0, nat_chk(_low_0 * _x_0), _agree_0, _rows_0, $$fig_a(_old_0), $$fig_b(_old_0)), {$: "Ctx", "cf": _cf_0, "st": _st_0, "show": _show_0, "actual": $$Nat_is_eq(_option_0, 1), "agree": _agree_0, "redr": _redr_0, "credit": _credit_0, "c": $$value_of(_c_0), "g_ac": $$between($$table(_eight_0), _agree_0, _redr_0), "tbl": $$table(_eight_0), "paid": _paid_0, "xa": nat_chk(_apr_0 * _x_1), "xb": _xb_0, "low": _low_0, "settles": _settles_0});
}

function $with_hy(_a_0, _hy_0) {
  const _scope_0 = _a_0["scope"];
  const _scase_0 = _a_0["scase"];
  const _nc_0 = _a_0["nc"];
  const _info_0 = _a_0["info"];
  const _remedy_0 = _a_0["remedy"];
  const _c_0 = _a_0["c"];
  return {$: "Ans", "scope": _scope_0, "scase": _scase_0, "nc": _nc_0, "info": _info_0, "remedy": _remedy_0, "c": _c_0, "hy": _hy_0, "res": $$hy_result(_hy_0)};
}

function $apply_if(_wanted_0, _ans_0, _hy_0) {
  if (!_wanted_0) {
    return _ans_0;
  } else {
    return $with_hy(_ans_0, _hy_0);
  }
}

function $comm_interest_of(_c_0, _comm_0) {
  if (_c_0.$ === "Nope") {
    return {$: "Nope"};
  } else {
    const _v_0 = _c_0["value"];
    return {$: "Has", "value": (_v_0 < _comm_0 ? 0 : _v_0 - _comm_0)};
  }
}

function $limit_pick(_formula_0, _first_0, _second_0) {
  if (_formula_0) {
    return 1;
  } else {
    if (_first_0) {
      return 2;
    } else {
      if (_second_0) {
        return 3;
      } else {
        return 4;
      }
    }
  }
}

function $limit_of(_hy_0) {
  if (_hy_0.$ === "HyNone") {
    return 0;
  } else if (_hy_0.$ === "HyMin") {
    return 0;
  } else if (_hy_0.$ === "HyNo11") {
    return 0;
  } else {
    const _h_0 = _hy_0["h"];
    const _cap1_0 = _hy_0["cap1"];
    const _cap2_0 = _hy_0["cap2"];
    const _fig_0 = _hy_0["fig"];
    return $limit_pick($$Nat_is_eq(_h_0, _fig_0), $$Nat_is_eq(_cap1_0, _fig_0), $$Nat_is_eq(_cap2_0, _fig_0));
  }
}

function $comm_of(_facts_0) {
  const _comm_0 = _facts_0["comm"];
  return _comm_0;
}

function $redress_of(_facts_0) {
  const _redress_0 = _facts_0["redress"];
  return _redress_0;
}

function $finished(_got_0, _wanted_0, _bad_part_0, _ans_0, _option_0, _comm_0, _actual_unused_0, _settlement_unused_0) {
  const _bad_0 = _got_0["bad"];
  const _hy_0 = _got_0["hy"];
  const _work_0 = _got_0["work"];
  if (_bad_part_0) {
    return {$: "Out", "ans": _ans_0, "option": _option_0, "bad": {$: "BadPart"}, "work": {$: "NoWork"}, "comm_interest": $$comm_interest_of($$c_of(_ans_0), _comm_0), "limit": 0, "actual_unused": _actual_unused_0, "settlement_unused": _settlement_unused_0};
  } else {
    return {$: "Out", "ans": $$apply_if(_wanted_0, _ans_0, _hy_0), "option": _option_0, "bad": _bad_0, "work": _work_0, "comm_interest": $$comm_interest_of($$c_of(_ans_0), _comm_0), "limit": $$limit_of($$hy_of($$apply_if(_wanted_0, _ans_0, _hy_0))), "actual_unused": _actual_unused_0, "settlement_unused": _settlement_unused_0};
  }
}

function $got_if(_wanted_0, _cf_0, _facts_0, _rd_0, _option_0, _rows_0, _settles_0, _st_0, _show_0, _old_0, _c_0) {
  if (!_wanted_0) {
    return {$: "Got", "bad": {$: "BadNone"}, "hy": {$: "HyNone"}, "work": {$: "NoWork"}};
  } else {
    return $work_out(_cf_0, _facts_0, _rd_0, _option_0, _rows_0, _settles_0, _st_0, _show_0, _old_0, _c_0);
  }
}

function $over_schedule(_ans_0, _cf_0, _facts_0, _rd_0, _option_0, _bad_part_0, _rows_0, _settles_0, _st_0, _show_0) {
  const _wanted_0 = $$Bool_and($$is_fig($$hy_of(_ans_0)), $$Bool_not(_bad_part_0));
  return $finished($$got_if(_wanted_0, _cf_0, _facts_0, _rd_0, _option_0, _rows_0, _settles_0, _st_0, _show_0, $$hy_of(_ans_0), $$c_of(_ans_0)), _wanted_0, _bad_part_0, _ans_0, _option_0, $$comm_of(_facts_0), $$Bool_and($$Nat_is_eq(_option_0, 2), $$any_paid(_rows_0)), $$Bool_and($$Bool_not($$Nat_is_eq(_option_0, 1)), $$any_sum(_settles_0)));
}

function $by_option(_option_0, _ans_0, _cf_0, _facts_0, _rd_0, _rows_0, _settles_0, _st_0, _show_0) {
  return $over_schedule(_ans_0, _cf_0, _facts_0, _rd_0, _option_0, $$Bool_and($$any_part(_settles_0), $$Bool_not($$Nat_is_eq(_option_0, 1))), _rows_0, _settles_0, _st_0, _show_0);
}

function $scheduled_cf(_cf_0, _facts_0, _rd_0, _rows_0, _settles_0, _st_0, _show_0) {
  return $by_option($$option_of(_rows_0, _settles_0, $$redress_of(_facts_0)), $$assess_cf(_cf_0, _facts_0, _rd_0), _cf_0, _facts_0, _rd_0, _rows_0, _settles_0, _st_0, _show_0);
}

function $scheduled(_facts_0, _rd_0, _rows_0, _settles_0, _st_0, _show_0) {
  return $scheduled_cf($$cfg(), _facts_0, _rd_0, _rows_0, _settles_0, _st_0, _show_0);
}

function $Nat_is_eq(_a_0, _b_0) {
  return $Cmp_is_eq(cmp_new(_a_0, _b_0));
}

function $Nat_mod(_a_0, _b_0) {
  return $Nat_mod_go(nat_divmod(_a_0, _b_0));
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
  return $Nat_div_go(nat_divmod(_a_0, _b_0));
}

function $Nat_is_le(_a_0, _b_0) {
  return $Cmp_is_le(cmp_new(_a_0, _b_0));
}

function $Cmp_is_le(_c_0) {
  if (_c_0.$ === "GT") {
    return false;
  } else {
    return true;
  }
}

function $Cmp_is_eq(_c_0) {
  if (_c_0.$ === "EQ") {
    return true;
  } else {
    return false;
  }
}

function $Nat_mod_go(_p_0) {
  const _r_0 = _p_0["snd"];
  return _r_0;
}

function $Nat_div_go(_p_0) {
  const _q_0 = _p_0["fst"];
  return _q_0;
}

const $$Nat_mod = $Nat_mod;
const $$Nat_is_eq = $Nat_is_eq;
const $$Bool_not = $Bool_not;
const $$Bool_and = $Bool_and;
const $$month_length = $month_length;
const $$before = $before;
const $$from_zero = $from_zero;
const $$leap = $leap;
const $$earlier = $earlier;
const $$Nat_div = $Nat_div;
const $$pounds_up = $pounds_up;
const $$cap6 = $cap6;
const $$cap5 = $cap5;
const $$thousands = $thousands;
const $$Nat_is_le = $Nat_is_le;
const $$p5 = $p5;
const $$de_minimis = $de_minimis;
const $$dca_candidate = $dca_candidate;
const $$unfair = $unfair;
const $$not_rebutted = $not_rebutted;
const $$dca_of = $dca_of;
const $$loss = $loss;
const $$undisclosed = $undisclosed;
const $$rep = $rep;
const $$tail = $tail;
const $$factor = $factor;
const $$head = $head;
const $$year_length = $year_length;
const $$segment = $segment;
const $$walk = $walk;
const $$skip = $skip;
const $$ordinal = $ordinal;
const $$add_months = $add_months;
const $$between = $between;
const $$over_payments = $over_payments;
const $$kk_pred = $kk_pred;
const $$dd = $dd;
const $$base = $base;
const $$left_over = $left_over;
const $$times_over = $times_over;
const $$bump = $bump;
const $$spill = $spill;
const $$muladd = $muladd;
const $$cmp = $cmp;
const $$powers = $powers;
const $$pow2 = $pow2;
const $$no_more = $no_more;
const $$next_m = $next_m;
const $$at = $at;
const $$interest = $interest;
const $$lessen = $lessen;
const $$shortfall = $shortfall;
const $$payment = $payment;
const $$adjusted = $adjusted;
const $$hy_result = $hy_result;
const $$no_info = $no_info;
const $$crr_amount = $crr_amount;
const $$year_of = $year_of;
const $$minimal = $minimal;
const $$mult = $mult;
const $$cap3_of = $cap3_of;
const $$hybrid = $hybrid;
const $$table = $table;
const $$crr_flag = $crr_flag;
const $$not_regulated = $not_regulated;
const $$cap_of = $cap_of;
const $$credit_ok = $credit_ok;
const $$nc_of = $nc_of;
const $$high = $high;
const $$very_high = $very_high;
const $$excluded = $excluded;
const $$relevant = $relevant;
const $$info_of = $info_of;
const $$scheme = $scheme;
const $$cfg = $cfg;
const $$million = $million;
const $$both = $both;
const $$gather = $gather;
const $$short = $short;
const $$tally_add = $tally_add;
const $$rounded_net = $rounded_net;
const $$against_adjusted = $against_adjusted;
const $$against_low = $against_low;
const $$signed = $signed;
const $$int_of = $int_of;
const $$signed_sub = $signed_sub;
const $$figs = $figs;
const $$join = $join;
const $$many = $many;
const $$no_later = $no_later;
const $$up_to = $up_to;
const $$formula_rows = $formula_rows;
const $$pick = $pick;
const $$reworked = $reworked;
const $$option_line = $option_line;
const $$schedule_lines = $schedule_lines;
const $$value_of = $value_of;
const $$part_line = $part_line;
const $$parts_before = $parts_before;
const $$settles_from = $settles_from;
const $$all_parts = $all_parts;
const $$due_of = $due_of;
const $$merged = $merged;
const $$list_if = $list_if;
const $$bank_step = $bank_step;
const $$months_of = $months_of;
const $$whole_only = $whole_only;
const $$next_over = $next_over;
const $$over_quotient = $over_quotient;
const $$series_step = $series_step;
const $$series_one = $series_one;
const $$series = $series;
const $$series_close = $series_close;
const $$empty_of = $empty_of;
const $$bank_empty = $bank_empty;
const $$over_of = $over_of;
const $$first_q = $first_q;
const $$first_d = $first_d;
const $$bank_first = $bank_first;
const $$pow_big = $pow_big;
const $$rate_fits = $rate_fits;
const $$rate_bits = $rate_bits;
const $$ten_million = $ten_million;
const $$twelfth_of = $twelfth_of;
const $$unit_of = $unit_of;
const $$monthly = $monthly;
const $$month_of = $month_of;
const $$has_turning = $has_turning;
const $$first_turning = $first_turning;
const $$near = $near;
const $$level_ok = $level_ok;
const $$days_from = $days_from;
const $$spot = $spot;
const $$times_big = $times_big;
const $$factor_fits = $factor_fits;
const $$part_bits = $part_bits;
const $$billion = $billion;
const $$paid_column = $paid_column;
const $$adjusted_column = $adjusted_column;
const $$low_column = $low_column;
const $$days = $days;
const $$months_apart = $months_apart;
const $$bits_of = $bits_of;
const $$base_of = $base_of;
const $$early_factor = $early_factor;
const $$lead_of = $lead_of;
const $$part_factor = $part_factor;
const $$lead_rows = $lead_rows;
const $$place_of = $place_of;
const $$part_at = $part_at;
const $$parts_of = $parts_of;
const $$book_part = $book_part;
const $$book_month = $book_month;
const $$book_parts = $book_parts;
const $$book_empty = $book_empty;
const $$books_first = $books_first;
const $$any_part = $any_part;
const $$known = $known;
const $$all_sums = $all_sums;
const $$any_sum = $any_sum;
const $$sums = $sums;
const $$full_of = $full_of;
const $$was_paid = $was_paid;
const $$all_paid_to = $all_paid_to;
const $$any_paid = $any_paid;
const $$paid_pence = $paid_pence;
const $$paid_total = $paid_total;
const $$still_due = $still_due;
const $$has_rows = $has_rows;
const $$any_settle = $any_settle;
const $$cut_off = $cut_off;
const $$level_rework = $level_rework;
const $$spot_before = $spot_before;
const $$spot_length = $spot_length;
const $$period_ok = $period_ok;
const $$parts_ok = $parts_ok;
const $$counted_parts = $counted_parts;
const $$full_line = $full_line;
const $$apr_side = $apr_side;
const $$balance_on = $balance_on;
const $$is_full = $is_full;
const $$nothing = $nothing;
const $$net_of = $net_of;
const $$figures_from = $figures_from;
const $$diff_of = $diff_of;
const $$tally_of = $tally_of;
const $$working_rows = $working_rows;
const $$total_short = $total_short;
const $$counted_of = $counted_of;
const $$with_fee = $with_fee;
const $$part_alone_of = $part_alone_of;
const $$fee_of = $fee_of;
const $$made_of = $made_of;
const $$market_rate = $market_rate;
const $$fig_a = $fig_a;
const $$fig_b = $fig_b;
const $$prep_option = $prep_option;
const $$c_of = $c_of;
const $$comm_interest_of = $comm_interest_of;
const $$apply_if = $apply_if;
const $$hy_of = $hy_of;
const $$limit_of = $limit_of;
const $$is_fig = $is_fig;
const $$got_if = $got_if;
const $$comm_of = $comm_of;
const $$redress_of = $redress_of;
const $$option_of = $option_of;
const $$assess_cf = $assess_cf;export default {
  "leap": run_lib((a0) => run_loop($leap(nat_in(a0))), 1),
  "february": run_lib((a0) => run_loop($february(a0)), 1),
  "earlier": run_lib((a0,a1) => run_loop($earlier(a0,a1)), 2),
  "from_zero": run_lib((a0) => run_loop($from_zero(nat_in(a0))), 1),
  "month_length": run_lib((a0,a1) => run_loop($month_length(nat_in(a0),a1)), 2),
  "before": run_lib((a0,a1) => run_loop($before(nat_in(a0),a1)), 2),
  "ordinal": run_lib((a0) => run_loop($ordinal(a0)), 1),
  "year_length": run_lib((a0) => run_loop($year_length(a0)), 1),
  "no_later": run_lib((a0,a1) => run_loop($no_later(a0,a1)), 2),
  "add_months_in": run_lib((a0,a1,a2) => run_loop($add_months_in(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "add_months_to": run_lib((a0,a1,a2) => run_loop($add_months_to(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "add_months": run_lib((a0,a1) => run_loop($add_months(a0,nat_in(a1))), 2),
  "choose": run_lib((a0,a1,a2) => run_loop($choose(a0,a1,a2)), 3),
  "scheme_tag": run_lib((a0) => run_loop($scheme_tag(a0)), 1),
  "scheme": run_lib((a0) => run_loop($scheme(a0)), 1),
  "at": run_lib((a0,a1,a2) => run_loop($at(nat_in(a0),a1,nat_in(a2))), 3),
  "cap5": run_lib((a0) => run_loop($cap5(nat_in(a0))), 1),
  "cap6": run_lib((a0) => run_loop($cap6(nat_in(a0))), 1),
  "ceil_div": run_lib((a0,a1) => run_loop($ceil_div(nat_in(a0),nat_in(a1))), 2),
  "pounds_up": run_lib((a0) => run_loop($pounds_up(nat_in(a0))), 1),
  "thousands": run_lib((a0) => run_loop($thousands(nat_in(a0))), 1),
  "cap6_from": run_lib((a0,a1) => run_loop($cap6_from(a0,a1)), 2),
  "cap_value": run_lib((a0) => run_loop($cap_value(a0)), 1),
  "cap_of": run_lib((a0,a1) => run_loop($cap_of(a0,a1)), 2),
  "not_regulated": run_lib((a0,a1,a2) => run_loop($not_regulated(a0,a1,nat_in(a2))), 3),
  "credit_ok": run_lib((a0,a1,a2) => run_loop($credit_ok(a0,a1,nat_in(a2))), 3),
  "p5": run_lib((a0,a1) => run_loop($p5(a0,nat_in(a1))), 2),
  "minimal": run_lib((a0,a1,a2) => run_loop($minimal(a0,nat_in(a1),nat_in(a2))), 3),
  "de_minimis": run_lib((a0,a1) => run_loop($de_minimis(a0,nat_in(a1))), 2),
  "high": run_lib((a0,a1,a2,a3) => run_loop($high(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "very_high": run_lib((a0,a1,a2) => run_loop($very_high(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "excluded": run_lib((a0,a1,a2) => run_loop($excluded(a0,nat_in(a1),nat_in(a2))), 3),
  "dca_candidate": run_lib((a0,a1) => run_loop($dca_candidate(a0,a1)), 2),
  "relevant": run_lib((a0,a1,a2,a3,a4) => run_loop($relevant(a0,a1,a2,a3,a4)), 5),
  "undisclosed": run_lib((a0,a1,a2,a3) => run_loop($undisclosed(a0,a1,a2,a3)), 4),
  "unfair": run_lib((a0) => run_loop($unfair(a0)), 1),
  "loss": run_lib((a0,a1,a2) => run_loop($loss(a0,a1,a2)), 3),
  "dca_of": run_lib((a0) => run_loop($dca_of(a0)), 1),
  "no_info": run_lib(() => run_loop($no_info()), 0),
  "not_rebutted": run_lib((a0,a1) => run_loop($not_rebutted(a0,a1)), 2),
  "info_from": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($info_from(a0,a1,a2,a3,a4,a5)), 6),
  "info_of": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($info_of(a0,a1,a2,a3,a4,a5,a6,a7)), 8),
  "repayment": run_lib((a0,a1,a2) => run_loop($repayment(a0,a1,a2)), 3),
  "rep": run_lib((a0,a1,a2) => run_loop($rep(nat_in(a0),nat_in(a1),a2)), 3),
  "rates": run_lib(() => run_loop($rates()), 0),
  "rates_eight": run_lib(() => run_loop($rates_eight()), 0),
  "table": run_lib((a0) => run_loop($table(a0)), 1),
  "head": run_lib((a0) => run_loop($head(a0)), 1),
  "tail": run_lib((a0) => run_loop($tail(a0)), 1),
  "skip": run_lib((a0,a1) => run_loop($skip(nat_in(a0),a1)), 2),
  "factor": run_lib((a0) => run_loop($factor(a0)), 1),
  "segment": run_lib((a0,a1,a2) => run_loop($segment(nat_in(a0),nat_in(a1),a2)), 3),
  "walk": run_lib((a0,a1,a2,a3,a4) => run_loop($walk(nat_in(a0),a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "between_dates": run_lib((a0,a1,a2) => run_loop($between_dates(a0,a1,a2)), 3),
  "between_if": run_lib((a0,a1,a2,a3) => run_loop($between_if(a0,a1,a2,a3)), 4),
  "between": run_lib((a0,a1,a2) => run_loop($between(a0,a1,a2)), 3),
  "over_payments": run_lib((a0,a1,a2,a3) => run_loop($over_payments(nat_in(a0),a1,a2,a3)), 4),
  "kk_pred": run_lib(() => run_loop($kk_pred()), 0),
  "base": run_lib(() => run_loop($base()), 0),
  "dd": run_lib(() => run_loop($dd()), 0),
  "cfg": run_lib(() => run_loop($cfg()), 0),
  "left_over": run_lib((a0,a1,a2,a3) => run_loop($left_over(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "times_over": run_lib((a0,a1,a2,a3) => run_loop($times_over(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "bump": run_lib((a0) => run_loop($bump(a0)), 1),
  "interest_div": run_lib((a0,a1,a2,a3) => run_loop($interest_div(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "interest": run_lib((a0,a1,a2) => run_loop($interest(a0,nat_in(a1),nat_in(a2))), 3),
  "spill": run_lib((a0,a1,a2) => run_loop($spill(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "muladd": run_lib((a0,a1,a2,a3,a4) => run_loop($muladd(a0,nat_in(a1),a2,nat_in(a3),nat_in(a4))), 5),
  "fin": run_lib((a0,a1,a2) => run_loop($fin(a0,nat_in(a1),nat_in(a2))), 3),
  "cmp": run_lib((a0,a1) => run_loop($cmp(a0,a1)), 2),
  "no_more": run_lib((a0,a1) => run_loop($no_more(a0,a1)), 2),
  "powers_step": run_lib((a0,a1,a2,a3) => run_loop($powers_step(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "powers": run_lib((a0,a1,a2,a3) => run_loop($powers(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "pow2": run_lib((a0) => run_loop($pow2(nat_in(a0))), 1),
  "pick": run_lib((a0,a1,a2) => run_loop($pick(a0,nat_in(a1),nat_in(a2))), 3),
  "next_m": run_lib((a0,a1,a2,a3,a4) => run_loop($next_m(nat_in(a0),nat_in(a1),a2,a3,nat_in(a4))), 5),
  "quotient": run_lib((a0,a1,a2,a3,a4) => run_loop($quotient(nat_in(a0),nat_in(a1),a2,a3,nat_in(a4))), 5),
  "payment_from": run_lib((a0,a1,a2,a3,a4) => run_loop($payment_from(nat_in(a0),nat_in(a1),a2,a3,nat_in(a4))), 5),
  "payment_of": run_lib((a0,a1,a2,a3,a4) => run_loop($payment_of(nat_in(a0),nat_in(a1),a2,nat_in(a3),nat_in(a4))), 5),
  "payment": run_lib((a0,a1,a2,a3) => run_loop($payment(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "window": run_lib((a0,a1,a2) => run_loop($window(a0,a1,nat_in(a2))), 3),
  "table11": run_lib((a0) => run_loop($table11(nat_in(a0))), 1),
  "mult_flat": run_lib((a0,a1) => run_loop($mult_flat(a0,nat_in(a1))), 2),
  "mult": run_lib((a0,a1,a2) => run_loop($mult(a0,a1,nat_in(a2))), 3),
  "adjusted": run_lib((a0,a1,a2) => run_loop($adjusted(a0,nat_in(a1),nat_in(a2))), 3),
  "cap3_from": run_lib((a0,a1,a2) => run_loop($cap3_from(a0,nat_in(a1),nat_in(a2))), 3),
  "cap3_of": run_lib((a0,a1,a2,a3) => run_loop($cap3_of(a0,a1,nat_in(a2),nat_in(a3))), 4),
  "crr_from": run_lib((a0,a1) => run_loop($crr_from(nat_in(a0),nat_in(a1))), 2),
  "crr_amount": run_lib((a0,a1,a2) => run_loop($crr_amount(a0,nat_in(a1),nat_in(a2))), 3),
  "lessen": run_lib((a0,a1) => run_loop($lessen(nat_in(a0),a1)), 2),
  "shortfall_from": run_lib((a0,a1,a2) => run_loop($shortfall_from(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "shortfall": run_lib((a0,a1,a2,a3) => run_loop($shortfall(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "figures_final": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($figures_final(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5),a6)), 7),
  "figures_from": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($figures_from(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),a5)), 6),
  "figures": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($figures(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5),nat_in(a6),a7)), 8),
  "hybrid": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11) => run_loop($hybrid(a0,a1,a2,a3,nat_in(a4),a5,nat_in(a6),nat_in(a7),nat_in(a8),nat_in(a9),nat_in(a10),a11)), 12),
  "nc_from": run_lib((a0,a1,a2) => run_loop($nc_from(a0,a1,a2)), 3),
  "nc_of": run_lib((a0,a1,a2,a3) => run_loop($nc_of(a0,a1,a2,a3)), 4),
  "fig_of": run_lib((a0) => run_loop($fig_of(a0)), 1),
  "res_of": run_lib((a0) => run_loop($res_of(a0)), 1),
  "hy_result": run_lib((a0) => run_loop($hy_result(a0)), 1),
  "after_f": run_lib((a0,a1,a2,a3,a4) => run_loop($after_f(a0,a1,a2,nat_in(a3),a4)), 5),
  "after_e": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($after_e(a0,a1,a2,a3,a4,nat_in(a5),a6)), 7),
  "after_d": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($after_d(a0,a1,a2,a3,nat_in(a4),a5)), 6),
  "after_c": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($after_c(a0,a1,a2,a3,a4,nat_in(a5),a6)), 7),
  "after_b": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($after_b(a0,a1,a2,a3,a4,a5,nat_in(a6),a7)), 8),
  "core": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8) => run_loop($core(a0,a1,a2,a3,a4,a5,a6,nat_in(a7),a8)), 9),
  "year_of": run_lib((a0) => run_loop($year_of(a0)), 1),
  "crr_flag": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($crr_flag(a0,nat_in(a1),nat_in(a2),a3,a4,a5)), 6),
  "assess_final": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20) => run_loop($assess_final(a0,a1,a2,a3,nat_in(a4),nat_in(a5),nat_in(a6),nat_in(a7),nat_in(a8),a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,nat_in(a20))), 21),
  "assess_figures": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19) => run_loop($assess_figures(a0,a1,a2,a3,nat_in(a4),nat_in(a5),nat_in(a6),nat_in(a7),nat_in(a8),a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19)), 20),
  "assess_info": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19) => run_loop($assess_info(a0,a1,a2,a3,nat_in(a4),nat_in(a5),nat_in(a6),nat_in(a7),nat_in(a8),a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19)), 20),
  "assess_with": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26) => run_loop($assess_with(a0,a1,a2,a3,nat_in(a4),nat_in(a5),nat_in(a6),nat_in(a7),nat_in(a8),a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26)), 27),
  "assess_cf": run_lib((a0,a1,a2) => run_loop($assess_cf(a0,a1,a2)), 3),
  "assess": run_lib((a0,a1) => run_loop($assess(a0,a1)), 2),
  "million": run_lib(() => run_loop($million()), 0),
  "ten_million": run_lib(() => run_loop($ten_million()), 0),
  "billion": run_lib(() => run_loop($billion()), 0),
  "signed": run_lib((a0,a1) => run_loop($signed(nat_in(a0),nat_in(a1))), 2),
  "signed_sub": run_lib((a0,a1) => run_loop($signed_sub(a0,a1)), 2),
  "next_digit": run_lib((a0,a1,a2,a3) => run_loop($next_digit(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "both": run_lib((a0,a1,a2,a3) => run_loop($both(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "add_qr": run_lib((a0,a1,a2) => run_loop($add_qr(a0,a1,nat_in(a2))), 3),
  "gather": run_lib((a0,a1,a2,a3,a4) => run_loop($gather(nat_in(a0),nat_in(a1),a2,nat_in(a3),nat_in(a4))), 5),
  "short": run_lib((a0,a1,a2) => run_loop($short(a0,nat_in(a1),nat_in(a2))), 3),
  "nothing": run_lib(() => run_loop($nothing()), 0),
  "tally_add": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($tally_add(nat_in(a0),nat_in(a1),a2,nat_in(a3),nat_in(a4),nat_in(a5))), 6),
  "tally_of": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($tally_of(nat_in(a0),nat_in(a1),a2,a3,a4,a5,a6)), 7),
  "round_pair": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($round_pair(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5))), 6),
  "rounded_net": run_lib((a0,a1,a2) => run_loop($rounded_net(nat_in(a0),a1,a2)), 3),
  "int_of": run_lib((a0,a1) => run_loop($int_of(nat_in(a0),a1)), 2),
  "diff_of": run_lib((a0) => run_loop($diff_of(a0)), 1),
  "net_up": run_lib((a0,a1,a2) => run_loop($net_up(nat_in(a0),nat_in(a1),a2)), 3),
  "net_of": run_lib((a0,a1) => run_loop($net_of(nat_in(a0),a1)), 2),
  "against_adjusted": run_lib((a0) => run_loop($against_adjusted(a0)), 1),
  "against_low": run_lib((a0) => run_loop($against_low(a0)), 1),
  "figs": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($figs(nat_in(a0),nat_in(a1),a2,a3,a4,a5,a6,a7)), 8),
  "fee_of": run_lib((a0) => run_loop($fee_of(a0)), 1),
  "value_of": run_lib((a0) => run_loop($value_of(a0)), 1),
  "known": run_lib((a0) => run_loop($known(a0)), 1),
  "was_paid": run_lib((a0) => run_loop($was_paid(a0)), 1),
  "paid_pence": run_lib((a0) => run_loop($paid_pence(a0)), 1),
  "join": run_lib((a0,a1) => run_loop($join(a0,a1)), 2),
  "many": run_lib((a0) => run_loop($many(a0)), 1),
  "keep_row": run_lib((a0,a1,a2) => run_loop($keep_row(a0,a1,a2)), 3),
  "up_to": run_lib((a0,a1) => run_loop($up_to(a0,a1)), 2),
  "formula_rows": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($formula_rows(nat_in(a0),nat_in(a1),a2,nat_in(a3),nat_in(a4),nat_in(a5))), 6),
  "reworked": run_lib((a0,a1,a2,a3,a4) => run_loop($reworked(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "contract_line": run_lib((a0,a1,a2,a3) => run_loop($contract_line(a0,a1,nat_in(a2),nat_in(a3))), 4),
  "actual_line": run_lib((a0,a1,a2,a3,a4) => run_loop($actual_line(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "option_line": run_lib((a0,a1,a2,a3,a4) => run_loop($option_line(a0,a1,a2,nat_in(a3),nat_in(a4))), 5),
  "schedule_lines": run_lib((a0,a1,a2,a3,a4) => run_loop($schedule_lines(a0,a1,a2,nat_in(a3),nat_in(a4))), 5),
  "part_line": run_lib((a0,a1,a2) => run_loop($part_line(a0,a1,nat_in(a2))), 3),
  "keep_line": run_lib((a0,a1,a2) => run_loop($keep_line(a0,a1,a2)), 3),
  "parts_before": run_lib((a0,a1,a2) => run_loop($parts_before(a0,a1,a2)), 3),
  "keep_settle": run_lib((a0,a1,a2) => run_loop($keep_settle(a0,a1,a2)), 3),
  "settles_from": run_lib((a0,a1) => run_loop($settles_from(a0,a1)), 2),
  "all_parts": run_lib((a0,a1) => run_loop($all_parts(a0,a1)), 2),
  "due_of": run_lib((a0) => run_loop($due_of(a0)), 1),
  "merged": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($merged(a0,a1,a2,a3,a4,nat_in(a5),nat_in(a6))), 7),
  "list_if": run_lib((a0,a1) => run_loop($list_if(a0,a1)), 2),
  "bank_step": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($bank_step(a0,nat_in(a1),nat_in(a2),a3,nat_in(a4),nat_in(a5))), 6),
  "bank": run_lib((a0,a1,a2,a3,a4) => run_loop($bank(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "months_of": run_lib((a0) => run_loop($months_of(a0)), 1),
  "over_of": run_lib((a0) => run_loop($over_of(a0)), 1),
  "whole_only": run_lib((a0) => run_loop($whole_only(a0)), 1),
  "empty_of": run_lib((a0) => run_loop($empty_of(a0)), 1),
  "bank_empty": run_lib((a0,a1,a2,a3,a4) => run_loop($bank_empty(nat_in(a0),a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "bank_first": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($bank_first(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5),nat_in(a6))), 7),
  "next_over": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($next_over(nat_in(a0),nat_in(a1),a2,a3,a4,nat_in(a5))), 6),
  "over_quotient": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($over_quotient(nat_in(a0),nat_in(a1),a2,a3,a4,nat_in(a5))), 6),
  "search_if": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($search_if(a0,nat_in(a1),a2,a3,a4,nat_in(a5))), 6),
  "bounded": run_lib((a0,a1,a2,a3,a4) => run_loop($bounded(a0,a1,a2,nat_in(a3),nat_in(a4))), 5),
  "series_one": run_lib(() => run_loop($series_one()), 0),
  "series_step": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($series_step(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),a5,nat_in(a6))), 7),
  "series": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($series(nat_in(a0),nat_in(a1),a2,a3,nat_in(a4),nat_in(a5),nat_in(a6),nat_in(a7))), 8),
  "series_close": run_lib((a0,a1,a2,a3) => run_loop($series_close(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "day_factor": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($day_factor(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5))), 6),
  "first_q": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($first_q(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5),nat_in(a6))), 7),
  "first_d": run_lib((a0,a1,a2) => run_loop($first_d(a0,nat_in(a1),nat_in(a2))), 3),
  "level_if": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($level_if(a0,nat_in(a1),nat_in(a2),a3,a4,a5,nat_in(a6))), 7),
  "level_from": run_lib((a0,a1,a2,a3) => run_loop($level_from(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "level_at": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($level_at(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),a5,a6)), 7),
  "pow_big": run_lib((a0,a1,a2) => run_loop($pow_big(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "rate_fits": run_lib((a0,a1,a2,a3,a4) => run_loop($rate_fits(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "rate_search": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($rate_search(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5))), 6),
  "month_of": run_lib((a0) => run_loop($month_of(a0)), 1),
  "twelfth_of": run_lib((a0) => run_loop($twelfth_of(a0)), 1),
  "unit_of": run_lib((a0) => run_loop($unit_of(a0)), 1),
  "bits_of": run_lib((a0) => run_loop($bits_of(a0)), 1),
  "base_of": run_lib((a0) => run_loop($base_of(a0)), 1),
  "rate_bits": run_lib(() => run_loop($rate_bits()), 0),
  "monthly": run_lib((a0,a1) => run_loop($monthly(a0,nat_in(a1))), 2),
  "level_rework": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($level_rework(a0,a1,nat_in(a2),nat_in(a3),a4,a5)), 6),
  "has_turning": run_lib((a0) => run_loop($has_turning(a0)), 1),
  "first_turning": run_lib((a0) => run_loop($first_turning(a0)), 1),
  "near": run_lib((a0,a1) => run_loop($near(nat_in(a0),nat_in(a1))), 2),
  "level_here": run_lib((a0,a1,a2,a3,a4) => run_loop($level_here(a0,a1,nat_in(a2),nat_in(a3),a4)), 5),
  "level_ok": run_lib((a0,a1) => run_loop($level_ok(nat_in(a0),a1)), 2),
  "days_from": run_lib((a0,a1,a2,a3) => run_loop($days_from(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "days": run_lib((a0,a1) => run_loop($days(a0,a1)), 2),
  "spot_pick": run_lib((a0,a1,a2) => run_loop($spot_pick(a0,a1,a2)), 3),
  "spot": run_lib((a0,a1,a2,a3) => run_loop($spot(a0,a1,a2,nat_in(a3))), 4),
  "spot_days": run_lib((a0,a1) => run_loop($spot_days(a0,a1)), 2),
  "spot_length": run_lib((a0) => run_loop($spot_length(a0)), 1),
  "spot_before": run_lib((a0) => run_loop($spot_before(a0)), 1),
  "times_big": run_lib((a0,a1,a2,a3) => run_loop($times_big(nat_in(a0),nat_in(a1),a2,nat_in(a3))), 4),
  "factor_fits": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($factor_fits(nat_in(a0),nat_in(a1),nat_in(a2),a3,nat_in(a4),nat_in(a5))), 6),
  "factor_search": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($factor_search(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),a5,nat_in(a6),nat_in(a7))), 8),
  "part_bits": run_lib(() => run_loop($part_bits()), 0),
  "factor_if": run_lib((a0,a1,a2,a3,a4) => run_loop($factor_if(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "part_factor": run_lib((a0,a1,a2) => run_loop($part_factor(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "paid_column": run_lib((a0) => run_loop($paid_column(a0)), 1),
  "adjusted_column": run_lib((a0) => run_loop($adjusted_column(a0)), 1),
  "low_column": run_lib((a0) => run_loop($low_column(a0)), 1),
  "months_apart": run_lib((a0,a1) => run_loop($months_apart(a0,a1)), 2),
  "lead_back": run_lib((a0,a1,a2) => run_loop($lead_back(a0,a1,nat_in(a2))), 3),
  "lead_of": run_lib((a0,a1) => run_loop($lead_of(a0,a1)), 2),
  "lead_rows": run_lib((a0,a1) => run_loop($lead_rows(a0,a1)), 2),
  "early_factor": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($early_factor(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4),a5)), 6),
  "early_place": run_lib((a0,a1,a2,a3,a4) => run_loop($early_place(a0,a1,nat_in(a2),nat_in(a3),a4)), 5),
  "place_of": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($place_of(a0,a1,a2,a3,nat_in(a4),a5)), 6),
  "part_at": run_lib((a0,a1) => run_loop($part_at(a0,nat_in(a1))), 2),
  "keep_part": run_lib((a0,a1,a2) => run_loop($keep_part(a0,a1,a2)), 3),
  "parts_of": run_lib((a0,a1,a2,a3,a4) => run_loop($parts_of(a0,a1,a2,nat_in(a3),a4)), 5),
  "book_part": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($book_part(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5))), 6),
  "book_parts": run_lib((a0,a1,a2,a3,a4) => run_loop($book_parts(a0,nat_in(a1),a2,nat_in(a3),nat_in(a4))), 5),
  "book_month": run_lib((a0,a1,a2,a3,a4) => run_loop($book_month(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "books": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($books(a0,a1,nat_in(a2),a3,nat_in(a4),nat_in(a5),nat_in(a6),nat_in(a7))), 8),
  "book_empty": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($book_empty(nat_in(a0),a1,nat_in(a2),a3,nat_in(a4),nat_in(a5),nat_in(a6),nat_in(a7))), 8),
  "books_first": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9) => run_loop($books_first(a0,a1,nat_in(a2),a3,nat_in(a4),nat_in(a5),nat_in(a6),nat_in(a7),nat_in(a8),nat_in(a9))), 10),
  "owed_close": run_lib((a0,a1,a2,a3,a4) => run_loop($owed_close(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "owed_in": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11) => run_loop($owed_in(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5),a6,a7,nat_in(a8),nat_in(a9),nat_in(a10),nat_in(a11))), 12),
  "any_settle": run_lib((a0) => run_loop($any_settle(a0)), 1),
  "any_part": run_lib((a0) => run_loop($any_part(a0)), 1),
  "all_sums": run_lib((a0) => run_loop($all_sums(a0)), 1),
  "any_sum": run_lib((a0) => run_loop($any_sum(a0)), 1),
  "sums": run_lib((a0) => run_loop($sums(a0)), 1),
  "full_pick": run_lib((a0,a1,a2,a3,a4) => run_loop($full_pick(a0,a1,a2,a3,a4)), 5),
  "full_of": run_lib((a0) => run_loop($full_of(a0)), 1),
  "is_full": run_lib((a0) => run_loop($is_full(a0)), 1),
  "cut_off": run_lib((a0,a1) => run_loop($cut_off(a0,a1)), 2),
  "all_paid_to": run_lib((a0,a1) => run_loop($all_paid_to(a0,a1)), 2),
  "any_paid": run_lib((a0) => run_loop($any_paid(a0)), 1),
  "paid_total": run_lib((a0) => run_loop($paid_total(a0)), 1),
  "still_due": run_lib((a0,a1) => run_loop($still_due(a0,a1)), 2),
  "option_pick": run_lib((a0,a1) => run_loop($option_pick(a0,a1)), 2),
  "has_rows": run_lib((a0) => run_loop($has_rows(a0)), 1),
  "option_of": run_lib((a0,a1,a2) => run_loop($option_of(a0,a1,a2)), 3),
  "refused": run_lib((a0) => run_loop($refused(a0)), 1),
  "prep_bad": run_lib((a0) => run_loop($prep_bad(a0)), 1),
  "prep_levels": run_lib((a0,a1,a2,a3) => run_loop($prep_levels(a0,a1,a2,nat_in(a3))), 4),
  "prep_even": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($prep_even(a0,a1,a2,nat_in(a3),nat_in(a4),nat_in(a5),a6,a7)), 8),
  "prep_rows": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($prep_rows(a0,a1,a2,nat_in(a3),nat_in(a4),nat_in(a5),a6,a7)), 8),
  "made_bad": run_lib((a0) => run_loop($made_bad(a0)), 1),
  "period_ok": run_lib((a0) => run_loop($period_ok(a0)), 1),
  "parts_ok": run_lib((a0,a1,a2) => run_loop($parts_ok(a0,a1,a2)), 3),
  "counted_parts": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($counted_parts(a0,a1,a2,a3,nat_in(a4),a5)), 6),
  "balance_with": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9) => run_loop($balance_with(a0,a1,nat_in(a2),nat_in(a3),a4,a5,nat_in(a6),nat_in(a7),nat_in(a8),nat_in(a9))), 10),
  "balance_on": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9) => run_loop($balance_on(a0,a1,a2,a3,a4,nat_in(a5),nat_in(a6),a7,a8,a9)), 10),
  "apr_side": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9) => run_loop($apr_side(a0,a1,a2,a3,a4,nat_in(a5),nat_in(a6),a7,a8,a9)), 10),
  "full_line": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($full_line(a0,a1,a2,nat_in(a3),nat_in(a4),nat_in(a5))), 6),
  "full_made": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($full_made(a0,a1,a2,nat_in(a3),nat_in(a4),nat_in(a5),nat_in(a6))), 7),
  "full_sides": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11) => run_loop($full_sides(a0,a1,a2,a3,a4,a5,a6,a7,nat_in(a8),nat_in(a9),nat_in(a10),nat_in(a11))), 12),
  "full_worked": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16) => run_loop($full_worked(a0,a1,a2,a3,a4,a5,nat_in(a6),a7,a8,a9,a10,a11,nat_in(a12),a13,nat_in(a14),nat_in(a15),nat_in(a16))), 17),
  "full_if": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17) => run_loop($full_if(a0,a1,a2,a3,a4,a5,a6,a7,a8,nat_in(a9),a10,a11,a12,nat_in(a13),nat_in(a14),nat_in(a15),nat_in(a16),nat_in(a17))), 18),
  "full_at": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16) => run_loop($full_at(a0,a1,a2,a3,a4,a5,a6,a7,nat_in(a8),a9,a10,a11,nat_in(a12),nat_in(a13),nat_in(a14),nat_in(a15),nat_in(a16))), 17),
  "made_from": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13) => run_loop($made_from(a0,a1,a2,a3,a4,a5,a6,a7,nat_in(a8),nat_in(a9),nat_in(a10),nat_in(a11),nat_in(a12),nat_in(a13))), 14),
  "counted_of": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($counted_of(a0,a1,a2,a3,a4,a5)), 6),
  "plus_opt": run_lib((a0,a1) => run_loop($plus_opt(nat_in(a0),a1)), 2),
  "with_fee": run_lib((a0,a1,a2,a3) => run_loop($with_fee(a0,a1,nat_in(a2),a3)), 4),
  "total_short": run_lib((a0,a1,a2) => run_loop($total_short(a0,a1,nat_in(a2))), 3),
  "working_rows": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($working_rows(a0,nat_in(a1),nat_in(a2),a3,a4,a5,a6)), 7),
  "tallied": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13) => run_loop($tallied(nat_in(a0),a1,a2,a3,a4,a5,nat_in(a6),a7,a8,nat_in(a9),nat_in(a10),nat_in(a11),nat_in(a12),a13)), 14),
  "summed": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15) => run_loop($summed(a0,a1,a2,a3,a4,a5,a6,a7,a8,nat_in(a9),a10,nat_in(a11),nat_in(a12),nat_in(a13),nat_in(a14),a15)), 16),
  "of_made": run_lib((a0,a1,a2,a3,a4) => run_loop($of_made(a0,a1,a2,a3,a4)), 5),
  "part_alone_of": run_lib((a0) => run_loop($part_alone_of(a0)), 1),
  "made_of": run_lib((a0,a1,a2,a3,a4) => run_loop($made_of(a0,a1,a2,nat_in(a3),nat_in(a4))), 5),
  "of_prep": run_lib((a0,a1) => run_loop($of_prep(a0,a1)), 2),
  "prep_option": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11) => run_loop($prep_option(a0,a1,a2,nat_in(a3),a4,nat_in(a5),nat_in(a6),nat_in(a7),a8,a9,nat_in(a10),nat_in(a11))), 12),
  "fig_a": run_lib((a0) => run_loop($fig_a(a0)), 1),
  "fig_b": run_lib((a0) => run_loop($fig_b(a0)), 1),
  "is_fig": run_lib((a0) => run_loop($is_fig(a0)), 1),
  "hy_of": run_lib((a0) => run_loop($hy_of(a0)), 1),
  "c_of": run_lib((a0) => run_loop($c_of(a0)), 1),
  "market_rate": run_lib((a0,a1,a2) => run_loop($market_rate(a0,nat_in(a1),a2)), 3),
  "work_out": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9) => run_loop($work_out(a0,a1,a2,nat_in(a3),a4,a5,a6,a7,a8,a9)), 10),
  "with_hy": run_lib((a0,a1) => run_loop($with_hy(a0,a1)), 2),
  "apply_if": run_lib((a0,a1,a2) => run_loop($apply_if(a0,a1,a2)), 3),
  "comm_interest_of": run_lib((a0,a1) => run_loop($comm_interest_of(a0,nat_in(a1))), 2),
  "limit_pick": run_lib((a0,a1,a2) => run_loop($limit_pick(a0,a1,a2)), 3),
  "limit_of": run_lib((a0) => run_loop($limit_of(a0)), 1),
  "comm_of": run_lib((a0) => run_loop($comm_of(a0)), 1),
  "redress_of": run_lib((a0) => run_loop($redress_of(a0)), 1),
  "finished": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($finished(a0,a1,a2,a3,nat_in(a4),nat_in(a5),a6,a7)), 8),
  "got_if": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10) => run_loop($got_if(a0,a1,a2,a3,nat_in(a4),a5,a6,a7,a8,a9,a10)), 11),
  "over_schedule": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9) => run_loop($over_schedule(a0,a1,a2,a3,nat_in(a4),a5,a6,a7,a8,a9)), 10),
  "by_option": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8) => run_loop($by_option(nat_in(a0),a1,a2,a3,a4,a5,a6,a7,a8)), 9),
  "scheduled_cf": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($scheduled_cf(a0,a1,a2,a3,a4,a5,a6)), 7),
  "scheduled": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($scheduled(a0,a1,a2,a3,a4,a5)), 6),
};
