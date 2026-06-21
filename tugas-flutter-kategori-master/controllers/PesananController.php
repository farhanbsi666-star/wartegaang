<?php
require_once __DIR__ . '/../config/Database.php';

class PesananController {
    private $db;

    public function __construct() {
        $this->db = Database::getInstance()->getConnection();
    }

    public function getAll() {
        try {
            $stmt = $this->db->query("SELECT * FROM pesanan ORDER BY created_at DESC");
            $pesananList = $stmt->fetchAll(PDO::FETCH_ASSOC);

            // Fetch details for each
            foreach ($pesananList as &$pesanan) {
                $pesanan['items'] = $this->getDetail($pesanan['id']);
                // Frontend expects 'date'
                $pesanan['date'] = str_replace(' ', 'T', $pesanan['created_at']) . 'Z';
            }

            echo json_encode([
                'status' => 'success',
                'data' => $pesananList
            ], JSON_PRETTY_PRINT);
        } catch (PDOException $e) {
            http_response_code(500);
            echo json_encode(['status' => 'error', 'message' => $e->getMessage()], JSON_PRETTY_PRINT);
        }
    }

    private function getDetail($pesanan_id) {
        $stmt = $this->db->prepare("SELECT produk_id as id, nama_produk, harga, qty FROM detail_pesanan WHERE pesanan_id = ?");
        $stmt->execute([$pesanan_id]);
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    public function create() {
        $data = json_decode(file_get_contents('php://input'));
        if (empty($data) || empty($data->id) || empty($data->items)) {
            http_response_code(400);
            echo json_encode(['status' => 'error', 'message' => 'Invalid data'], JSON_PRETTY_PRINT);
            return;
        }

        try {
            $this->db->beginTransaction();

            $stmt = $this->db->prepare("INSERT INTO pesanan (id, kasir, total, pay_amount, change_amount, created_at) VALUES (?, ?, ?, ?, ?, ?)");
            $stmt->execute([
                $data->id,
                $data->kasir ?? 'Kasir',
                $data->total,
                $data->payAmount,
                $data->change,
                date('Y-m-d H:i:s')
            ]);

            $stmtDetail = $this->db->prepare("INSERT INTO detail_pesanan (pesanan_id, produk_id, nama_produk, harga, qty) VALUES (?, ?, ?, ?, ?)");
            foreach ($data->items as $item) {
                $stmtDetail->execute([
                    $data->id,
                    $item->id,
                    $item->nama_produk,
                    $item->harga,
                    $item->qty
                ]);
            }

            $this->db->commit();
            http_response_code(201);
            echo json_encode(['status' => 'success', 'message' => 'Pesanan berhasil disimpan'], JSON_PRETTY_PRINT);
        } catch (PDOException $e) {
            $this->db->rollBack();
            http_response_code(500);
            echo json_encode(['status' => 'error', 'message' => $e->getMessage()], JSON_PRETTY_PRINT);
        }
    }
}
?>
