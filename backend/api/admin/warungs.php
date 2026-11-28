<?php
/**
 * ADMIN CRUD API — MANAJEMEN DATA WARUNG (UNTUK WEBSITE ADMIN CONSOLE TERPISAH)
 *
 * Keamanan:
 * - Wajib melalui autentikasi Server-to-Server (`require_admin_auth()`).
 * - Hanya boleh dipanggil dari backend server Website Admin Console (Next.js Route Handler /
 *   Server Action / PHP Backend Admin), BUKAN langsung dari JavaScript browser publik.
 *
 * Operasi yang didukung pada tabel 3 kolom `tabel_kuliner_mamyukk`:
 * 1. GET    /backend/api/admin/warungs.php            -> Daftar seluruh warung
 * 2. GET    /backend/api/admin/warungs.php?id={id}    -> Detail 1 warung berdasarkan id_warung
 * 3. POST   /backend/api/admin/warungs.php            -> Tambah warung baru (201 Created)
 * 4. PUT    /backend/api/admin/warungs.php?id={id}    -> Edit penuh warung berdasarkan id_warung
 * 5. PATCH  /backend/api/admin/warungs.php?id={id}    -> Edit sebagian warung berdasarkan id_warung
 * 6. DELETE /backend/api/admin/warungs.php?id={id}    -> Hapus warung berdasarkan id_warung
 */

require_once __DIR__ . '/../../auth_admin.php';

apply_cors_headers(true);
require_admin_auth();

$payload = get_request_payload();

// Dukung method asli maupun X-HTTP-Method-Override (berguna pada shared hosting cPanel/Hokas)
$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
$overrideHeader = get_http_header('X-HTTP-Method-Override');
if ($method === 'POST' && $overrideHeader !== '') {
    $method = strtoupper($overrideHeader);
} elseif ($method === 'POST' && isset($payload['_method']) && is_string($payload['_method'])) {
    $method = strtoupper(trim($payload['_method']));
}

try {
    $pdo = get_db_connection();

    // ========================================================================
    // 1 & 2. GET LIST WARUNG / GET DETAIL WARUNG
    // ========================================================================
    if ($method === 'GET') {
        $warungId = resolve_warung_id();

        // Jika id_warung diberikan -> GET Detail Warung
        if ($warungId !== null) {
            if ($warungId <= 0) {
                send_json_error(
                    'Parameter id_warung tidak valid. Gunakan angka bulat positif.',
                    400,
                    'INVALID_ID'
                );
            }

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
                    "Warung dengan id_warung={$warungId} tidak ditemukan.",
                    404,
                    'NOT_FOUND'
                );
            }

            send_json_success(
                map_row_to_warung($row),
                'Detail warung berhasil dimuat.',
                200
            );
        }

        // Jika tanpa id_warung -> GET List Warung (dengan filter pencarian opsional)
        $search = trim((string) ($_GET['q'] ?? $_GET['search'] ?? ''));
        $begadangOnly = isset($_GET['begadang']) && in_array((string) $_GET['begadang'], ['1', 'true'], true);

        $conditions = [];
        $params = [];

        if ($search !== '') {
            $conditions[] = '(nama_warung LIKE :q1 OR detail_kuliner LIKE :q2)';
            $params[':q1'] = '%' . $search . '%';
            $params[':q2'] = '%' . $search . '%';
        }

        if ($begadangOnly) {
            $conditions[] = 'detail_kuliner LIKE :begadang';
            $params[':begadang'] = '%Begadang%';
        }

        $whereClause = !empty($conditions) ? ('WHERE ' . implode(' AND ', $conditions)) : '';
        $sql = "SELECT id_warung, nama_warung, detail_kuliner
                FROM {$NAMA_TABEL}
                {$whereClause}
                ORDER BY id_warung ASC";

        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $rows = $stmt->fetchAll();

        $mapped = array_map('map_row_to_warung', $rows);
        send_json_success(
            $mapped,
            'Daftar warung (Admin) berhasil dimuat.',
            200
        );
    }

    // ========================================================================
    // 3. POST — TAMBAH WARUNG BARU
    // ========================================================================
    if ($method === 'POST') {
        $validation = validate_and_pack_warung_payload($payload, null, false);
        if (!$validation['ok']) {
            send_json_error(
                'Validasi data warung gagal. Periksa kembali field yang dikirim.',
                422,
                'VALIDATION_ERROR',
                $validation['errors']
            );
        }

        $stmt = $pdo->prepare(
            "INSERT INTO {$NAMA_TABEL} (nama_warung, detail_kuliner)
             VALUES (:nama, :detail)"
        );
        $stmt->execute([
            ':nama' => $validation['nama_warung'],
            ':detail' => $validation['detail_kuliner'],
        ]);

        $newId = (int) $pdo->lastInsertId();
        $createdRow = [
            'id_warung' => $newId,
            'nama_warung' => $validation['nama_warung'],
            'detail_kuliner' => $validation['detail_kuliner'],
        ];

        send_json_success(
            map_row_to_warung($createdRow),
            'Data warung baru berhasil ditambahkan.',
            201
        );
    }

    // ========================================================================
    // 4 & 5. PUT / PATCH — EDIT DATA WARUNG
    // ========================================================================
    if ($method === 'PUT' || $method === 'PATCH') {
        $warungId = resolve_warung_id($payload);
        if ($warungId === null || $warungId <= 0) {
            send_json_error(
                'Parameter id_warung wajib disertakan (melalui query ?id= atau body JSON) dengan angka bulat positif.',
                400,
                'INVALID_ID'
            );
        }

        // Pastikan baris warung ada terlebih dahulu
        $findStmt = $pdo->prepare(
            "SELECT id_warung, nama_warung, detail_kuliner
             FROM {$NAMA_TABEL}
             WHERE id_warung = :id
             LIMIT 1"
        );
        $findStmt->execute([':id' => $warungId]);
        $existingRow = $findStmt->fetch();

        if (!$existingRow) {
            send_json_error(
                "Warung dengan id_warung={$warungId} tidak ditemukan.",
                404,
                'NOT_FOUND'
            );
        }

        $isPartial = ($method === 'PATCH');
        $validation = validate_and_pack_warung_payload($payload, $existingRow, $isPartial);
        if (!$validation['ok']) {
            send_json_error(
                'Validasi pembaruan data warung gagal.',
                422,
                'VALIDATION_ERROR',
                $validation['errors']
            );
        }

        $updateStmt = $pdo->prepare(
            "UPDATE {$NAMA_TABEL}
             SET nama_warung = :nama,
                 detail_kuliner = :detail
             WHERE id_warung = :id"
        );
        $updateStmt->execute([
            ':nama' => $validation['nama_warung'],
            ':detail' => $validation['detail_kuliner'],
            ':id' => $warungId,
        ]);

        $updatedRow = [
            'id_warung' => $warungId,
            'nama_warung' => $validation['nama_warung'],
            'detail_kuliner' => $validation['detail_kuliner'],
        ];

        send_json_success(
            map_row_to_warung($updatedRow),
            'Data warung berhasil diperbarui.',
            200
        );
    }

    // ========================================================================
    // 6. DELETE — HAPUS WARUNG
    // ========================================================================
    if ($method === 'DELETE') {
        $warungId = resolve_warung_id($payload);
        if ($warungId === null || $warungId <= 0) {
            send_json_error(
                'Parameter id_warung wajib disertakan untuk menghapus data warung.',
                400,
                'INVALID_ID'
            );
        }

        $findStmt = $pdo->prepare(
            "SELECT id_warung, nama_warung, detail_kuliner
             FROM {$NAMA_TABEL}
             WHERE id_warung = :id
             LIMIT 1"
        );
        $findStmt->execute([':id' => $warungId]);
        $existingRow = $findStmt->fetch();

        if (!$existingRow) {
            send_json_error(
                "Warung dengan id_warung={$warungId} tidak ditemukan.",
                404,
                'NOT_FOUND'
            );
        }

        $deleteStmt = $pdo->prepare(
            "DELETE FROM {$NAMA_TABEL} WHERE id_warung = :id"
        );
        $deleteStmt->execute([':id' => $warungId]);

        send_json_success(
            [
                'deleted' => true,
                'id_warung' => $warungId,
                'deleted_record' => map_row_to_warung($existingRow),
            ],
            "Data warung dengan id_warung={$warungId} berhasil dihapus.",
            200
        );
    }

    send_json_error(
        "Metode HTTP {$method} tidak didukung pada endpoint ini.",
        405,
        'METHOD_NOT_ALLOWED'
    );
} catch (Throwable $e) {
    send_json_error(
        'Terjadi kesalahan internal saat memproses transaksi database Admin.',
        500,
        'DATABASE_ERROR'
    );
}
