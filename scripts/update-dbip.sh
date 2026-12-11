#!/usr/bin/bash
set -euo pipefail

MONTH=$(date +%Y-%m)
echo "Downloading DB-IP for $MONTH"
cd /tmp
curl -fl "https://download.db-ip.com/free/dbip-city-lite-${MONTH}.mmdb.gz" -o city.mmdb.gz
curl -fl "https://download.db-ip.com/free/dbip-asn-lite-${MONTH}.mmdb.gz"  -o asn.mmdb.gz

gunzip -f city.mmdb.gz asn.mmdb.gz
sudo -n cp city.mmdb asn.mmdb /var/lib/
