<?php
// ============================================================================
// Velora Skin — Koneksi database MySQL untuk REST API (Praktikum 11)
// ============================================================================
// Kredensial database dibaca dari ENVIRONMENT VARIABLE — TIDAK ADA kredensial
// hardcoded di file ini dan TIDAK ADA fallback ke user root / password kosong.
// Bila ada env var yang belum di-set, endpoint berhenti dengan error JSON 500
// (tanpa membocorkan detail konfigurasi).
//
// ENV VAR YANG DIBUTUHKAN:
//   DB_HOST  (WAJIB)  Host MySQL, mis. "localhost" (lokal/XAMPP) atau host
//                     database dari hosting.
//   DB_USER  (WAJIB)  Username MySQL, mis. "velora_user" (BUKAN "root").
//   DB_PASS  (WAJIB)  Password user MySQL tersebut. Variabelnya wajib di-set;
//                     untuk MySQL lokal tanpa password boleh di-set kosong,
//                     tapi di hosting WAJIB berisi password yang kuat.
//   DB_NAME  (WAJIB)  Nama database, mis. "velora".
//
// Cara set (lihat juga velora_api/DEPLOY.md):
//   - Hosting (Rumahweb/cPanel): cPanel -> "Set Environment Variable".
//   - Lokal (XAMPP): tambahkan di .htaccess folder velora_api, mis.
//       SetEnv DB_HOST localhost
//       SetEnv DB_USER velora_user
//       SetEnv DB_PASS <password>
//       SetEnv DB_NAME velora
//   - Fallback hosting (bila dua cara di atas tidak tersedia / tidak sampai
//     ke PHP, mis. PHP-FPM mengabaikan .htaccess SetEnv): salin
//     db_config.php.example menjadi db_config.php dan isi nilai aslinya.
//     File db_config.php di-ignore git — JANGAN commit.
// ============================================================================

// Fallback hosting: bila file db_config.php ada di folder yang sama, muat
// env var dari sana. Env var yang sudah ter-set TIDAK ditimpa oleh file ini.
if (file_exists(__DIR__ . '/db_config.php')) {
    require __DIR__ . '/db_config.php';
}

$dbHost = getenv('DB_HOST');
$dbUser = getenv('DB_USER');
$dbPass = getenv('DB_PASS');
$dbName = getenv('DB_NAME');

// Semua var wajib di-set; host/user/nama database wajib berisi nilai.
// (DB_PASS boleh string kosong hanya bila MySQL lokal memang tanpa password.)
if ($dbHost === false || $dbHost === '' ||
    $dbUser === false || $dbUser === '' ||
    $dbPass === false ||
    $dbName === false || $dbName === '') {
    http_response_code(500);
    die(json_encode([
        'error' => 'Konfigurasi database belum diatur di server '
            . '(env DB_HOST/DB_USER/DB_PASS/DB_NAME).',
    ]));
}

$koneksi = new mysqli($dbHost, $dbUser, $dbPass, $dbName);
if ($koneksi->connect_error) {
    // Detail error hanya dicatat di log server, tidak dikirim ke klien.
    error_log('Velora koneksi.php: koneksi database gagal.');
    http_response_code(500);
    die(json_encode(['error' => 'Koneksi database gagal.']));
}
