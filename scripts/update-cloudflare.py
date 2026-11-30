import json
from urllib.request import urlopen
from ipaddress import IPv4Network, IPv6Network, ip_network


def check_ip(net: IPv4Network | IPv6Network, version: int):
    # Protection against 0.0.0.0 and ::1, along with mismatched IP versions
    return not (net.prefixlen == 0 or network.version != version)


res = []
with urlopen(
    "https://api.cloudflare.com/client/v4/ips", timeout=5
) as response:  # pyright: ignore[reportAny]
    res = json.load(response)["result"]  # pyright: ignore[reportAny]

ranges: list[IPv6Network | IPv4Network] = []
for version in (4, 6):
    lines = res[f"ipv{version}_cidrs"]  # pyright: ignore[reportAny]
    if not lines:
        raise ValueError(
            f"Cloudflare did not provide a valid responose for IPv{version}"
            f"Provided schema {list(res.keys())}"
        )
    for line in lines:  # pyright: ignore[reportAny]
        network = ip_network(line)  # pyright: ignore[reportAny]
        if not check_ip(network, version):
            raise ValueError(
                f"Invalid IPv{version} range ({network}) provided by Cloudflare"
            )
        ranges.append(network)

# Caddy format
print("trusted_proxies static", *ranges)
