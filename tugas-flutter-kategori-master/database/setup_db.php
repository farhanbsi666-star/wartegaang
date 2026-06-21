<?php
require_once __DIR__ . '/../config/Database.php';

try {
    $db = Database::getInstance()->getConnection();
    
    // Create Users table
    $db->exec("
        CREATE TABLE IF NOT EXISTS `users` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `username` varchar(50) NOT NULL,
            `password` varchar(255) NOT NULL,
            `role` varchar(20) NOT NULL DEFAULT 'kasir',
            PRIMARY KEY (`id`),
            UNIQUE KEY `username` (`username`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ");
    echo "Users table created or exists.\n";
    
    // Insert Users
    $db->exec("INSERT IGNORE INTO `users` (`username`, `password`, `role`) VALUES ('admin', 'admin', 'admin')");
    $db->exec("INSERT IGNORE INTO `users` (`username`, `password`, `role`) VALUES ('kasir', 'kasir', 'kasir')");
    echo "Users inserted.\n";

    // Create Pesanan table
    $db->exec("
        CREATE TABLE IF NOT EXISTS `pesanan` (
            `id` varchar(50) NOT NULL,
            `kasir` varchar(50) NOT NULL,
            `total` decimal(10,2) NOT NULL,
            `pay_amount` decimal(10,2) NOT NULL,
            `change_amount` decimal(10,2) NOT NULL,
            `created_at` datetime NOT NULL,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ");
    echo "Pesanan table created or exists.\n";

    // Create Detail Pesanan table
    $db->exec("
        CREATE TABLE IF NOT EXISTS `detail_pesanan` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `pesanan_id` varchar(50) NOT NULL,
            `produk_id` int(11) NOT NULL,
            `nama_produk` varchar(200) NOT NULL,
            `harga` decimal(10,2) NOT NULL,
            `qty` int(11) NOT NULL,
            PRIMARY KEY (`id`),
            FOREIGN KEY (`pesanan_id`) REFERENCES `pesanan` (`id`) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ");
    echo "Detail pesanan table created or exists.\n";

    echo "Migration completed successfully!\n";
} catch (PDOException $e) {
    echo "Error: " . $e->getMessage();
}
?>
