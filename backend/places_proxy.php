<?php
/**
 * PROXY REKOMENDASI OTOMATIS GOOGLE MAPS PLACES API (`places_proxy.php`)
 *
 * Ketika user membuka aplikasi di HP dan mengirim koordinat lokasi (`lat`, `lng`),
 * endpoint ini otomatis meminta daftar tempat makan yang SEDANG BUKA (`opennow=true`)
 * dari Google Maps sesuai jam akses (termasuk jam Mode Begadang 21:00 - 04:00).
 */

require_once __DIR__ . '/config.php';

header('Content-Type: application/json; charset=utf-8');

$lat = isset($_GET['lat']) ? (float) $_GET['lat'] : -7.4249;
$lng = isset($_GET['lng']) ? (float) $_GET['lng'] : 109.2396;
$radius = isset($_GET['radius']) ? (int) $_GET['radius'] : 2500;
$apiKey = trim((string) ($_GET['key'] ?? $GOOGLE_MAPS_API_KEY));

if ($apiKey === '') {
    echo json_encode([
        'status' => 'fallback_local_db',
        'message' => 'GOOGLE_MAPS_API_KEY belum diisi di config.php. Menampilkan rekomendasi dari database MySQL lokal.',
        'mode_begadang_aktif' => is_jam_begadang(),
        'lokasi_user' => ['lat' => $lat, 'lng' => $lng],
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

$params = http_build_query([
    'location' => "{$lat},{$lng}",
    'radius' => $radius,
    'type' => 'restaurant',
    'opennow' => 'true',
    'language' => 'id',
    'key' => $apiKey,
]);

$url = "https://maps.googleapis.com/maps/api/place/nearbysearch/json?{$params}";
$response = @file_get_contents($url);

if ($response === false) {
    http_response_code(502);
    echo json_encode([
        'status' => 'error',
        'message' => 'Gagal menghubungi Google Places API.',
    ]);
    exit;
}

echo $response;
