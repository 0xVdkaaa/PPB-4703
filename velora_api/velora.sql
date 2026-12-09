-- Praktikum 11: Database untuk web admin & REST API Velora Skin
CREATE DATABASE IF NOT EXISTS velora;
USE velora;

-- Tabel user (password menggunakan enkripsi MD5)
CREATE TABLE IF NOT EXISTS user (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  password VARCHAR(32) NOT NULL
);

-- Seed user DIHAPUS 9 Des 2026: file ini sebelumnya berisi INSERT user
-- dengan password literal MD5('REMOVED') yang bocor di repo publik.
-- Buat akun admin sendiri setelah import, mis. dengan hash yang kuat:
--   INSERT INTO user (nama, email, password)
--   VALUES ('Admin', 'admin@velora.id', MD5('ganti-dengan-password-kuat'));
-- (MD5 hanya untuk praktikum; untuk produksi pakai bcrypt/password_hash.)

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
