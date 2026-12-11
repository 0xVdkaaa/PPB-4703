<?php
// ============================================================================
// Velora Skin — Login API (Praktikum 11)
// Endpoint: POST velora_api/api_login.php
// Dipakai aplikasi Flutter saat VELORA_API di-set: login berbasis USERNAME
// dengan role (admin / user), dicek ke tabel `user` di MySQL.
// Password di database tersimpan sebagai hash MD5 (sesuai brief P11).
//
// KONTRAK REQUEST (form-encoded atau JSON):
//   { "username": "rizqyadp", "password": "<password akun>" }
//
// KONTRAK RESPONSE (JSON):
//   Sukses (200): { "username": "rizqyadp", "role": "user" }
//   Gagal:        { "error": "<pesan>" } dengan status 400 (input kosong),
//                 401 (username/password salah), atau 405 (bukan POST).
//
// KEAMANAN:
//   - Query memakai prepared statement (tidak ada SQL injection).
//   - Password TIDAK PERNAH di-echo/di-log; password yang dikirim klien hanya
//     dipakai untuk perbandingan MD5 di query, lalu dibuang.
//   - Pesan gagal login sengaja generik (tidak membocorkan apakah username
//     yang salah atau password yang salah).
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

function login_fail(int $httpCode, string $message): void
{
    http_response_code($httpCode);
    echo json_encode(['error' => $message], JSON_UNESCAPED_SLASHES);
    exit;
}

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    login_fail(405, 'Method tidak diizinkan: gunakan POST.');
}

// Baca input: JSON diutamakan, form-encoded didukung.
$input = [];
$rawBody = file_get_contents('php://input');
if ($rawBody !== false && trim($rawBody) !== '') {
    $decoded = json_decode($rawBody, true);
    if (is_array($decoded)) {
        $input = $decoded;
    }
}
if ($input === []) {
    $input = $_POST;
}

$username = isset($input['username']) ? trim((string) $input['username']) : '';
$password = isset($input['password']) ? (string) $input['password'] : '';
if ($username === '' || $password === '') {
    login_fail(400, 'Username dan password wajib diisi.');
}

// Koneksi database (kredensial dari env var — lihat koneksi.php).
include 'koneksi.php';

// Prepared statement: password dibandingkan sebagai MD5 di sisi database,
// sesuai format penyimpanan di tabel `user` (brief P11).
$stmt = $koneksi->prepare(
    'SELECT username, role FROM user WHERE username = ? AND password = MD5(?) LIMIT 1'
);
if ($stmt === false) {
    error_log('Velora api_login.php: prepare statement gagal.');
    login_fail(500, 'Login gagal, coba lagi.');
}
$stmt->bind_param('ss', $username, $password);
$stmt->execute();
$result = $stmt->get_result();
$row = $result ? $result->fetch_assoc() : null;
$stmt->close();

if ($row === null) {
    login_fail(401, 'Username atau password salah.');
}

http_response_code(200);
echo json_encode([
    'username' => $row['username'],
    'role' => $row['role'],
], JSON_UNESCAPED_SLASHES);
