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

function $______base_DATE_next(_weekday_0) {
  return TAB_0[Math.min(_weekday_0, 6)];
}

function $______base_DATE_shift(_days_0, _weekday_0) {
  if (_days_0 == 0) {
    return _weekday_0;
  } else {
    const _fewer_0 = (_days_0 - 1);
    return $______base_DATE_next($$______base_DATE_shift(_fewer_0, _weekday_0));
  }
}

function $______base_DATE_leap(_year_0) {
  const _x_0 = $$Nat_is_eq($$Nat_mod(_year_0, (400 )), 0);
  const _x_1 = $$Bool_and($$Nat_is_eq($$Nat_mod(_year_0, 4), 0), $$Bool_not($$Nat_is_eq($$Nat_mod(_year_0, 100), 0)));
  return (_x_0 || _x_1);
}

function $______base_DATE_february(_leap_0) {
  if (_leap_0) {
    return 29;
  } else {
    return 28;
  }
}

function $______base_DATE_from_zero(_month_0) {
  if (_month_0 == 0) {
    return 0;
  } else {
    const _earlier_0 = (_month_0 - 1);
    return _earlier_0;
  }
}

function $______base_DATE_month_length(_month_0, _leap_0) {
  if (_month_0 == 0) {
    return 31;
  } else if (_month_0 == 1) {
    return $______base_DATE_february(_leap_0);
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

function $______base_DATE_days_before_month(_month_0, _leap_0) {
  if (_month_0 == 0) {
    return 0;
  } else {
    const _earlier_0 = (_month_0 - 1);
    const _x_0 = $$______base_DATE_month_length(_earlier_0, _leap_0);
    const _x_1 = $$______base_DATE_days_before_month(_earlier_0, _leap_0);
    return nat_chk(_x_0 + _x_1);
  }
}

function $______base_DATE_year_shift(_leap_0) {
  if (_leap_0) {
    return 2;
  } else {
    return 1;
  }
}

function $______base_DATE_eve(_years_0) {
  if (_years_0 == 0) {
    return 4;
  } else {
    const _fewer_0 = (_years_0 - 1);
    return $______base_DATE_shift($$______base_DATE_year_shift($$______base_DATE_leap(_fewer_0)), $$______base_DATE_eve(_fewer_0));
  }
}

function $______base_DATE_weekday(_date_0) {
  const _year_0 = _date_0["year"];
  const _month_0 = _date_0["month"];
  const _day_0 = _date_0["day"];
  const _x_0 = $$______base_DATE_days_before_month($$______base_DATE_from_zero(_month_0), $$______base_DATE_leap(_year_0));
  return $______base_DATE_shift(nat_chk(_day_0 + _x_0), $$______base_DATE_eve(_year_0));
}

function $______base_DATE_roll(_more_days_0, _more_months_0, _year_0, _month_0, _day_0) {
  if (_more_days_0) {
    return {$: "Date", "year": _year_0, "month": _month_0, "day": nat_chk(_day_0 + 1)};
  } else {
    if (_more_months_0) {
      return {$: "Date", "year": _year_0, "month": nat_chk(_month_0 + 1), "day": 1};
    } else {
      return {$: "Date", "year": nat_chk(_year_0 + 1), "month": 1, "day": 1};
    }
  }
}

function $______base_DATE_tomorrow(_date_0) {
  const _year_0 = _date_0["year"];
  const _month_0 = _date_0["month"];
  const _day_0 = _date_0["day"];
  const _x_0 = $$______base_DATE_month_length($$______base_DATE_from_zero(_month_0), $$______base_DATE_leap(_year_0));
  return $______base_DATE_roll((_day_0 < _x_0), (_month_0 < 12), _year_0, _month_0, _day_0);
}

function $______base_DATE_ahead($0, $1) {
  for (;;) {
    {
      const _days_0 = $0;
      const _date_0 = $1;
      if (_days_0 == 0) {
        return _date_0;
      } else {
        const _fewer_0 = (_days_0 - 1);
        $0 = _fewer_0;
        $1 = $$______base_DATE_tomorrow(_date_0);
        continue;
      }
    }
  }
}

function $______base_DATE_same(_a_0, _b_0) {
  const _year_a_0 = _a_0["year"];
  const _month_a_0 = _a_0["month"];
  const _day_a_0 = _a_0["day"];
  const _year_b_0 = _b_0["year"];
  const _month_b_0 = _b_0["month"];
  const _day_b_0 = _b_0["day"];
  return $Bool_and($$Nat_is_eq(_year_a_0, _year_b_0), $$Bool_and($$Nat_is_eq(_month_a_0, _month_b_0), $$Nat_is_eq(_day_a_0, _day_b_0)));
}

function $______base_DATE_earlier(_a_0, _b_0) {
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

function $______base_DATE_no_later(_a_0, _b_0) {
  return $Bool_not($$______base_DATE_earlier(_b_0, _a_0));
}

function $______base_DATE_real(_date_0) {
  const _year_0 = _date_0["year"];
  const _month_0 = _date_0["month"];
  const _day_0 = _date_0["day"];
  return $Bool_and($$Nat_is_le(1, _month_0), $$Bool_and($$Nat_is_le(_month_0, 12), $$Bool_and($$Nat_is_le(1, _day_0), $$Nat_is_le(_day_0, $$______base_DATE_month_length($$______base_DATE_from_zero(_month_0), $$______base_DATE_leap(_year_0))))));
}

function $______base_DATE_weekend(_weekday_0) {
  return $Nat_is_le(5, _weekday_0);
}

function $______base_DATE_listed(_date_0, _holidays_0) {
  if (_holidays_0.$ === "Nil") {
    return false;
  } else {
    const _holiday_0 = _holidays_0["head"];
    const _rest_0 = _holidays_0["tail"];
    const _x_0 = $$______base_DATE_same(_date_0, _holiday_0);
    const _x_1 = $$______base_DATE_listed(_date_0, _rest_0);
    return (_x_0 || _x_1);
  }
}

function $______base_DATE_business(_weekday_0, _date_0, _holidays_0) {
  const _x_0 = $$______base_DATE_weekend(_weekday_0);
  const _x_1 = $$______base_DATE_listed(_date_0, _holidays_0);
  return $Bool_not((_x_0 || _x_1));
}

function $______base_DATE_after(_found_0) {
  if (_found_0 == 0) {
    return 0;
  } else {
    return nat_chk(_found_0 + 1);
  }
}

function $______base_DATE_nth(_flags_0, _wanted_0) {
  if (_flags_0.$ === "Nil") {
    return 0;
  } else {
    const _t_0 = _flags_0["head"];
    if (!_t_0) {
      const _rest_0 = _flags_0["tail"];
      return $______base_DATE_after($$______base_DATE_nth(_rest_0, _wanted_0));
    } else {
      const _rest_1 = _flags_0["tail"];
      if (_wanted_0 == 0) {
        return 0;
      } else if (_wanted_0 == 1) {
        return 1;
      } else {
        const _others_0 = (_wanted_0 - 2);
        return $______base_DATE_after($$______base_DATE_nth(_rest_1, nat_chk(_others_0 + 1)));
      }
    }
  }
}

function $ahead(_days_0, _date_0) {
  return $______base_DATE_ahead(_days_0, _date_0);
}

function $stopped_by(_date_0, _pause_0) {
  const _requested_0 = _pause_0["requested"];
  const _waiting_0 = _pause_0["waiting"];
  const _answered_0 = _pause_0["answered"];
  const _x_0 = $$______base_DATE_earlier(_date_0, _answered_0);
  return $Bool_and($$______base_DATE_no_later(_requested_0, _date_0), (_waiting_0 || _x_0));
}

function $stopped(_date_0, _pauses_0) {
  if (_pauses_0.$ === "Nil") {
    return false;
  } else {
    const _pause_0 = _pauses_0["head"];
    const _rest_0 = _pauses_0["tail"];
    const _x_0 = $$stopped_by(_date_0, _pause_0);
    const _x_1 = $$stopped(_date_0, _rest_0);
    return (_x_0 || _x_1);
  }
}

function $counts(_weekday_0, _date_0, _holidays_0, _pauses_0) {
  return $Bool_and($$______base_DATE_business(_weekday_0, _date_0, _holidays_0), $$Bool_not($$stopped(_date_0, _pauses_0)));
}

function $flags(_days_0, _date_0, _weekday_0, _holidays_0, _pauses_0) {
  if (_days_0 == 0) {
    return {$: "Nil"};
  } else {
    const _fewer_0 = (_days_0 - 1);
    return {$: "Con", "head": $$counts($$______base_DATE_next(_weekday_0), $$______base_DATE_tomorrow(_date_0), _holidays_0, _pauses_0), "tail": $$flags(_fewer_0, $$______base_DATE_tomorrow(_date_0), $$______base_DATE_next(_weekday_0), _holidays_0, _pauses_0)};
  }
}

function $close_days(_reported_0, _holidays_0) {
  return $______base_DATE_nth($$flags((366 ), _reported_0, $$______base_DATE_weekday(_reported_0), _holidays_0, {$: "Nil"}), 35);
}

function $pay_days(_reported_0, _holidays_0, _pauses_0) {
  return $______base_DATE_nth($$flags($$close_days(_reported_0, _holidays_0), _reported_0, $$______base_DATE_weekday(_reported_0), _holidays_0, _pauses_0), 5);
}

function $either(_pay_0, _close_0) {
  if (_pay_0 == 0) {
    return _close_0;
  } else {
    return (_pay_0 < _close_0 ? _pay_0 : _close_0);
  }
}

function $limit_days(_reported_0, _holidays_0, _pauses_0) {
  return $either($$pay_days(_reported_0, _holidays_0, _pauses_0), $$close_days(_reported_0, _holidays_0));
}

function $contribution_days(_notified_0, _holidays_0) {
  return $______base_DATE_nth($$flags((366 ), _notified_0, $$______base_DATE_weekday(_notified_0), _holidays_0, {$: "Nil"}), 5);
}

function $found(_days_0) {
  return (0 < _days_0);
}

function $in_time(_done_0, _days_0, _start_0) {
  return $______base_DATE_no_later(_done_0, $$______base_DATE_ahead(_days_0, _start_0));
}

function $england_and_wales() {
  return {$: "Con", "head": {$: "Date", "year": 24, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 24, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 4, "day": 18}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 4, "day": 21}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 5, "day": 5}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 5, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 8, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 4, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 4, "day": 6}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 5, "day": 4}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 5, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 8, "day": 31}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 12, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 3, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 3, "day": 29}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 5, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 5, "day": 31}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 8, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 12, "day": 27}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 12, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 1, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 4, "day": 14}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 4, "day": 17}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 5, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 5, "day": 29}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 8, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 3, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 4, "day": 2}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 5, "day": 7}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 5, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 8, "day": 27}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 12, "day": 26}, "tail": {$: "Nil"}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}};
}

function $scotland() {
  return {$: "Con", "head": {$: "Date", "year": 24, "month": 12, "day": 2}, "tail": {$: "Con", "head": {$: "Date", "year": 24, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 24, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 1, "day": 2}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 4, "day": 18}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 5, "day": 5}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 5, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 8, "day": 4}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 12, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 1, "day": 2}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 4, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 5, "day": 4}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 5, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 6, "day": 15}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 8, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 11, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 12, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 1, "day": 4}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 3, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 5, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 5, "day": 31}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 8, "day": 2}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 11, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 12, "day": 27}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 12, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 1, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 1, "day": 4}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 4, "day": 14}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 5, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 5, "day": 29}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 8, "day": 7}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 11, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 1, "day": 2}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 3, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 5, "day": 7}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 5, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 8, "day": 6}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 11, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 12, "day": 26}, "tail": {$: "Nil"}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}};
}

function $northern_ireland() {
  return {$: "Con", "head": {$: "Date", "year": 24, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 24, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 3, "day": 17}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 4, "day": 18}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 4, "day": 21}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 5, "day": 5}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 5, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 7, "day": 14}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 8, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 25, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 3, "day": 17}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 4, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 4, "day": 6}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 5, "day": 4}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 5, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 7, "day": 13}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 8, "day": 31}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 26, "month": 12, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 3, "day": 17}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 3, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 3, "day": 29}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 5, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 5, "day": 31}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 7, "day": 12}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 8, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 12, "day": 27}, "tail": {$: "Con", "head": {$: "Date", "year": 27, "month": 12, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 1, "day": 3}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 3, "day": 17}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 4, "day": 14}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 4, "day": 17}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 5, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 5, "day": 29}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 7, "day": 12}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 8, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 28, "month": 12, "day": 26}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 1, "day": 1}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 3, "day": 19}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 3, "day": 30}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 4, "day": 2}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 5, "day": 7}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 5, "day": 28}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 7, "day": 12}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 8, "day": 27}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 12, "day": 25}, "tail": {$: "Con", "head": {$: "Date", "year": 29, "month": 12, "day": 26}, "tail": {$: "Nil"}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}};
}

function $put_together(_before_0, _after_0) {
  if (_before_0.$ === "Nil") {
    return _after_0;
  } else {
    const _date_0 = _before_0["head"];
    const _rest_0 = _before_0["tail"];
    return {$: "Con", "head": _date_0, "tail": $$put_together(_rest_0, _after_0)};
  }
}

function $holidays_on_file() {
  return $put_together($$england_and_wales(), $$put_together($$scotland(), $$northern_ireland()));
}

function $last_year_on_file() {
  return 29;
}

function $last_day_on_file() {
  return {$: "Date", "year": $$last_year_on_file(), "month": 12, "day": 31};
}

function $covered_by_the_list(_day_0) {
  const _year_0 = _day_0["year"];
  return $Nat_is_le(_year_0, $$last_year_on_file());
}

function $kept(_covered_0, _days_0) {
  if (_covered_0) {
    return _days_0;
  } else {
    return 0;
  }
}

function $within_the_list(_days_0, _start_0) {
  return $kept($$covered_by_the_list($$______base_DATE_ahead(_days_0, _start_0)), _days_0);
}

function $close_days_on_file(_reported_0) {
  return $within_the_list($$close_days(_reported_0, $$holidays_on_file()), _reported_0);
}

function $contribution_days_on_file(_notified_0) {
  return $within_the_list($$contribution_days(_notified_0, $$holidays_on_file()), _notified_0);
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

function $Nat_is_le(_a_0, _b_0) {
  return $Cmp_is_le(cmp_new(_a_0, _b_0));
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

function $Cmp_is_le(_c_0) {
  if (_c_0.$ === "GT") {
    return false;
  } else {
    return true;
  }
}

const $$______base_DATE_shift = $______base_DATE_shift;
const $$Nat_mod = $Nat_mod;
const $$Nat_is_eq = $Nat_is_eq;
const $$Bool_not = $Bool_not;
const $$Bool_and = $Bool_and;
const $$______base_DATE_month_length = $______base_DATE_month_length;
const $$______base_DATE_days_before_month = $______base_DATE_days_before_month;
const $$______base_DATE_leap = $______base_DATE_leap;
const $$______base_DATE_year_shift = $______base_DATE_year_shift;
const $$______base_DATE_eve = $______base_DATE_eve;
const $$______base_DATE_from_zero = $______base_DATE_from_zero;
const $$______base_DATE_tomorrow = $______base_DATE_tomorrow;
const $$______base_DATE_earlier = $______base_DATE_earlier;
const $$Nat_is_le = $Nat_is_le;
const $$______base_DATE_same = $______base_DATE_same;
const $$______base_DATE_listed = $______base_DATE_listed;
const $$______base_DATE_weekend = $______base_DATE_weekend;
const $$______base_DATE_nth = $______base_DATE_nth;
const $$______base_DATE_no_later = $______base_DATE_no_later;
const $$stopped_by = $stopped_by;
const $$stopped = $stopped;
const $$______base_DATE_business = $______base_DATE_business;
const $$______base_DATE_next = $______base_DATE_next;
const $$counts = $counts;
const $$flags = $flags;
const $$______base_DATE_weekday = $______base_DATE_weekday;
const $$close_days = $close_days;
const $$pay_days = $pay_days;
const $$______base_DATE_ahead = $______base_DATE_ahead;
const $$put_together = $put_together;
const $$england_and_wales = $england_and_wales;
const $$scotland = $scotland;
const $$northern_ireland = $northern_ireland;
const $$last_year_on_file = $last_year_on_file;
const $$covered_by_the_list = $covered_by_the_list;
const $$holidays_on_file = $holidays_on_file;
const $$contribution_days = $contribution_days;
const TAB_0 = [1, 2, 3, 4, 5, 6, 0];export default {
  "../../base/DATE:next": run_lib((a0) => run_loop($______base_DATE_next(nat_in(a0))), 1),
  "../../base/DATE:shift": run_lib((a0,a1) => run_loop($______base_DATE_shift(nat_in(a0),nat_in(a1))), 2),
  "../../base/DATE:leap": run_lib((a0) => run_loop($______base_DATE_leap(nat_in(a0))), 1),
  "../../base/DATE:february": run_lib((a0) => run_loop($______base_DATE_february(a0)), 1),
  "../../base/DATE:from_zero": run_lib((a0) => run_loop($______base_DATE_from_zero(nat_in(a0))), 1),
  "../../base/DATE:month_length": run_lib((a0,a1) => run_loop($______base_DATE_month_length(nat_in(a0),a1)), 2),
  "../../base/DATE:days_before_month": run_lib((a0,a1) => run_loop($______base_DATE_days_before_month(nat_in(a0),a1)), 2),
  "../../base/DATE:year_shift": run_lib((a0) => run_loop($______base_DATE_year_shift(a0)), 1),
  "../../base/DATE:eve": run_lib((a0) => run_loop($______base_DATE_eve(nat_in(a0))), 1),
  "../../base/DATE:weekday": run_lib((a0) => run_loop($______base_DATE_weekday(a0)), 1),
  "../../base/DATE:roll": run_lib((a0,a1,a2,a3,a4) => run_loop($______base_DATE_roll(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "../../base/DATE:tomorrow": run_lib((a0) => run_loop($______base_DATE_tomorrow(a0)), 1),
  "../../base/DATE:ahead": run_lib((a0,a1) => run_loop($______base_DATE_ahead(nat_in(a0),a1)), 2),
  "../../base/DATE:same": run_lib((a0,a1) => run_loop($______base_DATE_same(a0,a1)), 2),
  "../../base/DATE:earlier": run_lib((a0,a1) => run_loop($______base_DATE_earlier(a0,a1)), 2),
  "../../base/DATE:no_later": run_lib((a0,a1) => run_loop($______base_DATE_no_later(a0,a1)), 2),
  "../../base/DATE:real": run_lib((a0) => run_loop($______base_DATE_real(a0)), 1),
  "../../base/DATE:weekend": run_lib((a0) => run_loop($______base_DATE_weekend(nat_in(a0))), 1),
  "../../base/DATE:listed": run_lib((a0,a1) => run_loop($______base_DATE_listed(a0,a1)), 2),
  "../../base/DATE:business": run_lib((a0,a1,a2) => run_loop($______base_DATE_business(nat_in(a0),a1,a2)), 3),
  "../../base/DATE:after": run_lib((a0) => run_loop($______base_DATE_after(nat_in(a0))), 1),
  "../../base/DATE:nth": run_lib((a0,a1) => run_loop($______base_DATE_nth(a0,nat_in(a1))), 2),
  "ahead": run_lib((a0,a1) => run_loop($ahead(nat_in(a0),a1)), 2),
  "stopped_by": run_lib((a0,a1) => run_loop($stopped_by(a0,a1)), 2),
  "stopped": run_lib((a0,a1) => run_loop($stopped(a0,a1)), 2),
  "counts": run_lib((a0,a1,a2,a3) => run_loop($counts(nat_in(a0),a1,a2,a3)), 4),
  "flags": run_lib((a0,a1,a2,a3,a4) => run_loop($flags(nat_in(a0),a1,nat_in(a2),a3,a4)), 5),
  "close_days": run_lib((a0,a1) => run_loop($close_days(a0,a1)), 2),
  "pay_days": run_lib((a0,a1,a2) => run_loop($pay_days(a0,a1,a2)), 3),
  "either": run_lib((a0,a1) => run_loop($either(nat_in(a0),nat_in(a1))), 2),
  "limit_days": run_lib((a0,a1,a2) => run_loop($limit_days(a0,a1,a2)), 3),
  "contribution_days": run_lib((a0,a1) => run_loop($contribution_days(a0,a1)), 2),
  "found": run_lib((a0) => run_loop($found(nat_in(a0))), 1),
  "in_time": run_lib((a0,a1,a2) => run_loop($in_time(a0,nat_in(a1),a2)), 3),
  "england_and_wales": run_lib(() => run_loop($england_and_wales()), 0),
  "scotland": run_lib(() => run_loop($scotland()), 0),
  "northern_ireland": run_lib(() => run_loop($northern_ireland()), 0),
  "put_together": run_lib((a0,a1) => run_loop($put_together(a0,a1)), 2),
  "holidays_on_file": run_lib(() => run_loop($holidays_on_file()), 0),
  "last_year_on_file": run_lib(() => run_loop($last_year_on_file()), 0),
  "last_day_on_file": run_lib(() => run_loop($last_day_on_file()), 0),
  "covered_by_the_list": run_lib((a0) => run_loop($covered_by_the_list(a0)), 1),
  "kept": run_lib((a0,a1) => run_loop($kept(a0,nat_in(a1))), 2),
  "within_the_list": run_lib((a0,a1) => run_loop($within_the_list(nat_in(a0),a1)), 2),
  "close_days_on_file": run_lib((a0) => run_loop($close_days_on_file(a0)), 1),
  "contribution_days_on_file": run_lib((a0) => run_loop($contribution_days_on_file(a0)), 1),
};
