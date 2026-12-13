#!/usr/bin/env bash
# The runner host's install step (.agent/runner.json "install"): runs when lean-toolchain
# changes. Installs elan (the Lean toolchain manager) if missing, then fetches the toolchain
# and builds, so a session starts with a warm build.
set -euo pipefail
export PATH="$HOME/.elan/bin:$PATH"
if ! command -v elan >/dev/null 2>&1; then
  curl -sSfL https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -o "${TMPDIR:-/tmp}/elan-init.sh"
  sh "${TMPDIR:-/tmp}/elan-init.sh" -y --default-toolchain none
fi
lake build
