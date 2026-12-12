#!/usr/bin/bash
# shellcheck disable=SC2016
set -euo pipefail

remote() {
    # shellcheck disable=SC2087
    ssh opencode@5.175.138.183 'bash -es' <<REMOTE
$1
REMOTE
}

prepare() {
remote '
sudo apt-get -y install python3 caddy git python3.12-venv
'
}

restart_caddy() {
scp -rp ./scripts/ ./deploy/Caddyfile opencode@5.175.138.183:./

remote '
sudo -n install -o root -g root -m 0644 ./scripts/update-cloudflare.py /usr/local/bin/update-cloudflare.py
sudo -n install -o root -g root -m 0755 ./scripts/*.sh /usr/local/bin/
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
}

sync_robots() {
    scp -p ./public/robots.txt opencode@5.175.138.183:./robots.txt

    remote '
    sudo -n install -o caddy -g caddy -m 0644 ./robots.txt /var/www/nekon.dev/robots.txt
    rm -f ./robots.txt
    '
}

restart_uvicorn() {
remote 'sudo -n install -d -o root -g root -m 0755 /opt/nekon_api/'
rsync -r --rsync-path="sudo rsync" --exclude='__pycache__' ./api/ opencode@5.175.138.183:/opt/nekon_api/
rsync --rsync-path="sudo rsync" deploy/nekon.dev-uvicorn.service opencode@5.175.138.183:/etc/systemd/system/
remote '
sudo -n systemctl daemon-reload
cd /opt/nekon_api
sudo -n python3 -m venv .venv
sudo -n .venv/bin/pip install -r requirements.txt
sudo -n systemctl restart nekon.dev-uvicorn.service
'
}

chmod +x ./scripts/*.sh

prepare
restart_caddy
sync_robots
restart_uvicorn
