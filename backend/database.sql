-- ============================================================================
-- KETENTUAN PROJEK DOSEN:
-- 1. Buat program database tampil data
-- 2. 1 Database (db_mamyukk_kuliner — unik untuk kelompok Mamyukk)
-- 3. 1 Table = 3 Kolom (id_warung, nama_warung, detail_kuliner)
-- 4. Database di XAMPP / Hosting Hokas
-- 5. Judul di tampilan disesuaikan dengan judul database (db_mamyukk_kuliner)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `db_mamyukk_kuliner`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `db_mamyukk_kuliner`;

DROP TABLE IF EXISTS `tabel_kuliner_mamyukk`;

-- 1 TABEL DENGAN TEPAT 3 KOLOM SESUAI KETENTUAN DOSEN:
-- Kolom 1: id_warung      (Primary Key)
-- Kolom 2: nama_warung    (Nama Warung & Kategori)
-- Kolom 3: detail_kuliner (Harga | Jam Buka | Alamat Purwokerto)
CREATE TABLE `tabel_kuliner_mamyukk` (
  `id_warung` INT(11) NOT NULL AUTO_INCREMENT,
  `nama_warung` VARCHAR(120) NOT NULL,
  `detail_kuliner` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id_warung`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data awal warung kuliner Mamyukk (termasuk warung siang & Mode Begadang 21:00-04:00)
INSERT INTO `tabel_kuliner_mamyukk` (`id_warung`, `nama_warung`, `detail_kuliner`) VALUES
(1, 'Bakso Pak Kumis (Bakso)', 'Rp 10.000 - Rp 18.000 | Buka 09.00 - 21.00 | Jl. Overste Isdiman No. 12, Purwokerto'),
(2, 'Mie Ayam Pak Gendut (Mie Ayam)', 'Rp 8.000 - Rp 14.000 | Buka 10.00 - 22.00 (Begadang) | Jl. Karangwangkal Raya No. 8, Purwokerto'),
(3, 'Nasi Goreng Mas Rohim (Nasi Goreng)', 'Rp 12.000 - Rp 20.000 | Buka 17.00 - 02.00 (Begadang) | Jl. HR Bunyamin No. 88, Purwokerto'),
(4, 'Ayam Geprek Bu Tini (Ayam Geprek)', 'Rp 10.000 - Rp 16.000 | Buka 09.00 - 21.30 (Begadang) | Jl. Mayjen Sungkono No. 45, Purwokerto'),
(5, 'Sate Ayam Pak Trimo (Sate)', 'Rp 15.000 - Rp 25.000 | Buka 16.00 - 23.00 (Begadang) | Jl. Ragasemangsang No. 3, Purwokerto'),
(6, 'Soto Ayam Bu Yem (Soto)', 'Rp 9.000 - Rp 15.000 | Buka 06.00 - 13.00 | Jl. Kauman No. 7, Purwokerto'),
(7, 'Warteg Barokah Sejahtera (Rumahan)', 'Rp 7.000 - Rp 12.000 | Buka 07.00 - 22.00 (Begadang) | Jl. Gunung Muria No. 21, Purwokerto'),
(8, 'Tempe Mendoan Bu Narti (Jajanan)', 'Rp 2.000 - Rp 8.000 | Buka 14.00 - 20.00 | Jl. Pahlawan No. 5, Purwokerto'),
(9, 'Es Teh Jumbo Pak Slamet (Minuman)', 'Rp 3.000 - Rp 8.000 | Buka 09.00 - 21.00 | Jl. Jend. Sudirman No. 102, Purwokerto'),
(10, 'Sate Taichan Muda (Sate)', 'Rp 12.000 - Rp 19.000 | Buka 17.00 - 23.30 (Begadang) | Jl. Gerilya No. 27, Purwokerto'),
(11, 'Nasi Ayam Kremes Mbak Rani (Ayam Geprek)', 'Rp 13.000 - Rp 22.000 | Buka 10.00 - 21.00 | Jl. Prof. Dr. Soepomo No. 61, Purwokerto'),
(12, 'Kedai Kopi Kosan (Minuman & Nugas)', 'Rp 6.000 - Rp 15.000 | Buka 10.00 - 23.00 (Begadang) | Jl. Kampus No. 14, Purwokerto');
