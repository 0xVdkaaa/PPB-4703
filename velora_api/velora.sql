-- Praktikum 11: Database untuk web admin & REST API Velora Skin
CREATE DATABASE IF NOT EXISTS velora;
USE velora;

-- Tabel user (password menggunakan enkripsi MD5)
-- username dipakai untuk login (aplikasi Flutter, api_login.php);
-- role: 'admin' (boleh Kelola Produk) atau 'user' (hanya belanja).
CREATE TABLE IF NOT EXISTS user (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  password VARCHAR(32) NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'user',
  UNIQUE KEY uk_user_username (username)
);

-- Migrasi untuk database lama (dibuat sebelum ada kolom username/role):
-- tambah kolom yang belum ada, isi username baris lama dari email seed P11,
-- lalu buat UNIQUE KEY username bila belum ada. Aman dijalankan ulang.
DELIMITER $$
CREATE PROCEDURE velora_add_user_columns()
BEGIN
  IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'user'
                   AND COLUMN_NAME = 'username') THEN
    ALTER TABLE user ADD COLUMN username VARCHAR(50) NULL AFTER id;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'user'
                   AND COLUMN_NAME = 'role') THEN
    ALTER TABLE user ADD COLUMN role VARCHAR(20) NOT NULL DEFAULT 'user' AFTER password;
  END IF;
END$$
DELIMITER ;
CALL velora_add_user_columns();
DROP PROCEDURE IF EXISTS velora_add_user_columns;

UPDATE user SET username = 'rizqyadp'
  WHERE username IS NULL AND email = 'rizqy@mail.com';
UPDATE user SET username = 'admin'
  WHERE username IS NULL AND email = 'admin@velora.id';

DELIMITER $$
CREATE PROCEDURE velora_add_user_username_key()
BEGIN
  IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.STATISTICS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'user'
                   AND INDEX_NAME = 'uk_user_username') THEN
    ALTER TABLE user ADD UNIQUE KEY uk_user_username (username);
  END IF;
END$$
DELIMITER ;
CALL velora_add_user_username_key();
DROP PROCEDURE IF EXISTS velora_add_user_username_key;

-- Akun demo (tepat 2 akun; aman dijalankan ulang — bila username sudah ada,
-- barisnya diperbarui, bukan diduplikasi). Password tersimpan sebagai hash
-- MD5 (lihat brief P11); nilai plaintext TIDAK ditulis di file ini.
-- Akun demo (ditambahkan 11 Des 2026, keputusan pemilik repo): hanya HASH
-- MD5 yang disimpan di sini, TIDAK ADA password plaintext. Hash yang sama
-- dipakai kedua akun atas pilihan pemilik (MD5 sesuai brief P11).
INSERT INTO user (username, nama, email, password, role) VALUES
('rizqyadp', 'Rizqy Akbar', 'rizqy@mail.com', 'c1a0c658213749cf55f12a44bb74d3ce', 'user'),
('admin', 'Admin Velora', 'admin@velora.id', 'c1a0c658213749cf55f12a44bb74d3ce', 'admin')
ON DUPLICATE KEY UPDATE
  nama = VALUES(nama),
  email = VALUES(email),
  password = VALUES(password),
  role = VALUES(role);

-- Tabel barang
CREATE TABLE IF NOT EXISTS barang (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kdbrg VARCHAR(10) NOT NULL,
  nmbrg VARCHAR(100) NOT NULL,
  deskripsi TEXT,
  gambar VARCHAR(100),
  hrgbeli INT NOT NULL,
  hrgjual INT NOT NULL,
  stok INT NOT NULL
);

INSERT INTO barang (kdbrg, nmbrg, deskripsi, gambar, hrgbeli, hrgjual, stok) VALUES
('B0001', 'COSRX Set', 'Satu set perawatan wajah COSRX Low pH Good Morning untuk membersihkan kulit secara lembut.', 'assets/Skincare1.jpg', 120000, 150000, 20),
('B0002', 'Lacoco Serum', 'Lacoco En Nature Bust Fit Concentrate Serum untuk perawatan intensif dan menjaga elastisitas kulit.', 'assets/Skincare2.jpg', 210000, 250000, 15),
('B0003', 'Tonskin Set', 'Paket lengkap Tonskin Brightening diformulasikan untuk membantu mencerahkan warna kulit merata.', 'assets/Skincare3.jpg', 145000, 180000, 12),
('B0004', 'Y.O.U Hydra', 'Y.O.U Hydra moisturizer untuk hidrasi maksimal kulit kering dan sensitif sepanjang hari.', 'assets/Skincare4.jpg', 160000, 200000, 18),
('B0005', 'Velora Glow Cream', 'Krim pencerah Velora dengan niacinamide untuk kulit tampak lebih cerah dan sehat.', 'assets/Skincare5.jpg', 140000, 175000, 25);
