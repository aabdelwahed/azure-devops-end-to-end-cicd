#!/usr/bin/env bash
set -euo pipefail
[[ $EUID == 0 && ${1:-} == --fresh-lab ]] || { echo 'Run as root on a disposable Rocky Linux target: --fresh-lab'; exit 1; }
[[ ! -e /opt/ado-lab && ! -e /etc/nginx/conf.d/ado-lab.conf ]] || { echo 'Existing deployment found; stopping'; exit 1; }
[[ -x /usr/local/bin/node ]] && /usr/local/bin/node -e 'if(process.versions.node.split(".")[0]!=="24")process.exit(1)' || { echo 'Install verified Node.js 24 at /usr/local/bin/node first'; exit 1; }
root=$(cd "$(dirname "$0")/.." && pwd)
dnf install -y nginx python3 curl unzip util-linux policycoreutils
if id ado-deploy >/dev/null 2>&1; then echo "Existing ado-deploy account; use a fresh VM" >&2; exit 1; fi
useradd -m -s /bin/bash ado-deploy
install -d -m 0755 -o ado-deploy -g ado-deploy /opt/ado-lab /opt/ado-lab/releases
install -m 0644 "$root/deploy/ado-lab.service" /etc/systemd/user/ado-lab.service
install -m 0644 "$root/deploy/nginx.conf" /etc/nginx/conf.d/ado-lab.conf
# SELinux remains enforcing. This permits Nginx to connect to the local API.
if command -v selinuxenabled >/dev/null && selinuxenabled; then setsebool -P httpd_can_network_connect on; fi
nginx -t
systemctl enable --now nginx
systemctl reload nginx
loginctl enable-linger ado-deploy
uid=$(id -u ado-deploy)
systemctl start "user@$uid.service"
runuser -u ado-deploy -- env XDG_RUNTIME_DIR="/run/user/$uid" systemctl --user daemon-reload
echo 'Prepared target. Register the environment agent as ado-deploy; do not grant sudo.'
