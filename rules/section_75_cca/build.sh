#!/bin/bash
# Regenerate the ES module from MODEL.bend and record the hashes the drift test checks.
# Run from anywhere; needs bend on the PATH (built with 2.0.40) (brew install bend).
# This checks the proofs but does not recheck them with the Lean-proven kernel, which
# needs Lean 4: `python3 check.py` at the top of the library does that (bend PROOF.bend
# --verdict), and rebuilds this module to compare it byte for byte.
set -eu
cd "$(dirname "$0")"
bend MODEL.bend --check-only
bend PROOF.bend
bend MODEL.bend -o section_75_cca.mjs
shasum -a 256 MODEL.bend section_75_cca.mjs > section_75_cca.mjs.sha256
cat section_75_cca.mjs.sha256
