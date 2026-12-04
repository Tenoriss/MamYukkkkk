<?php
/**
 * KONFIGURASI DATABASE MAMYUKK (XAMPP & HOSTING HOKAS)
 *
 * Ketentuan Dosen:
 * - 1 Database: db_mamyukk_kuliner (bisa diubah agar unik antar kelompok)
 * - 1 Tabel = 3 Kolom: tabel_kuliner_mamyukk (id_warung, nama_warung, detail_kuliner)
 * - Judul di tampilan disesuaikan dengan judul database ($JUDUL_DATABASE)
 */

// Izinkan akses dari aplikasi HP (Flutter / Web Mobile)
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

date_default_timezone_set('Asia/Jakarta');

// ============================================================================
// 1. SETTING KONEKSI DATABASE
// - Saat di XAMPP lokal: biarkan user='root', pass='', db='db_mamyukk_kuliner'
// - Saat di-upload ke Hosting Hokas (cPanel): ganti dengan user, password, dan
//   nama database yang dibuat di MySQL Database Wizard Hokas.
// ============================================================================
$DB_HOST = getenv('MAMYUKK_DB_HOST') ?: 'localhost';
$DB_USER = getenv('MAMYUKK_DB_USER') ?: 'root';
$DB_PASS = getenv('MAMYUKK_DB_PASS') ?: '';
$DB_NAME = getenv('MAMYUKK_DB_NAME') ?: 'db_mamyukk_kuliner';

// Nama tabel 3 kolom sesuai ketentuan dosen
$NAMA_TABEL = 'tabel_kuliner_mamyukk';

// Judul tampilan yang disesuaikan dengan judul database (unik untuk kelompok ini)
$JUDUL_DATABASE = $DB_NAME;
$SUBJUDUL_TAMPILAN = 'Mamyukk — Database Kuliner Anak Kos (1 Database · 1 Tabel = 3 Kolom)';

// Opsional: isi Google Maps API Key di sini untuk fitur rekomendasi otomatis
// tempat makan buka berdasarkan titik GPS user (places_proxy.php)
$GOOGLE_MAPS_API_KEY = getenv('GOOGLE_MAPS_API_KEY') ?: '';

/**
 * Cek apakah waktu sekarang berada di jam Mode Begadang (21:00 - 04:00 WIB).
 */
function is_jam_begadang(): bool {
    $jam = (int) date('G');
    return ($jam >= 21 || $jam < 4);
}

/**
 * Membuat koneksi PDO ke MySQL (XAMPP / Hokas).
 */
function get_db_connection(): PDO {
    global $DB_HOST, $DB_USER, $DB_PASS, $DB_NAME;
    $dsn = "mysql:host={$DB_HOST};dbname={$DB_NAME};charset=utf8mb4";
    return new PDO($dsn, $DB_USER, $DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
}
