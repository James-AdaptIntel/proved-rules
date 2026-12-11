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

function $default_readings() {
  return {$: "Readings", "holds_block_public_opening": true, "expiry_requires_erasure": true, "open_file_blocks_archival_opening": true, "archive_wait_for_retention": false};
}

function $effective_art20(_contains_personal_data_0, _h_0) {
  const _art20_0 = _h_0["art20_restriction"];
  return $Bool_and(_contains_personal_data_0, _art20_0);
}

function $destruction_hold(_contains_personal_data_0, _h_0) {
  const _eca_0 = _h_0["eca_audit"];
  const _olaf_0 = _h_0["olaf_investigation"];
  const _legal_0 = _h_0["legal_claim"];
  const _art20_0 = _h_0["art20_restriction"];
  const _x_0 = $$Bool_and(_contains_personal_data_0, _art20_0);
  const _x_1 = (_legal_0 || _x_0);
  const _x_2 = (_olaf_0 || _x_1);
  return (_eca_0 || _x_2);
}

function $opening_hold(_holds_block_public_opening_0, _contains_personal_data_0, _h_0) {
  if (_holds_block_public_opening_0) {
    return $destruction_hold(_contains_personal_data_0, _h_0);
  } else {
    return $effective_art20(_contains_personal_data_0, _h_0);
  }
}

function $clearance_verdict(_clearance_0) {
  if (_clearance_0.$ === "ReviewPending") {
    return {$: "ArchiveReviewRequired"};
  } else if (_clearance_0.$ === "BlockedException") {
    return {$: "ArchiveWithholdException"};
  } else if (_clearance_0.$ === "PartialRedactionRequired") {
    return {$: "ArchivePartialAccessCopy"};
  } else {
    return {$: "ArchiveOpenDepositHaeu"};
  }
}

function $opening_candidate_pick(_open_held_0, _clearance_0) {
  if (_open_held_0) {
    return {$: "HoldSuspendDisposal"};
  } else {
    return $clearance_verdict(_clearance_0);
  }
}

function $expired_non_archive(_contains_personal_data_0, _expiry_requires_erasure_0) {
  if (_contains_personal_data_0) {
    if (_expiry_requires_erasure_0) {
      return {$: "DeleteRequired1725"};
    } else {
      return {$: "ReviewPeriodic1725"};
    }
  } else {
    return {$: "DisposeStandard"};
  }
}

function $hold_or_open_or_closed(_dest_held_0, _closed_0, _closed_verdict_0) {
  if (_dest_held_0) {
    return {$: "HoldSuspendDisposal"};
  } else {
    if (!_closed_0) {
      return {$: "RetainActive"};
    } else {
      return _closed_verdict_0;
    }
  }
}

function $pick_within_or(_within_ret_0, _expired_verdict_0) {
  if (_within_ret_0) {
    return {$: "RetainActive"};
  } else {
    return _expired_verdict_0;
  }
}

function $pick_archive_pre30(_arch_wait_0, _within_ret_0) {
  if (_arch_wait_0) {
    if (_within_ret_0) {
      return {$: "RetainActive"};
    } else {
      return {$: "ArchiveRetainInternal"};
    }
  } else {
    return {$: "ArchiveRetainInternal"};
  }
}

function $pick_selected_archive(_under30_0, _closed_0, _open_blk_0, _arch_wait_0, _within_ret_0, _open_held_0, _dest_held_0, _clearance_0) {
  if (!_under30_0) {
    if (_closed_0) {
      return $opening_candidate_pick(_open_held_0, _clearance_0);
    } else {
      if (!_open_blk_0) {
        return $opening_candidate_pick(_open_held_0, _clearance_0);
      } else {
        return $hold_or_open_or_closed(_dest_held_0, false, {$: "RetainActive"});
      }
    }
  } else {
    if (!_closed_0) {
      if (_open_blk_0) {
        return $hold_or_open_or_closed(_dest_held_0, false, {$: "RetainActive"});
      } else {
        return $hold_or_open_or_closed(_dest_held_0, false, {$: "RetainActive"});
      }
    } else {
      return $hold_or_open_or_closed(_dest_held_0, true, $$pick_archive_pre30(_arch_wait_0, _within_ret_0));
    }
  }
}

function $decide_by_appraisal(_app_0, _holds_blk_0, _req_erase_0, _open_blk_0, _arch_wait_0, _pd_0, _closed_0, _ret_y_0, _el_y_0, _h_0, _yao_0, _clr_0) {
  if (_app_0.$ === "Unappraised") {
    return $hold_or_open_or_closed($$destruction_hold(_pd_0, _h_0), _closed_0, $$pick_within_or((_el_y_0 < _ret_y_0), {$: "AppraisalRequired"}));
  } else if (_app_0.$ === "NotSelected") {
    return $hold_or_open_or_closed($$destruction_hold(_pd_0, _h_0), _closed_0, $$pick_within_or((_el_y_0 < _ret_y_0), $$expired_non_archive(_pd_0, _req_erase_0)));
  } else {
    return $pick_selected_archive((_yao_0 < 30), _closed_0, _open_blk_0, _arch_wait_0, (_el_y_0 < _ret_y_0), $$opening_hold(_holds_blk_0, _pd_0, _h_0), $$destruction_hold(_pd_0, _h_0), _clr_0);
  }
}

function $disposition_with(_r_0, _rec_0) {
  const _holds_blk_0 = _r_0["holds_block_public_opening"];
  const _req_erase_0 = _r_0["expiry_requires_erasure"];
  const _open_blk_0 = _r_0["open_file_blocks_archival_opening"];
  const _arch_wait_0 = _r_0["archive_wait_for_retention"];
  const _pd_0 = _rec_0["contains_personal_data"];
  const _closed_0 = _rec_0["trigger_closed"];
  const _ret_y_0 = _rec_0["retention_years"];
  const _el_y_0 = _rec_0["elapsed_years"];
  const _h_0 = _rec_0["holds"];
  const _app_0 = _rec_0["appraisal"];
  const _yao_0 = _rec_0["years_since_archival_origin"];
  const _clr_0 = _rec_0["clearance"];
  return $decide_by_appraisal(_app_0, _holds_blk_0, _req_erase_0, _open_blk_0, _arch_wait_0, _pd_0, _closed_0, _ret_y_0, _el_y_0, _h_0, _yao_0, _clr_0);
}

function $disposition(_rec_0) {
  return $disposition_with($$default_readings(), _rec_0);
}

function $Bool_and(_a_0, _b_0) {
  if (!_a_0) {
    return false;
  } else {
    return _b_0;
  }
}

const $$Bool_and = $Bool_and;
const $$pick_archive_pre30 = $pick_archive_pre30;
const $$destruction_hold = $destruction_hold;
const $$pick_within_or = $pick_within_or;
const $$expired_non_archive = $expired_non_archive;
const $$opening_hold = $opening_hold;
const $$default_readings = $default_readings;export default {
  "default_readings": run_lib(() => run_loop($default_readings()), 0),
  "effective_art20": run_lib((a0,a1) => run_loop($effective_art20(a0,a1)), 2),
  "destruction_hold": run_lib((a0,a1) => run_loop($destruction_hold(a0,a1)), 2),
  "opening_hold": run_lib((a0,a1,a2) => run_loop($opening_hold(a0,a1,a2)), 3),
  "clearance_verdict": run_lib((a0) => run_loop($clearance_verdict(a0)), 1),
  "opening_candidate_pick": run_lib((a0,a1) => run_loop($opening_candidate_pick(a0,a1)), 2),
  "expired_non_archive": run_lib((a0,a1) => run_loop($expired_non_archive(a0,a1)), 2),
  "hold_or_open_or_closed": run_lib((a0,a1,a2) => run_loop($hold_or_open_or_closed(a0,a1,a2)), 3),
  "pick_within_or": run_lib((a0,a1) => run_loop($pick_within_or(a0,a1)), 2),
  "pick_archive_pre30": run_lib((a0,a1) => run_loop($pick_archive_pre30(a0,a1)), 2),
  "pick_selected_archive": run_lib((a0,a1,a2,a3,a4,a5,a6,a7) => run_loop($pick_selected_archive(a0,a1,a2,a3,a4,a5,a6,a7)), 8),
  "decide_by_appraisal": run_lib((a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11) => run_loop($decide_by_appraisal(a0,a1,a2,a3,a4,a5,a6,nat_in(a7),nat_in(a8),a9,nat_in(a10),a11)), 12),
  "disposition_with": run_lib((a0,a1) => run_loop($disposition_with(a0,a1)), 2),
  "disposition": run_lib((a0) => run_loop($disposition(a0)), 1),
};
