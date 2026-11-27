-- ============================================================================
-- SKEMA DATABASE LENGKAP (OPSIONAL UNTUK PENGEMBANGAN LANJUTAN MAMYUKK)
-- Catatan: Untuk penilaian dosen yang mewajibkan "1 database, 1 tabel = 3 kolom",
-- gunakan file `database_3_kolom.sql`.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `db_mamyukk_kuliner`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `db_mamyukk_kuliner`;

CREATE TABLE IF NOT EXISTS `warungs` (
  `id` VARCHAR(32) NOT NULL,
  `name` VARCHAR(120) NOT NULL,
  `address` VARCHAR(220) NOT NULL,
  `latitude` DECIMAL(10, 7) NOT NULL DEFAULT -7.4249000,
  `longitude` DECIMAL(10, 7) NOT NULL DEFAULT 109.2396000,
  `category` VARCHAR(40) NOT NULL DEFAULT 'bakso',
  `price_min` INT(11) NOT NULL DEFAULT 10000,
  `price_max` INT(11) NOT NULL DEFAULT 18000,
  `description` TEXT NOT NULL,
  `image_url` VARCHAR(255) NOT NULL DEFAULT 'assets/images/food_bakso.jpg',
  `open_time` VARCHAR(10) NOT NULL DEFAULT '09:00',
  `close_time` VARCHAR(10) NOT NULL DEFAULT '21:00',
  `rating` DECIMAL(3, 2) NOT NULL DEFAULT 4.50,
  `review_count` INT(11) NOT NULL DEFAULT 0,
  `student_friendly` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
