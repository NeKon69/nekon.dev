from fastapi import Request


def get_geo_db(request: Request):
    """The open city.mmdb Reader (owned by main.py's lifespan)."""
    return request.app.state.geo_db


def get_asn_db(request: Request):
    """The open asn.mmdb Reader (owned by main.py's lifespan)."""
    return request.app.state.asn_db
