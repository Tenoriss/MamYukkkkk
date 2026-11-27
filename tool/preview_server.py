#!/usr/bin/env python3
"""Server preview build web Mamyukk.

Dipakai untuk pratinjau di browser (bukan bagian aplikasi).

Kenapa tidak `python3 -m http.server` biasa:
  * Semua respons diberi `Cache-Control: no-store` supaya pratinjau selalu
    menampilkan build terbaru.
  * `/flutter_service_worker.js` diganti dengan "kill switch" yang
    membatalkan registrasi service worker lama. Flutter web menyimpan build
    di cache service worker; tanpa ini, browser bisa terus menyajikan versi
    lama walaupun `build/web` sudah diperbarui.

Jalankan:
    python3 tool/preview_server.py 8000
"""

from __future__ import annotations

import functools
import http.server
import os
import socketserver
import sys

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "build", "web")

KILL_SWITCH = """// Service worker "kill switch" untuk pratinjau: membatalkan cache lama.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    try { await self.registration.unregister(); } catch (e) {}
    const clients = await self.clients.matchAll({ type: 'window' });
    for (const client of clients) {
      try { client.navigate(client.url); } catch (e) {}
    }
  })());
});
"""


class PreviewHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store, max-age=0")
        self.send_header("Pragma", "no-cache")
        self.send_header("Access-Control-Allow-Origin", "*")
        super().end_headers()

    def do_GET(self) -> None:  # noqa: N802 (nama method bawaan http.server)
        if self.path.split("?")[0].endswith("/flutter_service_worker.js"):
            body = KILL_SWITCH.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/javascript; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        super().do_GET()

    def log_message(self, fmt: str, *args) -> None:
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))


def main() -> None:
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8000
    if not os.path.isdir(ROOT):
        sys.exit(f"Folder build tidak ditemukan: {ROOT}\nJalankan flutter build web dulu.")
    handler = functools.partial(PreviewHandler, directory=ROOT)
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.ThreadingTCPServer(("0.0.0.0", port), handler) as httpd:
        print(f"Preview Mamyukk: http://localhost:{port}  (root: {ROOT})", flush=True)
        httpd.serve_forever()


if __name__ == "__main__":
    main()
