# Pelatihan Data Analyst

Kumpulan tugas dan studi kasus pelatihan data analyst: pemodelan basis data, pembuatan ERD, dan analisis SQL.

![MariaDB](https://img.shields.io/badge/MariaDB-10.4-003545?logo=mariadb&logoColor=white)
![XAMPP](https://img.shields.io/badge/XAMPP-8.2-FB7A24?logo=xampp&logoColor=white)
![DBeaver](https://img.shields.io/badge/DBeaver-ERD-382923?logo=dbeaver&logoColor=white)
![draw.io](https://img.shields.io/badge/draw.io-ERD-F08705?logo=diagramsdotnet&logoColor=white)

---

## Daftar Isi

1. [Daftar Proyek](#daftar-proyek)
2. [Struktur Repositori](#struktur-repositori)
3. [Prasyarat dan Cara Import Umum](#prasyarat-dan-cara-import-umum)
4. [Proyek 1: LD-FOA Modul Operasional](#proyek-1-ld-foa-modul-operasional)
5. [Proyek 2: ERD Toko Buku Lentera](#proyek-2-erd-toko-buku-lentera)
6. [Catatan dan Keterbatasan](#catatan-dan-keterbatasan)
7. [Penulis dan Lisensi](#penulis-dan-lisensi)

---

## Daftar Proyek

| No | Proyek | Database | Isi | Dokumen |
|---|---|---|---|---|
| 1 | LD-FOA Modul Operasional (Kelompok 4) | `db_ldfoa_operasional` | 17 tabel, 28 FK, 12 view, 2 prosedur | [PDF](01_ld-foa_operasional/docs/Dokumentasi_Modul_Operasional.pdf) |
| 2 | Studi Kasus Hari 5: ERD Toko Buku Lentera (individu) | `db_toko_buku_lentera` | 5 tabel, 4 FK, data contoh | [PDF](02_toko-buku-lentera/docs/Dokumentasi_Toko_Buku_Lentera.pdf) |

---

## Struktur Repositori

```text
.
├── README.md
├── 01_ld-foa_operasional/
│   ├── sql/Kel_4_db_ldfoa_operasional_xampp.sql
│   └── docs/
│       ├── ERD_Operasional_Landscape.svg
│       └── Dokumentasi_Modul_Operasional.pdf
└── 02_toko-buku-lentera/
    ├── sql/Toko_Buku_Lentera_ERD.sql
    ├── erd/
    │   ├── ERD_Toko_Buku_Lentera.drawio
    │   └── ERD_Toko_Buku_Lentera.png
    └── docs/Dokumentasi_Toko_Buku_Lentera.pdf
```

---

## Prasyarat dan Cara Import Umum

- XAMPP (MySQL/MariaDB) atau server MariaDB/MySQL lain.
- Opsional: DBeaver atau phpMyAdmin. File `.drawio` dibuka di [app.diagrams.net](https://app.diagrams.net).

**phpMyAdmin:** jalankan `sudo /opt/lampp/lampp start`, buka `http://localhost/phpmyadmin`, tab **Import**, pilih file `.sql`, klik **Go**.

**DBeaver:** buat koneksi MariaDB/MySQL (`localhost`, port `3306`, user `root`, password kosong), buka file `.sql`, lalu jalankan seluruh skrip dengan **Alt+X**.

**Terminal:**

```bash
/opt/lampp/bin/mysql -u root < path/ke/file.sql
```

Kedua skrip membuat database-nya sendiri dan aman dijalankan ulang (memakai `DROP TABLE IF EXISTS`).

Jika MySQL XAMPP gagal start karena port 3306 dipakai MySQL bawaan Ubuntu:

```bash
sudo systemctl stop mysql
sudo systemctl disable mysql
sudo /opt/lampp/lampp restart
```

---

## Proyek 1: LD-FOA Modul Operasional

**Logistics Delivery & Fulfillment Optimization Analytics (LD-FOA)**: database operasional gudang dan pemenuhan pesanan untuk latihan analisis data, pemodelan basis data, dan ERD. Data pelanggan sudah di-*masking* (`dim_customer_masked`).

| Komponen | Jumlah |
|---|---|
| Tabel | 17 (8 dimensi, 7 transaksi, 2 fakta) |
| Primary key | 17 |
| Foreign key | 28 |
| View analitik | 12 |
| Stored procedure | 2 |

Skrip: [`01_ld-foa_operasional/sql/Kel_4_db_ldfoa_operasional_xampp.sql`](01_ld-foa_operasional/sql/Kel_4_db_ldfoa_operasional_xampp.sql)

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

`hr_attendance_log` kosong karena skrip tidak memiliki data seed untuk tabel itu.

### Diagram ERD

![ERD Operasional](01_ld-foa_operasional/docs/ERD_Operasional_Landscape.svg)

PK = primary key, *FK* = foreign key (miring). Hijau = dimensi, biru = transaksi, oranye = fakta. Garis dengan dua batang di kedua ujung adalah relasi 1:1. `order_fulfillment_lifecycle` punya tiga FK ke `dim_employee` (picker, QC, packer), yaitu tiga peran dari tabel yang sama.

### Verifikasi setelah import

```sql
USE db_ldfoa_operasional;
SHOW TABLES;

SELECT COUNT(*) AS jumlah_fk
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'db_ldfoa_operasional'
  AND CONSTRAINT_TYPE = 'FOREIGN KEY';   -- harus 28
```

### View dan stored procedure

Deskripsi disusun dari nama objek. Baca definisinya di file SQL sebelum dipakai sebagai acuan analisis.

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

### Latihan: grain dan double counting

| Tabel | Grain |
|---|---|
| `orders` | 1 baris = 1 pesanan |
| `order_fulfillment_lifecycle` | 1 baris = log proses 1 pesanan (1:1 dengan `orders`) |
| `fact_order_fulfillment` | 1 baris = 1 pesanan |
| `cs_complaint_tickets` | 1 baris = 1 tiket komplain (kolom `order_id_ref` tidak UNIQUE) |

```sql
SELECT COUNT(*) AS jumlah_baris,
       COUNT(DISTINCT order_id_ref) AS jumlah_pesanan_unik
FROM cs_complaint_tickets;
```

Bila join ke tabel yang grain-nya lebih rinci, agregasi dulu ke `order_id` sebelum di-join, atau pakai `COUNT(DISTINCT ...)`.

---

## Proyek 2: ERD Toko Buku Lentera

Studi kasus individu Hari 5: merancang struktur data relasional untuk toko buku yang mencatat penjualan di toko langsung dan online. Rancangan dibatasi pada pelanggan, kategori buku, katalog buku, transaksi, dan rincian buku per transaksi. Stok, pembayaran terperinci, pengiriman, promosi, dan retur tidak termasuk.

Skrip: [`02_toko-buku-lentera/sql/Toko_Buku_Lentera_ERD.sql`](02_toko-buku-lentera/sql/Toko_Buku_Lentera_ERD.sql)

### Diagram ERD

![ERD Toko Buku Lentera](02_toko-buku-lentera/erd/ERD_Toko_Buku_Lentera.png)

File draw.io yang bisa diedit: [`ERD_Toko_Buku_Lentera.drawio`](02_toko-buku-lentera/erd/ERD_Toko_Buku_Lentera.drawio). Notasi crow's foot.

### Tabel, key, dan grain

| Tabel | PK | FK | Grain (1 baris = ...) |
|---|---|---|---|
| `kategori` | `kode_kategori` | - | 1 kategori buku |
| `buku` | `kode_buku` | `kode_kategori` | 1 jenis buku (judul) di katalog |
| `pelanggan` | `kode_pelanggan` | - | 1 pelanggan terdaftar |
| `transaksi` | `nomor_pesanan` | `kode_pelanggan` | 1 transaksi penjualan atas nama 1 pelanggan |
| `detail_transaksi` | (`nomor_pesanan`, `kode_buku`) | `nomor_pesanan`, `kode_buku` | 1 jenis buku dalam 1 transaksi |

### Relasi

| Relasi | Kardinalitas |
|---|---|
| kategori ke buku | 1 : N |
| pelanggan ke transaksi | 1 : N |
| transaksi ke detail_transaksi | 1 : N |
| buku ke detail_transaksi | 1 : N |
| transaksi dan buku | M : N, dipecah lewat `detail_transaksi` |

### Keputusan desain utama

- `detail_transaksi` memakai PK gabungan sehingga buku yang sama dalam satu transaksi hanya satu baris (3 eksemplar = `jumlah` 3).
- `harga_jual` disimpan per baris detail agar harga saat transaksi tetap tertelusur setelah `harga_katalog` berubah.
- Total transaksi tidak disimpan. Dihitung dari `jumlah * harga_jual`.
- Semua FK memakai `ON DELETE RESTRICT`.
- Daftar lengkap 12 asumsi dan alasannya ada di komentar file SQL dan di [dokumentasi PDF](02_toko-buku-lentera/docs/Dokumentasi_Toko_Buku_Lentera.pdf).

### Data contoh dan query uji

4 kategori, 8 buku, 5 pelanggan, 7 transaksi, 13 baris detail. Nama dan kontak pelanggan adalah rekaan. Contoh query nilai penjualan (hanya transaksi berstatus `Selesai`, asumsi yang perlu dikonfirmasi):

```sql
USE db_toko_buku_lentera;

SELECT SUM(d.jumlah * d.harga_jual) AS nilai_penjualan
FROM transaksi t
JOIN detail_transaksi d ON d.nomor_pesanan = t.nomor_pesanan
WHERE t.status_pesanan = 'Selesai'
  AND t.tanggal_waktu >= '2026-10-01' AND t.tanggal_waktu < '2026-10-09';
-- Hasil pada data contoh: 996000
```

Tiga query lain (buku terlaris, kategori tertinggi, riwayat pelanggan) ada di bagian akhir file SQL dan di PDF.

### Uji constraint

| Coba | Hasil yang diharapkan |
|---|---|
| Menambah baris kedua untuk buku yang sama di transaksi yang sama | Ditolak oleh PK gabungan |
| Menghapus pelanggan yang sudah punya transaksi | Ditolak oleh FK (`RESTRICT`) |
| Mengisi `jumlah` dengan 0 | Ditolak oleh `CHECK` (MariaDB 10.2+ atau MySQL 8.0.16+) |

---

## Catatan dan Keterbatasan

- Skrip SQL kedua proyek sudah diperiksa sintaksnya dan strukturnya, tetapi uji akhir terjadi saat import di XAMPP/MariaDB.
- Deskripsi view dan stored procedure di Proyek 1 disusun dari nama dan komentarnya, bukan dari pembacaan seluruh query.
- Judul dan penulis buku di Proyek 2 berasal dari karya penulis Indonesia, tetapi disusun tanpa akses ke database katalog. Harga hanya angka contoh. Periksa kebenarannya sebelum dipakai di luar latihan.
- Tabel BRD dari database LD-FOA asli tidak disertakan dalam repositori ini.

---

## Penulis dan Lisensi

**Penulis:** Ibnu Nugraha Nusaputra (Proyek 2 dan penyusun repositori)

**Proyek 1 (Kelompok 4):**

| Nama | Peran |
|---|---|
| _isi nama anggota_ | _isi peran_ |

**Lisensi:** _pilih lisensi, misalnya MIT, atau hapus bagian ini_
