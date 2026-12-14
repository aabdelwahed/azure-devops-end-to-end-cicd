#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
: "${TRIVY_IMAGE:?Set TRIVY_IMAGE to a reviewed Trivy image digest}"
[[ $TRIVY_IMAGE =~ ^(docker.io/)?aquasec/trivy@sha256:[0-9a-f]{64}$ ]] || { echo 'Use a verified aquasec/trivy digest' >&2; exit 1; }
tmp=$(mktemp -d); chmod 700 "$tmp"; trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/cache" "$tmp/arm"
az bicep build --file "$root/infra/main.bicep" --outfile "$tmp/arm/main.json"
docker pull "$TRIVY_IMAGE"
scan() {
  local label=$1; shift
  if docker run --rm --user "$(id -u):$(id -g)" -e HOME=/cache -e TRIVY_CACHE_DIR=/cache     -v "$root:/src:ro,Z" -v "$tmp/arm:/arm:ro,Z" -v "$tmp/cache:/cache:Z"     "$TRIVY_IMAGE" "$@" --format json --exit-code 1 > "$tmp/$label.json"; then
    echo "$label scan passed"
  else
    echo "$label scan failed or scanner error; review privately, do not publish raw secret reports" >&2
    return 1
  fi
}
# Run all three gates, even if an earlier gate fails.
failed=0
scan secrets fs --scanners secret --skip-dirs /src/.git --skip-dirs /src/app/node_modules /src || failed=1
scan dependencies fs --scanners vuln --severity HIGH,CRITICAL --skip-dirs /src/.git /src/app || failed=1
scan infrastructure config --severity HIGH,CRITICAL /arm || failed=1
exit "$failed"
