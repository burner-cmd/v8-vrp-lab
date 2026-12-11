#!/usr/bin/env bash
# Fetch the ASAN build artifact and keep it locally under build/.
# Usage: scripts/fetch-build.sh [run-id]
# With no run-id, uses the latest successful build-v8-asan run.
set -euo pipefail
cd "$(dirname "$0")/.."

export GH_TOKEN="${GH_TOKEN:-$(tr -d '[:space:]' < burner_github_token)}"

RUN_ID="${1:-}"
if [ -z "$RUN_ID" ]; then
  RUN_ID=$(gh run list --workflow=build-v8-asan.yml --status success --limit 1 \
             --json databaseId --jq '.[0].databaseId')
fi
if [ -z "$RUN_ID" ] || [ "$RUN_ID" = "null" ]; then
  echo "no successful build run found" >&2
  exit 1
fi

mkdir -p build
gh run download "$RUN_ID" -n v8-asan-14.6.206 -D build
tar -xzf build/v8-asan.tar.gz -C build
chmod +x build/d8 build/v8_libfuzzer_* 2>/dev/null || true
echo "build from run $RUN_ID is ready in build/"
./build/d8 --version
