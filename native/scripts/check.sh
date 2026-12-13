#!/usr/bin/env bash
# What a pull request's gates and Derived files jobs check
# (.github/workflows/native.yml), with the same settings: run in the
# linux/amd64 container (mise run linux:check), from any host, it gives the
# answer CI gives. See docs/testing.md.
#
#   scripts/check.sh [GATE...]     the gates named, or all of them
#
# 1. The fixpoint (A1 = A2) from the pinned release and the gates, four at a
#    time with 14 GiB each, as CI runs them.
# 2. Every derived file is what its generator makes.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "$(uname -s)-$(uname -m)" != Linux-x86_64 ]]; then
  echo 'check.sh runs on Linux x86-64: use mise run linux:check' >&2
  exit 2
fi
# Emulated x86-64 (Rosetta or QEMU, as in the container on Apple silicon)
# gives no ptrace, ignores strace's fault injection, fails under an
# address-space limit and prints some floats otherwise: a third of the gates
# fail there whatever the change. Its answer is not CI's.
if grep -qiE 'rosetta|qemu' /proc/self/maps || grep -q VirtualApple /proc/cpuinfo; then
  if [[ "${ALCHEM_CHECK_EMULATED:-}" != 1 ]]; then
    echo 'check.sh: this x86-64 is emulated, where many gates fail whatever the change (docs/testing.md).' >&2
    echo 'Run it on a Linux x86-64 machine, or set ALCHEM_CHECK_EMULATED=1 to run it anyway.' >&2
    exit 2
  fi
  echo 'check.sh: emulated x86-64: failures of ptrace, strace and memory gates are expected here' >&2
fi
step() { echo "== $*"; }

step dependencies
# QEMU and an ARM64 assembler, for the ARM64 gates (build/arm64-tools).
bash scripts/fetch-arm64-tools.sh

step 'fixpoint and gates'
ALCHEM_VERIFY_MEMORY=14G python3 scripts/verify-quick.py --jobs 4 "$@"

step 'derived files'
python3 scripts/verify-derived.py

step 'all passed'
