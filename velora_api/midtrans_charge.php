<?php
// ============================================================================
// Velora Skin — Merchant Backend Midtrans Snap (Praktikum 14)
// Endpoint: POST velora_api/midtrans_charge.php
// ============================================================================
// ALUR (sesuai lib/services/midtrans_service.dart):
//   1. Aplikasi Flutter memanggil endpoint ini (bukan Midtrans langsung).
//   2. Endpoint ini memakai SERVER KEY untuk meminta Snap token ke Midtrans.
//   3. Aplikasi menerima snap token lalu membuka halaman pembayaran Snap.
//
// KONTRAK REQUEST (JSON body; form-encoded juga diterima):
//   {
//     "order_id":       "VELORA-1700000000000",   // opsional; dibuatkan bila kosong
//     "gross_amount":   150000,                  // WAJIB, integer > 0 (rupiah)
//     "customer_name":  "Rizqy Akbar",           // opsional
//     "customer_email": "rizqy@mail.com",        // opsional, harus format email bila diisi
//     "item_details": [                          // opsional; bila kosong dibuat 1 item
//       { "id": "BRG001", "price": 50000, "quantity": 2, "name": "Serum ..." }
//     ]
//   }
//
// KONTRAK RESPONSE (JSON):
//   Sukses (200): {
//     "success": true, "order_id": "VELORA-...",
//     "snap_token": "<token dari Midtrans>", "token": "<token yang sama>",
//     "redirect_url": "https://app.sandbox.midtrans.com/snap/v2/vtweb/<token>",
//     "simulasi": false
//   }
//   Gagal: { "success": false, "error": "<pesan aman, tanpa data sensitif>" }
//
// ENV VAR YANG DIBUTUHKAN (lihat juga velora_api/DEPLOY.md):
//   MIDTRANS_SERVER_KEY   (WAJIB)  Server Key Midtrans dari dashboard
//                                  https://dashboard.midtrans.com/settings
//                                  (Sandbox -> "Access Keys" -> Server Key).
//                                  JANGAN taruh di aplikasi Flutter / di git.
//   MIDTRANS_IS_PRODUCTION (opsional) "1"/"true" = pakai API production
//                                  (https://app.midtrans.com). Default (kosong/
//                                  "0") = SANDBOX (https://app.sandbox.midtrans.com).
//   Cara isi di hosting (Rumahweb/cPanel): cPanel -> "Set Environment Variable"
//   (atau .htaccess: SetEnv MIDTRANS_SERVER_KEY "...") — ATAU buat file
//   midtrans_config.php di folder ini (lihat midtrans_config.php.example);
//   file itu di-ignore git (velora_api/.gitignore) dan HANYA dibaca bila ada.
//   Prioritas: env var > midtrans_config.php.
//
// KEAMANAN:
//   - Server Key TIDAK PERNAH di-echo, di-log, atau dikirim ke aplikasi.
//     Pesan error hanya "server key not configured" tanpa isi key.
//   - Endpoint ini TIDAK memakai database (tanpa include koneksi.php) supaya
//     pembayaran tidak ikut mati bila MySQL down.
//   - Tanpa Composer / tanpa dependensi baru: cURL (fallback stream context).
// ============================================================================

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Preflight CORS (Flutter web).
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function midtrans_fail(int $httpCode, string $message): void
{
    http_response_code($httpCode);
    echo json_encode(['success' => false, 'error' => $message], JSON_UNESCAPED_SLASHES);
    exit;
}

// ---------------------------------------------------------------------------
// 1. Hanya POST yang diterima.
// ---------------------------------------------------------------------------
if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    midtrans_fail(405, 'Method tidak diizinkan: gunakan POST.');
}

// ---------------------------------------------------------------------------
// 2. Baca & validasi input (JSON diutamakan, form-encoded didukung).
//    Validasi dilakukan SEBELUM cek key supaya input tidak valid selalu
//    menghasilkan 400, baik key sudah terpasang maupun belum.
// ---------------------------------------------------------------------------
$rawBody = file_get_contents('php://input');
$input = [];
if ($rawBody !== false && trim($rawBody) !== '') {
    $decoded = json_decode($rawBody, true);
    if (is_array($decoded)) {
        $input = $decoded;
    }
}
if ($input === []) {
    $input = $_POST;
}

$orderId = isset($input['order_id']) ? trim((string) $input['order_id']) : '';
if ($orderId === '') {
    $orderId = 'VELORA-' . (int) (microtime(true) * 1000);
}
// Order ID Midtrans: huruf, angka, -, _ saja, maks 50 karakter.
$orderId = preg_replace('/[^A-Za-z0-9\-_]/', '-', $orderId);
$orderId = substr($orderId, 0, 50);
if ($orderId === '') {
    $orderId = 'VELORA-' . (int) (microtime(true) * 1000);
}

$grossAmount = $input['gross_amount'] ?? null;
if (!is_numeric($grossAmount) || (int) $grossAmount <= 0) {
    midtrans_fail(400, 'gross_amount wajib diisi berupa angka lebih dari 0.');
}
$grossAmount = (int) $grossAmount;

$customerName = isset($input['customer_name']) ? trim((string) $input['customer_name']) : '';
$customerEmail = isset($input['customer_email']) ? trim((string) $input['customer_email']) : '';
if ($customerEmail !== '' && filter_var($customerEmail, FILTER_VALIDATE_EMAIL) === false) {
    midtrans_fail(400, 'customer_email tidak valid.');
}

// Item details: pakai yang dikirim aplikasi; bila tidak ada, buat 1 item
// senilai gross_amount (totalBayar di aplikasi sudah termasuk ongkir).
$itemDetails = [];
if (isset($input['item_details']) && is_array($input['item_details'])) {
    foreach ($input['item_details'] as $item) {
        if (!is_array($item)) {
            continue;
        }
        $price = $item['price'] ?? null;
        $qty = $item['quantity'] ?? 1;
        if (!is_numeric($price) || (int) $price < 0 || !is_numeric($qty) || (int) $qty <= 0) {
            midtrans_fail(400, 'item_details tidak valid: price harus angka >= 0 dan quantity > 0.');
        }
        $itemDetails[] = [
            'id' => isset($item['id']) ? (string) $item['id'] : 'ITEM',
            'price' => (int) $price,
            'quantity' => (int) $qty,
            'name' => isset($item['name']) ? (string) $item['name'] : 'Produk Velora Skin',
        ];
    }
}
if ($itemDetails === []) {
    $itemDetails[] = [
        'id' => 'VELORA-ORDER',
        'price' => $grossAmount,
        'quantity' => 1,
        'name' => 'Pembayaran Velora Skin',
    ];
}

$payload = [
    'transaction_details' => [
        'order_id' => $orderId,
        'gross_amount' => $grossAmount,
    ],
    'item_details' => $itemDetails,
];

// ---------------------------------------------------------------------------
// 3. Baca Server Key: env var dulu, lalu midtrans_config.php bila ada.
//    (File config TIDAK ada di git — lihat velora_api/.gitignore.)
// ---------------------------------------------------------------------------
$serverKey = getenv('MIDTRANS_SERVER_KEY');
if ($serverKey === false || $serverKey === '') {
    $serverKey = '';
}
if ($serverKey === '') {
    $configFile = __DIR__ . '/midtrans_config.php';
    if (is_file($configFile)) {
        // File ini boleh mendefinisikan konstanta MIDTRANS_SERVER_KEY
        // atau variabel $MIDTRANS_SERVER_KEY. Contoh: midtrans_config.php.example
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
    midtrans_fail(500, 'Midtrans server key not configured on the server.');
}

$isProduction = getenv('MIDTRANS_IS_PRODUCTION');
$isProduction = $isProduction === '1' || strtolower((string) $isProduction) === 'true';
$baseUrl = $isProduction
    ? 'https://app.midtrans.com/snap/v1/transactions'
    : 'https://app.sandbox.midtrans.com/snap/v1/transactions';

if ($customerName !== '' || $customerEmail !== '') {
    $payload['customer_details'] = array_filter([
        'first_name' => $customerName !== '' ? $customerName : null,
        'email' => $customerEmail !== '' ? $customerEmail : null,
    ]);
}

// ---------------------------------------------------------------------------
// 5. Panggil Midtrans Snap API server-side (Basic Auth: Server Key + ":").
//    Server Key TIDAK PERNAH ditulis ke log / response.
// ---------------------------------------------------------------------------
$jsonPayload = json_encode($payload, JSON_UNESCAPED_SLASHES);
$authHeader = 'Authorization: Basic ' . base64_encode($serverKey . ':');
$headers = [
    'Content-Type: application/json',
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
        CURLOPT_POST => true,
        CURLOPT_POSTFIELDS => $jsonPayload,
        CURLOPT_HTTPHEADER => $headers,
        CURLOPT_TIMEOUT => 30,
    ]);
    $responseBody = curl_exec($ch);
    $httpStatus = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);
    if ($responseBody === false) {
        error_log('Midtrans charge: cURL error (detail disembunyikan dari klien).');
        midtrans_fail(502, 'Gagal menghubungi Midtrans, coba lagi.');
    }
} else {
    // Fallback bila ekstensi cURL tidak aktif: stream context.
    $context = stream_context_create([
        'http' => [
            'method' => 'POST',
            'header' => implode("\r\n", $headers),
            'content' => $jsonPayload,
            'timeout' => 30,
            'ignore_errors' => true,
        ],
    ]);
    $responseBody = @file_get_contents($baseUrl, false, $context);
    if ($responseBody === false) {
        midtrans_fail(502, 'Gagal menghubungi Midtrans, coba lagi.');
    }
    if (isset($http_response_header[0]) && preg_match('/\s(\d{3})\s/', $http_response_header[0], $m)) {
        $httpStatus = (int) $m[1];
    }
}

// ---------------------------------------------------------------------------
// 6. Teruskan hasil ke aplikasi Flutter.
// ---------------------------------------------------------------------------
$decodedResponse = json_decode((string) $responseBody, true);
if ($httpStatus < 200 || $httpStatus >= 300 || !is_array($decodedResponse)) {
    // Teruskan pesan aman dari Midtrans bila ada; tanpa data sensitif.
    $safeMessage = 'Midtrans menolak transaksi, coba lagi.';
    if (is_array($decodedResponse)) {
        if (!empty($decodedResponse['status_message']) && is_string($decodedResponse['status_message'])) {
            $safeMessage = $decodedResponse['status_message'];
        } elseif (!empty($decodedResponse['error_messages']) && is_array($decodedResponse['error_messages'])) {
            $safeMessage = implode('; ', array_map('strval', $decodedResponse['error_messages']));
        }
    }
    // Samakan status HTTP upstream (4xx/5xx) agar aplikasi bisa membedakan.
    $forwardStatus = ($httpStatus >= 400 && $httpStatus <= 599) ? $httpStatus : 502;
    midtrans_fail($forwardStatus, $safeMessage);
}

if (empty($decodedResponse['token']) || !is_string($decodedResponse['token'])) {
    midtrans_fail(502, 'Midtrans tidak mengembalikan snap token.');
}

http_response_code(200);
echo json_encode([
    'success' => true,
    'order_id' => $orderId,
    'snap_token' => $decodedResponse['token'],
    'token' => $decodedResponse['token'],
    'redirect_url' => $decodedResponse['redirect_url'] ?? null,
    'simulasi' => false,
], JSON_UNESCAPED_SLASHES);
