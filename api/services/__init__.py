"""Pure business logic.

No FastAPI imports, no file paths, no module globals. Every function takes the
data it needs (including already-open database handles) as arguments, so the
whole layer is unit-testable without real .mmdb files or an HTTP server.
"""