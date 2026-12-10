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

function $not_over_2_million(_sum_0) {
  const _whole_0 = _sum_0["whole"];
  const _left_over_0 = _sum_0["left_over"];
  const _x_0 = (_whole_0 < 2);
  const _x_1 = $$Bool_and($$Nat_is_eq(_whole_0, 2), $$Nat_is_eq(_left_over_0, 0));
  return (_x_0 || _x_1);
}

function $under_1_million(_sum_0) {
  const _whole_0 = _sum_0["whole"];
  return $Nat_is_eq(_whole_0, 0);
}

function $microenterprise(_persons_0, _turnover_0, _balance_sheet_0) {
  const _x_0 = $$not_over_2_million(_turnover_0);
  const _x_1 = $$not_over_2_million(_balance_sheet_0);
  return $Bool_and((_persons_0 < 10), (_x_0 || _x_1));
}

function $consumer(_payer_0) {
  const _service_user_0 = _payer_0["service_user"];
  const _individual_0 = _payer_0["individual"];
  const _enterprise_0 = _payer_0["enterprise"];
  const _persons_0 = _payer_0["persons"];
  const _turnover_0 = _payer_0["turnover"];
  const _balance_sheet_0 = _payer_0["balance_sheet"];
  const _charity_0 = _payer_0["charity"];
  const _income_0 = _payer_0["income"];
  const _x_0 = $$Bool_and(_enterprise_0, $$microenterprise(_persons_0, _turnover_0, _balance_sheet_0));
  const _x_1 = $$Bool_and(_charity_0, $$under_1_million(_income_0));
  const _x_2 = (_x_0 || _x_1);
  return $Bool_and(_service_user_0, (_individual_0 || _x_2));
}

function $excluded(_provider_0) {
  if (_provider_0.$ === "CreditUnion") {
    return true;
  } else if (_provider_0.$ === "MunicipalBank") {
    return true;
  } else if (_provider_0.$ === "NationalSavingsBank") {
    return true;
  } else {
    return false;
  }
}

function $tests(_consumer_0, _payment_0) {
  const _made_0 = _payment_0["made"];
  const _fps_0 = _payment_0["fps"];
  const _in_uk_0 = _payment_0["in_uk"];
  const _authorised_0 = _payment_0["authorised"];
  const _scam_0 = _payment_0["scam"];
  const _t_0 = _payment_0["sending"];
  const _holder_0 = _t_0["holder"];
  const _s_uk_0 = _t_0["uk"];
  const _s_provider_0 = _t_0["provider"];
  const _t_1 = _payment_0["receiving"];
  const _controlled_0 = _t_1["controlled"];
  const _r_uk_0 = _t_1["uk"];
  const _r_user_0 = _t_1["service_user"];
  const _r_provider_0 = _t_1["provider"];
  return {$: "Tests", "payer_not_a_consumer": $$Bool_not(_consumer_0), "made_before_7_october_2024": $$before_the_start(_made_0), "not_through_faster_payments": $$Bool_not(_fps_0), "not_executed_in_the_uk": $$Bool_not(_in_uk_0), "not_authorised_by_the_payer": $$Bool_not(_authorised_0), "not_an_app_scam": $$Bool_not(_scam_0), "sending_account_not_held_by_the_payer": $$Bool_not(_holder_0), "sending_account_not_held_in_the_uk": $$Bool_not(_s_uk_0), "sending_account_provided_by_an_excluded_firm": $$excluded(_s_provider_0), "receiving_account_controlled_by_the_payer": _controlled_0, "receiving_account_not_held_in_the_uk": $$Bool_not(_r_uk_0), "receiving_account_not_provided_to_a_service_user": $$Bool_not(_r_user_0), "receiving_account_provided_by_an_excluded_firm": $$excluded(_r_provider_0)};
}

function $any_failed(_t_0) {
  const _a_0 = _t_0["payer_not_a_consumer"];
  const _b_0 = _t_0["made_before_7_october_2024"];
  const _c_0 = _t_0["not_through_faster_payments"];
  const _d_0 = _t_0["not_executed_in_the_uk"];
  const _e_0 = _t_0["not_authorised_by_the_payer"];
  const _f_0 = _t_0["not_an_app_scam"];
  const _g_0 = _t_0["sending_account_not_held_by_the_payer"];
  const _h_0 = _t_0["sending_account_not_held_in_the_uk"];
  const _i_0 = _t_0["sending_account_provided_by_an_excluded_firm"];
  const _j_0 = _t_0["receiving_account_controlled_by_the_payer"];
  const _k_0 = _t_0["receiving_account_not_held_in_the_uk"];
  const _l_0 = _t_0["receiving_account_not_provided_to_a_service_user"];
  const _m_0 = _t_0["receiving_account_provided_by_an_excluded_firm"];
  const _x_0 = (_l_0 || _m_0);
  const _x_1 = (_k_0 || _x_0);
  const _x_2 = (_j_0 || _x_1);
  const _x_3 = (_i_0 || _x_2);
  const _x_4 = (_h_0 || _x_3);
  const _x_5 = (_g_0 || _x_4);
  const _x_6 = (_f_0 || _x_5);
  const _x_7 = (_e_0 || _x_6);
  const _x_8 = (_d_0 || _x_7);
  const _x_9 = (_c_0 || _x_8);
  const _x_10 = (_b_0 || _x_9);
  return (_a_0 || _x_10);
}

function $in_scope(_consumer_0, _payment_0) {
  return $Bool_not($$any_failed($$tests(_consumer_0, _payment_0)));
}

function $any_ground(_grounds_0) {
  const _caution_0 = _grounds_0["caution"];
  const _party_0 = _grounds_0["party"];
  const _dishonest_0 = _grounds_0["dishonest"];
  const _dispute_0 = _grounds_0["dispute"];
  const _unlawful_0 = _grounds_0["unlawful"];
  const _late_0 = _grounds_0["late"];
  const _x_0 = (_unlawful_0 || _late_0);
  const _x_1 = (_dispute_0 || _x_0);
  const _x_2 = (_dishonest_0 || _x_1);
  const _x_3 = (_party_0 || _x_2);
  return (_caution_0 || _x_3);
}

function $grounds_of(_payment_0) {
  const _grounds_0 = _payment_0["grounds"];
  return _grounds_0;
}

function $reimbursable(_consumer_0, _assessed_0, _payment_0) {
  return $Bool_and(_assessed_0, $$Bool_and($$in_scope(_consumer_0, _payment_0), $$Bool_not($$any_ground($$grounds_of(_payment_0)))));
}

function $no_codes() {
  return {$: "Codes", "i": false, "ii": false, "iii": false, "iv": false, "v": false, "vi": false, "vii": false, "viii": false, "ix": false, "x": false};
}

function $both(_a_0, _b_0) {
  const _a1_0 = _a_0["i"];
  const _a2_0 = _a_0["ii"];
  const _a3_0 = _a_0["iii"];
  const _a4_0 = _a_0["iv"];
  const _a5_0 = _a_0["v"];
  const _a6_0 = _a_0["vi"];
  const _a7_0 = _a_0["vii"];
  const _a8_0 = _a_0["viii"];
  const _a9_0 = _a_0["ix"];
  const _a10_0 = _a_0["x"];
  const _b1_0 = _b_0["i"];
  const _b2_0 = _b_0["ii"];
  const _b3_0 = _b_0["iii"];
  const _b4_0 = _b_0["iv"];
  const _b5_0 = _b_0["v"];
  const _b6_0 = _b_0["vi"];
  const _b7_0 = _b_0["vii"];
  const _b8_0 = _b_0["viii"];
  const _b9_0 = _b_0["ix"];
  const _b10_0 = _b_0["x"];
  return {$: "Codes", "i": (_a1_0 || _b1_0), "ii": (_a2_0 || _b2_0), "iii": (_a3_0 || _b3_0), "iv": (_a4_0 || _b4_0), "v": (_a5_0 || _b5_0), "vi": (_a6_0 || _b6_0), "vii": (_a7_0 || _b7_0), "viii": (_a8_0 || _b8_0), "ix": (_a9_0 || _b9_0), "x": (_a10_0 || _b10_0)};
}

function $test_codes(_t_0) {
  const _not_consumer_0 = _t_0["payer_not_a_consumer"];
  const _before_0 = _t_0["made_before_7_october_2024"];
  const _not_fps_0 = _t_0["not_through_faster_payments"];
  const _not_in_uk_0 = _t_0["not_executed_in_the_uk"];
  const _not_authorised_0 = _t_0["not_authorised_by_the_payer"];
  const _not_scam_0 = _t_0["not_an_app_scam"];
  const _not_holder_0 = _t_0["sending_account_not_held_by_the_payer"];
  const _s_not_uk_0 = _t_0["sending_account_not_held_in_the_uk"];
  const _s_excluded_0 = _t_0["sending_account_provided_by_an_excluded_firm"];
  const _controlled_0 = _t_0["receiving_account_controlled_by_the_payer"];
  const _r_not_uk_0 = _t_0["receiving_account_not_held_in_the_uk"];
  const _r_not_user_0 = _t_0["receiving_account_not_provided_to_a_service_user"];
  const _r_excluded_0 = _t_0["receiving_account_provided_by_an_excluded_firm"];
  const _x_0 = (_s_not_uk_0 || _r_not_uk_0);
  const _x_1 = (_r_not_user_0 || _r_excluded_0);
  const _x_2 = (_controlled_0 || _x_1);
  const _x_3 = (_s_excluded_0 || _x_2);
  const _x_4 = (_not_holder_0 || _x_3);
  const _x_5 = (_not_scam_0 || _x_4);
  return {$: "Codes", "i": _before_0, "ii": false, "iii": _not_fps_0, "iv": (_not_in_uk_0 || _x_0), "v": false, "vi": _not_consumer_0, "vii": (_not_authorised_0 || _x_5), "viii": false, "ix": false, "x": false};
}

function $ground_codes(_grounds_0) {
  const _caution_0 = _grounds_0["caution"];
  const _party_0 = _grounds_0["party"];
  const _dishonest_0 = _grounds_0["dishonest"];
  const _dispute_0 = _grounds_0["dispute"];
  const _unlawful_0 = _grounds_0["unlawful"];
  const _late_0 = _grounds_0["late"];
  return {$: "Codes", "i": false, "ii": _unlawful_0, "iii": false, "iv": false, "v": _dispute_0, "vi": false, "vii": false, "viii": _caution_0, "ix": _late_0, "x": (_party_0 || _dishonest_0)};
}

function $codes(_consumer_0, _payment_0) {
  return $both($$test_codes($$tests(_consumer_0, _payment_0)), $$ground_codes($$grounds_of(_payment_0)));
}

function $any_in_scope(_consumer_0, _payments_0) {
  if (_payments_0.$ === "Nil") {
    return false;
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    const _x_0 = $$in_scope(_consumer_0, _p_0);
    const _x_1 = $$any_in_scope(_consumer_0, _rest_0);
    return (_x_0 || _x_1);
  }
}

function $any_reimbursable(_consumer_0, _assessed_0, _payments_0) {
  if (_payments_0.$ === "Nil") {
    return false;
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    const _x_0 = $$reimbursable(_consumer_0, _assessed_0, _p_0);
    const _x_1 = $$any_reimbursable(_consumer_0, _assessed_0, _rest_0);
    return (_x_0 || _x_1);
  }
}

function $every_code(_consumer_0, _payments_0) {
  if (_payments_0.$ === "Nil") {
    return $no_codes();
  } else {
    const _p_0 = _payments_0["head"];
    const _rest_0 = _payments_0["tail"];
    return $both($$codes(_consumer_0, _p_0), $$every_code(_consumer_0, _rest_0));
  }
}

function $decide(_some_in_scope_0, _assessed_0, _some_reimbursable_0) {
  if (!_some_in_scope_0) {
    return {$: "NoPaymentInScope"};
  } else {
    if (!_assessed_0) {
      return {$: "InScope"};
    } else {
      if (_some_reimbursable_0) {
        return {$: "IncludesReimbursable"};
      } else {
        return {$: "Rejected"};
      }
    }
  }
}

function $outcome(_consumer_0, _assessed_0, _payments_0) {
  return $decide($$any_in_scope(_consumer_0, _payments_0), _assessed_0, $$any_reimbursable(_consumer_0, _assessed_0, _payments_0));
}

function $codes_if_rejected(_outcome_0, _every_0) {
  if (_outcome_0.$ === "NoPaymentInScope") {
    return _every_0;
  } else if (_outcome_0.$ === "InScope") {
    return $no_codes();
  } else if (_outcome_0.$ === "Rejected") {
    return _every_0;
  } else {
    return $no_codes();
  }
}

function $claim_codes(_consumer_0, _assessed_0, _payments_0) {
  return $codes_if_rejected($$outcome(_consumer_0, _assessed_0, _payments_0), $$every_code(_consumer_0, _payments_0));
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
const $$not_over_2_million = $not_over_2_million;
const $$microenterprise = $microenterprise;
const $$under_1_million = $under_1_million;
const $$before_the_start = $before_the_start;
const $$excluded = $excluded;
const $$tests = $tests;
const $$any_failed = $any_failed;
const $$in_scope = $in_scope;
const $$grounds_of = $grounds_of;
const $$any_ground = $any_ground;
const $$test_codes = $test_codes;
const $$ground_codes = $ground_codes;
const $$any_in_scope = $any_in_scope;
const $$reimbursable = $reimbursable;
const $$any_reimbursable = $any_reimbursable;
const $$codes = $codes;
const $$every_code = $every_code;
const $$outcome = $outcome;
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
  "before_the_start": run_lib((a0) => run_loop($before_the_start(a0)), 1),
  "not_over_2_million": run_lib((a0) => run_loop($not_over_2_million(a0)), 1),
  "under_1_million": run_lib((a0) => run_loop($under_1_million(a0)), 1),
  "microenterprise": run_lib((a0,a1,a2) => run_loop($microenterprise(nat_in(a0),a1,a2)), 3),
  "consumer": run_lib((a0) => run_loop($consumer(a0)), 1),
  "excluded": run_lib((a0) => run_loop($excluded(a0)), 1),
  "tests": run_lib((a0,a1) => run_loop($tests(a0,a1)), 2),
  "any_failed": run_lib((a0) => run_loop($any_failed(a0)), 1),
  "in_scope": run_lib((a0,a1) => run_loop($in_scope(a0,a1)), 2),
  "any_ground": run_lib((a0) => run_loop($any_ground(a0)), 1),
  "grounds_of": run_lib((a0) => run_loop($grounds_of(a0)), 1),
  "reimbursable": run_lib((a0,a1,a2) => run_loop($reimbursable(a0,a1,a2)), 3),
  "no_codes": run_lib(() => run_loop($no_codes()), 0),
  "both": run_lib((a0,a1) => run_loop($both(a0,a1)), 2),
  "test_codes": run_lib((a0) => run_loop($test_codes(a0)), 1),
  "ground_codes": run_lib((a0) => run_loop($ground_codes(a0)), 1),
  "codes": run_lib((a0,a1) => run_loop($codes(a0,a1)), 2),
  "any_in_scope": run_lib((a0,a1) => run_loop($any_in_scope(a0,a1)), 2),
  "any_reimbursable": run_lib((a0,a1,a2) => run_loop($any_reimbursable(a0,a1,a2)), 3),
  "every_code": run_lib((a0,a1) => run_loop($every_code(a0,a1)), 2),
  "decide": run_lib((a0,a1,a2) => run_loop($decide(a0,a1,a2)), 3),
  "outcome": run_lib((a0,a1,a2) => run_loop($outcome(a0,a1,a2)), 3),
  "codes_if_rejected": run_lib((a0,a1) => run_loop($codes_if_rejected(a0,a1)), 2),
  "claim_codes": run_lib((a0,a1,a2) => run_loop($claim_codes(a0,a1,a2)), 3),
};
