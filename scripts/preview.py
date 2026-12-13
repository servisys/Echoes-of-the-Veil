"""Serve only the exported Web game through a private Cloud HTTP preview."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit
import gzip
import signal
import mimetypes

root = Path(__file__).resolve().parents[1] / "build"
def bundle():
    assets = {}
    for path in root.glob("index.*"):
        if path.suffix not in {".js", ".html", ".png", ".wasm", ".pck"}:
            continue
        raw = path.read_bytes()
        if path.name == "index.html":
            raw = raw.replace(b'lang="en"', b'lang="it"').replace(b'</head>', b"""
    <style>
    @media (orientation:portrait) {
     body::after {content:"Ruota il telefono per giocare in orizzontale";
     position:fixed;inset:0;display:grid;place-items:center;padding:12%;
     background:#101522;color:#ffdfaa;font:22px/1.5 Georgia,serif;text-align:center;z-index:5}
    }
    </style></head>""")
        assets["/"+path.name] = (mimetypes.guess_type(path.name)[0] or "application/octet-stream",
                                 raw, gzip.compress(raw, 5) if path.suffix != ".png" else None)
    assert all("/index."+suffix in assets for suffix in ("html","wasm","pck","js"))

    return assets

def reload_build(*_):
    global assets
    assets = bundle()

reload_build()
signal.signal(signal.SIGHUP, reload_build)

class Preview(BaseHTTPRequestHandler):
    def do_HEAD(self):
        self.respond(False)

    def do_GET(self):
        self.respond(True)

    def respond(self, send):
        path = urlsplit(self.path).path
        item = assets.get("/index.html" if path == "/" else path)
        if not item:
            self.send_error(404)
            return
        mime, data, compressed = item
        self.send_response(200)
        if compressed and "gzip" in self.headers.get("Accept-Encoding", ""):
            data = compressed
            self.send_header("Content-Encoding","gzip")
        self.send_header("Content-Type",mime)
        self.send_header("Content-Length",str(len(data)))
        self.send_header("Cache-Control","private, no-cache")
        self.send_header("Vary","Accept-Encoding")
        self.end_headers()
        if send:
            self.wfile.write(data)

ThreadingHTTPServer(("0.0.0.0",3000),Preview).serve_forever()
