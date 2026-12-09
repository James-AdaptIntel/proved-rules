#!/bin/bash
# Regenerate the ES module from MODEL.bend and record the hashes the drift test checks.
# Run from anywhere; needs bend on the PATH (built with 2.0.40) (brew install bend).
set -eu
cd "$(dirname "$0")"
bend MODEL.bend --check-only
bend PROOF.bend
bend MODEL.bend -o app_scam_reimbursement.mjs
shasum -a 256 MODEL.bend app_scam_reimbursement.mjs > app_scam_reimbursement.mjs.sha256
cat app_scam_reimbursement.mjs.sha256
