#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TOOLCHAIN="$(tr -d '[:space:]' < lean-toolchain)"
if [[ -z "$TOOLCHAIN" ]]; then
  echo "lean-toolchain is empty" >&2
  exit 1
fi

export ELAN_HOME="${ELAN_HOME:-$HOME/.elan}"
ELAN_BIN="$ELAN_HOME/bin"

if [[ ! -x "$ELAN_BIN/elan" ]]; then
  installer="$(mktemp)"
  trap 'rm -f "$installer"' EXIT

  curl --fail --location --silent --show-error \
    --retry 5 --retry-all-errors --retry-delay 2 \
    https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh \
    --output "$installer"

  installed=false
  for attempt in 1 2 3 4 5; do
    if sh "$installer" -y --default-toolchain none --no-modify-path; then
      installed=true
      break
    fi
    if [[ "$attempt" -lt 5 ]]; then
      sleep "$((attempt * 2))"
    fi
  done
  if [[ "$installed" != true ]]; then
    echo "elan installation failed after five attempts" >&2
    exit 1
  fi
fi

export PATH="$ELAN_BIN:$PATH"
if [[ -n "${GITHUB_PATH:-}" ]]; then
  printf '%s\n' "$ELAN_BIN" >> "$GITHUB_PATH"
fi

installed=false
for attempt in 1 2 3 4 5; do
  if elan toolchain install "$TOOLCHAIN"; then
    installed=true
    break
  fi
  if [[ "$attempt" -lt 5 ]]; then
    sleep "$((attempt * 2))"
  fi
done
if [[ "$installed" != true ]]; then
  echo "Lean toolchain $TOOLCHAIN could not be installed after five attempts" >&2
  exit 1
fi

elan run "$TOOLCHAIN" lean --version
elan run "$TOOLCHAIN" lake --version
