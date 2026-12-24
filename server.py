import http.server, os, time, urllib.parse
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        if u.path == "/m":
            with open("/tmp/photos/measures.txt", "a") as f: f.write(f"{time.time():.1f} {urllib.parse.unquote(u.query)}\n")
            self.send_response(204); self.end_headers(); return
        if u.path == "/want":
            t = open("/tmp/photos/want.txt", "rb").read() if os.path.exists("/tmp/photos/want.txt") else b""
            self.send_response(200); self.send_header("cache-control", "no-store"); self.send_header("content-length", str(len(t))); self.end_headers(); self.wfile.write(t); return
        b = open("page.html", "rb").read()
        self.send_response(200); self.send_header("content-type", "text/html; charset=utf-8"); self.send_header("content-length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(("0.0.0.0", 8000), H).serve_forever()
