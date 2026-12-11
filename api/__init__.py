"""nekon.dev IP-geolocation API package.

Layout:
    main.py      composition root — owns the DB lifecycle, wires routers together
    config.py    static paths/constants (no I/O)
    deps.py      Depends() providers that hand out startup-owned resources
    routers/     one module per endpoint domain (thin handlers only)
    services/    pure business logic (no FastAPI, no file paths, no globals)
"""