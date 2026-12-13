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

function $default_readings() {
  return {$: "Readings", "gibraltar_in_2026_flexibility": false, "apply_firds_t7_safe_harbour": true, "mar14_admission_requested_optional": true, "uk_overseas_mtf_otf_pre_2028": false, "pre_2028_fractional_in_scope": false, "mar14_confirmed_zero_index_optional": false, "fx_relief_requires_same_txn_emir": true, "eu_relief_covers_otc_underlyings": false, "eu_relief_blocked_by_other_uk_limb": true};
}

function $flex_start() {
  return {$: "Date", "year": (2026 ), "month": 8, "day": 3};
}

function $mar14_start() {
  return {$: "Date", "year": (2028 ), "month": 4, "day": 3};
}

function $any_flexibility(_f_0) {
  const _eu_only_0 = _f_0["eu_only"];
  const _fx_0 = _f_0["fx"];
  const _index_over_reporting_0 = _f_0["index_over_reporting"];
  const _x_0 = (_fx_0 || _index_over_reporting_0);
  return (_eu_only_0 || _x_0);
}

function $pick_regime(_is_mar14_date_0, _is_flex_date_0, _any_flex_0) {
  if (_is_mar14_date_0) {
    return {$: "Mar14"};
  } else {
    if (_is_flex_date_0) {
      if (_any_flex_0) {
        return {$: "UkMiFirWithFlexibility"};
      } else {
        return {$: "UkMiFirStrict"};
      }
    } else {
      return {$: "UkMiFirStrict"};
    }
  }
}

function $determine_regime(_trade_date_0, _f_0) {
  return $pick_regime($$______base_DATE_no_later($$mar14_start(), _trade_date_0), $$______base_DATE_no_later($$flex_start(), _trade_date_0), $$any_flexibility(_f_0));
}

function $is_mar14(_r_0) {
  if (_r_0.$ === "Mar14") {
    return true;
  } else if (_r_0.$ === "UkMiFirWithFlexibility") {
    return false;
  } else {
    return false;
  }
}

function $venue_matches(_use_os_0, _use_gib_0, _use_eu_0, _v_0) {
  const _uk_0 = _v_0["uk_trading_venue"];
  const _os_0 = _v_0["uk_overseas_mtf_otf"];
  const _gib_0 = _v_0["gibraltar_trading_venue"];
  const _eu_0 = _v_0["eu_trading_venue"];
  const _x_0 = $$Bool_and(_use_gib_0, _gib_0);
  const _x_1 = $$Bool_and(_use_eu_0, _eu_0);
  const _x_2 = $$Bool_and(_use_os_0, _os_0);
  const _x_3 = (_x_0 || _x_1);
  const _x_4 = (_x_2 || _x_3);
  return (_uk_0 || _x_4);
}

function $any_venue_matches(_use_os_0, _use_gib_0, _use_eu_0, _xs_0) {
  if (_xs_0.$ === "VNil") {
    return false;
  } else {
    const _x_0 = _xs_0["head"];
    const _rest_0 = _xs_0["tail"];
    const _x_1 = $$venue_matches(_use_os_0, _use_gib_0, _use_eu_0, _x_0);
    const _x_2 = $$any_venue_matches(_use_os_0, _use_gib_0, _use_eu_0, _rest_0);
    return (_x_1 || _x_2);
  }
}

function $strict_use_os(_mar14_0, _overseas_pre28_0) {
  if (_mar14_0) {
    return true;
  } else {
    return _overseas_pre28_0;
  }
}

function $strict_use_gib(_mar14_0) {
  if (_mar14_0) {
    return false;
  } else {
    return true;
  }
}

function $strict_use_eu(_mar14_0) {
  if (_mar14_0) {
    return false;
  } else {
    return true;
  }
}

function $strict_qualifies(_mar14_0, _overseas_pre28_0, _v_0) {
  return $venue_matches($$strict_use_os(_mar14_0, _overseas_pre28_0), $$strict_use_gib(_mar14_0), $$strict_use_eu(_mar14_0), _v_0);
}

function $any_strict_qualifies(_mar14_0, _overseas_pre28_0, _xs_0) {
  return $any_venue_matches($$strict_use_os(_mar14_0, _overseas_pre28_0), $$strict_use_gib(_mar14_0), $$strict_use_eu(_mar14_0), _xs_0);
}

function $cont_qualifies(_gib_flex_0, _os_pre28_0, _v_0) {
  return $venue_matches(_os_pre28_0, $$Bool_not(_gib_flex_0), false, _v_0);
}

function $any_cont_qualifies(_gib_flex_0, _os_pre28_0, _xs_0) {
  return $any_venue_matches(_os_pre28_0, $$Bool_not(_gib_flex_0), false, _xs_0);
}

function $first_true_basis(_m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0) {
  if (_m_a_dir_0) {
    return {$: "LimbADirectVenue"};
  } else {
    if (_m_a_req_0) {
      return {$: "LimbAAdmissionRequested"};
    } else {
      if (_m_a_totv_0) {
        return {$: "LimbAOtcTotvMatch"};
      } else {
        if (_m_b_0) {
          return {$: "LimbBImmediateUnderlying"};
        } else {
          if (_m_c_idx_0) {
            return {$: "LimbCIndex"};
          } else {
            if (_m_c_bsk_0) {
              return {$: "LimbCBasket"};
            } else {
              if (_m_d_0) {
                return {$: "LimbDFractionalRight"};
              } else {
                return {$: "OutOfScope"};
              }
            }
          }
        }
      }
    }
  }
}

function $underlying_single_chain(_u_0) {
  if (_u_0.$ === "SingleChain") {
    return true;
  } else {
    return false;
  }
}

function $underlying_index_unconfirmed(_u_0) {
  if (_u_0.$ === "InstrumentIndex") {
    const _conf_0 = _u_0["constituents_confirmed"];
    return $Bool_not(_conf_0);
  } else {
    return false;
  }
}

function $underlying_is_index(_u_0) {
  if (_u_0.$ === "InstrumentIndex") {
    return true;
  } else {
    return false;
  }
}

function $limb_b_strict(_mar14_0, _overseas_pre28_0, _u_0) {
  if (_u_0.$ === "SingleChain") {
    const _imm_0 = _u_0["immediate"];
    return $strict_qualifies(_mar14_0, _overseas_pre28_0, _imm_0);
  } else {
    return false;
  }
}

function $limb_c_idx_strict(_mar14_0, _overseas_pre28_0, _u_0) {
  if (_u_0.$ === "InstrumentIndex") {
    const _cs_0 = _u_0["constituents"];
    return $any_strict_qualifies(_mar14_0, _overseas_pre28_0, _cs_0);
  } else {
    return false;
  }
}

function $limb_c_bsk_strict(_mar14_0, _overseas_pre28_0, _u_0) {
  if (_u_0.$ === "Basket") {
    const _cs_0 = _u_0["constituents"];
    return $any_strict_qualifies(_mar14_0, _overseas_pre28_0, _cs_0);
  } else {
    return false;
  }
}

function $limb_d_strict(_mar14_0, _overseas_pre28_0, _fl_0) {
  const _is_art89_0 = _fl_0["is_article_89_fractional_right"];
  const _ref_v_0 = _fl_0["fractional_ref_venues"];
  const _ref_req_0 = _fl_0["fractional_ref_admission_requested"];
  const _x_0 = $$strict_qualifies(_mar14_0, _overseas_pre28_0, _ref_v_0);
  const _x_1 = $$strict_qualifies(_mar14_0, _overseas_pre28_0, _ref_req_0);
  return $Bool_and(_is_art89_0, (_x_0 || _x_1));
}

function $out_of_scope_status(_regime_0, _index_over_0, _zero_idx_opt_0, _fx_carveout_0, _is_idx_0, _unconf_0) {
  if (_regime_0.$ === "Mar14") {
    if (_zero_idx_opt_0) {
      if (_fx_carveout_0) {
        return {$: "NotRequired"};
      } else {
        if (!_is_idx_0) {
          return {$: "NotRequired"};
        } else {
          if (_unconf_0) {
            return {$: "IndeterminateConfirmOrVoluntaryReport"};
          } else {
            return {$: "OptionalVoluntaryReporting"};
          }
        }
      }
    } else {
      if (_fx_carveout_0) {
        return {$: "NotRequired"};
      } else {
        if (!_is_idx_0) {
          return {$: "NotRequired"};
        } else {
          if (_unconf_0) {
            return {$: "IndeterminateConfirmOrVoluntaryReport"};
          } else {
            return {$: "NotRequired"};
          }
        }
      }
    }
  } else if (_regime_0.$ === "UkMiFirStrict") {
    if (_is_idx_0) {
      if (_unconf_0) {
        return {$: "IndeterminateMustConfirm"};
      } else {
        return {$: "NotRequired"};
      }
    } else {
      return {$: "NotRequired"};
    }
  } else {
    if (_index_over_0) {
      if (_is_idx_0) {
        if (_unconf_0) {
          return {$: "IndeterminateConfirmOrVoluntaryReport"};
        } else {
          return {$: "OptionalVoluntaryReporting"};
        }
      } else {
        return {$: "NotRequired"};
      }
    } else {
      if (_is_idx_0) {
        if (_unconf_0) {
          return {$: "IndeterminateMustConfirm"};
        } else {
          return {$: "NotRequired"};
        }
      } else {
        return {$: "NotRequired"};
      }
    }
  }
}

function $mar14_non_fx_pick(_regime_0, _primary_basis_0, _req_basis_0, _unconf_idx_0, _vol_a_req_0, _imm_only_0) {
  if (_req_basis_0.$ === "OutOfScope") {
    if (_unconf_idx_0) {
      return {$: "Assessment", "regime": _regime_0, "status": {$: "IndeterminateConfirmOrVoluntaryReport"}, "basis": _primary_basis_0, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
    } else {
      if (_vol_a_req_0) {
        return {$: "Assessment", "regime": _regime_0, "status": {$: "OptionalVoluntaryReporting"}, "basis": {$: "LimbAAdmissionRequested"}, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
      } else {
        return {$: "Assessment", "regime": _regime_0, "status": {$: "OptionalUnderFirdsSafeHarbour"}, "basis": _primary_basis_0, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
      }
    }
  } else {
    return {$: "Assessment", "regime": _regime_0, "status": {$: "Required"}, "basis": _req_basis_0, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
  }
}

function $resolve_mar14_in_scope(_regime_0, _primary_basis_0, _m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0, _firds_safe_0, _adm_opt_0, _firds_0, _fx_carveout_0, _imm_only_0, _unconf_idx_0) {
  const _inst_abs_0 = _firds_0["instrument_absent_t7"];
  const _ref_abs_0 = _firds_0["underlying_or_ref_absent_t7"];
  if (_fx_carveout_0) {
    return {$: "Assessment", "regime": _regime_0, "status": {$: "NotRequired"}, "basis": {$: "ExcludedFxDerivative"}, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
  } else {
    return $mar14_non_fx_pick(_regime_0, _primary_basis_0, $$first_true_basis($$Bool_and(_m_a_dir_0, $$Bool_not($$Bool_and(_firds_safe_0, _inst_abs_0))), $$Bool_and($$Bool_and(_m_a_req_0, $$Bool_not(_m_a_dir_0)), $$Bool_not($$Bool_and(_adm_opt_0, _inst_abs_0))), _m_a_totv_0, $$Bool_and(_m_b_0, $$Bool_not($$Bool_and(_firds_safe_0, _ref_abs_0))), $$Bool_and(_m_c_idx_0, $$Bool_not($$Bool_and(_firds_safe_0, _ref_abs_0))), $$Bool_and(_m_c_bsk_0, $$Bool_not($$Bool_and(_firds_safe_0, _ref_abs_0))), $$Bool_and(_m_d_0, $$Bool_not($$Bool_and(_firds_safe_0, _ref_abs_0)))), _unconf_idx_0, $$Bool_and($$Bool_and(_m_a_req_0, $$Bool_not(_m_a_dir_0)), $$Bool_and(_adm_opt_0, _inst_abs_0)), _imm_only_0);
  }
}

function $limb_b_cont(_gib_flex_0, _os_pre28_0, _u_0) {
  if (_u_0.$ === "SingleChain") {
    const _imm_0 = _u_0["immediate"];
    return $cont_qualifies(_gib_flex_0, _os_pre28_0, _imm_0);
  } else {
    return false;
  }
}

function $limb_c_idx_cont(_gib_flex_0, _os_pre28_0, _u_0) {
  if (_u_0.$ === "InstrumentIndex") {
    const _cs_0 = _u_0["constituents"];
    return $any_cont_qualifies(_gib_flex_0, _os_pre28_0, _cs_0);
  } else {
    return false;
  }
}

function $limb_c_bsk_cont(_gib_flex_0, _os_pre28_0, _u_0) {
  if (_u_0.$ === "Basket") {
    const _cs_0 = _u_0["constituents"];
    return $any_cont_qualifies(_gib_flex_0, _os_pre28_0, _cs_0);
  } else {
    return false;
  }
}

function $limb_d_cont(_gib_flex_0, _os_pre28_0, _fl_0) {
  const _is_art89_0 = _fl_0["is_article_89_fractional_right"];
  const _ref_v_0 = _fl_0["fractional_ref_venues"];
  const _ref_req_0 = _fl_0["fractional_ref_admission_requested"];
  const _x_0 = $$cont_qualifies(_gib_flex_0, _os_pre28_0, _ref_v_0);
  const _x_1 = $$cont_qualifies(_gib_flex_0, _os_pre28_0, _ref_req_0);
  return $Bool_and(_is_art89_0, (_x_0 || _x_1));
}

function $continuing_nexus_primary(_gib_flex_0, _os_pre28_0, _b_0, _d_0, _u_0, _fl_0) {
  if (_b_0.$ === "LimbADirectVenue") {
    const _traded_0 = _d_0["traded_or_admitted"];
    return $cont_qualifies(_gib_flex_0, _os_pre28_0, _traded_0);
  } else if (_b_0.$ === "LimbAAdmissionRequested") {
    const _req_1 = _d_0["admission_requested"];
    return $cont_qualifies(_gib_flex_0, _os_pre28_0, _req_1);
  } else if (_b_0.$ === "LimbAOtcTotvMatch") {
    const _totv_2 = _d_0["totv_match"];
    return $cont_qualifies(_gib_flex_0, _os_pre28_0, _totv_2);
  } else if (_b_0.$ === "LimbBImmediateUnderlying") {
    return $limb_b_cont(_gib_flex_0, _os_pre28_0, _u_0);
  } else if (_b_0.$ === "LimbCIndex") {
    return $limb_c_idx_cont(_gib_flex_0, _os_pre28_0, _u_0);
  } else if (_b_0.$ === "LimbCBasket") {
    return $limb_c_bsk_cont(_gib_flex_0, _os_pre28_0, _u_0);
  } else if (_b_0.$ === "LimbDFractionalRight") {
    return $limb_d_cont(_gib_flex_0, _os_pre28_0, _fl_0);
  } else {
    return false;
  }
}

function $continuing_nexus_all(_gib_flex_0, _os_pre28_0, _frac_pre28_0, _d_0, _u_0, _fl_0) {
  const _traded_0 = _d_0["traded_or_admitted"];
  const _req_0 = _d_0["admission_requested"];
  const _totv_0 = _d_0["totv_match"];
  const _x_0 = $$cont_qualifies(_gib_flex_0, _os_pre28_0, _req_0);
  const _x_1 = $$cont_qualifies(_gib_flex_0, _os_pre28_0, _totv_0);
  const _x_2 = $$cont_qualifies(_gib_flex_0, _os_pre28_0, _traded_0);
  const _x_3 = (_x_0 || _x_1);
  const _x_4 = $$limb_c_idx_cont(_gib_flex_0, _os_pre28_0, _u_0);
  const _x_5 = $$underlying_index_unconfirmed(_u_0);
  const _x_6 = (_x_4 || _x_5);
  const _x_7 = $$limb_c_bsk_cont(_gib_flex_0, _os_pre28_0, _u_0);
  const _x_8 = $$limb_b_cont(_gib_flex_0, _os_pre28_0, _u_0);
  const _x_9 = (_x_6 || _x_7);
  const _x_10 = (_x_8 || _x_9);
  const _x_11 = $$Bool_and(_frac_pre28_0, $$limb_d_cont(_gib_flex_0, _os_pre28_0, _fl_0));
  const _x_12 = (_x_2 || _x_3);
  const _x_13 = (_x_10 || _x_11);
  return (_x_12 || _x_13);
}

function $has_continuing_nexus(_eu_blk_0, _gib_flex_0, _os_pre28_0, _frac_pre28_0, _primary_basis_0, _d_0, _u_0, _fl_0) {
  if (_eu_blk_0) {
    return $continuing_nexus_all(_gib_flex_0, _os_pre28_0, _frac_pre28_0, _d_0, _u_0, _fl_0);
  } else {
    return $continuing_nexus_primary(_gib_flex_0, _os_pre28_0, _primary_basis_0, _d_0, _u_0, _fl_0);
  }
}

function $is_direct_or_totv_basis(_b_0) {
  if (_b_0.$ === "LimbADirectVenue") {
    return true;
  } else if (_b_0.$ === "LimbAOtcTotvMatch") {
    return true;
  } else {
    return false;
  }
}

function $is_otc_underlying_basis(_b_0) {
  if (_b_0.$ === "LimbBImmediateUnderlying") {
    return true;
  } else if (_b_0.$ === "LimbCIndex") {
    return true;
  } else if (_b_0.$ === "LimbCBasket") {
    return true;
  } else {
    return false;
  }
}

function $is_index_basis(_b_0) {
  if (_b_0.$ === "LimbCIndex") {
    return true;
  } else {
    return false;
  }
}

function $pick_flex_in_scope(_regime_0, _primary_basis_0, _eu_relieved_0, _fx_relieved_0, _emir_ok_0, _imm_only_0) {
  if (_eu_relieved_0) {
    return {$: "Assessment", "regime": _regime_0, "status": {$: "ReliefUnderSupervisoryFlexibility"}, "basis": _primary_basis_0, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
  } else {
    if (_fx_relieved_0) {
      if (_emir_ok_0) {
        return {$: "Assessment", "regime": _regime_0, "status": {$: "ReliefUnderSupervisoryFlexibility"}, "basis": _primary_basis_0, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": true};
      } else {
        return {$: "Assessment", "regime": _regime_0, "status": {$: "Required"}, "basis": _primary_basis_0, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": true};
      }
    } else {
      return {$: "Assessment", "regime": _regime_0, "status": {$: "Required"}, "basis": _primary_basis_0, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
    }
  }
}

function $pick_strict_in_scope(_primary_basis_0, _frac_pre28_0, _imm_only_0) {
  if (_primary_basis_0.$ === "LimbDFractionalRight") {
    if (!_frac_pre28_0) {
      return {$: "Assessment", "regime": {$: "UkMiFirStrict"}, "status": {$: "IndeterminatePre2028Fractional"}, "basis": {$: "LimbDFractionalRight"}, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
    } else {
      return {$: "Assessment", "regime": {$: "UkMiFirStrict"}, "status": {$: "Required"}, "basis": {$: "LimbDFractionalRight"}, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
    }
  } else {
    return {$: "Assessment", "regime": {$: "UkMiFirStrict"}, "status": {$: "Required"}, "basis": _primary_basis_0, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
  }
}

function $pick_flex_branch(_primary_basis_0, _frac_pre28_0, _f_eu_0, _f_fx_0, _eu_blk_0, _gib_flex_0, _os_pre28_0, _eu_otc_0, _fx_same_0, _subj_emir_0, _same_txn_emir_0, _fx_carveout_0, _dir_0, _u_0, _fl_0, _imm_only_0) {
  if (_primary_basis_0.$ === "LimbDFractionalRight") {
    if (!_frac_pre28_0) {
      return {$: "Assessment", "regime": {$: "UkMiFirWithFlexibility"}, "status": {$: "IndeterminatePre2028Fractional"}, "basis": {$: "LimbDFractionalRight"}, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
    } else {
      const _x_0 = $$is_direct_or_totv_basis({$: "LimbDFractionalRight"});
      const _x_1 = $$Bool_and(_eu_otc_0, $$Bool_and($$is_otc_underlying_basis({$: "LimbDFractionalRight"}), $$Bool_not($$Bool_and($$is_index_basis({$: "LimbDFractionalRight"}), $$underlying_index_unconfirmed(_u_0)))));
      const _x_2 = $$Bool_not(_fx_same_0);
      return $pick_flex_in_scope({$: "UkMiFirWithFlexibility"}, {$: "LimbDFractionalRight"}, $$Bool_and(_f_eu_0, $$Bool_and($$Bool_not($$has_continuing_nexus(_eu_blk_0, _gib_flex_0, _os_pre28_0, _frac_pre28_0, {$: "LimbDFractionalRight"}, _dir_0, _u_0, _fl_0)), (_x_0 || _x_1))), $$Bool_and(_fx_carveout_0, _f_fx_0), $$Bool_and(_subj_emir_0, (_x_2 || _same_txn_emir_0)), _imm_only_0);
    }
  } else {
    const _x_3 = $$is_direct_or_totv_basis(_primary_basis_0);
    const _x_4 = $$Bool_and(_eu_otc_0, $$Bool_and($$is_otc_underlying_basis(_primary_basis_0), $$Bool_not($$Bool_and($$is_index_basis(_primary_basis_0), $$underlying_index_unconfirmed(_u_0)))));
    const _x_5 = $$Bool_not(_fx_same_0);
    return $pick_flex_in_scope({$: "UkMiFirWithFlexibility"}, _primary_basis_0, $$Bool_and(_f_eu_0, $$Bool_and($$Bool_not($$has_continuing_nexus(_eu_blk_0, _gib_flex_0, _os_pre28_0, _frac_pre28_0, _primary_basis_0, _dir_0, _u_0, _fl_0)), (_x_3 || _x_4))), $$Bool_and(_fx_carveout_0, _f_fx_0), $$Bool_and(_subj_emir_0, (_x_5 || _same_txn_emir_0)), _imm_only_0);
  }
}

function $resolve_in_scope(_regime_0, _primary_basis_0, _m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0, _flex_0, _subj_emir_0, _same_txn_emir_0, _r_0, _dir_0, _u_0, _fl_0, _firds_0, _fx_carveout_0, _imm_only_0) {
  if (_regime_0.$ === "Mar14") {
    const _firds_safe_0 = _r_0["apply_firds_t7_safe_harbour"];
    const _adm_opt_0 = _r_0["mar14_admission_requested_optional"];
    return $resolve_mar14_in_scope({$: "Mar14"}, _primary_basis_0, _m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0, _firds_safe_0, _adm_opt_0, _firds_0, _fx_carveout_0, _imm_only_0, $$underlying_index_unconfirmed(_u_0));
  } else if (_regime_0.$ === "UkMiFirStrict") {
    const _frac_pre28_1 = _r_0["pre_2028_fractional_in_scope"];
    return $pick_strict_in_scope(_primary_basis_0, _frac_pre28_1, _imm_only_0);
  } else {
    const _f_eu_0 = _flex_0["eu_only"];
    const _f_fx_0 = _flex_0["fx"];
    const _gib_flex_2 = _r_0["gibraltar_in_2026_flexibility"];
    const _os_pre28_2 = _r_0["uk_overseas_mtf_otf_pre_2028"];
    const _frac_pre28_2 = _r_0["pre_2028_fractional_in_scope"];
    const _fx_same_2 = _r_0["fx_relief_requires_same_txn_emir"];
    const _eu_otc_2 = _r_0["eu_relief_covers_otc_underlyings"];
    const _eu_blk_2 = _r_0["eu_relief_blocked_by_other_uk_limb"];
    return $pick_flex_branch(_primary_basis_0, _frac_pre28_2, _f_eu_0, _f_fx_0, _eu_blk_2, _gib_flex_2, _os_pre28_2, _eu_otc_2, _fx_same_2, _subj_emir_0, _same_txn_emir_0, _fx_carveout_0, _dir_0, _u_0, _fl_0, _imm_only_0);
  }
}

function $assess_after_basis(_regime_0, _primary_basis_0, _m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0, _flex_0, _subj_emir_0, _same_txn_emir_0, _r_0, _dir_0, _u_0, _fl_0, _firds_0, _fx_carveout_0, _imm_only_0) {
  if (_primary_basis_0.$ === "OutOfScope") {
    const _f_idx_0 = _flex_0["index_over_reporting"];
    const _zero_idx_opt_0 = _r_0["mar14_confirmed_zero_index_optional"];
    return {$: "Assessment", "regime": _regime_0, "status": $$out_of_scope_status(_regime_0, _f_idx_0, _zero_idx_opt_0, _fx_carveout_0, $$underlying_is_index(_u_0), $$underlying_index_unconfirmed(_u_0)), "basis": {$: "OutOfScope"}, "immediate_underlying_only_applied": _imm_only_0, "uk_emir_fx_gate_triggered": false};
  } else {
    return $resolve_in_scope(_regime_0, _primary_basis_0, _m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0, _flex_0, _subj_emir_0, _same_txn_emir_0, _r_0, _dir_0, _u_0, _fl_0, _firds_0, _fx_carveout_0, _imm_only_0);
  }
}

function $assess_with_matches(_regime_0, _m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0, _flex_0, _subj_emir_0, _same_txn_emir_0, _r_0, _dir_0, _u_0, _fl_0, _firds_0, _fx_carveout_0) {
  const _x_0 = (_m_a_req_0 || _m_a_totv_0);
  return $assess_after_basis(_regime_0, $$first_true_basis(_m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0), _m_a_dir_0, _m_a_req_0, _m_a_totv_0, _m_b_0, _m_c_idx_0, _m_c_bsk_0, _m_d_0, _flex_0, _subj_emir_0, _same_txn_emir_0, _r_0, _dir_0, _u_0, _fl_0, _firds_0, _fx_carveout_0, $$Bool_and($$underlying_single_chain(_u_0), $$Bool_not((_m_a_dir_0 || _x_0))));
}

function $assess_in_regime(_regime_0, _c_0) {
  const _t_0 = _c_0["context"];
  const _flex_0 = _t_0["flexibility"];
  const _subj_emir_0 = _t_0["subject_to_uk_emir"];
  const _same_txn_emir_0 = _t_0["uk_emir_reported_same_txn"];
  const _t_1 = _t_0["readings"];
  const _gib_flex_0 = _t_1["gibraltar_in_2026_flexibility"];
  const _firds_safe_0 = _t_1["apply_firds_t7_safe_harbour"];
  const _adm_opt_0 = _t_1["mar14_admission_requested_optional"];
  const _os_pre28_0 = _t_1["uk_overseas_mtf_otf_pre_2028"];
  const _frac_pre28_0 = _t_1["pre_2028_fractional_in_scope"];
  const _zero_idx_opt_0 = _t_1["mar14_confirmed_zero_index_optional"];
  const _fx_same_0 = _t_1["fx_relief_requires_same_txn_emir"];
  const _eu_otc_0 = _t_1["eu_relief_covers_otc_underlyings"];
  const _eu_blk_0 = _t_1["eu_relief_blocked_by_other_uk_limb"];
  const _t_2 = _c_0["flags"];
  const _fx_0 = _t_2["is_fx_derivative"];
  const _crypto_0 = _t_2["is_crypto_derivative"];
  const _is_art89_0 = _t_2["is_article_89_fractional_right"];
  const _ref_v_0 = _t_2["fractional_ref_venues"];
  const _ref_req_0 = _t_2["fractional_ref_admission_requested"];
  const _t_3 = _c_0["direct"];
  const _traded_0 = _t_3["traded_or_admitted"];
  const _req_0 = _t_3["admission_requested"];
  const _totv_0 = _t_3["totv_match"];
  const _u_0 = _c_0["underlying"];
  const _firds_0 = _c_0["firds"];
  return $assess_with_matches(_regime_0, $$strict_qualifies($$is_mar14(_regime_0), _os_pre28_0, _traded_0), $$strict_qualifies($$is_mar14(_regime_0), _os_pre28_0, _req_0), $$strict_qualifies($$is_mar14(_regime_0), _os_pre28_0, _totv_0), $$limb_b_strict($$is_mar14(_regime_0), _os_pre28_0, _u_0), $$limb_c_idx_strict($$is_mar14(_regime_0), _os_pre28_0, _u_0), $$limb_c_bsk_strict($$is_mar14(_regime_0), _os_pre28_0, _u_0), $$limb_d_strict($$is_mar14(_regime_0), _os_pre28_0, {$: "InstrumentFlags", "is_fx_derivative": _fx_0, "is_crypto_derivative": _crypto_0, "is_article_89_fractional_right": _is_art89_0, "fractional_ref_venues": _ref_v_0, "fractional_ref_admission_requested": _ref_req_0}), _flex_0, _subj_emir_0, _same_txn_emir_0, {$: "Readings", "gibraltar_in_2026_flexibility": _gib_flex_0, "apply_firds_t7_safe_harbour": _firds_safe_0, "mar14_admission_requested_optional": _adm_opt_0, "uk_overseas_mtf_otf_pre_2028": _os_pre28_0, "pre_2028_fractional_in_scope": _frac_pre28_0, "mar14_confirmed_zero_index_optional": _zero_idx_opt_0, "fx_relief_requires_same_txn_emir": _fx_same_0, "eu_relief_covers_otc_underlyings": _eu_otc_0, "eu_relief_blocked_by_other_uk_limb": _eu_blk_0}, {$: "DirectStatus", "traded_or_admitted": _traded_0, "admission_requested": _req_0, "totv_match": _totv_0}, _u_0, {$: "InstrumentFlags", "is_fx_derivative": _fx_0, "is_crypto_derivative": _crypto_0, "is_article_89_fractional_right": _is_art89_0, "fractional_ref_venues": _ref_v_0, "fractional_ref_admission_requested": _ref_req_0}, _firds_0, $$Bool_and(_fx_0, $$Bool_not(_crypto_0)));
}

function $assess(_c_0) {
  const _t_0 = _c_0["context"];
  const _trade_date_0 = _t_0["trade_date"];
  const _flex_0 = _t_0["flexibility"];
  const _subj_emir_0 = _t_0["subject_to_uk_emir"];
  const _same_txn_emir_0 = _t_0["uk_emir_reported_same_txn"];
  const _r_0 = _t_0["readings"];
  const _fl_0 = _c_0["flags"];
  const _dir_0 = _c_0["direct"];
  const _u_0 = _c_0["underlying"];
  const _firds_0 = _c_0["firds"];
  return $assess_in_regime($$determine_regime(_trade_date_0, _flex_0), {$: "Case", "context": {$: "Context", "trade_date": _trade_date_0, "flexibility": _flex_0, "subject_to_uk_emir": _subj_emir_0, "uk_emir_reported_same_txn": _same_txn_emir_0, "readings": _r_0}, "flags": _fl_0, "direct": _dir_0, "underlying": _u_0, "firds": _firds_0});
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
const $$mar14_start = $mar14_start;
const $$______base_DATE_no_later = $______base_DATE_no_later;
const $$flex_start = $flex_start;
const $$any_flexibility = $any_flexibility;
const $$venue_matches = $venue_matches;
const $$any_venue_matches = $any_venue_matches;
const $$strict_use_os = $strict_use_os;
const $$strict_use_gib = $strict_use_gib;
const $$strict_use_eu = $strict_use_eu;
const $$strict_qualifies = $strict_qualifies;
const $$first_true_basis = $first_true_basis;
const $$cont_qualifies = $cont_qualifies;
const $$limb_b_cont = $limb_b_cont;
const $$limb_c_idx_cont = $limb_c_idx_cont;
const $$underlying_index_unconfirmed = $underlying_index_unconfirmed;
const $$limb_c_bsk_cont = $limb_c_bsk_cont;
const $$limb_d_cont = $limb_d_cont;
const $$has_continuing_nexus = $has_continuing_nexus;
const $$is_direct_or_totv_basis = $is_direct_or_totv_basis;
const $$is_otc_underlying_basis = $is_otc_underlying_basis;
const $$is_index_basis = $is_index_basis;
const $$underlying_is_index = $underlying_is_index;
const $$out_of_scope_status = $out_of_scope_status;
const $$underlying_single_chain = $underlying_single_chain;
const $$is_mar14 = $is_mar14;
const $$limb_b_strict = $limb_b_strict;
const $$limb_c_idx_strict = $limb_c_idx_strict;
const $$limb_c_bsk_strict = $limb_c_bsk_strict;
const $$limb_d_strict = $limb_d_strict;
const $$determine_regime = $determine_regime;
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
  "default_readings": run_lib(() => run_loop($default_readings()), 0),
  "flex_start": run_lib(() => run_loop($flex_start()), 0),
  "mar14_start": run_lib(() => run_loop($mar14_start()), 0),
  "any_flexibility": run_lib((a0) => run_loop($any_flexibility(a0)), 1),
  "pick_regime": run_lib((a0,a1,a2) => run_loop($pick_regime(a0,a1,a2)), 3),
  "determine_regime": run_lib((a0,a1) => run_loop($determine_regime(a0,a1)), 2),
  "is_mar14": run_lib((a0) => run_loop($is_mar14(a0)), 1),
  "venue_matches": run_lib((a0,a1,a2,a3) => run_loop($venue_matches(a0,a1,a2,a3)), 4),
  "any_venue_matches": run_lib((a0,a1,a2,a3) => run_loop($any_venue_matches(a0,a1,a2,a3)), 4),
  "strict_use_os": run_lib((a0,a1) => run_loop($strict_use_os(a0,a1)), 2),
  "strict_use_gib": run_lib((a0) => run_loop($strict_use_gib(a0)), 1),
  "strict_use_eu": run_lib((a0) => run_loop($strict_use_eu(a0)), 1),
  "strict_qualifies": run_lib((a0,a1,a2) => run_loop($strict_qualifies(a0,a1,a2)), 3),
  "any_strict_qualifies": run_lib((a0,a1,a2) => run_loop($any_strict_qualifies(a0,a1,a2)), 3),
  "cont_qualifies": run_lib((a0,a1,a2) => run_loop($cont_qualifies(a0,a1,a2)), 3),
  "any_cont_qualifies": run_lib((a0,a1,a2) => run_loop($any_cont_qualifies(a0,a1,a2)), 3),
  "first_true_basis": run_lib((a0,a1,a2,a3,a4,a5,a6) => run_loop($first_true_basis(a0,a1,a2,a3,a4,a5,a6)), 7),
  "underlying_single_chain": run_lib((a0) => run_loop($underlying_single_chain(a0)), 1),
  "underlying_index_unconfirmed": run_lib((a0) => run_loop($underlying_index_unconfirmed(a0)), 1),
  "underlying_is_index": run_lib((a0) => run_loop($underlying_is_index(a0)), 1),
  "limb_b_strict": run_lib((a0,a1,a2) => run_loop($limb_b_strict(a0,a1,a2)), 3),
  "limb_c_idx_strict": run_lib((a0,a1,a2) => run_loop($limb_c_idx_strict(a0,a1,a2)), 3),
  "limb_c_bsk_strict": run_lib((a0,a1,a2) => run_loop($limb_c_bsk_strict(a0,a1,a2)), 3),
  "limb_d_strict": run_lib((a0,a1,a2) => run_loop($limb_d_strict(a0,a1,a2)), 3),
  "out_of_scope_status": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($out_of_scope_status(a0,a1,a2,a3,a4,a5)), 6),
  "mar14_non_fx_pick": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($mar14_non_fx_pick(a0,a1,a2,a3,a4,a5)), 6),
  "resolve_mar14_in_scope": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14) => run_loop($resolve_mar14_in_scope(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14)), 15),
  "limb_b_cont": run_lib((a0,a1,a2) => run_loop($limb_b_cont(a0,a1,a2)), 3),
  "limb_c_idx_cont": run_lib((a0,a1,a2) => run_loop($limb_c_idx_cont(a0,a1,a2)), 3),
  "limb_c_bsk_cont": run_lib((a0,a1,a2) => run_loop($limb_c_bsk_cont(a0,a1,a2)), 3),
  "limb_d_cont": run_lib((a0,a1,a2) => run_loop($limb_d_cont(a0,a1,a2)), 3),
  "continuing_nexus_primary": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($continuing_nexus_primary(a0,a1,a2,a3,a4,a5)), 6),
  "continuing_nexus_all": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($continuing_nexus_all(a0,a1,a2,a3,a4,a5)), 6),
  "has_continuing_nexus": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($has_continuing_nexus(a0,a1,a2,a3,a4,a5,a6,a7)), 8),
  "is_direct_or_totv_basis": run_lib((a0) => run_loop($is_direct_or_totv_basis(a0)), 1),
  "is_otc_underlying_basis": run_lib((a0) => run_loop($is_otc_underlying_basis(a0)), 1),
  "is_index_basis": run_lib((a0) => run_loop($is_index_basis(a0)), 1),
  "pick_flex_in_scope": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($pick_flex_in_scope(a0,a1,a2,a3,a4,a5)), 6),
  "pick_strict_in_scope": run_lib((a0,a1,a2) => run_loop($pick_strict_in_scope(a0,a1,a2)), 3),
  "pick_flex_branch": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15) => run_loop($pick_flex_branch(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15)), 16),
  "resolve_in_scope": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18) => run_loop($resolve_in_scope(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18)), 19),
  "assess_after_basis": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18) => run_loop($assess_after_basis(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18)), 19),
  "assess_with_matches": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16) => run_loop($assess_with_matches(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16)), 17),
  "assess_in_regime": run_lib((a0,a1) => run_loop($assess_in_regime(a0,a1)), 2),
  "assess": run_lib((a0) => run_loop($assess(a0)), 1),
};
