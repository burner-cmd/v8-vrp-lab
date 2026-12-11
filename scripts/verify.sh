#!/usr/bin/env bash
# Verify a V8 candidate PoC against the latest successful ASAN build artifact.
# Usage: scripts/verify.sh <poc.js> [extra d8 flags...]
set -euo pipefail
cd "$(dirname "$0")/.."

POC="${1:?usage: verify.sh <poc.js> [d8 flags...]}"
shift || true

if [ ! -x build/d8 ]; then
  export GH_TOKEN="${GH_TOKEN:-$(tr -d '[:space:]' < burner_github_token)}"
  RUN_ID=$(gh run list --workflow=build-v8-asan.yml --status success --limit 1 --json databaseId --jq '.[0].databaseId')
  if [ -z "${RUN_ID}" ]; then
    echo "no successful build run yet" >&2
    exit 1
  fi
  mkdir -p build
  gh run download "$RUN_ID" -n v8-asan-14.6.206 -D build
  tar -xzf build/v8-asan.tar.gz -C build
  chmod +x build/d8 build/v8_libfuzzer_* 2>/dev/null || true
fi

exec ./build/d8 --allow-natives-syntax "$@" "$POC"
