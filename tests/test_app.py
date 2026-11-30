import json
import threading
import unittest
import urllib.request

from app.server import make_server, health_payload, readiness_payload


class ServerCase(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.srv = make_server(port=0)  # ephemeral port
        cls.port = cls.srv.server_address[1]
        cls.thread = threading.Thread(target=cls.srv.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.srv.shutdown()
        cls.srv.server_close()

    def _get(self, path):
        with urllib.request.urlopen(
                "http://127.0.0.1:%d%s" % (self.port, path), timeout=5) as resp:
            return resp.status, json.loads(resp.read())

    def test_health_200(self):
        status, body = self._get("/health")
        self.assertEqual(status, 200)
        self.assertEqual(body["status"], "ok")

    def test_ready_200(self):
        status, body = self._get("/ready")
        self.assertEqual(status, 200)
        self.assertTrue(body["ready"])

    def test_db_status_reports_config(self):
        status, body = self._get("/db-status")
        self.assertEqual(status, 200)
        self.assertIn("dsn_configured", body)

    def test_unknown_path_404(self):
        try:
            self._get("/nope")
            self.fail("expected 404")
        except urllib.error.HTTPError as exc:
            self.assertEqual(exc.code, 404)

    def test_health_uptime_monotonic(self):
        first = health_payload()["uptime_seconds"]
        second = health_payload()["uptime_seconds"]
        self.assertLessEqual(first, second)

    def test_readiness_never_gates_on_db(self):
        # the LB health path must stay green even without database config
        self.assertTrue(readiness_payload()["ready"])


if __name__ == "__main__":
    unittest.main()
