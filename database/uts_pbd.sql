-- ============================================================
-- UTS PEMROGRAMAN BASIS DATA
-- Database: uts_pbd
-- DBMS: MySQL
-- ============================================================

CREATE DATABASE IF NOT EXISTS uts_pbd;
USE uts_pbd;


-- ============================================================
-- FUNCTION: Hitung Harga Jual (Harga Dasar + Margin)
-- ============================================================
DELIMITER $$
CREATE FUNCTION fn_hitung_harga_jual(
    p_idbarang INT,
    p_idmargin INT
) RETURNS DOUBLE
DETERMINISTIC
BEGIN
    DECLARE harga_dasar DOUBLE;
    DECLARE persen_margin DOUBLE;
    DECLARE harga_jual DOUBLE;

    SELECT harga INTO harga_dasar FROM barang WHERE idbarang = p_idbarang;
    SELECT persen INTO persen_margin FROM margin_penjualan WHERE idmargin_penjualan = p_idmargin;

    SET harga_jual = harga_dasar + (harga_dasar * persen_margin / 100);

    RETURN harga_jual;
END $$
DELIMITER ;


-- ============================================================
-- TABEL MASTER / NON-TRANSAKSI
-- ============================================================

-- 1. Tabel role
CREATE TABLE `role` (
    idrole INT AUTO_INCREMENT PRIMARY KEY,
    nama_role VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- 2. Tabel user
CREATE TABLE `user` (
    iduser INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    idrole INT NOT NULL,
    CONSTRAINT fk_user_role FOREIGN KEY (idrole) REFERENCES `role`(idrole)
) ENGINE=InnoDB;

-- 3. Tabel satuan
CREATE TABLE `satuan` (
    idsatuan INT AUTO_INCREMENT PRIMARY KEY,
    nama_satuan VARCHAR(50) NOT NULL,
    status TINYINT NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- 4. Tabel vendor
CREATE TABLE `vendor` (
    idvendor INT AUTO_INCREMENT PRIMARY KEY,
    nama_vendor VARCHAR(100) NOT NULL,
    badan_hukum VARCHAR(100) NOT NULL,
    status TINYINT NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- 5. Tabel barang
CREATE TABLE `barang` (
    idbarang INT AUTO_INCREMENT PRIMARY KEY,
    jenis VARCHAR(50) NOT NULL,
    nama VARCHAR(100) NOT NULL,
    idsatuan INT NOT NULL,
    status TINYINT NOT NULL DEFAULT 1,
    harga DOUBLE NOT NULL DEFAULT 0,
    CONSTRAINT fk_barang_satuan FOREIGN KEY (idsatuan) REFERENCES `satuan`(idsatuan)
) ENGINE=InnoDB;

-- 6. Tabel margin_penjualan
CREATE TABLE `margin_penjualan` (
    idmargin_penjualan INT AUTO_INCREMENT PRIMARY KEY,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    persen DOUBLE NOT NULL,
    status TINYINT NOT NULL DEFAULT 1,
    iduser INT NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_margin_user FOREIGN KEY (iduser) REFERENCES `user`(iduser)
) ENGINE=InnoDB;

-- ============================================================
-- TABEL TRANSAKSI
-- ============================================================

-- 7. Tabel pengadaan
CREATE TABLE `pengadaan` (
    idpengadaan BIGINT AUTO_INCREMENT PRIMARY KEY,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT',
    iduser INT NOT NULL,
    idvendor INT NOT NULL,
    subtotal DOUBLE NOT NULL DEFAULT 0,
    ppn DOUBLE NOT NULL DEFAULT 0,
    total_nilai DOUBLE NOT NULL DEFAULT 0,
    CONSTRAINT fk_pengadaan_user FOREIGN KEY (iduser) REFERENCES `user`(iduser),
    CONSTRAINT fk_pengadaan_vendor FOREIGN KEY (idvendor) REFERENCES `vendor`(idvendor)
) ENGINE=InnoDB;

-- 8. Tabel detail_pengadaan
CREATE TABLE `detail_pengadaan` (
    iddetail_pengadaan BIGINT AUTO_INCREMENT PRIMARY KEY,
    harga_satuan DOUBLE NOT NULL DEFAULT 0,
    jumlah INT NOT NULL DEFAULT 0,
    sub_total DOUBLE NOT NULL DEFAULT 0,
    idbarang INT NOT NULL,
    idpengadaan BIGINT NOT NULL,
    CONSTRAINT fk_dp_barang FOREIGN KEY (idbarang) REFERENCES `barang`(idbarang),
    CONSTRAINT fk_dp_pengadaan FOREIGN KEY (idpengadaan) REFERENCES `pengadaan`(idpengadaan)
) ENGINE=InnoDB;

-- 9. Tabel penerimaan
CREATE TABLE `penerimaan` (
    idpenerimaan BIGINT AUTO_INCREMENT PRIMARY KEY,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT',
    iduser INT NOT NULL,
    idvendor INT NOT NULL,
    subtotal DOUBLE NOT NULL DEFAULT 0,
    ppn DOUBLE NOT NULL DEFAULT 0,
    total_nilai DOUBLE NOT NULL DEFAULT 0,
    idpengadaan BIGINT NOT NULL,
    CONSTRAINT fk_penerimaan_user FOREIGN KEY (iduser) REFERENCES `user`(iduser),
    CONSTRAINT fk_penerimaan_vendor FOREIGN KEY (idvendor) REFERENCES `vendor`(idvendor),
    CONSTRAINT fk_penerimaan_pengadaan FOREIGN KEY (idpengadaan) REFERENCES `pengadaan`(idpengadaan)
) ENGINE=InnoDB;

-- 10. Tabel detail_penerimaan
CREATE TABLE `detail_penerimaan` (
    iddetail_penerimaan BIGINT AUTO_INCREMENT PRIMARY KEY,
    harga_satuan DOUBLE NOT NULL DEFAULT 0,
    jumlah INT NOT NULL DEFAULT 0,
    sub_total DOUBLE NOT NULL DEFAULT 0,
    barang_satuan VARCHAR(50),
    jumlah_terima INT NOT NULL DEFAULT 0,
    harga_keluar_terima DOUBLE NOT NULL DEFAULT 0,
    sub_total_terima DOUBLE NOT NULL DEFAULT 0,
    idbarang INT NOT NULL,
    idpenerimaan BIGINT NOT NULL,
    CONSTRAINT fk_dpen_barang FOREIGN KEY (idbarang) REFERENCES `barang`(idbarang),
    CONSTRAINT fk_dpen_penerimaan FOREIGN KEY (idpenerimaan) REFERENCES `penerimaan`(idpenerimaan)
) ENGINE=InnoDB;

-- 11. Tabel retur
CREATE TABLE `retur` (
    idretur BIGINT AUTO_INCREMENT PRIMARY KEY,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    idpenerimaan BIGINT NOT NULL,
    iduser INT NOT NULL,
    CONSTRAINT fk_retur_penerimaan FOREIGN KEY (idpenerimaan) REFERENCES `penerimaan`(idpenerimaan),
    CONSTRAINT fk_retur_user FOREIGN KEY (iduser) REFERENCES `user`(iduser)
) ENGINE=InnoDB;

-- 12. Tabel detail_retur
CREATE TABLE `detail_retur` (
    iddetail_retur BIGINT AUTO_INCREMENT PRIMARY KEY,
    jumlah INT NOT NULL DEFAULT 0,
    alasan TEXT,
    idretur BIGINT NOT NULL,
    iddetail_penerimaan BIGINT NOT NULL,
    CONSTRAINT fk_dr_retur FOREIGN KEY (idretur) REFERENCES `retur`(idretur),
    CONSTRAINT fk_dr_dpen FOREIGN KEY (iddetail_penerimaan) REFERENCES `detail_penerimaan`(iddetail_penerimaan)
) ENGINE=InnoDB;

-- 13. Tabel penjualan
CREATE TABLE `penjualan` (
    idpenjualan BIGINT AUTO_INCREMENT PRIMARY KEY,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    subtotal DOUBLE NOT NULL DEFAULT 0,
    ppn DOUBLE NOT NULL DEFAULT 0,
    total_nilai DOUBLE NOT NULL DEFAULT 0,
    iduser INT NOT NULL,
    idmargin_penjualan INT NOT NULL,
    CONSTRAINT fk_penjualan_user FOREIGN KEY (iduser) REFERENCES `user`(iduser),
    CONSTRAINT fk_penjualan_margin FOREIGN KEY (idmargin_penjualan) REFERENCES `margin_penjualan`(idmargin_penjualan)
) ENGINE=InnoDB;

-- 14. Tabel detail_penjualan
CREATE TABLE `detail_penjualan` (
    iddetail_penjualan BIGINT AUTO_INCREMENT PRIMARY KEY,
    harga_satuan DOUBLE NOT NULL DEFAULT 0,
    jumlah INT NOT NULL DEFAULT 0,
    sub_total DOUBLE NOT NULL DEFAULT 0,
    idpenjualan BIGINT NOT NULL,
    idbarang INT NOT NULL,
    CONSTRAINT fk_dpj_penjualan FOREIGN KEY (idpenjualan) REFERENCES `penjualan`(idpenjualan),
    CONSTRAINT fk_dpj_barang FOREIGN KEY (idbarang) REFERENCES `barang`(idbarang)
) ENGINE=InnoDB;

-- 15. Tabel kartu_stok
CREATE TABLE `kartu_stok` (
    idkartu_stok BIGINT AUTO_INCREMENT PRIMARY KEY,
    jenis_transaksi VARCHAR(50) NOT NULL,
    masuk INT NOT NULL DEFAULT 0,
    keluar INT NOT NULL DEFAULT 0,
    stock INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    idbarang INT NOT NULL,
    idtransaksi BIGINT NOT NULL,
    CONSTRAINT fk_ks_barang FOREIGN KEY (idbarang) REFERENCES `barang`(idbarang)
) ENGINE=InnoDB;


-- ============================================================
-- STORED PROCEDURE: Tambah Barang (contoh use case)
-- ============================================================
DELIMITER $$
CREATE PROCEDURE sp_tambah_barang(
    IN p_nama VARCHAR(100),
    IN p_jenis VARCHAR(50),
    IN p_idsatuan INT,
    IN p_harga DOUBLE
)
BEGIN
    INSERT INTO barang (jenis, nama, idsatuan, status, harga)
    VALUES (p_jenis, p_nama, p_idsatuan, 1, p_harga);
END $$
DELIMITER ;


-- VIEW: data master untuk halaman index aplikasi
CREATE OR REPLACE VIEW view_role AS
SELECT r.idrole, r.nama_role, COUNT(u.iduser) AS total_user
FROM `role` r
LEFT JOIN `user` u ON u.idrole = r.idrole
GROUP BY r.idrole, r.nama_role;

CREATE OR REPLACE VIEW view_user_role AS
SELECT u.iduser, u.username, r.nama_role
FROM `user` u
JOIN `role` r ON u.idrole = r.idrole;

CREATE OR REPLACE VIEW view_satuan AS
SELECT idsatuan, nama_satuan, status
FROM `satuan`;

CREATE OR REPLACE VIEW view_vendor AS
SELECT idvendor, nama_vendor, badan_hukum, status
FROM `vendor`;

CREATE OR REPLACE VIEW view_barang_satuan AS
SELECT b.idbarang, b.jenis, b.nama, s.nama_satuan, b.harga, b.status
FROM `barang` b
JOIN `satuan` s ON b.idsatuan = s.idsatuan;

CREATE OR REPLACE VIEW view_margin_penjualan AS
SELECT m.idmargin_penjualan, m.persen, m.status, m.iduser,
       m.created_at, m.updated_at, u.username
FROM `margin_penjualan` m
LEFT JOIN `user` u ON u.iduser = m.iduser;

CREATE OR REPLACE VIEW view_vendor_aktif AS
SELECT * FROM `vendor` WHERE status = 1;


-- DML 1. Tabel role
INSERT INTO `role` (nama_role) VALUES
('Admin'),
('Kasir'),
('Gudang'),
('Manajer'),
('Apoteker'),
('Supervisor');

-- DML 2. Tabel user
INSERT INTO `user` (username, password, idrole) VALUES
('admin01', SHA2('admin123', 256), 1),
('kasir01', SHA2('kasir123', 256), 2),
('gudang01', SHA2('gudang123', 256), 3),
('manajer01', SHA2('manajer123', 256), 4),
('apoteker01', SHA2('apoteker123', 256), 5),
('supervisor01', SHA2('supervisor123', 256), 6);

-- DML 3. Tabel satuan
INSERT INTO `satuan` (nama_satuan, status) VALUES
('Pcs', 1),
('Box', 1),
('Strip', 1),
('Botol', 1),
('Tube', 1),
('Sachet', 1),
('Tablet', 1);

-- DML 4. Tabel vendor
INSERT INTO `vendor` (nama_vendor, badan_hukum, status) VALUES
('PT Kimia Farma Tbk', 'PT', 1),
('PT Kalbe Farma Tbk', 'PT', 1),
('CV Sumber Sehat', 'CV', 1),
('PT Sanbe Farma', 'PT', 1),
('PT Dexa Medica', 'PT', 1),
('PT Indofarma Tbk', 'PT', 1);

-- DML 5. Tabel barang
INSERT INTO `barang` (jenis, nama, idsatuan, status, harga) VALUES
('Obat Bebas', 'Paracetamol 500mg', 3, 1, 5000),
('Obat Bebas', 'Amoxicillin 500mg', 3, 1, 8500),
('Obat Bebas Terbatas', 'Ibuprofen 400mg', 3, 1, 7500),
('Obat Keras', 'Dexamethasone 0.5mg', 3, 1, 12000),
('Alat Kesehatan', 'Masker Medis 3Ply', 2, 1, 35000),
('Obat Bebas', 'Antangin Cair', 6, 1, 3000),
('Obat Bebas', 'Promag Tablet', 3, 1, 4500),
('Alat Kesehatan', 'Thermometer Digital', 1, 1, 75000),
('Obat Bebas Terbatas', 'Omeprazole 20mg', 3, 1, 15000),
('Vitamin', 'Vitamin C 1000mg', 7, 1, 12000);

-- DML 6. Tabel margin_penjualan
INSERT INTO `margin_penjualan` (persen, status, iduser) VALUES
(10, 1, 1),
(20, 1, 1),
(5, 1, 1),
(15, 1, 1),
(25, 1, 1),
(30, 1, 1);


-- ============================================================
-- TRIGGER: Update Kartu Stok Otomatis saat Barang Diterima
-- ============================================================
DELIMITER $$
CREATE TRIGGER trg_kartu_stok
AFTER INSERT ON detail_penerimaan
FOR EACH ROW
BEGIN
    DECLARE stok_sebelumnya INT DEFAULT 0;

    SELECT COALESCE(SUM(masuk - keluar), 0)
      INTO stok_sebelumnya
      FROM kartu_stok
     WHERE idbarang = NEW.idbarang;

    INSERT INTO kartu_stok (jenis_transaksi, masuk, keluar, stock, idbarang, idtransaksi)
    VALUES (
        'PENERIMAAN',
        NEW.jumlah_terima,
        0,
        stok_sebelumnya + NEW.jumlah_terima,
        NEW.idbarang,
        NEW.idpenerimaan
    );
END $$
DELIMITER ;

