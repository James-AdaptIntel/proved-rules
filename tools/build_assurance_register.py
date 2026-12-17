#!/usr/bin/env python3
"""Write each rule's assurance register, and the library's, from the rule's own files.

    python3 tools/build_assurance_register.py           write rules/<rule>/assurance.json
                                                        and docs/assurance-register.json
    python3 tools/build_assurance_register.py --check   write nothing; fail if any register
                                                        is not what the files give

Every figure is read from a file on disk: claims from LAWS.bend, worked examples from
examples.json, planted mistakes from mistakes.py, challenges from challenges.json, sources
from sources.json, digests from the files themselves. Nothing is run and nothing is dated
by the clock, so the same files always give the same registers.

The registers keep apart what docs/assurance-boundary.md keeps apart: claims proved for
every case, claims about a single case, worked examples, and a finite set of planted
mistakes are counted separately, and SHA-256 digests identify files without saying anything
about what the files do.
"""

from __future__ import annotations

import argparse
import hashlib
import importlib.util
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RULES = ROOT / "rules"
LIBRARY_REGISTER = ROOT / "docs" / "assurance-register.json"
RULE_REGISTER = "assurance.json"

# The seven boundaries a challenge can be filed against: three into the rule, two about it,
# two out of it.
BOUNDARIES = ("interpretation", "factual", "authority", "computational", "proof",
              "implementation", "execution")
OUTCOMES = ("changed", "held", "open")
# The words an assurance property may use for what is stated, enforced and proved.
STATED = ("yes", "no", "target", "required of caller")
ENFORCED = ("yes", "tested", "weekly watch", "deployment-dependent", "no")
PROVED = ("yes", "no")
KERNEL = "BendTT (consistency, termination, and equality soundness proved in Lean 4.34.0)"

_check_spec = importlib.util.spec_from_file_location("check_for_register", ROOT / "check.py")
_check = importlib.util.module_from_spec(_check_spec)
_check_spec.loader.exec_module(_check)


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rule_folders() -> list[Path]:
    return sorted(p for p in RULES.iterdir() if (p / "MODEL.bend").is_file())


def recorded_digests(rule: Path) -> dict[str, str]:
    recorded = {}
    for line in (rule / f"{rule.name}.mjs.sha256").read_text().splitlines():
        if line.strip():
            digest, _, name = line.strip().partition("  ")
            recorded[name] = digest
    return recorded


def reference_tests(rule: Path) -> dict:
    """What test_model.py checks beyond the worked examples, read from its text: random
    sweeps, exhaustive sweeps over every combination, or an independent oracle."""
    text = (rule / "test_model.py").read_text()
    kinds = []
    if re.search(r"^\s*import random|\brandom\.", text, re.M):
        kinds.append("random sweep against inline reference logic")
    if re.search(r"itertools|\bproduct\(", text):
        kinds.append("exhaustive sweep over combinations")
    if re.search(r"\boracle\b", text):
        kinds.append("independent oracle (oracle.py)")
    return {
        "test_functions": len(re.findall(r"^def test_", text, re.M)),
        "scope": "examples and reference checks" if kinds else "worked examples only",
        "reference_checks": kinds,
        "differential_harness": ("differential.py, run by hand only (not in check.py or CI)"
                                 if (rule / "differential.py").is_file() else None),
        "note": "Tests over chosen cases: evidence, not proof.",
    }


def challenge_summary(challenges: list[dict]) -> dict:
    by_boundary = {b: sum(c.get("boundary") == b for c in challenges) for b in BOUNDARIES}
    also = {b: sum(b in c.get("secondary_boundaries", []) for c in challenges) for b in BOUNDARIES}
    return {
        "total": len(challenges),
        "by_outcome": {o: sum(c.get("outcome") == o for c in challenges) for o in OUTCOMES},
        "by_boundary": by_boundary,
        "also_touching": also,
        "by_boundary_and_outcome": {
            b: {o: sum(c.get("boundary") == b and c.get("outcome") == o for c in challenges)
                for o in OUTCOMES} for b in BOUNDARIES},
    }


def prop(boundary: str, property_: str, stated: str, enforced: str, proved: str, domain: str,
         evidence: list[str], limits: str) -> dict:
    return {"boundary": boundary, "property": property_, "stated": stated, "enforced": enforced,
            "proved": proved, "domain": domain, "evidence": evidence, "limits": limits}


def matrix(rule: Path, meta: dict, counts: dict, sources: list[dict], refs: dict,
           dependencies: list[str]) -> list[dict]:
    """The claim-specific register: for each property, what is stated, enforced and proved,
    over what domain, and where it stops. Every line follows docs/assurance-boundary.md."""
    name = rule.name
    required = meta.get("input", {}).get("required", [])
    reviewed = meta.get("reviewed_by")
    rows = [
        prop("interpretation", "Quoted passages appear word for word in the recorded sources",
             "yes", "weekly watch", "no", f"{len(sources)} recorded source(s)",
             ["sources.json", "check_quotations.py (weekly source watch)"],
             "Checks quotation and source change only. Says nothing about whether the reading of "
             "the wording is the one a court, tribunal or regulator would adopt."),
        prop("interpretation", "Open interpretive choices are written down as numbered readings",
             "yes", "no", "no", "README.md",
             ["README.md", "challenges.json"],
             "The readings are the authors' choices. No proof covers which reading is right."),
        prop("factual", "Facts outside the declared input description are refused, not defaulted to false",
             "yes", "yes", "no",
             f"rule.json input: {len(required)} required top-level field(s)",
             ["rule.json", "lib/schema.mjs", "run_model.mjs"],
             "Enforced by the schema check and the wrapper at run time, which are tested, not proved."),
        prop("factual", "Caller-supplied facts are true of the real case",
             "required of caller", "no", "no", "external environment",
             ["rule.json caution"],
             "The rule computes from the facts it is given. It does not fetch registers or "
             "classify ambiguous real-world facts."),
        prop("authority", "The reading has been reviewed by an independent specialist",
             "yes" if reviewed else "no", "no", "no",
             f"reviewed_by: {reviewed if reviewed else 'null (no independent specialist review yet)'}",
             ["rule.json reviewed_by", "reviews/"],
             "Review by the authors and by AI models is recorded in reviews/ and challenges.json; "
             "it is not specialist sign-off."),
        prop("authority", "Only approved readings may be selected in use",
             "no", "deployment-dependent", "no", "production interface",
             ["rule.json caution", "lib/envelope.mjs"],
             "Who may adopt a reading or a finding is decided by the deployment, not the rule."),
        prop("computational", "The model is well formed and terminates, with nothing marked @unsafe",
             "yes", "yes", "yes", "MODEL.bend" + (" and " + ", ".join(dependencies) if dependencies else ""),
             ["bend MODEL.bend --check-only", "check.py no_unsafe"],
             "Holds of the formal model only."),
        prop("proof", f"The {counts['general']} universal (for-every-case) claims in LAWS.bend hold",
             "yes", "yes", "yes", "formal model, every input the claim quantifies over",
             ["LAWS.bend", "PROOF.bend", f"bend PROOF.bend --verdict ({KERNEL})"],
             "Proves the model satisfies the stated claims. Does not show the claims are complete "
             "or capture the law."),
        prop("proof", f"The {counts['single']} single-case assertions in LAWS.bend hold",
             "yes", "yes", "yes", "formal model, one stated case each",
             ["LAWS.bend", "PROOF.bend", f"bend PROOF.bend --verdict ({KERNEL})"],
             "Each covers one case only."),
        prop("proof", f"Each of the {counts['mistakes']} planted mistakes is caught",
             "yes", "tested", "no", f"finite: {counts['mistakes']} planted mutation(s)",
             ["mistakes.py", "mutation_check.py"],
             "A finite mutation check of the claims' strength, not a universal proof."),
        prop("proof", f"The {counts['examples']} worked examples give the hand-worked answers",
             "yes", "tested", "no", f"{counts['examples']} chosen case(s)",
             ["examples.json", "test_model.py"],
             "Hand-worked answers on chosen edge cases. "
             + ("test_model.py also runs " + "; ".join(refs["reference_checks"]) + "."
                if refs["reference_checks"] else "test_model.py checks the worked examples only.")),
        prop("implementation", "The delivered module is the one MODEL.bend builds, byte for byte",
             "yes", "yes", "no", f"{name}.mjs",
             [f"{name}.mjs.sha256", "check.py module_is_current (rebuild with pinned bend 2.0.41)"],
             "Artefact identity only: SHA-256 digests identify the files; they do not show "
             "that compilation preserves the model."),
        prop("implementation", "Delivered JavaScript preserves the formal semantics",
             "target", "tested", "no", f"{name}.mjs",
             ["examples.json", "test_model.py", "tests/random.test.mjs"],
             "No verified compiler equivalence between Bend source, BendTT terms and the "
             "JavaScript emitted by bend."),
        prop("implementation", "The handwritten wrapper and schema encode and decode faithfully",
             "yes", "tested", "no", "run_model.mjs and rule.json",
             ["tests/random.test.mjs", "tests/wrappers.test.mjs", "tests/schema.test.mjs"],
             "Not proved equivalent to MODEL.bend. Calling run_model.mjs directly bypasses schema "
             "checks, hash checks and caution metadata."),
        prop("execution", "Library, browser, batch and MCP calls give the same answers",
             "yes", "tested", "no", "index.mjs, browser.mjs, lib/batch.mjs, mcp/server.mjs",
             ["tests/browser.test.mjs", "tests/batch.test.mjs", "tests/server.test.mjs"],
             "Tested on worked examples and generated cases."
             + (" A differential harness (differential.py) is run by hand only."
                if refs["differential_harness"] else "")),
        prop("execution", "An AI caller preserves the answer verbatim",
             "no", "deployment-dependent", "no", "host application",
             ["mcp/server.mjs"],
             "The protocol does not force an assistant to call the tool or repeat its answer."),
    ]
    for row in rows:
        assert row["stated"] in STATED and row["enforced"] in ENFORCED and row["proved"] in PROVED, row
    return rows


def rule_register(rule: Path) -> dict:
    meta = json.loads((rule / "rule.json").read_text())
    general, single = _check.claim_counts((rule / "LAWS.bend").read_text())
    examples = len(json.loads((rule / "examples.json").read_text())["cases"])
    mistakes = _check.planted_mistakes(rule)
    challenges = json.loads((rule / "challenges.json").read_text())["challenges"]
    sources = json.loads((rule / "sources.json").read_text())["sources"]
    recorded = recorded_digests(rule)
    module = rule / f"{rule.name}.mjs"
    module_digest = sha256(module)
    if recorded.get(f"{rule.name}.mjs") != module_digest:
        raise SystemExit(f"{rule.name}: {module.name} does not match {module.name}.sha256")
    dependencies = sorted(n for n in recorded if n not in ("MODEL.bend", module.name))
    counts = {"general": general, "single": single, "examples": examples, "mistakes": mistakes}
    refs = reference_tests(rule)
    identity = {key: meta[key] for key in ("in_force_from", "in_force_to", "superseded_by")
                if meta.get(key) is not None}
    return {
        "about": ("Generated by tools/build_assurance_register.py from this rule's files. Do not "
                  "edit by hand. Universal claims, single-case claims, worked examples and planted "
                  "mistakes are counted apart; see docs/assurance-boundary.md."),
        "rule": rule.name,
        "title": meta.get("title"),
        "status": meta.get("status"),
        "reviewed_by": meta.get("reviewed_by"),
        "checked_on": meta.get("checked_on"),
        "review_by": meta.get("review_by"),
        **identity,
        "identity": {
            "module_sha256": module_digest,
            "wrapper_sha256": sha256(rule / "run_model.mjs"),
            "rule_json_sha256": sha256(rule / "rule.json"),
            "model_sha256": recorded["MODEL.bend"],
            "dependencies_sha256": {n: recorded[n] for n in dependencies},
            "note": "SHA-256 identifies these files. It is not a proof that the module preserves the model.",
        },
        "sources": {
            "count": len(sources),
            "list": [{"url": s.get("url"), "read_on": s.get("read_on"), "sha256": s.get("sha256")}
                     for s in sources],
        },
        "proofs": {
            "universal_for_all_claims": general,
            "single_case_claims": single,
            "total_claims": general + single,
            "kernel": KERNEL,
            "no_unsafe_checked": True,
            "scope": ("The BendTT terms for the stated model satisfy the stated claims. Not that the "
                      "claims are complete, that the reading is right, or that the JavaScript "
                      "preserves them."),
        },
        "tests": {
            "worked_examples": examples,
            "planted_mutations": {"count": mistakes,
                                  "note": "A finite mutation check, not a universal proof."},
            "python_reference_tests": refs,
        },
        "challenges": challenge_summary(challenges),
        "register": matrix(rule, meta, {**counts}, sources, refs, dependencies),
    }


def library_register(registers: list[dict]) -> dict:
    totals = {
        "rules": len(registers),
        "universal_for_all_claims": sum(r["proofs"]["universal_for_all_claims"] for r in registers),
        "single_case_claims": sum(r["proofs"]["single_case_claims"] for r in registers),
        "worked_examples": sum(r["tests"]["worked_examples"] for r in registers),
        "planted_mutations": sum(r["tests"]["planted_mutations"]["count"] for r in registers),
        "challenges": sum(r["challenges"]["total"] for r in registers),
    }
    return {
        "about": ("Generated by tools/build_assurance_register.py from every rule's files. Do not "
                  "edit by hand. Each rule's full register is rules/<rule>/assurance.json."),
        "boundaries": list(BOUNDARIES),
        "kernel": KERNEL,
        "totals": totals,
        "challenges_by_boundary": {b: sum(r["challenges"]["by_boundary"][b] for r in registers)
                                   for b in BOUNDARIES},
        "challenges_by_outcome": {o: sum(r["challenges"]["by_outcome"][o] for r in registers)
                                  for o in OUTCOMES},
        "rules": [{
            "rule": r["rule"],
            "status": r["status"],
            "reviewed_by": r["reviewed_by"],
            "checked_on": r["checked_on"],
            "review_by": r["review_by"],
            "module_sha256": r["identity"]["module_sha256"],
            "universal_for_all_claims": r["proofs"]["universal_for_all_claims"],
            "single_case_claims": r["proofs"]["single_case_claims"],
            "worked_examples": r["tests"]["worked_examples"],
            "planted_mutations": r["tests"]["planted_mutations"]["count"],
            "python_reference_tests": r["tests"]["python_reference_tests"]["scope"],
            "challenges": r["challenges"]["total"],
            "challenges_by_boundary": r["challenges"]["by_boundary"],
        } for r in registers],
    }


def render(data: dict) -> str:
    return json.dumps(data, indent=2, ensure_ascii=False) + "\n"


def expected() -> dict[Path, str]:
    """Every register file and the text it should hold."""
    registers = [rule_register(rule) for rule in rule_folders()]
    files = {rule / RULE_REGISTER: render(reg) for rule, reg in zip(rule_folders(), registers)}
    files[LIBRARY_REGISTER] = render(library_register(registers))
    return files


def drift(files: dict[Path, str]) -> list[str]:
    return [str(path.relative_to(ROOT)) for path, text in files.items()
            if not path.is_file() or path.read_text() != text]


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true",
                        help="write nothing; exit 1 if any register differs from what the files give")
    args = parser.parse_args(argv)
    files = expected()
    stale = drift(files)
    if args.check:
        if stale:
            print("Out of date (run python3 tools/build_assurance_register.py): " + ", ".join(stale))
            return 1
        print(f"{len(files)} assurance registers are what the files give")
        return 0
    for path in files:
        if str(path.relative_to(ROOT)) in stale:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(files[path])
    print(f"Wrote {len(stale)} of {len(files)} assurance registers")
    return 0


if __name__ == "__main__":
    sys.exit(main())
