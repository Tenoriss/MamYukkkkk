<?php
/**
 * PUBLIC API — DAFTAR & PENCARIAN WARUNG (UNTUK APLIKASI FLUTTER GUEST-FIRST)
 *
 * Endpoint:
 *   GET /backend/api/warungs.php
 *   GET /backend/api/warungs.php?q=bakso
 *   GET /backend/api/warungs.php?begadang=1
 *   GET /backend/api/warungs.php?category=mie_ayam
 *   GET /backend/api/warungs.php?id=1   (opsional mengambil detail 1 warung)
 */

require_once __DIR__ . '/../helpers.php';

apply_cors_headers(false);

$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
if ($method !== 'GET') {
    send_json_error(
        'Endpoint publik ini hanya menerima metode GET. Untuk tambah/edit/hapus warung, gunakan Admin API.',
        405,
        'METHOD_NOT_ALLOWED'
    );
}

try {
    $pdo = get_db_connection();

    // Jika parameter id / id_warung disertakan, kembalikan detail 1 warung
    $warungId = resolve_warung_id();
    if ($warungId !== null) {
        if ($warungId <= 0) {
            send_json_error('Parameter id_warung harus berupa angka bulat positif.', 400, 'INVALID_ID');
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
            send_json_error("Data warung dengan id_warung={$warungId} tidak ditemukan.", 404, 'NOT_FOUND');
        }

        send_json_success(
            map_row_to_warung($row),
            'Berhasil memuat detail warung.',
            200
        );
    }

    // Filter pencarian & Mode Begadang menggunakan PDO Prepared Statements
    $search = trim((string) ($_GET['q'] ?? $_GET['search'] ?? ''));
    $category = trim((string) ($_GET['category'] ?? $_GET['kategori'] ?? ''));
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

    if ($category !== '' && strtolower($category) !== 'all') {
        $catFilter = strtolower($category);
        $mapped = array_values(array_filter($mapped, static function (array $item) use ($catFilter): bool {
            return strtolower($item['category']) === $catFilter
                || stripos($item['category_label'], $catFilter) !== false;
        }));
    }

    send_json_success(
        $mapped,
        'Berhasil memuat daftar warung Mamyukk.',
        200,
        [
            'filters' => [
                'q' => $search !== '' ? $search : null,
                'category' => $category !== '' ? $category : null,
                'begadang' => $begadangOnly,
            ],
        ]
    );
} catch (Throwable $e) {
    send_json_error(
        'Gagal mengambil data warung dari database server.',
        500,
        'DATABASE_ERROR'
    );
}
