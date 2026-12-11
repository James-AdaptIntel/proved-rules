#!/usr/bin/env python3
"""Two-pass adversarial audit runner for uk_transaction_reporting_scope_spec.md
using Claude Fable 5.2 (`claude-fable-5-2`).

Modes:
  --prepare     Assemble the cached audit bundle across the spec and 5 primary sources.
  --check-key   Run a minimal ping to verify API key and model access.
  --run 1 2     Stream selected passes sequentially (Pass 1 warms the 5m cache, Pass 2 reads it)
                with max_tokens=128000, adaptive thinking, and effort="high".
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys
import threading
import time
from pathlib import Path
from typing import Any

import anthropic

MODEL_ID = "claude-fable-5-2"
SCRIPT_DIR = Path(__file__).resolve().parent
BUNDLE_FILE = SCRIPT_DIR / "bundle.txt"
MANIFEST_FILE = SCRIPT_DIR / "bundle_manifest.json"
USAGE_FILE = SCRIPT_DIR / "usage.json"
KEY_FILE = Path.home() / ".anthropic_audit_key"

BRAIN_DIR = Path("/Users/james/.gemini/antigravity/brain/9d9c7d2a-2691-46b8-b758-a01e8f6da775")
SOURCES_DIR = BRAIN_DIR / "scratch" / "mifir_sources"

BUNDLE_FILES: list[tuple[str, Path]] = [
    ("spec/uk_transaction_reporting_scope_spec.md", BRAIN_DIR / "uk_transaction_reporting_scope_spec.md"),
    ("sources/mifir_art26.txt", SOURCES_DIR / "mifir_art26.txt"),
    ("sources/mifir_art2.txt", SOURCES_DIR / "mifir_art2.txt"),
    ("sources/rao_art89.txt", SOURCES_DIR / "rao_art89.txt"),
    ("sources/market_watch_65.txt", SOURCES_DIR / "market_watch_65.txt"),
    ("sources/market_watch_70.txt", SOURCES_DIR / "market_watch_70.txt"),
    ("sources/ps26_15.txt", SOURCES_DIR / "ps26_15.txt"),
    ("sources/cp26_34.txt", SOURCES_DIR / "cp26_34.txt"),
    ("audit/pass1_legal.md", SCRIPT_DIR / "pass1_legal.md"),
    ("audit/pass2_formal_blotter.md", SCRIPT_DIR / "pass2_formal_blotter.md"),
]

# Pricing for claude-fable-5-2 (USD per million tokens)
PRICE_INPUT_PER_M = 8.0
PRICE_CACHE_WRITE_PER_M = 10.0
PRICE_CACHE_READ_PER_M = 0.80
PRICE_OUTPUT_PER_M = 40.0

PASS_SPECS: dict[int, dict[str, str]] = {
    1: {
        "name": "UK MiFIR & FCA MAR 14 Legal / Regulatory Auditor",
        "filename": "pass1_legal.md",
        "prompt": (
            "You are an external **UK MiFIR & FCA MAR 14 Legal and Regulatory Auditor**.\n\n"
            "Your system context contains:\n"
            "1. Our proposed specification (`spec/uk_transaction_reporting_scope_spec.md`), including the scope boundary, 10 numbered Readings, `MODEL.bend` decision logic, `LAWS.bend` claims, and `blotter.csv` schema.\n"
            "2. The full extracted texts of all 5 primary sources: UK MiFIR Article 26 (`sources/mifir_art26.txt`), FCA Market Watch 65 (`sources/market_watch_65.txt`), FCA Market Watch 70 (`sources/market_watch_70.txt`), FCA PS26/15 & FCA 2026/52 (`sources/ps26_15.txt`), and FCA CP26/34 & MAR TP 5 (`sources/cp26_34.txt`).\n\n"
            "Work strictly from the texts in your context (never cite provisions from memory; if another provision or instrument is needed, name it explicitly without guessing its wording).\n\n"
            "Conduct a ruthless legal and regulatory audit focusing strictly on:\n"
            "1. Verifying every statutory, Handbook, and policy quotation, date, and provision cited in `spec/uk_transaction_reporting_scope_spec.md` against the 5 full primary texts in the bundle.\n"
            "2. Hunting for **legal errors or omitted provisions/exceptions** in UK MiFIR Art. 26, Market Watch 65/70, PS26/15 (`FCA 2026/52` Annex A & B), and CP26/34 (`MAR TP 5`) that make our `assess` decision logic give the wrong answer on a concrete trade.\n"
            "3. Evaluating all **10 numbered Readings** in Section 3: are our defaults legally defensible? Did we miss an unstated hidden reading? Specifically evaluate:\n"
            "   - Reading 3 (Gibraltar during 2026-08-03..2028-04-02 supervisory flexibility),\n"
            "   - Reading 5 (FIRDS T+7 safe harbour `MAR 14.5.3G` scope and applicability),\n"
            "   - Reading 6 (`admission_requested` in limb `(a)` vs `MAR 14.5.5G(1)` voluntary reporting),\n"
            "   - Reading 7 (`uk_overseas_mtf_otf_pre_2028`),\n"
            "   - Reading 8 (crypto-FX precedence),\n"
            "   - Reading 9 (fractional limb `(d)` vs FX carve-out),\n"
            "   - Reading 10 (`MAR 14.5.5G(3)` \"has not confirmed\" vs `CP26/34` para 2.31 & `PS26/15` Table 1).\n\n"
            "Respond in concise, high-signal technical Markdown with zero flattery. Use exactly these sections:\n"
            "1. `## Confirmed Defects` (grouped by severity: CRITICAL, HIGH, MEDIUM, LOW; every finding MUST include concrete trade facts in `Case` / `blotter.csv` shape, the model's answer, the source-required answer, and verbatim source quotes with provision numbers)\n"
            "2. `## Unstated Readings & Open Judgment Calls`\n"
            "3. `## Verified Accuracies` (brief factual list of citations, dates, and mechanisms verified accurate)"
        ),
    },
    2: {
        "name": "Formal Spec (Bend 2 / Laws / Mutants) & Mid-Tier Compliance Desk Auditor",
        "filename": "pass2_formal_blotter.md",
        "prompt": (
            "You are an external **Formal Specification (Bend 2 / Laws / Mutants) and Mid-Tier UK Compliance Desk Auditor**.\n\n"
            "Your system context contains `spec/uk_transaction_reporting_scope_spec.md` and the full extracted texts of all 5 primary regulatory sources.\n\n"
            "Conduct a ruthless technical and practical audit focusing strictly on:\n"
            "1. Auditing the exact `MODEL.bend` types and `assess` 5-step priority order in Section 4 for **priority and interaction bugs** — e.g. dual-listed UK+EU instruments under supervisory flexibility, FX derivatives traded on a UK venue vs off-venue, `Index` vs `Basket` with `apply_firds_t7_safe_harbour = True`, OTC TOTV match combined with FX exclusion or supervisory flexibility, `admission_requested` combined with `SingleChain` or `fractional_ref`, package transactions under `MAR 14.13.22G`, or overlapping `(a)` and `(d)` matches.\n"
            "2. Auditing the 14 planned `LAWS.bend` claims and 15 `mistakes.py` planted mutants in Section 5: which realistic coding or compliance bugs in `MODEL.bend` would survive all 14 claims and all 15 mutants? Are any planned claims vacuous, subtly false under the proposed `assess` order, or weaker than described?\n"
            "3. Auditing `blotter.csv` and the 4-panel `studies/mifir_blotter/` report in Section 6 from the standpoint of a real Head of Compliance / Regulatory Reporting at a mid-tier UK broker or UK branch of a third-country firm: which columns can firms actually populate from OMS + FCA FIRDS (`Upcoming RCA`, ISIN, CFI, MIC) vs which are unrealistic? What missing columns or false-positive/false-negative traps would break the 4-panel report in production?\n\n"
            "Respond in concise, high-signal technical Markdown with zero flattery. Do not comment on prose style or suggest out-of-scope features listed in `not_covered` unless an omission makes the instrument-scope answer misleading without an extra flag.\n"
            "Use exactly these sections:\n"
            "1. `## Confirmed Defects` (grouped by severity: CRITICAL, HIGH, MEDIUM, LOW; every logic finding MUST include a concrete `Case` / `blotter.csv` test case)\n"
            "2. `## Open Design Trade-offs`\n"
            "3. `## Verified Strengths`"
        ),
    },
    3: {
        "name": "Confirming Verification Auditor (v2 Spec Pre-Implementation Gate)",
        "filename": "pass3_confirm_v2.md",
        "prompt": (
            "You are conducting a **Confirming Verification Audit** of our revised **v2 specification** (`spec/uk_transaction_reporting_scope_spec.md`) against all 7 primary regulatory sources (`sources/mifir_art26.txt`, `sources/mifir_art2.txt`, `sources/rao_art89.txt`, `sources/market_watch_65.txt`, `sources/market_watch_70.txt`, `sources/ps26_15.txt`, `sources/cp26_34.txt`) and the two prior audit reports (`audit/pass1_legal.md`, `audit/pass2_formal_blotter.md`).\n\n"
            "Work strictly from the texts in your context. Check three things only:\n"
            "1. **Resolution of Pass 1 & Pass 2 Defects:** Verify item-by-item whether every CRITICAL, HIGH, and MEDIUM defect from Pass 1 (`C1`, `H1–H6`, `M1–M7`) and Pass 2 (`C1–C3`, `H1–H7`, `M1–M9`) is genuinely resolved in v2. Name any defect whose fix is incomplete, contradictory, or broken.\n"
            "2. **New Regressions or Quotation Failures in v2:** Check whether v2 introduced any new legal error, priority/interaction bug in `assess` Steps 1–5, vacuous/false claim among the 24 `LAWS.bend` claims, missing mutant killing claim, or any double-quoted string in `spec/uk_transaction_reporting_scope_spec.md` Section 2 that does NOT appear verbatim (after whitespace/punctuation normalisation) in the 7 primary source files.\n"
            "3. **Pre-Implementation Verdict:** Give a clear final gate verdict (`GO`, `GO WITH MINOR EDITS`, or `NO-GO`) and list any exact edits needed before writing `MODEL.bend`, `LAWS.bend`, `PROOF.bend`, and `studies/mifir_blotter/`.\n\n"
            "Respond in concise, high-signal technical Markdown with zero flattery. Use exactly these sections:\n"
            "1. `## Gate Verdict`\n"
            "2. `## Defect Resolution Check` (compact table or list covering Pass 1 & Pass 2 CRITICAL/HIGH/MEDIUM items)\n"
            "3. `## Remaining or Newly Introduced Defects` (grouped by severity: CRITICAL, HIGH, MEDIUM, LOW, with concrete cases)\n"
            "4. `## Quotation Check`"
        ),
    },
}


def load_api_key() -> str:
    if KEY_FILE.exists():
        key = KEY_FILE.read_text(encoding="utf-8").strip()
        if key:
            return key
    env_key = os.environ.get("ANTHROPIC_API_KEY", "").strip()
    if env_key:
        return env_key
    raise SystemExit(f"No API key found in {KEY_FILE} or ANTHROPIC_API_KEY.")


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def prepare_bundle() -> str:
    sections: list[str] = []
    manifest: list[dict[str, Any]] = []

    for label, path in BUNDLE_FILES:
        if not path.exists():
            raise SystemExit(f"Missing required bundle file: {path}")
        raw = path.read_bytes()
        text = raw.decode("utf-8", errors="replace").strip()
        sections.append(f"=== FILE: {label} ===\n{text}\n=== END FILE: {label} ===")
        manifest.append(
            {
                "label": label,
                "path": str(path),
                "bytes": len(raw),
                "chars": len(text),
                "sha256": sha256_bytes(raw),
            }
        )

    bundle_text = "\n\n".join(sections) + "\n"
    BUNDLE_FILE.write_text(bundle_text, encoding="utf-8")
    MANIFEST_FILE.write_text(
        json.dumps(
            {
                "bundle_chars": len(bundle_text),
                "estimated_tokens": round(len(bundle_text) / 4),
                "files": manifest,
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"Prepared bundle: {len(bundle_text)} chars (~{round(len(bundle_text)/4)} tokens) across {len(manifest)} files.")
    return bundle_text


def check_key() -> None:
    key = load_api_key()
    client = anthropic.Anthropic(api_key=key, timeout=60.0)
    resp = client.messages.create(
        model=MODEL_ID,
        max_tokens=16,
        messages=[{"role": "user", "content": "Reply with OK only."}],
    )
    text = "".join(b.text for b in resp.content if getattr(b, "type", None) == "text")
    print(f"Key check OK: model={resp.model}, reply={text!r}, usage={resp.usage.model_dump()}")


def compute_pass_cost(usage: Any) -> dict[str, Any]:
    in_tok = int(getattr(usage, "input_tokens", 0) or 0)
    cw_tok = int(getattr(usage, "cache_creation_input_tokens", 0) or 0)
    cr_tok = int(getattr(usage, "cache_read_input_tokens", 0) or 0)
    out_tok = int(getattr(usage, "output_tokens", 0) or 0)

    cost = (
        (in_tok / 1_000_000.0) * PRICE_INPUT_PER_M
        + (cw_tok / 1_000_000.0) * PRICE_CACHE_WRITE_PER_M
        + (cr_tok / 1_000_000.0) * PRICE_CACHE_READ_PER_M
        + (out_tok / 1_000_000.0) * PRICE_OUTPUT_PER_M
    )
    return {
        "input_tokens": in_tok,
        "cache_creation_input_tokens": cw_tok,
        "cache_read_input_tokens": cr_tok,
        "output_tokens": out_tok,
        "cost_usd": round(cost, 4),
    }


def run_single_pass(
    client: anthropic.Anthropic,
    bundle_text: str,
    pass_num: int,
    usage_lock: threading.Lock,
    usage_summary: dict[str, Any],
) -> None:
    spec = PASS_SPECS[pass_num]
    out_path = SCRIPT_DIR / spec["filename"]
    thinking_path = SCRIPT_DIR / f"pass{pass_num}_thinking.txt"
    print(f"\n=== Running Pass {pass_num}: {spec['name']} ({MODEL_ID}, effort=high, max_tokens=128000) ===", flush=True)

    t0 = time.monotonic()
    last_progress = t0
    thinking_chars = 0
    text_chars = 0

    with client.messages.stream(
        model=MODEL_ID,
        max_tokens=128000,
        thinking={"type": "adaptive"},
        output_config={"effort": "high"},
        system=[
            {
                "type": "text",
                "text": bundle_text,
                "cache_control": {"type": "ephemeral"},
            }
        ],
        messages=[{"role": "user", "content": spec["prompt"]}],
    ) as stream:
        for event in stream:
            if getattr(event, "type", None) == "content_block_delta":
                delta = getattr(event, "delta", None)
                delta_type = getattr(delta, "type", None)
                if delta_type == "thinking_delta":
                    thinking_chars += len(getattr(delta, "thinking", "") or "")
                elif delta_type == "text_delta":
                    text_chars += len(getattr(delta, "text", "") or "")

            now = time.monotonic()
            if now - last_progress >= 15.0:
                ts = time.strftime("%H:%M:%S")
                elapsed_now = round(now - t0, 1)
                print(
                    f"[{ts}] Pass {pass_num}: {elapsed_now}s elapsed, "
                    f"thinking={thinking_chars} chars, text={text_chars} chars",
                    flush=True,
                )
                last_progress = now

        final_msg = stream.get_final_message()

    elapsed = round(time.monotonic() - t0, 1)
    thinking_parts = [
        getattr(block, "thinking", "")
        for block in final_msg.content
        if getattr(block, "type", None) == "thinking" and getattr(block, "thinking", "")
    ]
    if thinking_parts:
        thinking_path.write_text("\n\n---\n\n".join(thinking_parts).strip() + "\n", encoding="utf-8")

    text_parts = [
        block.text for block in final_msg.content if getattr(block, "type", None) == "text"
    ]
    report_md = "\n\n".join(text_parts).strip() + "\n"
    out_path.write_text(report_md, encoding="utf-8")

    pass_usage = compute_pass_cost(final_msg.usage)
    pass_usage.update(
        {
            "pass": pass_num,
            "name": spec["name"],
            "output_file": str(out_path),
            "thinking_file": str(thinking_path) if thinking_parts else None,
            "model": final_msg.model,
            "stop_reason": final_msg.stop_reason,
            "elapsed_seconds": elapsed,
            "report_chars": len(report_md.strip()),
        }
    )

    with usage_lock:
        usage_passes = usage_summary.setdefault("passes", {})
        usage_passes[str(pass_num)] = pass_usage
        prior_cost = sum(p.get("cost_usd", 0.0) for p in usage_summary.get("prior_runs", []))
        current_cost = sum(p.get("cost_usd", 0.0) for p in usage_passes.values())
        usage_summary["total_cost_usd"] = round(prior_cost + current_cost, 4)
        USAGE_FILE.write_text(json.dumps(usage_summary, indent=2) + "\n", encoding="utf-8")

    print(json.dumps(pass_usage, indent=2), flush=True)

    if final_msg.stop_reason == "max_tokens" or len(report_md.strip()) < 200:
        raise RuntimeError(
            f"Pass {pass_num} failed validation: stop_reason={final_msg.stop_reason}, "
            f"report_chars={len(report_md.strip())}"
        )


def run_passes(passes: list[int]) -> None:
    bundle_text = prepare_bundle()
    key = load_api_key()
    client = anthropic.Anthropic(api_key=key, timeout=1800.0)
    usage_lock = threading.Lock()

    usage_summary: dict[str, Any] = {}
    if USAGE_FILE.exists():
        usage_summary = json.loads(USAGE_FILE.read_text(encoding="utf-8"))

    prior_runs = usage_summary.setdefault("prior_runs", [])
    old_passes = usage_summary.get("passes", {})
    for p_str in list(old_passes.keys()):
        if int(p_str) in passes:
            prior_runs.append(old_passes.pop(p_str))

    for p in passes:
        run_single_pass(client, bundle_text, p, usage_lock, usage_summary)


def main() -> None:
    parser = argparse.ArgumentParser(description="Audit uk_transaction_reporting_scope_spec.md with Claude Fable 5.2.")
    parser.add_argument("--prepare", action="store_true", help="Build bundle.txt and bundle_manifest.json only.")
    parser.add_argument("--check-key", action="store_true", help="Verify API key and model access.")
    parser.add_argument("--run", nargs="+", type=int, choices=[1, 2, 3], help="Run selected passes sequentially (1, 2, 3).")
    args = parser.parse_args()

    if not any([args.prepare, args.check_key, args.run]):
        parser.print_help()
        sys.exit(2)

    if args.prepare:
        prepare_bundle()
    if args.check_key:
        check_key()
    if args.run:
        run_passes(args.run)


if __name__ == "__main__":
    main()
