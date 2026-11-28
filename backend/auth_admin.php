<?php
/**
 * MIDDLEWARE AUTENTIKASI SERVER-TO-SERVER ADMIN API — MAMYUKK CORE
 *
 * Aturan Keamanan Wajib:
 * 1. Seluruh endpoint Admin API hanya boleh diakses oleh server Admin Console yang terautentikasi.
 * 2. DILARANG menyimpan atau mengirim token autentikasi langsung dari JavaScript frontend publik.
 * 3. DILARANG mengandalkan parameter `email` / `password` mentah di query/body tanpa sesi server.
 * 4. Menggunakan verifikasi `hash_equals()` terhadap `X-Admin-Api-Key` / `Authorization: Bearer`
 *    serta opsional tanda tangan `X-Admin-Signature` (HMAC-SHA256 + anti-replay timestamp).
 */

require_once __DIR__ . '/helpers.php';

/**
 * Mengambil nilai header HTTP secara case-insensitive di berbagai server (Apache/Nginx/FPM/CGI).
 */
function get_http_header(string $headerName): string {
    $normalized = strtoupper(str_replace('-', '_', $headerName));

    if (isset($_SERVER['HTTP_' . $normalized])) {
        return trim((string) $_SERVER['HTTP_' . $normalized]);
    }
    if (isset($_SERVER[$normalized])) {
        return trim((string) $_SERVER[$normalized]);
    }
    if ($normalized === 'AUTHORIZATION' && isset($_SERVER['REDIRECT_HTTP_AUTHORIZATION'])) {
        return trim((string) $_SERVER['REDIRECT_HTTP_AUTHORIZATION']);
    }

    if (function_exists('getallheaders')) {
        $headers = getallheaders();
        if (is_array($headers)) {
            foreach ($headers as $k => $v) {
                if (strcasecmp((string) $k, $headerName) === 0) {
                    return trim((string) $v);
                }
            }
        }
    }

    return '';
}

/**
 * Memvalidasi autentikasi server-to-server untuk endpoint Admin.
 * Menghentikan eksekusi dengan HTTP 401 atau 403 apabila request tidak sah.
 */
function require_admin_auth(): void {
    global $ADMIN_API_KEY, $ADMIN_HMAC_SECRET;

    // Tolak keras percobaan bypass memakai parameter email/password tanpa token server-to-server
    $apiKeyHeader = get_http_header('X-Admin-Api-Key');
    $authHeader = get_http_header('Authorization');

    $bearerToken = '';
    if ($authHeader !== '' && preg_match('/^Bearer\s+(.+)$/i', $authHeader, $matches)) {
        $bearerToken = trim($matches[1]);
    }

    $providedKey = $apiKeyHeader !== '' ? $apiKeyHeader : $bearerToken;

    if ($providedKey === '') {
        send_json_error(
            'Akses ditolak: Endpoint Admin wajib menyertakan autentikasi server-to-server (header X-Admin-Api-Key atau Authorization: Bearer). Parameter email/password langsung tidak diizinkan.',
            401,
            'UNAUTHORIZED'
        );
    }

    if ($ADMIN_API_KEY === '' || !hash_equals($ADMIN_API_KEY, $providedKey)) {
        send_json_error(
            'Akses ditolak: Kunci Admin API (Server-to-Server Token) tidak valid.',
            403,
            'FORBIDDEN'
        );
    }

    // Verifikasi opsional/tambahan HMAC-SHA256 apabila MAMYUKK_ADMIN_HMAC_SECRET disetel
    // atau apabila client mengirimkan header X-Admin-Signature
    $signatureHeader = get_http_header('X-Admin-Signature');
    $timestampHeader = get_http_header('X-Admin-Timestamp');

    if ($ADMIN_HMAC_SECRET !== '' || $signatureHeader !== '') {
        $secretToUse = $ADMIN_HMAC_SECRET !== '' ? $ADMIN_HMAC_SECRET : $ADMIN_API_KEY;

        if ($timestampHeader === '' || !ctype_digit($timestampHeader)) {
            send_json_error(
                'Akses ditolak: Header X-Admin-Timestamp (Unix epoch detik) wajib disertakan untuk verifikasi signature HMAC.',
                401,
                'MISSING_TIMESTAMP'
            );
        }

        $timestamp = (int) $timestampHeader;
        if (abs(time() - $timestamp) > 300) {
            send_json_error(
                'Akses ditolak: X-Admin-Timestamp kedaluwarsa (toleransi maksimal ±300 detik).',
                403,
                'EXPIRED_TIMESTAMP'
            );
        }

        $method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
        $rawBody = (string) file_get_contents('php://input');
        $signingPayload = "{$timestamp}.{$method}.{$rawBody}";
        $expectedSignature = hash_hmac('sha256', $signingPayload, $secretToUse);

        if ($signatureHeader === '' || !hash_equals($expectedSignature, strtolower($signatureHeader))) {
            send_json_error(
                'Akses ditolak: Tanda tangan HMAC-SHA256 (X-Admin-Signature) tidak cocok.',
                403,
                'INVALID_SIGNATURE'
            );
        }
    }
}
