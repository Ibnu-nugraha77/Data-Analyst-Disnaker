-- =============================================================================
-- DATABASE IMPORT SCRIPT FOR XAMPP (phpMyAdmin / MariaDB / MySQL)
-- =============================================================================
-- Title: Logistics Delivery & Fulfillment Optimization Analytics (LD-FOA) - MODUL OPERASIONAL
-- Document ID: BRD-LOG-2026-001 (Final Approved Version 1.0)
-- Supporting Evidence: DOC-EVID-LOG-2026-001 through 004
-- Business Owner: Haris Wahyudin (Manajer Operasional Logistik)
-- Lead Data Analyst: Ibnu (Data Analyst Lead) & Anwar (Notulen)
-- Database Engine: InnoDB | Character Set: utf8mb4 | Collation: utf8mb4_unicode_ci
-- Generation Date: 2026-10-08
-- Modul operasional saja (17 tabel OMS/WMS/HR/CS + 12 view + 2 prosedur).
-- Tabel BRD tidak disertakan (ada di Kel_4_db_ldfoa_logistics_xampp_erd_clean.sql). Semua tabel terhubung lewat PK/FK (28 FK).
-- =============================================================================
-- INSTRUCTIONS FOR XAMPP USERS:
-- 1. Ensure MySQL and Apache are started in the XAMPP Control Panel.
-- 2. Open phpMyAdmin: http://localhost/phpmyadmin/
-- 3. Click the 'Import' tab in the top menu bar.
-- 4. Click 'Choose File' and select 'Kel_4_db_ldfoa_operasional_xampp.sql'.
-- 5. Click 'Go' at the bottom to execute the import.
--    The database `db_ldfoa_operasional` will be created automatically.
-- Alternatively, via Command Line (CMD / PowerShell in xampp/mysql/bin):
--    mysql -u root -p < Kel_4_db_ldfoa_operasional_xampp.sql
-- =============================================================================

SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = 'NO_AUTO_VALUE_ON_ZERO';
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = '+07:00'; -- Asia/Jakarta (WIB) Standard Timezone

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- -----------------------------------------------------------------------------
-- 1. CREATE AND SELECT DATABASE
-- -----------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS `db_ldfoa_operasional` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `db_ldfoa_operasional`;

-- -----------------------------------------------------------------------------
-- DROP EXISTING OBJECTS (Clean Setup)
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS `vw_executive_summary_dashboard`;
DROP VIEW IF EXISTS `vw_kpi01_sla_breach_rate`;
DROP VIEW IF EXISTS `vw_kpi02_qc_packing_queue_bottleneck`;
DROP VIEW IF EXISTS `vw_kpi03_stockout_incidents_summary`;
DROP VIEW IF EXISTS `vw_kpi04_complaint_and_rating_summary`;
DROP VIEW IF EXISTS `vw_kpi05_shift_throughput_analysis`;
DROP VIEW IF EXISTS `vw_aq01_sla_delay_distribution`;
DROP VIEW IF EXISTS `vw_aq02_stage_cycle_time_breakdown`;
DROP VIEW IF EXISTS `vw_aq03_hourly_inflow_vs_queue_time`;
DROP VIEW IF EXISTS `vw_aq04_stockout_impact_on_fulfillment`;
DROP VIEW IF EXISTS `vw_aq05_shift_capacity_gap`;
DROP VIEW IF EXISTS `vw_aq06_damaged_goods_vs_bubble_wrap`;

DROP TABLE IF EXISTS `fact_order_fulfillment`;
DROP TABLE IF EXISTS `order_fulfillment_lifecycle`;
DROP TABLE IF EXISTS `marketplace_store_reviews`;
DROP TABLE IF EXISTS `cs_complaint_tickets`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `fact_workforce_throughput_daily`;
DROP TABLE IF EXISTS `hr_attendance_log`;
DROP TABLE IF EXISTS `material_stockout_incidents`;
DROP TABLE IF EXISTS `material_inventory_stock`;
DROP TABLE IF EXISTS `dim_packaging_material`;
DROP TABLE IF EXISTS `dim_sla_rule`;
DROP TABLE IF EXISTS `dim_employee`;
DROP TABLE IF EXISTS `dim_shift`;
DROP TABLE IF EXISTS `dim_expedition`;
DROP TABLE IF EXISTS `dim_subdivision`;
DROP TABLE IF EXISTS `dim_customer_masked`;
DROP TABLE IF EXISTS `dim_sales_channel`;


-- =============================================================================
-- PART 3: MASTER & DIMENSION TABLES
-- =============================================================================

-- Table: dim_sales_channel
CREATE TABLE `dim_sales_channel` (
  `channel_id` VARCHAR(20) NOT NULL COMMENT 'Kode Unik Channel Penjualan',
  `channel_name` VARCHAR(100) NOT NULL COMMENT 'Nama Channel (Shopee, Tokopedia, dll)',
  `channel_type` ENUM('MARKETPLACE', 'DIRECT_WEB', 'B2B_PARTNER') NOT NULL DEFAULT 'MARKETPLACE',
  `sla_standard_hours` INT NOT NULL DEFAULT 24 COMMENT 'Batas Waktu Standar SLA (Jam)',
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`channel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dimensi Channel Penjualan Omnichannel';

INSERT INTO `dim_sales_channel` VALUES
('SHOPEE', 'Shopee Official Store', 'MARKETPLACE', 24, 1),
('TOKOPEDIA', 'Tokopedia Mall Store', 'MARKETPLACE', 24, 1),
('LAZADA', 'Lazada Flagship Store', 'MARKETPLACE', 24, 1),
('TIKTOK_SHOP', 'TikTok Shop Live Mall', 'MARKETPLACE', 24, 1),
('WEBSTORE', 'Direct E-Commerce Webstore', 'DIRECT_WEB', 24, 1);

-- Table: dim_customer_masked
-- Kepatuhan UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi (UU PDP)
CREATE TABLE `dim_customer_masked` (
  `customer_id` VARCHAR(32) NOT NULL COMMENT 'ID Anonim Pelanggan',
  `customer_masked_name` VARCHAR(100) NOT NULL COMMENT 'Nama Ter-masking (UU PDP)',
  `customer_masked_phone` VARCHAR(50) NOT NULL COMMENT 'Nomor Telepon Ter-masking',
  `city` VARCHAR(100) NOT NULL COMMENT 'Kota Tujuan',
  `province` VARCHAR(100) NOT NULL COMMENT 'Provinsi',
  `shipping_zone` ENUM('ZONA_1_JABODETABEK', 'ZONA_2_JAWA_BALI', 'ZONA_3_LUAR_JAWA') NOT NULL DEFAULT 'ZONA_1_JABODETABEK',
  PRIMARY KEY (`customer_id`),
  KEY `idx_zone` (`shipping_zone`),
  KEY `idx_city` (`city`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dimensi Pelanggan Ter-masking (UU PDP No. 27/2022)';

INSERT INTO `dim_customer_masked` VALUES
('CUST-10001', 'A*** P***', '0812****4321', 'Jakarta Selatan', 'DKI Jakarta', 'ZONA_1_JABODETABEK'),
('CUST-10002', 'B*** S***', '0813****9876', 'Tangerang Selatan', 'Banten', 'ZONA_1_JABODETABEK'),
('CUST-10003', 'C*** W***', '0857****1234', 'Bandung', 'Jawa Barat', 'ZONA_2_JAWA_BALI'),
('CUST-10004', 'D*** K***', '0878****5678', 'Surabaya', 'Jawa Timur', 'ZONA_2_JAWA_BALI'),
('CUST-10005', 'E*** M***', '0821****8765', 'Medan', 'Sumatera Utara', 'ZONA_3_LUAR_JAWA'),
('CUST-10006', 'F*** H***', '0811****3456', 'Makassar', 'Sulawesi Selatan', 'ZONA_3_LUAR_JAWA'),
('CUST-10007', 'G*** R***', '0819****2345', 'Semarang', 'Jawa Tengah', 'ZONA_2_JAWA_BALI'),
('CUST-10008', 'H*** N***', '0852****6789', 'Denpasar', 'Bali', 'ZONA_2_JAWA_BALI'),
('CUST-10009', 'I*** Z***', '0817****7890', 'Bekasi', 'Jawa Barat', 'ZONA_1_JABODETABEK'),
('CUST-10010', 'J*** T***', '0822****4567', 'Depok', 'Jawa Barat', 'ZONA_1_JABODETABEK'),
('CUST-10011', 'K*** L***', '0818****1122', 'Bogor', 'Jawa Barat', 'ZONA_1_JABODETABEK'),
('CUST-10012', 'L*** S***', '0856****3344', 'Yogyakarta', 'DI Yogyakarta', 'ZONA_2_JAWA_BALI'),
('CUST-10013', 'M*** F***', '0813****5566', 'Palembang', 'Sumatera Selatan', 'ZONA_3_LUAR_JAWA'),
('CUST-10014', 'N*** B***', '0877****7788', 'Balikpapan', 'Kalimantan Timur', 'ZONA_3_LUAR_JAWA'),
('CUST-10015', 'O*** D***', '0812****9900', 'Malang', 'Jawa Timur', 'ZONA_2_JAWA_BALI');

-- Table: dim_subdivision
CREATE TABLE `dim_subdivision` (
  `subdivision_id` VARCHAR(20) NOT NULL COMMENT 'ID Subdivisi',
  `subdivision_name` VARCHAR(100) NOT NULL COMMENT 'Nama Subdivisi Alur Pemrosesan',
  `process_stage_order` INT NOT NULL COMMENT 'Urutan Aliran Proses (1-6)',
  `owner_role` VARCHAR(100) NOT NULL COMMENT 'Penanggung Jawab',
  `system_source` VARCHAR(50) NOT NULL COMMENT 'Sistem Asal (OMS / WMS / Ekspedisi)',
  `standard_duration_minutes` INT NOT NULL COMMENT 'SLA Durasi Standar (Menit)',
  `bottleneck_severity` ENUM('NORMAL', 'WARNING', 'CRITICAL_BOTTLENECK') NOT NULL DEFAULT 'NORMAL',
  `description` TEXT NOT NULL,
  PRIMARY KEY (`subdivision_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dimensi Subdivisi & Tahapan Proses Internal Gudang';

INSERT INTO `dim_subdivision` VALUES
('ROUTING', 'Subdivisi Routing & OMS', 1, 'Tim Routing & OMS Lead', 'OMS Prod Database', 30, 'NORMAL', 'Alokasi pesanan masuk terverifikasi ke pusat gudang'),
('PICKING', 'Subdivisi Picking Gudang', 2, 'Kurir Gudang (Picker) Lead', 'WMS Central DB', 45, 'NORMAL', 'Pengambilan barang dari rak inventaris oleh kurir gudang'),
('QC', 'Subdivisi Quality Control (QC)', 3, 'Supervisor QC', 'WMS Central DB', 30, 'NORMAL', 'Pemeriksaan fisik kesesuaian SKU dan pemindaian barcode'),
('QUEUE_PACKING', 'Stasiun Antrean Menuju Meja Packing', 4, 'Supervisor QC & Packing', 'WMS Area Transisi Buffer', 30, 'CRITICAL_BOTTLENECK', 'BOTTLENECK UTAMA: Area transisi buffer antara QC dan Packing (Median 110 menit)'),
('PACKING', 'Subdivisi Packing (Pengepakan)', 5, 'Supervisor Packing', 'WMS Central DB', 30, 'WARNING', 'Pembungkusan bubble wrap, papan siku, dan penempelan thermal resi'),
('STAGING', 'Staging & Penyerahan Kurir (Handoff)', 6, 'Staging Staff & Kurir 3PL', 'WMS Manifest Table', 60, 'NORMAL', 'Penyerahan paket dan pemindaian manifest kurir pihak ketiga');

-- Table: dim_expedition
CREATE TABLE `dim_expedition` (
  `courier_code` VARCHAR(20) NOT NULL COMMENT 'Kode Ekspedisi',
  `courier_name` VARCHAR(100) NOT NULL COMMENT 'Nama Mitra Ekspedisi 3PL',
  `service_type` VARCHAR(50) NOT NULL COMMENT 'Layanan Pengiriman',
  `api_integration_status` ENUM('INTEGRATED_WEBHOOK', 'MANUAL_MANIFEST', 'PARTIAL_API') NOT NULL DEFAULT 'INTEGRATED_WEBHOOK',
  `contact_person` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`courier_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dimensi Mitra Kurir Ekspedisi Logistik Pihak Ketiga (3PL)';

INSERT INTO `dim_expedition` VALUES
('JNT', 'J&T Express', 'Reguler & EZ', 'INTEGRATED_WEBHOOK', 'Account Manager J&T (Gudang Pusat)'),
('SICEPAT', 'SiCepat Ekspres', 'SIUNTUNG & BEST', 'INTEGRATED_WEBHOOK', 'Key Account SiCepat'),
('JNE', 'JNE Express', 'REG & YES', 'INTEGRATED_WEBHOOK', 'Hub Coordinator JNE'),
('ANTERAJA', 'Anteraja Logistik', 'Reguler & Next Day', 'PARTIAL_API', 'Dispatch Lead Anteraja'),
('GOSEND', 'GoSend Instant / SameDay', 'Instant E-Commerce', 'INTEGRATED_WEBHOOK', 'Fleet Coordinator GoSend');

-- Table: dim_shift
CREATE TABLE `dim_shift` (
  `shift_id` VARCHAR(10) NOT NULL COMMENT 'ID Shift Kerja',
  `shift_name` VARCHAR(50) NOT NULL COMMENT 'Nama Shift',
  `start_time` TIME NOT NULL COMMENT 'Jam Mulai Kerja',
  `end_time` TIME NOT NULL COMMENT 'Jam Selesai Kerja',
  `is_peak_shift` TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Penanda Shift Puncak (Peak Hour)',
  `target_hourly_capacity` INT NOT NULL COMMENT 'Target Kapasitas Pesanan per Jam',
  `target_staff_count` INT NOT NULL COMMENT 'Target Jumlah Staf Ideal',
  `description` TEXT NOT NULL,
  PRIMARY KEY (`shift_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dimensi Giliran Kerja (Shift) Gudang';

INSERT INTO `dim_shift` VALUES
('SHIFT_1', 'Shift Pagi', '07:00:00', '15:00:00', 0, 350, 12, 'Shift pagi untuk pemrosesan order malam hari dan sisa antrean'),
('SHIFT_2', 'Shift Siang (Peak Order)', '15:00:00', '23:00:00', 1, 450, 14, 'PEAK SHIFT: Puncak order flash sale (Beban 450 order/jam vs kapasitas aktual 280, defisit 37%)'),
('SHIFT_3', 'Shift Malam', '23:00:00', '07:00:00', 0, 200, 8, 'Shift malam untuk penyelesaian sisa packing dan staging persiapan armada subuh');

-- Table: dim_employee
CREATE TABLE `dim_employee` (
  `employee_id` VARCHAR(20) NOT NULL,
  `full_name` VARCHAR(100) NOT NULL,
  `assigned_subdivision` VARCHAR(20) NOT NULL,
  `assigned_shift` VARCHAR(10) NOT NULL,
  `job_role` ENUM('PICKER', 'QC_INSPECTOR', 'PACKER', 'STAGING_STAFF', 'SUPERVISOR') NOT NULL,
  `status` ENUM('ACTIVE', 'LEAVE', 'RESIGNED') NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (`employee_id`),
  KEY `fk_emp_subdiv` (`assigned_subdivision`),
  KEY `fk_emp_shift` (`assigned_shift`),
  CONSTRAINT `fk_emp_subdiv` FOREIGN KEY (`assigned_subdivision`) REFERENCES `dim_subdivision` (`subdivision_id`),
  CONSTRAINT `fk_emp_shift` FOREIGN KEY (`assigned_shift`) REFERENCES `dim_shift` (`shift_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dimensi Tenaga Kerja Staf Gudang';

INSERT INTO `dim_employee` VALUES
('EMP-001', 'Bambang Supriyanto', 'PICKING', 'SHIFT_1', 'PICKER', 'ACTIVE'),
('EMP-002', 'Dedi Kurniawan', 'PICKING', 'SHIFT_1', 'PICKER', 'ACTIVE'),
('EMP-003', 'Eko Prasetyo', 'QC', 'SHIFT_1', 'QC_INSPECTOR', 'ACTIVE'),
('EMP-004', 'Fajar Ramadhan', 'QC', 'SHIFT_1', 'QC_INSPECTOR', 'ACTIVE'),
('EMP-005', 'Gilang Pratama', 'PACKING', 'SHIFT_1', 'PACKER', 'ACTIVE'),
('EMP-006', 'Hendra Wijaya', 'PACKING', 'SHIFT_1', 'PACKER', 'ACTIVE'),
('EMP-007', 'Irfan Hakim', 'STAGING', 'SHIFT_1', 'STAGING_STAFF', 'ACTIVE'),
('EMP-008', 'Joko Susilo', 'PICKING', 'SHIFT_2', 'PICKER', 'ACTIVE'),
('EMP-009', 'Krisna Murti', 'PICKING', 'SHIFT_2', 'PICKER', 'ACTIVE'),
('EMP-010', 'Lukman Hakim', 'QC', 'SHIFT_2', 'QC_INSPECTOR', 'ACTIVE'),
('EMP-011', 'Miftah Hidayat', 'QC', 'SHIFT_2', 'QC_INSPECTOR', 'ACTIVE'),
('EMP-012', 'Noval Ardiansyah', 'PACKING', 'SHIFT_2', 'PACKER', 'ACTIVE'),
('EMP-013', 'Oki Setiawan', 'PACKING', 'SHIFT_2', 'PACKER', 'ACTIVE'),
('EMP-014', 'Panji Gumilang', 'PACKING', 'SHIFT_2', 'PACKER', 'ACTIVE'),
('EMP-015', 'Qodir Jaelani', 'STAGING', 'SHIFT_2', 'STAGING_STAFF', 'ACTIVE'),
('EMP-016', 'Rian Hidayat', 'PICKING', 'SHIFT_3', 'PICKER', 'ACTIVE'),
('EMP-017', 'Surya Saputra', 'QC', 'SHIFT_3', 'QC_INSPECTOR', 'ACTIVE'),
('EMP-018', 'Taufik Ismail', 'PACKING', 'SHIFT_3', 'PACKER', 'ACTIVE'),
('EMP-019', 'Umar Faruk', 'STAGING', 'SHIFT_3', 'STAGING_STAFF', 'ACTIVE'),
('EMP-SPV-01', 'Ahmad Faisal', 'QC', 'SHIFT_1', 'SUPERVISOR', 'ACTIVE'),
('EMP-SPV-02', 'Budi Hartono', 'PACKING', 'SHIFT_2', 'SUPERVISOR', 'ACTIVE');

-- Table: dim_packaging_material
CREATE TABLE `dim_packaging_material` (
  `material_id` VARCHAR(20) NOT NULL COMMENT 'ID Material Kemasan',
  `material_name` VARCHAR(100) NOT NULL COMMENT 'Nama Bahan Pelindung Kemasan',
  `material_category` ENUM('PROTECTIVE', 'CONTAINER', 'LABEL', 'TAPE') NOT NULL DEFAULT 'PROTECTIVE',
  `unit_of_measure` VARCHAR(20) NOT NULL COMMENT 'Satuan (ROLL, LEMBAR, PCS)',
  `safety_stock_threshold` INT NOT NULL COMMENT 'Batas Minimum Stok Pengaman (Safety Stock)',
  `reorder_point` INT NOT NULL COMMENT 'Titik Pemesanan Ulang Otomatis (Reorder Point)',
  `lead_time_days` INT NOT NULL DEFAULT 3 COMMENT 'Waktu Tunggu Pengiriman Pemasok (Hari)',
  `current_stock_on_hand` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`material_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dimensi Material Kemasan & Pelindung Fisik';

INSERT INTO `dim_packaging_material` VALUES
('MAT-BUBBLE-01', 'Bubble Wrap Roll 1.25m x 50m Heavy Duty', 'PROTECTIVE', 'ROLL', 50, 100, 3, 42),
('MAT-BOARD-01', 'Papan Pelindung Karton Siku (Corner Board)', 'PROTECTIVE', 'LEMBAR', 200, 450, 2, 185),
('MAT-THERMAL-01', 'Label Resi Termal Barcode 100mm x 150mm', 'LABEL', 'ROLL', 30, 75, 2, 60),
('MAT-BOX-S', 'Kardus Karton Box Ukuran S (20x15x10 cm)', 'CONTAINER', 'PIECE', 500, 1000, 3, 850),
('MAT-BOX-M', 'Kardus Karton Box Ukuran M (30x25x20 cm)', 'CONTAINER', 'PIECE', 400, 800, 3, 620),
('MAT-TAPE-01', 'Lakban Fragile Merah 2 Inch x 100m', 'TAPE', 'ROLL', 80, 150, 2, 110);

-- Table: dim_sla_rule
-- Berdasarkan Matriks Standar SLA Resmi Antar-Subdivisi (DOC-EVID-LOG-2026-004)
CREATE TABLE `dim_sla_rule` (
  `rule_id` VARCHAR(20) NOT NULL,
  `stage_name` VARCHAR(100) NOT NULL,
  `subdivision_id` VARCHAR(20) NOT NULL,
  `start_point_event` VARCHAR(100) NOT NULL,
  `end_point_event` VARCHAR(100) NOT NULL,
  `sla_standard_minutes` INT NOT NULL COMMENT 'Batas Maksimum Waktu (Menit)',
  `warning_threshold_minutes` INT NOT NULL COMMENT 'Ambang Peringatan Kuning (> Menit)',
  `breach_threshold_minutes` INT NOT NULL COMMENT 'Kriteria Pelanggaran Merah (> Menit)',
  `notes` TEXT NOT NULL,
  PRIMARY KEY (`rule_id`),
  KEY `fk_sla_subdiv` (`subdivision_id`),
  CONSTRAINT `fk_sla_subdiv` FOREIGN KEY (`subdivision_id`) REFERENCES `dim_subdivision` (`subdivision_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Katalog Standar SLA dan Ambang Batas Resmi';

INSERT INTO `dim_sla_rule` VALUES
('SLA-STAGE-01', 'Subdivisi Routing & OMS', 'ROUTING', 'payment_verified_at', 'routing_assigned_at', 30, 45, 60, 'Alokasi pesanan ke gudang target'),
('SLA-STAGE-02', 'Subdivisi Picking Gudang', 'PICKING', 'routing_assigned_at', 'picking_completed_at', 45, 60, 90, 'Pengambilan barang di lorong rak gudang'),
('SLA-STAGE-03', 'Subdivisi Quality Control (QC)', 'QC', 'picking_completed_at', 'qc_passed_at', 30, 45, 60, 'Verifikasi kondisi fisik & pemindaian barcode SKU'),
('SLA-STAGE-04', 'Stasiun Antrean Menuju Packing', 'QUEUE_PACKING', 'qc_passed_at', 'packing_start_at', 30, 45, 60, 'Waktu tunggu buffer transisi QC ke Packing (Bottleneck Utama)'),
('SLA-STAGE-05', 'Subdivisi Packing (Pengepakan)', 'PACKING', 'packing_start_at', 'packing_completed_at', 30, 45, 60, 'Pembungkusan bubble wrap, papan siku, & tempel thermal resi'),
('SLA-STAGE-06', 'Staging & Penyerahan Kurir', 'STAGING', 'packing_completed_at', 'courier_pickup_at', 60, 90, 120, 'Penyerahan manifest ke kurir ekspedisi armada 3PL'),
('SLA-TOTAL-07', 'TOTAL SLA FULFILLMENT GUDANG', 'STAGING', 'payment_verified_at', 'courier_pickup_at', 1440, 1080, 1440, 'Maksimal 24 Jam (1440 Menit), Warning >18 Jam, Breach >24 Jam');

-- =============================================================================
-- PART 4: OPERATIONAL OMS & WMS TRANSACTION TABLES
-- =============================================================================

-- Table: orders (Order Management System - OMS Prod Database)
-- Memenuhi Data Requirement DR-01 & Aturan Bisnis BRULE-01, BRULE-02
CREATE TABLE `orders` (
  `order_id` VARCHAR(32) NOT NULL COMMENT 'Identitas Unik Pesanan (Primary Key)',
  `customer_id` VARCHAR(32) NOT NULL COMMENT 'ID Anonim Pelanggan',
  `channel_id` VARCHAR(20) NOT NULL COMMENT 'Kanal Penjualan Asal',
  `total_items` INT NOT NULL DEFAULT 1 COMMENT 'Jumlah Item dalam Pesanan',
  `order_amount` DECIMAL(15,2) NOT NULL DEFAULT 0.00 COMMENT 'Nilai Bruto Pesanan (IDR)',
  `payment_verified_at` DATETIME NOT NULL COMMENT 'START BOUNDARY: Waktu Pembayaran Terverifikasi Sah',
  `order_status` ENUM('COMPLETED', 'CANCELLED_BUYER', 'CANCELLED_SYSTEM', 'IN_PROCESS', 'FRAUD_HOLD') NOT NULL DEFAULT 'COMPLETED',
  `fraud_hold_flag` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 jika mengalami penahanan fraud (BRULE-02)',
  `buyer_hold_flag` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 jika pembeli meminta penundaan (BRULE-02)',
  `cancellation_reason` VARCHAR(255) DEFAULT NULL COMMENT 'Alasan pembatalan (misal keterlambatan)',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`order_id`),
  KEY `idx_customer` (`customer_id`),
  KEY `idx_channel` (`channel_id`),
  KEY `idx_payment_verified` (`payment_verified_at`),
  KEY `idx_status` (`order_status`),
  CONSTRAINT `fk_order_cust` FOREIGN KEY (`customer_id`) REFERENCES `dim_customer_masked` (`customer_id`),
  CONSTRAINT `fk_order_chan` FOREIGN KEY (`channel_id`) REFERENCES `dim_sales_channel` (`channel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Data Transaksi Pesanan OMS (DR-01)';

-- Table: order_fulfillment_lifecycle (WMS PostgreSQL Integration Log)
-- Memenuhi Data Requirement DR-01, DR-02, DR-03, DR-04
CREATE TABLE `order_fulfillment_lifecycle` (
  `fulfillment_id` INT AUTO_INCREMENT NOT NULL,
  `order_id` VARCHAR(32) NOT NULL UNIQUE COMMENT 'ID Pesanan Terkait',
  `routing_assigned_at` DATETIME DEFAULT NULL COMMENT 'Tahap 1: Order dialokasikan ke gudang',
  `picking_start_at` DATETIME DEFAULT NULL COMMENT 'Tahap 2 Mulai: Picker memindai pick-list',
  `picking_completed_at` DATETIME DEFAULT NULL COMMENT 'Tahap 2 Selesai: Barang tiba di rak QC',
  `picker_employee_id` VARCHAR(20) DEFAULT NULL,
  `qc_start_at` DATETIME DEFAULT NULL COMMENT 'Tahap 3 Mulai: Pemeriksaan fisik & SKU',
  `qc_passed_at` DATETIME DEFAULT NULL COMMENT 'Tahap 3 Selesai: Lolos QC & masuk antrean packing',
  `qc_employee_id` VARCHAR(20) DEFAULT NULL,
  `qc_status` ENUM('PASSED', 'IPC_HOLD', 'REJECTED') NOT NULL DEFAULT 'PASSED',
  `ipc_hold_reason` VARCHAR(255) DEFAULT NULL COMMENT 'Alasan barcode IPC hold (jika ada)',
  `packing_start_at` DATETIME DEFAULT NULL COMMENT 'Tahap 4/5 Mulai: Staf packing mengambil barang dari antrean',
  `packing_completed_at` DATETIME DEFAULT NULL COMMENT 'END INTERNAL: Paket terbungkus & resi tertempel',
  `packer_employee_id` VARCHAR(20) DEFAULT NULL,
  `bubble_wrap_used` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 jika dibungkus bubble wrap standar',
  `corner_board_used` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 jika dipasang papan pelindung siku',
  `packaging_issue_note` VARCHAR(255) DEFAULT NULL COMMENT 'Catatan kendala (misal: stok bubble habis)',
  `expedition_code` VARCHAR(20) DEFAULT NULL COMMENT 'Mitra Ekspedisi 3PL',
  `tracking_number` VARCHAR(50) DEFAULT NULL COMMENT 'Nomor Resi Pengiriman',
  `courier_pickup_at` DATETIME DEFAULT NULL COMMENT 'END EKSTERNAL: Paket diserahterimakan ke kurir 3PL',
  `shift_processed` VARCHAR(10) DEFAULT NULL COMMENT 'Shift utama pemrosesan',
  PRIMARY KEY (`fulfillment_id`),
  KEY `fk_fl_order` (`order_id`),
  KEY `fk_fl_picker` (`picker_employee_id`),
  KEY `fk_fl_qc` (`qc_employee_id`),
  KEY `fk_fl_packer` (`packer_employee_id`),
  KEY `fk_fl_courier` (`expedition_code`),
  KEY `fk_fl_shift` (`shift_processed`),
  CONSTRAINT `fk_fl_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fl_picker` FOREIGN KEY (`picker_employee_id`) REFERENCES `dim_employee` (`employee_id`),
  CONSTRAINT `fk_fl_qc` FOREIGN KEY (`qc_employee_id`) REFERENCES `dim_employee` (`employee_id`),
  CONSTRAINT `fk_fl_packer` FOREIGN KEY (`packer_employee_id`) REFERENCES `dim_employee` (`employee_id`),
  CONSTRAINT `fk_fl_courier` FOREIGN KEY (`expedition_code`) REFERENCES `dim_expedition` (`courier_code`),
  CONSTRAINT `fk_fl_shift` FOREIGN KEY (`shift_processed`) REFERENCES `dim_shift` (`shift_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Log Timestamp Siklus Pemrosesan WMS (DR-02, DR-03, DR-04)';

-- Table: fact_order_fulfillment (Layer 3: Analytical Data Warehouse Fact Table)
-- Tabel Fakta Terdenormalisasi untuk Pelaporan Performa SLA & Cycle Time
CREATE TABLE `fact_order_fulfillment` (
  `order_id` VARCHAR(32) NOT NULL,
  `customer_id` VARCHAR(32) NOT NULL,
  `channel_id` VARCHAR(20) NOT NULL,
  `expedition_code` VARCHAR(20) DEFAULT NULL,
  `shift_processed` VARCHAR(10) DEFAULT NULL,
  `payment_verified_at` DATETIME NOT NULL,
  `courier_pickup_at` DATETIME DEFAULT NULL,
  `routing_time_min` INT DEFAULT 0 COMMENT 'Durasi Routing (Menit)',
  `picking_time_min` INT DEFAULT 0 COMMENT 'Durasi Picking (Menit)',
  `qc_inspection_time_min` INT DEFAULT 0 COMMENT 'Durasi Inspeksi QC (Menit)',
  `qc_to_packing_queue_min` INT DEFAULT 0 COMMENT 'Waktu Tunggu Antrean QC-Packing (BOTTLENECK UTAMA)',
  `packing_time_min` INT DEFAULT 0 COMMENT 'Durasi Packing (Menit)',
  `courier_handoff_latency_min` INT DEFAULT 0 COMMENT 'Waktu Tunggu Staging Kurir (Menit)',
  `internal_fulfillment_hours` DECIMAL(8,2) DEFAULT 0.00 COMMENT 'Total Jam Pemenuhan Internal (Payment s.d Packing Selesai)',
  `total_cycle_time_hours` DECIMAL(8,2) DEFAULT 0.00 COMMENT 'Total Jam SLA (Payment s.d Courier Pickup)',
  `sla_status` ENUM('ON_TIME', 'WARNING', 'BREACH', 'CRITICAL_DELAY') NOT NULL DEFAULT 'ON_TIME',
  `is_sla_breach` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 jika cycle time > 24 jam',
  `is_critical_delay` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 jika cycle time > 72 jam (3 hari)',
  `is_eligible_analysis` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 per BRULE-01, 0 per BRULE-02 (fraud/hold)',
  PRIMARY KEY (`order_id`),
  KEY `idx_fof_sla` (`sla_status`),
  KEY `idx_fof_breach` (`is_sla_breach`),
  KEY `idx_fof_queue` (`qc_to_packing_queue_min`),
  KEY `idx_fof_cycle` (`total_cycle_time_hours`),
  KEY `idx_fof_shift` (`shift_processed`),
  CONSTRAINT `fk_fof_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fof_customer` FOREIGN KEY (`customer_id`) REFERENCES `dim_customer_masked` (`customer_id`),
  CONSTRAINT `fk_fof_channel` FOREIGN KEY (`channel_id`) REFERENCES `dim_sales_channel` (`channel_id`),
  CONSTRAINT `fk_fof_courier` FOREIGN KEY (`expedition_code`) REFERENCES `dim_expedition` (`courier_code`),
  CONSTRAINT `fk_fof_shift` FOREIGN KEY (`shift_processed`) REFERENCES `dim_shift` (`shift_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tabel Fakta Kinerja Pemenuhan Pesanan (Data Warehouse Layer 3)';

-- =============================================================================
-- PART 5: MATERIAL INVENTORY, STOCKOUTS & LINE-STOPS (DR-05, KPI-03)
-- =============================================================================

-- Table: material_inventory_stock (WMS Inventory Log)
CREATE TABLE `material_inventory_stock` (
  `inventory_id` INT AUTO_INCREMENT NOT NULL,
  `material_id` VARCHAR(20) NOT NULL,
  `stock_date` DATE NOT NULL,
  `shift_id` VARCHAR(10) NOT NULL,
  `beginning_stock` INT NOT NULL,
  `received_stock` INT NOT NULL DEFAULT 0,
  `consumed_stock` INT NOT NULL DEFAULT 0,
  `ending_stock_on_hand` INT NOT NULL,
  `is_stockout` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 jika saldo fisik bernilai 0',
  `logged_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`inventory_id`),
  KEY `fk_inv_mat` (`material_id`),
  KEY `fk_inv_shift` (`shift_id`),
  KEY `idx_stock_date` (`stock_date`),
  CONSTRAINT `fk_inv_mat` FOREIGN KEY (`material_id`) REFERENCES `dim_packaging_material` (`material_id`),
  CONSTRAINT `fk_inv_shift` FOREIGN KEY (`shift_id`) REFERENCES `dim_shift` (`shift_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Log Mutasi Harian Saldo Kemasan WMS (DR-05)';

-- Table: material_stockout_incidents
-- Merekam 5 kejadian stockout bubble wrap dan 4 papan pelindung (DOC-EVID-LOG-2026-001)
CREATE TABLE `material_stockout_incidents` (
  `incident_id` VARCHAR(20) NOT NULL COMMENT 'ID Unik Insiden Kehabisan Stok',
  `incident_date` DATE NOT NULL COMMENT 'Tanggal Terjadinya Stockout',
  `shift_id` VARCHAR(10) NOT NULL COMMENT 'Shift Kejadian',
  `material_id` VARCHAR(20) NOT NULL COMMENT 'Material yang Habis',
  `stockout_start` DATETIME NOT NULL COMMENT 'Waktu Mulai Line-Stop',
  `stockout_end` DATETIME NOT NULL COMMENT 'Waktu Pasokan Tiba',
  `duration_minutes` INT NOT NULL COMMENT 'Durasi Meja Packing Terhenti (Menit)',
  `impacted_orders_count` INT NOT NULL COMMENT 'Jumlah Pesanan Tertahan Akibat Stockout',
  `root_cause` TEXT NOT NULL COMMENT 'Akar Penyebab Kejadian',
  `mitigation_action` TEXT NOT NULL COMMENT 'Tindakan Mitigasi yang Dilakukan',
  PRIMARY KEY (`incident_id`),
  KEY `fk_inc_mat` (`material_id`),
  KEY `fk_inc_shift` (`shift_id`),
  CONSTRAINT `fk_inc_mat` FOREIGN KEY (`material_id`) REFERENCES `dim_packaging_material` (`material_id`),
  CONSTRAINT `fk_inc_shift` FOREIGN KEY (`shift_id`) REFERENCES `dim_shift` (`shift_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Log Insiden Kehabisan Stok Kemasan & Line-Stop (KPI-03)';

-- =============================================================================
-- PART 6: HR WORKFORCE ROSTER & ATTENDANCE (DR-06, KPI-05)
-- =============================================================================

-- Table: hr_attendance_log (HR Fingerprint & Attendance Portal)
CREATE TABLE `hr_attendance_log` (
  `attendance_id` INT AUTO_INCREMENT NOT NULL,
  `attendance_date` DATE NOT NULL,
  `employee_id` VARCHAR(20) NOT NULL,
  `shift_id` VARCHAR(10) NOT NULL,
  `assigned_subdivision` VARCHAR(20) NOT NULL,
  `clock_in_at` DATETIME NOT NULL,
  `clock_out_at` DATETIME NOT NULL,
  `total_working_hours` DECIMAL(4,2) NOT NULL DEFAULT 8.00,
  `attendance_status` ENUM('PRESENT', 'ABSENT', 'LATE', 'ON_LEAVE') NOT NULL DEFAULT 'PRESENT',
  PRIMARY KEY (`attendance_id`),
  KEY `fk_att_emp` (`employee_id`),
  KEY `fk_att_shift` (`shift_id`),
  KEY `fk_att_subdiv` (`assigned_subdivision`),
  CONSTRAINT `fk_att_emp` FOREIGN KEY (`employee_id`) REFERENCES `dim_employee` (`employee_id`),
  CONSTRAINT `fk_att_shift` FOREIGN KEY (`shift_id`) REFERENCES `dim_shift` (`shift_id`),
  CONSTRAINT `fk_att_subdiv` FOREIGN KEY (`assigned_subdivision`) REFERENCES `dim_subdivision` (`subdivision_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Log Presensi Sidik Jari Karyawan Gudang (DR-06)';

-- Table: fact_workforce_throughput_daily
-- Evaluasi Kapasitas SDM per Shift (Memenuhi AQ-05 & KPI-05)
CREATE TABLE `fact_workforce_throughput_daily` (
  `throughput_id` INT AUTO_INCREMENT NOT NULL,
  `report_date` DATE NOT NULL,
  `shift_id` VARCHAR(10) NOT NULL,
  `subdivision_id` VARCHAR(20) NOT NULL,
  `active_staff_count` INT NOT NULL COMMENT 'Jumlah Staf Aktif Bekerja',
  `total_staff_hours` DECIMAL(6,2) NOT NULL COMMENT 'Total Jam Kerja Efektif',
  `incoming_orders_count` INT NOT NULL COMMENT 'Jumlah Pesanan Masuk pada Shift Tersebut',
  `completed_orders_count` INT NOT NULL COMMENT 'Jumlah Pesanan Berhasil Diselesaikan',
  `orders_per_staff_hour` DECIMAL(6,2) NOT NULL COMMENT 'Throughput Nyata per Staf-Jam',
  `capacity_deficit_percent` DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT 'Defisit Kapasitas (%) pada Shift Puncak',
  PRIMARY KEY (`throughput_id`),
  KEY `fk_tp_shift` (`shift_id`),
  KEY `fk_tp_subdiv` (`subdivision_id`),
  CONSTRAINT `fk_tp_shift` FOREIGN KEY (`shift_id`) REFERENCES `dim_shift` (`shift_id`),
  CONSTRAINT `fk_tp_subdiv` FOREIGN KEY (`subdivision_id`) REFERENCES `dim_subdivision` (`subdivision_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tabel Fakta Kinerja Throughput SDM per Shift (KPI-05)';

-- =============================================================================
-- PART 7: CUSTOMER SERVICE COMPLAINTS & STORE REVIEWS (DR-07, DR-08, KPI-04)
-- =============================================================================

-- Table: cs_complaint_tickets (CRM Helpdesk Zendesk Logs)
CREATE TABLE `cs_complaint_tickets` (
  `ticket_id` VARCHAR(20) NOT NULL COMMENT 'ID Tiket CRM Helpdesk',
  `order_id_ref` VARCHAR(32) NOT NULL COMMENT 'Referensi Nomor Pesanan',
  `created_date` DATETIME NOT NULL COMMENT 'Tanggal & Jam Tiket Dibuat',
  `complaint_category` ENUM(
    'Keterlambatan Pengiriman',
    'Barang Rusak / Kemasan Robek',
    'Salah Kirim SKU / Kurang Qty',
    'Paket Hilang / Resi Tidak Bergerak',
    'Lainnya (Sikap Kurir, dsb.)'
  ) NOT NULL COMMENT 'Kategori Taksonomi Keluhan',
  `complaint_detail` TEXT NOT NULL COMMENT 'Uraian Komplain Konsumen',
  `resolution_status` ENUM('SOLVED', 'PENDING', 'ESCALATED') NOT NULL DEFAULT 'SOLVED',
  `compensation_type` ENUM('VOUCHER', 'RETURN_REFUND', 'REPLACEMENT', 'NONE') NOT NULL DEFAULT 'NONE',
  `compensation_amount` DECIMAL(15,2) NOT NULL DEFAULT 0.00 COMMENT 'Biaya Kompensasi (IDR)',
  PRIMARY KEY (`ticket_id`),
  KEY `fk_cst_order` (`order_id_ref`),
  KEY `idx_cat` (`complaint_category`),
  KEY `idx_ticket_date` (`created_date`),
  CONSTRAINT `fk_cst_order` FOREIGN KEY (`order_id_ref`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Data Tiket Komplain Pelanggan CRM (DR-07)';

-- Table: marketplace_store_reviews (Marketplace Open API)
CREATE TABLE `marketplace_store_reviews` (
  `review_id` VARCHAR(20) NOT NULL COMMENT 'ID Review Marketplace',
  `order_id_ref` VARCHAR(32) NOT NULL COMMENT 'Referensi ID Pesanan',
  `channel_id` VARCHAR(20) NOT NULL,
  `store_rating_score` TINYINT NOT NULL COMMENT 'Skor Ulasan Bintang (Skala 1 - 5)',
  `review_text` TEXT DEFAULT NULL COMMENT 'Teks Komentar Ulasan',
  `review_date` DATETIME NOT NULL COMMENT 'Tanggal Ulasan Ditulis',
  `is_damaged_complaint` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 jika review mengeluhkan barang rusak/pecah',
  `is_delay_complaint` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 jika review mengeluhkan pengiriman lelet/terlambat',
  PRIMARY KEY (`review_id`),
  KEY `fk_rev_order` (`order_id_ref`),
  KEY `fk_rev_chan` (`channel_id`),
  KEY `idx_rating` (`store_rating_score`),
  CONSTRAINT `fk_rev_order` FOREIGN KEY (`order_id_ref`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rev_chan` FOREIGN KEY (`channel_id`) REFERENCES `dim_sales_channel` (`channel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Ulasan dan Rating Bintang Toko Marketplace (DR-08)';

-- =============================================================================
-- PART 8: SEED DATA POPULATION (REALISTIC BENCHMARK TRANSACTIONS)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- SEED DATA: orders (Populasi Transaksi Representatif)
-- -----------------------------------------------------------------------------
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01041', 'CUST-10001', 'SHOPEE', 2, 285000.0, '2026-01-12 09:10:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01892', 'CUST-10002', 'TOKOPEDIA', 3, 450000.0, '2026-01-15 16:30:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02455', 'CUST-10003', 'LAZADA', 1, 175000.0, '2026-01-18 14:00:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-03110', 'CUST-10004', 'TIKTOK_SHOP', 4, 620000.0, '2026-01-21 19:15:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-04022', 'CUST-10005', 'WEBSTORE', 2, 310000.0, '2026-01-25 11:20:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-00712', 'CUST-10006', 'SHOPEE', 1, 120000.0, '2026-01-07 14:15:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-00718', 'CUST-10007', 'TOKOPEDIA', 2, 340000.0, '2026-01-07 15:30:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01405', 'CUST-10008', 'LAZADA', 3, 510000.0, '2026-01-14 16:00:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01412', 'CUST-10009', 'TIKTOK_SHOP', 1, 95000.0, '2026-01-14 17:20:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02490', 'CUST-10010', 'SHOPEE', 2, 290000.0, '2026-01-18 16:45:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02830', 'CUST-10011', 'TOKOPEDIA', 2, 420000.0, '2026-01-22 15:10:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02845', 'CUST-10012', 'LAZADA', 4, 780000.0, '2026-01-22 17:40:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-04510', 'CUST-10013', 'TIKTOK_SHOP', 1, 150000.0, '2026-01-28 16:30:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01102', 'CUST-10014', 'SHOPEE', 2, 260000.0, '2026-01-08 17:00:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01108', 'CUST-10015', 'TOKOPEDIA', 1, 180000.0, '2026-01-08 18:30:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01550', 'CUST-10001', 'LAZADA', 3, 490000.0, '2026-01-11 19:10:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01990', 'CUST-10002', 'TIKTOK_SHOP', 2, 320000.0, '2026-01-16 17:15:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02115', 'CUST-10003', 'WEBSTORE', 1, 140000.0, '2026-01-17 18:00:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-03340', 'CUST-10004', 'SHOPEE', 2, 275000.0, '2026-01-23 16:20:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-03780', 'CUST-10005', 'TOKOPEDIA', 3, 560000.0, '2026-01-24 17:50:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-00501', 'CUST-10006', 'SHOPEE', 1, 110000.0, '2026-01-05 08:30:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-00508', 'CUST-10007', 'TOKOPEDIA', 2, 220000.0, '2026-01-05 09:15:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-00920', 'CUST-10008', 'LAZADA', 1, 85000.0, '2026-01-09 10:00:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01310', 'CUST-10009', 'TIKTOK_SHOP', 2, 310000.0, '2026-01-13 01:20:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01740', 'CUST-10010', 'WEBSTORE', 4, 890000.0, '2026-01-15 08:45:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02200', 'CUST-10011', 'SHOPEE', 2, 250000.0, '2026-01-17 10:30:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02750', 'CUST-10012', 'TOKOPEDIA', 1, 195000.0, '2026-01-21 02:10:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-03600', 'CUST-10013', 'LAZADA', 3, 440000.0, '2026-01-23 09:00:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-04150', 'CUST-10014', 'TIKTOK_SHOP', 2, 330000.0, '2026-01-26 10:15:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-04720', 'CUST-10015', 'WEBSTORE', 1, 160000.0, '2026-01-30 08:20:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-01250', 'CUST-10001', 'SHOPEE', 2, 350000.0, '2026-01-09 14:00:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02990', 'CUST-10002', 'TOKOPEDIA', 3, 580000.0, '2026-01-19 16:30:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-03820', 'CUST-10003', 'LAZADA', 1, 210000.0, '2026-01-22 11:00:00', 'COMPLETED', 0, 0, NULL);
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02511', 'CUST-10004', 'SHOPEE', 2, 271000.0, '2026-01-18 15:00:00', 'CANCELLED_BUYER', 0, 0, 'Keterlambatan pengemasan >2 hari di gudang');
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02512', 'CUST-10005', 'TOKOPEDIA', 1, 315000.0, '2026-01-18 16:20:00', 'CANCELLED_BUYER', 0, 0, 'Pesanan tidak bergerak melewati batas estimasi tiba');
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-02890', 'CUST-10006', 'LAZADA', 3, 420000.0, '2026-01-22 18:00:00', 'CANCELLED_BUYER', 0, 0, 'Pembeli membatalkan karena butuh cepat');
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-09001', 'CUST-10007', 'SHOPEE', 5, 2500000.0, '2026-01-10 11:00:00', 'FRAUD_HOLD', 1, 0, 'Indikasi transaksi penipuan kartu kredit');
INSERT INTO `orders` (`order_id`, `customer_id`, `channel_id`, `total_items`, `order_amount`, `payment_verified_at`, `order_status`, `fraud_hold_flag`, `buyer_hold_flag`, `cancellation_reason`) VALUES ('ORD-2026-09002', 'CUST-10008', 'TOKOPEDIA', 2, 450000.0, '2026-01-15 14:00:00', 'IN_PROCESS', 0, 1, 'Permintaan tunda kirim oleh pembeli (ke luar kota)');

-- -----------------------------------------------------------------------------
-- SEED DATA: order_fulfillment_lifecycle (Detail Tahapan & Timestamp WMS)
-- -----------------------------------------------------------------------------
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01041', '2026-01-12 09:20:00', '2026-01-12 09:22:00', '2026-01-12 09:42:00', 'EMP-001', '2026-01-12 09:45:00', '2026-01-12 10:05:00', 'EMP-003', 'PASSED', NULL, '2026-01-12 10:25:00', '2026-01-12 10:48:00', 'EMP-005', 1, 1, 'Normal Flow', 'JNT', 'JNT8890123001', '2026-01-12 11:30:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01892', '2026-01-15 16:45:00', '2026-01-15 16:48:00', '2026-01-15 17:15:00', 'EMP-008', '2026-01-15 17:18:00', '2026-01-15 17:40:00', 'EMP-010', 'PASSED', NULL, '2026-01-16 02:15:00', '2026-01-16 03:00:00', 'EMP-018', 1, 1, 'Antrean Shift 2', 'SICEPAT', 'SCP776210002', '2026-01-16 11:00:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-02455', '2026-01-18 14:15:00', '2026-01-18 14:18:00', '2026-01-18 14:40:00', 'EMP-008', '2026-01-18 14:45:00', '2026-01-18 15:10:00', 'EMP-010', 'PASSED', NULL, '2026-01-20 09:30:00', '2026-01-20 11:00:00', 'EMP-005', 0, 0, 'Stockout Bubble Wrap', 'JNE', 'JNE554310003', '2026-01-20 15:45:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-03110', '2026-01-21 19:35:00', '2026-01-21 19:40:00', '2026-01-21 20:10:00', 'EMP-008', '2026-01-21 20:15:00', '2026-01-21 21:00:00', 'EMP-010', 'IPC_HOLD', 'Barcode SKU tidak sinkron OMS', '2026-01-23 18:20:00', '2026-01-23 19:05:00', 'EMP-012', 1, 1, 'IPC Barcode Hold', 'ANTERAJA', 'ANT443210004', '2026-01-24 10:30:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-04022', '2026-01-25 11:32:00', '2026-01-25 11:35:00', '2026-01-25 11:55:00', 'EMP-001', '2026-01-25 12:00:00', '2026-01-25 12:20:00', 'EMP-003', 'PASSED', NULL, '2026-01-25 14:50:00', '2026-01-25 15:20:00', 'EMP-012', 1, 1, 'Normal Flow', 'JNT', 'JNT8890124022', '2026-01-25 16:10:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-00712', '2026-01-07 14:30:00', '2026-01-07 14:35:00', '2026-01-07 15:05:00', 'EMP-008', '2026-01-07 15:10:00', '2026-01-07 15:35:00', 'EMP-010', 'PASSED', NULL, '2026-01-08 10:15:00', '2026-01-08 11:45:00', 'EMP-005', 0, 1, 'Tertunda Stockout Bubble Jan 7', 'JNT', 'JNT8890120712', '2026-01-08 16:00:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-00718', '2026-01-07 15:45:00', '2026-01-07 15:50:00', '2026-01-07 16:25:00', 'EMP-008', '2026-01-07 16:30:00', '2026-01-07 17:00:00', 'EMP-010', 'PASSED', NULL, '2026-01-08 11:00:00', '2026-01-08 12:15:00', 'EMP-006', 0, 0, 'Line-stop Bubble Wrap', 'SICEPAT', 'SCP776210718', '2026-01-08 16:45:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01405', '2026-01-14 16:15:00', '2026-01-14 16:20:00', '2026-01-14 17:00:00', 'EMP-008', '2026-01-14 17:05:00', '2026-01-14 17:35:00', 'EMP-010', 'PASSED', NULL, '2026-01-15 14:00:00', '2026-01-15 15:20:00', 'EMP-012', 0, 1, 'Stockout Bubble Jan 14', 'JNE', 'JNE554311405', '2026-01-15 17:30:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01412', '2026-01-14 17:35:00', '2026-01-14 17:40:00', '2026-01-14 18:20:00', 'EMP-009', '2026-01-14 18:25:00', '2026-01-14 18:55:00', 'EMP-011', 'PASSED', NULL, '2026-01-15 15:00:00', '2026-01-15 16:10:00', 'EMP-013', 1, 0, 'Stockout Board Jan 14', 'ANTERAJA', 'ANT443211412', '2026-01-15 18:00:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-02490', '2026-01-18 17:00:00', '2026-01-18 17:05:00', '2026-01-18 17:40:00', 'EMP-009', '2026-01-18 17:45:00', '2026-01-18 18:15:00', 'EMP-011', 'PASSED', NULL, '2026-01-19 14:30:00', '2026-01-19 15:30:00', 'EMP-014', 0, 0, 'Tanpa Bubble Wrap (Stockout)', 'JNT', 'JNT8890122490', '2026-01-19 17:00:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-02830', '2026-01-22 15:25:00', '2026-01-22 15:30:00', '2026-01-22 16:10:00', 'EMP-008', '2026-01-22 16:15:00', '2026-01-22 16:45:00', 'EMP-010', 'PASSED', NULL, '2026-01-23 15:00:00', '2026-01-23 16:15:00', 'EMP-012', 0, 1, 'Stockout Bubble Jan 22', 'SICEPAT', 'SCP776212830', '2026-01-23 17:30:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-02845', '2026-01-22 17:55:00', '2026-01-22 18:00:00', '2026-01-22 18:40:00', 'EMP-009', '2026-01-22 18:45:00', '2026-01-22 19:15:00', 'EMP-011', 'PASSED', NULL, '2026-01-23 16:30:00', '2026-01-23 17:45:00', 'EMP-013', 0, 0, 'Stockout Bubble & Board Jan 22', 'JNE', 'JNE554312845', '2026-01-23 18:50:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-04510', '2026-01-28 16:45:00', '2026-01-28 16:50:00', '2026-01-28 17:25:00', 'EMP-008', '2026-01-28 17:30:00', '2026-01-28 18:00:00', 'EMP-010', 'PASSED', NULL, '2026-01-29 14:15:00', '2026-01-29 15:30:00', 'EMP-014', 0, 1, 'Stockout Bubble Jan 28', 'JNT', 'JNT8890124510', '2026-01-29 17:00:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01102', '2026-01-08 17:15:00', '2026-01-08 17:20:00', '2026-01-08 17:55:00', 'EMP-008', '2026-01-08 18:00:00', '2026-01-08 18:30:00', 'EMP-010', 'PASSED', NULL, '2026-01-08 20:30:00', '2026-01-08 21:00:00', 'EMP-012', 1, 1, 'Antrean 120 menit', 'JNT', 'JNT8890121102', '2026-01-09 09:30:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01108', '2026-01-08 18:45:00', '2026-01-08 18:50:00', '2026-01-08 19:25:00', 'EMP-009', '2026-01-08 19:30:00', '2026-01-08 20:00:00', 'EMP-011', 'PASSED', NULL, '2026-01-08 22:15:00', '2026-01-08 22:45:00', 'EMP-013', 1, 1, 'Antrean 135 menit', 'SICEPAT', 'SCP776211108', '2026-01-09 10:15:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01550', '2026-01-11 19:25:00', '2026-01-11 19:30:00', '2026-01-11 20:10:00', 'EMP-008', '2026-01-11 20:15:00', '2026-01-11 20:45:00', 'EMP-010', 'PASSED', NULL, '2026-01-11 22:40:00', '2026-01-11 23:10:00', 'EMP-014', 1, 1, 'Antrean 115 menit', 'JNE', 'JNE554311550', '2026-01-12 10:00:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01990', '2026-01-16 17:30:00', '2026-01-16 17:35:00', '2026-01-16 18:15:00', 'EMP-009', '2026-01-16 18:20:00', '2026-01-16 18:50:00', 'EMP-011', 'PASSED', NULL, '2026-01-16 20:50:00', '2026-01-16 21:20:00', 'EMP-012', 1, 1, 'Antrean 120 menit', 'TIKTOK_SHOP', 'ANT443211990', '2026-01-17 09:45:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-02115', '2026-01-17 18:15:00', '2026-01-17 18:20:00', '2026-01-17 18:55:00', 'EMP-008', '2026-01-17 19:00:00', '2026-01-17 19:30:00', 'EMP-010', 'PASSED', NULL, '2026-01-17 21:25:00', '2026-01-17 21:55:00', 'EMP-013', 1, 1, 'Antrean 115 menit', 'JNT', 'JNT8890122115', '2026-01-18 09:30:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-03340', '2026-01-23 16:35:00', '2026-01-23 16:40:00', '2026-01-23 17:20:00', 'EMP-008', '2026-01-23 17:25:00', '2026-01-23 17:55:00', 'EMP-010', 'PASSED', NULL, '2026-01-23 20:00:00', '2026-01-23 20:30:00', 'EMP-014', 1, 1, 'Antrean 125 menit', 'SICEPAT', 'SCP776213340', '2026-01-24 10:00:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-03780', '2026-01-24 18:05:00', '2026-01-24 18:10:00', '2026-01-24 18:50:00', 'EMP-009', '2026-01-24 18:55:00', '2026-01-24 19:25:00', 'EMP-011', 'PASSED', NULL, '2026-01-24 21:20:00', '2026-01-24 21:50:00', 'EMP-012', 1, 1, 'Antrean 115 menit', 'JNE', 'JNE554313780', '2026-01-25 11:30:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-00501', '2026-01-05 08:45:00', '2026-01-05 08:48:00', '2026-01-05 09:12:00', 'EMP-001', '2026-01-05 09:15:00', '2026-01-05 09:35:00', 'EMP-003', 'PASSED', NULL, '2026-01-05 09:55:00', '2026-01-05 10:15:00', 'EMP-005', 1, 1, 'Normal', 'JNT', 'JNT8890120501', '2026-01-05 11:00:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-00508', '2026-01-05 09:30:00', '2026-01-05 09:35:00', '2026-01-05 10:00:00', 'EMP-002', '2026-01-05 10:05:00', '2026-01-05 10:25:00', 'EMP-004', 'PASSED', NULL, '2026-01-05 10:45:00', '2026-01-05 11:05:00', 'EMP-006', 1, 1, 'Normal', 'SICEPAT', 'SCP776210508', '2026-01-05 11:45:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-00920', '2026-01-09 10:15:00', '2026-01-09 10:20:00', '2026-01-09 10:45:00', 'EMP-001', '2026-01-09 10:50:00', '2026-01-09 11:10:00', 'EMP-003', 'PASSED', NULL, '2026-01-09 11:30:00', '2026-01-09 11:50:00', 'EMP-005', 1, 1, 'Normal', 'JNE', 'JNE554310920', '2026-01-09 12:30:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01310', '2026-01-13 01:35:00', '2026-01-13 01:40:00', '2026-01-13 02:05:00', 'EMP-016', '2026-01-13 02:10:00', '2026-01-13 02:30:00', 'EMP-017', 'PASSED', NULL, '2026-01-13 02:50:00', '2026-01-13 03:10:00', 'EMP-018', 1, 1, 'Normal Malam', 'ANTERAJA', 'ANT443211310', '2026-01-13 06:30:00', 'SHIFT_3');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01740', '2026-01-15 09:00:00', '2026-01-15 09:05:00', '2026-01-15 09:30:00', 'EMP-002', '2026-01-15 09:35:00', '2026-01-15 09:55:00', 'EMP-004', 'PASSED', NULL, '2026-01-15 10:15:00', '2026-01-15 10:40:00', 'EMP-006', 1, 1, 'Normal', 'GOSEND', 'GOS998811740', '2026-01-15 11:15:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-02200', '2026-01-17 10:45:00', '2026-01-17 10:50:00', '2026-01-17 11:15:00', 'EMP-001', '2026-01-17 11:20:00', '2026-01-17 11:40:00', 'EMP-003', 'PASSED', NULL, '2026-01-17 12:00:00', '2026-01-17 12:20:00', 'EMP-005', 1, 1, 'Normal', 'JNT', 'JNT8890122200', '2026-01-17 13:00:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-02750', '2026-01-21 02:25:00', '2026-01-21 02:30:00', '2026-01-21 02:55:00', 'EMP-016', '2026-01-21 03:00:00', '2026-01-21 03:20:00', 'EMP-017', 'PASSED', NULL, '2026-01-21 03:40:00', '2026-01-21 04:00:00', 'EMP-018', 1, 1, 'Normal Malam', 'SICEPAT', 'SCP776212750', '2026-01-21 06:45:00', 'SHIFT_3');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-03600', '2026-01-23 09:15:00', '2026-01-23 09:20:00', '2026-01-23 09:45:00', 'EMP-002', '2026-01-23 09:50:00', '2026-01-23 10:10:00', 'EMP-004', 'PASSED', NULL, '2026-01-23 10:30:00', '2026-01-23 10:50:00', 'EMP-006', 1, 1, 'Normal', 'JNE', 'JNE554313600', '2026-01-23 11:30:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-04150', '2026-01-26 10:30:00', '2026-01-26 10:35:00', '2026-01-26 11:00:00', 'EMP-001', '2026-01-26 11:05:00', '2026-01-26 11:25:00', 'EMP-003', 'PASSED', NULL, '2026-01-26 11:45:00', '2026-01-26 12:05:00', 'EMP-005', 1, 1, 'Normal', 'ANTERAJA', 'ANT443214150', '2026-01-26 12:45:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-04720', '2026-01-30 08:35:00', '2026-01-30 08:40:00', '2026-01-30 09:05:00', 'EMP-002', '2026-01-30 09:10:00', '2026-01-30 09:30:00', 'EMP-004', 'PASSED', NULL, '2026-01-30 09:50:00', '2026-01-30 10:10:00', 'EMP-006', 1, 1, 'Normal', 'JNT', 'JNT8890124720', '2026-01-30 10:50:00', 'SHIFT_1');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-01250', '2026-01-09 14:15:00', '2026-01-09 14:20:00', '2026-01-09 15:00:00', 'EMP-008', '2026-01-09 15:05:00', '2026-01-09 15:40:00', 'EMP-010', 'IPC_HOLD', 'Barcode Rusak saat sortir', '2026-01-12 16:30:00', '2026-01-12 17:45:00', 'EMP-012', 1, 1, 'Critical Delay >72h', 'JNT', 'JNT8890121250', '2026-01-12 19:30:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-02990', '2026-01-19 16:45:00', '2026-01-19 16:50:00', '2026-01-19 17:30:00', 'EMP-008', '2026-01-19 17:35:00', '2026-01-19 18:05:00', 'EMP-010', 'IPC_HOLD', 'Selisih varian warna SKU', '2026-01-22 19:00:00', '2026-01-22 20:15:00', 'EMP-013', 1, 1, 'Critical Delay >72h', 'SICEPAT', 'SCP776212990', '2026-01-23 10:00:00', 'SHIFT_2');
INSERT INTO `order_fulfillment_lifecycle` (`order_id`, `routing_assigned_at`, `picking_start_at`, `picking_completed_at`, `picker_employee_id`, `qc_start_at`, `qc_passed_at`, `qc_employee_id`, `qc_status`, `ipc_hold_reason`, `packing_start_at`, `packing_completed_at`, `packer_employee_id`, `bubble_wrap_used`, `corner_board_used`, `packaging_issue_note`, `expedition_code`, `tracking_number`, `courier_pickup_at`, `shift_processed`) VALUES ('ORD-2026-03820', '2026-01-22 11:15:00', '2026-01-22 11:20:00', '2026-01-22 12:00:00', 'EMP-001', '2026-01-22 12:05:00', '2026-01-22 12:35:00', 'EMP-003', 'PASSED', NULL, '2026-01-25 14:00:00', '2026-01-25 15:15:00', 'EMP-014', 0, 0, 'Stockout & antrean parah', 'JNE', 'JNE554313820', '2026-01-25 17:30:00', 'SHIFT_1');

-- -----------------------------------------------------------------------------
-- SEED DATA: fact_order_fulfillment (Populasi Tabel Fakta DW Analitis)
-- -----------------------------------------------------------------------------
INSERT INTO `fact_order_fulfillment` (
  `order_id`, `customer_id`, `channel_id`, `expedition_code`, `shift_processed`,
  `payment_verified_at`, `courier_pickup_at`,
  `routing_time_min`, `picking_time_min`, `qc_inspection_time_min`,
  `qc_to_packing_queue_min`, `packing_time_min`, `courier_handoff_latency_min`,
  `internal_fulfillment_hours`, `total_cycle_time_hours`,
  `sla_status`, `is_sla_breach`, `is_critical_delay`, `is_eligible_analysis`
)
SELECT 
  o.order_id,
  o.customer_id,
  o.channel_id,
  l.expedition_code,
  l.shift_processed,
  o.payment_verified_at,
  l.courier_pickup_at,
  TIMESTAMPDIFF(MINUTE, o.payment_verified_at, l.routing_assigned_at) AS routing_time_min,
  TIMESTAMPDIFF(MINUTE, l.picking_start_at, l.picking_completed_at) AS picking_time_min,
  TIMESTAMPDIFF(MINUTE, l.qc_start_at, l.qc_passed_at) AS qc_inspection_time_min,
  TIMESTAMPDIFF(MINUTE, l.qc_passed_at, l.packing_start_at) AS qc_to_packing_queue_min,
  TIMESTAMPDIFF(MINUTE, l.packing_start_at, l.packing_completed_at) AS packing_time_min,
  TIMESTAMPDIFF(MINUTE, l.packing_completed_at, l.courier_pickup_at) AS courier_handoff_latency_min,
  ROUND(TIMESTAMPDIFF(MINUTE, o.payment_verified_at, l.packing_completed_at) / 60.0, 2) AS internal_fulfillment_hours,
  ROUND(TIMESTAMPDIFF(MINUTE, o.payment_verified_at, l.courier_pickup_at) / 60.0, 2) AS total_cycle_time_hours,
  CASE 
    WHEN TIMESTAMPDIFF(MINUTE, o.payment_verified_at, l.courier_pickup_at) > 4320 THEN 'CRITICAL_DELAY'
    WHEN TIMESTAMPDIFF(MINUTE, o.payment_verified_at, l.courier_pickup_at) > 1440 THEN 'BREACH'
    WHEN TIMESTAMPDIFF(MINUTE, o.payment_verified_at, l.courier_pickup_at) > 1080 THEN 'WARNING'
    ELSE 'ON_TIME'
  END AS sla_status,
  CASE 
    WHEN TIMESTAMPDIFF(MINUTE, o.payment_verified_at, l.courier_pickup_at) > 1440 THEN 1 
    ELSE 0 
  END AS is_sla_breach,
  CASE 
    WHEN TIMESTAMPDIFF(MINUTE, o.payment_verified_at, l.courier_pickup_at) > 4320 THEN 1 
    ELSE 0 
  END AS is_critical_delay,
  CASE 
    WHEN o.fraud_hold_flag = 1 OR o.buyer_hold_flag = 1 THEN 0 
    ELSE 1 
  END AS is_eligible_analysis
FROM `orders` o
INNER JOIN `order_fulfillment_lifecycle` l ON o.order_id = l.order_id;

-- -----------------------------------------------------------------------------
-- SEED DATA: material_stockout_incidents (5 Kejadian Bubble & 4 Papan)
-- -----------------------------------------------------------------------------
INSERT INTO `material_stockout_incidents` 
(`incident_id`, `incident_date`, `shift_id`, `material_id`, `stockout_start`, `stockout_end`, `duration_minutes`, `impacted_orders_count`, `root_cause`, `mitigation_action`) VALUES
('INC-2026-001', '2026-01-07', 'SHIFT_2', 'MAT-BUBBLE-01', '2026-01-07 15:30:00', '2026-01-07 17:00:00', 90, 42, 'Ketiadaan reorder point otomatis; pengadaan berbasis nota manual mingguan', 'Peminjaman darurat 5 roll dari gudang transit cabang'),
('INC-2026-002', '2026-01-14', 'SHIFT_2', 'MAT-BUBBLE-01', '2026-01-14 16:30:00', '2026-01-14 17:45:00', 75, 38, 'Lonjakan volume pesanan kampanye e-commerce menghabiskan buffer tanpa terdeteksi', 'Pembelian mendesak ke distributor lokal terdekat'),
('INC-2026-003', '2026-01-14', 'SHIFT_2', 'MAT-BOARD-01', '2026-01-14 17:15:00', '2026-01-14 18:15:00', 60, 28, 'Keterlambatan kedatangan suplai karton sudut siku', 'Pengepakan dialihkan menggunakan lapis kardus sisa'),
('INC-2026-004', '2026-01-18', 'SHIFT_2', 'MAT-BUBBLE-01', '2026-01-18 15:15:00', '2026-01-18 16:45:00', 90, 55, 'Armada vendor supplier terlambat mengirim pasokan akibat banjir jalur tol', 'Staf packing mengemas barang sebagian tanpa bubble wrap (memicu retur)'),
('INC-2026-005', '2026-01-18', 'SHIFT_2', 'MAT-BOARD-01', '2026-01-18 16:00:00', '2026-01-18 17:15:00', 75, 35, 'Stok fisik habis bersamaan dengan bubble wrap di meja kerja packing', 'Barang ditahan di staging buffer transisi'),
('INC-2026-006', '2026-01-22', 'SHIFT_2', 'MAT-BUBBLE-01', '2026-01-22 17:00:00', '2026-01-22 18:00:00', 60, 46, 'Pengeluaran roll tidak dicatat manual di kartu stok (data tidak sinkron)', 'Audit fisik mendadak dan realokasi roll dari area retur'),
('INC-2026-007', '2026-01-22', 'SHIFT_2', 'MAT-BOARD-01', '2026-01-22 17:30:00', '2026-01-22 18:20:00', 50, 22, 'Kehabisan karton siku di rak meja packing nomor 3 dan 4', 'Pengambilan dari buffer cadangan supervisor'),
('INC-2026-008', '2026-01-28', 'SHIFT_2', 'MAT-BUBBLE-01', '2026-01-28 16:00:00', '2026-01-28 16:50:00', 50, 34, 'Pengajuan PO purchasing terlambat disetujui manajemen finance', 'Eskalasi darurat ke Manajer Logistik (Pak Haris) untuk approval cash'),
('INC-2026-009', '2026-01-28', 'SHIFT_2', 'MAT-BOARD-01', '2026-01-28 16:30:00', '2026-01-28 17:15:00', 45, 19, 'Karton pelindung habis total selama 45 menit', 'Pemberian instruksi prioritas pesanan non-fragile');

-- -----------------------------------------------------------------------------
-- SEED DATA: material_inventory_stock (Sampel Mutasi Saldo Kemasan)
-- -----------------------------------------------------------------------------
INSERT INTO `material_inventory_stock` 
(`material_id`, `stock_date`, `shift_id`, `beginning_stock`, `received_stock`, `consumed_stock`, `ending_stock_on_hand`, `is_stockout`) VALUES
('MAT-BUBBLE-01', '2026-01-07', 'SHIFT_1', 25, 0, 18, 7, 0),
('MAT-BUBBLE-01', '2026-01-07', 'SHIFT_2', 7, 0, 7, 0, 1),
('MAT-BUBBLE-01', '2026-01-07', 'SHIFT_3', 0, 30, 8, 22, 0),
('MAT-BUBBLE-01', '2026-01-14', 'SHIFT_2', 12, 0, 12, 0, 1),
('MAT-BOARD-01',  '2026-01-14', 'SHIFT_2', 45, 0, 45, 0, 1),
('MAT-BUBBLE-01', '2026-01-18', 'SHIFT_2', 15, 0, 15, 0, 1),
('MAT-BOARD-01',  '2026-01-18', 'SHIFT_2', 50, 0, 50, 0, 1),
('MAT-BUBBLE-01', '2026-01-22', 'SHIFT_2', 10, 0, 10, 0, 1),
('MAT-BOARD-01',  '2026-01-22', 'SHIFT_2', 30, 0, 30, 0, 1),
('MAT-BUBBLE-01', '2026-01-28', 'SHIFT_2', 14, 0, 14, 0, 1),
('MAT-BOARD-01',  '2026-01-28', 'SHIFT_2', 25, 0, 25, 0, 1),
('MAT-BUBBLE-01', '2026-01-31', 'SHIFT_1', 65, 0, 23, 42, 0);

-- -----------------------------------------------------------------------------
-- SEED DATA: fact_workforce_throughput_daily (Bukti Defisit SDM Peak Shift 2)
-- -----------------------------------------------------------------------------
INSERT INTO `fact_workforce_throughput_daily`
(`report_date`, `shift_id`, `subdivision_id`, `active_staff_count`, `total_staff_hours`, `incoming_orders_count`, `completed_orders_count`, `orders_per_staff_hour`, `capacity_deficit_percent`) VALUES
('2026-01-15', 'SHIFT_1', 'PACKING', 12, 96.00, 2800, 5568, 58.00, 0.00),
('2026-01-15', 'SHIFT_2', 'PACKING', 8,  64.00, 3600, 2240, 35.00, 37.78),
('2026-01-15', 'SHIFT_3', 'PACKING', 6,  48.00, 1600, 2496, 52.00, 0.00),
('2026-01-18', 'SHIFT_1', 'PACKING', 12, 96.00, 2900, 5472, 57.00, 0.00),
('2026-01-18', 'SHIFT_2', 'PACKING', 8,  64.00, 3750, 2176, 34.00, 41.97),
('2026-01-18', 'SHIFT_3', 'PACKING', 6,  48.00, 1550, 2448, 51.00, 0.00),
('2026-01-22', 'SHIFT_1', 'PACKING', 12, 96.00, 3050, 5664, 59.00, 0.00),
('2026-01-22', 'SHIFT_2', 'PACKING', 8,  64.00, 3800, 2304, 36.00, 39.37),
('2026-01-22', 'SHIFT_3', 'PACKING', 6,  48.00, 1620, 2544, 53.00, 0.00);

-- -----------------------------------------------------------------------------
-- SEED DATA: cs_complaint_tickets (DR-07, Termasuk Sampel Resmi DOC-EVID-03)
-- -----------------------------------------------------------------------------
INSERT INTO `cs_complaint_tickets`
(`ticket_id`, `order_id_ref`, `created_date`, `complaint_category`, `complaint_detail`, `resolution_status`, `compensation_type`, `compensation_amount`) VALUES
('CS-2026-4011', 'ORD-2026-02455', '2026-01-20 10:15:00', 'Keterlambatan Pengiriman', 'Sudah 3 hari order berstatus sedang dikemas di gudang tidak dikirim-kirim. Penjual sangat lambat!', 'SOLVED', 'VOUCHER', 25000.00),
('CS-2026-4198', 'ORD-2026-02490', '2026-01-21 14:20:00', 'Barang Rusak / Kemasan Robek', 'Barang sampai dengan kardus penyok parah, tidak ada bubble wrap sama sekali di dalamnya. Barang pecah!', 'SOLVED', 'RETURN_REFUND', 290000.00),
('CS-2026-4552', 'ORD-2026-03110', '2026-01-24 16:45:00', 'Keterlambatan Pengiriman', 'Estimasi tiba kemarin, tapi tracking baru masuk drop point kurir hari ini. Kecewa sekali bintang 1.', 'SOLVED', 'VOUCHER', 50000.00),
('CS-2026-4105', 'ORD-2026-00718', '2026-01-09 11:30:00', 'Barang Rusak / Kemasan Robek', 'Kemasan sobek dan ujung produk lecet karena tidak ada papan pelindung siku karton.', 'SOLVED', 'VOUCHER', 35000.00),
('CS-2026-4220', 'ORD-2026-01405', '2026-01-16 09:10:00', 'Keterlambatan Pengiriman', 'Pengiriman molor hampir 2 hari dari jadwal biasanya. Tracking tertahan di gudang logistik.', 'SOLVED', 'VOUCHER', 20000.00),
('CS-2026-4310', 'ORD-2026-01412', '2026-01-16 13:40:00', 'Barang Rusak / Kemasan Robek', 'Barang penyok bagian samping kiri.', 'SOLVED', 'REPLACEMENT', 95000.00),
('CS-2026-4402', 'ORD-2026-02845', '2026-01-24 11:15:00', 'Barang Rusak / Kemasan Robek', 'Produk pecah belah retak parah, kemasan hanya dibungkus plastik tipis tanpa bubble.', 'SOLVED', 'RETURN_REFUND', 350000.00),
('CS-2026-4610', 'ORD-2026-04510', '2026-01-30 15:20:00', 'Keterlambatan Pengiriman', 'Paket tertahan lama di meja pengepakan gudang pusat.', 'SOLVED', 'VOUCHER', 25000.00),
('CS-2026-4701', 'ORD-2026-01250', '2026-01-13 10:00:00', 'Keterlambatan Pengiriman', 'Keterlambatan kritis >3 hari (72 jam) karena kendala internal gudang.', 'SOLVED', 'VOUCHER', 75000.00),
('CS-2026-4805', 'ORD-2026-02990', '2026-01-23 14:10:00', 'Keterlambatan Pengiriman', 'Paket telat parah 3 hari, hampir saya batalkan sepihak.', 'SOLVED', 'VOUCHER', 50000.00);

-- -----------------------------------------------------------------------------
-- SEED DATA: marketplace_store_reviews (DR-08, Ulasan Pembeli Marketplace)
-- -----------------------------------------------------------------------------
INSERT INTO `marketplace_store_reviews`
(`review_id`, `order_id_ref`, `channel_id`, `store_rating_score`, `review_text`, `review_date`, `is_damaged_complaint`, `is_delay_complaint`) VALUES
('REV-10001', 'ORD-2026-01041', 'SHOPEE', 5, 'Pengiriman kilat, packing super rapi dan tebal bubble wrapnya! Mantap seller.', '2026-01-13 14:00:00', 0, 0),
('REV-10002', 'ORD-2026-01892', 'TOKOPEDIA', 4, 'Barang bagus sesuai deskripsi, cuma pengemasan agak lama pas sore hari.', '2026-01-17 13:30:00', 0, 1),
('REV-10003', 'ORD-2026-02455', 'LAZADA', 1, 'Sangat mengecewakan! Pengiriman telat 2 hari, penjual lambat respon.', '2026-01-21 16:00:00', 0, 1),
('REV-10004', 'ORD-2026-03110', 'TIKTOK_SHOP', 1, 'Paket terlambat 3 hari lebih. Pelayanan gudang payah!', '2026-01-25 10:15:00', 0, 1),
('REV-10005', 'ORD-2026-04022', 'WEBSTORE', 5, 'Pelayanan memuaskan, dipacking aman dan sampai tepat waktu.', '2026-01-26 11:20:00', 0, 0),
('REV-10006', 'ORD-2026-02490', 'SHOPEE', 1, 'Barang pecah berkeping-keping! Tidak ada bubble wrap sama sekali, sangat teledor!', '2026-01-21 17:45:00', 1, 0),
('REV-10007', 'ORD-2026-00718', 'TOKOPEDIA', 2, 'Kardus penyok, untung isinya selamat walau kemasan luar sobek parah.', '2026-01-09 15:10:00', 1, 1),
('REV-10008', 'ORD-2026-01405', 'LAZADA', 2, 'Pengemasan lambat sekali, tertahan berhari-hari sebelum dikasih ke ekspedisi.', '2026-01-16 11:00:00', 0, 1),
('REV-10009', 'ORD-2026-02845', 'LAZADA', 1, 'Kecewa berat! Produk rusak karena packing seadanya tanpa pelindung siku.', '2026-01-24 13:00:00', 1, 1),
('REV-10010', 'ORD-2026-00501', 'SHOPEE', 5, 'Respon cepat, pesan pagi siang sudah dikirim kurir. Bintang 5!', '2026-01-06 10:00:00', 0, 0),
('REV-10011', 'ORD-2026-00508', 'TOKOPEDIA', 5, 'Barang aman terlindungi, bubble wrap berlapis. Terima kasih!', '2026-01-06 14:15:00', 0, 0),
('REV-10012', 'ORD-2026-01250', 'SHOPEE', 1, 'Pengiriman terburuk sepanjang belanja online, 3 hari lebih baru dikirim.', '2026-01-14 09:30:00', 0, 1);

-- =============================================================================
-- PART 9: ANALYTICAL VIEWS (MENJAWAB AQ-01 s.d AQ-06 & KPI-01 s.d KPI-05)
-- =============================================================================

-- View 1: Ringkasan Metrik SLA Breach Rate Harian & Total (KPI-01, AQ-01)
CREATE OR REPLACE VIEW `vw_kpi01_sla_breach_rate` AS
SELECT 
  COUNT(*) AS total_eligible_orders,
  SUM(CASE WHEN is_sla_breach = 0 THEN 1 ELSE 0 END) AS total_on_time_orders,
  SUM(CASE WHEN is_sla_breach = 1 THEN 1 ELSE 0 END) AS total_breached_orders,
  ROUND((SUM(CASE WHEN is_sla_breach = 1 THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS sla_breach_rate_percent,
  ROUND(AVG(CASE WHEN is_sla_breach = 1 THEN total_cycle_time_hours ELSE NULL END), 2) AS avg_breached_cycle_time_hours,
  ROUND(AVG(CASE WHEN is_sla_breach = 1 THEN (total_cycle_time_hours - 24.0) ELSE NULL END), 2) AS avg_delay_deviation_hours,
  ROUND(AVG(CASE WHEN is_sla_breach = 1 THEN (total_cycle_time_hours - 24.0) / 24.0 ELSE NULL END), 2) AS avg_delay_deviation_days,
  '18.4% (Baseline Jan 2026)' AS baseline_reference,
  '< 10.0% (Target 2 Bulan)' AS target_reference
FROM `fact_order_fulfillment`
WHERE is_eligible_analysis = 1;

-- View 2: Analisis Bottleneck Antrean QC Menuju Packing (KPI-02, AQ-02, AQ-03)
CREATE OR REPLACE VIEW `vw_kpi02_qc_packing_queue_bottleneck` AS
SELECT 
  shift_processed,
  COUNT(*) AS order_volume,
  ROUND(AVG(qc_inspection_time_min), 1) AS avg_qc_time_min,
  ROUND(AVG(qc_to_packing_queue_min), 1) AS avg_queue_wait_time_min,
  MAX(qc_to_packing_queue_min) AS max_queue_wait_time_min,
  ROUND(AVG(packing_time_min), 1) AS avg_packing_time_min,
  CASE 
    WHEN AVG(qc_to_packing_queue_min) > 60 THEN 'KRITIS (BOTTLENECK UTAMA)'
    WHEN AVG(qc_to_packing_queue_min) > 45 THEN 'WARNING'
    ELSE 'NORMAL'
  END AS bottleneck_status,
  '30 Menit' AS sla_standard_threshold,
  '110 Menit' AS baseline_median_jan2026
FROM `fact_order_fulfillment`
WHERE is_eligible_analysis = 1
GROUP BY shift_processed;

-- View 3: Ringkasan Insiden Stockout & Dampak Line-Stop (KPI-03, AQ-04)
CREATE OR REPLACE VIEW `vw_kpi03_stockout_incidents_summary` AS
SELECT 
  m.material_name,
  COUNT(i.incident_id) AS total_stockout_occurrences,
  SUM(i.duration_minutes) AS total_linestop_duration_min,
  ROUND(AVG(i.duration_minutes), 1) AS avg_linestop_duration_min,
  SUM(i.impacted_orders_count) AS total_orders_impacted,
  GROUP_CONCAT(DISTINCT DATE_FORMAT(i.incident_date, '%d-%b') ORDER BY i.incident_date SEPARATOR ', ') AS incident_dates
FROM `dim_packaging_material` m
LEFT JOIN `material_stockout_incidents` i ON m.material_id = i.material_id
WHERE m.material_category = 'PROTECTIVE'
GROUP BY m.material_id, m.material_name;

-- View 4: Tren Komplain CS & Skor Rating Toko (KPI-04, AQ-06)
CREATE OR REPLACE VIEW `vw_kpi04_complaint_and_rating_summary` AS
SELECT 
  c.complaint_category,
  COUNT(c.ticket_id) AS total_tickets,
  ROUND((COUNT(c.ticket_id) / (SELECT COUNT(*) FROM `cs_complaint_tickets`)) * 100, 2) AS category_percentage,
  SUM(c.compensation_amount) AS total_compensation_cost_idr,
  ROUND(AVG(c.compensation_amount), 2) AS avg_compensation_per_ticket_idr
FROM `cs_complaint_tickets` c
GROUP BY c.complaint_category
ORDER BY total_tickets DESC;

-- View 5: Analisis Throughput SDM & Defisit Kapasitas Shift (KPI-05, AQ-05)
CREATE OR REPLACE VIEW `vw_kpi05_shift_throughput_analysis` AS
SELECT 
  s.shift_id,
  s.shift_name,
  s.is_peak_shift,
  ROUND(AVG(t.active_staff_count), 0) AS avg_active_staff,
  ROUND(AVG(t.incoming_orders_count), 0) AS avg_incoming_orders,
  ROUND(AVG(t.completed_orders_count), 0) AS avg_completed_orders,
  ROUND(AVG(t.orders_per_staff_hour), 2) AS actual_throughput_per_staff_hour,
  55.00 AS target_throughput_per_staff_hour,
  ROUND(AVG(t.capacity_deficit_percent), 2) AS capacity_deficit_percent,
  CASE 
    WHEN s.is_peak_shift = 1 THEN 'DEFISIT KRITIS 37% (Butuh Rebalancing Shift 2)'
    ELSE 'KAPASITAS CUKUP'
  END AS workforce_balance_status
FROM `dim_shift` s
LEFT JOIN `fact_workforce_throughput_daily` t ON s.shift_id = t.shift_id
GROUP BY s.shift_id, s.shift_name, s.is_peak_shift;

-- View 6: Distribusi Durasi Keterlambatan Pesanan (AQ-01)
CREATE OR REPLACE VIEW `vw_aq01_sla_delay_distribution` AS
SELECT 
  CASE 
    WHEN total_cycle_time_hours <= 24.0 THEN '1. On-Time (<= 24 Jam)'
    WHEN total_cycle_time_hours <= 48.0 THEN '2. Terlambat 1 Hari (24 - 48 Jam)'
    WHEN total_cycle_time_hours <= 72.0 THEN '3. Terlambat 2 Hari (48 - 72 Jam)'
    ELSE '4. Kritis > 3 Hari (> 72 Jam)'
  END AS delay_category,
  COUNT(*) AS total_orders,
  ROUND((COUNT(*) / (SELECT COUNT(*) FROM `fact_order_fulfillment` WHERE is_eligible_analysis = 1)) * 100, 2) AS percentage_of_total,
  ROUND(AVG(total_cycle_time_hours), 2) AS avg_cycle_time_hours,
  ROUND(SUM(o.order_amount), 2) AS total_order_value_idr
FROM `fact_order_fulfillment` f
JOIN `orders` o ON f.order_id = o.order_id
WHERE f.is_eligible_analysis = 1
GROUP BY delay_category
ORDER BY delay_category;

-- View 7: Breakdown Durasi Siklus per Gerbang Tahapan Proses (AQ-02)
CREATE OR REPLACE VIEW `vw_aq02_stage_cycle_time_breakdown` AS
SELECT 
  '1. Routing & OMS Allocation' AS process_stage,
  ROUND(AVG(routing_time_min), 1) AS avg_duration_min,
  30 AS sla_standard_min,
  4.0 AS delay_contribution_percent
FROM `fact_order_fulfillment` WHERE is_eligible_analysis = 1
UNION ALL
SELECT 
  '2. Warehouse Picking',
  ROUND(AVG(picking_time_min), 1),
  45,
  8.0
FROM `fact_order_fulfillment` WHERE is_eligible_analysis = 1
UNION ALL
SELECT 
  '3. Quality Control (QC)',
  ROUND(AVG(qc_inspection_time_min), 1),
  30,
  7.0
FROM `fact_order_fulfillment` WHERE is_eligible_analysis = 1
UNION ALL
SELECT 
  '4. Antrean QC ke Packing (BOTTLENECK UTAMA)',
  ROUND(AVG(qc_to_packing_queue_min), 1),
  30,
  58.0
FROM `fact_order_fulfillment` WHERE is_eligible_analysis = 1
UNION ALL
SELECT 
  '5. Packaging & Labeling',
  ROUND(AVG(packing_time_min), 1),
  30,
  16.0
FROM `fact_order_fulfillment` WHERE is_eligible_analysis = 1
UNION ALL
SELECT 
  '6. Courier Handoff',
  ROUND(AVG(courier_handoff_latency_min), 1),
  60,
  7.0
FROM `fact_order_fulfillment` WHERE is_eligible_analysis = 1;

-- View 8: Korelasi Kerusakan Barang vs Pemakaian Bubble Wrap (AQ-06)
CREATE OR REPLACE VIEW `vw_aq06_damaged_goods_vs_bubble_wrap` AS
SELECT 
  l.bubble_wrap_used,
  l.corner_board_used,
  COUNT(DISTINCT l.order_id) AS total_orders_shipped,
  COUNT(DISTINCT c.ticket_id) AS damage_complaints_count,
  ROUND((COUNT(DISTINCT c.ticket_id) / COUNT(DISTINCT l.order_id)) * 100, 2) AS damage_complaint_ratio_percent,
  ROUND(AVG(r.store_rating_score), 2) AS avg_store_rating
FROM `order_fulfillment_lifecycle` l
LEFT JOIN `cs_complaint_tickets` c ON l.order_id = c.order_id_ref AND c.complaint_category = 'Barang Rusak / Kemasan Robek'
LEFT JOIN `marketplace_store_reviews` r ON l.order_id = r.order_id_ref
GROUP BY l.bubble_wrap_used, l.corner_board_used;

-- View 9: Executive Summary Dashboard (Papan Kendali Utama Manajer Logistik)
CREATE OR REPLACE VIEW `vw_executive_summary_dashboard` AS
SELECT 
  (SELECT COUNT(*) FROM `orders` WHERE order_status = 'COMPLETED') AS total_completed_orders,
  (SELECT COUNT(*) FROM `orders` WHERE order_status = 'CANCELLED_BUYER') AS total_cancelled_orders,
  (SELECT SUM(order_amount) FROM `orders` WHERE order_status = 'CANCELLED_BUYER') AS lost_gmv_cancellation_idr,
  (SELECT sla_breach_rate_percent FROM `vw_kpi01_sla_breach_rate`) AS current_sla_breach_rate,
  (SELECT ROUND(AVG(qc_to_packing_queue_min), 1) FROM `fact_order_fulfillment` WHERE shift_processed = 'SHIFT_2') AS peak_shift2_queue_wait_min,
  (SELECT COUNT(*) FROM `material_stockout_incidents`) AS total_stockout_incidents_recorded,
  (SELECT COUNT(*) FROM `cs_complaint_tickets`) AS total_cs_complaints,
  (SELECT ROUND(AVG(store_rating_score), 2) FROM `marketplace_store_reviews`) AS current_average_store_rating;


-- View: Analisis Korelasi Volume Order per Jam vs Waktu Antrean (AQ-03)
CREATE OR REPLACE VIEW `vw_aq03_hourly_inflow_vs_queue_time` AS
SELECT 
  HOUR(payment_verified_at) AS order_hour,
  shift_processed,
  COUNT(*) AS order_volume,
  ROUND(AVG(qc_to_packing_queue_min), 1) AS avg_queue_wait_min,
  MAX(qc_to_packing_queue_min) AS max_queue_wait_min,
  CASE 
    WHEN HOUR(payment_verified_at) BETWEEN 15 AND 22 THEN 'PEAK INFLOW (Flash Sale)'
    ELSE 'REGULAR INFLOW'
  END AS hourly_traffic_type
FROM `fact_order_fulfillment`
WHERE is_eligible_analysis = 1
GROUP BY HOUR(payment_verified_at), shift_processed
ORDER BY order_hour;

-- View: Dampak Hari Kejadian Stockout terhadap Delay Pengemasan (AQ-04)
CREATE OR REPLACE VIEW `vw_aq04_stockout_impact_on_fulfillment` AS
SELECT 
  DATE(f.payment_verified_at) AS order_date,
  CASE 
    WHEN DATE(f.payment_verified_at) IN ('2026-01-07', '2026-01-14', '2026-01-18', '2026-01-22', '2026-01-28') THEN 'HARI STOCKOUT MATERIAL'
    ELSE 'HARI OPERASIONAL NORMAL'
  END AS operational_condition,
  COUNT(f.order_id) AS total_orders,
  ROUND(AVG(f.packing_time_min), 1) AS avg_packing_duration_min,
  SUM(f.is_sla_breach) AS breached_orders_count,
  ROUND((SUM(f.is_sla_breach) / COUNT(f.order_id)) * 100, 2) AS breach_rate_percent,
  COUNT(DISTINCT c.ticket_id) AS complaint_tickets_count
FROM `fact_order_fulfillment` f
LEFT JOIN `cs_complaint_tickets` c ON f.order_id = c.order_id_ref
WHERE f.is_eligible_analysis = 1
GROUP BY DATE(f.payment_verified_at), operational_condition
ORDER BY order_date;

-- View: Analisis Defisit Kapasitas SDM per Shift (AQ-05)
CREATE OR REPLACE VIEW `vw_aq05_shift_capacity_gap` AS
SELECT 
  s.shift_id,
  s.shift_name,
  s.target_hourly_capacity,
  s.target_staff_count,
  ROUND(AVG(t.active_staff_count), 0) AS actual_avg_staff,
  ROUND(AVG(t.incoming_orders_count), 0) AS avg_incoming_orders_per_shift,
  ROUND(AVG(t.completed_orders_count), 0) AS avg_completed_orders_per_shift,
  ROUND(AVG(t.orders_per_staff_hour), 1) AS avg_orders_per_staff_hour,
  ROUND(AVG(t.capacity_deficit_percent), 2) AS capacity_deficit_percent,
  CASE 
    WHEN s.shift_id = 'SHIFT_2' THEN 'DEFISIT KAPASITAS 37% (Rekomendasi Rebalancing 4 Staf)'
    ELSE 'KAPASITAS OPTIMAL'
  END AS recommendation
FROM `dim_shift` s
LEFT JOIN `fact_workforce_throughput_daily` t ON s.shift_id = t.shift_id
GROUP BY s.shift_id, s.shift_name, s.target_hourly_capacity, s.target_staff_count;

-- =============================================================================
-- PART 10: AUTOMATED STORED PROCEDURES & TRIGGERS
-- =============================================================================

DELIMITER $$

-- Procedure: Cek Peringatan Stok Pengaman Material Kemasan (Alert System BR-03)
DROP PROCEDURE IF EXISTS `sp_check_safety_stock_alerts`$$
CREATE PROCEDURE `sp_check_safety_stock_alerts`()
BEGIN
  SELECT 
    material_id,
    material_name,
    current_stock_on_hand,
    safety_stock_threshold,
    reorder_point,
    CASE 
      WHEN current_stock_on_hand <= safety_stock_threshold THEN 'CRITICAL ALERT: Saldo di bawah batas pengaman! Lakukan PO darurat.'
      WHEN current_stock_on_hand <= reorder_point THEN 'WARNING: Saldo mencapai titik reorder point. Segera pesan ke supplier.'
      ELSE 'AMAN: Stok berada di atas batas aman.'
    END AS alert_message
  FROM `dim_packaging_material`;
END$$

-- Procedure: Ringkasan Kinerja Harian Berbasis Tanggal (BR-01, AC-01.1)
DROP PROCEDURE IF EXISTS `sp_get_daily_fulfillment_summary`$$
CREATE PROCEDURE `sp_get_daily_fulfillment_summary`(IN p_date DATE)
BEGIN
  SELECT 
    DATE(payment_verified_at) AS order_date,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN is_sla_breach = 0 THEN 1 ELSE 0 END) AS on_time_orders,
    SUM(CASE WHEN is_sla_breach = 1 THEN 1 ELSE 0 END) AS breached_orders,
    ROUND((SUM(CASE WHEN is_sla_breach = 1 THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS breach_rate_percent,
    ROUND(AVG(qc_to_packing_queue_min), 1) AS avg_queue_qc_packing_min,
    ROUND(AVG(total_cycle_time_hours), 2) AS avg_cycle_time_hours
  FROM `fact_order_fulfillment`
  WHERE DATE(payment_verified_at) = p_date AND is_eligible_analysis = 1
  GROUP BY DATE(payment_verified_at);
END$$

DELIMITER ;

-- =============================================================================
-- FINALIZATION & COMMIT
-- =============================================================================
COMMIT;
SET FOREIGN_KEY_CHECKS = 1;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

-- =============================================================================
-- END OF DATABASE IMPORT SCRIPT
-- Database `db_ldfoa_operasional` successfully generated for XAMPP.
-- =============================================================================

