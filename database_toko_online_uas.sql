-- =============================================================================
-- UAS PEMROGRAMAN BASIS DATA - STUDI KASUS: TOKO ONLINE (E-COMMERCE)
-- =============================================================================
-- SOAL NOMOR 1 (SCPMK 1161501 - 20 poin)
-- Basisdata: toko_online_uas
-- Jumlah tabel: 10 (memenuhi syarat minimal 5)
-- Relasi:
--   ONE TO ONE   : pelanggan - alamat_pengiriman
--                  pesanan   - pembayaran
--   ONE TO MANY  : kategori -> produk
--                  supplier -> produk
--                  pelanggan -> pesanan
--                  pelanggan -> ulasan
--                  produk -> ulasan
--                  produk -> log_stok
--   MANY TO MANY : pesanan <-> produk (melalui tabel penghubung detail_pesanan)
-- =============================================================================

DROP DATABASE IF EXISTS toko_online_uas;
CREATE DATABASE toko_online_uas;
USE toko_online_uas;

-- -----------------------------------------------------------------------------
-- 1. KATEGORI (induk dari produk -> relasi ONE TO MANY)
-- -----------------------------------------------------------------------------
CREATE TABLE kategori (
    id_kategori     INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori   VARCHAR(50) NOT NULL,
    deskripsi       VARCHAR(255)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 2. SUPPLIER (induk dari produk -> relasi ONE TO MANY)
-- -----------------------------------------------------------------------------
CREATE TABLE supplier (
    id_supplier     INT AUTO_INCREMENT PRIMARY KEY,
    nama_supplier   VARCHAR(100) NOT NULL,
    kontak          VARCHAR(20),
    kota            VARCHAR(50)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 3. PELANGGAN
-- -----------------------------------------------------------------------------
CREATE TABLE pelanggan (
    id_pelanggan    INT AUTO_INCREMENT PRIMARY KEY,
    nama            VARCHAR(100) NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    no_telepon      VARCHAR(20),
    tanggal_daftar  DATE NOT NULL
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 4. ALAMAT_PENGIRIMAN  -->  ONE TO ONE dengan PELANGGAN
--    (id_pelanggan diberi UNIQUE agar 1 pelanggan hanya boleh punya 1 alamat utama)
-- -----------------------------------------------------------------------------
CREATE TABLE alamat_pengiriman (
    id_alamat       INT AUTO_INCREMENT PRIMARY KEY,
    id_pelanggan    INT NOT NULL UNIQUE,
    alamat_lengkap  VARCHAR(255) NOT NULL,
    kota            VARCHAR(50) NOT NULL,
    kode_pos        VARCHAR(10),
    CONSTRAINT fk_alamat_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan(id_pelanggan) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 5. PRODUK  -->  ONE TO MANY dari KATEGORI dan SUPPLIER
-- -----------------------------------------------------------------------------
CREATE TABLE produk (
    id_produk       INT AUTO_INCREMENT PRIMARY KEY,
    nama_produk     VARCHAR(100) NOT NULL,
    id_kategori     INT NOT NULL,
    id_supplier     INT NOT NULL,
    harga           DECIMAL(12,2) NOT NULL,
    stok            INT NOT NULL DEFAULT 0,
    deskripsi       VARCHAR(255),
    CONSTRAINT fk_produk_kategori FOREIGN KEY (id_kategori)
        REFERENCES kategori(id_kategori) ON DELETE RESTRICT,
    CONSTRAINT fk_produk_supplier FOREIGN KEY (id_supplier)
        REFERENCES supplier(id_supplier) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 6. PESANAN  -->  ONE TO MANY dari PELANGGAN
-- -----------------------------------------------------------------------------
CREATE TABLE pesanan (
    id_pesanan      INT AUTO_INCREMENT PRIMARY KEY,
    id_pelanggan    INT NOT NULL,
    tanggal_pesan   DATE NOT NULL,
    status_pesanan  ENUM('Menunggu Pembayaran','Diproses','Dikirim','Selesai','Dibatalkan') NOT NULL DEFAULT 'Menunggu Pembayaran',
    total_harga     DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_pesanan_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan(id_pelanggan) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 7. DETAIL_PESANAN  -->  Tabel penghubung MANY TO MANY (pesanan <-> produk)
-- -----------------------------------------------------------------------------
CREATE TABLE detail_pesanan (
    id_detail       INT AUTO_INCREMENT PRIMARY KEY,
    id_pesanan      INT NOT NULL,
    id_produk       INT NOT NULL,
    jumlah          INT NOT NULL,
    harga_satuan    DECIMAL(12,2) NOT NULL,
    subtotal        DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_detail_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan(id_pesanan) ON DELETE CASCADE,
    CONSTRAINT fk_detail_produk FOREIGN KEY (id_produk)
        REFERENCES produk(id_produk) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 8. PEMBAYARAN  -->  ONE TO ONE dengan PESANAN
-- -----------------------------------------------------------------------------
CREATE TABLE pembayaran (
    id_pembayaran      INT AUTO_INCREMENT PRIMARY KEY,
    id_pesanan         INT NOT NULL UNIQUE,
    metode_pembayaran  ENUM('Transfer Bank','E-Wallet','COD','Kartu Kredit') NOT NULL,
    jumlah_bayar       DECIMAL(12,2) NOT NULL,
    tanggal_bayar      DATETIME NOT NULL,
    status_pembayaran  ENUM('Pending','Berhasil','Gagal') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_pembayaran_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan(id_pesanan) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 9. ULASAN  -->  tabel besar (untuk kasus INDEXING), 1000-10000 baris
--    ONE TO MANY dari PELANGGAN dan PRODUK
-- -----------------------------------------------------------------------------
CREATE TABLE ulasan (
    id_ulasan       INT AUTO_INCREMENT PRIMARY KEY,
    id_pelanggan    INT NOT NULL,
    id_produk       INT NOT NULL,
    rating          TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    komentar        VARCHAR(255),
    tanggal_ulasan  DATE NOT NULL,
    CONSTRAINT fk_ulasan_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan(id_pelanggan) ON DELETE CASCADE,
    CONSTRAINT fk_ulasan_produk FOREIGN KEY (id_produk)
        REFERENCES produk(id_produk) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 10. LOG_STOK  -->  tabel log, diisi otomatis oleh TRIGGER (soal 2c)
--     ONE TO MANY dari PRODUK
-- -----------------------------------------------------------------------------
CREATE TABLE log_stok (
    id_log          INT AUTO_INCREMENT PRIMARY KEY,
    id_produk       INT NOT NULL,
    jenis_perubahan VARCHAR(30) NOT NULL,
    stok_sebelum    INT NOT NULL,
    stok_sesudah    INT NOT NULL,
    waktu           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    keterangan      VARCHAR(255),
    CONSTRAINT fk_log_produk FOREIGN KEY (id_produk)
        REFERENCES produk(id_produk) ON DELETE CASCADE
) ENGINE=InnoDB;
-- =============================================================================
-- DATA SEEDER (dibuat dengan script Python sebagai pengganti faker/seeder)
-- =============================================================================
USE toko_online_uas;

-- 1. KATEGORI
INSERT INTO kategori (nama_kategori, deskripsi) VALUES
('Elektronik', 'Perangkat dan aksesoris elektronik'),
('Fashion Pria', 'Pakaian dan aksesoris pria'),
('Fashion Wanita', 'Pakaian dan aksesoris wanita'),
('Peralatan Rumah Tangga', 'Perlengkapan dan peralatan rumah'),
('Olahraga', 'Perlengkapan dan pakaian olahraga'),
('Kesehatan & Kecantikan', 'Produk perawatan tubuh dan kesehatan'),
('Buku & Alat Tulis', 'Buku, alat tulis, dan perlengkapan kantor'),
('Otomotif', 'Aksesoris dan spare part kendaraan');

-- 2. SUPPLIER
INSERT INTO supplier (nama_supplier, kontak, kota) VALUES
('CV Sumber Makmur', '081234567801', 'Jakarta'),
('PT Anugerah Sejahtera', '081234567802', 'Yogyakarta'),
('UD Jaya Abadi', '081234567803', 'Semarang'),
('CV Mitra Elektronik', '081234567804', 'Bandung'),
('PT Fashion Nusantara', '081234567805', 'Bandung'),
('UD Rumah Tangga Sentosa', '081234567806', 'Surabaya'),
('CV Sport Center', '081234567807', 'Jakarta'),
('PT Beauty Indonesia', '081234567808', 'Malang'),
('UD Buku Pintar', '081234567809', 'Jakarta'),
('CV Otomotif Jaya', '081234567810', 'Solo');

-- 3. PELANGGAN
INSERT INTO pelanggan (nama, email, no_telepon, tanggal_daftar) VALUES
('Nanda Saputra', 'nanda.saputra1@gmail.com', '08025016525', '2025-02-18'),
('Ahmad Hidayat', 'ahmad.hidayat2@gmail.com', '08863193008', '2024-11-05'),
('Indah Hidayat', 'indah.hidayat3@gmail.com', '08041902683', '2024-04-08'),
('Yuni Wijaya', 'yuni.wijaya4@gmail.com', '08022021263', '2024-07-08'),
('Lukman Pratama', 'lukman.pratama5@gmail.com', '08676065242', '2025-04-18'),
('Vina Anggraini', 'vina.anggraini6@gmail.com', '08568720322', '2025-04-27'),
('Taufik Utami', 'taufik.utami7@gmail.com', '08724861175', '2025-01-17'),
('Taufik Handayani', 'taufik.handayani8@gmail.com', '08832950016', '2025-02-09'),
('Wahyu Handayani', 'wahyu.handayani9@gmail.com', '08535425961', '2025-03-29'),
('Sari Hidayat', 'sari.hidayat10@gmail.com', '08261449825', '2024-04-01'),
('Rizky Utami', 'rizky.utami11@gmail.com', '08168513199', '2025-04-15'),
('Ahmad Rahayu', 'ahmad.rahayu12@gmail.com', '08309883089', '2024-02-13'),
('Zainal Nugroho', 'zainal.nugroho13@gmail.com', '08895169156', '2025-05-08'),
('Gita Utami', 'gita.utami14@gmail.com', '08572396451', '2024-04-25'),
('Citra Santoso', 'citra.santoso15@gmail.com', '08055070003', '2024-09-20');

-- 4. ALAMAT_PENGIRIMAN (relasi ONE TO ONE dengan pelanggan)
INSERT INTO alamat_pengiriman (id_pelanggan, alamat_lengkap, kota, kode_pos) VALUES
(1, 'Jl. Kaliurang No. 72', 'Denpasar', '53510'),
(2, 'Jl. Wonosari No. 34', 'Solo', '59440'),
(3, 'Jl. Solo No. 63', 'Denpasar', '56669'),
(4, 'Jl. Kaliurang No. 25', 'Jakarta', '57062'),
(5, 'Jl. Ahmad Yani No. 109', 'Makassar', '57651'),
(6, 'Jl. Parangtritis No. 14', 'Jakarta', '50993'),
(7, 'Jl. Magelang No. 87', 'Jakarta', '54073'),
(8, 'Jl. Kaliurang No. 49', 'Malang', '57350'),
(9, 'Jl. Gejayan No. 109', 'Surabaya', '54563'),
(10, 'Jl. Solo No. 64', 'Jakarta', '57260'),
(11, 'Jl. Adisucipto No. 141', 'Jakarta', '50828'),
(12, 'Jl. Godean No. 139', 'Yogyakarta', '51528'),
(13, 'Jl. Wates No. 61', 'Surabaya', '56658'),
(14, 'Jl. Solo No. 124', 'Bandung', '56570'),
(15, 'Jl. Wates No. 16', 'Surabaya', '56209');

-- 5. PRODUK (relasi ONE TO MANY dari kategori & supplier)
INSERT INTO produk (nama_produk, id_kategori, id_supplier, harga, stok, deskripsi) VALUES
('Headset Bluetooth', 1, 5, 15000, 219, 'Headset Bluetooth kualitas terbaik, siap kirim'),
('Power Bank 10000mAh', 1, 7, 150000, 166, 'Power Bank 10000mAh kualitas terbaik, siap kirim'),
('Kabel Data USB-C', 1, 3, 500000, 269, 'Kabel Data USB-C kualitas terbaik, siap kirim'),
('Speaker Portable', 1, 4, 49000, 171, 'Speaker Portable kualitas terbaik, siap kirim'),
('Mouse Wireless', 1, 1, 15000, 297, 'Mouse Wireless kualitas terbaik, siap kirim'),
('Keyboard Mekanik', 1, 1, 500000, 180, 'Keyboard Mekanik kualitas terbaik, siap kirim'),
('Charger Fast Charging', 1, 9, 15000, 264, 'Charger Fast Charging kualitas terbaik, siap kirim'),
('Earphone Kabel', 1, 1, 199000, 100, 'Earphone Kabel kualitas terbaik, siap kirim'),
('Smartwatch', 1, 3, 199000, 61, 'Smartwatch kualitas terbaik, siap kirim'),
('Flashdisk 64GB', 1, 4, 25000, 54, 'Flashdisk 64GB kualitas terbaik, siap kirim'),
('Kemeja Flanel Pria', 2, 10, 120000, 81, 'Kemeja Flanel Pria kualitas terbaik, siap kirim'),
('Celana Chino', 2, 10, 49000, 40, 'Celana Chino kualitas terbaik, siap kirim'),
('Jaket Bomber', 2, 10, 25000, 234, 'Jaket Bomber kualitas terbaik, siap kirim'),
('Kaos Polos Pria', 2, 6, 250000, 287, 'Kaos Polos Pria kualitas terbaik, siap kirim'),
('Sabuk Kulit', 2, 6, 75000, 124, 'Sabuk Kulit kualitas terbaik, siap kirim'),
('Dress Casual', 3, 7, 49000, 155, 'Dress Casual kualitas terbaik, siap kirim'),
('Blouse Wanita', 3, 8, 35000, 173, 'Blouse Wanita kualitas terbaik, siap kirim'),
('Rok Plisket', 3, 1, 99000, 57, 'Rok Plisket kualitas terbaik, siap kirim'),
('Tas Selempang', 3, 2, 150000, 71, 'Tas Selempang kualitas terbaik, siap kirim'),
('Hijab Instan', 3, 9, 199000, 129, 'Hijab Instan kualitas terbaik, siap kirim'),
('Panci Set Anti Lengket', 4, 6, 75000, 87, 'Panci Set Anti Lengket kualitas terbaik, siap kirim'),
('Rice Cooker Mini', 4, 6, 25000, 145, 'Rice Cooker Mini kualitas terbaik, siap kirim'),
('Setrika Listrik', 4, 8, 75000, 100, 'Setrika Listrik kualitas terbaik, siap kirim'),
('Kipas Angin', 4, 10, 199000, 174, 'Kipas Angin kualitas terbaik, siap kirim'),
('Blender Portable', 4, 1, 350000, 290, 'Blender Portable kualitas terbaik, siap kirim'),
('Matras Yoga', 5, 2, 350000, 173, 'Matras Yoga kualitas terbaik, siap kirim'),
('Sepatu Lari', 5, 2, 35000, 155, 'Sepatu Lari kualitas terbaik, siap kirim'),
('Botol Minum Olahraga', 5, 5, 25000, 99, 'Botol Minum Olahraga kualitas terbaik, siap kirim'),
('Tas Gym', 5, 6, 75000, 127, 'Tas Gym kualitas terbaik, siap kirim'),
('Skipping Rope', 5, 9, 49000, 155, 'Skipping Rope kualitas terbaik, siap kirim'),
('Sunscreen SPF50', 6, 1, 150000, 148, 'Sunscreen SPF50 kualitas terbaik, siap kirim'),
('Serum Vitamin C', 6, 5, 25000, 236, 'Serum Vitamin C kualitas terbaik, siap kirim'),
('Sabun Muka', 6, 6, 15000, 21, 'Sabun Muka kualitas terbaik, siap kirim'),
('Hand Sanitizer', 6, 3, 35000, 154, 'Hand Sanitizer kualitas terbaik, siap kirim'),
('Masker Wajah', 6, 9, 500000, 246, 'Masker Wajah kualitas terbaik, siap kirim'),
('Buku Tulis 100 Lembar', 7, 9, 500000, 238, 'Buku Tulis 100 Lembar kualitas terbaik, siap kirim'),
('Pulpen Gel Set', 7, 2, 15000, 77, 'Pulpen Gel Set kualitas terbaik, siap kirim'),
('Binder Ring', 7, 9, 500000, 96, 'Binder Ring kualitas terbaik, siap kirim'),
('Tas Laptop', 7, 10, 15000, 209, 'Tas Laptop kualitas terbaik, siap kirim'),
('Rautan Pensil', 7, 7, 199000, 95, 'Rautan Pensil kualitas terbaik, siap kirim'),
('Sarung Jok Motor', 8, 5, 35000, 41, 'Sarung Jok Motor kualitas terbaik, siap kirim'),
('Kaca Spion Universal', 8, 6, 99000, 40, 'Kaca Spion Universal kualitas terbaik, siap kirim'),
('Oli Mesin Motor', 8, 2, 49000, 147, 'Oli Mesin Motor kualitas terbaik, siap kirim'),
('Ban Dalam Motor', 8, 10, 99000, 228, 'Ban Dalam Motor kualitas terbaik, siap kirim'),
('Helm Half Face', 8, 4, 500000, 99, 'Helm Half Face kualitas terbaik, siap kirim');

-- 6. PESANAN (relasi ONE TO MANY dari pelanggan)
INSERT INTO pesanan (id_pelanggan, tanggal_pesan, status_pesanan, total_harga) VALUES
(14, '2025-02-11', 'Diproses', 646000),
(13, '2025-06-29', 'Menunggu Pembayaran', 1300000),
(14, '2025-04-28', 'Dikirim', 750000),
(2, '2025-07-17', 'Dikirim', 471000),
(15, '2025-03-08', 'Diproses', 2220000),
(9, '2025-01-30', 'Selesai', 2635000),
(2, '2025-06-20', 'Dikirim', 1067000),
(12, '2025-03-17', 'Dibatalkan', 100000),
(15, '2025-02-14', 'Dibatalkan', 2749000),
(10, '2025-06-05', 'Dikirim', 645000),
(13, '2025-07-08', 'Diproses', 2965000),
(4, '2025-02-20', 'Diproses', 1000000),
(13, '2025-01-19', 'Selesai', 130000),
(3, '2025-06-17', 'Menunggu Pembayaran', 50000),
(3, '2025-06-28', 'Dibatalkan', 598000),
(8, '2025-06-20', 'Dibatalkan', 750000),
(14, '2025-05-02', 'Selesai', 322000),
(5, '2025-04-23', 'Menunggu Pembayaran', 1092000),
(2, '2025-02-05', 'Diproses', 700000),
(7, '2025-03-26', 'Dibatalkan', 266000),
(12, '2025-01-06', 'Dibatalkan', 495000),
(12, '2025-07-08', 'Dibatalkan', 499000),
(11, '2025-04-14', 'Diproses', 1194000),
(11, '2025-01-07', 'Menunggu Pembayaran', 396000),
(7, '2025-03-25', 'Diproses', 375000);

-- 7. DETAIL_PESANAN (tabel penghubung MANY TO MANY: pesanan <-> produk)
INSERT INTO detail_pesanan (id_pesanan, id_produk, jumlah, harga_satuan, subtotal) VALUES
(1, 2, 3, 150000, 450000),
(1, 12, 4, 49000, 196000),
(2, 3, 2, 500000, 1000000),
(2, 31, 2, 150000, 300000),
(3, 15, 2, 75000, 150000),
(3, 2, 4, 150000, 600000),
(4, 42, 4, 99000, 396000),
(4, 33, 5, 15000, 75000),
(5, 17, 5, 35000, 175000),
(5, 3, 4, 500000, 2000000),
(5, 7, 3, 15000, 45000),
(6, 13, 4, 25000, 100000),
(6, 17, 1, 35000, 35000),
(6, 3, 5, 500000, 2500000),
(7, 21, 3, 75000, 225000),
(7, 43, 5, 49000, 245000),
(7, 8, 3, 199000, 597000),
(8, 13, 4, 25000, 100000),
(9, 20, 1, 199000, 199000),
(9, 26, 3, 350000, 1050000),
(9, 36, 3, 500000, 1500000),
(10, 29, 2, 75000, 150000),
(10, 44, 5, 99000, 495000),
(11, 6, 5, 500000, 2500000),
(11, 19, 3, 150000, 450000),
(11, 33, 1, 15000, 15000),
(12, 3, 2, 500000, 1000000),
(13, 41, 2, 35000, 70000),
(13, 37, 4, 15000, 60000),
(14, 28, 2, 25000, 50000),
(15, 4, 2, 49000, 98000),
(15, 36, 1, 500000, 500000),
(16, 39, 5, 15000, 75000),
(16, 21, 5, 75000, 375000),
(16, 29, 4, 75000, 300000),
(17, 16, 3, 49000, 147000),
(17, 41, 5, 35000, 175000),
(18, 19, 3, 150000, 450000),
(18, 16, 3, 49000, 147000),
(18, 18, 5, 99000, 495000),
(19, 25, 2, 350000, 700000),
(20, 27, 2, 35000, 70000),
(20, 4, 4, 49000, 196000),
(21, 31, 3, 150000, 450000),
(21, 1, 3, 15000, 45000),
(22, 15, 4, 75000, 300000),
(22, 32, 4, 25000, 100000),
(22, 18, 1, 99000, 99000),
(23, 9, 5, 199000, 995000),
(23, 40, 1, 199000, 199000),
(24, 28, 2, 25000, 50000),
(24, 9, 1, 199000, 199000),
(24, 30, 3, 49000, 147000),
(25, 21, 4, 75000, 300000),
(25, 22, 3, 25000, 75000);

-- 8. PEMBAYARAN (relasi ONE TO ONE dengan pesanan)
INSERT INTO pembayaran (id_pesanan, metode_pembayaran, jumlah_bayar, tanggal_bayar, status_pembayaran) VALUES
(1, 'E-Wallet', 646000, '2025-02-11 12:10:00', 'Berhasil'),
(3, 'COD', 750000, '2025-04-28 12:55:00', 'Berhasil'),
(4, 'COD', 471000, '2025-07-17 08:07:00', 'Berhasil'),
(5, 'COD', 2220000, '2025-03-08 14:38:00', 'Berhasil'),
(6, 'E-Wallet', 2635000, '2025-01-30 13:27:00', 'Berhasil'),
(7, 'Kartu Kredit', 1067000, '2025-06-20 13:25:00', 'Berhasil'),
(8, 'Kartu Kredit', 100000, '2025-03-17 18:47:00', 'Gagal'),
(9, 'E-Wallet', 2749000, '2025-02-14 14:50:00', 'Gagal'),
(10, 'Kartu Kredit', 645000, '2025-06-05 20:57:00', 'Berhasil'),
(11, 'E-Wallet', 2965000, '2025-07-08 18:19:00', 'Berhasil'),
(12, 'Kartu Kredit', 1000000, '2025-02-20 17:54:00', 'Berhasil'),
(13, 'Kartu Kredit', 130000, '2025-01-19 14:15:00', 'Berhasil'),
(15, 'Kartu Kredit', 598000, '2025-06-28 10:51:00', 'Gagal'),
(16, 'Kartu Kredit', 750000, '2025-06-20 10:47:00', 'Gagal'),
(17, 'Kartu Kredit', 322000, '2025-05-02 18:15:00', 'Berhasil'),
(19, 'E-Wallet', 700000, '2025-02-05 09:26:00', 'Berhasil'),
(20, 'Kartu Kredit', 266000, '2025-03-26 20:37:00', 'Gagal'),
(21, 'Kartu Kredit', 495000, '2025-01-06 14:34:00', 'Gagal'),
(22, 'Kartu Kredit', 499000, '2025-07-08 13:42:00', 'Gagal'),
(23, 'Kartu Kredit', 1194000, '2025-04-14 17:36:00', 'Berhasil'),
(25, 'Kartu Kredit', 375000, '2025-03-25 12:53:00', 'Berhasil');

-- 9. ULASAN (tabel besar untuk kasus INDEXING, 1500 baris)
INSERT INTO ulasan (id_pelanggan, id_produk, rating, komentar, tanggal_ulasan) VALUES
(2, 31, 1, 'Kurang memuaskan', '2025-01-14'),
(6, 15, 5, 'Barang bagus sesuai deskripsi', '2025-07-13'),
(1, 16, 3, 'Barang standar, tidak istimewa', '2025-06-09'),
(3, 16, 2, 'Pengiriman agak lama', '2025-05-25'),
(4, 30, 5, 'Harga worth it', '2025-02-12'),
(10, 39, 5, 'Pengiriman cepat, mantap', '2025-07-19'),
(14, 11, 5, 'Pengiriman cepat, mantap', '2025-05-29'),
(1, 20, 4, 'Packing rapi dan aman', '2025-04-12'),
(12, 13, 2, 'Kemasan kurang rapi', '2025-01-27'),
(12, 20, 5, 'Produk sangat memuaskan', '2025-01-31'),
(13, 37, 5, 'Harga worth it', '2025-05-17'),
(7, 43, 4, 'Akan order lagi', '2025-06-15'),
(6, 1, 5, 'Responnya cepat, barang original', '2025-01-28'),
(7, 24, 5, 'Responnya cepat, barang original', '2025-07-01'),
(3, 28, 3, 'Cukup baik', '2025-06-16'),
(5, 40, 5, 'Akan order lagi', '2025-07-18'),
(8, 30, 4, 'Produk sangat memuaskan', '2025-03-10'),
(6, 16, 5, 'Pengiriman cepat, mantap', '2025-03-13'),
(15, 29, 3, 'Sesuai harga', '2025-05-26'),
(10, 43, 4, 'Barang bagus sesuai deskripsi', '2025-05-07'),
(14, 21, 3, 'Lumayan untuk harga segini', '2025-04-01'),
(13, 17, 4, 'Produk sangat memuaskan', '2025-06-29'),
(15, 18, 4, 'Akan order lagi', '2025-02-18'),
(2, 16, 5, 'Responnya cepat, barang original', '2025-05-23'),
(13, 16, 5, 'Responnya cepat, barang original', '2025-04-25'),
(13, 2, 2, 'Kemasan kurang rapi', '2025-04-14'),
(12, 16, 4, 'Produk sangat memuaskan', '2025-04-05'),
(8, 36, 4, 'Packing rapi dan aman', '2025-07-10'),
(9, 22, 4, 'Responnya cepat, barang original', '2025-03-11'),
(5, 17, 3, 'Lumayan untuk harga segini', '2025-03-22'),
(2, 35, 5, 'Kualitas oke, recommended', '2025-02-19'),
(4, 31, 3, 'Cukup baik', '2025-07-14'),
(9, 39, 4, 'Pengiriman cepat, mantap', '2025-02-19'),
(5, 15, 4, 'Sesuai ekspektasi', '2025-01-04'),
(12, 35, 2, 'Pengiriman agak lama', '2025-01-14'),
(9, 19, 5, 'Kualitas oke, recommended', '2025-06-13'),
(14, 32, 2, 'Pengiriman agak lama', '2025-05-27'),
(5, 31, 4, 'Harga worth it', '2025-02-17'),
(1, 17, 5, 'Responnya cepat, barang original', '2025-01-30'),
(14, 5, 4, 'Pengiriman cepat, mantap', '2025-05-28'),
(11, 44, 2, 'Kemasan kurang rapi', '2025-05-25'),
(5, 6, 5, 'Pengiriman cepat, mantap', '2025-05-23'),
(13, 27, 5, 'Produk sangat memuaskan', '2025-02-27'),
(13, 34, 4, 'Responnya cepat, barang original', '2025-03-18'),
(14, 38, 5, 'Sesuai ekspektasi', '2025-05-26'),
(10, 4, 5, 'Pengiriman cepat, mantap', '2025-07-15'),
(4, 41, 3, 'Barang standar, tidak istimewa', '2025-02-10'),
(4, 12, 4, 'Kualitas oke, recommended', '2025-01-01'),
(7, 29, 5, 'Responnya cepat, barang original', '2025-03-16'),
(1, 15, 4, 'Sesuai ekspektasi', '2025-06-29'),
(14, 30, 2, 'Kemasan kurang rapi', '2025-03-09'),
(13, 41, 4, 'Puas belanja disini', '2025-04-19'),
(2, 35, 3, 'Lumayan untuk harga segini', '2025-03-10'),
(14, 10, 2, 'Kemasan kurang rapi', '2025-03-20'),
(10, 37, 5, 'Responnya cepat, barang original', '2025-02-01'),
(8, 45, 4, 'Packing rapi dan aman', '2025-03-11'),
(9, 35, 4, 'Pengiriman cepat, mantap', '2025-06-03'),
(1, 28, 5, 'Produk sangat memuaskan', '2025-03-06'),
(1, 6, 3, 'Cukup baik', '2025-05-31'),
(1, 44, 5, 'Produk sangat memuaskan', '2025-01-11'),
(13, 12, 4, 'Responnya cepat, barang original', '2025-03-13'),
(3, 38, 4, 'Responnya cepat, barang original', '2025-01-24'),
(8, 23, 4, 'Harga worth it', '2025-06-21'),
(2, 11, 4, 'Responnya cepat, barang original', '2025-03-15'),
(11, 26, 5, 'Akan order lagi', '2025-01-10'),
(8, 6, 4, 'Harga worth it', '2025-01-30'),
(13, 26, 5, 'Barang bagus sesuai deskripsi', '2025-06-18'),
(14, 35, 4, 'Barang bagus sesuai deskripsi', '2025-02-18'),
(9, 24, 5, 'Responnya cepat, barang original', '2025-06-10'),
(8, 4, 3, 'Cukup baik', '2025-02-03'),
(15, 19, 4, 'Responnya cepat, barang original', '2025-02-01'),
(1, 41, 5, 'Puas belanja disini', '2025-07-01'),
(3, 20, 4, 'Akan order lagi', '2025-04-15'),
(2, 15, 5, 'Pengiriman cepat, mantap', '2025-04-29'),
(2, 42, 5, 'Responnya cepat, barang original', '2025-07-03'),
(5, 33, 5, 'Packing rapi dan aman', '2025-05-04'),
(8, 16, 4, 'Kualitas oke, recommended', '2025-04-09'),
(4, 39, 4, 'Kualitas oke, recommended', '2025-01-18'),
(5, 27, 4, 'Akan order lagi', '2025-03-10'),
(14, 1, 4, 'Sesuai ekspektasi', '2025-05-31'),
(10, 43, 4, 'Kualitas oke, recommended', '2025-04-25'),
(9, 31, 4, 'Akan order lagi', '2025-07-15'),
(9, 25, 4, 'Harga worth it', '2025-02-18'),
(12, 16, 4, 'Puas belanja disini', '2025-07-18'),
(7, 3, 4, 'Responnya cepat, barang original', '2025-06-30'),
(15, 25, 4, 'Kualitas oke, recommended', '2025-05-07'),
(1, 9, 4, 'Produk sangat memuaskan', '2025-03-26'),
(14, 7, 5, 'Responnya cepat, barang original', '2025-01-26'),
(9, 30, 1, 'Kemasan kurang rapi', '2025-04-15'),
(14, 42, 5, 'Pengiriman cepat, mantap', '2025-05-01'),
(13, 17, 4, 'Packing rapi dan aman', '2025-06-16'),
(2, 22, 5, 'Akan order lagi', '2025-04-08'),
(6, 41, 5, 'Responnya cepat, barang original', '2025-05-19'),
(1, 40, 2, 'Kurang sesuai foto', '2025-02-28'),
(12, 6, 4, 'Pengiriman cepat, mantap', '2025-07-14'),
(11, 7, 4, 'Sesuai ekspektasi', '2025-01-08'),
(1, 21, 5, 'Sesuai ekspektasi', '2025-04-02'),
(6, 28, 3, 'Cukup baik', '2025-04-16'),
(10, 44, 5, 'Kualitas oke, recommended', '2025-02-14'),
(2, 40, 5, 'Produk sangat memuaskan', '2025-06-24'),
(4, 32, 5, 'Kualitas oke, recommended', '2025-03-01'),
(8, 41, 3, 'Biasa saja', '2025-06-20'),
(1, 30, 5, 'Akan order lagi', '2025-02-10'),
(2, 29, 5, 'Produk sangat memuaskan', '2025-03-18'),
(11, 28, 5, 'Responnya cepat, barang original', '2025-03-19'),
(4, 25, 5, 'Pengiriman cepat, mantap', '2025-03-02'),
(7, 37, 4, 'Sesuai ekspektasi', '2025-06-29'),
(5, 2, 5, 'Packing rapi dan aman', '2025-03-12'),
(1, 37, 5, 'Barang bagus sesuai deskripsi', '2025-06-05'),
(12, 32, 5, 'Sesuai ekspektasi', '2025-07-18'),
(13, 15, 5, 'Harga worth it', '2025-02-26'),
(11, 13, 5, 'Kualitas oke, recommended', '2025-06-10'),
(2, 41, 5, 'Sesuai ekspektasi', '2025-04-23'),
(1, 38, 4, 'Kualitas oke, recommended', '2025-01-24'),
(15, 19, 4, 'Packing rapi dan aman', '2025-02-14'),
(4, 9, 5, 'Harga worth it', '2025-05-16'),
(9, 18, 5, 'Sesuai ekspektasi', '2025-05-04'),
(13, 19, 5, 'Harga worth it', '2025-01-30'),
(8, 5, 3, 'Lumayan untuk harga segini', '2025-06-23'),
(12, 44, 5, 'Akan order lagi', '2025-04-04'),
(2, 26, 1, 'Kurang memuaskan', '2025-02-01'),
(8, 24, 5, 'Sesuai ekspektasi', '2025-05-30'),
(7, 41, 5, 'Pengiriman cepat, mantap', '2025-06-22'),
(4, 31, 1, 'Kurang memuaskan', '2025-03-25'),
(15, 40, 3, 'Barang standar, tidak istimewa', '2025-06-12'),
(14, 30, 5, 'Sesuai ekspektasi', '2025-06-16'),
(7, 8, 3, 'Barang standar, tidak istimewa', '2025-03-19'),
(8, 8, 2, 'Kurang memuaskan', '2025-02-04'),
(7, 30, 4, 'Akan order lagi', '2025-04-18'),
(10, 10, 5, 'Pengiriman cepat, mantap', '2025-05-06'),
(10, 27, 5, 'Sesuai ekspektasi', '2025-01-09'),
(12, 24, 3, 'Sesuai harga', '2025-03-02'),
(14, 24, 2, 'Kurang sesuai foto', '2025-05-20'),
(15, 42, 4, 'Packing rapi dan aman', '2025-03-12'),
(4, 8, 5, 'Responnya cepat, barang original', '2025-01-24'),
(11, 14, 5, 'Produk sangat memuaskan', '2025-01-06'),
(1, 22, 3, 'Lumayan untuk harga segini', '2025-05-25'),
(4, 5, 5, 'Akan order lagi', '2025-02-23'),
(10, 14, 5, 'Puas belanja disini', '2025-03-26'),
(13, 10, 5, 'Produk sangat memuaskan', '2025-01-01'),
(5, 10, 5, 'Akan order lagi', '2025-03-06'),
(13, 12, 2, 'Pengiriman agak lama', '2025-02-03'),
(1, 23, 5, 'Puas belanja disini', '2025-05-31'),
(6, 2, 3, 'Barang standar, tidak istimewa', '2025-02-02'),
(12, 27, 4, 'Pengiriman cepat, mantap', '2025-05-02'),
(8, 24, 4, 'Pengiriman cepat, mantap', '2025-04-26'),
(9, 15, 5, 'Barang bagus sesuai deskripsi', '2025-07-06'),
(13, 43, 4, 'Responnya cepat, barang original', '2025-06-14'),
(1, 4, 5, 'Packing rapi dan aman', '2025-04-20'),
(11, 7, 4, 'Responnya cepat, barang original', '2025-01-19'),
(15, 6, 4, 'Kualitas oke, recommended', '2025-01-17'),
(3, 18, 5, 'Produk sangat memuaskan', '2025-05-21'),
(12, 21, 4, 'Produk sangat memuaskan', '2025-05-16'),
(5, 30, 4, 'Packing rapi dan aman', '2025-01-26'),
(13, 45, 2, 'Kurang memuaskan', '2025-07-04'),
(14, 14, 4, 'Puas belanja disini', '2025-04-16'),
(6, 30, 4, 'Pengiriman cepat, mantap', '2025-03-22'),
(7, 21, 5, 'Harga worth it', '2025-02-09'),
(11, 31, 2, 'Pengiriman agak lama', '2025-01-24'),
(7, 7, 5, 'Harga worth it', '2025-02-03'),
(9, 4, 4, 'Akan order lagi', '2025-05-24'),
(6, 43, 2, 'Kurang sesuai foto', '2025-06-20'),
(13, 28, 5, 'Barang bagus sesuai deskripsi', '2025-03-15'),
(10, 20, 4, 'Produk sangat memuaskan', '2025-05-10'),
(4, 10, 5, 'Puas belanja disini', '2025-01-28'),
(6, 36, 4, 'Sesuai ekspektasi', '2025-05-27'),
(4, 28, 5, 'Produk sangat memuaskan', '2025-06-07'),
(11, 42, 4, 'Produk sangat memuaskan', '2025-06-18'),
(14, 45, 3, 'Lumayan untuk harga segini', '2025-03-11'),
(12, 20, 5, 'Harga worth it', '2025-01-02'),
(3, 10, 4, 'Packing rapi dan aman', '2025-01-18'),
(3, 41, 5, 'Pengiriman cepat, mantap', '2025-07-11'),
(9, 14, 4, 'Responnya cepat, barang original', '2025-03-29'),
(3, 24, 4, 'Harga worth it', '2025-07-18'),
(10, 39, 2, 'Pengiriman agak lama', '2025-02-09'),
(3, 40, 1, 'Pengiriman agak lama', '2025-03-11'),
(8, 43, 4, 'Produk sangat memuaskan', '2025-04-24'),
(7, 18, 3, 'Cukup baik', '2025-01-30'),
(6, 28, 2, 'Kurang memuaskan', '2025-05-05'),
(9, 43, 4, 'Puas belanja disini', '2025-04-12'),
(10, 4, 1, 'Kurang sesuai foto', '2025-02-24'),
(13, 9, 5, 'Sesuai ekspektasi', '2025-03-25'),
(2, 1, 4, 'Packing rapi dan aman', '2025-02-14'),
(3, 25, 4, 'Puas belanja disini', '2025-05-09'),
(9, 43, 5, 'Pengiriman cepat, mantap', '2025-04-12'),
(14, 3, 4, 'Responnya cepat, barang original', '2025-01-20'),
(14, 21, 4, 'Produk sangat memuaskan', '2025-04-14'),
(12, 41, 4, 'Pengiriman cepat, mantap', '2025-04-14'),
(1, 21, 3, 'Cukup baik', '2025-04-28'),
(14, 45, 5, 'Pengiriman cepat, mantap', '2025-04-22'),
(14, 7, 3, 'Cukup baik', '2025-04-13'),
(9, 6, 4, 'Sesuai ekspektasi', '2025-07-10'),
(6, 15, 4, 'Kualitas oke, recommended', '2025-01-20'),
(9, 41, 2, 'Kurang memuaskan', '2025-02-19'),
(15, 23, 4, 'Kualitas oke, recommended', '2025-03-02'),
(2, 10, 3, 'Lumayan untuk harga segini', '2025-06-04'),
(3, 42, 2, 'Butuh perbaikan kualitas', '2025-04-29'),
(13, 37, 5, 'Responnya cepat, barang original', '2025-06-24'),
(15, 37, 5, 'Produk sangat memuaskan', '2025-03-24'),
(14, 41, 4, 'Responnya cepat, barang original', '2025-01-18'),
(8, 29, 5, 'Sesuai ekspektasi', '2025-06-01'),
(1, 23, 4, 'Sesuai ekspektasi', '2025-04-29'),
(8, 3, 2, 'Kurang sesuai foto', '2025-01-20'),
(11, 6, 5, 'Akan order lagi', '2025-04-09'),
(8, 38, 4, 'Barang bagus sesuai deskripsi', '2025-04-26'),
(15, 37, 5, 'Harga worth it', '2025-06-04'),
(8, 33, 3, 'Barang standar, tidak istimewa', '2025-04-26'),
(2, 22, 5, 'Pengiriman cepat, mantap', '2025-05-10'),
(11, 12, 1, 'Butuh perbaikan kualitas', '2025-04-23'),
(9, 34, 5, 'Harga worth it', '2025-04-06'),
(15, 19, 4, 'Harga worth it', '2025-06-23'),
(10, 4, 5, 'Harga worth it', '2025-01-17'),
(6, 7, 4, 'Packing rapi dan aman', '2025-03-14'),
(5, 43, 5, 'Produk sangat memuaskan', '2025-02-08'),
(6, 6, 4, 'Kualitas oke, recommended', '2025-03-31'),
(5, 42, 5, 'Packing rapi dan aman', '2025-02-03'),
(10, 6, 4, 'Packing rapi dan aman', '2025-06-14'),
(13, 22, 5, 'Akan order lagi', '2025-01-24'),
(11, 43, 4, 'Harga worth it', '2025-01-05'),
(6, 20, 3, 'Lumayan untuk harga segini', '2025-03-29'),
(13, 32, 3, 'Lumayan untuk harga segini', '2025-02-09'),
(2, 19, 5, 'Pengiriman cepat, mantap', '2025-05-10'),
(13, 35, 5, 'Akan order lagi', '2025-01-10'),
(11, 22, 5, 'Produk sangat memuaskan', '2025-02-03'),
(10, 25, 3, 'Lumayan untuk harga segini', '2025-06-27'),
(13, 40, 5, 'Kualitas oke, recommended', '2025-07-04'),
(8, 3, 4, 'Puas belanja disini', '2025-04-24'),
(10, 19, 5, 'Responnya cepat, barang original', '2025-03-01'),
(9, 16, 4, 'Responnya cepat, barang original', '2025-02-19'),
(6, 44, 5, 'Responnya cepat, barang original', '2025-04-29'),
(13, 19, 5, 'Akan order lagi', '2025-05-16'),
(7, 11, 5, 'Produk sangat memuaskan', '2025-02-05'),
(14, 17, 2, 'Butuh perbaikan kualitas', '2025-04-06'),
(9, 7, 5, 'Akan order lagi', '2025-02-01'),
(5, 6, 5, 'Sesuai ekspektasi', '2025-04-26'),
(15, 33, 3, 'Sesuai harga', '2025-01-24'),
(15, 15, 5, 'Harga worth it', '2025-01-07'),
(7, 4, 4, 'Harga worth it', '2025-03-02'),
(7, 6, 4, 'Barang bagus sesuai deskripsi', '2025-03-23'),
(15, 7, 5, 'Harga worth it', '2025-02-07'),
(3, 3, 4, 'Responnya cepat, barang original', '2025-06-28'),
(14, 9, 5, 'Responnya cepat, barang original', '2025-04-25'),
(10, 1, 5, 'Barang bagus sesuai deskripsi', '2025-03-07'),
(4, 10, 4, 'Produk sangat memuaskan', '2025-05-16'),
(7, 8, 5, 'Puas belanja disini', '2025-03-19'),
(2, 4, 3, 'Cukup baik', '2025-04-28'),
(2, 8, 5, 'Responnya cepat, barang original', '2025-06-02'),
(9, 2, 5, 'Produk sangat memuaskan', '2025-03-03'),
(12, 10, 4, 'Barang bagus sesuai deskripsi', '2025-06-07'),
(6, 16, 4, 'Kualitas oke, recommended', '2025-06-20'),
(11, 6, 4, 'Harga worth it', '2025-01-18'),
(9, 35, 4, 'Akan order lagi', '2025-05-22'),
(1, 25, 5, 'Barang bagus sesuai deskripsi', '2025-06-12'),
(7, 24, 3, 'Barang standar, tidak istimewa', '2025-04-02'),
(13, 5, 4, 'Pengiriman cepat, mantap', '2025-07-17'),
(10, 22, 3, 'Biasa saja', '2025-05-20'),
(6, 42, 3, 'Sesuai harga', '2025-06-28'),
(8, 41, 3, 'Lumayan untuk harga segini', '2025-01-17'),
(12, 30, 1, 'Kemasan kurang rapi', '2025-01-12'),
(13, 13, 5, 'Harga worth it', '2025-03-21'),
(9, 26, 5, 'Akan order lagi', '2025-05-02'),
(5, 3, 5, 'Puas belanja disini', '2025-03-15'),
(6, 4, 5, 'Harga worth it', '2025-03-11'),
(2, 24, 4, 'Packing rapi dan aman', '2025-07-10'),
(8, 25, 4, 'Kualitas oke, recommended', '2025-05-08'),
(12, 32, 4, 'Akan order lagi', '2025-03-10'),
(13, 6, 5, 'Pengiriman cepat, mantap', '2025-04-21'),
(10, 12, 4, 'Harga worth it', '2025-01-27'),
(2, 21, 5, 'Sesuai ekspektasi', '2025-04-25'),
(10, 28, 3, 'Sesuai harga', '2025-03-31'),
(8, 3, 5, 'Harga worth it', '2025-06-07'),
(7, 18, 5, 'Barang bagus sesuai deskripsi', '2025-01-20'),
(11, 41, 4, 'Akan order lagi', '2025-07-11'),
(11, 11, 5, 'Kualitas oke, recommended', '2025-06-05'),
(11, 29, 1, 'Pengiriman agak lama', '2025-03-02'),
(13, 42, 4, 'Packing rapi dan aman', '2025-05-26'),
(1, 39, 3, 'Sesuai harga', '2025-04-05'),
(6, 29, 5, 'Produk sangat memuaskan', '2025-02-05'),
(9, 24, 4, 'Sesuai ekspektasi', '2025-03-05'),
(2, 2, 5, 'Responnya cepat, barang original', '2025-05-13'),
(7, 36, 2, 'Kurang sesuai foto', '2025-06-30'),
(8, 14, 5, 'Sesuai ekspektasi', '2025-06-27'),
(15, 32, 3, 'Lumayan untuk harga segini', '2025-01-19'),
(8, 12, 5, 'Responnya cepat, barang original', '2025-01-23'),
(13, 44, 5, 'Harga worth it', '2025-06-20'),
(6, 5, 4, 'Sesuai ekspektasi', '2025-03-18'),
(14, 11, 5, 'Kualitas oke, recommended', '2025-04-03'),
(9, 15, 2, 'Kemasan kurang rapi', '2025-02-05'),
(4, 32, 1, 'Kurang memuaskan', '2025-05-27'),
(6, 30, 5, 'Akan order lagi', '2025-02-03'),
(10, 6, 2, 'Butuh perbaikan kualitas', '2025-07-03'),
(12, 31, 4, 'Packing rapi dan aman', '2025-05-28'),
(2, 9, 5, 'Pengiriman cepat, mantap', '2025-04-26'),
(8, 44, 4, 'Kualitas oke, recommended', '2025-07-19'),
(9, 41, 4, 'Kualitas oke, recommended', '2025-04-21'),
(9, 4, 5, 'Akan order lagi', '2025-02-09'),
(5, 11, 3, 'Lumayan untuk harga segini', '2025-03-30'),
(9, 19, 5, 'Sesuai ekspektasi', '2025-02-20'),
(11, 36, 3, 'Biasa saja', '2025-06-07'),
(9, 6, 4, 'Kualitas oke, recommended', '2025-06-01'),
(10, 10, 3, 'Cukup baik', '2025-07-04'),
(15, 39, 4, 'Produk sangat memuaskan', '2025-01-11'),
(14, 2, 2, 'Kurang memuaskan', '2025-03-09'),
(11, 14, 5, 'Packing rapi dan aman', '2025-06-08'),
(11, 2, 4, 'Akan order lagi', '2025-03-16'),
(11, 20, 4, 'Packing rapi dan aman', '2025-03-18'),
(8, 5, 5, 'Kualitas oke, recommended', '2025-04-23'),
(7, 31, 4, 'Harga worth it', '2025-06-05'),
(3, 21, 5, 'Harga worth it', '2025-07-07'),
(14, 23, 5, 'Kualitas oke, recommended', '2025-07-14'),
(6, 33, 4, 'Harga worth it', '2025-03-03'),
(8, 8, 3, 'Lumayan untuk harga segini', '2025-02-06'),
(2, 4, 4, 'Packing rapi dan aman', '2025-06-07'),
(7, 16, 5, 'Kualitas oke, recommended', '2025-03-25'),
(15, 37, 5, 'Puas belanja disini', '2025-07-15'),
(3, 32, 5, 'Responnya cepat, barang original', '2025-05-08'),
(15, 20, 4, 'Pengiriman cepat, mantap', '2025-04-11'),
(9, 30, 5, 'Puas belanja disini', '2025-05-30'),
(6, 4, 2, 'Butuh perbaikan kualitas', '2025-06-02'),
(15, 42, 5, 'Sesuai ekspektasi', '2025-05-18'),
(1, 7, 4, 'Sesuai ekspektasi', '2025-07-06'),
(6, 26, 4, 'Packing rapi dan aman', '2025-01-14'),
(10, 36, 3, 'Cukup baik', '2025-03-15'),
(2, 25, 4, 'Akan order lagi', '2025-03-13'),
(14, 40, 5, 'Pengiriman cepat, mantap', '2025-02-02'),
(2, 26, 4, 'Harga worth it', '2025-05-23'),
(6, 10, 3, 'Cukup baik', '2025-04-13'),
(9, 3, 1, 'Kemasan kurang rapi', '2025-07-02'),
(6, 31, 4, 'Kualitas oke, recommended', '2025-06-05'),
(15, 33, 3, 'Cukup baik', '2025-03-23'),
(3, 26, 5, 'Sesuai ekspektasi', '2025-06-01'),
(6, 33, 5, 'Akan order lagi', '2025-05-06'),
(12, 37, 4, 'Barang bagus sesuai deskripsi', '2025-04-05'),
(6, 44, 2, 'Butuh perbaikan kualitas', '2025-05-30'),
(5, 45, 5, 'Produk sangat memuaskan', '2025-05-02'),
(5, 42, 5, 'Produk sangat memuaskan', '2025-05-28'),
(4, 4, 4, 'Kualitas oke, recommended', '2025-05-15'),
(11, 40, 5, 'Packing rapi dan aman', '2025-02-07'),
(14, 44, 3, 'Cukup baik', '2025-06-29'),
(2, 13, 1, 'Kurang sesuai foto', '2025-04-18'),
(3, 27, 5, 'Packing rapi dan aman', '2025-05-09'),
(13, 40, 5, 'Barang bagus sesuai deskripsi', '2025-06-30'),
(3, 34, 3, 'Biasa saja', '2025-06-19'),
(8, 34, 4, 'Kualitas oke, recommended', '2025-04-28'),
(15, 35, 4, 'Harga worth it', '2025-06-23'),
(13, 44, 5, 'Sesuai ekspektasi', '2025-06-06'),
(8, 13, 5, 'Sesuai ekspektasi', '2025-05-23'),
(5, 15, 5, 'Sesuai ekspektasi', '2025-07-17'),
(5, 14, 5, 'Responnya cepat, barang original', '2025-03-23'),
(8, 23, 4, 'Sesuai ekspektasi', '2025-03-15'),
(2, 37, 5, 'Packing rapi dan aman', '2025-04-12'),
(14, 23, 5, 'Kualitas oke, recommended', '2025-03-16'),
(1, 19, 5, 'Pengiriman cepat, mantap', '2025-03-30'),
(15, 29, 5, 'Responnya cepat, barang original', '2025-02-24'),
(4, 35, 3, 'Cukup baik', '2025-06-28'),
(5, 9, 2, 'Kurang memuaskan', '2025-03-03'),
(4, 4, 5, 'Akan order lagi', '2025-02-27'),
(11, 15, 2, 'Butuh perbaikan kualitas', '2025-03-26'),
(12, 31, 2, 'Kemasan kurang rapi', '2025-01-02'),
(9, 11, 4, 'Responnya cepat, barang original', '2025-05-03'),
(11, 13, 5, 'Sesuai ekspektasi', '2025-03-24'),
(5, 42, 2, 'Pengiriman agak lama', '2025-06-16'),
(10, 15, 4, 'Barang bagus sesuai deskripsi', '2025-02-14'),
(7, 12, 5, 'Barang bagus sesuai deskripsi', '2025-04-12'),
(13, 32, 3, 'Biasa saja', '2025-01-10'),
(1, 20, 4, 'Pengiriman cepat, mantap', '2025-03-27'),
(5, 30, 5, 'Akan order lagi', '2025-05-15'),
(8, 9, 5, 'Responnya cepat, barang original', '2025-03-11'),
(4, 8, 4, 'Responnya cepat, barang original', '2025-06-15'),
(5, 12, 1, 'Kurang sesuai foto', '2025-03-17'),
(10, 44, 5, 'Kualitas oke, recommended', '2025-06-06'),
(14, 41, 5, 'Packing rapi dan aman', '2025-05-12'),
(6, 6, 4, 'Pengiriman cepat, mantap', '2025-02-17'),
(3, 31, 4, 'Puas belanja disini', '2025-01-02'),
(5, 25, 3, 'Biasa saja', '2025-03-26'),
(5, 38, 5, 'Barang bagus sesuai deskripsi', '2025-03-08'),
(11, 24, 5, 'Barang bagus sesuai deskripsi', '2025-06-20'),
(2, 30, 4, 'Packing rapi dan aman', '2025-06-25'),
(9, 20, 5, 'Sesuai ekspektasi', '2025-04-05'),
(10, 15, 3, 'Lumayan untuk harga segini', '2025-05-03'),
(3, 30, 5, 'Produk sangat memuaskan', '2025-04-06'),
(7, 45, 4, 'Responnya cepat, barang original', '2025-07-13'),
(9, 43, 5, 'Puas belanja disini', '2025-06-24'),
(13, 39, 5, 'Pengiriman cepat, mantap', '2025-05-15'),
(8, 34, 5, 'Pengiriman cepat, mantap', '2025-05-25'),
(2, 4, 5, 'Akan order lagi', '2025-02-21'),
(10, 35, 3, 'Biasa saja', '2025-05-14'),
(8, 8, 5, 'Produk sangat memuaskan', '2025-05-06'),
(2, 33, 4, 'Barang bagus sesuai deskripsi', '2025-04-27'),
(3, 33, 4, 'Produk sangat memuaskan', '2025-01-15'),
(9, 30, 5, 'Sesuai ekspektasi', '2025-07-05'),
(1, 26, 3, 'Barang standar, tidak istimewa', '2025-07-10'),
(4, 38, 2, 'Butuh perbaikan kualitas', '2025-03-30'),
(12, 5, 4, 'Barang bagus sesuai deskripsi', '2025-01-18'),
(15, 31, 1, 'Butuh perbaikan kualitas', '2025-02-16'),
(13, 9, 5, 'Packing rapi dan aman', '2025-04-06'),
(15, 25, 4, 'Packing rapi dan aman', '2025-04-07'),
(2, 44, 5, 'Akan order lagi', '2025-02-04'),
(11, 23, 2, 'Kurang memuaskan', '2025-04-11'),
(9, 9, 5, 'Puas belanja disini', '2025-01-01'),
(13, 2, 5, 'Responnya cepat, barang original', '2025-06-22'),
(12, 35, 4, 'Packing rapi dan aman', '2025-02-28'),
(4, 30, 4, 'Sesuai ekspektasi', '2025-02-18'),
(15, 8, 1, 'Butuh perbaikan kualitas', '2025-06-07'),
(13, 2, 3, 'Barang standar, tidak istimewa', '2025-01-26'),
(10, 3, 4, 'Barang bagus sesuai deskripsi', '2025-03-04'),
(12, 3, 4, 'Puas belanja disini', '2025-05-19'),
(4, 4, 3, 'Biasa saja', '2025-03-01'),
(14, 37, 4, 'Produk sangat memuaskan', '2025-07-17'),
(11, 21, 3, 'Lumayan untuk harga segini', '2025-06-19'),
(9, 15, 4, 'Sesuai ekspektasi', '2025-01-16'),
(9, 38, 5, 'Kualitas oke, recommended', '2025-06-10'),
(11, 28, 4, 'Barang bagus sesuai deskripsi', '2025-03-30'),
(11, 43, 4, 'Akan order lagi', '2025-03-23'),
(12, 27, 4, 'Sesuai ekspektasi', '2025-04-07'),
(3, 35, 4, 'Puas belanja disini', '2025-03-18'),
(14, 10, 5, 'Barang bagus sesuai deskripsi', '2025-05-24'),
(7, 27, 4, 'Kualitas oke, recommended', '2025-04-10'),
(4, 17, 3, 'Barang standar, tidak istimewa', '2025-04-26'),
(14, 24, 2, 'Kemasan kurang rapi', '2025-01-14'),
(5, 25, 5, 'Produk sangat memuaskan', '2025-01-11'),
(14, 5, 3, 'Cukup baik', '2025-07-05'),
(11, 36, 3, 'Lumayan untuk harga segini', '2025-03-27'),
(5, 1, 3, 'Lumayan untuk harga segini', '2025-07-09'),
(2, 31, 5, 'Produk sangat memuaskan', '2025-06-30'),
(4, 26, 5, 'Akan order lagi', '2025-03-24'),
(13, 19, 4, 'Akan order lagi', '2025-06-16'),
(6, 20, 3, 'Cukup baik', '2025-05-08'),
(8, 7, 5, 'Responnya cepat, barang original', '2025-07-14'),
(14, 21, 5, 'Harga worth it', '2025-03-22'),
(7, 3, 4, 'Puas belanja disini', '2025-07-09'),
(3, 2, 3, 'Cukup baik', '2025-05-29'),
(12, 27, 4, 'Puas belanja disini', '2025-03-26'),
(4, 25, 4, 'Puas belanja disini', '2025-05-08'),
(9, 42, 5, 'Harga worth it', '2025-03-07'),
(13, 32, 5, 'Responnya cepat, barang original', '2025-04-28'),
(3, 23, 3, 'Cukup baik', '2025-05-06'),
(3, 35, 5, 'Barang bagus sesuai deskripsi', '2025-05-15'),
(1, 5, 5, 'Barang bagus sesuai deskripsi', '2025-07-15'),
(1, 27, 3, 'Lumayan untuk harga segini', '2025-01-18'),
(12, 10, 1, 'Kurang memuaskan', '2025-04-27'),
(6, 4, 5, 'Produk sangat memuaskan', '2025-05-04'),
(11, 32, 1, 'Kurang memuaskan', '2025-05-22'),
(7, 1, 1, 'Kurang sesuai foto', '2025-05-18'),
(5, 2, 4, 'Packing rapi dan aman', '2025-02-15'),
(2, 7, 4, 'Puas belanja disini', '2025-02-19'),
(10, 34, 3, 'Biasa saja', '2025-03-10'),
(13, 26, 2, 'Butuh perbaikan kualitas', '2025-04-28'),
(10, 16, 5, 'Puas belanja disini', '2025-03-18'),
(11, 6, 5, 'Barang bagus sesuai deskripsi', '2025-01-24'),
(7, 25, 4, 'Responnya cepat, barang original', '2025-01-15'),
(11, 1, 5, 'Pengiriman cepat, mantap', '2025-05-08'),
(14, 28, 5, 'Harga worth it', '2025-05-25'),
(14, 7, 5, 'Barang bagus sesuai deskripsi', '2025-02-28'),
(4, 45, 5, 'Responnya cepat, barang original', '2025-03-11'),
(1, 5, 5, 'Sesuai ekspektasi', '2025-05-20'),
(10, 43, 1, 'Kurang sesuai foto', '2025-01-05'),
(4, 38, 3, 'Sesuai harga', '2025-01-20'),
(5, 11, 4, 'Produk sangat memuaskan', '2025-04-10'),
(11, 35, 4, 'Kualitas oke, recommended', '2025-06-26'),
(12, 6, 4, 'Harga worth it', '2025-01-14'),
(2, 28, 3, 'Barang standar, tidak istimewa', '2025-03-29'),
(10, 40, 5, 'Packing rapi dan aman', '2025-07-18'),
(6, 2, 5, 'Responnya cepat, barang original', '2025-05-06'),
(4, 23, 4, 'Packing rapi dan aman', '2025-04-21'),
(3, 44, 4, 'Packing rapi dan aman', '2025-01-22'),
(13, 40, 4, 'Puas belanja disini', '2025-07-02'),
(2, 6, 3, 'Sesuai harga', '2025-07-02'),
(13, 41, 3, 'Sesuai harga', '2025-03-23'),
(6, 7, 2, 'Kurang sesuai foto', '2025-04-24'),
(6, 18, 2, 'Pengiriman agak lama', '2025-02-17'),
(7, 29, 4, 'Akan order lagi', '2025-04-15'),
(2, 2, 2, 'Kurang memuaskan', '2025-01-24'),
(10, 39, 5, 'Packing rapi dan aman', '2025-01-04'),
(5, 27, 4, 'Pengiriman cepat, mantap', '2025-07-05'),
(15, 36, 5, 'Puas belanja disini', '2025-05-27'),
(9, 11, 5, 'Kualitas oke, recommended', '2025-02-05'),
(5, 20, 3, 'Lumayan untuk harga segini', '2025-01-17'),
(3, 28, 3, 'Biasa saja', '2025-05-04'),
(13, 5, 4, 'Puas belanja disini', '2025-07-04'),
(11, 32, 4, 'Puas belanja disini', '2025-04-28'),
(2, 9, 4, 'Packing rapi dan aman', '2025-03-27'),
(14, 40, 4, 'Harga worth it', '2025-04-23'),
(6, 28, 5, 'Produk sangat memuaskan', '2025-02-04'),
(5, 21, 5, 'Puas belanja disini', '2025-05-03'),
(6, 12, 5, 'Harga worth it', '2025-03-16'),
(12, 45, 5, 'Produk sangat memuaskan', '2025-07-20'),
(4, 21, 4, 'Packing rapi dan aman', '2025-04-04'),
(2, 37, 3, 'Cukup baik', '2025-02-16'),
(11, 36, 1, 'Butuh perbaikan kualitas', '2025-07-01'),
(4, 29, 5, 'Pengiriman cepat, mantap', '2025-04-15'),
(11, 32, 3, 'Biasa saja', '2025-03-03'),
(5, 43, 3, 'Sesuai harga', '2025-04-07'),
(2, 29, 5, 'Responnya cepat, barang original', '2025-05-30'),
(7, 35, 4, 'Packing rapi dan aman', '2025-05-20'),
(1, 24, 5, 'Akan order lagi', '2025-06-02'),
(11, 6, 2, 'Kemasan kurang rapi', '2025-06-18'),
(11, 23, 3, 'Cukup baik', '2025-01-12'),
(10, 42, 5, 'Packing rapi dan aman', '2025-07-12'),
(6, 28, 2, 'Pengiriman agak lama', '2025-03-08');

INSERT INTO ulasan (id_pelanggan, id_produk, rating, komentar, tanggal_ulasan) VALUES
(4, 33, 5, 'Akan order lagi', '2025-05-29'),
(12, 37, 3, 'Biasa saja', '2025-04-11'),
(8, 44, 4, 'Akan order lagi', '2025-02-08'),
(6, 2, 4, 'Sesuai ekspektasi', '2025-04-17'),
(15, 6, 2, 'Kemasan kurang rapi', '2025-03-31'),
(5, 22, 4, 'Puas belanja disini', '2025-05-14'),
(8, 23, 4, 'Responnya cepat, barang original', '2025-07-04'),
(12, 29, 4, 'Sesuai ekspektasi', '2025-01-12'),
(13, 8, 1, 'Kurang sesuai foto', '2025-06-15'),
(2, 44, 5, 'Puas belanja disini', '2025-05-13'),
(3, 36, 3, 'Cukup baik', '2025-04-20'),
(8, 15, 5, 'Kualitas oke, recommended', '2025-02-17'),
(11, 43, 4, 'Barang bagus sesuai deskripsi', '2025-07-08'),
(10, 13, 4, 'Packing rapi dan aman', '2025-04-10'),
(1, 14, 3, 'Barang standar, tidak istimewa', '2025-05-28'),
(2, 35, 3, 'Biasa saja', '2025-02-20'),
(8, 8, 3, 'Sesuai harga', '2025-05-16'),
(11, 21, 4, 'Produk sangat memuaskan', '2025-04-11'),
(10, 8, 4, 'Responnya cepat, barang original', '2025-06-08'),
(3, 44, 5, 'Sesuai ekspektasi', '2025-06-07'),
(10, 6, 5, 'Harga worth it', '2025-01-31'),
(4, 20, 2, 'Kurang sesuai foto', '2025-06-27'),
(3, 33, 4, 'Produk sangat memuaskan', '2025-02-05'),
(10, 25, 4, 'Responnya cepat, barang original', '2025-06-12'),
(9, 45, 5, 'Kualitas oke, recommended', '2025-05-23'),
(3, 32, 4, 'Kualitas oke, recommended', '2025-03-22'),
(14, 29, 5, 'Harga worth it', '2025-01-03'),
(8, 9, 3, 'Sesuai harga', '2025-05-24'),
(9, 42, 4, 'Responnya cepat, barang original', '2025-04-17'),
(12, 29, 4, 'Pengiriman cepat, mantap', '2025-05-25'),
(1, 15, 4, 'Sesuai ekspektasi', '2025-02-27'),
(9, 19, 3, 'Sesuai harga', '2025-05-25'),
(12, 32, 4, 'Pengiriman cepat, mantap', '2025-05-27'),
(2, 18, 5, 'Harga worth it', '2025-05-19'),
(14, 3, 5, 'Responnya cepat, barang original', '2025-05-20'),
(4, 28, 2, 'Kemasan kurang rapi', '2025-03-18'),
(14, 3, 4, 'Harga worth it', '2025-01-23'),
(8, 8, 5, 'Puas belanja disini', '2025-02-23'),
(13, 38, 5, 'Produk sangat memuaskan', '2025-06-11'),
(7, 11, 5, 'Puas belanja disini', '2025-02-22'),
(13, 4, 4, 'Akan order lagi', '2025-03-13'),
(10, 35, 3, 'Biasa saja', '2025-03-16'),
(10, 18, 5, 'Akan order lagi', '2025-06-23'),
(14, 7, 3, 'Sesuai harga', '2025-01-16'),
(5, 42, 2, 'Kemasan kurang rapi', '2025-03-05'),
(3, 21, 5, 'Packing rapi dan aman', '2025-05-06'),
(3, 37, 5, 'Packing rapi dan aman', '2025-04-07'),
(8, 5, 5, 'Pengiriman cepat, mantap', '2025-04-14'),
(9, 18, 5, 'Harga worth it', '2025-04-27'),
(8, 21, 4, 'Pengiriman cepat, mantap', '2025-07-07'),
(8, 41, 5, 'Harga worth it', '2025-01-17'),
(13, 35, 4, 'Packing rapi dan aman', '2025-02-24'),
(8, 18, 4, 'Sesuai ekspektasi', '2025-03-28'),
(9, 37, 3, 'Sesuai harga', '2025-03-29'),
(15, 44, 5, 'Barang bagus sesuai deskripsi', '2025-01-26'),
(11, 30, 1, 'Kemasan kurang rapi', '2025-04-23'),
(8, 1, 5, 'Packing rapi dan aman', '2025-02-21'),
(12, 9, 5, 'Sesuai ekspektasi', '2025-02-10'),
(14, 18, 2, 'Kurang sesuai foto', '2025-03-06'),
(2, 24, 5, 'Kualitas oke, recommended', '2025-01-14'),
(7, 41, 4, 'Puas belanja disini', '2025-04-20'),
(11, 6, 5, 'Barang bagus sesuai deskripsi', '2025-02-24'),
(8, 5, 3, 'Lumayan untuk harga segini', '2025-05-13'),
(11, 29, 1, 'Kurang sesuai foto', '2025-01-31'),
(14, 28, 5, 'Responnya cepat, barang original', '2025-01-19'),
(4, 25, 2, 'Pengiriman agak lama', '2025-01-27'),
(6, 24, 5, 'Kualitas oke, recommended', '2025-04-08'),
(13, 9, 5, 'Kualitas oke, recommended', '2025-01-18'),
(9, 37, 1, 'Kemasan kurang rapi', '2025-04-23'),
(6, 14, 5, 'Kualitas oke, recommended', '2025-04-16'),
(10, 44, 4, 'Puas belanja disini', '2025-01-23'),
(15, 7, 3, 'Barang standar, tidak istimewa', '2025-05-31'),
(12, 25, 4, 'Packing rapi dan aman', '2025-03-22'),
(13, 9, 3, 'Barang standar, tidak istimewa', '2025-03-05'),
(9, 39, 5, 'Produk sangat memuaskan', '2025-03-14'),
(13, 45, 1, 'Kurang sesuai foto', '2025-02-22'),
(9, 39, 4, 'Packing rapi dan aman', '2025-03-17'),
(11, 4, 5, 'Puas belanja disini', '2025-05-07'),
(7, 8, 3, 'Cukup baik', '2025-01-19'),
(9, 1, 5, 'Harga worth it', '2025-02-03'),
(7, 37, 4, 'Akan order lagi', '2025-06-24'),
(3, 31, 5, 'Pengiriman cepat, mantap', '2025-01-05'),
(10, 5, 1, 'Kemasan kurang rapi', '2025-01-11'),
(15, 4, 5, 'Packing rapi dan aman', '2025-05-10'),
(5, 41, 5, 'Packing rapi dan aman', '2025-04-19'),
(12, 26, 2, 'Kurang memuaskan', '2025-05-18'),
(10, 10, 3, 'Biasa saja', '2025-01-21'),
(9, 14, 5, 'Kualitas oke, recommended', '2025-05-18'),
(6, 26, 4, 'Pengiriman cepat, mantap', '2025-03-21'),
(12, 28, 5, 'Puas belanja disini', '2025-01-15'),
(4, 6, 5, 'Pengiriman cepat, mantap', '2025-04-27'),
(10, 39, 2, 'Kemasan kurang rapi', '2025-01-31'),
(1, 9, 5, 'Kualitas oke, recommended', '2025-05-08'),
(6, 34, 4, 'Sesuai ekspektasi', '2025-02-12'),
(6, 9, 5, 'Sesuai ekspektasi', '2025-07-07'),
(15, 8, 5, 'Barang bagus sesuai deskripsi', '2025-03-27'),
(13, 28, 3, 'Barang standar, tidak istimewa', '2025-03-09'),
(12, 37, 5, 'Responnya cepat, barang original', '2025-04-27'),
(9, 24, 2, 'Kurang memuaskan', '2025-02-12'),
(6, 11, 3, 'Barang standar, tidak istimewa', '2025-05-27'),
(11, 8, 3, 'Cukup baik', '2025-01-01'),
(1, 1, 3, 'Sesuai harga', '2025-04-04'),
(7, 10, 3, 'Barang standar, tidak istimewa', '2025-05-22'),
(13, 42, 4, 'Harga worth it', '2025-03-05'),
(7, 21, 3, 'Barang standar, tidak istimewa', '2025-05-27'),
(6, 8, 4, 'Barang bagus sesuai deskripsi', '2025-02-15'),
(4, 34, 5, 'Packing rapi dan aman', '2025-01-18'),
(15, 30, 5, 'Sesuai ekspektasi', '2025-03-25'),
(2, 36, 4, 'Harga worth it', '2025-02-21'),
(5, 37, 5, 'Produk sangat memuaskan', '2025-03-04'),
(8, 24, 4, 'Responnya cepat, barang original', '2025-07-17'),
(13, 13, 5, 'Akan order lagi', '2025-07-14'),
(13, 16, 3, 'Sesuai harga', '2025-01-07'),
(4, 35, 4, 'Barang bagus sesuai deskripsi', '2025-03-27'),
(1, 43, 4, 'Sesuai ekspektasi', '2025-01-27'),
(4, 34, 5, 'Packing rapi dan aman', '2025-05-06'),
(1, 10, 5, 'Pengiriman cepat, mantap', '2025-01-12'),
(15, 15, 5, 'Akan order lagi', '2025-04-16'),
(12, 24, 4, 'Pengiriman cepat, mantap', '2025-05-29'),
(2, 33, 3, 'Sesuai harga', '2025-01-20'),
(10, 37, 2, 'Kemasan kurang rapi', '2025-03-02'),
(5, 17, 5, 'Packing rapi dan aman', '2025-06-29'),
(14, 21, 4, 'Sesuai ekspektasi', '2025-03-01'),
(2, 13, 3, 'Cukup baik', '2025-01-28'),
(3, 7, 3, 'Sesuai harga', '2025-03-22'),
(7, 8, 4, 'Puas belanja disini', '2025-04-26'),
(5, 30, 3, 'Barang standar, tidak istimewa', '2025-01-24'),
(3, 44, 4, 'Produk sangat memuaskan', '2025-01-11'),
(4, 21, 3, 'Lumayan untuk harga segini', '2025-04-02'),
(7, 33, 1, 'Kurang sesuai foto', '2025-03-08'),
(14, 12, 1, 'Butuh perbaikan kualitas', '2025-04-26'),
(9, 36, 3, 'Sesuai harga', '2025-01-27'),
(13, 9, 2, 'Pengiriman agak lama', '2025-07-19'),
(4, 9, 3, 'Sesuai harga', '2025-04-06'),
(11, 41, 5, 'Pengiriman cepat, mantap', '2025-05-30'),
(10, 17, 5, 'Pengiriman cepat, mantap', '2025-01-06'),
(2, 13, 5, 'Responnya cepat, barang original', '2025-02-02'),
(2, 22, 2, 'Butuh perbaikan kualitas', '2025-01-13'),
(3, 37, 4, 'Packing rapi dan aman', '2025-05-08'),
(1, 25, 5, 'Kualitas oke, recommended', '2025-04-01'),
(4, 12, 3, 'Sesuai harga', '2025-02-08'),
(1, 40, 5, 'Puas belanja disini', '2025-06-15'),
(5, 32, 4, 'Akan order lagi', '2025-05-03'),
(1, 6, 3, 'Lumayan untuk harga segini', '2025-04-18'),
(4, 42, 5, 'Akan order lagi', '2025-03-05'),
(11, 35, 5, 'Packing rapi dan aman', '2025-07-20'),
(12, 23, 4, 'Responnya cepat, barang original', '2025-03-30'),
(15, 37, 4, 'Packing rapi dan aman', '2025-03-11'),
(3, 2, 4, 'Puas belanja disini', '2025-01-08'),
(15, 18, 2, 'Butuh perbaikan kualitas', '2025-05-16'),
(6, 38, 5, 'Kualitas oke, recommended', '2025-01-26'),
(4, 43, 3, 'Cukup baik', '2025-07-08'),
(1, 15, 4, 'Packing rapi dan aman', '2025-04-01'),
(15, 12, 3, 'Cukup baik', '2025-03-23'),
(13, 45, 4, 'Produk sangat memuaskan', '2025-01-08'),
(12, 45, 4, 'Produk sangat memuaskan', '2025-05-25'),
(3, 37, 5, 'Responnya cepat, barang original', '2025-05-19'),
(5, 12, 4, 'Pengiriman cepat, mantap', '2025-01-15'),
(4, 39, 3, 'Cukup baik', '2025-05-03'),
(1, 22, 5, 'Puas belanja disini', '2025-02-03'),
(6, 12, 5, 'Harga worth it', '2025-01-16'),
(1, 10, 4, 'Kualitas oke, recommended', '2025-07-18'),
(2, 34, 5, 'Pengiriman cepat, mantap', '2025-04-06'),
(12, 43, 4, 'Pengiriman cepat, mantap', '2025-03-28'),
(5, 21, 3, 'Lumayan untuk harga segini', '2025-07-07'),
(7, 41, 5, 'Harga worth it', '2025-02-14'),
(12, 36, 5, 'Produk sangat memuaskan', '2025-04-02'),
(4, 43, 4, 'Kualitas oke, recommended', '2025-04-07'),
(5, 45, 4, 'Kualitas oke, recommended', '2025-07-06'),
(1, 45, 5, 'Packing rapi dan aman', '2025-07-17'),
(10, 3, 3, 'Biasa saja', '2025-06-06'),
(4, 41, 4, 'Responnya cepat, barang original', '2025-02-06'),
(6, 5, 3, 'Biasa saja', '2025-02-12'),
(11, 6, 5, 'Harga worth it', '2025-04-25'),
(1, 17, 3, 'Barang standar, tidak istimewa', '2025-03-31'),
(5, 7, 5, 'Barang bagus sesuai deskripsi', '2025-04-09'),
(8, 27, 5, 'Packing rapi dan aman', '2025-05-07'),
(15, 25, 4, 'Packing rapi dan aman', '2025-01-26'),
(14, 31, 5, 'Produk sangat memuaskan', '2025-06-16'),
(13, 44, 3, 'Sesuai harga', '2025-01-19'),
(13, 3, 4, 'Harga worth it', '2025-03-08'),
(2, 5, 4, 'Packing rapi dan aman', '2025-02-11'),
(12, 5, 4, 'Pengiriman cepat, mantap', '2025-03-28'),
(10, 40, 5, 'Barang bagus sesuai deskripsi', '2025-04-21'),
(11, 11, 5, 'Packing rapi dan aman', '2025-02-10'),
(1, 7, 4, 'Puas belanja disini', '2025-04-15'),
(12, 36, 5, 'Akan order lagi', '2025-03-09'),
(11, 19, 4, 'Pengiriman cepat, mantap', '2025-01-13'),
(7, 37, 4, 'Responnya cepat, barang original', '2025-02-09'),
(1, 24, 1, 'Pengiriman agak lama', '2025-03-17'),
(14, 43, 5, 'Responnya cepat, barang original', '2025-02-21'),
(2, 2, 3, 'Biasa saja', '2025-01-21'),
(8, 8, 4, 'Packing rapi dan aman', '2025-05-01'),
(8, 43, 3, 'Cukup baik', '2025-04-10'),
(3, 24, 5, 'Harga worth it', '2025-02-17'),
(8, 3, 3, 'Sesuai harga', '2025-03-09'),
(4, 18, 4, 'Kualitas oke, recommended', '2025-07-12'),
(12, 43, 2, 'Kurang sesuai foto', '2025-05-19'),
(7, 38, 3, 'Barang standar, tidak istimewa', '2025-04-10'),
(14, 34, 4, 'Akan order lagi', '2025-06-25'),
(14, 31, 4, 'Puas belanja disini', '2025-05-02'),
(5, 6, 4, 'Barang bagus sesuai deskripsi', '2025-05-09'),
(10, 34, 5, 'Produk sangat memuaskan', '2025-02-07'),
(2, 29, 3, 'Lumayan untuk harga segini', '2025-02-24'),
(13, 13, 2, 'Butuh perbaikan kualitas', '2025-01-21'),
(11, 28, 3, 'Lumayan untuk harga segini', '2025-06-02'),
(5, 21, 5, 'Pengiriman cepat, mantap', '2025-01-23'),
(7, 36, 4, 'Harga worth it', '2025-03-12'),
(9, 30, 5, 'Barang bagus sesuai deskripsi', '2025-06-29'),
(10, 38, 4, 'Packing rapi dan aman', '2025-01-29'),
(7, 10, 3, 'Cukup baik', '2025-05-30'),
(13, 7, 5, 'Produk sangat memuaskan', '2025-07-19'),
(2, 19, 5, 'Harga worth it', '2025-04-16'),
(5, 25, 5, 'Produk sangat memuaskan', '2025-06-05'),
(8, 3, 3, 'Sesuai harga', '2025-02-06'),
(10, 39, 5, 'Packing rapi dan aman', '2025-01-10'),
(7, 22, 5, 'Barang bagus sesuai deskripsi', '2025-07-10'),
(8, 18, 5, 'Barang bagus sesuai deskripsi', '2025-03-28'),
(14, 20, 4, 'Responnya cepat, barang original', '2025-06-28'),
(11, 7, 5, 'Puas belanja disini', '2025-02-04'),
(5, 29, 5, 'Harga worth it', '2025-03-10'),
(12, 27, 5, 'Pengiriman cepat, mantap', '2025-02-18'),
(8, 14, 5, 'Packing rapi dan aman', '2025-07-09'),
(8, 34, 5, 'Barang bagus sesuai deskripsi', '2025-05-12'),
(13, 11, 2, 'Kurang memuaskan', '2025-04-14'),
(3, 34, 5, 'Barang bagus sesuai deskripsi', '2025-02-14'),
(4, 13, 5, 'Puas belanja disini', '2025-01-09'),
(8, 4, 5, 'Puas belanja disini', '2025-03-12'),
(6, 30, 4, 'Pengiriman cepat, mantap', '2025-06-24'),
(1, 16, 4, 'Produk sangat memuaskan', '2025-04-25'),
(3, 31, 4, 'Harga worth it', '2025-03-30'),
(3, 17, 5, 'Pengiriman cepat, mantap', '2025-03-14'),
(1, 25, 1, 'Kurang memuaskan', '2025-07-19'),
(4, 15, 5, 'Puas belanja disini', '2025-03-10'),
(11, 27, 4, 'Barang bagus sesuai deskripsi', '2025-05-02'),
(15, 9, 5, 'Produk sangat memuaskan', '2025-01-03'),
(4, 17, 5, 'Sesuai ekspektasi', '2025-07-02'),
(12, 42, 3, 'Sesuai harga', '2025-03-31'),
(8, 17, 3, 'Biasa saja', '2025-06-23'),
(9, 40, 4, 'Pengiriman cepat, mantap', '2025-01-02'),
(9, 43, 5, 'Harga worth it', '2025-05-24'),
(11, 39, 5, 'Sesuai ekspektasi', '2025-06-25'),
(2, 31, 2, 'Kurang sesuai foto', '2025-06-13'),
(6, 18, 3, 'Biasa saja', '2025-02-18'),
(3, 34, 5, 'Barang bagus sesuai deskripsi', '2025-06-03'),
(7, 43, 4, 'Kualitas oke, recommended', '2025-07-04'),
(1, 42, 4, 'Sesuai ekspektasi', '2025-03-08'),
(15, 27, 4, 'Barang bagus sesuai deskripsi', '2025-05-30'),
(12, 37, 5, 'Harga worth it', '2025-07-05'),
(12, 15, 5, 'Responnya cepat, barang original', '2025-06-21'),
(6, 33, 4, 'Kualitas oke, recommended', '2025-06-18'),
(15, 36, 3, 'Barang standar, tidak istimewa', '2025-05-01'),
(3, 17, 5, 'Akan order lagi', '2025-07-15'),
(15, 12, 5, 'Harga worth it', '2025-06-17'),
(2, 15, 4, 'Sesuai ekspektasi', '2025-04-18'),
(13, 22, 4, 'Produk sangat memuaskan', '2025-03-17'),
(8, 8, 4, 'Produk sangat memuaskan', '2025-05-29'),
(10, 5, 4, 'Puas belanja disini', '2025-05-09'),
(2, 44, 4, 'Sesuai ekspektasi', '2025-04-16'),
(1, 10, 3, 'Lumayan untuk harga segini', '2025-03-29'),
(7, 37, 5, 'Responnya cepat, barang original', '2025-02-06'),
(6, 12, 5, 'Responnya cepat, barang original', '2025-03-27'),
(11, 12, 4, 'Barang bagus sesuai deskripsi', '2025-01-02'),
(8, 18, 3, 'Lumayan untuk harga segini', '2025-05-28'),
(13, 11, 4, 'Pengiriman cepat, mantap', '2025-02-03'),
(10, 28, 5, 'Packing rapi dan aman', '2025-04-20'),
(8, 25, 1, 'Kurang memuaskan', '2025-02-21'),
(12, 24, 5, 'Harga worth it', '2025-07-13'),
(14, 34, 3, 'Barang standar, tidak istimewa', '2025-06-10'),
(12, 16, 3, 'Biasa saja', '2025-03-21'),
(3, 7, 4, 'Produk sangat memuaskan', '2025-03-20'),
(3, 5, 5, 'Sesuai ekspektasi', '2025-03-16'),
(8, 34, 4, 'Harga worth it', '2025-04-22'),
(15, 44, 5, 'Harga worth it', '2025-05-06'),
(6, 13, 3, 'Sesuai harga', '2025-01-05'),
(4, 15, 5, 'Kualitas oke, recommended', '2025-02-24'),
(12, 2, 4, 'Kualitas oke, recommended', '2025-02-01'),
(6, 42, 5, 'Packing rapi dan aman', '2025-06-13'),
(5, 35, 5, 'Produk sangat memuaskan', '2025-01-13'),
(11, 7, 5, 'Barang bagus sesuai deskripsi', '2025-01-13'),
(12, 8, 4, 'Packing rapi dan aman', '2025-02-01'),
(9, 17, 4, 'Kualitas oke, recommended', '2025-02-22'),
(12, 44, 5, 'Sesuai ekspektasi', '2025-04-18'),
(11, 7, 5, 'Sesuai ekspektasi', '2025-06-09'),
(10, 45, 3, 'Barang standar, tidak istimewa', '2025-05-11'),
(12, 40, 2, 'Pengiriman agak lama', '2025-07-20'),
(2, 32, 3, 'Lumayan untuk harga segini', '2025-07-19'),
(5, 34, 5, 'Harga worth it', '2025-06-30'),
(7, 19, 3, 'Cukup baik', '2025-05-08'),
(15, 14, 5, 'Responnya cepat, barang original', '2025-03-26'),
(4, 1, 1, 'Pengiriman agak lama', '2025-01-29'),
(14, 37, 5, 'Kualitas oke, recommended', '2025-01-24'),
(13, 33, 2, 'Pengiriman agak lama', '2025-03-07'),
(11, 15, 4, 'Sesuai ekspektasi', '2025-03-09'),
(8, 4, 2, 'Kemasan kurang rapi', '2025-01-11'),
(14, 19, 4, 'Harga worth it', '2025-04-20'),
(12, 8, 2, 'Pengiriman agak lama', '2025-01-03'),
(14, 9, 5, 'Kualitas oke, recommended', '2025-03-26'),
(6, 29, 5, 'Sesuai ekspektasi', '2025-07-07'),
(2, 24, 5, 'Kualitas oke, recommended', '2025-01-30'),
(7, 26, 5, 'Sesuai ekspektasi', '2025-04-09'),
(12, 31, 5, 'Kualitas oke, recommended', '2025-01-29'),
(3, 45, 5, 'Kualitas oke, recommended', '2025-01-27'),
(7, 38, 4, 'Produk sangat memuaskan', '2025-06-23'),
(8, 12, 5, 'Harga worth it', '2025-06-06'),
(1, 44, 5, 'Kualitas oke, recommended', '2025-05-04'),
(15, 32, 2, 'Butuh perbaikan kualitas', '2025-04-23'),
(1, 5, 3, 'Biasa saja', '2025-01-04'),
(12, 44, 4, 'Produk sangat memuaskan', '2025-07-05'),
(10, 15, 5, 'Harga worth it', '2025-05-13'),
(9, 45, 5, 'Pengiriman cepat, mantap', '2025-04-21'),
(11, 16, 4, 'Packing rapi dan aman', '2025-02-08'),
(14, 36, 5, 'Produk sangat memuaskan', '2025-01-14'),
(1, 42, 5, 'Akan order lagi', '2025-05-01'),
(14, 32, 5, 'Pengiriman cepat, mantap', '2025-07-12'),
(8, 21, 3, 'Biasa saja', '2025-01-13'),
(9, 15, 4, 'Packing rapi dan aman', '2025-04-14'),
(14, 16, 2, 'Butuh perbaikan kualitas', '2025-05-27'),
(8, 6, 5, 'Responnya cepat, barang original', '2025-03-22'),
(2, 32, 5, 'Barang bagus sesuai deskripsi', '2025-01-27'),
(7, 27, 1, 'Kurang memuaskan', '2025-01-01'),
(14, 6, 5, 'Produk sangat memuaskan', '2025-06-13'),
(5, 33, 4, 'Responnya cepat, barang original', '2025-03-29'),
(6, 4, 5, 'Responnya cepat, barang original', '2025-03-26'),
(9, 40, 4, 'Harga worth it', '2025-07-03'),
(8, 8, 2, 'Kemasan kurang rapi', '2025-01-01'),
(6, 23, 5, 'Sesuai ekspektasi', '2025-05-21'),
(9, 24, 5, 'Barang bagus sesuai deskripsi', '2025-02-12'),
(8, 9, 5, 'Packing rapi dan aman', '2025-01-28'),
(5, 40, 3, 'Barang standar, tidak istimewa', '2025-04-11'),
(4, 30, 5, 'Puas belanja disini', '2025-07-03'),
(6, 7, 5, 'Barang bagus sesuai deskripsi', '2025-06-12'),
(14, 44, 4, 'Responnya cepat, barang original', '2025-04-28'),
(11, 38, 5, 'Kualitas oke, recommended', '2025-05-08'),
(1, 34, 5, 'Akan order lagi', '2025-04-21'),
(14, 38, 4, 'Akan order lagi', '2025-07-19'),
(15, 12, 5, 'Kualitas oke, recommended', '2025-07-07'),
(14, 9, 2, 'Kurang memuaskan', '2025-06-05'),
(15, 21, 4, 'Packing rapi dan aman', '2025-04-18'),
(10, 45, 5, 'Sesuai ekspektasi', '2025-04-12'),
(6, 19, 4, 'Kualitas oke, recommended', '2025-02-05'),
(7, 39, 5, 'Akan order lagi', '2025-03-18'),
(14, 45, 4, 'Harga worth it', '2025-07-02'),
(12, 36, 5, 'Puas belanja disini', '2025-02-23'),
(10, 19, 5, 'Kualitas oke, recommended', '2025-07-01'),
(11, 12, 4, 'Harga worth it', '2025-07-01'),
(2, 23, 4, 'Produk sangat memuaskan', '2025-05-27'),
(11, 27, 5, 'Akan order lagi', '2025-03-15'),
(15, 28, 5, 'Akan order lagi', '2025-01-28'),
(1, 25, 3, 'Barang standar, tidak istimewa', '2025-02-21'),
(5, 11, 5, 'Sesuai ekspektasi', '2025-02-07'),
(14, 4, 5, 'Sesuai ekspektasi', '2025-02-22'),
(13, 35, 1, 'Butuh perbaikan kualitas', '2025-01-27'),
(10, 44, 5, 'Puas belanja disini', '2025-07-10'),
(11, 36, 4, 'Akan order lagi', '2025-07-20'),
(13, 45, 4, 'Barang bagus sesuai deskripsi', '2025-04-08'),
(7, 27, 5, 'Harga worth it', '2025-05-22'),
(1, 1, 5, 'Puas belanja disini', '2025-06-08'),
(14, 29, 5, 'Harga worth it', '2025-07-13'),
(10, 35, 5, 'Puas belanja disini', '2025-07-18'),
(12, 13, 4, 'Kualitas oke, recommended', '2025-06-24'),
(2, 12, 5, 'Akan order lagi', '2025-01-31'),
(7, 3, 4, 'Akan order lagi', '2025-03-09'),
(3, 11, 4, 'Sesuai ekspektasi', '2025-01-02'),
(6, 30, 5, 'Kualitas oke, recommended', '2025-01-11'),
(3, 21, 4, 'Produk sangat memuaskan', '2025-06-19'),
(5, 32, 5, 'Akan order lagi', '2025-04-02'),
(2, 21, 4, 'Kualitas oke, recommended', '2025-05-14'),
(2, 33, 3, 'Cukup baik', '2025-05-18'),
(7, 6, 4, 'Puas belanja disini', '2025-06-19'),
(6, 22, 4, 'Puas belanja disini', '2025-07-12'),
(10, 34, 4, 'Akan order lagi', '2025-07-12'),
(11, 1, 2, 'Kurang sesuai foto', '2025-04-25'),
(4, 42, 5, 'Produk sangat memuaskan', '2025-03-04'),
(1, 44, 5, 'Packing rapi dan aman', '2025-01-30'),
(7, 17, 4, 'Sesuai ekspektasi', '2025-01-07'),
(15, 34, 5, 'Harga worth it', '2025-05-12'),
(13, 33, 4, 'Barang bagus sesuai deskripsi', '2025-03-17'),
(15, 42, 3, 'Cukup baik', '2025-01-22'),
(2, 11, 5, 'Akan order lagi', '2025-05-17'),
(1, 41, 2, 'Kemasan kurang rapi', '2025-06-25'),
(7, 7, 3, 'Sesuai harga', '2025-06-15'),
(14, 5, 5, 'Kualitas oke, recommended', '2025-01-07'),
(8, 22, 1, 'Pengiriman agak lama', '2025-01-14'),
(3, 17, 4, 'Produk sangat memuaskan', '2025-02-28'),
(15, 17, 4, 'Responnya cepat, barang original', '2025-06-11'),
(7, 28, 4, 'Packing rapi dan aman', '2025-06-22'),
(2, 35, 1, 'Kurang memuaskan', '2025-01-17'),
(13, 38, 1, 'Pengiriman agak lama', '2025-04-02'),
(15, 33, 2, 'Kurang sesuai foto', '2025-06-05'),
(2, 19, 5, 'Responnya cepat, barang original', '2025-04-08'),
(7, 43, 1, 'Kemasan kurang rapi', '2025-05-17'),
(4, 9, 5, 'Akan order lagi', '2025-03-17'),
(11, 10, 4, 'Harga worth it', '2025-01-03'),
(9, 36, 3, 'Barang standar, tidak istimewa', '2025-01-02'),
(10, 39, 4, 'Akan order lagi', '2025-01-22'),
(5, 14, 5, 'Harga worth it', '2025-02-24'),
(7, 42, 5, 'Kualitas oke, recommended', '2025-02-11'),
(3, 15, 5, 'Sesuai ekspektasi', '2025-02-19'),
(2, 12, 5, 'Produk sangat memuaskan', '2025-01-14'),
(14, 36, 4, 'Akan order lagi', '2025-01-19'),
(5, 43, 2, 'Pengiriman agak lama', '2025-02-20'),
(12, 38, 4, 'Harga worth it', '2025-04-02'),
(3, 43, 5, 'Pengiriman cepat, mantap', '2025-03-14'),
(10, 5, 5, 'Harga worth it', '2025-05-05'),
(8, 22, 5, 'Sesuai ekspektasi', '2025-06-27'),
(10, 10, 4, 'Harga worth it', '2025-03-22'),
(7, 11, 1, 'Kemasan kurang rapi', '2025-02-26'),
(12, 42, 4, 'Harga worth it', '2025-02-04'),
(11, 22, 5, 'Responnya cepat, barang original', '2025-04-25'),
(6, 20, 4, 'Pengiriman cepat, mantap', '2025-02-14'),
(11, 39, 2, 'Kurang sesuai foto', '2025-02-05'),
(15, 35, 3, 'Barang standar, tidak istimewa', '2025-07-06'),
(2, 2, 5, 'Barang bagus sesuai deskripsi', '2025-05-29'),
(10, 26, 5, 'Puas belanja disini', '2025-01-10'),
(9, 17, 4, 'Akan order lagi', '2025-05-01'),
(11, 10, 4, 'Puas belanja disini', '2025-07-17'),
(10, 19, 3, 'Cukup baik', '2025-05-11'),
(2, 26, 4, 'Barang bagus sesuai deskripsi', '2025-06-19'),
(4, 40, 5, 'Akan order lagi', '2025-02-05'),
(8, 11, 3, 'Cukup baik', '2025-06-18'),
(14, 10, 5, 'Responnya cepat, barang original', '2025-04-02'),
(1, 15, 5, 'Puas belanja disini', '2025-01-17'),
(5, 24, 3, 'Lumayan untuk harga segini', '2025-05-13'),
(15, 24, 4, 'Responnya cepat, barang original', '2025-01-12'),
(1, 42, 4, 'Akan order lagi', '2025-06-12'),
(14, 18, 5, 'Sesuai ekspektasi', '2025-05-29'),
(9, 37, 3, 'Sesuai harga', '2025-04-04'),
(10, 42, 5, 'Pengiriman cepat, mantap', '2025-05-13'),
(5, 25, 5, 'Puas belanja disini', '2025-05-13'),
(7, 23, 5, 'Harga worth it', '2025-05-05'),
(13, 31, 5, 'Barang bagus sesuai deskripsi', '2025-05-09'),
(15, 9, 4, 'Puas belanja disini', '2025-01-20'),
(9, 42, 4, 'Kualitas oke, recommended', '2025-02-17'),
(3, 24, 5, 'Pengiriman cepat, mantap', '2025-06-19'),
(4, 27, 5, 'Pengiriman cepat, mantap', '2025-05-04'),
(11, 31, 4, 'Produk sangat memuaskan', '2025-02-11'),
(11, 27, 1, 'Pengiriman agak lama', '2025-02-02'),
(10, 38, 3, 'Cukup baik', '2025-01-11'),
(15, 37, 3, 'Lumayan untuk harga segini', '2025-03-08'),
(15, 12, 4, 'Packing rapi dan aman', '2025-06-03'),
(10, 41, 1, 'Kurang sesuai foto', '2025-01-22'),
(4, 29, 5, 'Responnya cepat, barang original', '2025-05-04'),
(3, 15, 5, 'Produk sangat memuaskan', '2025-02-06'),
(13, 38, 5, 'Kualitas oke, recommended', '2025-06-09'),
(11, 33, 3, 'Biasa saja', '2025-04-27'),
(10, 38, 2, 'Butuh perbaikan kualitas', '2025-04-09'),
(3, 7, 1, 'Kurang memuaskan', '2025-05-10'),
(11, 27, 5, 'Produk sangat memuaskan', '2025-01-25'),
(3, 31, 5, 'Produk sangat memuaskan', '2025-01-10'),
(15, 35, 4, 'Pengiriman cepat, mantap', '2025-01-24'),
(8, 43, 3, 'Cukup baik', '2025-05-19'),
(14, 1, 5, 'Packing rapi dan aman', '2025-05-14'),
(7, 24, 5, 'Akan order lagi', '2025-04-20'),
(4, 31, 5, 'Packing rapi dan aman', '2025-03-31'),
(10, 45, 4, 'Packing rapi dan aman', '2025-02-04'),
(5, 31, 5, 'Pengiriman cepat, mantap', '2025-03-14'),
(10, 35, 4, 'Puas belanja disini', '2025-01-02'),
(12, 1, 4, 'Pengiriman cepat, mantap', '2025-05-14'),
(1, 25, 5, 'Harga worth it', '2025-04-15'),
(6, 7, 3, 'Cukup baik', '2025-03-06'),
(5, 35, 4, 'Harga worth it', '2025-06-06'),
(5, 44, 4, 'Puas belanja disini', '2025-04-16'),
(9, 36, 4, 'Harga worth it', '2025-05-24'),
(9, 31, 3, 'Biasa saja', '2025-05-28'),
(6, 26, 5, 'Pengiriman cepat, mantap', '2025-07-11'),
(4, 29, 5, 'Kualitas oke, recommended', '2025-01-26'),
(4, 33, 4, 'Harga worth it', '2025-05-21'),
(10, 45, 5, 'Barang bagus sesuai deskripsi', '2025-02-11'),
(7, 41, 1, 'Pengiriman agak lama', '2025-02-07'),
(8, 39, 4, 'Pengiriman cepat, mantap', '2025-03-09'),
(4, 24, 2, 'Pengiriman agak lama', '2025-07-05'),
(7, 26, 5, 'Akan order lagi', '2025-03-15'),
(12, 39, 2, 'Kemasan kurang rapi', '2025-06-13'),
(8, 29, 1, 'Kurang memuaskan', '2025-03-15'),
(4, 3, 5, 'Akan order lagi', '2025-05-13'),
(12, 15, 5, 'Barang bagus sesuai deskripsi', '2025-04-03'),
(4, 42, 1, 'Kemasan kurang rapi', '2025-01-23'),
(5, 26, 4, 'Packing rapi dan aman', '2025-04-14'),
(10, 13, 4, 'Pengiriman cepat, mantap', '2025-01-24'),
(9, 19, 5, 'Akan order lagi', '2025-05-30'),
(6, 23, 5, 'Sesuai ekspektasi', '2025-02-27'),
(10, 13, 4, 'Packing rapi dan aman', '2025-05-28'),
(1, 17, 3, 'Cukup baik', '2025-01-28'),
(9, 5, 4, 'Harga worth it', '2025-01-30'),
(13, 33, 5, 'Akan order lagi', '2025-05-28'),
(5, 45, 4, 'Packing rapi dan aman', '2025-05-25'),
(8, 16, 5, 'Responnya cepat, barang original', '2025-06-24'),
(8, 38, 5, 'Responnya cepat, barang original', '2025-01-30'),
(5, 5, 4, 'Puas belanja disini', '2025-06-23'),
(12, 15, 5, 'Packing rapi dan aman', '2025-04-01'),
(9, 35, 1, 'Kurang sesuai foto', '2025-03-05'),
(5, 6, 4, 'Harga worth it', '2025-01-20'),
(9, 12, 4, 'Harga worth it', '2025-02-25'),
(15, 37, 3, 'Lumayan untuk harga segini', '2025-05-08'),
(12, 13, 3, 'Lumayan untuk harga segini', '2025-03-09'),
(4, 15, 3, 'Lumayan untuk harga segini', '2025-06-08'),
(6, 10, 5, 'Pengiriman cepat, mantap', '2025-01-21'),
(11, 43, 4, 'Barang bagus sesuai deskripsi', '2025-07-15'),
(14, 35, 5, 'Responnya cepat, barang original', '2025-04-06');

INSERT INTO ulasan (id_pelanggan, id_produk, rating, komentar, tanggal_ulasan) VALUES
(10, 21, 4, 'Produk sangat memuaskan', '2025-03-12'),
(8, 12, 5, 'Akan order lagi', '2025-03-13'),
(7, 15, 5, 'Kualitas oke, recommended', '2025-01-14'),
(9, 28, 4, 'Akan order lagi', '2025-01-09'),
(9, 23, 4, 'Kualitas oke, recommended', '2025-04-28'),
(2, 45, 4, 'Harga worth it', '2025-06-26'),
(1, 1, 5, 'Packing rapi dan aman', '2025-05-29'),
(2, 21, 4, 'Sesuai ekspektasi', '2025-02-17'),
(9, 17, 3, 'Sesuai harga', '2025-06-06'),
(6, 24, 3, 'Sesuai harga', '2025-02-23'),
(7, 45, 5, 'Harga worth it', '2025-04-13'),
(5, 29, 3, 'Lumayan untuk harga segini', '2025-05-28'),
(11, 15, 5, 'Sesuai ekspektasi', '2025-03-02'),
(9, 28, 5, 'Puas belanja disini', '2025-02-07'),
(13, 10, 4, 'Barang bagus sesuai deskripsi', '2025-02-15'),
(7, 32, 3, 'Cukup baik', '2025-05-17'),
(12, 21, 5, 'Sesuai ekspektasi', '2025-03-06'),
(9, 37, 1, 'Pengiriman agak lama', '2025-06-26'),
(3, 4, 3, 'Biasa saja', '2025-05-02'),
(14, 41, 2, 'Kurang sesuai foto', '2025-03-08'),
(6, 24, 4, 'Sesuai ekspektasi', '2025-03-30'),
(1, 27, 2, 'Kurang memuaskan', '2025-02-20'),
(10, 37, 5, 'Akan order lagi', '2025-02-14'),
(13, 19, 4, 'Akan order lagi', '2025-05-05'),
(13, 29, 5, 'Packing rapi dan aman', '2025-06-07'),
(5, 30, 5, 'Kualitas oke, recommended', '2025-02-12'),
(11, 22, 4, 'Produk sangat memuaskan', '2025-05-27'),
(7, 5, 2, 'Kurang sesuai foto', '2025-02-28'),
(6, 21, 5, 'Sesuai ekspektasi', '2025-06-04'),
(11, 26, 3, 'Sesuai harga', '2025-07-19'),
(14, 24, 5, 'Akan order lagi', '2025-04-26'),
(7, 11, 3, 'Barang standar, tidak istimewa', '2025-02-02'),
(12, 16, 5, 'Pengiriman cepat, mantap', '2025-02-23'),
(3, 26, 2, 'Pengiriman agak lama', '2025-05-02'),
(9, 4, 1, 'Butuh perbaikan kualitas', '2025-05-15'),
(13, 6, 2, 'Kurang memuaskan', '2025-02-09'),
(2, 42, 5, 'Packing rapi dan aman', '2025-03-21'),
(4, 16, 5, 'Responnya cepat, barang original', '2025-06-10'),
(3, 9, 4, 'Kualitas oke, recommended', '2025-01-08'),
(1, 43, 4, 'Harga worth it', '2025-05-02'),
(8, 35, 5, 'Akan order lagi', '2025-04-24'),
(3, 45, 4, 'Produk sangat memuaskan', '2025-06-02'),
(8, 41, 5, 'Produk sangat memuaskan', '2025-04-22'),
(9, 41, 5, 'Sesuai ekspektasi', '2025-03-30'),
(8, 35, 3, 'Barang standar, tidak istimewa', '2025-04-24'),
(5, 24, 4, 'Kualitas oke, recommended', '2025-03-19'),
(1, 1, 4, 'Kualitas oke, recommended', '2025-03-30'),
(5, 31, 4, 'Responnya cepat, barang original', '2025-07-13'),
(8, 20, 1, 'Butuh perbaikan kualitas', '2025-03-16'),
(10, 15, 5, 'Akan order lagi', '2025-04-06'),
(4, 27, 5, 'Packing rapi dan aman', '2025-04-12'),
(4, 11, 5, 'Packing rapi dan aman', '2025-04-07'),
(4, 17, 2, 'Kemasan kurang rapi', '2025-05-13'),
(13, 40, 5, 'Sesuai ekspektasi', '2025-03-14'),
(11, 35, 5, 'Packing rapi dan aman', '2025-02-18'),
(14, 5, 3, 'Biasa saja', '2025-01-29'),
(11, 30, 5, 'Sesuai ekspektasi', '2025-06-29'),
(10, 32, 3, 'Barang standar, tidak istimewa', '2025-02-08'),
(1, 35, 1, 'Pengiriman agak lama', '2025-03-14'),
(5, 9, 5, 'Barang bagus sesuai deskripsi', '2025-03-01'),
(2, 10, 1, 'Kemasan kurang rapi', '2025-03-29'),
(7, 20, 5, 'Responnya cepat, barang original', '2025-04-06'),
(8, 45, 5, 'Harga worth it', '2025-01-21'),
(14, 10, 2, 'Butuh perbaikan kualitas', '2025-01-19'),
(9, 31, 3, 'Biasa saja', '2025-04-08'),
(14, 1, 2, 'Kemasan kurang rapi', '2025-04-09'),
(13, 29, 3, 'Barang standar, tidak istimewa', '2025-02-20'),
(8, 7, 4, 'Puas belanja disini', '2025-05-02'),
(7, 44, 5, 'Harga worth it', '2025-02-10'),
(11, 3, 5, 'Akan order lagi', '2025-05-14'),
(2, 17, 4, 'Sesuai ekspektasi', '2025-02-20'),
(6, 4, 5, 'Puas belanja disini', '2025-01-29'),
(4, 41, 4, 'Barang bagus sesuai deskripsi', '2025-02-12'),
(13, 18, 4, 'Packing rapi dan aman', '2025-03-04'),
(1, 3, 4, 'Responnya cepat, barang original', '2025-06-26'),
(10, 10, 4, 'Pengiriman cepat, mantap', '2025-03-05'),
(3, 32, 2, 'Kurang memuaskan', '2025-03-28'),
(15, 41, 2, 'Kurang sesuai foto', '2025-06-15'),
(3, 45, 4, 'Pengiriman cepat, mantap', '2025-02-02'),
(8, 15, 4, 'Akan order lagi', '2025-06-15'),
(13, 23, 5, 'Responnya cepat, barang original', '2025-07-07'),
(4, 2, 5, 'Harga worth it', '2025-07-05'),
(3, 17, 5, 'Responnya cepat, barang original', '2025-06-30'),
(8, 36, 4, 'Responnya cepat, barang original', '2025-02-18'),
(10, 12, 4, 'Harga worth it', '2025-07-07'),
(8, 18, 5, 'Produk sangat memuaskan', '2025-05-22'),
(3, 5, 4, 'Responnya cepat, barang original', '2025-03-17'),
(14, 17, 4, 'Responnya cepat, barang original', '2025-01-01'),
(13, 41, 4, 'Kualitas oke, recommended', '2025-01-05'),
(10, 24, 5, 'Puas belanja disini', '2025-03-24'),
(12, 5, 5, 'Akan order lagi', '2025-04-10'),
(4, 34, 5, 'Akan order lagi', '2025-02-09'),
(10, 19, 4, 'Harga worth it', '2025-01-29'),
(2, 34, 5, 'Barang bagus sesuai deskripsi', '2025-02-03'),
(3, 3, 3, 'Sesuai harga', '2025-02-19'),
(2, 3, 4, 'Packing rapi dan aman', '2025-06-18'),
(8, 34, 5, 'Produk sangat memuaskan', '2025-03-07'),
(1, 24, 3, 'Barang standar, tidak istimewa', '2025-01-04'),
(15, 14, 5, 'Pengiriman cepat, mantap', '2025-04-30'),
(13, 41, 2, 'Kurang memuaskan', '2025-07-10'),
(15, 27, 5, 'Barang bagus sesuai deskripsi', '2025-06-07'),
(5, 34, 1, 'Pengiriman agak lama', '2025-03-19'),
(2, 14, 5, 'Pengiriman cepat, mantap', '2025-01-26'),
(12, 15, 4, 'Puas belanja disini', '2025-02-19'),
(9, 43, 3, 'Lumayan untuk harga segini', '2025-05-23'),
(12, 36, 4, 'Pengiriman cepat, mantap', '2025-07-16'),
(11, 37, 4, 'Responnya cepat, barang original', '2025-06-29'),
(11, 28, 5, 'Kualitas oke, recommended', '2025-02-16'),
(9, 26, 4, 'Kualitas oke, recommended', '2025-05-17'),
(10, 29, 5, 'Harga worth it', '2025-05-21'),
(6, 24, 4, 'Packing rapi dan aman', '2025-07-05'),
(6, 39, 3, 'Cukup baik', '2025-02-24'),
(7, 36, 5, 'Sesuai ekspektasi', '2025-04-03'),
(8, 29, 5, 'Barang bagus sesuai deskripsi', '2025-07-05'),
(1, 19, 4, 'Akan order lagi', '2025-02-04'),
(15, 20, 1, 'Kemasan kurang rapi', '2025-02-24'),
(14, 21, 1, 'Kurang sesuai foto', '2025-05-22'),
(9, 36, 4, 'Produk sangat memuaskan', '2025-02-09'),
(2, 3, 4, 'Kualitas oke, recommended', '2025-02-05'),
(5, 24, 5, 'Puas belanja disini', '2025-03-01'),
(5, 20, 2, 'Butuh perbaikan kualitas', '2025-05-26'),
(15, 14, 5, 'Harga worth it', '2025-05-04'),
(3, 32, 5, 'Produk sangat memuaskan', '2025-01-25'),
(10, 42, 4, 'Produk sangat memuaskan', '2025-04-08'),
(2, 4, 5, 'Harga worth it', '2025-03-31'),
(15, 28, 4, 'Pengiriman cepat, mantap', '2025-07-17'),
(4, 42, 5, 'Barang bagus sesuai deskripsi', '2025-06-12'),
(13, 41, 4, 'Sesuai ekspektasi', '2025-05-15'),
(1, 21, 4, 'Kualitas oke, recommended', '2025-03-25'),
(9, 45, 3, 'Barang standar, tidak istimewa', '2025-06-22'),
(12, 26, 5, 'Produk sangat memuaskan', '2025-05-28'),
(9, 6, 3, 'Biasa saja', '2025-04-11'),
(3, 9, 4, 'Responnya cepat, barang original', '2025-05-27'),
(12, 4, 4, 'Sesuai ekspektasi', '2025-01-22'),
(7, 33, 4, 'Kualitas oke, recommended', '2025-07-15'),
(3, 31, 4, 'Responnya cepat, barang original', '2025-04-12'),
(11, 37, 3, 'Cukup baik', '2025-07-08'),
(9, 16, 3, 'Biasa saja', '2025-07-18'),
(7, 21, 5, 'Produk sangat memuaskan', '2025-01-23'),
(2, 43, 4, 'Harga worth it', '2025-03-31'),
(4, 21, 4, 'Barang bagus sesuai deskripsi', '2025-07-17'),
(5, 11, 5, 'Produk sangat memuaskan', '2025-04-24'),
(10, 10, 4, 'Puas belanja disini', '2025-02-21'),
(11, 24, 3, 'Barang standar, tidak istimewa', '2025-01-29'),
(12, 4, 3, 'Cukup baik', '2025-02-07'),
(14, 19, 1, 'Pengiriman agak lama', '2025-03-20'),
(8, 31, 1, 'Kemasan kurang rapi', '2025-07-09'),
(9, 14, 3, 'Cukup baik', '2025-07-12'),
(5, 36, 4, 'Kualitas oke, recommended', '2025-06-27'),
(12, 43, 1, 'Kurang memuaskan', '2025-06-19'),
(9, 3, 3, 'Barang standar, tidak istimewa', '2025-03-14'),
(4, 45, 5, 'Barang bagus sesuai deskripsi', '2025-04-30'),
(11, 1, 2, 'Kurang sesuai foto', '2025-06-19'),
(14, 43, 4, 'Pengiriman cepat, mantap', '2025-01-05'),
(5, 42, 4, 'Packing rapi dan aman', '2025-05-11'),
(12, 7, 5, 'Responnya cepat, barang original', '2025-06-02'),
(9, 6, 3, 'Cukup baik', '2025-04-28'),
(9, 2, 1, 'Kurang memuaskan', '2025-03-20'),
(6, 32, 4, 'Kualitas oke, recommended', '2025-01-05'),
(6, 44, 4, 'Sesuai ekspektasi', '2025-03-02'),
(9, 18, 5, 'Sesuai ekspektasi', '2025-04-10'),
(15, 2, 5, 'Sesuai ekspektasi', '2025-02-27'),
(3, 22, 5, 'Kualitas oke, recommended', '2025-01-23'),
(12, 25, 4, 'Produk sangat memuaskan', '2025-06-10'),
(11, 15, 4, 'Produk sangat memuaskan', '2025-02-09'),
(7, 20, 5, 'Harga worth it', '2025-04-25'),
(9, 9, 3, 'Lumayan untuk harga segini', '2025-05-29'),
(9, 44, 5, 'Kualitas oke, recommended', '2025-03-21'),
(12, 34, 5, 'Packing rapi dan aman', '2025-07-17'),
(3, 42, 5, 'Kualitas oke, recommended', '2025-03-23'),
(2, 36, 4, 'Pengiriman cepat, mantap', '2025-02-17'),
(6, 10, 5, 'Harga worth it', '2025-04-16'),
(7, 20, 4, 'Sesuai ekspektasi', '2025-02-08'),
(13, 13, 2, 'Kemasan kurang rapi', '2025-01-07'),
(13, 40, 5, 'Produk sangat memuaskan', '2025-05-26'),
(10, 15, 4, 'Puas belanja disini', '2025-06-25'),
(1, 23, 2, 'Butuh perbaikan kualitas', '2025-02-04'),
(9, 39, 4, 'Harga worth it', '2025-02-17'),
(14, 25, 4, 'Kualitas oke, recommended', '2025-02-11'),
(4, 15, 1, 'Pengiriman agak lama', '2025-03-11'),
(7, 15, 5, 'Puas belanja disini', '2025-07-13'),
(4, 5, 3, 'Sesuai harga', '2025-06-07'),
(8, 45, 4, 'Responnya cepat, barang original', '2025-03-05'),
(7, 26, 5, 'Produk sangat memuaskan', '2025-07-08'),
(14, 25, 5, 'Packing rapi dan aman', '2025-06-06'),
(12, 37, 4, 'Akan order lagi', '2025-06-14'),
(15, 3, 4, 'Responnya cepat, barang original', '2025-04-27'),
(14, 3, 5, 'Puas belanja disini', '2025-05-13'),
(9, 26, 5, 'Barang bagus sesuai deskripsi', '2025-05-23'),
(7, 34, 5, 'Barang bagus sesuai deskripsi', '2025-02-18'),
(5, 29, 4, 'Sesuai ekspektasi', '2025-07-18'),
(14, 19, 4, 'Packing rapi dan aman', '2025-03-17'),
(10, 4, 5, 'Kualitas oke, recommended', '2025-04-29'),
(14, 42, 4, 'Akan order lagi', '2025-01-29'),
(3, 38, 5, 'Akan order lagi', '2025-02-04'),
(7, 27, 4, 'Barang bagus sesuai deskripsi', '2025-02-15'),
(8, 38, 5, 'Puas belanja disini', '2025-04-27'),
(2, 17, 4, 'Kualitas oke, recommended', '2025-07-03'),
(12, 8, 2, 'Butuh perbaikan kualitas', '2025-06-12'),
(6, 6, 4, 'Packing rapi dan aman', '2025-07-06'),
(13, 33, 5, 'Kualitas oke, recommended', '2025-04-07'),
(9, 25, 1, 'Kemasan kurang rapi', '2025-03-27'),
(10, 43, 5, 'Kualitas oke, recommended', '2025-02-07'),
(3, 4, 4, 'Sesuai ekspektasi', '2025-07-06'),
(13, 29, 4, 'Kualitas oke, recommended', '2025-01-31'),
(15, 9, 5, 'Barang bagus sesuai deskripsi', '2025-06-09'),
(13, 17, 1, 'Butuh perbaikan kualitas', '2025-05-08'),
(9, 1, 5, 'Responnya cepat, barang original', '2025-03-02'),
(4, 38, 5, 'Responnya cepat, barang original', '2025-04-15'),
(8, 6, 5, 'Barang bagus sesuai deskripsi', '2025-03-04'),
(15, 36, 3, 'Cukup baik', '2025-02-23'),
(1, 12, 3, 'Biasa saja', '2025-01-10'),
(3, 3, 5, 'Produk sangat memuaskan', '2025-03-18'),
(6, 6, 1, 'Butuh perbaikan kualitas', '2025-02-15'),
(3, 44, 4, 'Produk sangat memuaskan', '2025-05-27'),
(13, 36, 3, 'Sesuai harga', '2025-07-11'),
(10, 24, 5, 'Pengiriman cepat, mantap', '2025-07-16'),
(5, 21, 4, 'Packing rapi dan aman', '2025-01-18'),
(13, 28, 5, 'Pengiriman cepat, mantap', '2025-03-16'),
(8, 9, 2, 'Kurang sesuai foto', '2025-03-26'),
(9, 27, 4, 'Puas belanja disini', '2025-06-06'),
(1, 7, 4, 'Akan order lagi', '2025-01-23'),
(8, 45, 5, 'Sesuai ekspektasi', '2025-04-20'),
(10, 21, 3, 'Cukup baik', '2025-06-09'),
(6, 9, 5, 'Responnya cepat, barang original', '2025-05-14'),
(12, 41, 4, 'Kualitas oke, recommended', '2025-06-06'),
(4, 19, 5, 'Barang bagus sesuai deskripsi', '2025-01-31'),
(1, 30, 5, 'Pengiriman cepat, mantap', '2025-07-08'),
(14, 14, 5, 'Packing rapi dan aman', '2025-04-16'),
(1, 22, 4, 'Puas belanja disini', '2025-01-03'),
(11, 13, 5, 'Sesuai ekspektasi', '2025-01-18'),
(5, 20, 4, 'Harga worth it', '2025-07-16'),
(1, 8, 5, 'Harga worth it', '2025-04-12'),
(12, 37, 5, 'Barang bagus sesuai deskripsi', '2025-02-14'),
(4, 22, 5, 'Responnya cepat, barang original', '2025-05-02'),
(13, 3, 5, 'Responnya cepat, barang original', '2025-02-09'),
(11, 30, 5, 'Akan order lagi', '2025-03-27'),
(8, 27, 5, 'Barang bagus sesuai deskripsi', '2025-05-14'),
(5, 37, 5, 'Harga worth it', '2025-05-23'),
(9, 2, 3, 'Biasa saja', '2025-04-01'),
(2, 10, 4, 'Barang bagus sesuai deskripsi', '2025-03-28'),
(7, 41, 4, 'Kualitas oke, recommended', '2025-05-27'),
(10, 25, 3, 'Barang standar, tidak istimewa', '2025-07-20'),
(13, 20, 5, 'Harga worth it', '2025-07-01'),
(1, 18, 4, 'Responnya cepat, barang original', '2025-03-02'),
(6, 29, 5, 'Sesuai ekspektasi', '2025-02-25'),
(9, 20, 3, 'Biasa saja', '2025-07-20'),
(1, 13, 5, 'Responnya cepat, barang original', '2025-05-10'),
(1, 31, 5, 'Kualitas oke, recommended', '2025-02-18'),
(6, 31, 5, 'Akan order lagi', '2025-03-21'),
(13, 21, 3, 'Barang standar, tidak istimewa', '2025-05-13'),
(11, 9, 3, 'Barang standar, tidak istimewa', '2025-04-28'),
(7, 34, 2, 'Kurang sesuai foto', '2025-01-12'),
(11, 39, 5, 'Harga worth it', '2025-04-30'),
(15, 3, 2, 'Kurang sesuai foto', '2025-01-06'),
(10, 20, 5, 'Puas belanja disini', '2025-03-24'),
(4, 13, 4, 'Akan order lagi', '2025-03-23'),
(13, 29, 5, 'Sesuai ekspektasi', '2025-02-08'),
(3, 18, 2, 'Kurang memuaskan', '2025-05-24'),
(9, 7, 3, 'Biasa saja', '2025-05-21'),
(6, 18, 3, 'Biasa saja', '2025-05-27'),
(4, 11, 2, 'Kurang memuaskan', '2025-03-28'),
(9, 29, 2, 'Pengiriman agak lama', '2025-05-01'),
(15, 44, 2, 'Butuh perbaikan kualitas', '2025-01-14'),
(2, 28, 4, 'Produk sangat memuaskan', '2025-06-01'),
(11, 45, 5, 'Produk sangat memuaskan', '2025-04-02'),
(5, 22, 5, 'Akan order lagi', '2025-01-21'),
(15, 30, 4, 'Pengiriman cepat, mantap', '2025-06-28'),
(8, 7, 4, 'Responnya cepat, barang original', '2025-05-01'),
(4, 15, 3, 'Cukup baik', '2025-03-08'),
(15, 24, 4, 'Harga worth it', '2025-03-25'),
(8, 32, 1, 'Butuh perbaikan kualitas', '2025-01-29'),
(6, 31, 4, 'Kualitas oke, recommended', '2025-03-14'),
(13, 23, 5, 'Kualitas oke, recommended', '2025-05-11'),
(2, 26, 5, 'Pengiriman cepat, mantap', '2025-03-25'),
(9, 42, 2, 'Kurang sesuai foto', '2025-05-17'),
(8, 26, 4, 'Puas belanja disini', '2025-06-08'),
(4, 36, 3, 'Sesuai harga', '2025-04-09'),
(2, 22, 3, 'Cukup baik', '2025-04-21'),
(13, 28, 4, 'Harga worth it', '2025-05-20'),
(12, 16, 3, 'Barang standar, tidak istimewa', '2025-07-09'),
(15, 37, 5, 'Pengiriman cepat, mantap', '2025-06-01'),
(10, 30, 4, 'Pengiriman cepat, mantap', '2025-04-24'),
(3, 20, 5, 'Pengiriman cepat, mantap', '2025-06-03'),
(2, 44, 5, 'Packing rapi dan aman', '2025-03-25'),
(8, 42, 5, 'Pengiriman cepat, mantap', '2025-02-25'),
(14, 9, 5, 'Barang bagus sesuai deskripsi', '2025-07-13'),
(3, 43, 3, 'Cukup baik', '2025-03-16'),
(7, 40, 4, 'Puas belanja disini', '2025-02-22'),
(11, 21, 4, 'Sesuai ekspektasi', '2025-04-22'),
(12, 23, 5, 'Produk sangat memuaskan', '2025-01-03'),
(10, 33, 4, 'Kualitas oke, recommended', '2025-03-17'),
(1, 24, 5, 'Barang bagus sesuai deskripsi', '2025-01-01'),
(12, 36, 5, 'Harga worth it', '2025-01-29'),
(14, 19, 5, 'Puas belanja disini', '2025-04-21'),
(12, 38, 4, 'Harga worth it', '2025-07-02'),
(7, 26, 4, 'Akan order lagi', '2025-02-24'),
(11, 12, 4, 'Puas belanja disini', '2025-05-23'),
(7, 24, 5, 'Kualitas oke, recommended', '2025-03-15'),
(14, 43, 2, 'Pengiriman agak lama', '2025-01-19'),
(11, 2, 3, 'Sesuai harga', '2025-06-18'),
(7, 9, 2, 'Butuh perbaikan kualitas', '2025-04-27'),
(15, 45, 5, 'Packing rapi dan aman', '2025-06-09'),
(3, 30, 4, 'Akan order lagi', '2025-04-26'),
(7, 23, 3, 'Sesuai harga', '2025-06-04'),
(1, 37, 4, 'Puas belanja disini', '2025-07-02'),
(9, 18, 4, 'Akan order lagi', '2025-05-28'),
(6, 3, 5, 'Produk sangat memuaskan', '2025-05-04'),
(12, 24, 2, 'Butuh perbaikan kualitas', '2025-06-26'),
(2, 10, 5, 'Akan order lagi', '2025-07-12'),
(13, 18, 4, 'Pengiriman cepat, mantap', '2025-05-14'),
(15, 40, 2, 'Butuh perbaikan kualitas', '2025-06-11'),
(12, 43, 5, 'Pengiriman cepat, mantap', '2025-06-25'),
(11, 35, 5, 'Sesuai ekspektasi', '2025-06-06'),
(1, 22, 4, 'Barang bagus sesuai deskripsi', '2025-05-01'),
(8, 33, 5, 'Produk sangat memuaskan', '2025-07-07'),
(6, 27, 4, 'Sesuai ekspektasi', '2025-03-16'),
(3, 3, 5, 'Produk sangat memuaskan', '2025-07-11'),
(5, 37, 3, 'Sesuai harga', '2025-05-29'),
(3, 37, 2, 'Kurang sesuai foto', '2025-07-08'),
(10, 2, 4, 'Pengiriman cepat, mantap', '2025-02-02'),
(9, 5, 5, 'Sesuai ekspektasi', '2025-03-06'),
(3, 40, 4, 'Sesuai ekspektasi', '2025-01-04'),
(12, 8, 5, 'Produk sangat memuaskan', '2025-07-09'),
(3, 43, 4, 'Kualitas oke, recommended', '2025-03-08'),
(13, 45, 3, 'Lumayan untuk harga segini', '2025-05-16'),
(14, 3, 4, 'Pengiriman cepat, mantap', '2025-02-07'),
(10, 10, 5, 'Packing rapi dan aman', '2025-07-17'),
(7, 16, 5, 'Kualitas oke, recommended', '2025-02-23'),
(10, 23, 2, 'Kurang sesuai foto', '2025-07-13'),
(14, 8, 2, 'Butuh perbaikan kualitas', '2025-04-13'),
(8, 20, 4, 'Akan order lagi', '2025-03-01'),
(7, 44, 5, 'Responnya cepat, barang original', '2025-03-09'),
(3, 34, 5, 'Barang bagus sesuai deskripsi', '2025-03-15'),
(15, 29, 4, 'Harga worth it', '2025-05-16'),
(11, 3, 2, 'Kurang memuaskan', '2025-06-13'),
(6, 28, 5, 'Sesuai ekspektasi', '2025-03-27'),
(5, 18, 5, 'Sesuai ekspektasi', '2025-06-17'),
(10, 26, 4, 'Puas belanja disini', '2025-07-07'),
(11, 38, 5, 'Akan order lagi', '2025-03-28'),
(11, 45, 5, 'Harga worth it', '2025-05-21'),
(1, 44, 1, 'Pengiriman agak lama', '2025-01-04'),
(7, 7, 4, 'Responnya cepat, barang original', '2025-03-31'),
(4, 19, 3, 'Barang standar, tidak istimewa', '2025-01-07'),
(10, 6, 2, 'Kurang memuaskan', '2025-06-18'),
(15, 14, 5, 'Pengiriman cepat, mantap', '2025-07-01'),
(2, 6, 5, 'Kualitas oke, recommended', '2025-04-07'),
(11, 42, 4, 'Kualitas oke, recommended', '2025-01-29'),
(12, 12, 3, 'Sesuai harga', '2025-06-19'),
(15, 5, 5, 'Sesuai ekspektasi', '2025-07-16'),
(7, 45, 5, 'Harga worth it', '2025-03-07'),
(3, 5, 3, 'Barang standar, tidak istimewa', '2025-04-08'),
(7, 22, 5, 'Sesuai ekspektasi', '2025-03-09'),
(3, 29, 2, 'Kemasan kurang rapi', '2025-06-06'),
(7, 12, 5, 'Pengiriman cepat, mantap', '2025-02-06'),
(9, 28, 3, 'Barang standar, tidak istimewa', '2025-04-24'),
(12, 17, 2, 'Pengiriman agak lama', '2025-01-19'),
(10, 17, 5, 'Barang bagus sesuai deskripsi', '2025-05-08'),
(3, 42, 5, 'Barang bagus sesuai deskripsi', '2025-06-20'),
(7, 18, 3, 'Biasa saja', '2025-04-11'),
(10, 1, 4, 'Responnya cepat, barang original', '2025-05-03'),
(7, 26, 5, 'Pengiriman cepat, mantap', '2025-05-19'),
(4, 1, 4, 'Responnya cepat, barang original', '2025-02-01'),
(10, 35, 5, 'Harga worth it', '2025-03-27'),
(11, 20, 4, 'Pengiriman cepat, mantap', '2025-04-04'),
(9, 22, 2, 'Butuh perbaikan kualitas', '2025-07-14'),
(13, 19, 5, 'Kualitas oke, recommended', '2025-05-22'),
(1, 25, 5, 'Sesuai ekspektasi', '2025-06-28'),
(7, 7, 5, 'Harga worth it', '2025-05-05'),
(2, 41, 4, 'Puas belanja disini', '2025-02-05'),
(1, 13, 1, 'Kurang memuaskan', '2025-03-03'),
(8, 25, 2, 'Kurang memuaskan', '2025-06-14'),
(5, 32, 4, 'Responnya cepat, barang original', '2025-01-05'),
(1, 22, 2, 'Pengiriman agak lama', '2025-04-14'),
(2, 14, 5, 'Akan order lagi', '2025-04-28'),
(11, 35, 3, 'Cukup baik', '2025-03-01'),
(15, 5, 1, 'Kemasan kurang rapi', '2025-05-06'),
(11, 2, 4, 'Produk sangat memuaskan', '2025-01-12'),
(4, 45, 5, 'Barang bagus sesuai deskripsi', '2025-02-14'),
(11, 4, 5, 'Pengiriman cepat, mantap', '2025-04-27'),
(10, 11, 5, 'Pengiriman cepat, mantap', '2025-01-28'),
(2, 32, 4, 'Produk sangat memuaskan', '2025-02-26'),
(2, 13, 4, 'Packing rapi dan aman', '2025-03-25'),
(2, 44, 4, 'Kualitas oke, recommended', '2025-03-24'),
(14, 14, 5, 'Produk sangat memuaskan', '2025-02-14'),
(6, 5, 2, 'Kemasan kurang rapi', '2025-07-13'),
(7, 11, 5, 'Akan order lagi', '2025-02-12'),
(8, 16, 5, 'Barang bagus sesuai deskripsi', '2025-02-04'),
(2, 41, 5, 'Kualitas oke, recommended', '2025-01-05'),
(15, 32, 2, 'Pengiriman agak lama', '2025-02-15'),
(15, 6, 5, 'Produk sangat memuaskan', '2025-03-14'),
(7, 45, 5, 'Responnya cepat, barang original', '2025-06-27'),
(3, 14, 3, 'Biasa saja', '2025-05-14'),
(8, 27, 3, 'Lumayan untuk harga segini', '2025-06-06'),
(12, 3, 4, 'Responnya cepat, barang original', '2025-06-06'),
(2, 41, 5, 'Sesuai ekspektasi', '2025-03-31'),
(7, 1, 4, 'Puas belanja disini', '2025-01-31'),
(9, 7, 5, 'Akan order lagi', '2025-05-10'),
(4, 30, 5, 'Puas belanja disini', '2025-03-12'),
(1, 13, 2, 'Kemasan kurang rapi', '2025-06-25'),
(14, 31, 4, 'Kualitas oke, recommended', '2025-06-21'),
(15, 3, 2, 'Kurang sesuai foto', '2025-03-14'),
(4, 28, 3, 'Cukup baik', '2025-07-14'),
(8, 3, 2, 'Pengiriman agak lama', '2025-05-18'),
(3, 11, 5, 'Responnya cepat, barang original', '2025-05-12'),
(2, 5, 5, 'Responnya cepat, barang original', '2025-06-01'),
(10, 21, 4, 'Harga worth it', '2025-02-28'),
(13, 8, 4, 'Pengiriman cepat, mantap', '2025-03-02'),
(12, 27, 5, 'Packing rapi dan aman', '2025-02-26'),
(2, 31, 4, 'Barang bagus sesuai deskripsi', '2025-04-22'),
(3, 14, 5, 'Responnya cepat, barang original', '2025-02-15'),
(7, 24, 3, 'Lumayan untuk harga segini', '2025-06-11'),
(6, 18, 3, 'Lumayan untuk harga segini', '2025-01-09'),
(12, 37, 2, 'Kemasan kurang rapi', '2025-01-29'),
(14, 30, 4, 'Kualitas oke, recommended', '2025-07-14'),
(6, 15, 5, 'Produk sangat memuaskan', '2025-02-10'),
(13, 41, 5, 'Kualitas oke, recommended', '2025-05-28'),
(9, 15, 2, 'Kurang memuaskan', '2025-05-06'),
(14, 14, 4, 'Responnya cepat, barang original', '2025-03-13'),
(1, 28, 5, 'Puas belanja disini', '2025-03-05'),
(6, 28, 4, 'Produk sangat memuaskan', '2025-02-08'),
(15, 37, 5, 'Packing rapi dan aman', '2025-01-12'),
(1, 31, 5, 'Akan order lagi', '2025-01-09'),
(7, 34, 4, 'Pengiriman cepat, mantap', '2025-04-26'),
(8, 16, 2, 'Pengiriman agak lama', '2025-06-27'),
(12, 27, 5, 'Kualitas oke, recommended', '2025-04-02'),
(5, 16, 5, 'Pengiriman cepat, mantap', '2025-01-05'),
(8, 43, 4, 'Responnya cepat, barang original', '2025-05-27'),
(12, 38, 1, 'Butuh perbaikan kualitas', '2025-04-29'),
(13, 9, 5, 'Packing rapi dan aman', '2025-02-17'),
(13, 24, 5, 'Barang bagus sesuai deskripsi', '2025-06-10'),
(2, 25, 5, 'Harga worth it', '2025-05-16'),
(1, 19, 4, 'Sesuai ekspektasi', '2025-06-28'),
(10, 35, 4, 'Puas belanja disini', '2025-06-25'),
(2, 40, 5, 'Barang bagus sesuai deskripsi', '2025-05-12'),
(15, 44, 4, 'Barang bagus sesuai deskripsi', '2025-01-29'),
(7, 24, 4, 'Barang bagus sesuai deskripsi', '2025-04-04'),
(6, 12, 5, 'Pengiriman cepat, mantap', '2025-05-24'),
(12, 14, 3, 'Biasa saja', '2025-03-03'),
(9, 8, 5, 'Produk sangat memuaskan', '2025-06-29'),
(4, 15, 4, 'Sesuai ekspektasi', '2025-05-09'),
(11, 28, 3, 'Barang standar, tidak istimewa', '2025-04-06'),
(6, 29, 4, 'Akan order lagi', '2025-02-01'),
(8, 35, 5, 'Akan order lagi', '2025-03-16'),
(8, 40, 4, 'Pengiriman cepat, mantap', '2025-02-18'),
(15, 30, 2, 'Butuh perbaikan kualitas', '2025-02-15'),
(5, 5, 2, 'Kurang sesuai foto', '2025-01-29'),
(12, 10, 4, 'Puas belanja disini', '2025-05-14'),
(11, 2, 4, 'Akan order lagi', '2025-02-03'),
(8, 23, 4, 'Barang bagus sesuai deskripsi', '2025-03-16'),
(4, 5, 1, 'Kemasan kurang rapi', '2025-05-14'),
(11, 22, 4, 'Harga worth it', '2025-06-17'),
(11, 21, 4, 'Akan order lagi', '2025-05-21'),
(8, 30, 4, 'Kualitas oke, recommended', '2025-03-20'),
(3, 17, 3, 'Biasa saja', '2025-03-15'),
(13, 4, 3, 'Biasa saja', '2025-04-27'),
(3, 40, 5, 'Akan order lagi', '2025-03-15'),
(3, 12, 5, 'Kualitas oke, recommended', '2025-02-11'),
(4, 8, 1, 'Kurang sesuai foto', '2025-05-28'),
(3, 29, 3, 'Lumayan untuk harga segini', '2025-02-22'),
(9, 3, 5, 'Harga worth it', '2025-02-07'),
(6, 29, 4, 'Kualitas oke, recommended', '2025-05-17'),
(5, 8, 5, 'Packing rapi dan aman', '2025-05-08'),
(13, 10, 5, 'Harga worth it', '2025-02-09'),
(1, 35, 5, 'Harga worth it', '2025-06-15'),
(12, 19, 4, 'Sesuai ekspektasi', '2025-07-13'),
(10, 43, 3, 'Cukup baik', '2025-07-06'),
(15, 29, 4, 'Pengiriman cepat, mantap', '2025-07-07'),
(8, 3, 3, 'Cukup baik', '2025-01-30'),
(5, 2, 4, 'Puas belanja disini', '2025-04-25'),
(6, 6, 4, 'Produk sangat memuaskan', '2025-06-14'),
(4, 38, 4, 'Sesuai ekspektasi', '2025-02-20'),
(1, 6, 4, 'Responnya cepat, barang original', '2025-06-23'),
(11, 6, 5, 'Packing rapi dan aman', '2025-02-19'),
(8, 21, 5, 'Akan order lagi', '2025-01-15'),
(15, 43, 4, 'Kualitas oke, recommended', '2025-07-03'),
(14, 28, 4, 'Harga worth it', '2025-01-04'),
(5, 23, 4, 'Responnya cepat, barang original', '2025-05-24'),
(2, 14, 5, 'Responnya cepat, barang original', '2025-07-09'),
(7, 29, 4, 'Packing rapi dan aman', '2025-07-06'),
(15, 27, 3, 'Cukup baik', '2025-06-03'),
(2, 10, 3, 'Sesuai harga', '2025-05-15'),
(6, 5, 5, 'Produk sangat memuaskan', '2025-07-13'),
(7, 6, 1, 'Kurang sesuai foto', '2025-04-17'),
(3, 36, 4, 'Produk sangat memuaskan', '2025-07-13'),
(15, 9, 3, 'Sesuai harga', '2025-03-16'),
(9, 32, 1, 'Kurang sesuai foto', '2025-05-30'),
(5, 32, 4, 'Responnya cepat, barang original', '2025-02-27'),
(1, 1, 3, 'Biasa saja', '2025-06-13'),
(14, 41, 4, 'Sesuai ekspektasi', '2025-04-17'),
(3, 32, 5, 'Puas belanja disini', '2025-01-08'),
(2, 18, 4, 'Pengiriman cepat, mantap', '2025-06-03'),
(12, 24, 4, 'Produk sangat memuaskan', '2025-04-22'),
(14, 17, 5, 'Responnya cepat, barang original', '2025-06-27'),
(14, 8, 4, 'Produk sangat memuaskan', '2025-01-05'),
(14, 17, 3, 'Barang standar, tidak istimewa', '2025-02-07'),
(6, 30, 5, 'Kualitas oke, recommended', '2025-04-02'),
(3, 4, 3, 'Sesuai harga', '2025-06-12'),
(15, 23, 1, 'Kurang sesuai foto', '2025-05-16'),
(11, 5, 4, 'Kualitas oke, recommended', '2025-07-15');
-- =============================================================================
-- SOAL NOMOR 2a: FUNCTION (SCPMK 1161508 - 15 poin)
-- =============================================================================
USE toko_online_uas;

-- -----------------------------------------------------------------------------
-- FUNCTION 1: TANPA PARAMETER
-- Menghitung total pendapatan dari seluruh pesanan yang statusnya 'Selesai'
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_total_pendapatan;
DELIMITER $$
CREATE FUNCTION fn_total_pendapatan()
RETURNS DECIMAL(15,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total DECIMAL(15,2);
    SELECT IFNULL(SUM(total_harga), 0) INTO total
    FROM pesanan
    WHERE status_pesanan = 'Selesai';
    RETURN total;
END$$
DELIMITER ;

-- -----------------------------------------------------------------------------
-- FUNCTION 2: DENGAN 2 PARAMETER
-- Menghitung harga setelah diskon (harga, persen_diskon)
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_harga_setelah_diskon;
DELIMITER $$
CREATE FUNCTION fn_harga_setelah_diskon(p_harga DECIMAL(12,2), p_persen_diskon DECIMAL(5,2))
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    DECLARE hasil DECIMAL(12,2);
    SET hasil = p_harga - (p_harga * p_persen_diskon / 100);
    RETURN hasil;
END$$
DELIMITER ;

-- -----------------------------------------------------------------------------
-- EKSEKUSI FUNCTION 1 (tanpa parameter) - langsung
-- -----------------------------------------------------------------------------
SELECT fn_total_pendapatan() AS total_pendapatan_selesai;

-- -----------------------------------------------------------------------------
-- EKSEKUSI FUNCTION 2 dalam query yang menggunakan JOIN 2 tabel
-- Menampilkan nama produk, kategori, harga asli, dan harga setelah diskon 10%
-- -----------------------------------------------------------------------------
SELECT
    pr.nama_produk,
    k.nama_kategori,
    pr.harga AS harga_asli,
    fn_harga_setelah_diskon(pr.harga, 10) AS harga_diskon_10persen
FROM produk pr
JOIN kategori k ON pr.id_kategori = k.id_kategori
ORDER BY pr.harga DESC
LIMIT 10;

-- Versi subquery: produk dengan harga di atas rata-rata, tampilkan harga diskonnya
SELECT
    nama_produk,
    harga,
    fn_harga_setelah_diskon(harga, 15) AS harga_diskon_15persen
FROM produk
WHERE harga > (SELECT AVG(harga) FROM produk)
ORDER BY harga DESC;

-- -----------------------------------------------------------------------------
-- TAMPILKAN DAFTAR FUNCTION
-- -----------------------------------------------------------------------------
SHOW FUNCTION STATUS WHERE Db = 'toko_online_uas';
-- =============================================================================
-- SOAL NOMOR 2b: STORED PROCEDURE (SCPMK 1161508 - 15 poin)
-- =============================================================================
USE toko_online_uas;

-- -----------------------------------------------------------------------------
-- PROCEDURE 1: TANPA PARAMETER
-- Kegunaan: memeriksa SEMUA produk satu per satu (pakai CURSOR + LOOP) untuk
-- mendeteksi produk dengan stok menipis (< 30), lalu mencatatnya ke log_stok
-- sebagai peringatan. Berguna dijalankan terjadwal (event) untuk monitoring stok.
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS proc_cek_stok_menipis;
DELIMITER $$
CREATE PROCEDURE proc_cek_stok_menipis()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id_produk INT;
    DECLARE v_stok INT;
    DECLARE v_nama VARCHAR(100);

    -- CURSOR: mengambil semua produk beserta stoknya
    DECLARE cur_produk CURSOR FOR
        SELECT id_produk, nama_produk, stok FROM produk;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_produk;

    baca_loop: LOOP
        FETCH cur_produk INTO v_id_produk, v_nama, v_stok;
        IF v_done = 1 THEN
            LEAVE baca_loop;
        END IF;

        -- CONTROL FLOW: IF untuk menentukan produk stok menipis
        IF v_stok < 30 THEN
            INSERT INTO log_stok (id_produk, jenis_perubahan, stok_sebelum, stok_sesudah, keterangan)
            VALUES (v_id_produk, 'PERINGATAN_STOK_MENIPIS', v_stok, v_stok,
                    CONCAT('Stok produk "', v_nama, '" tinggal ', v_stok, ' unit'));
        END IF;
    END LOOP baca_loop;

    CLOSE cur_produk;
END$$
DELIMITER ;

-- -----------------------------------------------------------------------------
-- PROCEDURE 2: DENGAN 2 PARAMETER (IN dan OUT)
-- Kegunaan: mengubah status sebuah pesanan (IN) dan mengembalikan pesan
-- konfirmasi hasil perubahan (OUT), memanfaatkan CASE sebagai control flow.
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS proc_ubah_status_pesanan;
DELIMITER $$
CREATE PROCEDURE proc_ubah_status_pesanan(
    IN p_id_pesanan INT,
    IN p_status_baru VARCHAR(30),
    OUT p_pesan VARCHAR(150)
)
BEGIN
    DECLARE v_status_lama VARCHAR(30);
    DECLARE v_exists INT DEFAULT 0;

    SELECT COUNT(*) INTO v_exists FROM pesanan WHERE id_pesanan = p_id_pesanan;

    IF v_exists = 0 THEN
        SET p_pesan = CONCAT('Gagal: pesanan dengan id ', p_id_pesanan, ' tidak ditemukan');
    ELSE
        SELECT status_pesanan INTO v_status_lama FROM pesanan WHERE id_pesanan = p_id_pesanan;

        -- CONTROL FLOW: CASE untuk validasi status yang diperbolehkan
        CASE p_status_baru
            WHEN 'Menunggu Pembayaran' THEN
                UPDATE pesanan SET status_pesanan = p_status_baru WHERE id_pesanan = p_id_pesanan;
                SET p_pesan = CONCAT('Berhasil: status diubah dari ', v_status_lama, ' menjadi ', p_status_baru);
            WHEN 'Diproses' THEN
                UPDATE pesanan SET status_pesanan = p_status_baru WHERE id_pesanan = p_id_pesanan;
                SET p_pesan = CONCAT('Berhasil: status diubah dari ', v_status_lama, ' menjadi ', p_status_baru);
            WHEN 'Dikirim' THEN
                UPDATE pesanan SET status_pesanan = p_status_baru WHERE id_pesanan = p_id_pesanan;
                SET p_pesan = CONCAT('Berhasil: status diubah dari ', v_status_lama, ' menjadi ', p_status_baru);
            WHEN 'Selesai' THEN
                UPDATE pesanan SET status_pesanan = p_status_baru WHERE id_pesanan = p_id_pesanan;
                SET p_pesan = CONCAT('Berhasil: status diubah dari ', v_status_lama, ' menjadi ', p_status_baru);
            WHEN 'Dibatalkan' THEN
                UPDATE pesanan SET status_pesanan = p_status_baru WHERE id_pesanan = p_id_pesanan;
                SET p_pesan = CONCAT('Berhasil: status diubah dari ', v_status_lama, ' menjadi ', p_status_baru);
            ELSE
                SET p_pesan = CONCAT('Gagal: status "', p_status_baru, '" tidak valid');
        END CASE;
    END IF;
END$$
DELIMITER ;

-- -----------------------------------------------------------------------------
-- EKSEKUSI PROCEDURE 1 (tanpa parameter)
-- -----------------------------------------------------------------------------
CALL proc_cek_stok_menipis();
SELECT * FROM log_stok WHERE jenis_perubahan = 'PERINGATAN_STOK_MENIPIS';

-- -----------------------------------------------------------------------------
-- EKSEKUSI PROCEDURE 2 (dengan parameter IN, IN, OUT)
-- -----------------------------------------------------------------------------
CALL proc_ubah_status_pesanan(1, 'Dikirim', @pesan);
SELECT @pesan AS hasil;

CALL proc_ubah_status_pesanan(999, 'Dikirim', @pesan2);
SELECT @pesan2 AS hasil;

-- -----------------------------------------------------------------------------
-- TAMPILKAN DAFTAR STORED PROCEDURE
-- -----------------------------------------------------------------------------
SHOW PROCEDURE STATUS WHERE Db = 'toko_online_uas';
-- =============================================================================
-- SOAL NOMOR 2c: TRIGGER (SCPMK 1163809 - 15 poin)
-- =============================================================================
USE toko_online_uas;

-- -----------------------------------------------------------------------------
-- TRIGGER 1: AFTER UPDATE ON produk  (tujuan: LOG)
-- Setiap kali stok produk berubah, otomatis dicatat ke tabel log_stok,
-- memanfaatkan OLD (nilai sebelum) dan NEW (nilai sesudah) + IF sebagai control flow
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_after_update_stok_produk;
DELIMITER $$
CREATE TRIGGER trg_after_update_stok_produk
AFTER UPDATE ON produk
FOR EACH ROW
BEGIN
    IF NEW.stok <> OLD.stok THEN
        INSERT INTO log_stok (id_produk, jenis_perubahan, stok_sebelum, stok_sesudah, keterangan)
        VALUES (
            NEW.id_produk,
            IF(NEW.stok > OLD.stok, 'PENAMBAHAN_STOK', 'PENGURANGAN_STOK'),
            OLD.stok,
            NEW.stok,
            CONCAT('Stok produk "', NEW.nama_produk, '" berubah dari ', OLD.stok, ' menjadi ', NEW.stok)
        );
    END IF;
END$$
DELIMITER ;

-- -----------------------------------------------------------------------------
-- TRIGGER 2: BEFORE INSERT ON detail_pesanan  (tujuan: BUKAN log, tapi kalkulasi
-- otomatis + validasi + update stok terkait)
-- Saat baris detail_pesanan baru ditambahkan: otomatis hitung subtotal dan
-- kurangi stok produk yang bersangkutan. Memanfaatkan NEW.
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_before_insert_detail_pesanan;
DELIMITER $$
CREATE TRIGGER trg_before_insert_detail_pesanan
BEFORE INSERT ON detail_pesanan
FOR EACH ROW
BEGIN
    -- kalkulasi otomatis subtotal
    SET NEW.subtotal = NEW.jumlah * NEW.harga_satuan;
END$$
DELIMITER ;

-- Trigger tambahan pendukung trigger 2: AFTER INSERT untuk mengurangi stok
-- (dipisah dari BEFORE INSERT karena UPDATE ke tabel lain lebih aman dilakukan
-- setelah baris berhasil disimpan)
DROP TRIGGER IF EXISTS trg_after_insert_kurangi_stok;
DELIMITER $$
CREATE TRIGGER trg_after_insert_kurangi_stok
AFTER INSERT ON detail_pesanan
FOR EACH ROW
BEGIN
    UPDATE produk
    SET stok = stok - NEW.jumlah
    WHERE id_produk = NEW.id_produk;
END$$
DELIMITER ;

-- -----------------------------------------------------------------------------
-- EKSEKUSI EVENT UNTUK TRIGGER 1: UPDATE stok produk
-- -----------------------------------------------------------------------------
SELECT id_produk, nama_produk, stok FROM produk WHERE id_produk = 1;
UPDATE produk SET stok = stok + 50 WHERE id_produk = 1;
SELECT id_produk, nama_produk, stok FROM produk WHERE id_produk = 1;
SELECT * FROM log_stok WHERE id_produk = 1 ORDER BY id_log DESC LIMIT 3;

-- -----------------------------------------------------------------------------
-- EKSEKUSI EVENT UNTUK TRIGGER 2: INSERT baris baru ke detail_pesanan
-- -----------------------------------------------------------------------------
SELECT stok FROM produk WHERE id_produk = 2;

-- CATATAN PENTING: harga TIDAK BOLEH diambil lewat subquery ke tabel produk
-- di dalam statement INSERT yang sama, karena trigger AFTER INSERT di bawah
-- ini melakukan UPDATE ke tabel produk juga. MySQL melarang sebuah trigger
-- memodifikasi tabel yang sedang dipakai/dibaca oleh statement pemicunya
-- (error #1442: "Can't update table 'produk' in stored function/trigger
-- because it is already used by statement which invoked this stored
-- function/trigger"). Solusinya: ambil dulu harga ke variabel session,
-- baru gunakan variabel tersebut di statement INSERT.
SET @harga_produk_2 := (SELECT harga FROM produk WHERE id_produk = 2);

INSERT INTO detail_pesanan (id_pesanan, id_produk, jumlah, harga_satuan)
VALUES (1, 2, 3, @harga_produk_2);
SELECT * FROM detail_pesanan ORDER BY id_detail DESC LIMIT 1;  -- subtotal terisi otomatis
SELECT stok FROM produk WHERE id_produk = 2;                    -- stok berkurang otomatis

-- -----------------------------------------------------------------------------
-- TAMPILKAN DAFTAR TRIGGER
-- -----------------------------------------------------------------------------
SHOW TRIGGERS FROM toko_online_uas;
-- =============================================================================
-- SOAL NOMOR 2d: INDEX (SCPMK 1161510 - 10 poin)
-- Semua index di bawah menggunakan COMPOSITE KEY (lebih dari 1 kolom)
-- =============================================================================
USE toko_online_uas;

-- -----------------------------------------------------------------------------
-- CARA 1: Index dibuat SAAT MEMBUAT TABEL BARU (index inline di CREATE TABLE)
-- Tabel arsip ulasan dengan composite index langsung tertanam pada definisi tabel
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS ulasan_arsip;
CREATE TABLE ulasan_arsip (
    id_ulasan       INT PRIMARY KEY,
    id_pelanggan    INT NOT NULL,
    id_produk       INT NOT NULL,
    rating          TINYINT NOT NULL,
    komentar        VARCHAR(255),
    tanggal_ulasan  DATE NOT NULL,
    KEY idx_produk_rating (id_produk, rating)   -- composite index (2 kolom)
) ENGINE=InnoDB;

INSERT INTO ulasan_arsip
SELECT * FROM ulasan;

-- -----------------------------------------------------------------------------
-- CARA 2: Index dibuat dengan perintah CREATE INDEX
-- Composite index pada tabel ulasan (yang berisi 1500 baris) untuk kolom
-- yang sering dipakai bersamaan pada filter pencarian ulasan per produk & tanggal
-- -----------------------------------------------------------------------------
CREATE INDEX idx_ulasan_produk_tanggal
    ON ulasan (id_produk, tanggal_ulasan);

-- -----------------------------------------------------------------------------
-- CARA 3: Index dibuat dengan perintah ALTER TABLE
-- Composite index pada tabel pesanan untuk kolom pelanggan & tanggal pesan
-- -----------------------------------------------------------------------------
ALTER TABLE pesanan
    ADD INDEX idx_pesanan_pelanggan_tanggal (id_pelanggan, tanggal_pesan);

-- -----------------------------------------------------------------------------
-- PEMBUKTIAN DENGAN EXPLAIN: sebelum vs sesudah index
-- -----------------------------------------------------------------------------

-- (a) Query pada kolom yang SUDAH terindex (id_produk, tanggal_ulasan) -> tabel ulasan
EXPLAIN SELECT * FROM ulasan
WHERE id_produk = 10 AND tanggal_ulasan >= '2025-03-01';
-- Hasil EXPLAIN menunjukkan type = ref/range dan key = idx_ulasan_produk_tanggal,
-- artinya MySQL langsung menuju baris yang relevan lewat index, tanpa full scan.

-- (b) Query serupa tapi pada kolom yang TIDAK ada index-nya (komentar) -> tabel ulasan
EXPLAIN SELECT * FROM ulasan
WHERE komentar = 'Barang bagus sesuai deskripsi';
-- Hasil EXPLAIN menunjukkan type = ALL dan key = NULL, artinya MySQL harus
-- memindai (full table scan) seluruh 1500 baris tabel ulasan satu per satu.
-- Perbandingan ini menunjukkan index secara signifikan mengurangi jumlah baris
-- yang perlu diperiksa (rows) sehingga query menjadi jauh lebih cepat.

-- (c) Query pada tabel arsip menggunakan composite index dari CARA 1
EXPLAIN SELECT * FROM ulasan_arsip
WHERE id_produk = 10 AND rating = 5;

-- (d) Query pada tabel pesanan menggunakan composite index dari CARA 3
EXPLAIN SELECT * FROM pesanan
WHERE id_pelanggan = 3 AND tanggal_pesan >= '2025-01-01';

-- -----------------------------------------------------------------------------
-- TAMPILKAN DAFTAR INDEX
-- -----------------------------------------------------------------------------
SHOW INDEX FROM ulasan_arsip;
SHOW INDEX FROM ulasan;
SHOW INDEX FROM pesanan;
-- =============================================================================
-- SOAL NOMOR 2e: VIEW (SCPMK 1161611 - 10 poin)
-- =============================================================================
USE toko_online_uas;

-- -----------------------------------------------------------------------------
-- VIEW 1: HORIZONTAL VIEW
-- Menampilkan SEMUA KOLOM tapi hanya SEBAGIAN BARIS (produk kategori Elektronik)
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_produk_elektronik;
CREATE VIEW v_produk_elektronik AS
SELECT id_produk, nama_produk, id_kategori, id_supplier, harga, stok, deskripsi
FROM produk
WHERE id_kategori = 1;

-- -----------------------------------------------------------------------------
-- VIEW 2: VERTICAL VIEW
-- Menampilkan SEMUA BARIS tapi hanya SEBAGIAN KOLOM (kontak pelanggan saja)
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_kontak_pelanggan;
CREATE VIEW v_kontak_pelanggan AS
SELECT id_pelanggan, nama, email, no_telepon
FROM pelanggan;

-- -----------------------------------------------------------------------------
-- VIEW 3: VIEW INSIDE VIEW (dibangun di atas VIEW 1)
-- Menyaring lebih lanjut produk elektronik yang stoknya masih banyak (>50)
-- Menggunakan WITH CHECK OPTION CASCADED, artinya setiap INSERT/UPDATE lewat
-- view ini WAJIB memenuhi kondisi WHERE di view ini *dan* di view induknya (v1)
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_produk_elektronik_stok_banyak;
CREATE VIEW v_produk_elektronik_stok_banyak AS
SELECT id_produk, nama_produk, id_kategori, id_supplier, harga, stok, deskripsi
FROM v_produk_elektronik
WHERE stok > 50
WITH CASCADED CHECK OPTION;

-- -----------------------------------------------------------------------------
-- EKSEKUSI UPDATE MELALUI VIEW
-- Menaikkan harga 5% untuk produk elektronik dengan stok banyak, lewat v3
-- -----------------------------------------------------------------------------
SELECT id_produk, nama_produk, harga, stok FROM v_produk_elektronik_stok_banyak;

UPDATE v_produk_elektronik_stok_banyak
SET harga = harga * 1.05
WHERE id_produk = (SELECT id_produk FROM (SELECT id_produk FROM v_produk_elektronik_stok_banyak LIMIT 1) t);

SELECT id_produk, nama_produk, harga, stok FROM v_produk_elektronik_stok_banyak;

-- -----------------------------------------------------------------------------
-- EKSEKUSI INSERT MELALUI VIEW
-- (a) INSERT yang MEMENUHI check option (kategori elektronik & stok > 50) -> berhasil
-- -----------------------------------------------------------------------------
INSERT INTO v_produk_elektronik_stok_banyak
    (nama_produk, id_kategori, id_supplier, harga, stok, deskripsi)
VALUES
    ('Adaptor USB Hub 4 Port', 1, 4, 45000, 100, 'Adaptor USB hub multifungsi');

SELECT * FROM v_produk_elektronik_stok_banyak WHERE nama_produk = 'Adaptor USB Hub 4 Port';

-- (b) INSERT yang MELANGGAR check option (stok <= 50) -> DITOLAK oleh MySQL
-- Contoh (akan menghasilkan error "CHECK OPTION failed"):
-- INSERT INTO v_produk_elektronik_stok_banyak
--     (nama_produk, id_kategori, id_supplier, harga, stok, deskripsi)
-- VALUES
--     ('Kabel HDMI 2M', 1, 4, 30000, 10, 'Kabel HDMI');

-- -----------------------------------------------------------------------------
-- TAMPILKAN DAFTAR VIEW
-- -----------------------------------------------------------------------------
SELECT table_name AS nama_view
FROM information_schema.views
WHERE table_schema = 'toko_online_uas';
-- =============================================================================
-- SOAL NOMOR 2f: DATABASE SECURITY (SCPMK 1163812 - 15 poin)
-- =============================================================================
USE toko_online_uas;

-- -----------------------------------------------------------------------------
-- 1. MEMBUAT 3 USER
-- -----------------------------------------------------------------------------
DROP USER IF EXISTS 'admin_toko'@'localhost';
DROP USER IF EXISTS 'staf_gudang'@'localhost';
DROP USER IF EXISTS 'cs_toko'@'localhost';

CREATE USER 'admin_toko'@'localhost'   IDENTIFIED BY 'AdminToko#123';
CREATE USER 'staf_gudang'@'localhost'  IDENTIFIED BY 'StafGudang#123';
CREATE USER 'cs_toko'@'localhost'      IDENTIFIED BY 'CsToko#123';

-- -----------------------------------------------------------------------------
-- 2. MEMBUAT 3 ROLE
-- -----------------------------------------------------------------------------
DROP ROLE IF EXISTS 'role_admin';
DROP ROLE IF EXISTS 'role_gudang';
DROP ROLE IF EXISTS 'role_customer_service';

CREATE ROLE 'role_admin';
CREATE ROLE 'role_gudang';
CREATE ROLE 'role_customer_service';

-- -----------------------------------------------------------------------------
-- 3. MEMBERIKAN PRIVILEGE KE MASING-MASING ROLE, LALU ROLE KE USER
--    (setiap user bisa mengakses salah satu TABEL, VIEW, dan PROCEDURE)
-- -----------------------------------------------------------------------------

-- role_admin -> akses penuh ke tabel produk, view v_produk_elektronik,
--               dan procedure proc_ubah_status_pesanan
GRANT SELECT, INSERT, UPDATE, DELETE ON toko_online_uas.produk TO 'role_admin';
GRANT SELECT ON toko_online_uas.v_produk_elektronik TO 'role_admin';
GRANT EXECUTE ON PROCEDURE toko_online_uas.proc_ubah_status_pesanan TO 'role_admin';

-- role_gudang -> hanya boleh melihat & memperbarui stok produk (tabel produk),
--                lihat view v_produk_elektronik, dan eksekusi proc_cek_stok_menipis
GRANT SELECT, UPDATE ON toko_online_uas.produk TO 'role_gudang';
GRANT SELECT ON toko_online_uas.v_produk_elektronik TO 'role_gudang';
GRANT EXECUTE ON PROCEDURE toko_online_uas.proc_cek_stok_menipis TO 'role_gudang';

-- role_customer_service -> hanya boleh melihat data pesanan & kontak pelanggan
--                          (tabel pesanan), view v_kontak_pelanggan, dan
--                          eksekusi proc_ubah_status_pesanan (update status saja)
GRANT SELECT ON toko_online_uas.pesanan TO 'role_customer_service';
GRANT SELECT ON toko_online_uas.v_kontak_pelanggan TO 'role_customer_service';
GRANT EXECUTE ON PROCEDURE toko_online_uas.proc_ubah_status_pesanan TO 'role_customer_service';

-- Menetapkan role ke masing-masing user
GRANT 'role_admin' TO 'admin_toko'@'localhost';
GRANT 'role_gudang' TO 'staf_gudang'@'localhost';
GRANT 'role_customer_service' TO 'cs_toko'@'localhost';

-- Mengaktifkan role secara otomatis saat user login
-- Catatan dialek: MySQL 8 memakai "SET DEFAULT ROLE 'x' TO 'user'@'host'",
-- sedangkan MariaDB memakai kata kunci FOR (bukan TO). Sintaks di bawah ini
-- memakai dialek MariaDB.
SET DEFAULT ROLE 'role_admin' FOR 'admin_toko'@'localhost';
SET DEFAULT ROLE 'role_gudang' FOR 'staf_gudang'@'localhost';
SET DEFAULT ROLE 'role_customer_service' FOR 'cs_toko'@'localhost';

FLUSH PRIVILEGES;

-- -----------------------------------------------------------------------------
-- 4. PEMBUKTIAN PRIVILEGE SUDAH DIBERIKAN
-- -----------------------------------------------------------------------------

-- (a) Cek grants tiap user (dari akun root/admin)
SHOW GRANTS FOR 'admin_toko'@'localhost';
SHOW GRANTS FOR 'staf_gudang'@'localhost';
SHOW GRANTS FOR 'cs_toko'@'localhost';

-- (b) Cek privilege yang melekat pada tiap role
SHOW GRANTS FOR 'role_admin';
SHOW GRANTS FOR 'role_gudang';
SHOW GRANTS FOR 'role_customer_service';

-- (c) PEMBUKTIAN LANGSUNG: login sebagai masing-masing user lalu jalankan query
--     (dijalankan di sesi/terminal terpisah setelah login sebagai user tsb)
--
--     mysql -u staf_gudang -p toko_online_uas
--     >  SELECT id_produk, nama_produk, stok FROM produk LIMIT 5;      -- berhasil (punya SELECT)
--     >  CALL proc_cek_stok_menipis();                                  -- berhasil (punya EXECUTE)
--     >  DELETE FROM produk WHERE id_produk = 1;                        -- DITOLAK (tidak punya privilege DELETE)
--
--     mysql -u cs_toko -p toko_online_uas
--     >  SELECT * FROM v_kontak_pelanggan LIMIT 5;                      -- berhasil (punya SELECT ke view)
--     >  SELECT * FROM produk;                                          -- DITOLAK (tidak ada privilege ke tabel produk)
--
-- Screenshot bagian (c) inilah yang perlu disematkan di laporan sebagai bukti
-- bahwa privilege benar-benar berfungsi (query yang diizinkan berhasil,
-- query yang tidak diizinkan ditolak dengan pesan "Access denied").
