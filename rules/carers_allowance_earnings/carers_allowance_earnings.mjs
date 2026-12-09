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

function $over(_limit_0, _amount_0) {
  const _num_0 = _amount_0["num"];
  const _den_0 = _amount_0["den"];
  const _x_0 = nat_chk(_limit_0 + 1);
  return $Nat_is_le(nat_chk(_den_0 * _x_0), _num_0);
}

function $whole($0, $1, $2) {
  for (;;) {
    {
      const _pence_0 = $0;
      const _limit_0 = $1;
      const _room_0 = $2;
      if (_pence_0 == 0) {
        return 0;
      } else {
        const _p_0 = (_pence_0 - 1);
        if (_room_0 == 0) {
          return nat_chk($$whole(_p_0, _limit_0, _limit_0) + 1);
        } else {
          const _r_0 = (_room_0 - 1);
          $0 = _p_0;
          $1 = _limit_0;
          $2 = _r_0;
          continue;
        }
      }
    }
  }
}

function $weeks_counted(_period_0, _pence_0, _due_0, _next_0) {
  if (_period_0.$ === "NoPeriod") {
    const _limit_0 = _period_0["limit"];
    const _least_0 = _period_0["least"];
    const _x_0 = $$whole(_pence_0, _limit_0, _limit_0);
    return (_least_0 > _x_0 ? _least_0 : _x_0);
  } else if (_period_0.$ === "Days") {
    const _x_1 = (_next_0 < _due_0 ? 0 : _next_0 - _due_0);
    return (1 > _x_1 ? 1 : _x_1);
  } else if (_period_0.$ === "Month") {
    const _x_2 = (_next_0 < _due_0 ? 0 : _next_0 - _due_0);
    return (1 > _x_2 ? 1 : _x_2);
  } else if (_period_0.$ === "ThreeMonths") {
    const _x_3 = (_next_0 < _due_0 ? 0 : _next_0 - _due_0);
    return (1 > _x_3 ? 1 : _x_3);
  } else {
    const _x_4 = (_next_0 < _due_0 ? 0 : _next_0 - _due_0);
    return (1 > _x_4 ? 1 : _x_4);
  }
}

function $days_amount(_is_a_week_or_less_0, _pence_0, _days_0) {
  if (_is_a_week_or_less_0) {
    return {$: "Amount", "num": _pence_0, "den": 1};
  } else {
    return {$: "Amount", "num": nat_chk(7 * _pence_0), "den": _days_0};
  }
}

function $weekly(_period_0, _pence_0, _weeks_0) {
  if (_period_0.$ === "Days") {
    const _days_0 = _period_0["days"];
    return $days_amount($$Nat_is_le(_days_0, 7), _pence_0, _days_0);
  } else if (_period_0.$ === "Month") {
    return {$: "Amount", "num": nat_chk(12 * _pence_0), "den": 52};
  } else if (_period_0.$ === "ThreeMonths") {
    return {$: "Amount", "num": nat_chk(4 * _pence_0), "den": 52};
  } else if (_period_0.$ === "Year") {
    return {$: "Amount", "num": _pence_0, "den": 52};
  } else {
    return {$: "Amount", "num": _pence_0, "den": (1 > _weeks_0 ? 1 : _weeks_0)};
  }
}

function $Pay_weeks(_p_0) {
  const _pence_0 = _p_0["pence"];
  const _due_0 = _p_0["due"];
  const _next_0 = _p_0["next"];
  const _period_0 = _p_0["period"];
  return $weeks_counted(_period_0, _pence_0, _due_0, _next_0);
}

function $Pay_weekly(_p_0) {
  const _pence_0 = _p_0["pence"];
  const _due_0 = _p_0["due"];
  const _next_0 = _p_0["next"];
  const _period_0 = _p_0["period"];
  return $weekly(_period_0, _pence_0, $$weeks_counted(_period_0, _pence_0, _due_0, _next_0));
}

function $covers(_first_0, _weeks_0, _week_0) {
  const _x_0 = nat_chk(_first_0 + _weeks_0);
  return $Bool_and($$Nat_is_le(_first_0, _week_0), (_week_0 < _x_0));
}

function $after_one(_p_0, _source_0, _week_0, _so_far_0) {
  const _pence_0 = _p_0["pence"];
  const _due_0 = _p_0["due"];
  const _next_0 = _p_0["next"];
  const _from_0 = _p_0["source"];
  const _t_0 = _p_0["kind"];
  if (_t_0.$ === "Regular") {
    const _period_0 = _p_0["period"];
    const _x_0 = $$weeks_counted(_period_0, _pence_0, _due_0, _next_0);
    const _x_1 = nat_chk(_due_0 + _x_0);
    return $Bool_pick($$Bool_and($$Nat_is_eq(_from_0, _source_0), $$covers(_due_0, $$weeks_counted(_period_0, _pence_0, _due_0, _next_0), _week_0)), (_x_1 > _so_far_0 ? _x_1 : _so_far_0), _so_far_0);
  } else if (_t_0.$ === "OneOff") {
    return _so_far_0;
  } else {
    return _so_far_0;
  }
}

function $after_regular(_pays_0, _source_0, _week_0) {
  if (_pays_0.$ === "Nil") {
    return _week_0;
  } else {
    const _p_0 = _pays_0["head"];
    const _rest_0 = _pays_0["tail"];
    return $after_one(_p_0, _source_0, _week_0, $$after_regular(_rest_0, _source_0, _week_0));
  }
}

function $Pay_first_week(_p_0, _pays_0) {
  const _due_0 = _p_0["due"];
  const _source_0 = _p_0["source"];
  const _t_0 = _p_0["kind"];
  if (_t_0.$ === "Regular") {
    return _due_0;
  } else if (_t_0.$ === "OneOff") {
    return $after_regular(_pays_0, _source_0, _due_0);
  } else {
    return _due_0;
  }
}

function $Pay_entry(_p_0) {
  const _pence_0 = _p_0["pence"];
  const _due_0 = _p_0["due"];
  const _next_0 = _p_0["next"];
  const _source_0 = _p_0["source"];
  const _kind_0 = _p_0["kind"];
  const _period_0 = _p_0["period"];
  return {$: "Entry", "source": _source_0, "kind": _kind_0, "amount": $$Pay_weekly({$: "Pay", "pence": _pence_0, "due": _due_0, "next": _next_0, "source": _source_0, "kind": _kind_0, "period": _period_0})};
}

function $place(_cells_0, _first_0, _weeks_0, _entry_0) {
  if (_cells_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _c_0 = _cells_0["head"];
    const _cs_0 = _cells_0["tail"];
    if (_first_0 == 0) {
      if (_weeks_0 == 0) {
        return {$: "Con", "head": _c_0, "tail": _cs_0};
      } else {
        const _n_0 = (_weeks_0 - 1);
        return {$: "Con", "head": $$List_append(_c_0, {$: "Con", "head": _entry_0, "tail": {$: "Nil"}}), "tail": $$place(_cs_0, 0, _n_0, _entry_0)};
      }
    } else {
      const _f_0 = (_first_0 - 1);
      return {$: "Con", "head": _c_0, "tail": $$place(_cs_0, _f_0, _weeks_0, _entry_0)};
    }
  }
}

function $calendar($0, $1, $2) {
  for (;;) {
    {
      const _pays_0 = $0;
      const _every_0 = $1;
      const _cells_0 = $2;
      if (_pays_0.$ === "Nil") {
        return _cells_0;
      } else {
        const _p_0 = _pays_0["head"];
        const _rest_0 = _pays_0["tail"];
        $0 = _rest_0;
        $1 = _every_0;
        $2 = $$place(_cells_0, $$Pay_first_week(_p_0, _every_0), $$Pay_weeks(_p_0), $$Pay_entry(_p_0));
        continue;
      }
    }
  }
}

function $blank(_weeks_0) {
  if (_weeks_0 == 0) {
    return {$: "Nil"};
  } else {
    const _w_0 = (_weeks_0 - 1);
    return {$: "Con", "head": {$: "Nil"}, "tail": $$blank(_w_0)};
  }
}

function $listed(_source_0, _sources_0) {
  if (_sources_0.$ === "Nil") {
    return false;
  } else {
    const _s_0 = _sources_0["head"];
    const _rest_0 = _sources_0["tail"];
    const _x_0 = $$Nat_is_eq(_source_0, _s_0);
    const _x_1 = $$listed(_source_0, _rest_0);
    return (_x_0 || _x_1);
  }
}

function $keep(_drop_0, _amount_0, _rest_0) {
  if (_drop_0) {
    return _rest_0;
  } else {
    return {$: "Con", "head": _amount_0, "tail": _rest_0};
  }
}

function $capped(_entries_0, _taken_0) {
  if (_entries_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _t_0 = _entries_0["head"];
    const _source_0 = _t_0["source"];
    const _t_1 = _t_0["kind"];
    if (_t_1.$ === "Regular") {
      const _amount_0 = _t_0["amount"];
      const _rest_0 = _entries_0["tail"];
      return $keep($$listed(_source_0, _taken_0), _amount_0, $$capped(_rest_0, {$: "Con", "head": _source_0, "tail": _taken_0}));
    } else if (_t_1.$ === "OneOff") {
      const _amount_1 = _t_0["amount"];
      const _rest_1 = _entries_0["tail"];
      return {$: "Con", "head": _amount_1, "tail": $$capped(_rest_1, _taken_0)};
    } else {
      const _amount_2 = _t_0["amount"];
      const _rest_2 = _entries_0["tail"];
      return {$: "Con", "head": _amount_2, "tail": $$capped(_rest_2, _taken_0)};
    }
  }
}

function $common($0, $1, $2) {
  for (;;) {
    {
      const _steps_0 = $0;
      const _a_0 = $1;
      const _b_0 = $2;
      if (_steps_0 == 0) {
        return 1;
      } else {
        const _fewer_0 = (_steps_0 - 1);
        if (_b_0 == 0) {
          return _a_0;
        } else {
          $0 = _fewer_0;
          $1 = _b_0;
          $2 = $$Nat_mod(_a_0, _b_0);
          continue;
        }
      }
    }
  }
}

function $add_over(_g_0, _a_0, _b_0, _c_0, _d_0) {
  const _x_0 = $$Nat_div(_d_0, _g_0);
  const _x_1 = $$Nat_div(_b_0, _g_0);
  const _x_2 = nat_chk(_a_0 * _x_0);
  const _x_3 = nat_chk(_c_0 * _x_1);
  const _x_4 = $$Nat_div(_d_0, _g_0);
  return {$: "Amount", "num": nat_chk(_x_2 + _x_3), "den": nat_chk(_b_0 * _x_4)};
}

function $add_by(_second_fits_0, _first_fits_0, _a_0, _b_0, _c_0, _d_0) {
  if (_second_fits_0) {
    const _x_0 = $$Nat_div(_b_0, _d_0);
    const _x_1 = nat_chk(_c_0 * _x_0);
    return {$: "Amount", "num": nat_chk(_a_0 + _x_1), "den": _b_0};
  } else {
    if (_first_fits_0) {
      const _x_2 = $$Nat_div(_d_0, _b_0);
      const _x_3 = nat_chk(_a_0 * _x_2);
      return {$: "Amount", "num": nat_chk(_x_3 + _c_0), "den": _d_0};
    } else {
      return $add_over($$common(100, _b_0, _d_0), _a_0, _b_0, _c_0, _d_0);
    }
  }
}

function $Amount_add(_x_0, _y_0) {
  const _a_0 = _x_0["num"];
  const _b_0 = _x_0["den"];
  const _c_0 = _y_0["num"];
  const _d_0 = _y_0["den"];
  return $add_by($$Nat_is_eq($$Nat_mod(_b_0, _d_0), 0), $$Nat_is_eq($$Nat_mod(_d_0, _b_0), 0), _a_0, _b_0, _c_0, _d_0);
}

function $total(_amounts_0) {
  if (_amounts_0.$ === "Nil") {
    return {$: "Amount", "num": 0, "den": 1};
  } else {
    const _a_0 = _amounts_0["head"];
    const _t_0 = _amounts_0["tail"];
    if (_t_0.$ === "Nil") {
      return _a_0;
    } else {
      const _b_0 = _t_0["head"];
      const _rest_0 = _t_0["tail"];
      return $Amount_add(_a_0, $$total({$: "Con", "head": _b_0, "tail": _rest_0}));
    }
  }
}

function $week_amount(_cell_0) {
  return $total($$capped(_cell_0, {$: "Nil"}));
}

function $week_amounts(_cells_0) {
  if (_cells_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _c_0 = _cells_0["head"];
    const _cs_0 = _cells_0["tail"];
    return {$: "Con", "head": $$week_amount(_c_0), "tail": $$week_amounts(_cs_0)};
  }
}

function $earnings(_pays_0, _weeks_0) {
  return $week_amounts($$calendar(_pays_0, _pays_0, $$blank(_weeks_0)));
}

function $same(_x_0, _y_0) {
  const _a_0 = _x_0["num"];
  const _b_0 = _x_0["den"];
  const _c_0 = _y_0["num"];
  const _d_0 = _y_0["den"];
  return $Nat_is_eq(nat_chk(_a_0 * _d_0), nat_chk(_c_0 * _b_0));
}

function $changes(_amounts_0) {
  if (_amounts_0.$ === "Nil") {
    return 0;
  } else {
    const _a_0 = _amounts_0["head"];
    const _t_0 = _amounts_0["tail"];
    if (_t_0.$ === "Nil") {
      return 0;
    } else {
      const _b_0 = _t_0["head"];
      const _rest_0 = _t_0["tail"];
      const _x_0 = $$Bool_pick($$same(_a_0, _b_0), 0, 1);
      const _x_1 = $$changes({$: "Con", "head": _b_0, "tail": _rest_0});
      return nat_chk(_x_0 + _x_1);
    }
  }
}

function $gateway(_facts_0, _amounts_0) {
  const _not_every_week_0 = _facts_0["not_every_week"];
  const _x_0 = $$Nat_is_le(2, $$changes(_amounts_0));
  return (_not_every_week_0 || _x_0);
}

function $permitted_step(_cycle_0, _step_0) {
  const _t_0 = _step_0["by_cycle"];
  if (_t_0) {
    const _weeks_0 = _step_0["weeks"];
    return $Bool_and($$Nat_is_le(1, _cycle_0), $$Nat_is_eq(_weeks_0, _cycle_0));
  } else {
    return $Nat_is_eq(_cycle_0, 0);
  }
}

function $permitted_steps(_cycle_0, _steps_0) {
  if (_steps_0.$ === "Nil") {
    return true;
  } else {
    const _s_0 = _steps_0["head"];
    const _rest_0 = _steps_0["tail"];
    return $Bool_and($$permitted_step(_cycle_0, _s_0), $$permitted_steps(_cycle_0, _rest_0));
  }
}

function $within(_step_0, _available_0) {
  const _first_0 = _step_0["first"];
  const _weeks_0 = _step_0["weeks"];
  return $Nat_is_le(nat_chk(_first_0 + _weeks_0), _available_0);
}

function $all_within(_steps_0, _available_0) {
  if (_steps_0.$ === "Nil") {
    return true;
  } else {
    const _s_0 = _steps_0["head"];
    const _rest_0 = _steps_0["tail"];
    return $Bool_and($$within(_s_0, _available_0), $$all_within(_rest_0, _available_0));
  }
}

function $permitted(_facts_0, _steps_0, _amounts_0) {
  const _not_every_week_0 = _facts_0["not_every_week"];
  const _cycle_0 = _facts_0["cycle"];
  return $Bool_and($$gateway({$: "Facts", "not_every_week": _not_every_week_0, "cycle": _cycle_0}, _amounts_0), $$Bool_and($$all_within(_steps_0, $$List_length(_amounts_0)), $$permitted_steps(_cycle_0, _steps_0)));
}

function $window($0, $1, $2, $3, $4) {
  for (;;) {
    {
      const _amounts_0 = $0;
      const _absent_0 = $1;
      const _first_0 = $2;
      const _weeks_0 = $3;
      const _drop_0 = $4;
      if (_amounts_0.$ === "Con") {
        const _a_0 = _amounts_0["head"];
        const _more_0 = _amounts_0["tail"];
        if (_absent_0.$ === "Con") {
          const _b_0 = _absent_0["head"];
          const _others_0 = _absent_0["tail"];
          if (_first_0 == 0) {
            if (_weeks_0 == 0) {
              return {$: "Nil"};
            } else {
              const _n_0 = (_weeks_0 - 1);
              return $keep($$Bool_and(_drop_0, _b_0), _a_0, $$window(_more_0, _others_0, 0, _n_0, _drop_0));
            }
          } else {
            const _f_0 = (_first_0 - 1);
            $0 = _more_0;
            $1 = _others_0;
            $2 = _f_0;
            $3 = _weeks_0;
            $4 = _drop_0;
            continue;
          }
        } else {
          return {$: "Nil"};
        }
      } else {
        return {$: "Nil"};
      }
    }
  }
}

function $divide(_amount_0, _by_0) {
  const _num_0 = _amount_0["num"];
  const _den_0 = _amount_0["den"];
  return {$: "Amount", "num": _num_0, "den": nat_chk(_den_0 * _by_0)};
}

function $mean(_kept_0) {
  return $divide($$total(_kept_0), $$List_length(_kept_0));
}

function $overwrite(_amounts_0, _first_0, _weeks_0, _value_0) {
  if (_amounts_0.$ === "Nil") {
    return {$: "Nil"};
  } else {
    const _a_0 = _amounts_0["head"];
    const _more_0 = _amounts_0["tail"];
    if (_first_0 == 0) {
      if (_weeks_0 == 0) {
        return {$: "Con", "head": _a_0, "tail": _more_0};
      } else {
        const _n_0 = (_weeks_0 - 1);
        return {$: "Con", "head": _value_0, "tail": $$overwrite(_more_0, 0, _n_0, _value_0)};
      }
    } else {
      const _f_0 = (_first_0 - 1);
      return {$: "Con", "head": _a_0, "tail": $$overwrite(_more_0, _f_0, _weeks_0, _value_0)};
    }
  }
}

function $use(_kept_0, _apply_first_0, _apply_weeks_0, _current_0) {
  if (_kept_0.$ === "Nil") {
    return _current_0;
  } else {
    const _k_0 = _kept_0["head"];
    const _rest_0 = _kept_0["tail"];
    return $overwrite(_current_0, _apply_first_0, _apply_weeks_0, $$mean({$: "Con", "head": _k_0, "tail": _rest_0}));
  }
}

function $apply_step(_step_0, _original_0, _absent_0, _current_0) {
  const _by_cycle_0 = _step_0["by_cycle"];
  const _first_0 = _step_0["first"];
  const _weeks_0 = _step_0["weeks"];
  const _apply_first_0 = _step_0["apply_first"];
  const _apply_weeks_0 = _step_0["apply_weeks"];
  return $use($$window(_original_0, _absent_0, _first_0, _weeks_0, _by_cycle_0), _apply_first_0, _apply_weeks_0, _current_0);
}

function $apply_steps($0, $1, $2, $3) {
  for (;;) {
    {
      const _steps_0 = $0;
      const _original_0 = $1;
      const _absent_0 = $2;
      const _current_0 = $3;
      if (_steps_0.$ === "Nil") {
        return _current_0;
      } else {
        const _s_0 = _steps_0["head"];
        const _rest_0 = _steps_0["tail"];
        $0 = _rest_0;
        $1 = _original_0;
        $2 = _absent_0;
        $3 = $$apply_step(_s_0, _original_0, _absent_0, _current_0);
        continue;
      }
    }
  }
}

function $averaged_if(_allowed_0, _steps_0, _amounts_0, _absent_0) {
  if (_allowed_0) {
    return $apply_steps(_steps_0, _amounts_0, _absent_0, _amounts_0);
  } else {
    return _amounts_0;
  }
}

function $averaged(_facts_0, _steps_0, _absent_0, _amounts_0) {
  return $averaged_if($$permitted(_facts_0, _steps_0, _amounts_0), _steps_0, _amounts_0, _absent_0);
}

function $judge(_limits_0, _amounts_0, _disregarded_0) {
  if (_limits_0.$ === "Con") {
    const _l_0 = _limits_0["head"];
    const _ls_0 = _limits_0["tail"];
    if (_amounts_0.$ === "Con") {
      const _a_0 = _amounts_0["head"];
      const _more_0 = _amounts_0["tail"];
      if (_disregarded_0.$ === "Con") {
        const _d_0 = _disregarded_0["head"];
        const _ds_0 = _disregarded_0["tail"];
        return {$: "Con", "head": $$Bool_and($$Bool_not(_d_0), $$over(_l_0, _a_0)), "tail": $$judge(_ls_0, _more_0, _ds_0)};
      } else {
        return {$: "Nil"};
      }
    } else {
      return {$: "Nil"};
    }
  } else {
    return {$: "Nil"};
  }
}

function $treated_as_employed(_limits_0, _disregarded_0, _absent_0, _facts_0, _steps_0, _pays_0) {
  return $judge(_limits_0, $$averaged(_facts_0, _steps_0, _absent_0, $$earnings(_pays_0, $$List_length(_limits_0))), _disregarded_0);
}

function $count($0) {
  for (;;) {
    {
      const _answers_0 = $0;
      if (_answers_0.$ === "Nil") {
        return 0;
      } else {
        const _t_0 = _answers_0["head"];
        if (_t_0) {
          const _rest_0 = _answers_0["tail"];
          return nat_chk($$count(_rest_0) + 1);
        } else {
          const _rest_1 = _answers_0["tail"];
          $0 = _rest_1;
          continue;
        }
      }
    }
  }
}

function $allowance_lost(_rate_0, _answers_0) {
  const _x_0 = $$count(_answers_0);
  return nat_chk(_x_0 * _rate_0);
}

function $Week_allowance(_rate_0, _is_over_0) {
  if (_is_over_0) {
    return 0;
  } else {
    return _rate_0;
  }
}

function $week_income(_rate_0, _limit_0, _pence_0) {
  const _x_0 = $$Week_allowance(_rate_0, $$over(_limit_0, {$: "Amount", "num": _pence_0, "den": 1}));
  return nat_chk(_pence_0 + _x_0);
}

function $Nat_is_le(_a_0, _b_0) {
  return $Cmp_is_le(cmp_new(_a_0, _b_0));
}

function $Bool_and(_a_0, _b_0) {
  if (!_a_0) {
    return false;
  } else {
    return _b_0;
  }
}

function $Bool_pick(_c_0, _a_0, _b_0) {
  if (!_c_0) {
    return _b_0;
  } else {
    return _a_0;
  }
}

function $Nat_is_eq(_a_0, _b_0) {
  return $Cmp_is_eq(cmp_new(_a_0, _b_0));
}

function $List_append(_xs_0, _ys_0) {
  if (_xs_0.$ === "Nil") {
    return _ys_0;
  } else {
    const _h_0 = _xs_0["head"];
    const _t_0 = _xs_0["tail"];
    return {$: "Con", "head": _h_0, "tail": $$List_append(_t_0, _ys_0)};
  }
}

function $Nat_mod(_a_0, _b_0) {
  return $Pair_snd(nat_divmod(_a_0, _b_0));
}

function $Nat_div(_a_0, _b_0) {
  return $Pair_fst(nat_divmod(_a_0, _b_0));
}

function $List_length(_xs_0) {
  if (_xs_0.$ === "Nil") {
    return 0;
  } else {
    const _t_0 = _xs_0["tail"];
    return nat_chk($$List_length(_t_0) + 1);
  }
}

function $Bool_not(_b_0) {
  if (!_b_0) {
    return true;
  } else {
    return false;
  }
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

const $$whole = $whole;
const $$Nat_is_le = $Nat_is_le;
const $$weeks_counted = $weeks_counted;
const $$Nat_is_eq = $Nat_is_eq;
const $$covers = $covers;
const $$Bool_and = $Bool_and;
const $$after_regular = $after_regular;
const $$Pay_weekly = $Pay_weekly;
const $$List_append = $List_append;
const $$place = $place;
const $$Pay_first_week = $Pay_first_week;
const $$Pay_weeks = $Pay_weeks;
const $$Pay_entry = $Pay_entry;
const $$blank = $blank;
const $$listed = $listed;
const $$capped = $capped;
const $$Nat_mod = $Nat_mod;
const $$Nat_div = $Nat_div;
const $$common = $common;
const $$total = $total;
const $$week_amount = $week_amount;
const $$week_amounts = $week_amounts;
const $$calendar = $calendar;
const $$same = $same;
const $$Bool_pick = $Bool_pick;
const $$changes = $changes;
const $$permitted_step = $permitted_step;
const $$permitted_steps = $permitted_steps;
const $$within = $within;
const $$all_within = $all_within;
const $$gateway = $gateway;
const $$List_length = $List_length;
const $$window = $window;
const $$overwrite = $overwrite;
const $$mean = $mean;
const $$apply_step = $apply_step;
const $$permitted = $permitted;
const $$Bool_not = $Bool_not;
const $$over = $over;
const $$judge = $judge;
const $$earnings = $earnings;
const $$averaged = $averaged;
const $$count = $count;
const $$Week_allowance = $Week_allowance;export default {
  "over": run_lib((a0,a1) => run_loop($over(nat_in(a0),a1)), 2),
  "whole": run_lib((a0,a1,a2) => run_loop($whole(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "weeks_counted": run_lib((a0,a1,a2,a3) => run_loop($weeks_counted(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "days_amount": run_lib((a0,a1,a2) => run_loop($days_amount(a0,nat_in(a1),nat_in(a2))), 3),
  "weekly": run_lib((a0,a1,a2) => run_loop($weekly(a0,nat_in(a1),nat_in(a2))), 3),
  "Pay.weeks": run_lib((a0) => run_loop($Pay_weeks(a0)), 1),
  "Pay.weekly": run_lib((a0) => run_loop($Pay_weekly(a0)), 1),
  "covers": run_lib((a0,a1,a2) => run_loop($covers(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "after_one": run_lib((a0,a1,a2,a3) => run_loop($after_one(a0,nat_in(a1),nat_in(a2),nat_in(a3))), 4),
  "after_regular": run_lib((a0,a1,a2) => run_loop($after_regular(a0,nat_in(a1),nat_in(a2))), 3),
  "Pay.first_week": run_lib((a0,a1) => run_loop($Pay_first_week(a0,a1)), 2),
  "Pay.entry": run_lib((a0) => run_loop($Pay_entry(a0)), 1),
  "place": run_lib((a0,a1,a2,a3) => run_loop($place(a0,nat_in(a1),nat_in(a2),a3)), 4),
  "calendar": run_lib((a0,a1,a2) => run_loop($calendar(a0,a1,a2)), 3),
  "blank": run_lib((a0) => run_loop($blank(nat_in(a0))), 1),
  "listed": run_lib((a0,a1) => run_loop($listed(nat_in(a0),a1)), 2),
  "keep": run_lib((a0,a1,a2) => run_loop($keep(a0,a1,a2)), 3),
  "capped": run_lib((a0,a1) => run_loop($capped(a0,a1)), 2),
  "common": run_lib((a0,a1,a2) => run_loop($common(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
  "add_over": run_lib((a0,a1,a2,a3,a4) => run_loop($add_over(nat_in(a0),nat_in(a1),nat_in(a2),nat_in(a3),nat_in(a4))), 5),
  "add_by": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($add_by(a0,a1,nat_in(a2),nat_in(a3),nat_in(a4),nat_in(a5))), 6),
  "Amount.add": run_lib((a0,a1) => run_loop($Amount_add(a0,a1)), 2),
  "total": run_lib((a0) => run_loop($total(a0)), 1),
  "week_amount": run_lib((a0) => run_loop($week_amount(a0)), 1),
  "week_amounts": run_lib((a0) => run_loop($week_amounts(a0)), 1),
  "earnings": run_lib((a0,a1) => run_loop($earnings(a0,nat_in(a1))), 2),
  "same": run_lib((a0,a1) => run_loop($same(a0,a1)), 2),
  "changes": run_lib((a0) => run_loop($changes(a0)), 1),
  "gateway": run_lib((a0,a1) => run_loop($gateway(a0,a1)), 2),
  "permitted_step": run_lib((a0,a1) => run_loop($permitted_step(nat_in(a0),a1)), 2),
  "permitted_steps": run_lib((a0,a1) => run_loop($permitted_steps(nat_in(a0),a1)), 2),
  "within": run_lib((a0,a1) => run_loop($within(a0,nat_in(a1))), 2),
  "all_within": run_lib((a0,a1) => run_loop($all_within(a0,nat_in(a1))), 2),
  "permitted": run_lib((a0,a1,a2) => run_loop($permitted(a0,a1,a2)), 3),
  "window": run_lib((a0,a1,a2,a3,a4) => run_loop($window(a0,a1,nat_in(a2),nat_in(a3),a4)), 5),
  "divide": run_lib((a0,a1) => run_loop($divide(a0,nat_in(a1))), 2),
  "mean": run_lib((a0) => run_loop($mean(a0)), 1),
  "overwrite": run_lib((a0,a1,a2,a3) => run_loop($overwrite(a0,nat_in(a1),nat_in(a2),a3)), 4),
  "use": run_lib((a0,a1,a2,a3) => run_loop($use(a0,nat_in(a1),nat_in(a2),a3)), 4),
  "apply_step": run_lib((a0,a1,a2,a3) => run_loop($apply_step(a0,a1,a2,a3)), 4),
  "apply_steps": run_lib((a0,a1,a2,a3) => run_loop($apply_steps(a0,a1,a2,a3)), 4),
  "averaged_if": run_lib((a0,a1,a2,a3) => run_loop($averaged_if(a0,a1,a2,a3)), 4),
  "averaged": run_lib((a0,a1,a2,a3) => run_loop($averaged(a0,a1,a2,a3)), 4),
  "judge": run_lib((a0,a1,a2) => run_loop($judge(a0,a1,a2)), 3),
  "treated_as_employed": run_lib((a0,a1,a2,a3,a4,a5) => run_loop($treated_as_employed(a0,a1,a2,a3,a4,a5)), 6),
  "count": run_lib((a0) => run_loop($count(a0)), 1),
  "allowance_lost": run_lib((a0,a1) => run_loop($allowance_lost(nat_in(a0),a1)), 2),
  "Week.allowance": run_lib((a0,a1) => run_loop($Week_allowance(nat_in(a0),a1)), 2),
  "week_income": run_lib((a0,a1,a2) => run_loop($week_income(nat_in(a0),nat_in(a1),nat_in(a2))), 3),
};
