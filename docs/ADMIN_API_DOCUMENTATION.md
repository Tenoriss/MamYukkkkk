# Dokumentasi REST API Mamyukk Core (`ADMIN_API_DOCUMENTATION.md`)

Dokumen ini adalah spesifikasi resmi **Public API** (untuk aplikasi mobile Flutter Guest-First) dan **Admin API** (untuk Website Admin Console di repository terpisah) pada ekosistem **Mamyukk Core**.

---

## 1. Base URL API

| Lingkungan | Base URL |
| --- | --- |
| **XAMPP Lokal (Browser / Web Server)** | `http://localhost/mamyukk_api` atau `http://localhost/MamYukkkkk/backend` |
| **Android Emulator (Flutter App)** | `http://10.0.2.2/mamyukk_api` |
| **Live Preview / Sandbox Server** | `http://localhost:8000` (mendukung prefix `/api/...` dan `/backend/api/...`) |
| **Produksi (Hosting Hokas / cPanel)** | `https://api.mamyukk.my.id/backend` *(atau sesuai domain Hokas yang digunakan)* |

> **Catatan Routing:** Seluruh endpoint mendukung pemanggilan file `.php` secara langsung (kompatibel penuh dengan XAMPP & shared hosting Hokas tanpa konfigurasi tambahan) maupun *clean URL* melalui `backend/.htaccess`.

---

## 2. Struktur Database 3 Kolom (Wajib & Tidak Boleh Diubah)

Sesuai ketentuan akademik dan arsitektur **Mamyukk Core**, database MySQL **hanya terdiri dari 1 database dan 1 tabel utama dengan tepat 3 kolom**:

- **Nama Database:** `db_mamyukk_kuliner`
- **Nama Tabel:** `tabel_kuliner_mamyukk`

```sql
CREATE TABLE `tabel_kuliner_mamyukk` (
  `id_warung` INT(11) NOT NULL AUTO_INCREMENT,
  `nama_warung` VARCHAR(120) NOT NULL,
  `detail_kuliner` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id_warung`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

---

## 3. Penjelasan Tiap Kolom Database & Konvensi Format

Karena tabel hanya memiliki **3 kolom**, Mamyukk Core menerapkan konvensi format string deterministik agar 1 baris tetap memuat informasi kaya bagi aplikasi Flutter dan Admin Console:

| No | Nama Kolom | Tipe Data | Peran & Konvensi Format | Contoh Nilai di Database |
| --- | --- | --- | --- | --- |
| 1 | `id_warung` | `INT(11) AUTO_INCREMENT PRIMARY KEY` | ID unik warung (angka bulat positif). Pada model Flutter juga dipetakan sebagai `"db-{id_warung}"`. | `1` |
| 2 | `nama_warung` | `VARCHAR(120) NOT NULL` | Menyimpan **Nama Warung** beserta **Kategori** di dalam tanda kurung di akhir teks: `"<Nama Warung> (<Kategori>)"`. | `"Bakso Pak Kumis (Bakso)"` |
| 3 | `detail_kuliner` | `VARCHAR(255) NOT NULL` | Menyimpan 3 informasi yang dipisahkan karakter pipa (` \| `): **`<Rentang Harga> \| Buka <Jam Buka> - <Jam Tutup>[ (Begadang)] \| <Alamat>`**. Tag `(Begadang)` otomatis mengaktifkan filter **Mode Begadang (21:00–04:00)**. | `"Rp 10.000 - Rp 18.000 \| Buka 09.00 - 21.00 \| Jl. Overste Isdiman No. 12, Purwokerto"` |

---

## 4. Daftar Seluruh Endpoint Publik dan Admin & 5. HTTP Method Tiap Endpoint

### A. Public API (Tanpa Autentikasi — Diakses oleh Aplikasi Flutter Guest-First)

| No | Operasi | HTTP Method | Path Endpoint (File PHP) | Clean URL Alias (`.htaccess`) | Query Params Opsional |
| --- | --- | --- | --- | --- | --- |
| 1 | Ambil daftar warung | `GET` | `/backend/api/warungs.php` | `/backend/api/warungs` atau `/api/warungs` | `?q=bakso`, `?category=mie_ayam`, `?begadang=1` |
| 2 | Ambil detail 1 warung | `GET` | `/backend/api/warung_detail.php?id={id}` | `/backend/api/warungs/{id}` atau `/api/warungs/{id}` | `?id=1` atau `?id_warung=1` |
| 3 | Tampil data (HTML & JSON) | `GET` | `/backend/tampil_data.php?format=json` | — | `?format=json`, `?begadang=1` |

### B. Admin API (Wajib Autentikasi Server-to-Server — Diakses oleh Backend Admin Console)

| No | Operasi | HTTP Method | Path Endpoint (File PHP) | Clean URL Alias (`.htaccess`) | Parameter Target |
| --- | --- | --- | --- | --- | --- |
| 1 | List seluruh warung (Admin) | `GET` | `/backend/api/admin/warungs.php` | `/backend/api/admin/warungs` atau `/api/admin/warungs` | `?q=`, `?begadang=1` |
| 2 | Detail 1 warung (Admin) | `GET` | `/backend/api/admin/warungs.php?id={id}` | `/backend/api/admin/warungs/{id}` atau `/api/admin/warungs/{id}` | `?id={id_warung}` |
| 3 | Tambah warung baru | `POST` | `/backend/api/admin/warungs.php` | `/backend/api/admin/warungs` atau `/api/admin/warungs` | Body JSON |
| 4 | Edit penuh data warung | `PUT` | `/backend/api/admin/warungs.php?id={id}` | `/backend/api/admin/warungs/{id}` atau `/api/admin/warungs/{id}` | `?id={id_warung}` + Body JSON |
| 5 | Edit sebagian data warung | `PATCH` | `/backend/api/admin/warungs.php?id={id}` | `/backend/api/admin/warungs/{id}` atau `/api/admin/warungs/{id}` | `?id={id_warung}` + Body JSON |
| 6 | Hapus data warung | `DELETE` | `/backend/api/admin/warungs.php?id={id}` | `/backend/api/admin/warungs/{id}` atau `/api/admin/warungs/{id}` | `?id={id_warung}` |

> **Dukungan Method Override (Shared Hosting Hokas/cPanel):** Apabila firewall shared hosting memblokir method `PUT`, `PATCH`, atau `DELETE`, server Admin Console dapat mengirim method `POST` ke `/backend/api/admin/warungs.php?id={id}` disertai header `X-HTTP-Method-Override: PUT` (atau `PATCH` / `DELETE`) atau field `"_method": "PUT"` di dalam body JSON.

---

## 6. Header yang Dibutuhkan

### Header untuk Public API (`GET`)

```http
Accept: application/json
```

### Header untuk Admin API (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`)

```http
Accept: application/json
Content-Type: application/json
X-Admin-Api-Key: <MAMYUKK_ADMIN_API_KEY>
```

Atau menggunakan standar `Authorization` Bearer header:

```http
Accept: application/json
Content-Type: application/json
Authorization: Bearer <MAMYUKK_ADMIN_API_KEY>
```

Opsional (apabila fitur *Request Signing HMAC-SHA256* diaktifkan melalui `MAMYUKK_ADMIN_HMAC_SECRET`):

```http
X-Admin-Timestamp: 1764259200
X-Admin-Signature: <hex_hmac_sha256_dari_"timestamp.METHOD.rawBody">
```

---

## 7. Mekanisme Autentikasi Admin (Server-to-Server)

Untuk mematuhi aturan keamanan Mamyukk Core:

1. **DILARANG menyimpan atau mengirim `MAMYUKK_ADMIN_API_KEY` langsung dari kode JavaScript di browser (Frontend).**
2. **DILARANG mengandalkan pengiriman parameter `email` atau `password` ke endpoint API Mamyukk Core.**
3. **Alur Resmi Server-to-Server:**
   - Administrator login di **Website Admin Console** (repository terpisah).
   - Website Admin Console memverifikasi sesi admin di sisi servernya sendiri (misalnya via NextAuth / Iron Session / PHP Session di server Admin Console).
   - Saat admin melakukan aksi CRUD warung, **backend server Website Admin Console** (misal Next.js Route Handler `/app/api/warungs/route.ts`, Server Action, atau PHP backend admin) memanggil **Admin API Mamyukk Core** dengan menyertakan header `X-Admin-Api-Key: <MAMYUKK_ADMIN_API_KEY>` dari *environment variable* server.
   - `backend/auth_admin.php` di Mamyukk Core memvalidasi token menggunakan perbandingan tahan *timing-attack* (`hash_equals()`).
4. **Verifikasi HMAC-SHA256 (Opsional Lapis Kedua):**
   - Jika `MAMYUKK_ADMIN_HMAC_SECRET` diatur di server, setiap request juga wajib menyertakan `X-Admin-Timestamp` (Unix epoch detik, toleransi maksimal ±300 detik untuk mencegah *replay attack*) dan `X-Admin-Signature` dengan rumus:
     $$\text{Signature} = \text{HMAC-SHA256}(\text{timestamp} + \text{"."} + \text{HTTP\_METHOD} + \text{"."} + \text{rawBody}, \text{MAMYUKK\_ADMIN\_HMAC\_SECRET})$$

---

## 8. Contoh Request JSON

Endpoint `POST`, `PUT`, dan `PATCH` pada `/backend/api/admin/warungs.php` mendukung **dua gaya payload** (pilih salah satu yang paling nyaman bagi Admin Console):

### Opsi A — Format 3 Kolom Langsung (Sesuai Kolom Tabel Database)

```json
{
  "nama_warung": "Sate Kambing Muda Pak Raden (Sate)",
  "detail_kuliner": "Rp 18.000 - Rp 30.000 | Buka 17.00 - 23.30 (Begadang) | Jl. Jend. Sudirman No. 40, Purwokerto"
}
```

### Opsi B — Format Field Terstruktur (Otomatis Dikonversi ke 3 Kolom oleh Backend)

Admin Console dapat mengirim field form terpisah tanpa perlu merakit string pipa (`|`) secara manual:

```json
{
  "name": "Sate Kambing Muda Pak Raden",
  "kategori": "Sate",
  "harga_min": 18000,
  "harga_max": 30000,
  "jam_buka": "17.00",
  "jam_tutup": "23.30",
  "begadang": true,
  "alamat": "Jl. Jend. Sudirman No. 40, Purwokerto"
}
```

Backend akan otomatis memvalidasi dan menyimpannya ke dalam 2 kolom string database:
- `nama_warung`: `"Sate Kambing Muda Pak Raden (Sate)"`
- `detail_kuliner`: `"Rp 18.000 - Rp 30.000 | Buka 17.00 - 23.30 (Begadang) | Jl. Jend. Sudirman No. 40, Purwokerto"`

### Contoh Request `PATCH` (Edit Sebagian Field)

```json
{
  "harga_min": 19000,
  "harga_max": 32000,
  "begadang": true
}
```

---

## 9. Contoh Response Sukses

### A. `POST /backend/api/admin/warungs.php` (`201 Created`)

```json
{
  "success": true,
  "status": "ok",
  "code": 201,
  "message": "Data warung baru berhasil ditambahkan.",
  "judul_database": "db_mamyukk_kuliner",
  "nama_tabel": "tabel_kuliner_mamyukk",
  "kolom_tabel": [
    "id_warung",
    "nama_warung",
    "detail_kuliner"
  ],
  "mode_begadang_aktif": false,
  "waktu_server": "16:30",
  "meta": {
    "judul_database": "db_mamyukk_kuliner",
    "nama_tabel": "tabel_kuliner_mamyukk",
    "kolom_tabel": [
      "id_warung",
      "nama_warung",
      "detail_kuliner"
    ],
    "mode_begadang_aktif": false,
    "waktu_server": "2026-11-27 16:30:00"
  },
  "data": {
    "id_warung": 13,
    "nama_warung": "Sate Kambing Muda Pak Raden (Sate)",
    "detail_kuliner": "Rp 18.000 - Rp 30.000 | Buka 17.00 - 23.30 (Begadang) | Jl. Jend. Sudirman No. 40, Purwokerto",
    "id": "db-13",
    "name": "Sate Kambing Muda Pak Raden",
    "category": "sate",
    "category_label": "Sate",
    "price_min": 18000,
    "price_max": 30000,
    "price_label": "Rp 18.000 - Rp 30.000",
    "open_time": "17:00",
    "close_time": "23:30",
    "hours_label": "Buka 17.00 - 23.30 (Begadang)",
    "is_begadang": true,
    "is_open": true,
    "address": "Jl. Jend. Sudirman No. 40, Purwokerto",
    "latitude": -7.4132,
    "longitude": 109.2536,
    "description": "Rp 18.000 - Rp 30.000 · Buka 17.00 - 23.30 (Begadang) · Jl. Jend. Sudirman No. 40, Purwokerto",
    "image_url": "assets/images/food_sate.jpg",
    "rating": 4.7,
    "review_count": 136,
    "student_friendly": false
  }
}
```

### B. `DELETE /backend/api/admin/warungs.php?id=13` (`200 OK`)

```json
{
  "success": true,
  "status": "ok",
  "code": 200,
  "message": "Data warung dengan id_warung=13 berhasil dihapus.",
  "judul_database": "db_mamyukk_kuliner",
  "nama_tabel": "tabel_kuliner_mamyukk",
  "kolom_tabel": [
    "id_warung",
    "nama_warung",
    "detail_kuliner"
  ],
  "mode_begadang_aktif": false,
  "waktu_server": "16:31",
  "meta": {
    "judul_database": "db_mamyukk_kuliner",
    "nama_tabel": "tabel_kuliner_mamyukk",
    "kolom_tabel": [
      "id_warung",
      "nama_warung",
      "detail_kuliner"
    ],
    "mode_begadang_aktif": false,
    "waktu_server": "2026-11-27 16:31:00"
  },
  "data": {
    "deleted": true,
    "id_warung": 13,
    "deleted_record": {
      "id_warung": 13,
      "nama_warung": "Sate Kambing Muda Pak Raden (Sate)",
      "detail_kuliner": "Rp 18.000 - Rp 30.000 | Buka 17.00 - 23.30 (Begadang) | Jl. Jend. Sudirman No. 40, Purwokerto"
    }
  }
}
```

---

## 10. Contoh Response Error

### A. `401 Unauthorized` (Tanpa Header Server-to-Server Token)

```json
{
  "success": false,
  "status": "error",
  "code": 401,
  "error_code": "UNAUTHORIZED",
  "message": "Akses ditolak: Endpoint Admin wajib menyertakan autentikasi server-to-server (header X-Admin-Api-Key atau Authorization: Bearer). Parameter email/password langsung tidak diizinkan.",
  "judul_database": "db_mamyukk_kuliner",
  "nama_tabel": "tabel_kuliner_mamyukk",
  "kolom_tabel": [
    "id_warung",
    "nama_warung",
    "detail_kuliner"
  ]
}
```

### B. `403 Forbidden` (Token Salah / Signature Tidak Valid)

```json
{
  "success": false,
  "status": "error",
  "code": 403,
  "error_code": "FORBIDDEN",
  "message": "Akses ditolak: Kunci Admin API (Server-to-Server Token) tidak valid.",
  "judul_database": "db_mamyukk_kuliner",
  "nama_tabel": "tabel_kuliner_mamyukk",
  "kolom_tabel": [
    "id_warung",
    "nama_warung",
    "detail_kuliner"
  ]
}
```

### C. `422 Unprocessable Entity` (Validasi Input Gagal)

```json
{
  "success": false,
  "status": "error",
  "code": 422,
  "error_code": "VALIDATION_ERROR",
  "message": "Validasi data warung gagal. Periksa kembali field yang dikirim.",
  "judul_database": "db_mamyukk_kuliner",
  "nama_tabel": "tabel_kuliner_mamyukk",
  "kolom_tabel": [
    "id_warung",
    "nama_warung",
    "detail_kuliner"
  ],
  "errors": {
    "nama_warung": "Field nama_warung (atau name) wajib diisi dan tidak boleh kosong.",
    "detail_kuliner": "Field detail_kuliner (atau kombinasi harga, jam buka, dan alamat) wajib diisi."
  }
}
```

### D. `404 Not Found` (ID Warung Tidak Ditemukan)

```json
{
  "success": false,
  "status": "error",
  "code": 404,
  "error_code": "NOT_FOUND",
  "message": "Warung dengan id_warung=999 tidak ditemukan.",
  "judul_database": "db_mamyukk_kuliner",
  "nama_tabel": "tabel_kuliner_mamyukk",
  "kolom_tabel": [
    "id_warung",
    "nama_warung",
    "detail_kuliner"
  ]
}
```

---

## 11. HTTP Status Code yang Digunakan

| HTTP Status Code | `error_code` | Kapan Digunakan |
| --- | --- | --- |
| `200 OK` | — | Berhasil mengambil list/detail warung (`GET`), memperbarui warung (`PUT`/`PATCH`), atau menghapus warung (`DELETE`). |
| `201 Created` | — | Berhasil menambahkan warung baru (`POST`). |
| `204 No Content` | — | Respons *preflight* CORS (`OPTIONS`). |
| `400 Bad Request` | `INVALID_ID` | Parameter `id` / `id_warung` kosong atau bukan bilangan bulat positif. |
| `401 Unauthorized` | `UNAUTHORIZED` / `MISSING_TIMESTAMP` | Header `X-Admin-Api-Key` / `Authorization: Bearer` tidak disertakan pada endpoint Admin. |
| `403 Forbidden` | `FORBIDDEN` / `INVALID_SIGNATURE` / `EXPIRED_TIMESTAMP` | Token Admin API salah, signature HMAC tidak cocok, atau timestamp kedaluwarsa (>300 detik). |
| `404 Not Found` | `NOT_FOUND` | Baris warung dengan `id_warung` yang diminta tidak ada di `tabel_kuliner_mamyukk`. |
| `405 Method Not Allowed` | `METHOD_NOT_ALLOWED` | Mengirim method selain `GET` ke Public API atau method tidak dikenal ke Admin API. |
| `422 Unprocessable Entity` | `VALIDATION_ERROR` | Data `nama_warung` atau `detail_kuliner` kosong, terlalu pendek, atau melampaui batas panjang kolom (`120` / `255` karakter). |
| `500 Internal Server Error` | `DATABASE_ERROR` | Gangguan koneksi MySQL atau kesalahan query server (tanpa membocorkan credential DB). |

---

## 12. Aturan Validasi Data & Keterbatasan Skema 3 Kolom

### A. Aturan Validasi Input

1. **`id_warung`** (pada `GET` detail, `PUT`, `PATCH`, `DELETE`):
   - Wajib berupa bilangan bulat positif (`> 0`). Mendukung angka (`12`) maupun string prefiks (`"db-12"`).
2. **`nama_warung`**:
   - Wajib diisi (`NOT NULL`, tidak boleh string kosong).
   - Panjang minimal **3 karakter**, maksimal **120 karakter** (`VARCHAR(120)`).
   - Jika dikirim bersama field `kategori` (misal `"Bakso"`), total panjang `"<nama_warung> (<kategori>)"` tidak boleh melebihi 120 karakter.
3. **`detail_kuliner`**:
   - Wajib diisi (`NOT NULL`, tidak boleh string kosong).
   - Panjang minimal **5 karakter**, maksimal **255 karakter** (`VARCHAR(255)`).
   - Jika dikirim menggunakan field terstruktur (`harga_min`, `harga_max`, `jam_buka`, `jam_tutup`, `begadang`, `alamat`), maka:
     - `harga_min >= 0` dan `harga_max >= harga_min`
     - `alamat` wajib diisi
     - Hasil penggabungan `"Rp ... | Buka ... | ..."` tidak boleh melebihi 255 karakter.

### B. Laporan Keterbatasan Fitur Akibat Skema 1 Tabel 3 Kolom

Karena kita mematuhi aturan **1 tabel (`tabel_kuliner_mamyukk`) dengan tepat 3 kolom (`id_warung`, `nama_warung`, `detail_kuliner`)** tanpa menambah tabel/kolom baru:

1. **Batas Karakter `VARCHAR(255)` pada `detail_kuliner`:**
   - Karena harga, jam operasional, penanda `(Begadang)`, dan alamat digabung di dalam 1 kolom `VARCHAR(255)`, deskripsi cerita panjang atau URL gambar eksternal yang sangat panjang tidak disimpan di dalam kolom ini agar tidak terpotong.
   - **Solusi yang Diterapkan:** `backend/helpers.php` memetakan kategori dari `nama_warung` secara deterministik ke aset foto makanan (`food_bakso.jpg`, `food_mie_ayam.jpg`, `food_nasi_goreng.jpg`, `food_ayam_geprek.jpg`, `food_sate.jpg`, `food_soto.jpg`) dan membangkitkan koordinat peta serta rating secara konsisten dari `id_warung`.
2. **Tidak Ada Tabel Akun Admin atau Tabel Audit Log di Database MySQL Core:**
   - Karena dilarang menambah tabel baru di `db_mamyukk_kuliner`, manajemen sesi login admin dikelola oleh **Website Admin Console** (repository Agent 2), sedangkan komunikasi ke Mamyukk Core diamankan menggunakan **Server-to-Server Token (`MAMYUKK_ADMIN_API_KEY`) + HMAC-SHA256**.
3. **Tidak Ada Tabel Riwayat Pesanan atau Favorit di Server:**
   - Sesuai arsitektur **Guest-First**, daftar favorit dan catatan rencana pesanan pengguna disimpan secara lokal di perangkat pengguna (Flutter state / local storage) tanpa memerlukan login.
