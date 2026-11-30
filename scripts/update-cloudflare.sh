#!/usr/bin/bash

set -euo pipefail

cd /etc/caddy
proxies=cloudflare-proxies.caddy
tmp=$(mktemp -d .cloudflare-update.XXXXXX)
new=${tmp}/new.txt
old=${tmp}/old.txt

cleanup() {
    rm -rf -- "$tmp"
}

restore() {
    if [ -f "${old}" ]; then
        mv -- "${old}" "${proxies}"
    fi
    echo "Something went wrong in $1" >&2
}
# On script exit, call the cleanup fucnction
trap cleanup EXIT

python3 /usr/local/bin/update-cloudflare.py > "$new"

if cmp -s -- "${new}" "${proxies}"; then
     exit 0
fi

if [-f "${proxies}" ] then; 
    cp -p -- "${proxies}" "${old}"
fi
chmod 0644 -- "${new}"
mv -- "${new}" "${proxies}"

caddy_output=$(caddy validate --config /etc/caddy/Caddyfile 2>&1) || {
    status=$?
    printf '%s\n' "$caddy_output" >&2
    restore "Caddy validation"
    exit "$status"
}

reload_output=$(systemctl reload caddy 2>&1) || {
    status=$?
    printf '%s\n' "$reload_output" >&2
    restore "Caddy reload"
    exit "$status"
}
