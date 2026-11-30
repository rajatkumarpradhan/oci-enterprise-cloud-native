"""Enterprise demo app: stdlib-only HTTP service with health/readiness
endpoints and a database-status endpoint.

The database endpoint reports the driver/config state WITHOUT connecting
unless explicitly asked: the service never dials the Autonomous Database on
startup, so a sick database never blocks the load-balancer health check.
"""
import json
import os
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

START_TIME = time.time()
APP_PORT = int(os.environ.get("APP_PORT", "8080"))
DB_DSN = os.environ.get("ATP_DSN", "")  # e.g. dbname_tp in the wallet tnsnames


def health_payload():
    return {"status": "ok", "uptime_seconds": int(time.time() - START_TIME)}


def readiness_payload():
    # Ready when the process can serve; database state is reported, not gated.
    return {
        "ready": True,
        "db_dsn_configured": bool(DB_DSN),
    }


def db_status_payload():
    """Report database connectivity configuration. A real deployment sets
    ATP_DSN and mounts the wallet; this process never embeds credentials."""
    return {
        "dsn_configured": bool(DB_DSN),
        "driver": "python-oracledb (thin, mTLS wallet)",
        "note": "connection is established lazily per request in a live deployment",
    }


ROUTES = {
    "/health": health_payload,
    "/ready": readiness_payload,
    "/db-status": db_status_payload,
}


class Handler(BaseHTTPRequestHandler):
    server_version = "EntApp/1.0"

    def do_GET(self):
        payload_fn = ROUTES.get(self.path.split("?")[0])
        if payload_fn is None:
            self._respond(404, {"error": "not found", "path": self.path})
            return
        self._respond(200, payload_fn())

    def _respond(self, code, obj):
        body = json.dumps(obj, sort_keys=True).encode() + b"\n"
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        pass  # structured logging ships via the OCI Logging agent in a live deployment


def make_server(port=APP_PORT):
    return ThreadingHTTPServer(("0.0.0.0", port), Handler)


if __name__ == "__main__":
    srv = make_server()
    print("entapp listening on :%d" % APP_PORT)
    srv.serve_forever()
