#!/usr/bin/env python3
"""Sirve la versión web en http://localhost:8060 (los navegadores no la abren como archivo)."""
import functools
import http.server
from pathlib import Path

PORT = 8060
web = Path(__file__).resolve().parent.parent / "build" / "web"
handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(web))
print(f"Jugá en http://localhost:{PORT}  (Ctrl+C para cortar)")
http.server.ThreadingHTTPServer(("127.0.0.1", PORT), handler).serve_forever()
