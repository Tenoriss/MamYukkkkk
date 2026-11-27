<?php
/**
 * PROGRAM DATABASE TAMPIL DATA — MAMYUKK (XAMPP & HOSTING HOKAS)
 *
 * Memenuhi seluruh ketentuan projek dosen:
 * - 1 Database: db_mamyukk_kuliner
 * - 1 Tabel = 3 Kolom: tabel_kuliner_mamyukk (id_warung, nama_warung, detail_kuliner)
 * - Judul di tampilan disesuaikan dengan judul database ($JUDUL_DATABASE)
 * - Mendukung output JSON (?format=json) untuk APK Flutter di HP
 * - Mendukung tampilan mobile Claymorphism langsung di HP + Mode Begadang otomatis (21:00-04:00)
 */

require_once __DIR__ . '/config.php';

$error_db = null;
$rows = [];
$filter_begadang = isset($_GET['begadang']) && $_GET['begadang'] === '1';

try {
    $pdo = get_db_connection();
    if ($filter_begadang) {
        $stmt = $pdo->prepare(
            "SELECT id_warung, nama_warung, detail_kuliner
             FROM {$NAMA_TABEL}
             WHERE detail_kuliner LIKE :kw
             ORDER BY id_warung ASC"
        );
        $stmt->execute([':kw' => '%Begadang%']);
    } else {
        $stmt = $pdo->query(
            "SELECT id_warung, nama_warung, detail_kuliner
             FROM {$NAMA_TABEL}
             ORDER BY id_warung ASC"
        );
    }
    $rows = $stmt->fetchAll();
} catch (Throwable $e) {
    $error_db = $e->getMessage();
}

/**
 * Mengurai kolom ke-3 (`detail_kuliner`) agar juga kompatibel penuh dengan
 * model `Warung` pada aplikasi Flutter Mamyukk di HP.
 */
function map_row_to_warung(array $row): array {
    $id = (int) ($row['id_warung'] ?? 0);
    $namaRaw = (string) ($row['nama_warung'] ?? '');
    $detailRaw = (string) ($row['detail_kuliner'] ?? '');

    $parts = array_map('trim', explode('|', $detailRaw));
    $hargaLabel = $parts[0] ?? 'Rp 10.000';
    $jamLabel = $parts[1] ?? 'Buka 09.00 - 21.00';
    $alamatLabel = $parts[2] ?? 'Purwokerto';

    $isBegadang = stripos($detailRaw, 'Begadang') !== false;
    return [
        // 3 Kolom utama sesuai ketentuan dosen
        'id_warung' => $id,
        'nama_warung' => $namaRaw,
        'detail_kuliner' => $detailRaw,
        // Field kompatibilitas untuk aplikasi Flutter Mamyukk
        'id' => 'db-' . $id,
        'name' => $namaRaw,
        'address' => $alamatLabel,
        'latitude' => -7.4249,
        'longitude' => 109.2396,
        'category' => 'bakso',
        'price_min' => 10000,
        'price_max' => 18000,
        'description' => $hargaLabel . ' · ' . $jamLabel,
        'image_url' => 'assets/images/food_bakso.jpg',
        'open_time' => $isBegadang ? '17:00' : '09:00',
        'close_time' => $isBegadang ? '02:00' : '21:00',
        'rating' => 4.7,
        'review_count' => 120,
        'student_friendly' => true,
    ];
}

$mapped = array_map('map_row_to_warung', $rows);
$wantsJson = (isset($_GET['format']) && $_GET['format'] === 'json') ||
    (isset($_SERVER['HTTP_ACCEPT']) && strpos($_SERVER['HTTP_ACCEPT'], 'application/json') !== false);

if ($wantsJson) {
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode([
        'status' => $error_db === null ? 'ok' : 'error',
        'judul_database' => $JUDUL_DATABASE,
        'nama_tabel' => $NAMA_TABEL,
        'kolom_tabel' => ['id_warung', 'nama_warung', 'detail_kuliner'],
        'mode_begadang_aktif' => is_jam_begadang(),
        'waktu_server' => date('H:i'),
        'total_data' => count($mapped),
        'error' => $error_db,
        'data' => $mapped,
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
    exit;
}

$isNight = isset($_GET['mode']) ? ($_GET['mode'] === 'begadang') : is_jam_begadang();
?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title><?= htmlspecialchars($JUDUL_DATABASE) ?> — Mamyukk</title>
  <style>
    :root {
      --primary: #FF784F;
      --primary-dark: #E85F35;
      --bg: <?= $isNight ? '#231A16' : '#FFF4E8' ?>;
      --card: <?= $isNight ? '#312520' : '#FFFFFF' ?>;
      --text: <?= $isNight ? '#FFF4E8' : '#46352D' ?>;
      --subtext: <?= $isNight ? '#D7C3B5' : '#6B5A50' ?>;
      --badge-bg: <?= $isNight ? '#47362E' : '#FFF0E6' ?>;
      --badge-fg: <?= $isNight ? '#FFE08A' : '#E85F35' ?>;
      --shadow: <?= $isNight ? 'rgba(8, 5, 3, 0.56)' : 'rgba(107, 74, 52, 0.16)' ?>;
      --highlight: <?= $isNight ? 'rgba(255, 238, 224, 0.10)' : 'rgba(255, 255, 255, 0.85)' ?>;
    }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
      background: var(--bg);
      color: var(--text);
      display: flex;
      justify-content: center;
      min-height: 100vh;
    }
    .mobile-shell {
      width: 100%;
      max-width: 420px;
      padding: 20px 18px 40px;
    }
    .clay-card {
      background: var(--card);
      border-radius: 24px;
      padding: 16px;
      margin-bottom: 14px;
      box-shadow:
        0 8px 18px -2px var(--shadow),
        -2px -2px 6px var(--highlight),
        inset 1.5px 2px 4px var(--highlight);
    }
    .clay-badge {
      display: inline-block;
      padding: 5px 11px;
      border-radius: 999px;
      font-size: 11px;
      font-weight: 700;
      background: var(--badge-bg);
      color: var(--badge-fg);
    }
    .clay-btn {
      display: inline-block;
      border: none;
      text-decoration: none;
      cursor: pointer;
      padding: 10px 16px;
      border-radius: 999px;
      font-weight: 700;
      font-size: 12.5px;
      background: linear-gradient(145deg, #FF9672 0%, var(--primary) 65%, var(--primary-dark) 100%);
      color: #FFFFFF;
      box-shadow: 0 6px 14px -2px var(--shadow);
    }
    h1 { font-size: 22px; margin: 8px 0 4px; letter-spacing: -0.5px; }
    p { margin: 4px 0; color: var(--subtext); font-size: 13px; line-height: 1.45; }
    .col-tag { font-size: 10.5px; font-weight: 700; opacity: 0.75; text-transform: uppercase; }
  </style>
</head>
<body>
  <div class="mobile-shell">
    <div class="clay-card">
      <span class="clay-badge">
        <?= $isNight ? '🌙 MODE BEGADANG (21.00–04.00)' : '☀️ DATABASE AKTIF' ?>
      </span>
      <!-- Judul di tampilan disesuaikan dengan judul database -->
      <h1><?= htmlspecialchars($JUDUL_DATABASE) ?></h1>
      <p><?= htmlspecialchars($SUBJUDUL_TAMPILAN) ?></p>
      <p style="font-size:11.5px; margin-top:6px;">
        Tabel: <strong><?= htmlspecialchars($NAMA_TABEL) ?></strong> ·
        3 Kolom: <code>id_warung</code>, <code>nama_warung</code>, <code>detail_kuliner</code>
      </p>
      <div style="display:flex; gap:8px; flex-wrap:wrap; margin-top:12px;">
        <a class="clay-btn" href="?begadang=<?= $filter_begadang ? '0' : '1' ?>">
          <?= $filter_begadang ? 'Tampilkan Semua Jam' : 'Filter Warung Begadang (21:00–04:00)' ?>
        </a>
        <a class="clay-btn" style="background:#5CA673;" href="?format=json">Lihat Output JSON API</a>
      </div>
    </div>

    <?php if ($error_db !== null): ?>
      <div class="clay-card" style="border:2px solid #D9533B;">
        <strong>Koneksi Database Belum Aktif:</strong>
        <p><?= htmlspecialchars($error_db) ?></p>
        <p>Pastikan MySQL di XAMPP sudah di-Start dan file <code>database_3_kolom.sql</code> sudah di-import ke phpMyAdmin.</p>
      </div>
    <?php endif; ?>

    <?php foreach ($rows as $r): ?>
      <div class="clay-card">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
          <span class="clay-badge">Kolom 1 (id_warung): #<?= (int) $r['id_warung'] ?></span>
          <?php if (stripos($r['detail_kuliner'], 'Begadang') !== false): ?>
            <span class="clay-badge">🌙 Buka Malam</span>
          <?php endif; ?>
        </div>
        <div class="col-tag">Kolom 2 · nama_warung</div>
        <h2 style="font-size:16.5px; margin:2px 0 8px;"><?= htmlspecialchars($r['nama_warung']) ?></h2>
        <div class="col-tag">Kolom 3 · detail_kuliner</div>
        <p style="margin-top:2px; font-weight:600;"><?= htmlspecialchars($r['detail_kuliner']) ?></p>
      </div>
    <?php endforeach; ?>
  </div>
</body>
</html>
