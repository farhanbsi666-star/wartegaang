<?php
/**
 * BahanBaku Model - CRUD operations for bahan_baku table
 */

require_once __DIR__ . '/../config/Database.php';

class BahanBaku {
    private $conn;
    private $table = 'bahan_baku';
    
    public function __construct() {
        $this->conn = Database::getInstance()->getConnection();
    }
    
    public function getAll($search = '') {
        $query = "SELECT * FROM {$this->table}";
                 
        if (!empty($search)) {
            $query .= " WHERE nama_bahan LIKE :search";
        }
        
        $query .= " ORDER BY created_at DESC";
        
        $stmt = $this->conn->prepare($query);
        
        if (!empty($search)) {
            $keyword = "%{$search}%";
            $stmt->bindParam(':search', $keyword);
        }
        
        $stmt->execute();
        
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }
    
    public function getById($id) {
        $query = "SELECT * FROM {$this->table} WHERE id = ?";
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $id);
        $stmt->execute();
        
        return $stmt->fetch(PDO::FETCH_ASSOC);
    }
    
    public function create($data) {
        $query = "INSERT INTO {$this->table} (nama_bahan, stok, satuan, harga_beli) 
                 VALUES (:nama_bahan, :stok, :satuan, :harga_beli)";
        
        $stmt = $this->conn->prepare($query);
        
        $nama_bahan = htmlspecialchars(strip_tags($data['nama_bahan']));
        $stok = $data['stok'] ?? 0;
        $satuan = htmlspecialchars(strip_tags($data['satuan'] ?? 'kg'));
        $harga_beli = $data['harga_beli'] ?? 0;
        
        $stmt->bindParam(':nama_bahan', $nama_bahan);
        $stmt->bindParam(':stok', $stok);
        $stmt->bindParam(':satuan', $satuan);
        $stmt->bindParam(':harga_beli', $harga_beli);
        
        return $stmt->execute();
    }
    
    public function update($id, $data) {
        $query = "UPDATE {$this->table} 
                 SET nama_bahan = :nama_bahan,
                     stok = :stok,
                     satuan = :satuan,
                     harga_beli = :harga_beli
                 WHERE id = :id";
        
        $stmt = $this->conn->prepare($query);
        
        $nama_bahan = htmlspecialchars(strip_tags($data['nama_bahan']));
        $stok = $data['stok'] ?? 0;
        $satuan = htmlspecialchars(strip_tags($data['satuan'] ?? 'kg'));
        $harga_beli = $data['harga_beli'] ?? 0;
        
        $stmt->bindParam(':nama_bahan', $nama_bahan);
        $stmt->bindParam(':stok', $stok);
        $stmt->bindParam(':satuan', $satuan);
        $stmt->bindParam(':harga_beli', $harga_beli);
        $stmt->bindParam(':id', $id);
        
        return $stmt->execute();
    }
    
    public function delete($id) {
        $query = "DELETE FROM {$this->table} WHERE id = ?";
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $id);
        
        return $stmt->execute();
    }
}
?>
