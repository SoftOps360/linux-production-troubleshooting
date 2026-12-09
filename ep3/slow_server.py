#!/usr/bin/env python3
"""A deliberately slow HTTP server: every response takes 2 s. LAB USE ONLY.   python3 slow_server.py [port]"""
import sys, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

class H(BaseHTTPRequestHandler):
    def do_GET(self):
        time.sleep(2)                                   # the 'application' is slow, the network is fine
        self.send_response(200); self.end_headers(); self.wfile.write(b"slow but alive\n")
    def log_message(self, *a): pass

ThreadingHTTPServer(("0.0.0.0", int(sys.argv[1]) if len(sys.argv) > 1 else 8083), H).serve_forever()
