<?php
/**
 * KONFIGURASI CORE BACKEND MAMYUKK (XAMPP & HOSTING HOKAS)
 *
 * Arsitektur Mamyukk Core:
 * - 1 Database: db_mamyukk_kuliner
 * - 1 Tabel = 3 Kolom: tabel_kuliner_mamyukk (id_warung, nama_warung, detail_kuliner)
 * - Kredensial database & kunci Admin API dimuat dari environment variable atau
 *   file lokal `backend/.env.php` (yang di-ignore oleh Git) agar tidak terekspos.
 */

date_default_timezone_set('Asia/Jakarta');

// Muat file konfigurasi lokal (jika ada di server Hokas / XAMPP) tanpa pernah di-commit ke Git
$localEnvFile = __DIR__ . '/.env.php';
if (is_file($localEnvFile)) {
    require_once $localEnvFile;
}

// ============================================================================
// 1. KONFIGURASI DATABASE (TIDAK MENGEKSPOS CREDENTIAL KE RESPONSE)
// ============================================================================
$DB_HOST = getenv('MAMYUKK_DB_HOST') ?: ($_ENV['MAMYUKK_DB_HOST'] ?? 'localhost');
$DB_PORT = getenv('MAMYUKK_DB_PORT') ?: ($_ENV['MAMYUKK_DB_PORT'] ?? '3306');
$DB_USER = getenv('MAMYUKK_DB_USER') ?: ($_ENV['MAMYUKK_DB_USER'] ?? 'root');
$DB_PASS = getenv('MAMYUKK_DB_PASS') ?: ($_ENV['MAMYUKK_DB_PASS'] ?? '');
$DB_NAME = getenv('MAMYUKK_DB_NAME') ?: ($_ENV['MAMYUKK_DB_NAME'] ?? 'db_mamyukk_kuliner');

// Nama tabel 3 kolom wajib (DILARANG menambah tabel/kolom baru tanpa persetujuan)
$NAMA_TABEL = 'tabel_kuliner_mamyukk';
$KOLOM_TABEL = ['id_warung', 'nama_warung', 'detail_kuliner'];

// Judul tampilan yang disesuaikan dengan judul database
$JUDUL_DATABASE = $DB_NAME;
$SUBJUDUL_TAMPILAN = 'Mamyukk Core — Database Kuliner Anak Kos (1 Database · 1 Tabel = 3 Kolom)';

// ============================================================================
// 2. KONFIGURASI KEAMANAN SERVER-TO-SERVER ADMIN API & CORS SUBDOMAIN
// ============================================================================
// Kunci API server-to-server untuk komunikasi dari backend Website Admin Console
// Di produksi (Hokas), wajib set MAMYUKK_ADMIN_API_KEY dan MAMYUKK_ADMIN_HMAC_SECRET
// melalui environment variable atau backend/.env.php.
$ADMIN_API_KEY = getenv('MAMYUKK_ADMIN_API_KEY')
    ?: ($_ENV['MAMYUKK_ADMIN_API_KEY'] ?? 'mamyukk-core-s2s-dev-key-2026');

$ADMIN_HMAC_SECRET = getenv('MAMYUKK_ADMIN_HMAC_SECRET')
    ?: ($_ENV['MAMYUKK_ADMIN_HMAC_SECRET'] ?? '');

// Daftar origin subdomain Admin Console yang diizinkan (pisahkan dengan koma)
// Contoh produksi: "https://admin.mamyukk.my.id,https://console.mamyukk.my.id"
$ALLOWED_ORIGINS_RAW = getenv('MAMYUKK_ALLOWED_ORIGINS')
    ?: ($_ENV['MAMYUKK_ALLOWED_ORIGINS'] ?? '*');

// Opsional: Google Maps API Key untuk proxy rekomendasi tempat buka (places_proxy.php)
$GOOGLE_MAPS_API_KEY = getenv('GOOGLE_MAPS_API_KEY')
    ?: ($_ENV['GOOGLE_MAPS_API_KEY'] ?? '');

/**
 * Mengatur header CORS agar mendukung request dari aplikasi Flutter maupun
 * Website Admin Console di subdomain berbeda.
 */
function apply_cors_headers(bool $isAdminEndpoint = false): void {
    global $ALLOWED_ORIGINS_RAW;

    $requestOrigin = $_SERVER['HTTP_ORIGIN'] ?? '';
    $allowedOrigins = array_filter(array_map('trim', explode(',', $ALLOWED_ORIGINS_RAW)));

    if ($ALLOWED_ORIGINS_RAW === '*' || in_array('*', $allowedOrigins, true)) {
        header('Access-Control-Allow-Origin: ' . ($requestOrigin !== '' ? $requestOrigin : '*'));
    } elseif ($requestOrigin !== '' && in_array($requestOrigin, $allowedOrigins, true)) {
        header('Access-Control-Allow-Origin: ' . $requestOrigin);
        header('Vary: Origin');
    } elseif (!empty($allowedOrigins)) {
        header('Access-Control-Allow-Origin: ' . $allowedOrigins[0]);
        header('Vary: Origin');
    }

    header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
    header(
        'Access-Control-Allow-Headers: Content-Type, Accept, Authorization, '
        . 'X-Admin-Api-Key, X-Admin-Timestamp, X-Admin-Signature, X-Requested-With'
    );
    header('Access-Control-Max-Age: 86400');

    if ($isAdminEndpoint) {
        header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
        header('Pragma: no-cache');
    }

    if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}

/**
 * Cek apakah waktu sekarang berada di jam Mode Begadang (21:00 - 04:00 WIB).
 */
function is_jam_begadang(): bool {
    $jam = (int) date('G');
    return ($jam >= 21 || $jam < 4);
}

/**
 * Membuat koneksi PDO ke MySQL (XAMPP / Hokas) dengan Prepared Statements asli.
 * Tidak pernah membocorkan username/password database apabila terjadi kegagalan.
 */
function get_db_connection(): PDO {
    global $DB_HOST, $DB_PORT, $DB_USER, $DB_PASS, $DB_NAME;
    $dsn = "mysql:host={$DB_HOST};port={$DB_PORT};dbname={$DB_NAME};charset=utf8mb4";
    return new PDO($dsn, $DB_USER, $DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
}
