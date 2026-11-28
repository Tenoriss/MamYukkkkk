# Panduan Backend Mamyukk Core — XAMPP Lokal & Hosting Hokas

Folder `backend/` ini merupakan **Mamyukk Core Backend (PHP Native + MySQL 3-Kolom)** yang melayani:
1. **Public API** untuk aplikasi mobile **Flutter Guest-First** (tanpa perlu login user).
2. **Admin API** (terautentikasi Server-to-Server) untuk **Website Admin Console** di repository terpisah.

---

## 1. Kesesuaian dengan Ketentuan Projek Dosen & Mamyukk Core

| Ketentuan | Implementasi di Projek Ini |
| --- | --- |
| **Buat program database tampil data** | `backend/tampil_data.php` & `backend/api/warungs.php` |
| **1 Database** | `db_mamyukk_kuliner` (unik untuk kelompok Mamyukk) |
| **1 Table = 3 Kolom (Wajib)** | Tabel `tabel_kuliner_mamyukk` dengan tepat **3 kolom**: `id_warung`, `nama_warung`, `detail_kuliner` |
| **Database di XAMPP / Hokas** | File `backend/database_3_kolom.sql` (dan alias `backend/database.sql`) siap di-import ke phpMyAdmin |
| **Judul di tampilan disesuaikan dg judul database** | Judul halaman & metadata API otomatis membaca `$JUDUL_DATABASE` (`db_mamyukk_kuliner`) |
| **Keamanan Admin API** | `backend/auth_admin.php` memproteksi `backend/api/admin/warungs.php` dengan token Server-to-Server (`X-Admin-Api-Key` / `Authorization: Bearer` + opsional HMAC-SHA256) |

---

## 2. Struktur Folder `backend/`

```text
backend/
├── .env.example.php           # Contoh konfigurasi DB & kunci Server-to-Server Admin API
├── .htaccess                  # Proteksi file sensitif + Clean URL routing Apache
├── config.php                 # Koneksi PDO MySQL (EMULATE_PREPARES=false) + CORS subdomain
├── helpers.php                # Helper response JSON, validasi, & parser/serializer 3 kolom
├── auth_admin.php             # Middleware autentikasi Server-to-Server Admin API
├── database.sql               # Skema SQL 1 Database, 1 Tabel = 3 Kolom
├── database_3_kolom.sql       # Skema SQL 1 Database, 1 Tabel = 3 Kolom (identik)
├── tampil_data.php            # Tampilan Mobile Claymorphism + Output JSON
├── tambah_data.php            # Endpoint tambah warung (terproteksi Admin Auth)
├── places_proxy.php           # Proxy rekomendasi tempat makan buka dari Google Maps API
└── api/
    ├── warungs.php            # Public API: GET daftar & pencarian warung
    ├── warung_detail.php      # Public API: GET detail 1 warung
    └── admin/
        └── warungs.php        # Admin CRUD API: GET list, GET detail, POST, PUT, PATCH, DELETE
```

---

## 3. Cara Menjalankan di XAMPP Lokal

1. Nyalakan **Apache** dan **MySQL** di XAMPP Control Panel.
2. Buka `http://localhost/phpmyadmin` → klik tab **Import** → pilih file `backend/database_3_kolom.sql` → klik **Import / Go**.
3. Salin isi folder `backend/` ke `C:\xampp\htdocs\mamyukk_api\`.
4. (Opsional) Salin `.env.example.php` menjadi `.env.php` dan sesuaikan `MAMYUKK_ADMIN_API_KEY`.
5. Cek di browser:
   - Public API (JSON): `http://localhost/mamyukk_api/api/warungs.php`
   - Tampilan Mobile HTML: `http://localhost/mamyukk_api/tampil_data.php`

---

## 4. Dokumentasi Lengkap untuk Integrasi Admin Console (Agent 2)

- Spesifikasi Endpoint, Request/Response, & Validasi: [`docs/ADMIN_API_DOCUMENTATION.md`](../docs/ADMIN_API_DOCUMENTATION.md)
- Panduan Integrasi Server-to-Server untuk Website Admin Console: [`docs/API_INTEGRATION_GUIDE.md`](../docs/API_INTEGRATION_GUIDE.md)
