"""API routers.

One module per endpoint domain; each exposes a `router` (an APIRouter). main.py
includes them with app.include_router(...). Handlers here stay thin: pull inputs
off the request, delegate to services/, return the result.
"""