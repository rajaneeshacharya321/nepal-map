"""Nepal Map local server.

Serves the app and keeps your saves and colours in a folder OUTSIDE the app,
so replacing or updating the app folder never deletes them:

  Windows : %APPDATA%\\NepalMap
  Mac     : ~/Library/Application Support/NepalMap
  Linux   : ~/.local/share/NepalMap

Run:  python server.py [port]
"""
import json
import os
import re
import sys
import tempfile
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

APP_DIR = os.path.dirname(os.path.abspath(__file__))
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8017
MAX_BYTES = 50 * 1024 * 1024
NAME_RE = re.compile(r"^[a-z0-9_-]{1,40}$")


def data_dir():
    override = os.environ.get("NEPALMAP_DATA")
    if override:
        base = override
    elif sys.platform.startswith("win"):
        base = os.path.join(os.environ.get("APPDATA") or os.path.expanduser("~"), "NepalMap")
    elif sys.platform == "darwin":
        base = os.path.join(os.path.expanduser("~"), "Library", "Application Support", "NepalMap")
    else:
        base = os.path.join(os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share"), "NepalMap")
    os.makedirs(base, exist_ok=True)
    return base


DATA_DIR = data_dir()


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=APP_DIR, **kwargs)

    def log_message(self, fmt, *args):
        pass

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    # ---- helpers -------------------------------------------------------
    def _origin_ok(self):
        origin = self.headers.get("Origin")
        if not origin:
            return True
        return origin in ("http://localhost:%d" % PORT, "http://127.0.0.1:%d" % PORT)

    def _reply(self, code, body=b"", ctype="application/json"):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def _store_path(self):
        if self.path.split("?")[0] == "/api/ping":
            return "ping"
        m = re.match(r"^/api/store/([^/?]+)$", self.path.split("?")[0])
        if m and NAME_RE.match(m.group(1)):
            return os.path.join(DATA_DIR, m.group(1) + ".json")
        return None

    # ---- verbs ---------------------------------------------------------
    def do_GET(self):
        if self.path.startswith("/api/"):
            target = self._store_path()
            if target == "ping":
                return self._reply(200, json.dumps({"ok": True, "dir": DATA_DIR}).encode())
            if not target or not self._origin_ok():
                return self._reply(404, b"{}")
            if not os.path.isfile(target):
                return self._reply(404, b"{}")
            with open(target, "rb") as f:
                return self._reply(200, f.read())
        return super().do_GET()

    def _write(self):
        target = self._store_path()
        if not target or target == "ping" or not self._origin_ok():
            return self._reply(403, b"{}")
        try:
            length = int(self.headers.get("Content-Length") or 0)
        except ValueError:
            length = 0
        if length <= 0 or length > MAX_BYTES:
            return self._reply(413, b"{}")
        body = self.rfile.read(length)
        try:
            json.loads(body.decode("utf-8"))
        except Exception:
            return self._reply(400, b"{}")
        tmp = None
        try:
            os.makedirs(DATA_DIR, exist_ok=True)
            fd, tmp = tempfile.mkstemp(dir=DATA_DIR, suffix=".tmp")
            with os.fdopen(fd, "wb") as f:
                f.write(body)
            # keep one previous copy as a safety net
            if os.path.isfile(target):
                try:
                    os.replace(target, target[:-5] + ".bak.json")
                except OSError:
                    pass
            os.replace(tmp, target)
        except OSError:
            try:
                if tmp:
                    os.remove(tmp)
            except OSError:
                pass
            return self._reply(500, b"{}")
        return self._reply(200, b'{"ok":true}')

    do_PUT = _write
    do_POST = _write  # sendBeacon uses POST


if __name__ == "__main__":
    ThreadingHTTPServer.allow_reuse_address = True
    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    print("Nepal Map running at http://localhost:%d/index.html" % PORT)
    print("Your saves are stored in: " + DATA_DIR)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
