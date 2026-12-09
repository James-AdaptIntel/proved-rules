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

function $Nat_is_eq(_a_0, _b_0) {
  return $Cmp_is_eq(cmp_new(_a_0, _b_0));
}

function $Nat_mod(_a_0, _b_0) {
  return $Pair_snd(nat_divmod(_a_0, _b_0));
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

function $Pair_snd(_p_0) {
  const _b_0 = _p_0["snd"];
  return _b_0;
}

function $Pair_fst(_p_0) {
  const _a_0 = _p_0["fst"];
  return _a_0;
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
const $$cfg = $cfg;export default {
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
};
