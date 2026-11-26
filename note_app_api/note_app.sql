-- Praktikum 10: Database untuk Web Service note_app
CREATE DATABASE IF NOT EXISTS coba;
USE coba;

CREATE TABLE IF NOT EXISTS note_app (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  content TEXT,
  date DATE
);

INSERT INTO note_app (title, content, date) VALUES
('Belajar Flutter', 'Hari ini belajar web service Flutter dengan PHP dan MySQL.', CURDATE()),
('Tugas PPB', 'Praktikum 10: membuat API note_app dan client Flutter.', CURDATE()),
('Belanja Skincare', 'Restock COSRX Set dan Lacoco Serum di Velora Skin.', CURDATE());
