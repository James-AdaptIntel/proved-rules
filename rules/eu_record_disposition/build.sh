#!/bin/bash
# Regenerate the ES module from MODEL.bend and record the hashes the drift test checks.
# Run from anywhere; needs bend on the PATH (built with 2.0.41) (brew install bend).
set -eu
cd "$(dirname "$0")"
bend MODEL.bend --check-only
bend PROOF.bend
bend MODEL.bend -o eu_record_disposition.mjs
shasum -a 256 MODEL.bend eu_record_disposition.mjs ../../base/NAT.bend ../../base/BOOL.bend > eu_record_disposition.mjs.sha256
cat eu_record_disposition.mjs.sha256
