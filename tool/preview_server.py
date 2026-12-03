#!/usr/bin/env python3
"""Local preview server for build/web with SPA fallback.

Usage:
  python3 tool/preview_server.py --port 8080
"""
import argparse
import os
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

DEFAULT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "build", "web"))
ROOT = DEFAULT_ROOT


class SpaHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT, **kwargs)

    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_GET(self):
        path = self.translate_path(self.path)
        if not os.path.exists(path) and "." not in os.path.basename(self.path):
            self.path = "/index.html"
        return super().do_GET()

    def log_message(self, fmt, *args):
        # Keep local preview output quiet.
        pass


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8080)
    parser.add_argument("--root", default=DEFAULT_ROOT)
    args = parser.parse_args()
    global ROOT
    ROOT = os.path.abspath(args.root)
    if not os.path.isdir(ROOT):
        raise SystemExit(f"Missing web build at {ROOT}. Run flutter build web first.")
    server = ThreadingHTTPServer(("0.0.0.0", args.port), SpaHandler)
    print(f"Serving {ROOT} on http://localhost:{args.port}")
    server.serve_forever()


if __name__ == "__main__":
    main()
