import json
from urllib.request import urlopen
from ipaddress import IPv4Network, IPv6Network, ip_network


def check_ip(net: IPv4Network | IPv6Network, version: int):
    # Protection against 0.0.0.0 and ::1, along with mismatched IP versions
    return not (net.prefixlen == 0 or network.version != version)


# This code is called from a bash script that later replaces Caddyfile Cloudflare IPs so we don't end up up with a stale list
res = []
with urlopen("https://api.cloudflare.com/client/v4/ips", timeout=5) as response:
    res = json.load(response)["result"]

ranges: list[IPv6Network | IPv4Network] = []
for version in (4, 6):
    lines = res[f"ipv{version}_cidrs"]
    if not lines:
        raise ValueError(
            f"Cloudflare did not provide a valid responose for IPv{version}"
            f"Provided schema {list(res.keys())}"
        )
    for line in lines:
        network = ip_network(line)
        if not check_ip(network, version):
            raise ValueError(
                f"Invalid IPv{version} range ({network}) provided by Cloudflare"
            )
        ranges.append(network)

# Caddy format
print("trusted_proxies static", *ranges)
