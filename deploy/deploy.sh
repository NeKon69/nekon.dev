#!/usr/bin/bash
set -euo pipefail

remote() {
    ssh opencode@5.175.138.183 'bash -es' <<REMOTE
$1
REMOTE
}

chmod +x ./scripts/*.sh

scp -rp ./scripts/ ./deploy/Caddyfile opencode@5.175.138.183:./


remote '
sudo -n install -o root -g root -m 0644 ./scripts/update-cloudflare.py /usr/local/bin/update-cloudflare.py
sudo -n install -o root -g root -m 0755 ./scripts/update-cloudflare.sh /usr/local/bin/update-cloudflare.sh
rm -rf ./scripts
'

remote '
active=/etc/caddy/Caddyfile
new=$active.new
back=$active.back

sudo -n install -o root -g root -m 0644 ./Caddyfile "$new"
sudo -n caddy validate --adapter caddyfile --config "$new"
sudo -n cp -p -- "$active" "$back"
sudo -n mv -- "$new" "$active"

if ! sudo -n systemctl reload caddy; then
    sudo -n mv -- "$back" "$active"
    exit 1
fi

rm -f ./Caddyfile
'
