<?php
/**
 * PUBLIC API — DETAIL 1 WARUNG (UNTUK APLIKASI FLUTTER GUEST-FIRST)
 *
 * Endpoint:
 *   GET /backend/api/warung_detail.php?id=1
 *   GET /backend/api/warung_detail.php?id_warung=1
 */

require_once __DIR__ . '/../helpers.php';

apply_cors_headers(false);

$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
if ($method !== 'GET') {
    send_json_error('Endpoint detail warung hanya menerima metode GET.', 405, 'METHOD_NOT_ALLOWED');
}

$warungId = resolve_warung_id();
if ($warungId === null || $warungId <= 0) {
    send_json_error(
        'Parameter id (atau id_warung) wajib diisi dengan angka bulat positif.',
        400,
        'INVALID_ID'
    );
}

try {
    $pdo = get_db_connection();
    $stmt = $pdo->prepare(
        "SELECT id_warung, nama_warung, detail_kuliner
         FROM {$NAMA_TABEL}
         WHERE id_warung = :id
         LIMIT 1"
    );
    $stmt->execute([':id' => $warungId]);
    $row = $stmt->fetch();

    if (!$row) {
        send_json_error(
            "Data warung dengan id_warung={$warungId} tidak ditemukan.",
            404,
            'NOT_FOUND'
        );
    }

    send_json_success(
        map_row_to_warung($row),
        'Berhasil memuat detail warung.',
        200
    );
} catch (Throwable $e) {
    send_json_error(
        'Gagal mengambil detail warung dari database server.',
        500,
        'DATABASE_ERROR'
    );
}
