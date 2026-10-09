# Pelatihan Data Analyst: LD-FOA Modul Operasional

**Logistics Delivery & Fulfillment Optimization Analytics (LD-FOA)**
Database operasional gudang dan pemenuhan pesanan untuk latihan analisis data, pemodelan basis data, dan pembuatan ERD.

![MariaDB](https://img.shields.io/badge/MariaDB-10.4-003545?logo=mariadb&logoColor=white)
![XAMPP](https://img.shields.io/badge/XAMPP-8.2-FB7A24?logo=xampp&logoColor=white)
![DBeaver](https://img.shields.io/badge/DBeaver-ERD-382923?logo=dbeaver&logoColor=white)

---

## Daftar Isi

1. [Tentang Proyek](#tentang-proyek)
2. [Struktur Repositori](#struktur-repositori)
3. [Gambaran Database](#gambaran-database)
4. [Diagram ERD](#diagram-erd)
5. [Cara Instalasi](#cara-instalasi)
6. [Verifikasi Setelah Import](#verifikasi-setelah-import)
7. [View dan Stored Procedure](#view-dan-stored-procedure)
8. [Latihan: Grain dan Double Counting](#latihan-grain-dan-double-counting)
9. [Dokumentasi](#dokumentasi)
10. [Catatan dan Keterbatasan](#catatan-dan-keterbatasan)
11. [Tim dan Lisensi](#tim-dan-lisensi)

---

## Tentang Proyek

Repositori ini berisi database **operasional** dari studi kasus LD-FOA, yaitu proses pemenuhan pesanan (order fulfillment) di sebuah gudang logistik. Data mencakup pesanan, log proses di gudang, stok material kemasan, kehadiran karyawan, komplain pelanggan, dan ulasan marketplace.

Tujuan pemakaian dalam pelatihan:

- Memahami **primary key (PK)** dan **foreign key (FK)** pada skema nyata.
- Membaca dan membuat **ERD** dari skema yang sudah ada.
- Menentukan **grain** tabel dan menghindari **double counting** saat join.
- Menghitung KPI operasional lewat **view** SQL.

Data pelanggan sudah di-*masking* (tabel `dim_customer_masked`), sehingga tidak memuat identitas asli.

---

## Struktur Repositori

> Susunan di bawah adalah saran. Sesuaikan dengan isi repositori Anda.

```text
.
├── README.md
├── sql/
│   └── Kel_4_db_ldfoa_operasional_xampp.sql      # skrip database operasional
└── docs/
    ├── ERD_Operasional_Landscape.svg             # diagram ERD (SVG, lanskap)
    └── Dokumentasi_Modul_Operasional.pdf         # dokumentasi lengkap
```

---

## Gambaran Database

| Komponen | Jumlah |
|---|---|
| Nama database | `db_ldfoa_operasional` |
| Tabel | 17 (8 dimensi, 7 transaksi, 2 fakta) |
| Primary key | 17 (satu per tabel) |
| Foreign key | 28 |
| View analitik | 12 |
| Stored procedure | 2 |

### Daftar Tabel

| Tabel | Jenis | Fungsi | Baris seed |
|---|---|---|---|
| `dim_sales_channel` | Dimensi | Kanal penjualan omnichannel | 5 |
| `dim_customer_masked` | Dimensi | Pelanggan yang sudah di-masking | 15 |
| `dim_subdivision` | Dimensi | Subdivisi dan tahapan proses gudang | 6 |
| `dim_expedition` | Dimensi | Mitra kurir ekspedisi pihak ketiga | 5 |
| `dim_shift` | Dimensi | Giliran kerja gudang | 3 |
| `dim_employee` | Dimensi | Staf gudang dan penugasannya | 21 |
| `dim_packaging_material` | Dimensi | Material kemasan | 6 |
| `dim_sla_rule` | Dimensi | Standar SLA dan ambang batas | 7 |
| `orders` | Transaksi | Pesanan dari OMS | 38 |
| `order_fulfillment_lifecycle` | Transaksi | Log timestamp proses di WMS | 33 |
| `material_inventory_stock` | Transaksi | Mutasi harian saldo material | 12 |
| `material_stockout_incidents` | Transaksi | Insiden kehabisan stok | 9 |
| `hr_attendance_log` | Transaksi | Presensi karyawan | 0 |
| `cs_complaint_tickets` | Transaksi | Tiket komplain pelanggan | 10 |
| `marketplace_store_reviews` | Transaksi | Ulasan dan rating toko | 12 |
| `fact_order_fulfillment` | Fakta | Kinerja pemenuhan per pesanan | 33 |
| `fact_workforce_throughput_daily` | Fakta | Throughput SDM per tanggal, shift, subdivisi | 9 |

> `hr_attendance_log` kosong karena skrip tidak memiliki data seed untuk tabel itu.

### Alur Data Utama

```text
orders ──1:1──> order_fulfillment_lifecycle
   │
   ├──1:1──> fact_order_fulfillment
   ├──1:N──> cs_complaint_tickets
   └──1:N──> marketplace_store_reviews
```

---

## Diagram ERD

![ERD Operasional](docs/ERD_Operasional_Landscape.svg)

- **PK** = primary key, *FK* = foreign key (miring).
- Hijau = dimensi, biru = transaksi, oranye = fakta.
- Garis dengan dua batang di kedua ujung adalah relasi **1:1**.
- `order_fulfillment_lifecycle` punya tiga FK ke `dim_employee` (picker, QC, packer). Ketiganya peran berbeda dari tabel yang sama.

---

## Cara Instalasi

### Prasyarat

- XAMPP (Apache dan MySQL/MariaDB) atau server MariaDB/MySQL lain.
- Opsional: DBeaver atau phpMyAdmin.

### Opsi 1: phpMyAdmin

1. Jalankan MySQL di XAMPP: `sudo /opt/lampp/lampp start`
2. Buka `http://localhost/phpmyadmin`, lalu tab **Import**.
3. Pilih `sql/Kel_4_db_ldfoa_operasional_xampp.sql`, klik **Go**.

### Opsi 2: DBeaver

1. Buat koneksi **MariaDB/MySQL**: host `localhost`, port `3306`, user `root`, password kosong (bawaan XAMPP).
2. Buka file `.sql` lewat **File → Open File**.
3. Jalankan seluruh skrip dengan **Alt+X** (Execute SQL Script).
4. Klik kanan koneksi, pilih **Refresh**.

### Opsi 3: Terminal

```bash
/opt/lampp/bin/mysql -u root < sql/Kel_4_db_ldfoa_operasional_xampp.sql
```

Skrip membuat database `db_ldfoa_operasional` secara otomatis dan aman dijalankan ulang (memakai `DROP TABLE IF EXISTS`).

### Jika MySQL XAMPP gagal start

Biasanya port 3306 dipakai MySQL bawaan Ubuntu:

```bash
sudo systemctl stop mysql
sudo systemctl disable mysql
sudo /opt/lampp/lampp restart
```

---

## Verifikasi Setelah Import

```sql
USE db_ldfoa_operasional;

-- Harus menampilkan 17 tabel (ditambah view jika memakai SHOW FULL TABLES)
SHOW TABLES;

-- Cek jumlah baris beberapa tabel utama
SELECT 'orders' AS tabel, COUNT(*) AS jumlah FROM orders
UNION ALL SELECT 'order_fulfillment_lifecycle', COUNT(*) FROM order_fulfillment_lifecycle
UNION ALL SELECT 'fact_order_fulfillment', COUNT(*) FROM fact_order_fulfillment;

-- Cek foreign key yang terdaftar (harus 28)
SELECT COUNT(*) AS jumlah_fk
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'db_ldfoa_operasional'
  AND CONSTRAINT_TYPE = 'FOREIGN KEY';
```

Untuk melihat ERD di DBeaver: klik kanan folder **Tables**, pilih **View Diagram**.

---

## View dan Stored Procedure

Deskripsi disusun dari nama objek. Lihat definisi lengkap di dalam file SQL.

| Objek | Fungsi |
|---|---|
| `vw_kpi01_sla_breach_rate` | KPI-01: tingkat pelanggaran SLA |
| `vw_kpi02_qc_packing_queue_bottleneck` | KPI-02: antrean QC ke packing |
| `vw_kpi03_stockout_incidents_summary` | KPI-03: ringkasan insiden stockout |
| `vw_kpi04_complaint_and_rating_summary` | KPI-04: ringkasan komplain dan rating |
| `vw_kpi05_shift_throughput_analysis` | KPI-05: throughput per shift |
| `vw_aq01_sla_delay_distribution` | AQ-01: sebaran keterlambatan SLA |
| `vw_aq02_stage_cycle_time_breakdown` | AQ-02: rincian cycle time per tahap |
| `vw_aq03_hourly_inflow_vs_queue_time` | AQ-03: pesanan masuk per jam vs waktu antre |
| `vw_aq04_stockout_impact_on_fulfillment` | AQ-04: dampak stockout pada pemenuhan |
| `vw_aq05_shift_capacity_gap` | AQ-05: selisih kapasitas antar shift |
| `vw_aq06_damaged_goods_vs_bubble_wrap` | AQ-06: barang rusak vs pemakaian bubble wrap |
| `vw_executive_summary_dashboard` | Ringkasan eksekutif |
| `sp_check_safety_stock_alerts()` | Peringatan stok pengaman material kemasan |
| `sp_get_daily_fulfillment_summary(p_date)` | Ringkasan pemenuhan pada tanggal tertentu |

Contoh pemakaian:

```sql
SELECT * FROM vw_kpi01_sla_breach_rate;
CALL sp_check_safety_stock_alerts();
```

---

## Latihan: Grain dan Double Counting

Sebelum membuat query, tentukan **grain** (1 row = ...) setiap tabel.

| Tabel | Grain |
|---|---|
| `orders` | 1 baris = 1 pesanan |
| `order_fulfillment_lifecycle` | 1 baris = log proses 1 pesanan (1:1 dengan `orders`) |
| `fact_order_fulfillment` | 1 baris = 1 pesanan (PK sekaligus FK ke `orders`) |
| `cs_complaint_tickets` | 1 baris = 1 tiket komplain (satu pesanan bisa punya beberapa) |
| `marketplace_store_reviews` | 1 baris = 1 ulasan |

Perbedaan `COUNT` biasa dengan `COUNT(DISTINCT)`:

```sql
SELECT COUNT(*)                  AS jumlah_baris,
       COUNT(DISTINCT order_id_ref) AS jumlah_pesanan_unik
FROM cs_complaint_tickets;
```

Aturan praktis: bila join ke tabel yang grain-nya lebih rinci (banyak baris per pesanan), agregasi dulu ke `order_id` sebelum di-join, atau hitung dengan `COUNT(DISTINCT ...)`. Kalau tidak, nilai seperti `SUM` akan menggelembung.

---

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [`docs/Dokumentasi_Modul_Operasional.pdf`](docs/Dokumentasi_Modul_Operasional.pdf) | Perubahan dari SQL asli, daftar tabel, ERD, alasan setiap PK dan FK, view, dan cara memakai |
| [`docs/ERD_Operasional_Landscape.svg`](docs/ERD_Operasional_Landscape.svg) | Diagram ERD vektor, bisa diperbesar tanpa pecah |

Untuk mengubah SVG ke PDF:

```bash
sudo apt install librsvg2-bin
rsvg-convert -f pdf -o ERD_Operasional.pdf docs/ERD_Operasional_Landscape.svg
```

---

## Catatan dan Keterbatasan

- Deskripsi view dan stored procedure disusun dari nama dan komentarnya. Baca query aslinya sebelum dipakai sebagai acuan analisis.
- Relasi bersifat 1:N kecuali yang disebut 1:1. Kolom FK yang tidak berstatus `UNIQUE` secara teknis mengizinkan banyak baris per induk.
- Tabel BRD (dokumen kebutuhan bisnis) sengaja dipisah dan tidak termasuk dalam modul ini.
- Skrip dirancang untuk XAMPP (MariaDB 10.4) dan memakai `DELIMITER` pada bagian stored procedure. Jika klien SQL Anda tidak mengenali `DELIMITER`, import lewat phpMyAdmin atau terminal.

---

## Tim dan Lisensi

**Kelompok 4**

| Nama | Peran |
|---|---|
| _isi nama anggota_ | _isi peran_ |

**Lisensi:** _pilih lisensi, misalnya MIT, atau hapus bagian ini_

Dibuat sebagai bahan pelatihan data analyst.