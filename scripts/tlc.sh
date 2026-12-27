#!/usr/bin/env bash
# Usage: scripts/tlc.sh pass|violate MODULE CONFIG
# Runs spec/MODULE.tla with spec/CONFIG.cfg; exit 0 if the result is as expected.
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "usage: $0 pass|violate MODULE CONFIG" >&2
  exit 2
fi

# TLC exit codes: 0 = no error found, 12 = invariant violated.
case "$1" in
  pass) want=0 ;;
  violate) want=12 ;;
  *) echo "first argument must be pass or violate" >&2; exit 2 ;;
esac

jar=/tmp/tla2tools.jar
if [ ! -f "$jar" ]; then
  # Download to a temporary name so a broken download is never reused.
  part="$(mktemp)"
  curl -fsSL -o "$part" https://github.com/tlaplus/tlaplus/releases/download/v1.7.4/tla2tools.jar
  mv "$part" "$jar"
fi

cd "$(dirname "$0")/../spec"
got=0
java -cp "$jar" tlc2.TLC -metadir "$(mktemp -d)" -config "$3.cfg" "$2.tla" || got=$?

if [ "$got" -ne "$want" ]; then
  echo "FAIL: expected TLC exit code $want ($1), got $got" >&2
  exit 1
fi
echo "OK: TLC exit code $got, as expected ($1)"
