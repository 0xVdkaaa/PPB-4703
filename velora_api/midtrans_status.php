<?php
// ============================================================================
// Velora Skin — Cek Status Transaksi Midtrans (Praktikum 14, perbaikan)
// Endpoint: GET velora_api/midtrans_status.php?order_id=VELORA-...
// ============================================================================
// MASALAH YANG DIPERBAIKI (terverifikasi live 11 Des 2026):
//   Aplikasi menandai pesanan LUNAS begitu Snap token dibuat, tanpa
//   memverifikasi hasil bayar (trust-based, tanpa webhook). Endpoint ini
//   memberi aplikasi cara mengecek status yang sebenarnya langsung ke
//   Midtrans — server-side, memakai Server Key — setelah pengguna
//   kembali dari halaman pembayaran Snap.
//
// ALUR:
//   1. Aplikasi memanggil endpoint ini dengan order_id (GET).
//   2. Endpoint ini memanggil Midtrans Status API server-side:
//      GET https://api.sandbox.midtrans.com/v2/{order_id}/status
//      dengan HTTP Basic Auth (Server Key sebagai username, password
//      kosong), timeout 10 detik.
//   3. Aplikasi menerima transaction_status apa adanya ("settlement" /
//      "capture" = benar-benar dibayar; "pending" = belum dibayar;
//      "deny" / "expire" / "cancel" = gagal/batal) dan memutuskan
//      sendiri kapan menampilkan LUNAS dan kapan mengurangi stok.
//
// KONTRAK REQUEST:
//   GET ?order_id=VELORA-1700000000000   (WAJIB)
//
// KONTRAK RESPONSE (JSON):
//   Sukses (200): {
//     "success": true, "order_id": "VELORA-...",
//     "transaction_status": "settlement", "payment_type": "credit_card",
//     "gross_amount": "168000"
//   }
//   Gagal: { "success": false, "error": "<pesan aman, tanpa data sensitif>" }
//   Bila order belum ada di Midtrans (mis. token dibuat tapi belum ada
//   transaksi), Midtrans balas 404 -> endpoint ini balas 404 dengan
//   { "success": false, "error": "Order tidak ditemukan di Midtrans." }.
//
// ENV VAR YANG DIBUTUHKAN (pola yang sama seperti midtrans_charge.php):
//   MIDTRANS_SERVER_KEY   (WAJIB)  Server Key Midtrans dari dashboard.
//   MIDTRANS_IS_PRODUCTION (opsional) "1"/"true" = pakai API production
//                                  (https://api.midtrans.com). Default =
//                                  SANDBOX (https://api.sandbox.midtrans.com).
//   Cara isi: env var hosting / midtrans_config.php (di-ignore git).
//
// KEAMANAN:
//   - Server Key TIDAK PERNAH di-echo, di-log, atau dikirim ke aplikasi.
//     Pesan error hanya "server key not configured" tanpa isi key.
//   - Endpoint ini TIDAK memakai database (tanpa include koneksi.php).
//   - Tanpa Composer / tanpa dependensi baru: cURL (fallback stream context).
// ============================================================================

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Preflight CORS (Flutter web).
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function status_fail(int $httpCode, string $message): void
{
    http_response_code($httpCode);
    echo json_encode(['success' => false, 'error' => $message], JSON_UNESCAPED_SLASHES);
    exit;
}

// ---------------------------------------------------------------------------
// 1. Hanya GET yang diterima.
// ---------------------------------------------------------------------------
if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'GET') {
    status_fail(405, 'Method tidak diizinkan: gunakan GET.');
}

// ---------------------------------------------------------------------------
// 2. Baca & validasi order_id.
// ---------------------------------------------------------------------------
$orderId = isset($_GET['order_id']) ? trim((string) $_GET['order_id']) : '';
if ($orderId === '') {
    status_fail(400, 'order_id wajib diisi.');
}
$orderId = preg_replace('/[^A-Za-z0-9\-_]/', '-', $orderId);
$orderId = substr($orderId, 0, 50);
if ($orderId === '') {
    status_fail(400, 'order_id tidak valid.');
}

// ---------------------------------------------------------------------------
// 3. Baca Server Key: env var dulu, lalu midtrans_config.php bila ada.
//    (Pola yang sama seperti midtrans_charge.php.)
// ---------------------------------------------------------------------------
$serverKey = getenv('MIDTRANS_SERVER_KEY');
if ($serverKey === false || $serverKey === '') {
    $serverKey = '';
}
if ($serverKey === '') {
    $configFile = __DIR__ . '/midtrans_config.php';
    if (is_file($configFile)) {
        include $configFile;
        if (defined('MIDTRANS_SERVER_KEY') && MIDTRANS_SERVER_KEY !== '') {
            $serverKey = MIDTRANS_SERVER_KEY;
        } elseif (isset($MIDTRANS_SERVER_KEY) && is_string($MIDTRANS_SERVER_KEY) && $MIDTRANS_SERVER_KEY !== '') {
            $serverKey = $MIDTRANS_SERVER_KEY;
        }
    }
}
if ($serverKey === '') {
    // Pesan sengaja generik: jangan bocorkan apakah key kosong / salah / dll.
    status_fail(500, 'Midtrans server key not configured on the server.');
}

$isProduction = getenv('MIDTRANS_IS_PRODUCTION');
$isProduction = $isProduction === '1' || strtolower((string) $isProduction) === 'true';
$baseUrl = $isProduction
    ? 'https://api.midtrans.com/v2/' . rawurlencode($orderId) . '/status'
    : 'https://api.sandbox.midtrans.com/v2/' . rawurlencode($orderId) . '/status';

// ---------------------------------------------------------------------------
// 4. Panggil Midtrans Status API server-side (Basic Auth: Server Key + ":").
//    Server Key TIDAK PERNAH ditulis ke log / response.
// ---------------------------------------------------------------------------
$authHeader = 'Authorization: Basic ' . base64_encode($serverKey . ':');
$headers = [
    'Accept: application/json',
    $authHeader,
];
// Hapus key dari memori sesegera mungkin setelah header dibuat.
$serverKey = null;

$httpStatus = 0;
$responseBody = false;

if (function_exists('curl_init')) {
    $ch = curl_init($baseUrl);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_HTTPGET => true,
        CURLOPT_HTTPHEADER => $headers,
        CURLOPT_TIMEOUT => 10,
        CURLOPT_CONNECTTIMEOUT => 5,
    ]);
    $responseBody = curl_exec($ch);
    $httpStatus = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);
    if ($responseBody === false) {
        error_log('Midtrans status: cURL error (detail disembunyikan dari klien).');
        status_fail(502, 'Gagal menghubungi Midtrans, coba lagi.');
    }
} else {
    // Fallback bila ekstensi cURL tidak aktif: stream context.
    $context = stream_context_create([
        'http' => [
            'method' => 'GET',
            'header' => implode("\r\n", $headers),
            'timeout' => 10,
            'ignore_errors' => true,
        ],
    ]);
    $responseBody = @file_get_contents($baseUrl, false, $context);
    if ($responseBody === false) {
        status_fail(502, 'Gagal menghubungi Midtrans, coba lagi.');
    }
    if (isset($http_response_header[0]) && preg_match('/\s(\d{3})\s/', $http_response_header[0], $m)) {
        $httpStatus = (int) $m[1];
    }
}

// ---------------------------------------------------------------------------
// 5. Teruskan hasil ke aplikasi Flutter.
// ---------------------------------------------------------------------------
$decodedResponse = json_decode((string) $responseBody, true);
if ($httpStatus === 404) {
    status_fail(404, 'Order tidak ditemukan di Midtrans.');
}
if ($httpStatus < 200 || $httpStatus >= 300 || !is_array($decodedResponse)) {
    // Teruskan pesan aman dari Midtrans bila ada; tanpa data sensitif.
    $safeMessage = 'Gagal memeriksa status pembayaran di Midtrans, coba lagi.';
    if (is_array($decodedResponse) && !empty($decodedResponse['status_message']) && is_string($decodedResponse['status_message'])) {
        $safeMessage = $decodedResponse['status_message'];
    }
    $forwardStatus = ($httpStatus >= 400 && $httpStatus <= 599) ? $httpStatus : 502;
    status_fail($forwardStatus, $safeMessage);
}

http_response_code(200);
echo json_encode([
    'success' => true,
    'order_id' => $decodedResponse['order_id'] ?? $orderId,
    'transaction_status' => $decodedResponse['transaction_status'] ?? null,
    'payment_type' => $decodedResponse['payment_type'] ?? null,
    'gross_amount' => $decodedResponse['gross_amount'] ?? null,
], JSON_UNESCAPED_SLASHES);
