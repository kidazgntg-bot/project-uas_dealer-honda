-- ============================================================
-- Basis data: dealer_honda (Sistem Informasi Dealer Motor Honda)
-- Impor melalui phpMyAdmin atau: mysql -u root < dealer_honda.sql
-- Akun awal (admin, sales, owner) memakai kata sandi yang tertulis pada README.md.
-- Segera ganti kata sandi setelah login pertama.
-- ============================================================
CREATE DATABASE IF NOT EXISTS `dealer_honda` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `dealer_honda`;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `detail_servis`;
DROP TABLE IF EXISTS `servis`;
DROP TABLE IF EXISTS `penjualan`;
DROP TABLE IF EXISTS `mekanik`;
DROP TABLE IF EXISTS `sparepart`;
DROP TABLE IF EXISTS `motor`;
DROP TABLE IF EXISTS `pelanggan`;
DROP TABLE IF EXISTS `users`;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE IF NOT EXISTS `users` (
  `id` INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(50) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `role` ENUM('admin','sales','owner') NOT NULL DEFAULT 'sales',
  `created_at` DATETIME NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_username` (`username`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `pelanggan` (
  `id` INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama` VARCHAR(100) NOT NULL,
  `telepon` VARCHAR(20) NOT NULL,
  `alamat` TEXT NULL,
  `created_at` DATETIME NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `motor` (
  `id` INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode_motor` VARCHAR(30) NOT NULL,
  `model` VARCHAR(100) NOT NULL,
  `tipe` ENUM('matic','bebek','sport') NOT NULL DEFAULT 'matic',
  `warna` VARCHAR(40) NOT NULL,
  `harga` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `stok` INT(11) NOT NULL DEFAULT 0,
  `created_at` DATETIME NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_motor_kode` (`kode_motor`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `sparepart` (
  `id` INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode_sparepart` VARCHAR(30) NOT NULL,
  `nama_sparepart` VARCHAR(100) NOT NULL,
  `kategori` ENUM('oli','filter','rem','transmisi','kelistrikan','ban','lainnya') NOT NULL DEFAULT 'lainnya',
  `satuan` VARCHAR(20) NOT NULL DEFAULT 'pcs',
  `stok` INT(11) NOT NULL DEFAULT 0,
  `harga_beli` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `harga_jual` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `created_at` DATETIME NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sparepart_kode` (`kode_sparepart`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mekanik` (
  `id` INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama` VARCHAR(100) NOT NULL,
  `telepon` VARCHAR(20) NOT NULL,
  `spesialisasi` VARCHAR(100) NOT NULL,
  `status` ENUM('tersedia','sibuk') NOT NULL DEFAULT 'tersedia',
  `created_at` DATETIME NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `penjualan` (
  `id` INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `no_faktur` VARCHAR(30) NOT NULL,
  `pelanggan_id` INT(11) UNSIGNED NOT NULL,
  `motor_id` INT(11) UNSIGNED NOT NULL,
  `user_id` INT(11) UNSIGNED NULL,
  `metode` ENUM('tunai','kredit') NOT NULL DEFAULT 'tunai',
  `harga` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `uang_muka` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `tenor` INT(11) NOT NULL DEFAULT 0,
  `bunga_persen` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `cicilan` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `total_bayar` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `status` ENUM('lunas','kredit') NOT NULL DEFAULT 'lunas',
  `created_at` DATETIME NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_penjualan_faktur` (`no_faktur`),
  KEY `idx_penjualan_pelanggan` (`pelanggan_id`),
  KEY `idx_penjualan_motor` (`motor_id`),
  CONSTRAINT `fk_penjualan_pelanggan`
    FOREIGN KEY (`pelanggan_id`)
    REFERENCES `pelanggan` (`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_penjualan_motor`
    FOREIGN KEY (`motor_id`)
    REFERENCES `motor` (`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_penjualan_user`
    FOREIGN KEY (`user_id`)
    REFERENCES `users` (`id`)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `servis` (
  `id` INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode_servis` VARCHAR(30) NOT NULL,
  `pelanggan_id` INT(11) UNSIGNED NOT NULL,
  `mekanik_id` INT(11) UNSIGNED NOT NULL,
  `plat_nomor` VARCHAR(15) NOT NULL,
  `model_motor` VARCHAR(60) NOT NULL,
  `jenis` ENUM('berkala','ringan','berat') NOT NULL DEFAULT 'berkala',
  `keluhan` TEXT NOT NULL,
  `biaya_jasa` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `total_sparepart` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `total_biaya` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `status` ENUM('proses','selesai') NOT NULL DEFAULT 'proses',
  `status_bayar` ENUM('belum','lunas') NOT NULL DEFAULT 'belum',
  `metode_bayar` ENUM('cash','qris','debit') NULL,
  `jumlah_bayar` DECIMAL(12,2) NULL,
  `kembalian` DECIMAL(12,2) NULL,
  `dibayar_pada` DATETIME NULL,
  `created_at` DATETIME NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_servis_kode` (`kode_servis`),
  KEY `idx_servis_pelanggan` (`pelanggan_id`),
  KEY `idx_servis_mekanik` (`mekanik_id`),
  CONSTRAINT `fk_servis_pelanggan`
    FOREIGN KEY (`pelanggan_id`)
    REFERENCES `pelanggan` (`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_servis_mekanik`
    FOREIGN KEY (`mekanik_id`)
    REFERENCES `mekanik` (`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `detail_servis` (
  `id` INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `servis_id` INT(11) UNSIGNED NOT NULL,
  `sparepart_id` INT(11) UNSIGNED NOT NULL,
  `jumlah` INT(11) NOT NULL DEFAULT 1,
  `harga_satuan` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `subtotal` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_detail_servis` (`servis_id`),
  KEY `idx_detail_sparepart` (`sparepart_id`),
  CONSTRAINT `fk_detail_servis`
    FOREIGN KEY (`servis_id`)
    REFERENCES `servis` (`id`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_detail_sparepart`
    FOREIGN KEY (`sparepart_id`)
    REFERENCES `sparepart` (`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Data awal
-- ------------------------------------------------------------
INSERT INTO `users` (`id`,`username`,`email`,`password`,`role`,`created_at`,`updated_at`) VALUES
(1,'admin','admin@cenderawasihmotor.test','$2y$10$8SIhWiJudrXkxxxCIKKSXed8O656uyThhHF1hKOx.gYaAKSjbif/6','admin',NOW(),NOW()),
(2,'sales','sales@cenderawasihmotor.test','$2y$10$8SIhWiJudrXkxxxCIKKSXed8O656uyThhHF1hKOx.gYaAKSjbif/6','sales',NOW(),NOW()),
(3,'owner','owner@cenderawasihmotor.test','$2y$10$8SIhWiJudrXkxxxCIKKSXed8O656uyThhHF1hKOx.gYaAKSjbif/6','owner',NOW(),NOW());

INSERT INTO `pelanggan` (`id`,`nama`,`telepon`,`alamat`,`created_at`,`updated_at`) VALUES
(1,'Andi Pratama','081311110001','Jl. Raya Abepura No. 12, Jayapura',NOW(),NOW()),
(2,'Siti Rahma','081311110002','Jl. Percetakan No. 5, Jayapura',NOW(),NOW()),
(3,'Yohanes Wally','081311110003','Jl. Sentani Kota No. 21, Jayapura',NOW(),NOW()),
(4,'Maria Kogoya','081311110004','Jl. Waena Indah No. 7, Jayapura',NOW(),NOW()),
(5,'Budi Hartono','081311110005','Perumahan Kotaraja Blok C-9, Jayapura',NOW(),NOW()),
(6,'Dewi Lestari','081311110006','Jl. Ahmad Yani No. 30, Jayapura',NOW(),NOW());

INSERT INTO `motor` (`id`,`kode_motor`,`model`,`tipe`,`warna`,`harga`,`stok`,`created_at`,`updated_at`) VALUES
(1,'MTR-001','Honda BeAT Deluxe','matic','Hitam Doff',19250000,8,NOW(),NOW()),
(2,'MTR-002','Honda Genio','matic','Putih',20500000,6,NOW(),NOW()),
(3,'MTR-003','Honda Scoopy Stylish','matic','Merah',23500000,4,NOW(),NOW()),
(4,'MTR-004','Honda Vario 125','matic','Hitam',23000000,7,NOW(),NOW()),
(5,'MTR-005','Honda Vario 160','matic','Abu-abu',27500000,5,NOW(),NOW()),
(6,'MTR-006','Honda PCX160','matic','Putih',33000000,3,NOW(),NOW()),
(7,'MTR-007','Honda Revo X','bebek','Merah',18000000,6,NOW(),NOW()),
(8,'MTR-008','Honda Supra X 125','bebek','Hitam',20000000,5,NOW(),NOW()),
(9,'MTR-009','Honda CRF150L','sport','Merah',36000000,2,NOW(),NOW()),
(10,'MTR-010','Honda CBR150R','sport','Merah Hitam',40000000,2,NOW(),NOW());

INSERT INTO `sparepart` (`id`,`kode_sparepart`,`nama_sparepart`,`kategori`,`satuan`,`stok`,`harga_beli`,`harga_jual`,`created_at`,`updated_at`) VALUES
(1,'SP-001','Oli Mesin MPX2 0.8 L','oli','botol',39,42000,55000,NOW(),NOW()),
(2,'SP-002','Oli Mesin MPX1 0.8 L','oli','botol',35,36000,48000,NOW(),NOW()),
(3,'SP-003','Filter Udara Matic','filter','pcs',17,45000,65000,NOW(),NOW()),
(4,'SP-004','Kampas Rem Depan Matic','rem','set',13,60000,85000,NOW(),NOW()),
(5,'SP-005','Kampas Rem Belakang Matic','rem','set',12,50000,72000,NOW(),NOW()),
(6,'SP-006','Busi Standar Honda','kelistrikan','pcs',29,22000,35000,NOW(),NOW()),
(7,'SP-007','V-Belt Set Matic 125','transmisi','set',6,180000,250000,NOW(),NOW()),
(8,'SP-008','Roller Set Matic','transmisi','set',15,90000,130000,NOW(),NOW()),
(9,'SP-009','Aki Kering GTZ5S','kelistrikan','pcs',11,190000,260000,NOW(),NOW()),
(10,'SP-010','Rantai dan Gir Set Bebek','transmisi','set',12,140000,195000,NOW(),NOW()),
(11,'SP-011','Lampu Depan LED','kelistrikan','pcs',16,70000,99000,NOW(),NOW()),
(12,'SP-012','Ban Luar 80/90-14','ban','pcs',20,150000,210000,NOW(),NOW());

INSERT INTO `mekanik` (`id`,`nama`,`telepon`,`spesialisasi`,`status`,`created_at`,`updated_at`) VALUES
(1,'Rudi Hermawan','081322220001','Servis berkala dan tune up','tersedia',NOW(),NOW()),
(2,'Agus Salim','081322220002','Sistem rem dan kaki-kaki','tersedia',NOW(),NOW()),
(3,'Frans Mote','081322220003','Mesin dan transmisi matic','sibuk',NOW(),NOW()),
(4,'Hasan Basri','081322220004','Kelistrikan dan injeksi','tersedia',NOW(),NOW());

INSERT INTO `penjualan` (`id`,`no_faktur`,`pelanggan_id`,`motor_id`,`user_id`,`metode`,`harga`,`uang_muka`,`tenor`,`bunga_persen`,`cicilan`,`total_bayar`,`status`,`created_at`,`updated_at`) VALUES
(1,CONCAT('FJ-', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'), '01'),4,4,2,'tunai',23000000,0,0,0,0,23000000,'lunas',NOW(),NOW()),
(2,CONCAT('FJ-', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'), '02'),5,3,2,'kredit',23500000,5000000,24,9,910000,26840000,'kredit',NOW(),NOW());

INSERT INTO `servis` (`id`,`kode_servis`,`pelanggan_id`,`mekanik_id`,`plat_nomor`,`model_motor`,`jenis`,`keluhan`,`biaya_jasa`,`total_sparepart`,`total_biaya`,`status`,`status_bayar`,`metode_bayar`,`jumlah_bayar`,`kembalian`,`dibayar_pada`,`created_at`,`updated_at`) VALUES
(1,CONCAT('SRV-', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'), '01'),1,1,'PA 1234 AB','Honda Vario 125','berkala','Servis berkala 4.000 km',50000,55000,105000,'selesai','lunas','cash',150000,45000,NOW(),NOW(),NOW()),
(2,CONCAT('SRV-', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'), '02'),2,2,'PA 5678 CD','Honda BeAT','ringan','Rem depan kurang pakem',40000,85000,125000,'selesai','belum',NULL,NULL,NULL,NULL,NOW(),NOW()),
(3,CONCAT('SRV-', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'), '03'),3,3,'PA 9012 EF','Honda Scoopy','berat','Mesin brebet dan tarikan terasa berat',150000,100000,250000,'proses','belum',NULL,NULL,NULL,NULL,NOW(),NOW());

INSERT INTO `detail_servis` (`id`,`servis_id`,`sparepart_id`,`jumlah`,`harga_satuan`,`subtotal`) VALUES
(1,1,1,1,55000,55000),
(2,2,4,1,85000,85000),
(3,3,6,1,35000,35000),
(4,3,3,1,65000,65000);
