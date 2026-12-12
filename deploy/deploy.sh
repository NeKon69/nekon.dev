#!/usr/bin/bash
# shellcheck disable=SC2016
set -euo pipefail

VPS='opencode@5.175.138.183'

# --- logging ---------------------------------------------------------------
# log LEVEL MESSAGE...
#   info, progress  green step message
#   ok, success     green ✔ success message
#   warn, warning   yellow ⚠ message on stderr
#   error           red ✖ message on stderr
#   debug           gray message, only printed when VERBOSE is set
# Colors are disabled automatically when stdout is not a terminal.
if [[ -t 1 ]]; then
    RED=$'\033[0;31m'
    GREEN=$'\033[0;32m'
    YELLOW=$'\033[0;33m'
    GRAY=$'\033[0;90m'
    NC=$'\033[0m' # No Color
else
    RED=''
    GREEN=''
    YELLOW=''
    GRAY=''
    NC=''
fi

log() {
    local level="$1"
    shift
    local color=""
    local prefix=""
    local to_stderr=0

    case "$level" in
    info | progress)
        color="$GREEN"
        ;;
    ok | success)
        color="$GREEN"
        prefix="✔ "
        ;;
    warn | warning)
        color="$YELLOW"
        prefix="⚠ "
        to_stderr=1
        ;;
    error)
        color="$RED"
        prefix="✖ "
        to_stderr=1
        ;;
    debug)
        [[ -n "${VERBOSE:-}" ]] || return 0
        color="$GRAY"
        prefix="· "
        ;;
    esac

    if ((to_stderr)); then
        echo -e "${color}${prefix}$*${NC}" >&2
    else
        echo -e "${color}${prefix}$*${NC}"
    fi
}

# --- transfer ---------------------------------------------------------------
# transfer [rsync-flags] SOURCE... DEST
# A DEST without ":" lives on $VPS; "user@host:path" is used as-is.
transfer() {
    # The last argument
    local dest="${!#}"
    # If the last argument is not a remote path, prefix it with $VPS
    [[ "$dest" == *:* ]] || dest="${VPS}:${dest}"
    # Recursively copy files to $dest using all the flags (without the last arg) passed to rsync.
    rsync -rt "${@:1:$#-1}" "$dest"
}

remote() {
    # shellcheck disable=SC2087
    ssh "$VPS" 'bash -es' <<REMOTE
$1
REMOTE
}

prepare() {
    log progress "Installing prerequisites..."
    remote '
sudo apt-get -y install python3 caddy git python3.12-venv
'
}

restart_caddy() {
    log progress "Sending scripts..."
    transfer ./scripts ./deploy/Caddyfile ./

    log progress "Installing scripts..."
    remote '
sudo -n install -o root -g root -m 0644 ./scripts/update-cloudflare.py /usr/local/bin/update-cloudflare.py
sudo -n install -o root -g root -m 0755 ./scripts/*.sh /usr/local/bin/
rm -rf ./scripts
'

    log progress "Updating Caddyfile..."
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
    log progress "Syncing robots.txt..."
    transfer ./public/robots.txt ./robots.txt

    log progress "Installing robots.txt..."
    remote '
    sudo -n install -o caddy -g caddy -m 0644 ./robots.txt /var/www/nekon.dev/robots.txt
    rm -f ./robots.txt
    '
}

restart_uvicorn() {
    remote 'sudo -n install -d -o root -g root -m 0755 /opt/nekon_api/'
    log progress "Syncing api..."
    transfer --rsync-path="sudo rsync" --exclude='__pycache__' ./api/ /opt/nekon_api/
    transfer --rsync-path="sudo rsync" deploy/nekon.dev-uvicorn.service /etc/systemd/system/
    log progress "Restarting uvicorn..."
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
sync_robots
restart_caddy
restart_uvicorn
log ok "Done!"
