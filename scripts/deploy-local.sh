#!/usr/bin/env bash
set -euo pipefail
[[ $(id -un) == ado-deploy ]] || { echo 'Run as ado-deploy' >&2; exit 1; }
artifact=$(realpath "${1:?Artifact directory required}")
base=/opt/ado-lab
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
(cd "$artifact" && sha256sum -c SHA256SUMS)
commit=$(cat "$artifact/COMMIT")
[[ $commit =~ ^[a-f0-9]{40}$ ]] || exit 1
exec 9>"$base/deploy.lock"; flock -n 9
old=$(readlink "$base/current" || true)
release=$(mktemp -d "$base/releases/$commit.XXXXXX")
python3 - "$artifact/app.zip" "$release" <<'PYZIP'
import sys,zipfile,pathlib,stat
with zipfile.ZipFile(sys.argv[1]) as z:
    for i in z.infolist():
        p=pathlib.PurePosixPath(i.filename)
        if p.is_absolute() or '..' in p.parts or stat.S_ISLNK(i.external_attr>>16):
            raise ValueError('Unsafe archive member')
    z.extractall(sys.argv[2])
PYZIP
switch() { ln -s "$1" "$base/.current.$$"; mv -Tf "$base/.current.$$" "$base/current"; }
switch "$release"
if systemctl --user daemon-reload && systemctl --user restart ado-lab.service && bash "$artifact/smoke.sh" http://127.0.0.1:8080 "$commit"; then
  systemctl --user enable ado-lab.service
  echo 'Deployment passed'; exit 0
fi
echo 'Deployment failed; restoring previous release' >&2
if [[ -n $old ]]; then
  switch "$old"; systemctl --user restart ado-lab.service
  previous=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["commit"])' "$base/current/release.json")
  bash "$artifact/smoke.sh" http://127.0.0.1:8080 "$previous" || echo 'Rollback health check failed' >&2
else
  systemctl --user stop ado-lab.service || true
  rm -f "$base/current"
fi
exit 1
