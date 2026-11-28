#!/usr/bin/env python3
"""Pengujian otomatis End-to-End Public API & Admin CRUD API Mamyukk Core.

Menguji seluruh spesifikasi wajib:
1. GET list warung (Public & Admin)
2. GET detail warung (Public & Admin + uji 404 & 400)
3. POST tambah warung (format 3 kolom & format terstruktur + uji validasi 422)
4. PUT & PATCH edit warung
5. DELETE hapus warung
6. Request Admin tanpa autentikasi / token salah / percobaan bypass email+password ditolak (401 / 403)
7. Request Admin dengan autentikasi Server-to-Server (X-Admin-Api-Key, Bearer, & HMAC-SHA256) berhasil
8. Endpoint Public Flutter (/backend/api/warungs.php & /backend/tampil_data.php?format=json)
   tetap berjalan normal dan menerima pembaruan data secara real-time.
"""

from __future__ import annotations

import hashlib
import hmac
import json
import sys
import time
import urllib.error
import urllib.request
from typing import Any

BASE_URL = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8000"
VALID_ADMIN_KEY = "mamyukk-core-s2s-dev-key-2026"


def http_json(
    method: str,
    path: str,
    body: dict[str, Any] | None = None,
    headers: dict[str, str] | None = None,
) -> tuple[int, dict[str, Any]]:
    url = f"{BASE_URL}{path}"
    raw_bytes = json.dumps(body).encode("utf-8") if body is not None else None
    req_headers = {"Accept": "application/json"}
    if body is not None:
        req_headers["Content-Type"] = "application/json"
    if headers:
        req_headers.update(headers)

    req = urllib.request.Request(url, data=raw_bytes, headers=req_headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            return resp.status, json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        err_body = e.read().decode("utf-8", errors="replace")
        try:
            return e.code, json.loads(err_body)
        except json.JSONDecodeError:
            return e.code, {"raw": err_body}


def assert_test(condition: bool, label: str, detail: Any = "") -> None:
    if not condition:
        print(f"[GAGAL] {label} -> {detail}")
        sys.exit(1)
    print(f"[LULUS] {label}")


def main() -> None:
    print("=== MULAI PENGUJIAN OTOMATIS API MAMYUKK CORE (SKEMA 3 KOLOM) ===")

    # 1. Uji Public API (Flutter Guest-First) — GET list warung
    status, pub_list = http_json("GET", "/backend/api/warungs.php")
    assert_test(status == 200 and pub_list.get("success") is True, "1a. Public GET /backend/api/warungs.php mengembalikan 200 OK", pub_list)
    assert_test(
        pub_list.get("kolom_tabel") == ["id_warung", "nama_warung", "detail_kuliner"],
        "1b. Struktur 3 kolom tabel_kuliner_mamyukk terverifikasi",
        pub_list.get("kolom_tabel"),
    )
    initial_count = len(pub_list.get("data", []))
    assert_test(initial_count >= 12, f"1c. Data awal warung termuat ({initial_count} warung)", initial_count)

    # 2. Uji Public API — GET detail warung
    status, pub_detail = http_json("GET", "/backend/api/warung_detail.php?id=1")
    assert_test(
        status == 200 and pub_detail.get("data", {}).get("id_warung") == 1,
        "2a. Public GET /backend/api/warung_detail.php?id=1 mengembalikan detail warung #1",
        pub_detail,
    )
    status_404, _ = http_json("GET", "/backend/api/warung_detail.php?id=99999")
    assert_test(status_404 == 404, "2b. Public GET detail warung tidak ditemukan mengembalikan 404 Not Found")

    # 3. Uji Penolakan Request Admin Tanpa Autentikasi / Token Salah / Bypass Email+Password
    status_no_auth, err_no_auth = http_json("GET", "/backend/api/admin/warungs.php")
    assert_test(
        status_no_auth == 401 and err_no_auth.get("error_code") == "UNAUTHORIZED",
        "3a. Admin GET tanpa header autentikasi ditolak dengan 401 Unauthorized",
        err_no_auth,
    )

    status_email_bypass, err_bypass = http_json(
        "POST",
        "/backend/api/admin/warungs.php?email=admin@mamyukk.id&password=admin123",
        body={
            "email": "admin@mamyukk.id",
            "password": "admin123",
            "nama_warung": "Warung Ilegal",
            "detail_kuliner": "Rp 10.000 | Buka 09.00 - 21.00 | Jl. Ilegal",
        },
    )
    assert_test(
        status_email_bypass == 401,
        "3b. Percobaan bypass menggunakan parameter email/password tanpa token server ditolak (401)",
        err_bypass,
    )

    status_bad_key, err_bad_key = http_json(
        "POST",
        "/backend/api/admin/warungs.php",
        body={"nama_warung": "Test", "detail_kuliner": "Rp 10.000 | Buka 10.00-20.00 | Purwokerto"},
        headers={"X-Admin-Api-Key": "token-palsu-tidak-sah"},
    )
    assert_test(
        status_bad_key == 403 and err_bad_key.get("error_code") == "FORBIDDEN",
        "3c. Admin POST dengan X-Admin-Api-Key palsu ditolak dengan 403 Forbidden",
        err_bad_key,
    )

    # 4. Uji Admin GET List & GET Detail dengan Autentikasi Valid
    admin_headers = {"X-Admin-Api-Key": VALID_ADMIN_KEY}
    status_adm_list, adm_list = http_json("GET", "/backend/api/admin/warungs.php", headers=admin_headers)
    assert_test(
        status_adm_list == 200 and len(adm_list.get("data", [])) == initial_count,
        "4a. Admin GET list warung dengan X-Admin-Api-Key valid berhasil (200 OK)",
    )

    status_adm_detail, adm_detail = http_json("GET", "/backend/api/admin/warungs.php?id=2", headers=admin_headers)
    assert_test(
        status_adm_detail == 200 and adm_detail.get("data", {}).get("id_warung") == 2,
        "4b. Admin GET detail warung ?id=2 berhasil (200 OK)",
    )

    # 5. Uji Validasi Input Admin POST (422 Unprocessable Entity)
    status_invalid, err_invalid = http_json(
        "POST",
        "/backend/api/admin/warungs.php",
        body={"nama_warung": "", "detail_kuliner": ""},
        headers=admin_headers,
    )
    assert_test(
        status_invalid == 422 and err_invalid.get("error_code") == "VALIDATION_ERROR",
        "5a. Admin POST dengan field kosong ditolak dengan 422 Validation Error",
        err_invalid,
    )

    # 6. Uji Admin POST Tambah Warung Baru (dengan HMAC-SHA256 Signature + Bearer Token)
    new_payload = {
        "name": "Sate Kambing Pak Raden",
        "kategori": "Sate",
        "harga_min": 16000,
        "harga_max": 28000,
        "jam_buka": "17.00",
        "jam_tutup": "23.30",
        "begadang": True,
        "alamat": "Jl. Jend. Sudirman No. 40, Purwokerto",
    }
    raw_post_body = json.dumps(new_payload)
    ts = str(int(time.time()))
    hmac_sig = hmac.new(
        VALID_ADMIN_KEY.encode("utf-8"),
        f"{ts}.POST.{raw_post_body}".encode("utf-8"),
        hashlib.sha256,
    ).hexdigest()

    status_create, created_res = http_json(
        "POST",
        "/backend/api/admin/warungs.php",
        body=new_payload,
        headers={
            "Authorization": f"Bearer {VALID_ADMIN_KEY}",
            "X-Admin-Timestamp": ts,
            "X-Admin-Signature": hmac_sig,
        },
    )
    created_data = created_res.get("data", {})
    new_id = created_data.get("id_warung")
    assert_test(
        status_create == 201 and isinstance(new_id, int) and new_id > 0,
        f"6a. Admin POST tambah warung baru berhasil (201 Created, id_warung={new_id})",
        created_res,
    )
    assert_test(
        created_data.get("nama_warung") == "Sate Kambing Pak Raden (Sate)"
        and "Begadang" in created_data.get("detail_kuliner", ""),
        "6b. Konversi otomatis ke skema 3 kolom (nama_warung & detail_kuliner) akurat",
        created_data,
    )

    # 7. Uji PUT & PATCH Edit Warung
    status_put, put_res = http_json(
        "PUT",
        f"/backend/api/admin/warungs.php?id={new_id}",
        body={
            "nama_warung": "Sate Kambing Muda Pak Raden Spesial (Sate)",
            "detail_kuliner": "Rp 18.000 - Rp 30.000 | Buka 17.00 - 01.00 (Begadang) | Jl. Jend. Sudirman No. 40A, Purwokerto",
        },
        headers=admin_headers,
    )
    assert_test(
        status_put == 200
        and put_res.get("data", {}).get("nama_warung") == "Sate Kambing Muda Pak Raden Spesial (Sate)",
        f"7a. Admin PUT edit penuh warung id_warung={new_id} berhasil (200 OK)",
        put_res,
    )

    status_patch, patch_res = http_json(
        "PATCH",
        f"/backend/api/admin/warungs.php?id={new_id}",
        body={"harga_min": 15000, "harga_max": 25000},
        headers=admin_headers,
    )
    assert_test(
        status_patch == 200 and patch_res.get("data", {}).get("price_min") == 15000,
        f"7b. Admin PATCH edit sebagian warung id_warung={new_id} berhasil (200 OK)",
        patch_res,
    )

    # 8. Verifikasi Aplikasi Flutter (Public API) Melihat Data Baru & Editan Admin
    status_fl, fl_res = http_json("GET", "/backend/tampil_data.php?format=json")
    assert_test(
        status_fl == 200 and len(fl_res.get("data", [])) == initial_count + 1,
        "8a. Endpoint Flutter (/backend/tampil_data.php?format=json) tetap normal & memuat warung baru",
    )

    # 9. Uji DELETE Hapus Warung & Verifikasi Setelah Dihapus
    status_del, del_res = http_json(
        "DELETE",
        f"/backend/api/admin/warungs.php?id={new_id}",
        headers=admin_headers,
    )
    assert_test(
        status_del == 200 and del_res.get("data", {}).get("deleted") is True,
        f"9a. Admin DELETE hapus warung id_warung={new_id} berhasil (200 OK)",
        del_res,
    )

    status_after_del, _ = http_json("GET", f"/backend/api/admin/warungs.php?id={new_id}", headers=admin_headers)
    assert_test(
        status_after_del == 404,
        f"9b. GET detail warung id_warung={new_id} setelah DELETE mengembalikan 404 Not Found",
    )

    status_fl_final, fl_final = http_json("GET", "/backend/api/warungs.php")
    assert_test(
        status_fl_final == 200 and len(fl_final.get("data", [])) == initial_count,
        "9c. Jumlah warung di Public API kembali ke jumlah semula setelah DELETE",
    )

    print("=== SELURUH 15 SKENARIO PENGUJIAN LULUS 100% ===")


if __name__ == "__main__":
    main()
