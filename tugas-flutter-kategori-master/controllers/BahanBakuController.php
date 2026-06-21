<?php
// Handles bahan_baku logic and endpoints

require_once __DIR__ . '/../models/BahanBaku.php';

class BahanBakuController {
    private $bahanBaku;
    
    public function __construct() {
        $this->bahanBaku = new BahanBaku();
    }
    
    public function getAll() {
        $search = $_GET['search'] ?? '';
        $result = $this->bahanBaku->getAll($search);
        http_response_code(200);
        echo json_encode(['status' => 'success', 'data' => $result], JSON_PRETTY_PRINT);
    }
    
    public function getById($id) {
        $result = $this->bahanBaku->getById($id);
        if ($result) {
            http_response_code(200);
            echo json_encode(['status' => 'success', 'data' => $result], JSON_PRETTY_PRINT);
        } else {
            http_response_code(404);
            echo json_encode(['status' => 'error', 'message' => 'Bahan baku tidak ditemukan'], JSON_PRETTY_PRINT);
        }
    }
    
    public function create() {
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $input = json_decode(file_get_contents('php://input'), true);
            
            if (!isset($input['nama_bahan']) || empty(trim($input['nama_bahan']))) {
                http_response_code(400);
                echo json_encode(['status' => 'error', 'message' => 'nama_bahan wajib diisi'], JSON_PRETTY_PRINT);
                return;
            }
            
            if ($this->bahanBaku->create([
                'nama_bahan' => trim($input['nama_bahan']),
                'stok' => $input['stok'] ?? 0,
                'satuan' => $input['satuan'] ?? 'kg',
                'harga_beli' => $input['harga_beli'] ?? 0
            ])) {
                http_response_code(201);
                echo json_encode(['status' => 'success', 'message' => 'Bahan baku berhasil ditambahkan'], JSON_PRETTY_PRINT);
            } else {
                http_response_code(500);
                echo json_encode(['status' => 'error', 'message' => 'Gagal menambahkan bahan baku'], JSON_PRETTY_PRINT);
            }
        }
    }
    
    public function update($id) {
        if ($_SERVER['REQUEST_METHOD'] === 'PUT') {
            $input = json_decode(file_get_contents('php://input'), true);
            
            if (!isset($input['nama_bahan']) || empty(trim($input['nama_bahan']))) {
                http_response_code(400);
                echo json_encode(['status' => 'error', 'message' => 'nama_bahan wajib diisi'], JSON_PRETTY_PRINT);
                return;
            }
            
            if ($this->bahanBaku->update($id, [
                'nama_bahan' => trim($input['nama_bahan']),
                'stok' => $input['stok'] ?? 0,
                'satuan' => $input['satuan'] ?? 'kg',
                'harga_beli' => $input['harga_beli'] ?? 0
            ])) {
                http_response_code(200);
                echo json_encode(['status' => 'success', 'message' => 'Bahan baku berhasil diperbarui'], JSON_PRETTY_PRINT);
            } else {
                http_response_code(404);
                echo json_encode(['status' => 'error', 'message' => 'Bahan baku tidak ditemukan'], JSON_PRETTY_PRINT);
            }
        }
    }
    
    public function delete($id) {
        if ($_SERVER['REQUEST_METHOD'] === 'DELETE') {
            if ($this->bahanBaku->delete($id)) {
                http_response_code(200);
                echo json_encode(['status' => 'success', 'message' => 'Bahan baku berhasil dihapus'], JSON_PRETTY_PRINT);
            } else {
                http_response_code(404);
                echo json_encode(['status' => 'error', 'message' => 'Bahan baku tidak ditemukan'], JSON_PRETTY_PRINT);
            }
        }
    }
}
?>
