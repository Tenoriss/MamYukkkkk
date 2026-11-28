#!/usr/bin/env python3
"""Server preview build web Mamyukk & Simulasi REST API Mamyukk Core (3 Kolom).

Menyajikan:
  1. Pratinjau interaktif aplikasi Mamyukk Guest-First (3D Claymorphism + Mode Begadang)
     dari `build/web`.
  2. Endpoint Public API & Admin CRUD API yang 100% identik dengan spesifikasi
     PHP Native di `backend/` menggunakan tabel SQL 3 kolom `tabel_kuliner_mamyukk`
     (`id_warung`, `nama_warung`, `detail_kuliner`) yang di-seed langsung dari
     `backend/database_3_kolom.sql`.

Jalankan:
    python3 tool/preview_server.py 8000
"""

from __future__ import annotations

import datetime
import functools
import hashlib
import hmac
import http.server
import json
import os
import re
import socketserver
import sqlite3
import sys
import threading
import time
import urllib.parse
from typing import Any

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.join(REPO_ROOT, "build", "web")
SQL_SEED_PATH = os.path.join(REPO_ROOT, "backend", "database_3_kolom.sql")

JUDUL_DATABASE = os.environ.get("MAMYUKK_DB_NAME", "db_mamyukk_kuliner")
NAMA_TABEL = "tabel_kuliner_mamyukk"
KOLOM_TABEL = ["id_warung", "nama_warung", "detail_kuliner"]

ADMIN_API_KEY = os.environ.get("MAMYUKK_ADMIN_API_KEY", "mamyukk-core-s2s-dev-key-2026")
ADMIN_HMAC_SECRET = os.environ.get("MAMYUKK_ADMIN_HMAC_SECRET", "")

DB_LOCK = threading.Lock()
DB_CONN: sqlite3.Connection | None = None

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


def init_three_column_database() -> sqlite3.Connection:
    """Inisialisasi tabel 3 kolom `tabel_kuliner_mamyukk` dari `backend/database_3_kolom.sql`."""
    conn = sqlite3.connect(":memory:", check_same_thread=False)
    conn.row_factory = sqlite3.Row
    cur = conn.cursor()
    cur.execute(
        f"""
        CREATE TABLE {NAMA_TABEL} (
            id_warung INTEGER PRIMARY KEY AUTOINCREMENT,
            nama_warung VARCHAR(120) NOT NULL,
            detail_kuliner VARCHAR(255) NOT NULL
        )
        """
    )

    if os.path.isfile(SQL_SEED_PATH):
        with open(SQL_SEED_PATH, "r", encoding="utf-8") as f:
            sql_text = f.read()
        pattern = re.compile(r"\(\s*(\d+)\s*,\s*'([^']*)'\s*,\s*'([^']*)'\s*\)")
        for match in pattern.finditer(sql_text):
            cur.execute(
                f"INSERT INTO {NAMA_TABEL} (id_warung, nama_warung, detail_kuliner) VALUES (?, ?, ?)",
                (int(match.group(1)), match.group(2), match.group(3)),
            )
    conn.commit()
    return conn


def is_jam_begadang() -> bool:
    hour = datetime.datetime.now().hour
    return hour >= 21 or hour < 4


def infer_category_info(nama_raw: str, kategori_explicit: str = "") -> dict[str, str]:
    source = (kategori_explicit or nama_raw).lower()
    if "mie" in source:
        return {"slug": "mie_ayam", "label": "Mie Ayam", "image": "assets/images/food_mie_ayam.jpg"}
    if "nasi goreng" in source or "nasgor" in source:
        return {"slug": "nasi_goreng", "label": "Nasi Goreng", "image": "assets/images/food_nasi_goreng.jpg"}
    if "geprek" in source or ("ayam" in source and "soto" not in source and "sate" not in source and "mie" not in source):
        return {"slug": "ayam_geprek", "label": "Ayam Geprek", "image": "assets/images/food_ayam_geprek.jpg"}
    if "sate" in source or "taichan" in source:
        return {"slug": "sate", "label": "Sate", "image": "assets/images/food_sate.jpg"}
    if "soto" in source:
        return {"slug": "soto", "label": "Soto", "image": "assets/images/food_soto.jpg"}
    if "minum" in source or "kopi" in source or "es " in source:
        return {"slug": "minuman", "label": "Minuman", "image": "assets/images/food_soto.jpg"}
    if "jajan" in source or "mendoan" in source:
        return {"slug": "jajanan", "label": "Jajanan", "image": "assets/images/food_sate.jpg"}
    if "rumah" in source or "warteg" in source:
        return {"slug": "rumahan", "label": "Rumahan", "image": "assets/images/food_nasi_goreng.jpg"}
    return {"slug": "bakso", "label": "Bakso", "image": "assets/images/food_bakso.jpg"}


def format_rupiah_label(amount: int) -> str:
    formatted = f"{max(0, amount):,}".replace(",", ".")
    return f"Rp {formatted}"


def map_row_to_warung(row: sqlite3.Row | dict[str, Any]) -> dict[str, Any]:
    wid = int(row["id_warung"])
    nama_raw = str(row["nama_warung"]).strip()
    detail_raw = str(row["detail_kuliner"]).strip()

    display_name = nama_raw
    kategori_in_name = ""
    m = re.match(r"^(.*?)\s*\(([^()]+)\)\s*$", nama_raw)
    if m:
        display_name = m.group(1).strip()
        kategori_in_name = m.group(2).strip()

    parts = [p.strip() for p in detail_raw.split("|")]
    harga_label = parts[0] if len(parts) >= 1 and parts[0] else "Rp 10.000 - Rp 18.000"
    jam_label = parts[1] if len(parts) >= 2 and parts[1] else "Buka 09.00 - 21.00"
    alamat_label = parts[2] if len(parts) >= 3 and parts[2] else (parts[0] if len(parts) == 1 and parts[0] else "Purwokerto")

    price_matches = re.findall(r"\d+(?:\.\d{3})*", harga_label)
    if price_matches:
        nums = [int(val.replace(".", "")) for val in price_matches]
        price_min = nums[0]
        price_max = nums[1] if len(nums) > 1 else price_min
        if price_max < price_min:
            price_max = price_min
    else:
        price_min, price_max = 10000, 18000

    open_time = "09:00"
    close_time = "21:00"
    tm = re.search(r"(\d{1,2})[.:](\d{2})\s*-\s*(\d{1,2})[.:](\d{2})", jam_label)
    if tm:
        open_time = f"{int(tm.group(1)):02d}:{int(tm.group(2)):02d}"
        close_time = f"{int(tm.group(3)):02d}:{int(tm.group(4)):02d}"

    is_begadang = "begadang" in detail_raw.lower()
    cat_info = infer_category_info(nama_raw, kategori_in_name)

    lat_offset = ((wid % 7) - 3) * 0.0021
    lng_offset = ((wid % 5) - 2) * 0.0024

    return {
        "id_warung": wid,
        "nama_warung": nama_raw,
        "detail_kuliner": detail_raw,
        "id": f"db-{wid}",
        "name": display_name or nama_raw,
        "category": cat_info["slug"],
        "category_label": kategori_in_name or cat_info["label"],
        "price_min": price_min,
        "price_max": price_max,
        "price_label": harga_label,
        "open_time": open_time,
        "close_time": close_time,
        "hours_label": jam_label,
        "is_begadang": is_begadang,
        "is_open": True,
        "address": alamat_label,
        "latitude": round(-7.4195 + lat_offset, 5),
        "longitude": round(109.2512 + lng_offset, 5),
        "description": f"{harga_label} · {jam_label} · {alamat_label}",
        "image_url": cat_info["image"],
        "rating": 4.7,
        "review_count": 95 + ((wid * 17) % 140),
        "student_friendly": price_min <= 15000,
    }


def validate_and_pack_warung_payload(
    payload: dict[str, Any],
    existing_row: dict[str, Any] | None = None,
    is_partial: bool = False,
) -> dict[str, Any]:
    errors: dict[str, str] = {}
    existing_parsed = map_row_to_warung(existing_row) if existing_row else None

    raw_nama_warung = str(payload["nama_warung"]).strip() if "nama_warung" in payload and payload["nama_warung"] is not None else None
    raw_name = str(payload["name"]).strip() if "name" in payload and payload["name"] is not None else None
    raw_kategori = None
    for k in ("kategori", "category_label", "category"):
        if k in payload and payload[k] is not None:
            raw_kategori = str(payload[k]).strip()
            break

    if raw_nama_warung:
        if raw_kategori and "(" not in raw_nama_warung:
            nama_warung = f"{raw_nama_warung} ({raw_kategori})"
        else:
            nama_warung = raw_nama_warung
    elif raw_name:
        kat = raw_kategori or (existing_parsed["category_label"] if existing_parsed else "")
        nama_warung = f"{raw_name} ({kat})" if (kat and "(" not in raw_name) else raw_name
    elif is_partial and existing_row is not None:
        nama_warung = str(existing_row["nama_warung"])
        if raw_kategori:
            base_name = existing_parsed["name"] if existing_parsed else nama_warung
            nama_warung = f"{base_name} ({raw_kategori})"
    else:
        nama_warung = ""

    if not nama_warung:
        errors["nama_warung"] = "Field nama_warung (atau name) wajib diisi dan tidak boleh kosong."
    elif len(nama_warung) < 3:
        errors["nama_warung"] = "Field nama_warung minimal harus terdiri dari 3 karakter."
    elif len(nama_warung) > 120:
        errors["nama_warung"] = "Field nama_warung maksimal 120 karakter sesuai batas kolom VARCHAR(120)."

    raw_detail = str(payload["detail_kuliner"]).strip() if "detail_kuliner" in payload and payload["detail_kuliner"] is not None else None
    structured_keys = {
        "harga_min", "harga_max", "price_min", "price_max", "harga_label", "price_label",
        "jam_buka", "jam_tutup", "open_time", "close_time", "begadang", "is_begadang",
        "alamat", "address",
    }
    has_structured = bool(structured_keys.intersection(payload.keys()))

    if raw_detail:
        detail_kuliner = raw_detail
    elif has_structured:
        harga_label = str(payload.get("harga_label") or payload.get("price_label") or "").strip()
        if not harga_label:
            try:
                min_val = int(
                    payload["harga_min"]
                    if "harga_min" in payload
                    else (payload["price_min"] if "price_min" in payload else (existing_parsed["price_min"] if existing_parsed else 10000))
                )
                max_val = int(
                    payload["harga_max"]
                    if "harga_max" in payload
                    else (payload["price_max"] if "price_max" in payload else (existing_parsed["price_max"] if existing_parsed else min_val))
                )
            except (ValueError, TypeError):
                min_val, max_val = -1, -1
            if min_val < 0 or max_val < 0:
                errors["harga"] = "Harga harus berupa angka positif."
            elif max_val < min_val:
                errors["harga"] = "harga_max tidak boleh lebih kecil dari harga_min."
            harga_label = f"{format_rupiah_label(max(0, min_val))} - {format_rupiah_label(max(0, max_val))}"

        open_str = str(payload.get("jam_buka") or payload.get("open_time") or (existing_parsed["open_time"] if existing_parsed else "09.00")).strip()
        close_str = str(payload.get("jam_tutup") or payload.get("close_time") or (existing_parsed["close_time"] if existing_parsed else "21.00")).strip()
        open_dot = open_str.replace(":", ".")
        close_dot = close_str.replace(":", ".")

        if "begadang" in payload:
            is_beg = str(payload["begadang"]).lower() in ("1", "true", "yes")
        elif "is_begadang" in payload:
            is_beg = str(payload["is_begadang"]).lower() in ("1", "true", "yes")
        else:
            is_beg = bool(existing_parsed["is_begadang"]) if existing_parsed else False

        jam_segment = f"Buka {open_dot} - {close_dot}" + (" (Begadang)" if is_beg else "")
        alamat_str = str(payload.get("alamat") or payload.get("address") or (existing_parsed["address"] if existing_parsed else "")).strip()
        if not alamat_str:
            errors["alamat"] = "Field alamat (atau detail_kuliner) wajib diisi."

        detail_kuliner = f"{harga_label} | {jam_segment} | {alamat_str}"
    elif is_partial and existing_row is not None:
        detail_kuliner = str(existing_row["detail_kuliner"])
    else:
        detail_kuliner = ""

    if not detail_kuliner:
        errors["detail_kuliner"] = "Field detail_kuliner (atau kombinasi harga, jam buka, dan alamat) wajib diisi."
    elif len(detail_kuliner) < 5:
        errors["detail_kuliner"] = "Field detail_kuliner minimal harus terdiri dari 5 karakter."
    elif len(detail_kuliner) > 255:
        errors["detail_kuliner"] = "Field detail_kuliner maksimal 255 karakter sesuai batas kolom VARCHAR(255)."

    if errors:
        return {"ok": False, "errors": errors}
    return {"ok": True, "nama_warung": nama_warung, "detail_kuliner": detail_kuliner}


class PreviewHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store, max-age=0")
        self.send_header("Pragma", "no-cache")
        self.send_header("Access-Control-Allow-Origin", self.headers.get("Origin") or "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS")
        self.send_header(
            "Access-Control-Allow-Headers",
            "Content-Type, Accept, Authorization, X-Admin-Api-Key, X-Admin-Timestamp, X-Admin-Signature, X-HTTP-Method-Override",
        )
        super().end_headers()

    def send_json(self, payload: dict[str, Any], status_code: int = 200) -> None:
        raw = json.dumps(payload, ensure_ascii=False, indent=2).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def send_api_success(self, data: Any, message: str = "Berhasil memuat data.", status_code: int = 200) -> None:
        now = datetime.datetime.now()
        begadang = is_jam_begadang()
        meta: dict[str, Any] = {
            "judul_database": JUDUL_DATABASE,
            "nama_tabel": NAMA_TABEL,
            "kolom_tabel": KOLOM_TABEL,
            "mode_begadang_aktif": begadang,
            "waktu_server": now.strftime("%Y-%m-%d %H:%M:%S"),
        }
        res: dict[str, Any] = {
            "success": True,
            "status": "ok",
            "code": status_code,
            "message": message,
            "judul_database": JUDUL_DATABASE,
            "nama_tabel": NAMA_TABEL,
            "kolom_tabel": KOLOM_TABEL,
            "mode_begadang_aktif": begadang,
            "waktu_server": now.strftime("%H:%M"),
            "meta": meta,
            "data": data,
        }
        if isinstance(data, list):
            res["total_data"] = len(data)
            res["meta"]["total"] = len(data)
        self.send_json(res, status_code)

    def send_api_error(
        self,
        message: str,
        status_code: int = 400,
        error_code: str = "BAD_REQUEST",
        errors: dict[str, str] | None = None,
    ) -> None:
        res: dict[str, Any] = {
            "success": False,
            "status": "error",
            "code": status_code,
            "error_code": error_code,
            "message": message,
            "judul_database": JUDUL_DATABASE,
            "nama_tabel": NAMA_TABEL,
            "kolom_tabel": KOLOM_TABEL,
        }
        if errors:
            res["errors"] = errors
        self.send_json(res, status_code)

    def read_raw_body(self) -> str:
        length = int(self.headers.get("Content-Length") or 0)
        if length <= 0:
            return ""
        return self.rfile.read(length).decode("utf-8", errors="replace")

    def parse_json_payload(self, raw_body: str) -> dict[str, Any]:
        if not raw_body.strip():
            return {}
        try:
            parsed = json.loads(raw_body)
            return parsed if isinstance(parsed, dict) else {}
        except json.JSONDecodeError:
            qs = urllib.parse.parse_qs(raw_body)
            return {k: v[0] for k, v in qs.items() if v}

    def verify_admin_auth(self, method: str, raw_body: str) -> bool:
        api_key_header = (self.headers.get("X-Admin-Api-Key") or "").strip()
        auth_header = (self.headers.get("Authorization") or "").strip()
        bearer = ""
        if auth_header.lower().startswith("bearer "):
            bearer = auth_header[7:].strip()

        provided_key = api_key_header or bearer
        if not provided_key:
            self.send_api_error(
                "Akses ditolak: Endpoint Admin wajib menyertakan autentikasi server-to-server (header X-Admin-Api-Key atau Authorization: Bearer). Parameter email/password langsung tidak diizinkan.",
                401,
                "UNAUTHORIZED",
            )
            return False

        if not hmac.compare_digest(ADMIN_API_KEY, provided_key):
            self.send_api_error(
                "Akses ditolak: Kunci Admin API (Server-to-Server Token) tidak valid.",
                403,
                "FORBIDDEN",
            )
            return False

        sig_header = (self.headers.get("X-Admin-Signature") or "").strip()
        ts_header = (self.headers.get("X-Admin-Timestamp") or "").strip()
        if ADMIN_HMAC_SECRET or sig_header:
            secret = ADMIN_HMAC_SECRET or ADMIN_API_KEY
            if not ts_header or not ts_header.isdigit():
                self.send_api_error(
                    "Akses ditolak: Header X-Admin-Timestamp (Unix epoch detik) wajib disertakan untuk verifikasi signature HMAC.",
                    401,
                    "MISSING_TIMESTAMP",
                )
                return False
            ts = int(ts_header)
            if abs(int(time.time()) - ts) > 300:
                self.send_api_error(
                    "Akses ditolak: X-Admin-Timestamp kedaluwarsa (toleransi maksimal ±300 detik).",
                    403,
                    "EXPIRED_TIMESTAMP",
                )
                return False
            signing_payload = f"{ts}.{method.upper()}.{raw_body}".encode("utf-8")
            expected_sig = hmac.new(secret.encode("utf-8"), signing_payload, hashlib.sha256).hexdigest()
            if not sig_header or not hmac.compare_digest(expected_sig, sig_header.lower()):
                self.send_api_error(
                    "Akses ditolak: Tanda tangan HMAC-SHA256 (X-Admin-Signature) tidak cocok.",
                    403,
                    "INVALID_SIGNATURE",
                )
                return False

        return True

    def resolve_id(self, path_only: str, query_params: dict[str, list[str]], body: dict[str, Any] | None = None) -> int | None:
        raw_id = None
        if "id" in query_params and query_params["id"]:
            raw_id = query_params["id"][0]
        elif "id_warung" in query_params and query_params["id_warung"]:
            raw_id = query_params["id_warung"][0]
        else:
            m = re.search(r"/warungs(?:\.php)?/([^/]+)$", path_only)
            if m:
                raw_id = m.group(1)
        if raw_id is None and body:
            raw_id = body.get("id_warung") or body.get("id")
        if raw_id is None or str(raw_id).strip() == "":
            return None
        s = str(raw_id).strip()
        if s.lower().startswith("db-"):
            s = s[3:]
        if not s.isdigit():
            return -1
        val = int(s)
        return val if val > 0 else -1

    def handle_api_request(self, method: str) -> bool:
        parsed_url = urllib.parse.urlparse(self.path)
        path_only = parsed_url.path.rstrip("/") or "/"
        query_params = urllib.parse.parse_qs(parsed_url.query)

        is_admin_route = bool(
            re.match(r"^/(?:backend/)?api/admin/warungs(?:\.php)?(?:/[^/]+)?$", path_only)
            or path_only in ("/backend/tambah_data.php", "/tambah_data.php")
        )
        is_public_list_route = bool(
            re.match(r"^/(?:backend/)?api/warungs(?:\.php)?(?:/[^/]+)?$", path_only)
            or path_only in ("/backend/tampil_data.php", "/tampil_data.php")
        )
        is_public_detail_route = path_only in (
            "/backend/api/warung_detail.php",
            "/api/warung_detail.php",
            "/backend/api/warung_detail",
            "/api/warung_detail",
        )

        if not (is_admin_route or is_public_list_route or is_public_detail_route):
            return False

        raw_body = self.read_raw_body() if method in ("POST", "PUT", "PATCH", "DELETE") else ""
        payload = self.parse_json_payload(raw_body)

        override = (self.headers.get("X-HTTP-Method-Override") or "").strip().upper()
        if method == "POST" and override:
            effective_method = override
        elif method == "POST" and isinstance(payload.get("_method"), str):
            effective_method = payload["_method"].strip().upper()
        else:
            effective_method = method

        # ====================================================================
        # PUBLIC ROUTES (GET ONLY)
        # ====================================================================
        if is_public_list_route or is_public_detail_route:
            if effective_method != "GET":
                self.send_api_error(
                    "Endpoint publik ini hanya menerima metode GET. Untuk tambah/edit/hapus warung, gunakan Admin API.",
                    405,
                    "METHOD_NOT_ALLOWED",
                )
                return True

            warung_id = self.resolve_id(path_only, query_params)
            if is_public_detail_route and (warung_id is None or warung_id <= 0):
                self.send_api_error(
                    "Parameter id (atau id_warung) wajib diisi dengan angka bulat positif.",
                    400,
                    "INVALID_ID",
                )
                return True

            with DB_LOCK:
                assert DB_CONN is not None
                cur = DB_CONN.cursor()
                if warung_id is not None:
                    if warung_id <= 0:
                        self.send_api_error("Parameter id_warung harus berupa angka bulat positif.", 400, "INVALID_ID")
                        return True
                    cur.execute(
                        f"SELECT id_warung, nama_warung, detail_kuliner FROM {NAMA_TABEL} WHERE id_warung = ? LIMIT 1",
                        (warung_id,),
                    )
                    row = cur.fetchone()
                    if not row:
                        self.send_api_error(f"Data warung dengan id_warung={warung_id} tidak ditemukan.", 404, "NOT_FOUND")
                        return True
                    self.send_api_success(map_row_to_warung(dict(row)), "Berhasil memuat detail warung.", 200)
                    return True

                search = (query_params.get("q", query_params.get("search", [""]))[0]).strip()
                category = (query_params.get("category", query_params.get("kategori", [""]))[0]).strip()
                begadang_only = query_params.get("begadang", ["0"])[0] in ("1", "true")

                conds = []
                params: list[Any] = []
                if search:
                    conds.append("(nama_warung LIKE ? OR detail_kuliner LIKE ?)")
                    params.extend([f"%{search}%", f"%{search}%"])
                if begadang_only:
                    conds.append("detail_kuliner LIKE ?")
                    params.append("%Begadang%")

                where_sql = f"WHERE {' AND '.join(conds)}" if conds else ""
                cur.execute(
                    f"SELECT id_warung, nama_warung, detail_kuliner FROM {NAMA_TABEL} {where_sql} ORDER BY id_warung ASC",
                    tuple(params),
                )
                rows = [map_row_to_warung(dict(r)) for r in cur.fetchall()]

            if category and category.lower() != "all":
                c_low = category.lower()
                rows = [
                    r for r in rows
                    if r["category"].lower() == c_low or c_low in r["category_label"].lower()
                ]

            self.send_api_success(rows, "Berhasil memuat daftar warung Mamyukk.", 200)
            return True

        # ====================================================================
        # ADMIN ROUTES (WAJIB SERVER-TO-SERVER AUTH)
        # ====================================================================
        if not self.verify_admin_auth(method, raw_body):
            return True

        with DB_LOCK:
            assert DB_CONN is not None
            cur = DB_CONN.cursor()

            if effective_method == "GET":
                warung_id = self.resolve_id(path_only, query_params)
                if warung_id is not None:
                    if warung_id <= 0:
                        self.send_api_error("Parameter id_warung tidak valid. Gunakan angka bulat positif.", 400, "INVALID_ID")
                        return True
                    cur.execute(
                        f"SELECT id_warung, nama_warung, detail_kuliner FROM {NAMA_TABEL} WHERE id_warung = ? LIMIT 1",
                        (warung_id,),
                    )
                    row = cur.fetchone()
                    if not row:
                        self.send_api_error(f"Warung dengan id_warung={warung_id} tidak ditemukan.", 404, "NOT_FOUND")
                        return True
                    self.send_api_success(map_row_to_warung(dict(row)), "Detail warung berhasil dimuat.", 200)
                    return True

                search = (query_params.get("q", query_params.get("search", [""]))[0]).strip()
                begadang_only = query_params.get("begadang", ["0"])[0] in ("1", "true")
                conds = []
                params = []
                if search:
                    conds.append("(nama_warung LIKE ? OR detail_kuliner LIKE ?)")
                    params.extend([f"%{search}%", f"%{search}%"])
                if begadang_only:
                    conds.append("detail_kuliner LIKE ?")
                    params.append("%Begadang%")
                where_sql = f"WHERE {' AND '.join(conds)}" if conds else ""
                cur.execute(
                    f"SELECT id_warung, nama_warung, detail_kuliner FROM {NAMA_TABEL} {where_sql} ORDER BY id_warung ASC",
                    tuple(params),
                )
                rows = [map_row_to_warung(dict(r)) for r in cur.fetchall()]
                self.send_api_success(rows, "Daftar warung (Admin) berhasil dimuat.", 200)
                return True

            if effective_method == "POST":
                validation = validate_and_pack_warung_payload(payload, None, False)
                if not validation["ok"]:
                    self.send_api_error(
                        "Validasi data warung gagal. Periksa kembali field yang dikirim.",
                        422,
                        "VALIDATION_ERROR",
                        validation["errors"],
                    )
                    return True
                cur.execute(
                    f"INSERT INTO {NAMA_TABEL} (nama_warung, detail_kuliner) VALUES (?, ?)",
                    (validation["nama_warung"], validation["detail_kuliner"]),
                )
                DB_CONN.commit()
                new_id = int(cur.lastrowid)
                created = {
                    "id_warung": new_id,
                    "nama_warung": validation["nama_warung"],
                    "detail_kuliner": validation["detail_kuliner"],
                }
                self.send_api_success(map_row_to_warung(created), "Data warung baru berhasil ditambahkan.", 201)
                return True

            if effective_method in ("PUT", "PATCH"):
                warung_id = self.resolve_id(path_only, query_params, payload)
                if warung_id is None or warung_id <= 0:
                    self.send_api_error(
                        "Parameter id_warung wajib disertakan (melalui query ?id= atau body JSON) dengan angka bulat positif.",
                        400,
                        "INVALID_ID",
                    )
                    return True
                cur.execute(
                    f"SELECT id_warung, nama_warung, detail_kuliner FROM {NAMA_TABEL} WHERE id_warung = ? LIMIT 1",
                    (warung_id,),
                )
                existing = cur.fetchone()
                if not existing:
                    self.send_api_error(f"Warung dengan id_warung={warung_id} tidak ditemukan.", 404, "NOT_FOUND")
                    return True
                existing_dict = dict(existing)
                validation = validate_and_pack_warung_payload(payload, existing_dict, effective_method == "PATCH")
                if not validation["ok"]:
                    self.send_api_error(
                        "Validasi pembaruan data warung gagal.",
                        422,
                        "VALIDATION_ERROR",
                        validation["errors"],
                    )
                    return True
                cur.execute(
                    f"UPDATE {NAMA_TABEL} SET nama_warung = ?, detail_kuliner = ? WHERE id_warung = ?",
                    (validation["nama_warung"], validation["detail_kuliner"], warung_id),
                )
                DB_CONN.commit()
                updated = {
                    "id_warung": warung_id,
                    "nama_warung": validation["nama_warung"],
                    "detail_kuliner": validation["detail_kuliner"],
                }
                self.send_api_success(map_row_to_warung(updated), "Data warung berhasil diperbarui.", 200)
                return True

            if effective_method == "DELETE":
                warung_id = self.resolve_id(path_only, query_params, payload)
                if warung_id is None or warung_id <= 0:
                    self.send_api_error(
                        "Parameter id_warung wajib disertakan untuk menghapus data warung.",
                        400,
                        "INVALID_ID",
                    )
                    return True
                cur.execute(
                    f"SELECT id_warung, nama_warung, detail_kuliner FROM {NAMA_TABEL} WHERE id_warung = ? LIMIT 1",
                    (warung_id,),
                )
                existing = cur.fetchone()
                if not existing:
                    self.send_api_error(f"Warung dengan id_warung={warung_id} tidak ditemukan.", 404, "NOT_FOUND")
                    return True
                existing_dict = dict(existing)
                cur.execute(f"DELETE FROM {NAMA_TABEL} WHERE id_warung = ?", (warung_id,))
                DB_CONN.commit()
                self.send_api_success(
                    {
                        "deleted": True,
                        "id_warung": warung_id,
                        "deleted_record": map_row_to_warung(existing_dict),
                    },
                    f"Data warung dengan id_warung={warung_id} berhasil dihapus.",
                    200,
                )
                return True

        self.send_api_error(f"Metode HTTP {effective_method} tidak didukung pada endpoint ini.", 405, "METHOD_NOT_ALLOWED")
        return True

    def do_OPTIONS(self) -> None:  # noqa: N802
        self.send_response(204)
        self.end_headers()

    def do_GET(self) -> None:  # noqa: N802
        if self.path.split("?")[0].endswith("/flutter_service_worker.js"):
            body = KILL_SWITCH.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/javascript; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        if self.handle_api_request("GET"):
            return
        super().do_GET()

    def do_POST(self) -> None:  # noqa: N802
        if not self.handle_api_request("POST"):
            self.send_api_error("Endpoint tidak ditemukan.", 404, "NOT_FOUND")

    def do_PUT(self) -> None:  # noqa: N802
        if not self.handle_api_request("PUT"):
            self.send_api_error("Endpoint tidak ditemukan.", 404, "NOT_FOUND")

    def do_PATCH(self) -> None:  # noqa: N802
        if not self.handle_api_request("PATCH"):
            self.send_api_error("Endpoint tidak ditemukan.", 404, "NOT_FOUND")

    def do_DELETE(self) -> None:  # noqa: N802
        if not self.handle_api_request("DELETE"):
            self.send_api_error("Endpoint tidak ditemukan.", 404, "NOT_FOUND")

    def log_message(self, fmt: str, *args) -> None:
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))


def main() -> None:
    global DB_CONN
    DB_CONN = init_three_column_database()
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8000
    if not os.path.isdir(ROOT):
        sys.exit(f"Folder build tidak ditemukan: {ROOT}\nJalankan flutter build web dulu.")
    handler = functools.partial(PreviewHandler, directory=ROOT)
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.ThreadingTCPServer(("0.0.0.0", port), handler) as httpd:
        print(f"Preview & Core API Mamyukk: http://0.0.0.0:{port}  (root: {ROOT})", flush=True)
        httpd.serve_forever()


if __name__ == "__main__":
    main()
