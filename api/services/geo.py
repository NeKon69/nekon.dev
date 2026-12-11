def lookup_location(geo_db, addr, langs):
    """Return continent/country/city/lat/long for `addr`.

    Names are chosen by trying each language in `langs` in order and keeping
    the first one that resolves. Falls back to {"ip": addr} when there's no
    match for the address.
    """
    lookup_res = geo_db.get(addr) if addr else None
    if not lookup_res:
        return {"ip": addr}

    continent = None
    country = None
    city = None

    def names_for(key):
        # `lang` is the loop variable below; this closure reads it per-iteration.
        return ((lookup_res.get(key) or {}).get("names") or {}).get(lang)

    for lang in langs:
        continent = continent or names_for("continent")
        country = country or names_for("country")
        city = city or names_for("city")

    location = lookup_res.get("location") or {}

    return {
        "ip": addr,
        "continent": continent,
        "country": country,
        "city": city,
        "latitude": location.get("latitude"),
        "longitude": location.get("longitude"),
    }


def lookup_asn(asn_db, addr):
    """Return {"asn", "org"} for `addr`, or {} when there's no match."""
    lookup_res = asn_db.get(addr) if addr else None
    if not lookup_res:
        return {}
    return {
        "asn": lookup_res.get("autonomous_system_number"),
        "org": lookup_res.get("autonomous_system_organization"),
    }
