#!/bin/bash
# Regenerate the ES module from MODEL.bend and record the hashes the drift test checks.
# MODEL.bend is a layer over ../app_scam_reimbursement/MODEL.bend, so the module holds
# both and that file's hash is recorded too.
# Run from anywhere; needs bend on the PATH (built with 2.0.40) (brew install bend).
set -eu
cd "$(dirname "$0")"
bend MODEL.bend --check-only
bend PROOF.bend
bend MODEL.bend -o chaps_scam_reimbursement.mjs
shasum -a 256 MODEL.bend chaps_scam_reimbursement.mjs ../app_scam_reimbursement/MODEL.bend > chaps_scam_reimbursement.mjs.sha256
cat chaps_scam_reimbursement.mjs.sha256
