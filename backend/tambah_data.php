<?php
/**
 * ENDPOINT TAMBAH DATA KE TABEL 3 KOLOM (`tabel_kuliner_mamyukk`)
 *
 * Sesuai arsitektur Mamyukk Core:
 * Penambahan data warung hanya diizinkan untuk Administrator yang terautentikasi
 * melalui token Server-to-Server (`X-Admin-Api-Key` / `Authorization: Bearer`).
 * Endpoint utama Admin CRUD berada di `backend/api/admin/warungs.php`.
 */

require_once __DIR__ . '/auth_admin.php';

apply_cors_headers(true);
require_admin_auth();

if (strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'POST') {
    send_json_error(
        'Gunakan metode POST untuk menambah data warung.',
        405,
        'METHOD_NOT_ALLOWED'
    );
}

$payload = get_request_payload();
$validation = validate_and_pack_warung_payload($payload, null, false);

if (!$validation['ok']) {
    send_json_error(
        'Validasi data warung gagal.',
        422,
        'VALIDATION_ERROR',
        $validation['errors']
    );
}

try {
    $pdo = get_db_connection();
    $stmt = $pdo->prepare(
        "INSERT INTO {$NAMA_TABEL} (nama_warung, detail_kuliner) VALUES (:nama, :detail)"
    );
    $stmt->execute([
        ':nama' => $validation['nama_warung'],
        ':detail' => $validation['detail_kuliner'],
    ]);
    $newId = (int) $pdo->lastInsertId();

    send_json_success(
        map_row_to_warung([
            'id_warung' => $newId,
            'nama_warung' => $validation['nama_warung'],
            'detail_kuliner' => $validation['detail_kuliner'],
        ]),
        'Data warung baru berhasil ditambahkan.',
        201
    );
} catch (Throwable $e) {
    send_json_error(
        'Terjadi kesalahan saat menyimpan data warung ke database.',
        500,
        'DATABASE_ERROR'
    );
}
