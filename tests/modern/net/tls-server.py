# Minimal TLS HTTP server used by the modern/net HTTPS gate (python ssl).
# Prints the port it bound to on stdout, then serves GET <path> -> "tls-ok:<path>".
import http.server, ssl, sys, os

here = os.path.dirname(os.path.abspath(__file__))
port = int(sys.argv[1]) if len(sys.argv) > 1 else 0
# leaf2 has SAN DNS:localhost only (no IP SAN), so connecting via 127.0.0.1
# exercises the hostname-mismatch rejection path.
cert = os.path.join(here, "tls-leaf2.pem")
key = os.path.join(here, "tls-leaf2.key")
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(cert, key)

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = ("tls-ok:" + self.path).encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def log_message(self, *a):
        pass

srv = http.server.HTTPServer(("127.0.0.1", port), H)
srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
print(srv.server_address[1], flush=True)
srv.serve_forever()
