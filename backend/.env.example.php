<?php
/**
 * CONTOH FILE KONFIGURASI LOKAL BACKEND MAMYUKK CORE
 *
 * Cara pakai di XAMPP atau Hosting Hokas (cPanel):
 * 1. Salin file ini menjadi `backend/.env.php`
 * 2. Isi kredensial MySQL dan kunci Server-to-Server Admin API Anda
 * 3. File `backend/.env.php` di-ignore oleh Git dan dilindungi `.htaccess`
 */

// Kredensial Database MySQL (XAMPP / Hokas)
$_ENV['MAMYUKK_DB_HOST'] = 'localhost';
$_ENV['MAMYUKK_DB_PORT'] = '3306';
$_ENV['MAMYUKK_DB_USER'] = 'root';
$_ENV['MAMYUKK_DB_PASS'] = '';
$_ENV['MAMYUKK_DB_NAME'] = 'db_mamyukk_kuliner';

// Kunci Server-to-Server untuk komunikasi antara Backend Website Admin Console & Mamyukk Core
// WAJIB diganti dengan string acak minimal 32 karakter saat deploy di Hosting Hokas!
$_ENV['MAMYUKK_ADMIN_API_KEY'] = 'ganti-dengan-token-rahasia-server-admin-minimal-32-karakter';

// Opsional: Secret HMAC-SHA256 untuk verifikasi X-Admin-Signature
$_ENV['MAMYUKK_ADMIN_HMAC_SECRET'] = '';

// Daftar subdomain Admin Console yang diizinkan mengakses CORS (pisahkan dengan koma)
$_ENV['MAMYUKK_ALLOWED_ORIGINS'] = 'https://admin.mamyukk.my.id,http://localhost:3000';
