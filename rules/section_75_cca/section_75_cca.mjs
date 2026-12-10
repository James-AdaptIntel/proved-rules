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

function $more(_a_0, _b_0) {
  const _thousands_a_0 = _a_0["thousands"];
  const _pounds_a_0 = _a_0["pounds"];
  const _pence_a_0 = _a_0["pence"];
  const _thousands_b_0 = _b_0["thousands"];
  const _pounds_b_0 = _b_0["pounds"];
  const _pence_b_0 = _b_0["pence"];
  const _x_0 = (_pounds_b_0 < _pounds_a_0);
  const _x_1 = $$Bool_and($$Nat_is_eq(_pounds_a_0, _pounds_b_0), (_pence_b_0 < _pence_a_0));
  const _x_2 = (_thousands_b_0 < _thousands_a_0);
  const _x_3 = $$Bool_and($$Nat_is_eq(_thousands_a_0, _thousands_b_0), (_x_0 || _x_1));
  return (_x_2 || _x_3);
}

function $answerable(_made_0) {
  return $______base_DATE_no_later({$: "Date", "year": (1985 ), "month": 5, "day": 20}, _made_0);
}

function $applied_early(_made_0, _early_0) {
  return $Bool_and(_early_0, $$Bool_and($$______base_DATE_no_later({$: "Date", "year": (2010 ), "month": 4, "day": 30}, _made_0), $$______base_DATE_earlier(_made_0, {$: "Date", "year": (2011 ), "month": 2, "day": 1})));
}

function $charge_card_words_apply(_made_0, _early_0) {
  const _x_0 = $$______base_DATE_no_later({$: "Date", "year": (2011 ), "month": 2, "day": 1}, _made_0);
  const _x_1 = $$applied_early(_made_0, _early_0);
  return (_x_0 || _x_1);
}

function $section_75a_applies_to(_made_0, _early_0) {
  const _x_0 = $$______base_DATE_no_later({$: "Date", "year": (2010 ), "month": 6, "day": 11}, _made_0);
  const _x_1 = $$applied_early(_made_0, _early_0);
  return (_x_0 || _x_1);
}

function $regarded(_disregard_0, _arrangements_0) {
  if (_disregard_0) {
    return {$: "NoArrangements"};
  } else {
    return _arrangements_0;
  }
}

function $if_knew(_knew_0) {
  if (_knew_0) {
    return {$: "TwelveC"};
  } else {
    return {$: "OutsideTwelve"};
  }
}

function $limb(_use_0, _arrangements_0, _knew_0) {
  if (_use_0.$ === "CreditorSells") {
    return {$: "TwelveA"};
  } else if (_use_0.$ === "PaysSupplier") {
    if (_arrangements_0.$ === "MadeBefore") {
      return {$: "TwelveB"};
    } else if (_arrangements_0.$ === "Expected") {
      return {$: "TwelveB"};
    } else {
      return {$: "OutsideTwelve"};
    }
  } else if (_use_0.$ === "FreeToUse") {
    if (_arrangements_0.$ === "MadeBefore") {
      return $if_knew(_knew_0);
    } else if (_arrangements_0.$ === "Expected") {
      return {$: "OutsideTwelve"};
    } else {
      return {$: "OutsideTwelve"};
    }
  } else {
    return {$: "OutsideTwelve"};
  }
}

function $limb_of(_chain_0) {
  const _use_0 = _chain_0["use"];
  const _arrangements_0 = _chain_0["arrangements"];
  const _general_payments_0 = _chain_0["general_payments"];
  const _current_account_0 = _chain_0["current_account"];
  const _knew_0 = _chain_0["knew"];
  return $limb(_use_0, $$regarded((_general_payments_0 || _current_account_0), _arrangements_0), _knew_0);
}

function $b_or_c(_limb_0) {
  if (_limb_0.$ === "TwelveA") {
    return false;
  } else if (_limb_0.$ === "TwelveB") {
    return true;
  } else if (_limb_0.$ === "TwelveC") {
    return true;
  } else {
    return false;
  }
}

function $charge_card(_secured_0, _settlement_0) {
  const _running_0 = _settlement_0["running"];
  const _periodic_0 = _settlement_0["periodic"];
  const _months_0 = _settlement_0["months"];
  const _one_payment_0 = _settlement_0["one_payment"];
  const _x_0 = $$Nat_is_le(_months_0, 3);
  return $Bool_and(_running_0, $$Bool_and(_periodic_0, $$Bool_and((_secured_0 || _x_0), _one_payment_0)));
}

function $grounds(_agreement_0, _chain_0, _settlement_0, _claim_0) {
  const _made_0 = _agreement_0["made"];
  const _regulated_0 = _agreement_0["regulated"];
  const _non_commercial_0 = _agreement_0["non_commercial"];
  const _secured_0 = _agreement_0["secured"];
  const _early_0 = _agreement_0["early"];
  const _misrepresentation_0 = _claim_0["misrepresentation"];
  const _breach_0 = _claim_0["breach"];
  const _financed_0 = _claim_0["financed"];
  return {$: "Grounds", "not_regulated": $$Bool_not(_regulated_0), "outside_12_b_or_c": $$Bool_not($$b_or_c($$limb_of(_chain_0))), "non_commercial": _non_commercial_0, "charge_card": $$Bool_and($$charge_card_words_apply(_made_0, _early_0), $$charge_card(_secured_0, _settlement_0)), "no_claim": $$Bool_not((_misrepresentation_0 || _breach_0)), "not_financed": $$Bool_not(_financed_0)};
}

function $none(_grounds_0) {
  const _not_regulated_0 = _grounds_0["not_regulated"];
  const _outside_12_b_or_c_0 = _grounds_0["outside_12_b_or_c"];
  const _non_commercial_0 = _grounds_0["non_commercial"];
  const _charge_card_0 = _grounds_0["charge_card"];
  const _no_claim_0 = _grounds_0["no_claim"];
  const _not_financed_0 = _grounds_0["not_financed"];
  const _x_0 = (_no_claim_0 || _not_financed_0);
  const _x_1 = (_charge_card_0 || _x_0);
  const _x_2 = (_non_commercial_0 || _x_1);
  const _x_3 = (_outside_12_b_or_c_0 || _x_2);
  return $Bool_not((_not_regulated_0 || _x_3));
}

function $too_cheap(_price_0) {
  return $Bool_not($$more(_price_0, {$: "Sum", "thousands": 0, "pounds": 100, "pence": 0}));
}

function $too_dear(_price_0) {
  return $more(_price_0, {$: "Sum", "thousands": 30, "pounds": 0, "pence": 0});
}

function $price_within(_price_0) {
  return $Bool_and($$Bool_not($$too_cheap(_price_0)), $$Bool_not($$too_dear(_price_0)));
}

function $covered(_grounds_0, _price_0) {
  return $Bool_and($$none(_grounds_0), $$price_within(_price_0));
}

function $each_covered(_grounds_0, _prices_0) {
  if (_prices_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _price_0 = _prices_0["head"];
    const _rest_0 = _prices_0["tail"];
    return {$: "Con", "head": $$covered(_grounds_0, _price_0), "tail": $$each_covered(_grounds_0, _rest_0)};
  }
}

function $any_covered(_grounds_0, _prices_0) {
  if (_prices_0.$ === "Nil") {
    return false;
  } else {
    const _price_0 = _prices_0["head"];
    const _rest_0 = _prices_0["tail"];
    const _x_0 = $$covered(_grounds_0, _price_0);
    const _x_1 = $$any_covered(_grounds_0, _rest_0);
    return (_x_0 || _x_1);
  }
}

function $condition_met(_pursuit_0) {
  const _untraced_0 = _pursuit_0["untraced"];
  const _no_response_0 = _pursuit_0["no_response"];
  const _insolvent_0 = _pursuit_0["insolvent"];
  const _steps_0 = _pursuit_0["steps"];
  const _satisfied_0 = _pursuit_0["satisfied"];
  const _settled_0 = _pursuit_0["settled"];
  const _x_0 = $$Bool_and(_steps_0, $$Bool_not((_satisfied_0 || _settled_0)));
  const _x_1 = (_insolvent_0 || _x_0);
  const _x_2 = (_no_response_0 || _x_1);
  return (_untraced_0 || _x_2);
}

function $renovation_agreement(_made_0, _secured_0, _works_0) {
  const _for_renovation_0 = _works_0["for_renovation"];
  const _other_security_0 = _works_0["other_security"];
  return $Bool_and(_for_renovation_0, $$Bool_and($$Bool_not((_secured_0 || _other_security_0)), $$______base_DATE_no_later({$: "Date", "year": (2016 ), "month": 3, "day": 21}, _made_0)));
}

function $for_a_supplier(_use_0) {
  if (_use_0.$ === "CreditorSells") {
    return false;
  } else if (_use_0.$ === "PaysSupplier") {
    return true;
  } else if (_use_0.$ === "FreeToUse") {
    return true;
  } else {
    return false;
  }
}

function $use_of(_chain_0) {
  const _use_0 = _chain_0["use"];
  return _use_0;
}

function $grounds_a(_agreement_0, _chain_0, _claim_0, _linked_0) {
  const _made_0 = _agreement_0["made"];
  const _regulated_0 = _agreement_0["regulated"];
  const _secured_0 = _agreement_0["secured"];
  const _early_0 = _agreement_0["early"];
  const _breach_0 = _claim_0["breach"];
  const _financed_0 = _claim_0["financed"];
  if (_linked_0.$ === "NotExclusively") {
    return {$: "GroundsA", "not_regulated": $$Bool_not(_regulated_0), "made_too_early": $$Bool_not($$section_75a_applies_to(_made_0, _early_0)), "not_a_linked_agreement": true, "secured_on_land": _secured_0, "value_30000_or_less": false, "credit_over_60260": false, "business": false, "no_breach": $$Bool_not(_breach_0), "not_financed": $$Bool_not(_financed_0), "supplier_not_pursued": false};
  } else {
    const _supplier_services_0 = _linked_0["supplier_services"];
    const _specified_0 = _linked_0["specified"];
    const _value_0 = _linked_0["value"];
    const _credit_0 = _linked_0["credit"];
    const _renovation_0 = _linked_0["renovation"];
    const _business_0 = _linked_0["business"];
    const _pursuit_0 = _linked_0["pursuit"];
    return {$: "GroundsA", "not_regulated": $$Bool_not(_regulated_0), "made_too_early": $$Bool_not($$section_75a_applies_to(_made_0, _early_0)), "not_a_linked_agreement": $$Bool_not($$Bool_and($$for_a_supplier($$use_of(_chain_0)), (_supplier_services_0 || _specified_0))), "secured_on_land": _secured_0, "value_30000_or_less": $$Bool_not($$more(_value_0, {$: "Sum", "thousands": 30, "pounds": 0, "pence": 0})), "credit_over_60260": $$Bool_and($$more(_credit_0, {$: "Sum", "thousands": 60, "pounds": (260 ), "pence": 0}), $$Bool_not($$renovation_agreement(_made_0, _secured_0, _renovation_0))), "business": _business_0, "no_breach": $$Bool_not(_breach_0), "not_financed": $$Bool_not(_financed_0), "supplier_not_pursued": $$Bool_not($$condition_met(_pursuit_0))};
  }
}

function $none_a(_grounds_0) {
  const _not_regulated_0 = _grounds_0["not_regulated"];
  const _made_too_early_0 = _grounds_0["made_too_early"];
  const _not_a_linked_agreement_0 = _grounds_0["not_a_linked_agreement"];
  const _secured_on_land_0 = _grounds_0["secured_on_land"];
  const _value_30000_or_less_0 = _grounds_0["value_30000_or_less"];
  const _credit_over_60260_0 = _grounds_0["credit_over_60260"];
  const _business_0 = _grounds_0["business"];
  const _no_breach_0 = _grounds_0["no_breach"];
  const _not_financed_0 = _grounds_0["not_financed"];
  const _supplier_not_pursued_0 = _grounds_0["supplier_not_pursued"];
  const _x_0 = (_not_financed_0 || _supplier_not_pursued_0);
  const _x_1 = (_no_breach_0 || _x_0);
  const _x_2 = (_business_0 || _x_1);
  const _x_3 = (_credit_over_60260_0 || _x_2);
  const _x_4 = (_value_30000_or_less_0 || _x_3);
  const _x_5 = (_secured_on_land_0 || _x_4);
  const _x_6 = (_not_a_linked_agreement_0 || _x_5);
  const _x_7 = (_made_too_early_0 || _x_6);
  return $Bool_not((_not_regulated_0 || _x_7));
}

function $available_a(_agreement_0, _chain_0, _claim_0, _linked_0) {
  return $none_a($$grounds_a(_agreement_0, _chain_0, _claim_0, _linked_0));
}

function $route(_seventy_five_0, _seventy_five_a_0) {
  if (_seventy_five_0) {
    if (_seventy_five_a_0) {
      return {$: "Both"};
    } else {
      return {$: "OnlySeventyFive"};
    }
  } else {
    if (_seventy_five_a_0) {
      return {$: "OnlySeventyFiveA"};
    } else {
      return {$: "Neither"};
    }
  }
}

function $route_of(_agreement_0, _chain_0, _settlement_0, _claim_0, _prices_0, _linked_0) {
  return $route($$any_covered($$grounds(_agreement_0, _chain_0, _settlement_0, _claim_0), _prices_0), $$available_a(_agreement_0, _chain_0, _claim_0, _linked_0));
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
const $$applied_early = $applied_early;
const $$regarded = $regarded;
const $$limb_of = $limb_of;
const $$b_or_c = $b_or_c;
const $$charge_card_words_apply = $charge_card_words_apply;
const $$charge_card = $charge_card;
const $$more = $more;
const $$too_cheap = $too_cheap;
const $$too_dear = $too_dear;
const $$none = $none;
const $$price_within = $price_within;
const $$covered = $covered;
const $$each_covered = $each_covered;
const $$any_covered = $any_covered;
const $$section_75a_applies_to = $section_75a_applies_to;
const $$use_of = $use_of;
const $$for_a_supplier = $for_a_supplier;
const $$renovation_agreement = $renovation_agreement;
const $$condition_met = $condition_met;
const $$grounds_a = $grounds_a;
const $$grounds = $grounds;
const $$available_a = $available_a;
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
  "more": run_lib((a0,a1) => run_loop($more(a0,a1)), 2),
  "answerable": run_lib((a0) => run_loop($answerable(a0)), 1),
  "applied_early": run_lib((a0,a1) => run_loop($applied_early(a0,a1)), 2),
  "charge_card_words_apply": run_lib((a0,a1) => run_loop($charge_card_words_apply(a0,a1)), 2),
  "section_75a_applies_to": run_lib((a0,a1) => run_loop($section_75a_applies_to(a0,a1)), 2),
  "regarded": run_lib((a0,a1) => run_loop($regarded(a0,a1)), 2),
  "if_knew": run_lib((a0) => run_loop($if_knew(a0)), 1),
  "limb": run_lib((a0,a1,a2) => run_loop($limb(a0,a1,a2)), 3),
  "limb_of": run_lib((a0) => run_loop($limb_of(a0)), 1),
  "b_or_c": run_lib((a0) => run_loop($b_or_c(a0)), 1),
  "charge_card": run_lib((a0,a1) => run_loop($charge_card(a0,a1)), 2),
  "grounds": run_lib((a0,a1,a2,a3) => run_loop($grounds(a0,a1,a2,a3)), 4),
  "none": run_lib((a0) => run_loop($none(a0)), 1),
  "too_cheap": run_lib((a0) => run_loop($too_cheap(a0)), 1),
  "too_dear": run_lib((a0) => run_loop($too_dear(a0)), 1),
  "price_within": run_lib((a0) => run_loop($price_within(a0)), 1),
  "covered": run_lib((a0,a1) => run_loop($covered(a0,a1)), 2),
  "each_covered": run_lib((a0,a1) => run_loop($each_covered(a0,a1)), 2),
  "any_covered": run_lib((a0,a1) => run_loop($any_covered(a0,a1)), 2),
  "condition_met": run_lib((a0) => run_loop($condition_met(a0)), 1),
  "renovation_agreement": run_lib((a0,a1,a2) => run_loop($renovation_agreement(a0,a1,a2)), 3),
  "for_a_supplier": run_lib((a0) => run_loop($for_a_supplier(a0)), 1),
  "use_of": run_lib((a0) => run_loop($use_of(a0)), 1),
  "grounds_a": run_lib((a0,a1,a2,a3) => run_loop($grounds_a(a0,a1,a2,a3)), 4),
  "none_a": run_lib((a0) => run_loop($none_a(a0)), 1),
  "available_a": run_lib((a0,a1,a2,a3) => run_loop($available_a(a0,a1,a2,a3)), 4),
  "route": run_lib((a0,a1) => run_loop($route(a0,a1)), 2),
  "route_of": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($route_of(a0,a1,a2,a3,a4,a5)), 6),
};
