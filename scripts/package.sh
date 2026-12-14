#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:?Output directory required}; commit=${2:?Commit required}
[[ $commit =~ ^[a-f0-9]{40}$ ]] || { echo 'Expected full Git commit hash' >&2; exit 1; }
mkdir -p "$out"; out=$(realpath "$out")
[[ ! -e "$out/app.zip" ]] || { echo 'Output already exists' >&2; exit 1; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cp -r "$root/app/public" "$tmp/"
cp "$root/app/"{server.cjs,readiness.cjs,telemetry.cjs,package.json,package-lock.json} "$tmp/"
if [[ -d "$root/app/node_modules" ]]; then cp -a "$root/app/node_modules" "$tmp/"; fi
printf '{"commit":"%s"}
' "$commit" > "$tmp/release.json"
(cd "$tmp" && zip -q -r "$out/app.zip" .)
cp "$root/infra/main.bicep" "$out/"
cp "$root/scripts/"{deploy-local.sh,smoke.sh} "$out/"
printf '%s
' "$commit" > "$out/COMMIT"
(cd "$out" && sha256sum app.zip main.bicep deploy-local.sh smoke.sh COMMIT > SHA256SUMS)
