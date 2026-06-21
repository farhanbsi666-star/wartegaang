-- Database struktur dan data untuk Simple REST API (Kategori & Produk)

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

--
-- Database: `warteg_db`
--
CREATE DATABASE IF NOT EXISTS `warteg_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `warteg_db`;

-- --------------------------------------------------------

--
-- Struktur dari tabel `kategori`
--

CREATE TABLE `kategori` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `nama_kategori` varchar(100) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `kategori`
--

INSERT INTO `kategori` (`id`, `nama_kategori`) VALUES
(1, 'Nasi & Lauk'),
(2, 'Sayuran'),
(3, 'Gorengan'),
(4, 'Minuman');

-- --------------------------------------------------------

--
-- Struktur dari tabel `produk`
--

CREATE TABLE `produk` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `kode_barang` varchar(50) DEFAULT NULL,
  `nama_produk` varchar(200) NOT NULL,
  `harga` decimal(10,2) NOT NULL,
  `stok` int(11) NOT NULL DEFAULT 0,
  `deskripsi` text DEFAULT NULL,
  `kategori_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `kategori_id` (`kategori_id`),
  CONSTRAINT `produk_ibfk_1` FOREIGN KEY (`kategori_id`) REFERENCES `kategori` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `produk`
--

INSERT INTO `produk` (`id`, `kode_barang`, `nama_produk`, `harga`, `stok`, `deskripsi`, `kategori_id`, `created_at`) VALUES
(1, 'MENU-1', 'Ayam Goreng Serundeng', 15000.00, 50, 'Ayam goreng dengan bumbu serundeng gurih', 1, current_timestamp()),
(2, 'MENU-2', 'Sayur Sop', 5000.00, 30, 'Sop sayuran segar dengan kaldu sapi', 2, current_timestamp()),
(3, 'MENU-3', 'Es Teh Manis', 4000.00, 100, 'Es teh manis segar pelepas dahaga', 4, current_timestamp());

-- --------------------------------------------------------

--
-- Struktur dari tabel `bahan_baku`
--

CREATE TABLE `bahan_baku` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `nama_bahan` varchar(200) NOT NULL,
  `stok` decimal(10,2) NOT NULL DEFAULT 0,
  `satuan` varchar(50) NOT NULL DEFAULT 'kg',
  `harga_beli` decimal(12,2) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `bahan_baku`
--

INSERT INTO `bahan_baku` (`id`, `nama_bahan`, `stok`, `satuan`, `harga_beli`) VALUES
(1, 'Beras', 50.00, 'kg', 12000.00),
(2, 'Ayam Potong', 20.00, 'ekor', 35000.00),
(3, 'Minyak Goreng', 10.00, 'liter', 18000.00),
(4, 'Telur Ayam', 100.00, 'butir', 2500.00),
(5, 'Tempe', 30.00, 'bungkus', 3000.00),
(6, 'Tahu', 30.00, 'bungkus', 2500.00),
(7, 'Kol / Kubis', 10.00, 'kg', 8000.00),
(8, 'Wortel', 5.00, 'kg', 10000.00),
(9, 'Kentang', 8.00, 'kg', 14000.00),
(10, 'Bawang Merah', 5.00, 'kg', 35000.00),
(11, 'Bawang Putih', 3.00, 'kg', 30000.00),
(12, 'Cabai Merah', 3.00, 'kg', 40000.00),
(13, 'Gula Pasir', 5.00, 'kg', 15000.00),
(14, 'Garam', 3.00, 'kg', 5000.00),
(15, 'Teh Celup', 10.00, 'kotak', 8000.00),
(16, 'Santan Kelapa', 5.00, 'liter', 12000.00),
(17, 'Ikan Teri', 2.00, 'kg', 60000.00),
(18, 'Kecap Manis', 3.00, 'botol', 15000.00),
(19, 'Tepung Terigu', 5.00, 'kg', 10000.00),
(20, 'Daun Bawang', 2.00, 'ikat', 3000.00),
(21, 'Jengkol', 5.00, 'kg', 25000.00),
(22, 'Kangkung', 10.00, 'ikat', 2500.00),
(23, 'Bayam', 10.00, 'ikat', 3000.00),
(24, 'Kacang Panjang', 5.00, 'ikat', 4000.00),
(25, 'Ikan Lele', 5.00, 'kg', 28000.00);

COMMIT;

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(20) NOT NULL DEFAULT 'kasir',
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `users` (`username`, `password`, `role`) VALUES
('admin', 'admin', 'admin'),
('kasir', 'kasir', 'kasir');

-- --------------------------------------------------------

--
-- Struktur dari tabel `pesanan`
--

CREATE TABLE `pesanan` (
  `id` varchar(50) NOT NULL,
  `kasir` varchar(50) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `pay_amount` decimal(10,2) NOT NULL,
  `change_amount` decimal(10,2) NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- Struktur dari tabel `detail_pesanan`
--

CREATE TABLE `detail_pesanan` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `pesanan_id` varchar(50) NOT NULL,
  `produk_id` int(11) NOT NULL,
  `nama_produk` varchar(200) NOT NULL,
  `harga` decimal(10,2) NOT NULL,
  `qty` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`pesanan_id`) REFERENCES `pesanan` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
