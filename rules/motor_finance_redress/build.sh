#!/bin/bash
set -eu
cd "$(dirname "$0")"
bend MODEL.bend --check-only
bend PROOF.bend
bend MODEL.bend -o motor_finance_redress.mjs
shasum -a 256 MODEL.bend motor_finance_redress.mjs > motor_finance_redress.mjs.sha256
cat motor_finance_redress.mjs.sha256
