"""The /api/ip endpoint.

Thin handler: it pulls the client IP (X-Client-IP, injected by Caddy) and the
Accept-Language preference off the request, delegates to the pure services, and
merges the two result dicts. All business logic lives in api/services/.
"""

from fastapi import APIRouter, Depends, Request

from .. import deps
from ..services import geo, languages

router = APIRouter(prefix="/api")


@router.get("/ip")
def api_ip(
    request: Request,
    geo_db=Depends(deps.get_geo_db),
    asn_db=Depends(deps.get_asn_db),
):
    addr = request.headers.get("X-Client-IP")
    langs = languages.parse_accept_languages(request.headers.get("Accept-Language"))
    return geo.lookup_location(geo_db, addr, langs) | geo.lookup_asn(asn_db, addr)