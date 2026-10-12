-- =============================================================================
-- DATABASE: db_toko_buku_lentera
-- Studi Kasus Individu Hari 5 - Perancangan ERD Toko Buku Lentera
-- Engine: InnoDB | Charset: utf8mb4 | Target: MariaDB 10.4 / MySQL 8 (XAMPP)
-- =============================================================================
-- ENTITAS (5 tabel) DAN GRAIN
--   kategori          : 1 baris = 1 kategori buku
--   buku              : 1 baris = 1 jenis buku (judul) di katalog
--   pelanggan         : 1 baris = 1 pelanggan terdaftar
--   transaksi         : 1 baris = 1 transaksi penjualan (1 nomor pesanan)
--   detail_transaksi  : 1 baris = 1 jenis buku dalam 1 transaksi
--
-- RELASI
--   kategori  1 --- N buku
--   pelanggan 1 --- N transaksi
--   transaksi 1 --- N detail_transaksi
--   buku      1 --- N detail_transaksi
--   (transaksi dan buku berhubungan M:N, dipecah lewat detail_transaksi)
--
-- ASUMSI DESAIN (narasi tidak menentukan, perlu diverifikasi)
--   1. Kode (pelanggan, buku, kategori, pesanan) bertipe VARCHAR berformat,
--      karena narasi menyebut "kode" unik, bukan nomor urut otomatis.
--   2. kanal_penjualan dan status_pesanan memakai ENUM agar tetap 5 entitas
--      sesuai ruang lingkup soal.
--   3. PK detail_transaksi adalah kunci gabungan (nomor_pesanan, kode_buku),
--      sehingga buku yang sama dalam satu transaksi hanya boleh satu baris
--      (3 eksemplar = 1 baris dengan jumlah 3).
--   4. Total transaksi TIDAK disimpan. Dihitung dari jumlah x harga_jual
--      agar tidak ada data turunan yang bisa tidak sinkron.
--   5. kode_pelanggan di transaksi wajib diisi (NOT NULL). Pembeli yang
--      tidak terdaftar berada di luar ruang lingkup.
--   6. Satu buku punya satu penulis, disimpan sebagai atribut penulis.
--   7. kota adalah atribut pelanggan, bukan tabel terpisah.
--   8. email tidak dibuat UNIQUE karena narasi tidak menyebutnya.
--   9. jumlah harus > 0. harga_jual dan harga_katalog tidak boleh negatif.
--  10. Semua FK memakai RESTRICT: pelanggan atau buku yang sudah punya
--      transaksi tidak bisa dihapus, supaya riwayat penjualan tetap utuh.
--  11. status_tersedia: 1 = tersedia dijual, 0 = tidak tersedia.
--  12. harga_jual disimpan per baris detail, sehingga tetap tertelusur
--      meskipun harga_katalog berubah.
-- =============================================================================

CREATE DATABASE IF NOT EXISTS `db_toko_buku_lentera`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `db_toko_buku_lentera`;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `detail_transaksi`;
DROP TABLE IF EXISTS `transaksi`;
DROP TABLE IF EXISTS `buku`;
DROP TABLE IF EXISTS `pelanggan`;
DROP TABLE IF EXISTS `kategori`;

SET FOREIGN_KEY_CHECKS = 1;

-- -----------------------------------------------------------------------------
-- Tabel: kategori
-- Grain: 1 baris = 1 kategori buku
-- -----------------------------------------------------------------------------
CREATE TABLE `kategori` (
  `kode_kategori` VARCHAR(10)  NOT NULL COMMENT 'PK. Kode kategori, mis. KAT-01',
  `nama_kategori` VARCHAR(50)  NOT NULL COMMENT 'Nama kategori, mis. Teknologi',
  PRIMARY KEY (`kode_kategori`),
  UNIQUE KEY `uq_kategori_nama` (`nama_kategori`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Kategori buku yang dikelola toko';

-- -----------------------------------------------------------------------------
-- Tabel: buku
-- Grain: 1 baris = 1 jenis buku (judul) di katalog
-- -----------------------------------------------------------------------------
CREATE TABLE `buku` (
  `kode_buku`       VARCHAR(10)   NOT NULL COMMENT 'PK. Kode buku unik, mis. BK-001',
  `judul`           VARCHAR(150)  NOT NULL,
  `penulis`         VARCHAR(100)  NOT NULL,
  `harga_katalog`   DECIMAL(12,2) NOT NULL COMMENT 'Harga katalog saat ini',
  `status_tersedia` TINYINT(1)    NOT NULL DEFAULT 1 COMMENT '1 = tersedia dijual, 0 = tidak tersedia',
  `kode_kategori`   VARCHAR(10)   NOT NULL COMMENT 'FK ke kategori',
  PRIMARY KEY (`kode_buku`),
  KEY `idx_buku_kategori` (`kode_kategori`),
  CONSTRAINT `fk_buku_kategori` FOREIGN KEY (`kode_kategori`)
      REFERENCES `kategori` (`kode_kategori`)
      ON DELETE RESTRICT,
  CONSTRAINT `ck_buku_harga` CHECK (`harga_katalog` >= 0),
  CONSTRAINT `ck_buku_status` CHECK (`status_tersedia` IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Katalog buku';

-- -----------------------------------------------------------------------------
-- Tabel: pelanggan
-- Grain: 1 baris = 1 pelanggan terdaftar
-- -----------------------------------------------------------------------------
CREATE TABLE `pelanggan` (
  `kode_pelanggan` VARCHAR(10)  NOT NULL COMMENT 'PK. Kode pelanggan unik, mis. PLG-001',
  `nama_lengkap`   VARCHAR(100) NOT NULL,
  `no_telepon`     VARCHAR(20)  NOT NULL,
  `email`          VARCHAR(100) NOT NULL,
  `kota`           VARCHAR(50)  NOT NULL COMMENT 'Kota tempat tinggal',
  PRIMARY KEY (`kode_pelanggan`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Pelanggan terdaftar';

-- -----------------------------------------------------------------------------
-- Tabel: transaksi
-- Grain: 1 baris = 1 transaksi penjualan atas nama 1 pelanggan
-- -----------------------------------------------------------------------------
CREATE TABLE `transaksi` (
  `nomor_pesanan`   VARCHAR(15) NOT NULL COMMENT 'PK. Nomor pesanan unik, mis. ORD-001',
  `kode_pelanggan`  VARCHAR(10) NOT NULL COMMENT 'FK ke pelanggan',
  `tanggal_waktu`   DATETIME    NOT NULL COMMENT 'Tanggal dan waktu transaksi',
  `kanal_penjualan` ENUM('Toko Langsung','Online') NOT NULL,
  `status_pesanan`  ENUM('Menunggu Pembayaran','Diproses','Selesai','Dibatalkan')
                    NOT NULL DEFAULT 'Menunggu Pembayaran',
  PRIMARY KEY (`nomor_pesanan`),
  KEY `idx_transaksi_pelanggan` (`kode_pelanggan`),
  KEY `idx_transaksi_tanggal` (`tanggal_waktu`),
  CONSTRAINT `fk_transaksi_pelanggan` FOREIGN KEY (`kode_pelanggan`)
      REFERENCES `pelanggan` (`kode_pelanggan`)
      ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Transaksi penjualan';

-- -----------------------------------------------------------------------------
-- Tabel: detail_transaksi (tabel penghubung M:N transaksi dan buku)
-- Grain: 1 baris = 1 jenis buku dalam 1 transaksi
-- -----------------------------------------------------------------------------
CREATE TABLE `detail_transaksi` (
  `nomor_pesanan` VARCHAR(15)   NOT NULL COMMENT 'PK + FK ke transaksi',
  `kode_buku`     VARCHAR(10)   NOT NULL COMMENT 'PK + FK ke buku',
  `jumlah`        INT           NOT NULL COMMENT 'Jumlah eksemplar',
  `harga_jual`    DECIMAL(12,2) NOT NULL COMMENT 'Harga jual per eksemplar saat transaksi',
  PRIMARY KEY (`nomor_pesanan`, `kode_buku`),
  KEY `idx_detail_buku` (`kode_buku`),
  CONSTRAINT `fk_detail_transaksi` FOREIGN KEY (`nomor_pesanan`)
      REFERENCES `transaksi` (`nomor_pesanan`)
      ON DELETE RESTRICT,
  CONSTRAINT `fk_detail_buku` FOREIGN KEY (`kode_buku`)
      REFERENCES `buku` (`kode_buku`)
      ON DELETE RESTRICT,
  CONSTRAINT `ck_detail_jumlah` CHECK (`jumlah` > 0),
  CONSTRAINT `ck_detail_harga` CHECK (`harga_jual` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Rincian buku dalam setiap transaksi';

-- =============================================================================
-- DATA CONTOH
-- =============================================================================

INSERT INTO `kategori` (`kode_kategori`, `nama_kategori`) VALUES
('KAT-01', 'Teknologi'),
('KAT-02', 'Bisnis'),
('KAT-03', 'Pendidikan'),
('KAT-04', 'Fiksi');

INSERT INTO `buku` (`kode_buku`, `judul`, `penulis`, `harga_katalog`, `status_tersedia`, `kode_kategori`) VALUES
('BK-001', 'Dasar Pemrograman Web Dinamis Menggunakan PHP', 'Abdul Kadir',            85000, 1, 'KAT-01'),
('BK-002', 'Keamanan Sistem Informasi Berbasis Internet',   'Budi Rahardjo',         120000, 1, 'KAT-01'),
('BK-003', 'Disruption',                                    'Rhenald Kasali',         95000, 1, 'KAT-02'),
('BK-004', 'Self Driving',                                  'Rhenald Kasali',         78000, 1, 'KAT-02'),
('BK-005', 'Sekolahnya Manusia',                            'Munif Chatib',           65000, 1, 'KAT-03'),
('BK-006', 'Sokola Rimba',                                  'Butet Manurung',         70000, 1, 'KAT-03'),
('BK-007', 'Laskar Pelangi',                                'Andrea Hirata',          60000, 1, 'KAT-04'),
('BK-008', 'Bumi Manusia',                                  'Pramoedya Ananta Toer',  75000, 0, 'KAT-04');

INSERT INTO `pelanggan` (`kode_pelanggan`, `nama_lengkap`, `no_telepon`, `email`, `kota`) VALUES
('PLG-001', 'Sari Wulandari', '081234567801', 'sari.w@example.com',  'Bandung'),
('PLG-002', 'Budi Santoso',   '081234567802', 'budi.s@example.com',  'Jakarta'),
('PLG-003', 'Citra Lestari',  '081234567803', 'citra.l@example.com', 'Surabaya'),
('PLG-004', 'Dimas Aditya',   '081234567804', 'dimas.a@example.com', 'Bandung'),
('PLG-005', 'Eka Putri',      '081234567805', 'eka.p@example.com',   'Yogyakarta');

INSERT INTO `transaksi` (`nomor_pesanan`, `kode_pelanggan`, `tanggal_waktu`, `kanal_penjualan`, `status_pesanan`) VALUES
('ORD-001', 'PLG-001', '2026-10-01 10:15:00', 'Online',         'Selesai'),
('ORD-002', 'PLG-002', '2026-10-01 14:30:00', 'Toko Langsung',  'Selesai'),
('ORD-003', 'PLG-001', '2026-10-03 09:05:00', 'Toko Langsung',  'Selesai'),
('ORD-004', 'PLG-003', '2026-10-04 19:45:00', 'Online',         'Diproses'),
('ORD-005', 'PLG-004', '2026-10-05 11:20:00', 'Online',         'Menunggu Pembayaran'),
('ORD-006', 'PLG-005', '2026-10-06 16:10:00', 'Online',         'Dibatalkan'),
('ORD-007', 'PLG-002', '2026-10-08 13:00:00', 'Toko Langsung',  'Selesai');

-- Catatan contoh: ORD-001 membeli BK-001 sebanyak 3 eksemplar sebagai 1 baris,
-- dengan harga jual 82000 (berbeda dari harga katalog 85000).
INSERT INTO `detail_transaksi` (`nomor_pesanan`, `kode_buku`, `jumlah`, `harga_jual`) VALUES
('ORD-001', 'BK-001', 3,  82000),
('ORD-001', 'BK-003', 1,  95000),
('ORD-002', 'BK-001', 1,  85000),
('ORD-002', 'BK-007', 2,  60000),
('ORD-003', 'BK-002', 1, 120000),
('ORD-003', 'BK-005', 1,  65000),
('ORD-004', 'BK-001', 2,  85000),
('ORD-004', 'BK-004', 1,  78000),
('ORD-004', 'BK-006', 1,  70000),
('ORD-005', 'BK-002', 1, 120000),
('ORD-006', 'BK-007', 1,  60000),
('ORD-007', 'BK-003', 2,  95000),
('ORD-007', 'BK-004', 1,  75000);

-- =============================================================================
-- QUERY UJI (dinonaktifkan; hapus tanda komentar untuk mencoba)
-- Asumsi: nilai penjualan dihitung dari transaksi berstatus 'Selesai' saja.
-- =============================================================================

-- 1. Nilai penjualan pada periode tertentu
-- SELECT SUM(d.jumlah * d.harga_jual) AS nilai_penjualan
-- FROM transaksi t
-- JOIN detail_transaksi d ON d.nomor_pesanan = t.nomor_pesanan
-- WHERE t.status_pesanan = 'Selesai'
--   AND t.tanggal_waktu >= '2026-10-01' AND t.tanggal_waktu < '2026-10-09';

-- 2. Buku yang paling banyak terjual
-- SELECT b.kode_buku, b.judul, SUM(d.jumlah) AS total_terjual
-- FROM detail_transaksi d
-- JOIN transaksi t ON t.nomor_pesanan = d.nomor_pesanan
-- JOIN buku b ON b.kode_buku = d.kode_buku
-- WHERE t.status_pesanan = 'Selesai'
-- GROUP BY b.kode_buku, b.judul
-- ORDER BY total_terjual DESC;

-- 3. Kategori dengan penjualan tertinggi
-- SELECT k.nama_kategori, SUM(d.jumlah * d.harga_jual) AS nilai_penjualan
-- FROM detail_transaksi d
-- JOIN transaksi t ON t.nomor_pesanan = d.nomor_pesanan
-- JOIN buku b ON b.kode_buku = d.kode_buku
-- JOIN kategori k ON k.kode_kategori = b.kode_kategori
-- WHERE t.status_pesanan = 'Selesai'
-- GROUP BY k.nama_kategori
-- ORDER BY nilai_penjualan DESC;

-- 4. Riwayat pembelian satu pelanggan (contoh: PLG-001)
-- SELECT t.nomor_pesanan, t.tanggal_waktu, b.judul, d.jumlah, d.harga_jual
-- FROM pelanggan p
-- JOIN transaksi t ON t.kode_pelanggan = p.kode_pelanggan
-- JOIN detail_transaksi d ON d.nomor_pesanan = t.nomor_pesanan
-- JOIN buku b ON b.kode_buku = d.kode_buku
-- WHERE p.kode_pelanggan = 'PLG-001'
-- ORDER BY t.tanggal_waktu;
