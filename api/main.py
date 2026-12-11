from contextlib import asynccontextmanager

import maxminddb
from fastapi import FastAPI

from . import config
from .routers import ip


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup: open each database once and stash the handle on app.state.
    app.state.geo_db = maxminddb.open_database(config.CITY_DB_PATH)
    app.state.asn_db = maxminddb.open_database(config.ASN_DB_PATH)
    try:
        yield
    finally:
        # Shutdown: release the handles we opened.
        app.state.geo_db.close()
        app.state.asn_db.close()


def create_app() -> FastAPI:
    """Build and wire the app. A factory so tests can make a fresh instance."""
    app = FastAPI(lifespan=lifespan)
    app.include_router(ip.router)
    return app


app = create_app()


if __name__ == "__main__":
    import uvicorn

    # For development convenience only
    uvicorn.run("api.main:app", host="127.0.0.1", port=8000, reload=True)
