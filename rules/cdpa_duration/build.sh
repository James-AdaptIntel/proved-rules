#!/bin/bash
# Regenerate the ES module from MODEL.bend and record the hashes the drift test checks.
# Run from anywhere; needs bend on the PATH (built with 2.0.41: see CONTRIBUTING.md).
set -eu
cd "$(dirname "$0")"
bend MODEL.bend --check-only
bend PROOF.bend
bend MODEL.bend -o cdpa_duration.mjs
shasum -a 256 MODEL.bend cdpa_duration.mjs > cdpa_duration.mjs.sha256
cat cdpa_duration.mjs.sha256
