<?php
/**
 * ENDPOINT TAMBAH DATA KE TABEL 3 KOLOM (`tabel_kuliner_mamyukk`)
 * Menerima POST (`nama_warung`, `detail_kuliner`) dari form aplikasi HP atau web.
 */

require_once __DIR__ . '/config.php';

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode([
        'status' => 'error',
        'message' => 'Gunakan metode POST untuk menambah data warung.',
    ]);
    exit;
}

$raw = file_get_contents('php://input');
$json = json_decode($raw ?: '', true);

$namaWarung = trim((string) ($_POST['nama_warung'] ?? $json['nama_warung'] ?? $json['name'] ?? ''));
$detailKuliner = trim((string) ($_POST['detail_kuliner'] ?? $json['detail_kuliner'] ?? $json['address'] ?? ''));

if ($namaWarung === '' || $detailKuliner === '') {
    http_response_code(400);
    echo json_encode([
        'status' => 'error',
        'message' => 'Kolom nama_warung dan detail_kuliner wajib diisi.',
    ]);
    exit;
}

try {
    $pdo = get_db_connection();
    $stmt = $pdo->prepare(
        "INSERT INTO {$NAMA_TABEL} (nama_warung, detail_kuliner) VALUES (:nama, :detail)"
    );
    $stmt->execute([
        ':nama' => $namaWarung,
        ':detail' => $detailKuliner,
    ]);
    $newId = (int) $pdo->lastInsertId();

    echo json_encode([
        'status' => 'ok',
        'judul_database' => $JUDUL_DATABASE,
        'data' => [
            'id_warung' => $newId,
            'nama_warung' => $namaWarung,
            'detail_kuliner' => $detailKuliner,
        ],
    ], JSON_UNESCAPED_UNICODE);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => $e->getMessage(),
    ]);
}
