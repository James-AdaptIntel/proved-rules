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

function $months(_year_0, _month_0) {
  const _x_0 = nat_chk(_year_0 * 12);
  return nat_chk(_x_0 + _month_0);
}

function $not_after(_month_a_0, _day_a_0, _month_b_0, _day_b_0) {
  const _x_0 = (_month_a_0 < _month_b_0);
  const _x_1 = $$Bool_and($$Nat_is_eq(_month_a_0, _month_b_0), $$Nat_is_le(_day_a_0, _day_b_0));
  return (_x_0 || _x_1);
}

function $no_later(_a_0, _b_0) {
  const _year_a_0 = _a_0["year"];
  const _month_a_0 = _a_0["month"];
  const _day_a_0 = _a_0["day"];
  const _year_b_0 = _b_0["year"];
  const _month_b_0 = _b_0["month"];
  const _day_b_0 = _b_0["day"];
  return $not_after($$months(_year_a_0, _month_a_0), _day_a_0, $$months(_year_b_0, _month_b_0), _day_b_0);
}

function $within(_reported_0, _made_0) {
  const _reported_year_0 = _reported_0["year"];
  const _reported_month_0 = _reported_0["month"];
  const _reported_day_0 = _reported_0["day"];
  const _year_0 = _made_0["year"];
  const _month_0 = _made_0["month"];
  const _day_0 = _made_0["day"];
  const _x_0 = $$months(_year_0, _month_0);
  return $not_after($$months(_reported_year_0, _reported_month_0), _reported_day_0, nat_chk(13 + _x_0), _day_0);
}

function $the_later(_not_later_0, _a_0, _b_0) {
  if (_not_later_0) {
    return _b_0;
  } else {
    return _a_0;
  }
}

function $later(_a_0, _b_0) {
  return $the_later($$no_later(_a_0, _b_0), _a_0, _b_0);
}

function $before_the_start(_made_0) {
  const _year_0 = _made_0["year"];
  const _month_0 = _made_0["month"];
  const _day_0 = _made_0["day"];
  const _x_0 = (2024 );
  const _x_1 = (_month_0 < 10);
  const _x_2 = $$Bool_and($$Nat_is_eq(_month_0, 10), (_day_0 < 7));
  const _x_3 = (_year_0 < _x_0);
  const _x_4 = $$Bool_and($$Nat_is_eq(_year_0, (2024 )), (_x_1 || _x_2));
  return (_x_3 || _x_4);
}

function $figures_cover(_reported_0) {
  const _year_0 = _reported_0["year"];
  const _month_0 = _reported_0["month"];
  const _day_0 = _reported_0["day"];
  const _x_0 = (2024 );
  const _x_1 = (10 < _month_0);
  const _x_2 = $$Bool_and($$Nat_is_eq(10, _month_0), $$Nat_is_le(7, _day_0));
  const _x_3 = (_x_0 < _year_0);
  const _x_4 = $$Bool_and($$Nat_is_eq((2024 ), _year_0), (_x_1 || _x_2));
  return (_x_3 || _x_4);
}

function $figures_from() {
  return {$: "Date", "year": (2024 ), "month": 10, "day": 7};
}

function $pence_in_a_pound() {
  return 100;
}

function $a_thousand() {
  const _x_0 = nat_chk(10 * 10);
  return nat_chk(10 * _x_0);
}

function $on_file_if(_covered_0, _figure_0) {
  if (_covered_0) {
    return _figure_0;
  } else {
    return 0;
  }
}

function $maximum_on_file(_reported_0, _pound_0) {
  const _x_0 = $$a_thousand();
  const _x_1 = nat_chk(_x_0 * _pound_0);
  return $on_file_if($$figures_cover(_reported_0), nat_chk(85 * _x_1));
}

function $maximum_excess_on_file(_reported_0, _pound_0) {
  return $on_file_if($$figures_cover(_reported_0), nat_chk(100 * _pound_0));
}

function $used(_figure_0, _on_file_0) {
  if (_figure_0.$ === "Given") {
    const _pence_0 = _figure_0["pence"];
    return _pence_0;
  } else {
    return _on_file_0;
  }
}

function $known(_figure_0, _covered_0) {
  if (_figure_0.$ === "Given") {
    return true;
  } else {
    return _covered_0;
  }
}

function $maximum_used(_reported_0, _figure_0, _pound_0) {
  return $used(_figure_0, $$maximum_on_file(_reported_0, _pound_0));
}

function $maximum_excess_used(_reported_0, _figure_0, _pound_0) {
  return $used(_figure_0, $$maximum_excess_on_file(_reported_0, _pound_0));
}

function $figure_known(_reported_0, _figure_0) {
  return $known(_figure_0, $$figures_cover(_reported_0));
}

function $made_on(_payment_0) {
  const _made_0 = _payment_0["made"];
  return _made_0;
}

function $pence_of(_payment_0) {
  const _pence_0 = _payment_0["pence"];
  return _pence_0;
}

function $firm_of(_payment_0) {
  const _firm_0 = _payment_0["firm"];
  return _firm_0;
}

function $lifts(_payment_0) {
  const _t_0 = _payment_0["found"];
  const _vulnerable_0 = _t_0["vulnerable"];
  const _impact_0 = _t_0["impact"];
  return $Bool_and(_vulnerable_0, _impact_0);
}

function $lifted(_payments_0) {
  if (_payments_0.$ === "Nil") {
    return false;
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    const _x_0 = $$lifts(_p_0);
    const _x_1 = $$lifted(_rest_0);
    return (_x_0 || _x_1);
  }
}

function $bars(_payment_0) {
  const _t_0 = _payment_0["found"];
  const _vulnerable_0 = _t_0["vulnerable"];
  const _affected_0 = _t_0["affected"];
  return $Bool_and(_vulnerable_0, _affected_0);
}

function $barred(_payments_0) {
  if (_payments_0.$ === "Nil") {
    return false;
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    const _x_0 = $$bars(_p_0);
    const _x_1 = $$barred(_rest_0);
    return (_x_0 || _x_1);
  }
}

function $last_of(_rest_0, _first_0) {
  if (_rest_0.$ === "Nil") {
    return _first_0;
  } else {
    const _p_0 = _rest_0["head"];
    const _more_0 = _rest_0["tail"];
    return $later(_first_0, $$last_of(_more_0, $$made_on(_p_0)));
  }
}

function $in_time(_reported_0, _payments_0) {
  if (_payments_0.$ === "Nil") {
    return false;
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    return $within(_reported_0, $$last_of(_rest_0, $$made_on(_p_0)));
  }
}

function $grounds(_lifted_0, _timely_0, _payment_0) {
  const _made_0 = _payment_0["made"];
  const _t_0 = _payment_0["found"];
  const _negligent_0 = _t_0["negligent"];
  const _party_0 = _t_0["party"];
  const _dishonest_0 = _t_0["dishonest"];
  const _dispute_0 = _t_0["dispute"];
  const _unlawful_0 = _t_0["unlawful"];
  const _vulnerable_0 = _t_0["vulnerable"];
  return {$: "Grounds", "consumer_standard_of_caution": $$Bool_and(_negligent_0, $$Bool_not((_lifted_0 || _vulnerable_0))), "party_to_the_fraud": _party_0, "claiming_dishonestly": _dishonest_0, "private_civil_dispute": _dispute_0, "unlawful_purpose": _unlawful_0, "reported_late": $$Bool_not(_timely_0), "before_7_october_2024": $$before_the_start(_made_0)};
}

function $none(_grounds_0) {
  const _consumer_standard_of_caution_0 = _grounds_0["consumer_standard_of_caution"];
  const _party_to_the_fraud_0 = _grounds_0["party_to_the_fraud"];
  const _claiming_dishonestly_0 = _grounds_0["claiming_dishonestly"];
  const _private_civil_dispute_0 = _grounds_0["private_civil_dispute"];
  const _unlawful_purpose_0 = _grounds_0["unlawful_purpose"];
  const _reported_late_0 = _grounds_0["reported_late"];
  const _before_7_october_2024_0 = _grounds_0["before_7_october_2024"];
  const _x_0 = (_reported_late_0 || _before_7_october_2024_0);
  const _x_1 = (_unlawful_purpose_0 || _x_0);
  const _x_2 = (_private_civil_dispute_0 || _x_1);
  const _x_3 = (_claiming_dishonestly_0 || _x_2);
  const _x_4 = (_party_to_the_fraud_0 || _x_3);
  return $Bool_not((_consumer_standard_of_caution_0 || _x_4));
}

function $reimbursable(_lifted_0, _timely_0, _payment_0) {
  return $none($$grounds(_lifted_0, _timely_0, _payment_0));
}

function $if_so(_so_0, _pence_0) {
  if (_so_0) {
    return _pence_0;
  } else {
    return 0;
  }
}

function $counted(_lifted_0, _timely_0, _payment_0) {
  const _made_0 = _payment_0["made"];
  const _pence_0 = _payment_0["pence"];
  const _firm_0 = _payment_0["firm"];
  const _found_0 = _payment_0["found"];
  return $if_so($$reimbursable(_lifted_0, _timely_0, {$: "Payment", "made": _made_0, "pence": _pence_0, "firm": _firm_0, "found": _found_0}), _pence_0);
}

function $add_to(_firm_0, _pence_0, _sent_0) {
  if (_firm_0 == 0) {
    if (_sent_0.$ === "Nil") {
      return {$: "Con", "head": _pence_0, "tail": {$: "Nil"}};
    } else {
      const _s_0 = _sent_0["head"];
      const _rest_0 = _sent_0["tail"];
      return {$: "Con", "head": nat_chk(_pence_0 + _s_0), "tail": _rest_0};
    }
  } else {
    const _f_0 = (_firm_0 - 1);
    if (_sent_0.$ === "Nil") {
      return {$: "Con", "head": 0, "tail": $$add_to(_f_0, _pence_0, {$: "Nil"})};
    } else {
      const _s_1 = _sent_0["head"];
      const _rest_1 = _sent_0["tail"];
      return {$: "Con", "head": _s_1, "tail": $$add_to(_f_0, _pence_0, _rest_1)};
    }
  }
}

function $tally(_lifted_0, _timely_0, _payments_0) {
  if (_payments_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    return $add_to($$firm_of(_p_0), $$counted(_lifted_0, _timely_0, _p_0), $$tally(_lifted_0, _timely_0, _rest_0));
  }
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

function $excess_allowed(_barred_0, _maximum_excess_0, _chosen_0) {
  if (_barred_0) {
    return 0;
  } else {
    return (_chosen_0 < _maximum_excess_0 ? _chosen_0 : _maximum_excess_0);
  }
}

function $amount(_barred_0, _maximum_0, _maximum_excess_0, _chosen_0, _value_0) {
  const _x_0 = $$capped(_maximum_0, _value_0);
  const _x_1 = $$excess_allowed(_barred_0, _maximum_excess_0, _chosen_0);
  return (_x_0 < _x_1 ? 0 : _x_0 - _x_1);
}

function $shared(_barred_0, _maximum_0, _maximum_excess_0, _value_0) {
  return $amount(_barred_0, _maximum_0, _maximum_excess_0, _maximum_excess_0, _value_0);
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

function $contribution(_base_0, _value_0, _sent_0) {
  if (_value_0 == 0) {
    return 0;
  } else {
    return $times_over(48, _base_0, _sent_0, nat_chk(2 * _value_0));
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

function $required(_barred_0, _maximum_0, _maximum_excess_0, _chosen_0, _sent_0) {
  return $amount(_barred_0, _maximum_0, _maximum_excess_0, _chosen_0, $$total(_sent_0));
}

function $excess_off(_barred_0, _maximum_0, _maximum_excess_0, _chosen_0, _sent_0) {
  const _x_0 = $$excess_allowed(_barred_0, _maximum_excess_0, _chosen_0);
  const _x_1 = $$capped(_maximum_0, $$total(_sent_0));
  return (_x_0 < _x_1 ? _x_0 : _x_1);
}

function $owed(_barred_0, _maximum_0, _maximum_excess_0, _sent_0) {
  return $contributions($$shared(_barred_0, _maximum_0, _maximum_excess_0, $$total(_sent_0)), $$total(_sent_0), _sent_0);
}

function $borne(_barred_0, _maximum_0, _maximum_excess_0, _chosen_0, _sent_0) {
  const _x_0 = $$required(_barred_0, _maximum_0, _maximum_excess_0, _chosen_0, _sent_0);
  const _x_1 = $$total($$owed(_barred_0, _maximum_0, _maximum_excess_0, _sent_0));
  return (_x_0 < _x_1 ? 0 : _x_0 - _x_1);
}

function $sent(_reported_0, _payments_0) {
  return $tally($$lifted(_payments_0), $$in_time(_reported_0, _payments_0), _payments_0);
}

function $each_grounds(_lifted_0, _timely_0, _payments_0) {
  if (_payments_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    return {$: "Con", "head": $$grounds(_lifted_0, _timely_0, _p_0), "tail": $$each_grounds(_lifted_0, _timely_0, _rest_0)};
  }
}

function $payment_grounds(_reported_0, _payments_0) {
  return $each_grounds($$lifted(_payments_0), $$in_time(_reported_0, _payments_0), _payments_0);
}

function $each_reimbursable(_lifted_0, _timely_0, _payments_0) {
  if (_payments_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    return {$: "Con", "head": $$reimbursable(_lifted_0, _timely_0, _p_0), "tail": $$each_reimbursable(_lifted_0, _timely_0, _rest_0)};
  }
}

function $payments_reimbursable(_reported_0, _payments_0) {
  return $each_reimbursable($$lifted(_payments_0), $$in_time(_reported_0, _payments_0), _payments_0);
}

function $claimed(_payments_0) {
  if (_payments_0.$ === "Nil") {
    return 0;
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    const _x_0 = $$pence_of(_p_0);
    const _x_1 = $$claimed(_rest_0);
    return nat_chk(_x_0 + _x_1);
  }
}

function $uncounted(_lifted_0, _timely_0, _payment_0) {
  const _made_0 = _payment_0["made"];
  const _pence_0 = _payment_0["pence"];
  const _firm_0 = _payment_0["firm"];
  const _found_0 = _payment_0["found"];
  return $if_so($$Bool_not($$reimbursable(_lifted_0, _timely_0, {$: "Payment", "made": _made_0, "pence": _pence_0, "firm": _firm_0, "found": _found_0})), _pence_0);
}

function $refused(_lifted_0, _timely_0, _payments_0) {
  if (_payments_0.$ === "Nil") {
    return 0;
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    const _x_0 = $$uncounted(_lifted_0, _timely_0, _p_0);
    const _x_1 = $$refused(_lifted_0, _timely_0, _rest_0);
    return nat_chk(_x_0 + _x_1);
  }
}

function $not_reimbursable(_reported_0, _payments_0) {
  return $refused($$lifted(_payments_0), $$in_time(_reported_0, _payments_0), _payments_0);
}

function $value(_reported_0, _payments_0) {
  return $total($$sent(_reported_0, _payments_0));
}

function $to_victim(_reported_0, _payments_0, _maximum_0, _maximum_excess_0, _chosen_0) {
  return $required($$barred(_payments_0), _maximum_0, _maximum_excess_0, _chosen_0, $$sent(_reported_0, _payments_0));
}

function $excess_taken(_reported_0, _payments_0, _maximum_0, _maximum_excess_0, _chosen_0) {
  return $excess_off($$barred(_payments_0), _maximum_0, _maximum_excess_0, _chosen_0, $$sent(_reported_0, _payments_0));
}

function $over_maximum(_reported_0, _payments_0, _maximum_0) {
  return $above_maximum(_maximum_0, $$value(_reported_0, _payments_0));
}

function $firms_owe(_reported_0, _payments_0, _maximum_0, _maximum_excess_0) {
  return $owed($$barred(_payments_0), _maximum_0, _maximum_excess_0, $$sent(_reported_0, _payments_0));
}

function $firms_owe_in_all(_reported_0, _payments_0, _maximum_0, _maximum_excess_0) {
  return $total($$firms_owe(_reported_0, _payments_0, _maximum_0, _maximum_excess_0));
}

function $sending_firm_bears(_reported_0, _payments_0, _maximum_0, _maximum_excess_0, _chosen_0) {
  return $borne($$barred(_payments_0), _maximum_0, _maximum_excess_0, _chosen_0, $$sent(_reported_0, _payments_0));
}

function $excess_refused(_barred_0, _maximum_excess_0, _chosen_0) {
  const _x_0 = $$excess_allowed(_barred_0, _maximum_excess_0, _chosen_0);
  return (_chosen_0 < _x_0 ? 0 : _chosen_0 - _x_0);
}

function $excess_over_the_limit(_barred_0, _maximum_excess_0, _chosen_0) {
  return $Bool_and($$Bool_not(_barred_0), (_maximum_excess_0 < _chosen_0));
}

function $excess_where_barred(_barred_0, _chosen_0) {
  return $Bool_and(_barred_0, (0 < _chosen_0));
}

function $more_than(_actual_0, _ruled_0) {
  return (_actual_0 < _ruled_0 ? 0 : _actual_0 - _ruled_0);
}

function $less_than(_actual_0, _ruled_0) {
  return (_ruled_0 < _actual_0 ? 0 : _ruled_0 - _actual_0);
}

function $agrees(_actual_0, _ruled_0) {
  return $Nat_is_eq(_actual_0, _ruled_0);
}

function $paid_short(_paid_0, _required_0) {
  const _x_0 = $$used(_paid_0, _required_0);
  return (_x_0 < _required_0);
}

function $claim_agrees(_paid_0, _required_0, _claimed_0, _owes_0) {
  return $Bool_and($$Bool_not($$paid_short(_paid_0, _required_0)), $$agrees(_claimed_0, _owes_0));
}

function $cap_when_short(_paid_0, _required_0, _owes_0) {
  const _x_0 = $$used(_paid_0, _required_0);
  const _x_1 = $$Nat_div((_x_0 < _required_0 ? _x_0 : _required_0), 2);
  return (_x_1 < _owes_0 ? _x_1 : _owes_0);
}

function $cap_on(_share_0, _owes_0) {
  const _x_0 = $$Nat_div(_share_0, 2);
  return (_x_0 < _owes_0 ? _x_0 : _owes_0);
}

function $settled_from(_paid_0, _sent_0, _value_0, _owes_0) {
  const _x_0 = (_value_0 < _sent_0 ? 0 : _value_0 - _sent_0);
  return $Nat_is_eq($$cap_on((_paid_0 < _x_0 ? 0 : _paid_0 - _x_0), _owes_0), $$cap_on(_paid_0, _owes_0));
}

function $cap_settled(_paid_0, _required_0, _sent_0, _value_0, _owes_0) {
  const _x_0 = $$used(_paid_0, _required_0);
  return $settled_from((_x_0 < _value_0 ? _x_0 : _value_0), _sent_0, _value_0, _owes_0);
}

function $rule_6_3_applies(_paid_0, _required_0) {
  return $Bool_not($$paid_short(_paid_0, _required_0));
}

function $within_if_short(_short_0, _so_far_0, _recovered_0, _value_0) {
  if (_short_0) {
    return $Nat_is_le(nat_chk(_so_far_0 + _recovered_0), _value_0);
  } else {
    return true;
  }
}

function $within_the_loss(_paid_0, _required_0, _recovered_0, _value_0) {
  return $within_if_short($$paid_short(_paid_0, _required_0), $$used(_paid_0, _required_0), _recovered_0, _value_0);
}

function $maximum_left(_maximum_0, _paid_before_0, _excess_before_0) {
  const _x_0 = nat_chk(_paid_before_0 + _excess_before_0);
  return (_maximum_0 < _x_0 ? 0 : _maximum_0 - _x_0);
}

function $linked_to_victim(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0) {
  return $required(true, $$maximum_left(_maximum_0, _paid_before_0, _excess_before_0), 0, 0, $$sent(_reported_0, _payments_0));
}

function $linked_over_maximum(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0) {
  return $above_maximum($$maximum_left(_maximum_0, _paid_before_0, _excess_before_0), $$value(_reported_0, _payments_0));
}

function $linked_firms_owe(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0) {
  return $owed(true, $$maximum_left(_maximum_0, _paid_before_0, _excess_before_0), 0, $$sent(_reported_0, _payments_0));
}

function $linked_firms_owe_in_all(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0) {
  return $total($$linked_firms_owe(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0));
}

function $linked_sending_firm_bears(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0) {
  return $borne(true, $$maximum_left(_maximum_0, _paid_before_0, _excess_before_0), 0, 0, $$sent(_reported_0, _payments_0));
}

function $paid_across(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0) {
  const _x_0 = $$linked_to_victim(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0);
  return nat_chk(_paid_before_0 + _x_0);
}

function $excess_on_a_linked_claim(_linked_0, _chosen_0) {
  return $Bool_and(_linked_0, (0 < _chosen_0));
}

function $excess_over_the_limit_on(_linked_0, _barred_0, _maximum_excess_0, _chosen_0) {
  if (_linked_0) {
    return false;
  } else {
    return $excess_over_the_limit(_barred_0, _maximum_excess_0, _chosen_0);
  }
}

function $linked_excess_allowed(_chosen_0) {
  return $excess_allowed(true, 0, _chosen_0);
}

function $linked_excess_refused(_chosen_0) {
  return $excess_refused(true, 0, _chosen_0);
}

function $linked_excess_taken(_reported_0, _payments_0, _maximum_0, _paid_before_0, _excess_before_0) {
  return $excess_off(true, $$maximum_left(_maximum_0, _paid_before_0, _excess_before_0), 0, 0, $$sent(_reported_0, _payments_0));
}

function $earlier_claims_over_the_maximum(_maximum_0, _paid_before_0, _excess_before_0) {
  const _x_0 = nat_chk(_paid_before_0 + _excess_before_0);
  return (_maximum_0 < _x_0);
}

function $earlier_excess_over_the_limit(_maximum_excess_0, _excess_before_0) {
  return (_maximum_excess_0 < _excess_before_0);
}

function $returned_to_receiving(_paid_0, _recovered_0, _contribution_0) {
  if (!_paid_0) {
    return 0;
  } else {
    const _x_0 = $$Nat_div(_recovered_0, 2);
    return (_x_0 < _contribution_0 ? _x_0 : _contribution_0);
  }
}

function $returned_to_sending(_paid_0, _recovered_0, _required_0, _contribution_0) {
  if (!_paid_0) {
    return 0;
  } else {
    const _x_0 = $$returned_to_receiving(true, _recovered_0, _contribution_0);
    const _x_1 = (_recovered_0 < _x_0 ? 0 : _recovered_0 - _x_0);
    const _x_2 = (_required_0 < _contribution_0 ? 0 : _required_0 - _contribution_0);
    return (_x_1 < _x_2 ? _x_1 : _x_2);
  }
}

function $returned_to_victim(_paid_0, _recovered_0, _required_0, _contribution_0) {
  const _x_0 = $$returned_to_receiving(_paid_0, _recovered_0, _contribution_0);
  const _x_1 = (_recovered_0 < _x_0 ? 0 : _recovered_0 - _x_0);
  const _x_2 = $$returned_to_sending(_paid_0, _recovered_0, _required_0, _contribution_0);
  return (_x_1 < _x_2 ? 0 : _x_1 - _x_2);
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

function $Nat_div(_a_0, _b_0) {
  return $Pair_fst(nat_divmod(_a_0, _b_0));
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

function $Pair_fst(_p_0) {
  const _a_0 = _p_0["fst"];
  return _a_0;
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
const $$months = $months;
const $$no_later = $no_later;
const $$figures_cover = $figures_cover;
const $$a_thousand = $a_thousand;
const $$maximum_on_file = $maximum_on_file;
const $$maximum_excess_on_file = $maximum_excess_on_file;
const $$lifts = $lifts;
const $$lifted = $lifted;
const $$bars = $bars;
const $$barred = $barred;
const $$made_on = $made_on;
const $$last_of = $last_of;
const $$before_the_start = $before_the_start;
const $$grounds = $grounds;
const $$reimbursable = $reimbursable;
const $$add_to = $add_to;
const $$firm_of = $firm_of;
const $$counted = $counted;
const $$tally = $tally;
const $$total = $total;
const $$capped = $capped;
const $$excess_allowed = $excess_allowed;
const $$Nat_div = $Nat_div;
const $$left_over = $left_over;
const $$times_over = $times_over;
const $$contribution = $contribution;
const $$contributions = $contributions;
const $$shared = $shared;
const $$required = $required;
const $$owed = $owed;
const $$in_time = $in_time;
const $$each_grounds = $each_grounds;
const $$each_reimbursable = $each_reimbursable;
const $$pence_of = $pence_of;
const $$claimed = $claimed;
const $$uncounted = $uncounted;
const $$refused = $refused;
const $$sent = $sent;
const $$value = $value;
const $$firms_owe = $firms_owe;
const $$used = $used;
const $$paid_short = $paid_short;
const $$agrees = $agrees;
const $$cap_on = $cap_on;
const $$maximum_left = $maximum_left;
const $$linked_firms_owe = $linked_firms_owe;
const $$linked_to_victim = $linked_to_victim;
const $$returned_to_receiving = $returned_to_receiving;
const $$returned_to_sending = $returned_to_sending;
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
  "months": run_lib((a0,a1) => run_loop($months(nat_in(a0),nat_in(a1))), 2),
  "not_after": run_lib((a0,a1,a2,a3) => run_loop($not_after(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "no_later": run_lib((a0,a1) => run_loop($no_later(a0,a1)), 2),
  "within": run_lib((a0,a1) => run_loop($within(a0,a1)), 2),
  "the_later": run_lib((a0,a1,a2) => run_loop($the_later(a0,a1,a2)), 3),
  "later": run_lib((a0,a1) => run_loop($later(a0,a1)), 2),
  "before_the_start": run_lib((a0) => run_loop($before_the_start(a0)), 1),
  "figures_cover": run_lib((a0) => run_loop($figures_cover(a0)), 1),
  "figures_from": run_lib(() => run_loop($figures_from()), 0),
  "pence_in_a_pound": run_lib(() => run_loop($pence_in_a_pound()), 0),
  "a_thousand": run_lib(() => run_loop($a_thousand()), 0),
  "on_file_if": run_lib((a0,a1) => run_loop($on_file_if(a0,nat_in(a1))), 2),
  "maximum_on_file": run_lib((a0,a1) => run_loop($maximum_on_file(a0,nat_in(a1))), 2),
  "maximum_excess_on_file": run_lib((a0,a1) => run_loop($maximum_excess_on_file(a0,nat_in(a1))), 2),
  "used": run_lib((a0,a1) => run_loop($used(a0,nat_in(a1))), 2),
  "known": run_lib((a0,a1) => run_loop($known(a0,a1)), 2),
  "maximum_used": run_lib((a0,a1,a2) => run_loop($maximum_used(a0,a1,nat_in(a2))), 3),
  "maximum_excess_used": run_lib((a0,a1,a2) => run_loop($maximum_excess_used(a0,a1,nat_in(a2))), 3),
  "figure_known": run_lib((a0,a1) => run_loop($figure_known(a0,a1)), 2),
  "made_on": run_lib((a0) => run_loop($made_on(a0)), 1),
  "pence_of": run_lib((a0) => run_loop($pence_of(a0)), 1),
  "firm_of": run_lib((a0) => run_loop($firm_of(a0)), 1),
  "lifts": run_lib((a0) => run_loop($lifts(a0)), 1),
  "lifted": run_lib((a0) => run_loop($lifted(a0)), 1),
  "bars": run_lib((a0) => run_loop($bars(a0)), 1),
  "barred": run_lib((a0) => run_loop($barred(a0)), 1),
  "last_of": run_lib((a0,a1) => run_loop($last_of(a0,a1)), 2),
  "in_time": run_lib((a0,a1) => run_loop($in_time(a0,a1)), 2),
  "grounds": run_lib((a0,a1,a2) => run_loop($grounds(a0,a1,a2)), 3),
  "none": run_lib((a0) => run_loop($none(a0)), 1),
  "reimbursable": run_lib((a0,a1,a2) => run_loop($reimbursable(a0,a1,a2)), 3),
  "if_so": run_lib((a0,a1) => run_loop($if_so(a0,nat_in(a1))), 2),
  "counted": run_lib((a0,a1,a2) => run_loop($counted(a0,a1,a2)), 3),
  "add_to": run_lib((a0,a1,a2) => run_loop($add_to(nat_in(a0),nat_in(a1),a2)), 3),
  "tally": run_lib((a0,a1,a2) => run_loop($tally(a0,a1,a2)), 3),
  "total": run_lib((a0) => run_loop($total(a0)), 1),
  "capped": run_lib((a0,a1) => run_loop($capped(nat_in(a0),nat_in(a1))), 2),
  "above_maximum": run_lib((a0,a1) => run_loop($above_maximum(nat_in(a0),nat_in(a1))), 2),
  "excess_allowed": run_lib((a0,a1,a2) => run_loop($excess_allowed(a0,nat_in(a1),nat_in(a2))), 3),
  "amount": run_lib((a0,a1,a2,a3,a4) => run_loop($amount(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "shared": run_lib((a0,a1,a2,a3) => run_loop($shared(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "left_over": run_lib((a0,a1,a2,a3) => run_loop($left_over(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "times_over": run_lib((a0,a1,a2,a3) => run_loop($times_over(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "contribution": run_lib((a0,a1,a2) => run_loop($contribution(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "contributions": run_lib((a0,a1,a2) => run_loop($contributions(nat_in(a0),nat_in(a1),a2)), 3),
  "required": run_lib((a0,a1,a2,a3,a4) => run_loop($required(a0,nat_in(a1),nat_in(a2),nat_in(a3),a4)), 5),
  "excess_off": run_lib((a0,a1,a2,a3,a4) => run_loop($excess_off(a0,nat_in(a1),nat_in(a2),nat_in(a3),a4)), 5),
  "owed": run_lib((a0,a1,a2,a3) => run_loop($owed(a0,nat_in(a1),nat_in(a2),a3)), 4),
  "borne": run_lib((a0,a1,a2,a3,a4) => run_loop($borne(a0,nat_in(a1),nat_in(a2),nat_in(a3),a4)), 5),
  "sent": run_lib((a0,a1) => run_loop($sent(a0,a1)), 2),
  "each_grounds": run_lib((a0,a1,a2) => run_loop($each_grounds(a0,a1,a2)), 3),
  "payment_grounds": run_lib((a0,a1) => run_loop($payment_grounds(a0,a1)), 2),
  "each_reimbursable": run_lib((a0,a1,a2) => run_loop($each_reimbursable(a0,a1,a2)), 3),
  "payments_reimbursable": run_lib((a0,a1) => run_loop($payments_reimbursable(a0,a1)), 2),
  "claimed": run_lib((a0) => run_loop($claimed(a0)), 1),
  "uncounted": run_lib((a0,a1,a2) => run_loop($uncounted(a0,a1,a2)), 3),
  "refused": run_lib((a0,a1,a2) => run_loop($refused(a0,a1,a2)), 3),
  "not_reimbursable": run_lib((a0,a1) => run_loop($not_reimbursable(a0,a1)), 2),
  "value": run_lib((a0,a1) => run_loop($value(a0,a1)), 2),
  "to_victim": run_lib((a0,a1,a2,a3,a4) => run_loop($to_victim(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "excess_taken": run_lib((a0,a1,a2,a3,a4) => run_loop($excess_taken(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "over_maximum": run_lib((a0,a1,a2) => run_loop($over_maximum(a0,a1,nat_in(a2))), 3),
  "firms_owe": run_lib((a0,a1,a2,a3) => run_loop($firms_owe(a0,a1,nat_in(a2),nat_in(a3))), 4),
  "firms_owe_in_all": run_lib((a0,a1,a2,a3) => run_loop($firms_owe_in_all(a0,a1,nat_in(a2),nat_in(a3))), 4),
  "sending_firm_bears": run_lib((a0,a1,a2,a3,a4) => run_loop($sending_firm_bears(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "excess_refused": run_lib((a0,a1,a2) => run_loop($excess_refused(a0,nat_in(a1),nat_in(a2))), 3),
  "excess_over_the_limit": run_lib((a0,a1,a2) => run_loop($excess_over_the_limit(a0,nat_in(a1),nat_in(a2))), 3),
  "excess_where_barred": run_lib((a0,a1) => run_loop($excess_where_barred(a0,nat_in(a1))), 2),
  "more_than": run_lib((a0,a1) => run_loop($more_than(nat_in(a0),nat_in(a1))), 2),
  "less_than": run_lib((a0,a1) => run_loop($less_than(nat_in(a0),nat_in(a1))), 2),
  "agrees": run_lib((a0,a1) => run_loop($agrees(nat_in(a0),nat_in(a1))), 2),
  "paid_short": run_lib((a0,a1) => run_loop($paid_short(a0,nat_in(a1))), 2),
  "claim_agrees": run_lib((a0,a1,a2,a3) => run_loop($claim_agrees(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "cap_when_short": run_lib((a0,a1,a2) => run_loop($cap_when_short(a0,nat_in(a1),nat_in(a2))), 3),
  "cap_on": run_lib((a0,a1) => run_loop($cap_on(nat_in(a0),nat_in(a1))), 2),
  "settled_from": run_lib((a0,a1,a2,a3) => run_loop($settled_from(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "cap_settled": run_lib((a0,a1,a2,a3,a4) => run_loop($cap_settled(a0,nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "rule_6_3_applies": run_lib((a0,a1) => run_loop($rule_6_3_applies(a0,nat_in(a1))), 2),
  "within_if_short": run_lib((a0,a1,a2,a3) => run_loop($within_if_short(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "within_the_loss": run_lib((a0,a1,a2,a3) => run_loop($within_the_loss(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "maximum_left": run_lib((a0,a1,a2) => run_loop($maximum_left(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "linked_to_victim": run_lib((a0,a1,a2,a3,a4) => run_loop($linked_to_victim(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "linked_over_maximum": run_lib((a0,a1,a2,a3,a4) => run_loop($linked_over_maximum(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "linked_firms_owe": run_lib((a0,a1,a2,a3,a4) => run_loop($linked_firms_owe(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "linked_firms_owe_in_all": run_lib((a0,a1,a2,a3,a4) => run_loop($linked_firms_owe_in_all(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "linked_sending_firm_bears": run_lib((a0,a1,a2,a3,a4) => run_loop($linked_sending_firm_bears(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "paid_across": run_lib((a0,a1,a2,a3,a4) => run_loop($paid_across(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "excess_on_a_linked_claim": run_lib((a0,a1) => run_loop($excess_on_a_linked_claim(a0,nat_in(a1))), 2),
  "excess_over_the_limit_on": run_lib((a0,a1,a2,a3) => run_loop($excess_over_the_limit_on(a0,a1,nat_in(a2),nat_in(a3))), 4),
  "linked_excess_allowed": run_lib((a0) => run_loop($linked_excess_allowed(nat_in(a0))), 1),
  "linked_excess_refused": run_lib((a0) => run_loop($linked_excess_refused(nat_in(a0))), 1),
  "linked_excess_taken": run_lib((a0,a1,a2,a3,a4) => run_loop($linked_excess_taken(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "earlier_claims_over_the_maximum": run_lib((a0,a1,a2) => run_loop($earlier_claims_over_the_maximum(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "earlier_excess_over_the_limit": run_lib((a0,a1) => run_loop($earlier_excess_over_the_limit(nat_in(a0),nat_in(a1))), 2),
  "returned_to_receiving": run_lib((a0,a1,a2) => run_loop($returned_to_receiving(a0,nat_in(a1),nat_in(a2))), 3),
  "returned_to_sending": run_lib((a0,a1,a2,a3) => run_loop($returned_to_sending(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "returned_to_victim": run_lib((a0,a1,a2,a3) => run_loop($returned_to_victim(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
};
