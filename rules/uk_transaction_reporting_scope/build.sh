#!/bin/bash
# Regenerate the ES module from MODEL.bend and record the hashes the drift test checks.
# Run from anywhere; needs bend on the PATH (built with 2.0.41: see CONTRIBUTING.md).
set -eu
cd "$(dirname "$0")"
bend MODEL.bend --check-only
bend PROOF.bend
bend MODEL.bend -o uk_transaction_reporting_scope.mjs
shasum -a 256 MODEL.bend uk_transaction_reporting_scope.mjs ../../base/DATE.bend > uk_transaction_reporting_scope.mjs.sha256
cat uk_transaction_reporting_scope.mjs.sha256
