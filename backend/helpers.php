<?php
/**
 * HELPER RESPON JSON, VALIDASI INPUT, & KONVERSI SKEMA 3 KOLOM MAMYUKK CORE
 *
 * Tabel utama: `tabel_kuliner_mamyukk`
 * Kolom wajib (3 kolom):
 * 1. `id_warung`      INT(11) AUTO_INCREMENT PRIMARY KEY
 * 2. `nama_warung`    VARCHAR(120) NOT NULL — format: "Nama Warung (Kategori)"
 * 3. `detail_kuliner` VARCHAR(255) NOT NULL — format: "Rp Min - Rp Max | Buka HH.MM - HH.MM[ (Begadang)] | Alamat"
 */

require_once __DIR__ . '/config.php';

/**
 * Mengirim response JSON sukses yang konsisten dengan HTTP status code yang sesuai.
 */
function send_json_success(
    $data,
    string $message = 'Berhasil memuat data.',
    int $statusCode = 200,
    array $extraMeta = []
): void {
    global $JUDUL_DATABASE, $NAMA_TABEL, $KOLOM_TABEL;

    http_response_code($statusCode);
    header('Content-Type: application/json; charset=utf-8');

    $meta = array_merge([
        'judul_database' => $JUDUL_DATABASE,
        'nama_tabel' => $NAMA_TABEL,
        'kolom_tabel' => $KOLOM_TABEL,
        'mode_begadang_aktif' => is_jam_begadang(),
        'waktu_server' => date('Y-m-d H:i:s'),
    ], $extraMeta);

    $response = [
        'success' => true,
        'status' => 'ok',
        'code' => $statusCode,
        'message' => $message,
        'judul_database' => $JUDUL_DATABASE,
        'nama_tabel' => $NAMA_TABEL,
        'kolom_tabel' => $KOLOM_TABEL,
        'mode_begadang_aktif' => $meta['mode_begadang_aktif'],
        'waktu_server' => date('H:i'),
        'meta' => $meta,
        'data' => $data,
    ];

    if (is_array($data) && array_keys($data) === range(0, count($data) - 1)) {
        $response['total_data'] = count($data);
        $response['meta']['total'] = count($data);
    }

    echo json_encode($response, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
    exit;
}

/**
 * Mengirim response JSON error yang konsisten tanpa membocorkan credential sensitif.
 */
function send_json_error(
    string $message,
    int $statusCode = 400,
    string $errorCode = 'BAD_REQUEST',
    array $errors = []
): void {
    global $JUDUL_DATABASE, $NAMA_TABEL, $KOLOM_TABEL;

    http_response_code($statusCode);
    header('Content-Type: application/json; charset=utf-8');

    $payload = [
        'success' => false,
        'status' => 'error',
        'code' => $statusCode,
        'error_code' => $errorCode,
        'message' => $message,
        'judul_database' => $JUDUL_DATABASE,
        'nama_tabel' => $NAMA_TABEL,
        'kolom_tabel' => $KOLOM_TABEL,
    ];

    if (!empty($errors)) {
        $payload['errors'] = $errors;
    }

    echo json_encode($payload, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
    exit;
}

/**
 * Membaca payload request baik dari JSON body maupun form-urlencoded/POST.
 */
function get_request_payload(): array {
    $raw = file_get_contents('php://input');
    if (is_string($raw) && trim($raw) !== '') {
        $decoded = json_decode($raw, true);
        if (json_last_error() === JSON_ERROR_NONE && is_array($decoded)) {
            return $decoded;
        }
        // Fallback jika body berformat query-string (PUT/PATCH x-www-form-urlencoded)
        $parsed = [];
        parse_str($raw, $parsed);
        if (!empty($parsed)) {
            return $parsed;
        }
    }
    if (!empty($_POST)) {
        return $_POST;
    }
    return [];
}

/**
 * Mengambil parameter `id_warung` dari query string, path info, atau body JSON.
 * Menerima integer positif (`12`) atau format prefiks Flutter (`db-12`).
 */
function resolve_warung_id(?array $body = null): ?int {
    $rawId = $_GET['id'] ?? $_GET['id_warung'] ?? null;

    if ($rawId === null && !empty($_SERVER['PATH_INFO'])) {
        $segments = array_values(array_filter(explode('/', trim($_SERVER['PATH_INFO'], '/'))));
        if (!empty($segments)) {
            $last = end($segments);
            if ($last !== 'warungs' && $last !== 'warungs.php') {
                $rawId = $last;
            }
        }
    }

    if ($rawId === null && is_array($body)) {
        $rawId = $body['id_warung'] ?? $body['id'] ?? null;
    }

    if ($rawId === null || $rawId === '') {
        return null;
    }

    $strId = trim((string) $rawId);
    if (stripos($strId, 'db-') === 0) {
        $strId = substr($strId, 3);
    }

    if (!ctype_digit($strId)) {
        return -1; // Menandakan format ID tidak valid
    }

    $intId = (int) $strId;
    return $intId > 0 ? $intId : -1;
}

/**
 * Menentukan slug kategori dan gambar default dari nama warung / kategori.
 */
function infer_category_info(string $namaRaw, string $kategoriExplicit = ''): array {
    $source = strtolower($kategoriExplicit !== '' ? $kategoriExplicit : $namaRaw);
    if (strpos($source, 'mie') !== false) {
        return ['slug' => 'mie_ayam', 'label' => 'Mie Ayam', 'image' => 'assets/images/food_mie_ayam.jpg'];
    }
    if (strpos($source, 'nasi goreng') !== false || strpos($source, 'nasgor') !== false) {
        return ['slug' => 'nasi_goreng', 'label' => 'Nasi Goreng', 'image' => 'assets/images/food_nasi_goreng.jpg'];
    }
    if (strpos($source, 'geprek') !== false || strpos($source, 'ayam') !== false && strpos($source, 'soto') === false && strpos($source, 'sate') === false && strpos($source, 'mie') === false) {
        return ['slug' => 'ayam_geprek', 'label' => 'Ayam Geprek', 'image' => 'assets/images/food_ayam_geprek.jpg'];
    }
    if (strpos($source, 'sate') !== false || strpos($source, 'taichan') !== false) {
        return ['slug' => 'sate', 'label' => 'Sate', 'image' => 'assets/images/food_sate.jpg'];
    }
    if (strpos($source, 'soto') !== false) {
        return ['slug' => 'soto', 'label' => 'Soto', 'image' => 'assets/images/food_soto.jpg'];
    }
    if (strpos($source, 'minum') !== false || strpos($source, 'kopi') !== false || strpos($source, 'es ') !== false) {
        return ['slug' => 'minuman', 'label' => 'Minuman', 'image' => 'assets/images/food_soto.jpg'];
    }
    if (strpos($source, 'jajan') !== false || strpos($source, 'mendoan') !== false) {
        return ['slug' => 'jajanan', 'label' => 'Jajanan', 'image' => 'assets/images/food_sate.jpg'];
    }
    if (strpos($source, 'rumah') !== false || strpos($source, 'warteg') !== false) {
        return ['slug' => 'rumahan', 'label' => 'Rumahan', 'image' => 'assets/images/food_nasi_goreng.jpg'];
    }
    return ['slug' => 'bakso', 'label' => 'Bakso', 'image' => 'assets/images/food_bakso.jpg'];
}

/**
 * Mengurai baris 3 kolom (`id_warung`, `nama_warung`, `detail_kuliner`) menjadi
 * struktur JSON lengkap untuk aplikasi Flutter dan Website Admin Console.
 */
function map_row_to_warung(array $row): array {
    $id = (int) ($row['id_warung'] ?? 0);
    $namaRaw = trim((string) ($row['nama_warung'] ?? ''));
    $detailRaw = trim((string) ($row['detail_kuliner'] ?? ''));

    // Pisahkan Nama Warung dan (Kategori) bila ada tanda kurung di akhir nama_warung
    $displayName = $namaRaw;
    $kategoriInName = '';
    if (preg_match('/^(.*?)\s*\(([^()]+)\)\s*$/u', $namaRaw, $m)) {
        $displayName = trim($m[1]);
        $kategoriInName = trim($m[2]);
    }

    // Pisahkan 3 segmen di dalam detail_kuliner: "Harga | Jam Buka | Alamat"
    $parts = array_map('trim', explode('|', $detailRaw));
    $hargaLabel = $parts[0] ?? 'Rp 10.000 - Rp 18.000';
    $jamLabel = $parts[1] ?? 'Buka 09.00 - 21.00';
    $alamatLabel = $parts[2] ?? ($parts[0] !== '' && count($parts) === 1 ? $parts[0] : 'Purwokerto');

    // Ekstrak angka harga minimum & maksimum
    $priceMin = 10000;
    $priceMax = 18000;
    if (preg_match_all('/\d+(?:\.\d{3})*/', $hargaLabel, $priceMatches) && !empty($priceMatches[0])) {
        $nums = array_map(static function (string $val): int {
            return (int) str_replace('.', '', $val);
        }, $priceMatches[0]);
        $priceMin = $nums[0] ?? 10000;
        $priceMax = $nums[1] ?? $priceMin;
        if ($priceMax < $priceMin) {
            $priceMax = $priceMin;
        }
    }

    // Ekstrak jam buka & tutup
    $openTime = '09:00';
    $closeTime = '21:00';
    if (preg_match('/(\d{1,2})[.:](\d{2})\s*-\s*(\d{1,2})[.:](\d{2})/', $jamLabel, $timeMatches)) {
        $openTime = sprintf('%02d:%02d', (int) $timeMatches[1], (int) $timeMatches[2]);
        $closeTime = sprintf('%02d:%02d', (int) $timeMatches[3], (int) $timeMatches[4]);
    }

    $isBegadang = stripos($detailRaw, 'Begadang') !== false;
    $catInfo = infer_category_info($namaRaw, $kategoriInName);

    // Koordinat deterministik area kampus Purwokerto berdasarkan id_warung
    $latOffset = (($id % 7) - 3) * 0.0021;
    $lngOffset = (($id % 5) - 2) * 0.0024;

    return [
        // 3 Kolom Asli Database (Wajib ada untuk kepatuhan skema 3 kolom)
        'id_warung' => $id,
        'nama_warung' => $namaRaw,
        'detail_kuliner' => $detailRaw,

        // Field Terstruktur untuk Flutter Guest-First App & Admin Console
        'id' => 'db-' . $id,
        'name' => $displayName !== '' ? $displayName : $namaRaw,
        'category' => $catInfo['slug'],
        'category_label' => $kategoriInName !== '' ? $kategoriInName : $catInfo['label'],
        'price_min' => $priceMin,
        'price_max' => $priceMax,
        'price_label' => $hargaLabel,
        'open_time' => $openTime,
        'close_time' => $closeTime,
        'hours_label' => $jamLabel,
        'is_begadang' => $isBegadang,
        'is_open' => true,
        'address' => $alamatLabel,
        'latitude' => round(-7.4195 + $latOffset, 5),
        'longitude' => round(109.2512 + $lngOffset, 5),
        'description' => $hargaLabel . ' · ' . $jamLabel . ' · ' . $alamatLabel,
        'image_url' => $catInfo['image'],
        'rating' => 4.7,
        'review_count' => 95 + (($id * 17) % 140),
        'student_friendly' => $priceMin <= 15000,
    ];
}

/**
 * Memformat angka Rupiah ke format "Rp 10.000".
 */
function format_rupiah_label(int $amount): string {
    return 'Rp ' . number_format(max(0, $amount), 0, ',', '.');
}

/**
 * Validasi dan kemas input (baik format 3 kolom langsung maupun field terstruktur)
 * ke dalam 2 kolom string database: `nama_warung` (<=120 char) & `detail_kuliner` (<=255 char).
 *
 * Mengembalikan array:
 * - ['ok' => true, 'nama_warung' => '...', 'detail_kuliner' => '...']
 * - ['ok' => false, 'errors' => [...]]
 */
function validate_and_pack_warung_payload(
    array $payload,
    ?array $existingRow = null,
    bool $isPartial = false
): array {
    $errors = [];
    $existingParsed = $existingRow !== null ? map_row_to_warung($existingRow) : null;

    // 1. Proses `nama_warung`
    $rawNamaWarung = isset($payload['nama_warung']) ? trim((string) $payload['nama_warung']) : null;
    $rawName = isset($payload['name']) ? trim((string) $payload['name']) : null;
    $rawKategori = isset($payload['kategori'])
        ? trim((string) $payload['kategori'])
        : (isset($payload['category_label'])
            ? trim((string) $payload['category_label'])
            : (isset($payload['category']) ? trim((string) $payload['category']) : null));

    if ($rawNamaWarung !== null && $rawNamaWarung !== '') {
        if ($rawKategori !== null && $rawKategori !== '' && strpos($rawNamaWarung, '(') === false) {
            $namaWarung = "{$rawNamaWarung} ({$rawKategori})";
        } else {
            $namaWarung = $rawNamaWarung;
        }
    } elseif ($rawName !== null && $rawName !== '') {
        $kat = $rawKategori ?: ($existingParsed['category_label'] ?? '');
        $namaWarung = ($kat !== '' && strpos($rawName, '(') === false)
            ? "{$rawName} ({$kat})"
            : $rawName;
    } elseif ($isPartial && $existingRow !== null) {
        $namaWarung = (string) $existingRow['nama_warung'];
        if ($rawKategori !== null && $rawKategori !== '') {
            $baseName = $existingParsed['name'] ?? $namaWarung;
            $namaWarung = "{$baseName} ({$rawKategori})";
        }
    } else {
        $namaWarung = '';
    }

    if ($namaWarung === '') {
        $errors['nama_warung'] = 'Field nama_warung (atau name) wajib diisi dan tidak boleh kosong.';
    } elseif (mb_strlen($namaWarung, 'UTF-8') < 3) {
        $errors['nama_warung'] = 'Field nama_warung minimal harus terdiri dari 3 karakter.';
    } elseif (mb_strlen($namaWarung, 'UTF-8') > 120) {
        $errors['nama_warung'] = 'Field nama_warung maksimal 120 karakter sesuai batas kolom VARCHAR(120).';
    }

    // 2. Proses `detail_kuliner`
    $rawDetail = isset($payload['detail_kuliner']) ? trim((string) $payload['detail_kuliner']) : null;

    $hasStructuredDetailInput = isset(
        $payload['harga_min'],
        $payload['harga_max'],
        $payload['price_min'],
        $payload['price_max'],
        $payload['harga_label'],
        $payload['price_label'],
        $payload['jam_buka'],
        $payload['jam_tutup'],
        $payload['open_time'],
        $payload['close_time'],
        $payload['begadang'],
        $payload['is_begadang'],
        $payload['alamat'],
        $payload['address']
    ) || array_intersect(
        array_keys($payload),
        [
            'harga_min', 'harga_max', 'price_min', 'price_max', 'harga_label', 'price_label',
            'jam_buka', 'jam_tutup', 'open_time', 'close_time', 'begadang', 'is_begadang',
            'alamat', 'address',
        ]
    );

    if ($rawDetail !== null && $rawDetail !== '') {
        $detailKuliner = $rawDetail;
    } elseif (!empty($hasStructuredDetailInput)) {
        // Bangun format standar 3 segmen: "Rp Min - Rp Max | Buka HH.MM - HH.MM[ (Begadang)] | Alamat"
        $hargaLabel = trim((string) ($payload['harga_label'] ?? $payload['price_label'] ?? ''));
        if ($hargaLabel === '') {
            $minVal = isset($payload['harga_min'])
                ? (int) $payload['harga_min']
                : (isset($payload['price_min'])
                    ? (int) $payload['price_min']
                    : ($existingParsed['price_min'] ?? 10000));
            $maxVal = isset($payload['harga_max'])
                ? (int) $payload['harga_max']
                : (isset($payload['price_max'])
                    ? (int) $payload['price_max']
                    : ($existingParsed['price_max'] ?? $minVal));

            if ($minVal < 0 || $maxVal < 0) {
                $errors['harga'] = 'Harga tidak boleh bernilai negatif.';
            } elseif ($maxVal < $minVal) {
                $errors['harga'] = 'harga_max tidak boleh lebih kecil dari harga_min.';
            }
            $hargaLabel = format_rupiah_label($minVal) . ' - ' . format_rupiah_label($maxVal);
        }

        $openStr = trim((string) ($payload['jam_buka'] ?? $payload['open_time'] ?? ($existingParsed['open_time'] ?? '09.00')));
        $closeStr = trim((string) ($payload['jam_tutup'] ?? $payload['close_time'] ?? ($existingParsed['close_time'] ?? '21.00')));
        $openDot = str_replace(':', '.', $openStr);
        $closeDot = str_replace(':', '.', $closeStr);

        $isBegadang = isset($payload['begadang'])
            ? filter_var($payload['begadang'], FILTER_VALIDATE_BOOLEAN)
            : (isset($payload['is_begadang'])
                ? filter_var($payload['is_begadang'], FILTER_VALIDATE_BOOLEAN)
                : ($existingParsed['is_begadang'] ?? false));

        $jamSegment = "Buka {$openDot} - {$closeDot}" . ($isBegadang ? ' (Begadang)' : '');

        $alamatStr = trim((string) ($payload['alamat'] ?? $payload['address'] ?? ($existingParsed['address'] ?? '')));
        if ($alamatStr === '') {
            $errors['alamat'] = 'Field alamat (atau detail_kuliner) wajib diisi.';
        }

        $detailKuliner = "{$hargaLabel} | {$jamSegment} | {$alamatStr}";
    } elseif ($isPartial && $existingRow !== null) {
        $detailKuliner = (string) $existingRow['detail_kuliner'];
    } else {
        $detailKuliner = '';
    }

    if ($detailKuliner === '') {
        $errors['detail_kuliner'] = 'Field detail_kuliner (atau kombinasi harga, jam buka, dan alamat) wajib diisi.';
    } elseif (mb_strlen($detailKuliner, 'UTF-8') < 5) {
        $errors['detail_kuliner'] = 'Field detail_kuliner minimal harus terdiri dari 5 karakter.';
    } elseif (mb_strlen($detailKuliner, 'UTF-8') > 255) {
        $errors['detail_kuliner'] = 'Field detail_kuliner maksimal 255 karakter sesuai batas kolom VARCHAR(255).';
    }

    if (!empty($errors)) {
        return [
            'ok' => false,
            'errors' => $errors,
        ];
    }

    return [
        'ok' => true,
        'nama_warung' => $namaWarung,
        'detail_kuliner' => $detailKuliner,
    ];
}
