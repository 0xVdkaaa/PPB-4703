<?php
// ============================================================================
// Velora Skin — Kurangi stok barang di MySQL setelah pembelian berhasil
// Endpoint: POST velora_api/api_stok.php
// ============================================================================
// MASALAH YANG DIPERBAIKI (terverifikasi live 11 Des 2026):
//   Pembelian 1x COSRX Set (order VELORA-1796991188841, LUNAS, struk +
//   Riwayat Pesanan OK) TIDAK mengurangi stok di server — Kelola Produk
//   admin tetap menampilkan Stok: 20 (seharusnya 19). Penyebab: stok
//   hanya berkurang di salinan lokal aplikasi (SQLite/memory) dan tidak
//   ada endpoint server yang mengurangi stok MySQL.
//
// SOLUSI (pola yang sama seperti midtrans_charge.php / ongkir.php):
//   Aplikasi Flutter memanggil endpoint ini saat pembayaran ditandai
//   LUNAS, di titik yang sama dengan pengurangan stok lokal
//   (PaymentScreen._selesai). Endpoint ini mengurangi kolom `stok`
//   tabel `barang` di MySQL. Aplikasi menjaga idempotensi (satu order
//   hanya disinkronkan sekali) dan TIDAK memblokir struk bila panggilan
//   ini gagal — stok lokal tetap berkurang seperti sebelumnya.
//
// KONTRAK REQUEST (JSON body; form-encoded juga diterima):
//   { "id": 1, "jumlah": 1 }   // id barang (int > 0), jumlah (int 1-99)
//
// KONTRAK RESPONSE (JSON):
//   Sukses (200):  { "success": true, "stok_baru": 19 }
//   Gagal:         { "success": false, "error": "<pesan aman>" }
//
// KEAMANAN:
//   - Endpoint ini TIDAK memakai kredensial hardcoded: koneksi database
//     lewat koneksi.php (env var DB_* / db_config.php, sama seperti
//     api_produk.php).
//   - Hanya pengurangan stok (tidak bisa menaikkan / mengatur absolut);
//     stok tidak pernah di bawah 0; pengurangan gagal bila stok kurang.
//   - Nilai input divalidasi (id > 0, jumlah 1-99) dan dipakai lewat
//     prepared statement.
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

function stok_fail(int $httpCode, string $message): void
{
    http_response_code($httpCode);
    echo json_encode(['success' => false, 'error' => $message], JSON_UNESCAPED_SLASHES);
    exit;
}

// ---------------------------------------------------------------------------
// 1. Hanya POST yang diterima.
// ---------------------------------------------------------------------------
if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    stok_fail(405, 'Method tidak diizinkan: gunakan POST.');
}

// ---------------------------------------------------------------------------
// 2. Baca & validasi input (JSON diutamakan, form-encoded didukung).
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

$id = $input['id'] ?? null;
if (!is_numeric($id) || (int) $id <= 0) {
    stok_fail(400, 'id wajib diisi berupa id barang lebih dari 0.');
}
$id = (int) $id;

$jumlah = $input['jumlah'] ?? null;
if (!is_numeric($jumlah) || (int) $jumlah < 1 || (int) $jumlah > 99) {
    stok_fail(400, 'jumlah wajib diisi berupa angka 1 sampai 99.');
}
$jumlah = (int) $jumlah;

// ---------------------------------------------------------------------------
// 3. Koneksi database (koneksi.php: env var / db_config.php).
//    Bila konfigurasi belum diatur, koneksi.php berhenti dengan error
//    JSON 500 sendiri.
// ---------------------------------------------------------------------------
require __DIR__ . '/koneksi.php';

// ---------------------------------------------------------------------------
// 4. Kurangi stok: hanya bila stok mencukupi (stok tidak pernah < 0).
// ---------------------------------------------------------------------------
$stmt = $koneksi->prepare(
    'UPDATE barang SET stok = GREATEST(stok - ?, 0) WHERE id = ? AND stok >= ?'
);
if ($stmt === false) {
    error_log('Velora api_stok.php: prepare UPDATE gagal.');
    stok_fail(500, 'Gagal mengurangi stok di server, coba lagi.');
}
$stmt->bind_param('iii', $jumlah, $id, $jumlah);
$stmt->execute();

if ($stmt->affected_rows === 0) {
    // Bedakan: barang tidak ada (404) vs stok tidak mencukupi (409).
    $stmt->close();
    $check = $koneksi->prepare('SELECT stok FROM barang WHERE id = ?');
    if ($check === false) {
        error_log('Velora api_stok.php: prepare SELECT gagal.');
        stok_fail(500, 'Gagal mengurangi stok di server, coba lagi.');
    }
    $check->bind_param('i', $id);
    $check->execute();
    $check->bind_result($stokSekarang);
    if ($check->fetch()) {
        $check->close();
        stok_fail(409, 'Stok tidak mencukupi untuk jumlah yang dibeli.');
    }
    $check->close();
    stok_fail(404, 'Produk tidak ditemukan di server.');
}
$stmt->close();

// ---------------------------------------------------------------------------
// 5. Baca stok baru dan kembalikan.
// ---------------------------------------------------------------------------
$read = $koneksi->prepare('SELECT stok FROM barang WHERE id = ?');
if ($read === false) {
    error_log('Velora api_stok.php: prepare SELECT stok baru gagal.');
    stok_fail(500, 'Gagal membaca stok di server, coba lagi.');
}
$read->bind_param('i', $id);
$read->execute();
$read->bind_result($stokBaru);
$read->fetch();
$read->close();

http_response_code(200);
echo json_encode([
    'success' => true,
    'stok_baru' => (int) $stokBaru,
], JSON_UNESCAPED_SLASHES);
