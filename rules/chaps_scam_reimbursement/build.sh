#!/bin/bash
# Regenerate the ES module from MODEL.bend and record the hashes the drift test checks.
# MODEL.bend is a layer over ../app_scam_reimbursement/MODEL.bend, so the module holds
# both and that file's hash is recorded too, and so is ../../base/DATE.bend, which both import.
# Run from anywhere; needs bend on the PATH (built with 2.0.41: see CONTRIBUTING.md).
# This checks the proofs but does not recheck them with the Lean-proven kernel, which
# needs Lean 4: `python3 check.py` at the top of the library does that (bend PROOF.bend
# --verdict), and rebuilds this module to compare it byte for byte.
set -eu
cd "$(dirname "$0")"
bend MODEL.bend --check-only
bend PROOF.bend
bend MODEL.bend -o chaps_scam_reimbursement.mjs
shasum -a 256 MODEL.bend chaps_scam_reimbursement.mjs ../app_scam_reimbursement/MODEL.bend ../../base/DATE.bend > chaps_scam_reimbursement.mjs.sha256
cat chaps_scam_reimbursement.mjs.sha256
