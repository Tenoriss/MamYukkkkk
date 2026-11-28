# Panduan Backend Mamyukk — XAMPP Lokal & Hosting Hokas

Folder `backend/` ini disiapkan khusus agar **100% sesuai dengan ketentuan dosen** sekaligus siap di-*upload* ke **Hosting Hokas** dan dihubungkan ke aplikasi **Mamyukk di HP**.

---

## 1. Kesesuaian dengan Ketentuan Projek Dosen

| Ketentuan Dosen | Implementasi di Projek Ini |
| --- | --- |
| **Buat program database tampil data** | `backend/tampil_data.php` (bisa diakses langsung di HP maupun lewat API JSON aplikasi Flutter) |
| **1 Database** | `db_mamyukk_kuliner` (unik untuk kelompok Mamyukk) |
| **1 Table = 3 Kolom** | Tabel `tabel_kuliner_mamyukk` dengan tepat **3 kolom**: `id_warung`, `nama_warung`, `detail_kuliner` |
| **Database di XAMPP** | File `backend/database_3_kolom.sql` siap di-import ke phpMyAdmin XAMPP maupun phpMyAdmin Hosting Hokas |
| **Jika bisa tampil di HP nilainya bagus** | Tampilan aplikasi Flutter Mamyukk di HP + `tampil_data.php` dirancang khusus untuk layar HP (*mobile-first* 3D Claymorphism + Mode Begadang otomatis jam 21:00–04:00) |
| **Judul di tampilan disesuaikan dg judul database** | Judul halaman otomatis membaca variabel `$JUDUL_DATABASE` (`db_mamyukk_kuliner`) di `backend/config.php` |

---

## 2. Struktur Folder `backend/`

```text
backend/
├── config.php                     # Koneksi MySQL (XAMPP / Hokas) + Judul Database + Google Maps Key
├── database_3_kolom.sql           # Wajib Dosen: 1 Database (db_mamyukk_kuliner), 1 Tabel = 3 Kolom
├── database_lengkap_opsional.sql  # Opsional: tabel multi-kolom untuk pengembangan lanjutan
├── tampil_data.php                # Program utama Tampil Data (HTML Mobile Claymorphism + JSON API)
├── tambah_data.php                # Endpoint POST untuk menambah data ke tabel 3 kolom
└── places_proxy.php               # Proxy otomatis rekomendasi tempat makan buka dari Google Maps API
```

---

## 3. Cara Menjalankan di XAMPP (Laptop + Tampil di HP)

1. Nyalakan **Apache** dan **MySQL** di XAMPP Control Panel.
2. Buka `http://localhost/phpmyadmin` di browser.
3. Klik tab **Import** → pilih file `backend/database_3_kolom.sql` → klik **Import / Go**.
   - Akan terbentuk **1 database** bernama `db_mamyukk_kuliner` dan **1 tabel** bernama `tabel_kuliner_mamyukk` yang memiliki **tepat 3 kolom** (`id_warung`, `nama_warung`, `detail_kuliner`).
4. Salin seluruh isi folder `backend/` ke dalam:
   ```text
   C:\xampp\htdocs\mamyukk_api\
   ```
5. Cek di browser:
   - Tampilan Mobile Claymorphism: `http://localhost/mamyukk_api/tampil_data.php`
   - Output JSON untuk APK Flutter: `http://localhost/mamyukk_api/tampil_data.php?format=json`

---

## 4. Cara Upload ke Hosting Hokas (Agar Bisa Dibuka dari HP Mana Saja)

1. Login ke **cPanel Hosting Hokas** kamu.
2. Buka menu **MySQL® Database Wizard**:
   - Buat database baru, misalnya `u12345_db_mamyukk_kuliner`.
   - Buat user database + password, lalu centang **ALL PRIVILEGES**.
3. Buka menu **phpMyAdmin** di cPanel Hokas:
   - Pilih database yang baru dibuat → klik **Import** → pilih file `backend/database_3_kolom.sql`.
   - *(Jika di Hokas nama database sudah dibuat dari wizard, hapus atau abaikan baris `CREATE DATABASE` dan `USE` paling atas pada `database_3_kolom.sql`)*.
4. Buka menu **File Manager** di cPanel Hokas → masuk ke `public_html/` → buat folder `api/` → *upload* file:
   - `config.php`
   - `tampil_data.php`
   - `tambah_data.php`
   - `places_proxy.php`
5. Edit `config.php` di Hokas sesuai akun database cPanel kamu:
   ```php
   $DB_HOST = 'localhost';
   $DB_USER = 'username_cpanel_kamu';
   $DB_PASS = 'password_database_kamu';
   $DB_NAME = 'nama_database_cpanel_kamu';
   ```
6. Hubungkan ke Aplikasi Flutter Mamyukk untuk di-build jadi APK HP:
   ```bash
   flutter build apk --release \
     --dart-define=MAMYUKK_API_BASE_URL=https://domain-hokas-kamu.com/api \
     --dart-define=GOOGLE_MAPS_API_KEY=AIzaSy...
   ```
