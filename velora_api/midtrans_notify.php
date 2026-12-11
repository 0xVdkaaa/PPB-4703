<?php
// ============================================================================
// Velora Skin — Notifikasi (Webhook) Midtrans (Praktikum 14, perbaikan)
// Endpoint: POST velora_api/midtrans_notify.php
// ============================================================================
// MASALAH YANG DIPERBAIKI (terverifikasi live 11 Des 2026):
//   Aplikasi menandai pesanan LUNAS begitu Snap token dibuat, tanpa
//   memverifikasi hasil bayar (trust-based, tanpa webhook). Notifikasi
//   Midtrans tidak pernah diterima/dicatat di mana pun.
//
// SOLUSI:
//   Daftarkan URL endpoint ini sebagai Notification URL di dashboard
//   Midtrans (Sandbox: Settings > Notification URL). Setiap kali status
//   transaksi berubah (settlement, pending, deny, expire, cancel, ...),
//   Midtrans memanggil endpoint ini dan status order disimpan ke MySQL
//   (tabel midtrans_orders) supaya bisa dicek ulang server-side
//   (lihat midtrans_status.php).
//
// ALUR:
//   1. Terima body notifikasi (JSON diutamakan, form-encoded didukung).
//   2. VERIFIKASI signature_key = SHA512(order_id + status_code
//      + gross_amount + ServerKey) SEBELUM mempercayai status apa pun.
//      Signature tidak cocok -> 403, tanpa menyimpan apa pun.
//   3. Simpan status ke tabel midtrans_orders (buat otomatis bila belum
//      ada). Bila database tidak bisa dijangkau, tulis ke file log
//      midtrans_notify.log di folder yang sama (file log di-ignore git).
//   4. Kembalikan 200 OK untuk notifikasi valid — Midtrans butuh 200,
//      kalau tidak ia akan mengirim ulang notifikasi.
//
// KONTRAK REQUEST (body notifikasi Midtrans):
//   {
//     "order_id": "VELORA-...", "status_code": "200",
//     "gross_amount": "168000", "signature_key": "<sha512 hex>",
//     "transaction_status": "settlement", "payment_type": "credit_card",
//     ... (field lain diteruskan apa adanya ke kolom raw_payload)
//   }
//
// KONTRAK RESPONSE (JSON):
//   Valid (200):   { "success": true }
//   Signature salah (403): { "success": false, "error": "..." }
//   Bukan POST (405) / input tidak valid (400).
//
// KEAMANAN:
//   - Server Key dibaca dengan pola yang sama seperti midtrans_charge.php
//     (env var MIDTRANS_SERVER_KEY > midtrans_config.php) dan TIDAK
//     PERNAH di-echo, di-log, atau dikirim ke klien.
//   - signature_key dari notifikasi juga TIDAK ditulis ke log / DB.
//   - Input dipakai lewat prepared statement; order_id dibatasi ke
//     karakter [A-Za-z0-9-_], maks 50 karakter.
// ============================================================================

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Preflight CORS.
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function notify_fail(int $httpCode, string $message): void
{
    http_response_code($httpCode);
    echo json_encode(['success' => false, 'error' => $message], JSON_UNESCAPED_SLASHES);
    exit;
}

// ---------------------------------------------------------------------------
// 1. Hanya POST yang diterima.
// ---------------------------------------------------------------------------
if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    notify_fail(405, 'Method tidak diizinkan: gunakan POST.');
}

// ---------------------------------------------------------------------------
// 2. Baca body notifikasi (JSON diutamakan, form-encoded didukung).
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
$statusCode = isset($input['status_code']) ? trim((string) $input['status_code']) : '';
$grossAmount = isset($input['gross_amount']) ? trim((string) $input['gross_amount']) : '';
$signatureKey = isset($input['signature_key']) ? trim((string) $input['signature_key']) : '';
$transactionStatus = isset($input['transaction_status']) ? trim((string) $input['transaction_status']) : '';
$paymentType = isset($input['payment_type']) ? trim((string) $input['payment_type']) : '';

if ($orderId === '' || $statusCode === '' || $grossAmount === '' || $signatureKey === '') {
    notify_fail(400, 'Notifikasi tidak lengkap: order_id, status_code, gross_amount, dan signature_key wajib ada.');
}
$orderId = preg_replace('/[^A-Za-z0-9\-_]/', '-', $orderId);
$orderId = substr($orderId, 0, 50);
if ($orderId === '') {
    notify_fail(400, 'order_id tidak valid.');
}
// gross_amount harus angka (Midtrans mengirimnya sebagai string).
if (!is_numeric($grossAmount)) {
    notify_fail(400, 'gross_amount tidak valid.');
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
    notify_fail(500, 'Midtrans server key not configured on the server.');
}

// ---------------------------------------------------------------------------
// 4. VERIFIKASI signature SEBELUM mempercayai status apa pun.
//    Rumus resmi Midtrans: SHA512(order_id + status_code + gross_amount
//    + ServerKey). Perbandingan memakai hash_equals (aman dari timing
//    attack). Signature TIDAK PERNAH ditulis ke log / database.
// ---------------------------------------------------------------------------
$expectedSignature = hash('sha512', $orderId . $statusCode . $grossAmount . $serverKey);
// Hapus key dari memori sesegera mungkin setelah signature dihitung.
$serverKey = null;

if (!hash_equals($expectedSignature, strtolower($signatureKey))) {
    error_log('Velora midtrans_notify.php: signature tidak cocok untuk order ' . $orderId . '.');
    notify_fail(403, 'Signature tidak cocok.');
}

// ---------------------------------------------------------------------------
// 5. Simpan status ke MySQL (tabel midtrans_orders).
//    koneksi.php berhenti sendiri (die 500) bila konfigurasi DB belum
//    diatur / koneksi gagal, jadi koneksi diuji dulu dengan mysqli
//    terpisah: bila DB tidak bisa dijangkau, jatuh ke file log (langkah 6)
//    dan tetap kembalikan 200 supaya Midtrans tidak mengirim ulang.
// ---------------------------------------------------------------------------
$dbConfigOk = false;
$dbHost = getenv('DB_HOST');
$dbUser = getenv('DB_USER');
$dbPass = getenv('DB_PASS');
$dbName = getenv('DB_NAME');
// Fallback hosting: db_config.php (pola yang sama seperti koneksi.php).
if (($dbHost === false || $dbHost === '') && is_file(__DIR__ . '/db_config.php')) {
    require __DIR__ . '/db_config.php';
    $dbHost = getenv('DB_HOST');
    $dbUser = getenv('DB_USER');
    $dbPass = getenv('DB_PASS');
    $dbName = getenv('DB_NAME');
}

$savedToDb = false;
if ($dbHost !== false && $dbHost !== '' &&
    $dbUser !== false && $dbUser !== '' &&
    $dbPass !== false &&
    $dbName !== false && $dbName !== '') {
    $dbConfigOk = true;
    // Uji koneksi singkat (tanpa memakai koneksi.php yang die() saat gagal).
    mysqli_report(MYSQLI_REPORT_OFF);
    $probe = @new mysqli($dbHost, $dbUser, $dbPass, $dbName);
    if ($probe !== false && $probe->connect_errno === 0) {
        $probe->close();
        // Koneksi jalan: pakai koneksi.php (pola standar endpoint lain)
        // untuk insert/update yang sebenarnya.
        require __DIR__ . '/koneksi.php';
        $koneksi->query(
            'CREATE TABLE IF NOT EXISTS midtrans_orders (' .
            'order_id VARCHAR(50) PRIMARY KEY, ' .
            'transaction_status VARCHAR(50) NOT NULL DEFAULT \'\', ' .
            'payment_type VARCHAR(50) NOT NULL DEFAULT \'\', ' .
            'gross_amount BIGINT NOT NULL DEFAULT 0, ' .
            'raw_payload TEXT, ' .
            'updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ' .
            'ON UPDATE CURRENT_TIMESTAMP)'
        );
        // Simpan payload apa adanya, tapi BUANG signature_key (bukan
        // rahasia server, tapi tidak perlu disimpan).
        $storedPayload = $input;
        unset($storedPayload['signature_key']);
        $rawPayload = json_encode($storedPayload, JSON_UNESCAPED_SLASHES);
        $grossAmountInt = (int) $grossAmount;
        $stmt = $koneksi->prepare(
            'INSERT INTO midtrans_orders ' .
            '(order_id, transaction_status, payment_type, gross_amount, raw_payload) ' .
            'VALUES (?, ?, ?, ?, ?) ' .
            'ON DUPLICATE KEY UPDATE ' .
            'transaction_status = VALUES(transaction_status), ' .
            'payment_type = VALUES(payment_type), ' .
            'gross_amount = VALUES(gross_amount), ' .
            'raw_payload = VALUES(raw_payload)'
        );
        if ($stmt !== false) {
            $stmt->bind_param('sssis', $orderId, $transactionStatus, $paymentType, $grossAmountInt, $rawPayload);
            $savedToDb = $stmt->execute();
            $stmt->close();
            if (!$savedToDb) {
                error_log('Velora midtrans_notify.php: gagal menyimpan order ' . $orderId . ' ke database.');
            }
        } else {
            error_log('Velora midtrans_notify.php: prepare INSERT gagal.');
        }
    } else {
        error_log('Velora midtrans_notify.php: database tidak bisa dijangkau, jatuh ke file log.');
    }
}

// ---------------------------------------------------------------------------
// 6. Fallback: bila DB tidak tersimpan (config belum diatur / koneksi
//    gagal / insert gagal), tulis ke midtrans_notify.log di folder ini.
//    File log di-ignore git (velora_api/.gitignore). TIDAK PERNAH
//    menulis Server Key / signature_key ke log.
// ---------------------------------------------------------------------------
if (!$savedToDb) {
    $logLine = sprintf(
        "[%s] order_id=%s status=%s payment_type=%s gross_amount=%s db_config=%s\n",
        date('Y-m-d H:i:s'),
        $orderId,
        $transactionStatus,
        $paymentType,
        $grossAmount,
        $dbConfigOk ? 'ok' : 'belum-diatur'
    );
    @file_put_contents(__DIR__ . '/midtrans_notify.log', $logLine, FILE_APPEND | LOCK_EX);
}

// ---------------------------------------------------------------------------
// 7. Notifikasi valid -> 200 OK (Midtrans butuh 200, kalau tidak ia
//    mengirim ulang notifikasi).
// ---------------------------------------------------------------------------
http_response_code(200);
echo json_encode(['success' => true], JSON_UNESCAPED_SLASHES);
