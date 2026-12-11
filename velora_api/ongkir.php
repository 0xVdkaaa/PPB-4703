<?php
// ============================================================================
// Velora Skin — Proxy Ongkir RajaOngkir (Praktikum 13, perbaikan Fase 2)
// Endpoint: POST velora_api/ongkir.php
// ============================================================================
// MASALAH YANG DIPERBAIKI (terverifikasi live 11 Des 2026):
//   Aplikasi memanggil endpoint LEGACY api.rajaongkir.com/starter/cost
//   LANGSUNG dari browser dengan API key baru dari Komerce — panggilan itu
//   tidak pernah kembali (kemungkinan key ditolak / tidak ada CORS), dan
//   karena tidak ada try/catch/timeout, tombol "Cek Ongkir" menggantung
//   selamanya (spinner tidak selesai, tanpa opsi, tanpa error).
//
// SOLUSI (pola yang sama seperti midtrans_charge.php):
//   API key RajaOngkir HANYA disimpan di server (env var / file config)
//   dan dipakai server-side oleh endpoint ini. Aplikasi Flutter memanggil
//   endpoint ini (bukan RajaOngkir langsung) dan tidak pernah menerima key.
//
// ALUR:
//   1. Aplikasi mengirim JSON {destination, weight, courier?}.
//   2. Endpoint ini mencari ID sub-district asal ("Semarang Tengah") dan
//      tujuan (nama kota) lewat Komerce API v1 domestic-destination.
//   3. Endpoint ini menghitung ongkir lewat Komerce API v1 domestic-cost.
//   4. Aplikasi menerima daftar opsi {kurir, layanan, biaya, estimasi}.
//
// KONTRAK REQUEST (JSON body; form-encoded juga diterima):
//   {
//     "destination": "Jakarta Pusat",  // WAJIB, nama kota tujuan (string)
//     "weight":      400,              // WAJIB, berat paket dalam gram (> 0)
//     "courier":     "jne:jnt"         // opsional; default "jne:jnt:sicepat"
//   }
//
// KONTRAK RESPONSE (JSON):
//   Sukses (200): {
//     "success": true,
//     "options": [
//       { "kurir": "JNE", "layanan": "REG", "biaya": 10000,
//         "estimasi": "2-3 hari" }
//     ]
//   }
//   Gagal: { "success": false, "error": "<pesan aman, tanpa data sensitif>" }
//
// ENV VAR YANG DIBUTUHKAN:
//   RAJAONGKIR_KEY  (WAJIB)  API key Shipping Cost RajaOngkir (Komerce)
//                            dari dashboard https://collaborator.komerce.id/
//                            (Developer > API Key). JANGAN taruh di aplikasi
//                            Flutter / di git.
//   Cara isi di hosting (Rumahweb/cPanel): cPanel -> "Set Environment
//   Variable" (atau .htaccess: SetEnv RAJAONGKIR_KEY "...") — ATAU buat
//   file ongkir_config.php di folder ini (lihat ongkir_config.php.example);
//   file itu di-ignore git (velora_api/.gitignore) dan HANYA dibaca bila
//   ada. CATATAN: di hosting ini .htaccess SetEnv TIDAK sampai ke PHP
//   (kemungkinan PHP-FPM), jadi ongkir_config.php adalah cara yang paling
//   dapat diandalkan di server ini (sama seperti midtrans_config.php).
//   Prioritas: env var > ongkir_config.php.
//
// KEAMANAN:
//   - API key TIDAK PERNAH di-echo, di-log, atau dikirim ke aplikasi.
//     Pesan error hanya "RajaOngkir API key not configured on the server."
//     tanpa isi key.
//   - Endpoint ini TIDAK memakai database (tanpa include koneksi.php).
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

function ongkir_fail(int $httpCode, string $message): void
{
    http_response_code($httpCode);
    echo json_encode(['success' => false, 'error' => $message], JSON_UNESCAPED_SLASHES);
    exit;
}

// ---------------------------------------------------------------------------
// 1. Hanya POST yang diterima.
// ---------------------------------------------------------------------------
if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    ongkir_fail(405, 'Method tidak diizinkan: gunakan POST.');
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

$destinationName = isset($input['destination']) ? trim((string) $input['destination']) : '';
if ($destinationName === '') {
    ongkir_fail(400, 'destination wajib diisi berupa nama kota tujuan.');
}
if (mb_strlen($destinationName) > 100) {
    ongkir_fail(400, 'destination terlalu panjang.');
}

$weight = $input['weight'] ?? null;
if (!is_numeric($weight) || (int) $weight <= 0 || (int) $weight > 30000) {
    ongkir_fail(400, 'weight wajib diisi berupa angka gram lebih dari 0 (maks 30000).');
}
$weight = (int) $weight;

// Kurir: hanya kode huruf, ':' (multi-kurir) dan ',' yang diizinkan.
$courier = isset($input['courier']) ? trim((string) $input['courier']) : '';
$courier = preg_replace('/[^A-Za-z:,]/', '', $courier);
if ($courier === '') {
    $courier = 'jne:jnt:sicepat';
}

// ---------------------------------------------------------------------------
// 3. Baca API key: env var dulu, lalu ongkir_config.php bila ada.
//    (File config TIDAK ada di git — lihat velora_api/.gitignore.)
// ---------------------------------------------------------------------------
$apiKey = getenv('RAJAONGKIR_KEY');
if ($apiKey === false || $apiKey === '') {
    $apiKey = '';
}
if ($apiKey === '') {
    $configFile = __DIR__ . '/ongkir_config.php';
    if (is_file($configFile)) {
        // File ini boleh mendefinisikan konstanta RAJAONGKIR_KEY
        // atau variabel $RAJAONGKIR_KEY. Contoh: ongkir_config.php.example
        include $configFile;
        if (defined('RAJAONGKIR_KEY') && RAJAONGKIR_KEY !== '') {
            $apiKey = RAJAONGKIR_KEY;
        } elseif (isset($RAJAONGKIR_KEY) && is_string($RAJAONGKIR_KEY) && $RAJAONGKIR_KEY !== '') {
            $apiKey = $RAJAONGKIR_KEY;
        }
    }
}
if ($apiKey === '') {
    // Pesan sengaja generik: jangan bocorkan apakah key kosong / salah / dll.
    ongkir_fail(500, 'RajaOngkir API key not configured on the server.');
}

// ---------------------------------------------------------------------------
// 4. Helper panggilan Komerce API v1 (server-side, timeout 10 detik).
//    Key TIDAK PERNAH ditulis ke log / response.
// ---------------------------------------------------------------------------
function komerce_request(string $method, string $url, string $apiKey, ?array $body = null, bool $formEncoded = false): ?array
{
    $headers = [
        'key: ' . $apiKey,
        'Accept: application/json',
    ];
    $payload = null;
    if ($body !== null) {
        if ($formEncoded) {
            // domestic-cost MENOLAK body JSON (400: Origin/Destination
            // "required") dan hanya menerima form-encoded — terdiagnosis
            // langsung 11 Des 2026 via Hoppscotch.
            $payload = http_build_query($body);
            $headers[] = 'Content-Type: application/x-www-form-urlencoded';
        } else {
            $payload = json_encode($body, JSON_UNESCAPED_SLASHES);
            $headers[] = 'Content-Type: application/json';
        }
    }
    // Hapus key dari memori sesegera mungkin setelah header dibuat.
    $apiKey = null;

    $responseBody = false;
    $httpStatus = 0;

    if (function_exists('curl_init')) {
        $ch = curl_init($url);
        $opts = [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_HTTPHEADER => $headers,
            CURLOPT_TIMEOUT => 10,
            CURLOPT_CONNECTTIMEOUT => 5,
        ];
        if (strtoupper($method) === 'POST') {
            $opts[CURLOPT_POST] = true;
            $opts[CURLOPT_POSTFIELDS] = $payload ?? '';
        }
        curl_setopt_array($ch, $opts);
        $responseBody = curl_exec($ch);
        $httpStatus = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);
        if ($responseBody === false) {
            return null;
        }
    } else {
        // Fallback bila ekstensi cURL tidak aktif: stream context.
        $context = stream_context_create([
            'http' => [
                'method' => strtoupper($method),
                'header' => implode("\r\n", $headers),
                'content' => $payload ?? '',
                'timeout' => 10,
                'ignore_errors' => true,
            ],
        ]);
        $responseBody = @file_get_contents($url, false, $context);
        if ($responseBody === false) {
            return null;
        }
        if (isset($http_response_header[0]) && preg_match('/\s(\d{3})\s/', $http_response_header[0], $m)) {
            $httpStatus = (int) $m[1];
        }
    }

    if ($httpStatus < 200 || $httpStatus >= 300) {
        return null;
    }
    $decoded = json_decode((string) $responseBody, true);
    return is_array($decoded) ? $decoded : null;
}

/**
 * Cari ID sub-district dari Komerce domestic-destination.
 * $matchCity: bila diisi, pilih hasil pertama yang city_name-nya mengandung
 * kata ini (case-insensitive); bila kosong / tidak ada yang cocok, pakai
 * hasil pertama. Mengembalikan ID sebagai string, atau null bila tidak ada.
 */
function find_subdistrict_id(string $keyword, string $apiKey, string $matchCity = ''): ?string
{
    $url = 'https://rajaongkir.komerce.id/api/v1/destination/domestic-destination'
        . '?search=' . urlencode($keyword) . '&limit=5&offset=0';
    $result = komerce_request('GET', $url, $apiKey);
    if ($result === null || !isset($result['data']) || !is_array($result['data']) || $result['data'] === []) {
        return null;
    }
    if ($matchCity !== '') {
        foreach ($result['data'] as $row) {
            if (!is_array($row) || !isset($row['city_name'])) {
                continue;
            }
            if (stripos((string) $row['city_name'], $matchCity) !== false) {
                return isset($row['id']) ? (string) $row['id'] : null;
            }
        }
    }
    $first = $result['data'][0];
    return (is_array($first) && isset($first['id'])) ? (string) $first['id'] : null;
}

// ---------------------------------------------------------------------------
// 5. Cari ID sub-district asal (Semarang Tengah) dan tujuan.
// ---------------------------------------------------------------------------
$originId = find_subdistrict_id('Semarang Tengah', $apiKey);
if ($originId === null) {
    ongkir_fail(502, 'Gagal menemukan kota asal (Semarang Tengah) di RajaOngkir, coba lagi.');
}

$destinationId = find_subdistrict_id($destinationName, $apiKey, $destinationName);
if ($destinationId === null) {
    ongkir_fail(502, 'Kota tujuan tidak ditemukan di RajaOngkir.');
}

// ---------------------------------------------------------------------------
// 6. Hitung ongkir via Komerce domestic-cost.
// ---------------------------------------------------------------------------
$costResult = komerce_request(
    'POST',
    'https://rajaongkir.komerce.id/api/v1/calculate/domestic-cost',
    $apiKey,
    [
        'origin' => $originId,
        'destination' => $destinationId,
        'weight' => $weight,
        'courier' => $courier,
    ],
    true // form-encoded: endpoint ini menolak body JSON (400)
);
// Key tidak lagi dipakai setelah ini.
$apiKey = null;

if ($costResult === null || !isset($costResult['data']) || !is_array($costResult['data'])) {
    ongkir_fail(502, 'Gagal menghitung ongkir di RajaOngkir, coba lagi.');
}

$options = [];
foreach ($costResult['data'] as $row) {
    if (!is_array($row)) {
        continue;
    }
    $code = isset($row['code']) ? strtoupper(trim((string) $row['code'])) : '';
    $service = isset($row['service']) ? trim((string) $row['service']) : '';
    $cost = $row['cost'] ?? null;
    $etd = isset($row['etd']) ? trim((string) $row['etd']) : '';
    if ($code === '' || $service === '' || !is_numeric($cost) || (int) $cost < 0) {
        continue;
    }
    // Samakan format estimasi dengan tarif simulasi ("2-3 hari"):
    // bila etd tidak mengandung satuan apa pun, tambahkan " hari".
    if ($etd !== '' && !preg_match('/[A-Za-z]/', $etd)) {
        $etd .= ' hari';
    }
    $options[] = [
        'kurir' => $code,
        'layanan' => $service,
        'biaya' => (int) $cost,
        'estimasi' => $etd,
    ];
}

if ($options === []) {
    ongkir_fail(502, 'RajaOngkir tidak mengembalikan opsi ongkir untuk rute ini.');
}

http_response_code(200);
echo json_encode([
    'success' => true,
    'options' => $options,
], JSON_UNESCAPED_SLASHES);
