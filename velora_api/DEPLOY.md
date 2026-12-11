# Velora API — Deploy

REST API PHP untuk aplikasi Velora Skin (Praktikum 11–14).

## File

| File | Fungsi |
| --- | --- |
| `koneksi.php` | Koneksi MySQL (`velora`) — kredensial dari env var |
| `api_produk.php` | GET daftar produk (JSON) |
| `api_login.php` | POST login username + password → username + role (JSON) |
| `midtrans_charge.php` | POST buat Snap token Midtrans (P14) |
| `index.php` | Halaman admin web sederhana |

## Midtrans (Praktikum 14)

Endpoint `midtrans_charge.php` adalah merchant backend: aplikasi Flutter
memanggil endpoint ini, endpoint memakai Server Key untuk meminta Snap token
ke Midtrans, lalu mengembalikan token ke aplikasi. Server Key TIDAK BOLEH ada
di aplikasi Flutter maupun di git.

### Env var yang dibutuhkan

| Nama | Wajib? | Fungsi |
| --- | --- | --- |
| `MIDTRANS_SERVER_KEY` | Ya | Server Key dari dashboard Midtrans (https://dashboard.midtrans.com/settings → Access Keys). Key Sandbox untuk pengujian, key Production untuk live. |
| `MIDTRANS_IS_PRODUCTION` | Tidak | `1`/`true` = pakai API production (`https://app.midtrans.com`). Kosong/`0` = SANDBOX (`https://app.sandbox.midtrans.com`, default). |

### Cara set di hosting (Rumahweb / cPanel)

1. cPanel → **Set Environment Variable** → tambah `MIDTRANS_SERVER_KEY`
   dengan isi Server Key (Sandbox dulu untuk uji).
2. Bila perlu live, set juga `MIDTRANS_IS_PRODUCTION=1` dan ganti key ke
   Production.
3. Alternatif (bila hosting tidak mendukung env var): salin
   `midtrans_config.php.example` menjadi `midtrans_config.php` di folder ini
   dan isi key-nya. File `midtrans_config.php` sudah di-ignore git
   (`velora_api/.gitignore`) — jangan pernah commit file itu.

### Uji cepat (tanpa key)

Tanpa `MIDTRANS_SERVER_KEY` yang ter-set, endpoint mengembalikan error JSON
yang aman (bukan crash, tanpa bocor key):

```bash
curl -X POST https://DOMAIN/velora_api/midtrans_charge.php \
  -H 'Content-Type: application/json' \
  -d '{"gross_amount": 150000, "customer_name": "Tes", "customer_email": "tes@mail.com"}'
# -> {"success":false,"error":"Midtrans server key not configured on the server."}
```

Dengan key Sandbox yang valid, response sukses berisi `snap_token` dan
`redirect_url` yang dipakai aplikasi untuk membuka halaman pembayaran Snap.

## Database MySQL (koneksi.php)

`koneksi.php` dipakai `api_produk.php`, `api_login.php`, dan `index.php`.
Kredensial dibaca dari environment variable — tidak ada kredensial hardcoded
dan tidak ada fallback ke user `root` / password kosong. Bila env var belum
di-set, endpoint berhenti dengan error JSON 500.

### Env var yang dibutuhkan

| Nama | Wajib? | Fungsi |
| --- | --- | --- |
| `DB_HOST` | Ya | Host MySQL, mis. `localhost` (lokal/XAMPP) atau host database dari hosting. |
| `DB_USER` | Ya | Username MySQL, mis. `velora_user` (bukan `root`). |
| `DB_PASS` | Ya | Password user MySQL tersebut. Variabelnya wajib di-set; untuk MySQL lokal tanpa password boleh di-set kosong, tapi di hosting wajib berisi password yang kuat. |
| `DB_NAME` | Ya | Nama database, mis. `velora`. |

### Cara set di hosting (Rumahweb / cPanel)

cPanel → **Set Environment Variable** → tambah keempat var di atas.
Alternatif: tambahkan di `.htaccess` folder `velora_api`:

```apache
SetEnv DB_HOST localhost
SetEnv DB_USER velora_user
SetEnv DB_PASS <password-mysql>
SetEnv DB_NAME velora
```

Fallback (bila dua cara di atas tidak tersedia / tidak sampai ke PHP,
mis. server memakai PHP-FPM yang mengabaikan `.htaccess` SetEnv): salin
`db_config.php.example` menjadi `db_config.php` di folder yang sama dan isi
nilai aslinya. File `db_config.php` sudah di-ignore git — jangan pernah
commit file itu. Prioritas: env var server lebih dulu, file ini hanya
mengisi var yang kosong.

Untuk lokal (XAMPP): buat user MySQL khusus untuk database `velora`
(jangan pakai `root` tanpa password), lalu set keempat var di atas dengan
cara yang sama.

### Login API (api_login.php)

`POST api_login.php` dengan `username` + `password` (form-encoded atau JSON).
Sukses (200): `{"username": "...", "role": "admin"|"user"}`.
Gagal: `{"error": "..."}` dengan status 400 (input kosong), 401
(username/password salah), atau 405 (bukan POST). Query memakai prepared
statement; password dicek sebagai MD5 sesuai brief P11.

Akun demo di-seed oleh `velora.sql` (tepat 2 akun, aman dijalankan ulang):

| Username | Role |
| --- | --- |
| `rizqyadp` | `user` |
| `admin` | `admin` |

Password demo diatur saat seeding (hash MD5 tersimpan di `velora.sql`).
Hanya `admin` yang melihat menu **Kelola Produk** di aplikasi Flutter;
`user` hanya bisa belanja. Jangan pernah menulis password plaintext
di file, chat, atau commit.
