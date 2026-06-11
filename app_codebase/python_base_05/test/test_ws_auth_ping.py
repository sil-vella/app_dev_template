"""WebSocket integration: auth handshake + ping on Flask."""

from __future__ import annotations

import json
import os
import subprocess
import sys
import time
import unittest

from websocket import create_connection


class WsFlaskIntegrationTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.env = {
            **os.environ,
            "WF_TEMPLATE_ENV": "local",
            "JWT_SECRET": "dev-local-jwt-secret-change-me",
            "JWT_REFRESH_SECRET": "dev-local-jwt-refresh-secret-change-me",
            "SERVICE_KEY": "dev-local-service-key-change-me",
            "WF_TEMPLATE_ALLOW_DEV_LOGIN": "true",
            "PORT": "5199",
        }
        cls.base = "http://127.0.0.1:5199"
        cls.ws_base = "ws://127.0.0.1:5199/ws/authuser"
        bin_dir = os.path.join(
            os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
            "bin",
        )
        cls.proc = subprocess.Popen(
            [sys.executable, "app.py"],
            cwd=bin_dir,
            env=cls.env,
        )
        for _ in range(30):
            try:
                import urllib.request

                urllib.request.urlopen(f"{cls.base}/health", timeout=1)
                break
            except OSError:
                time.sleep(0.2)
        else:
            cls.proc.kill()
            raise RuntimeError("Flask server did not start")

    @classmethod
    def tearDownClass(cls) -> None:
        cls.proc.terminate()
        cls.proc.wait(timeout=5)

    def _dev_login_token(self) -> str:
        import urllib.request

        req = urllib.request.Request(
            f"{self.base}/public/auth/dev-login",
            data=json.dumps({"user_id": "ws-test-user"}).encode(),
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        with urllib.request.urlopen(req, timeout=3) as resp:
            body = json.loads(resp.read().decode())
        return body["data"]["access_token"]

    def test_authuser_ping_pong(self) -> None:
        token = self._dev_login_token()
        ws = create_connection(self.ws_base)
        try:
            ws.send(
                json.dumps(
                    {
                        "type": "auth",
                        "channel": "system",
                        "payload": {"access_token": token},
                    }
                )
            )
            connected = json.loads(ws.recv())
            self.assertTrue(connected["ok"])
            self.assertEqual(connected["data"]["type"], "connected")

            ws.send(json.dumps({"type": "ping", "channel": "system"}))
            pong = json.loads(ws.recv())
            self.assertTrue(pong["ok"])
            self.assertEqual(pong["data"]["type"], "pong")
        finally:
            ws.close()


if __name__ == "__main__":
    unittest.main()
