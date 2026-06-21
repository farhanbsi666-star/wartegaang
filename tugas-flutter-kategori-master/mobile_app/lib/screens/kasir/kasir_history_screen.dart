import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_pesanan.dart';

class KasirHistoryScreen extends StatefulWidget {
  const KasirHistoryScreen({super.key});

  @override
  State<KasirHistoryScreen> createState() => _KasirHistoryScreenState();
}

class _KasirHistoryScreenState extends State<KasirHistoryScreen> {
  final ApiPesanan _apiPesanan = ApiPesanan();
  List<dynamic> _historyList = [];
  bool _isLoading = true;

  final NumberFormat currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final data = await _apiPesanan.getPesanan();
    setState(() {
      _historyList = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('📜 Riwayat Transaksi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF15803D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _historyList.isEmpty
          ? const Center(child: Text('Belum ada transaksi', style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _historyList.length,
              itemBuilder: (ctx, i) {
                final t = _historyList[i];
                final dateStr = t['date'] ?? t['created_at'] ?? '';
                final items = t['items'] as List<dynamic>? ?? [];
                
                String itemsText = items.map((x) => "${x['qty']}x ${x['nama_produk']}").join('\n');

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(t['id'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text(dateStr, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('Kasir: ${t['kasir'] ?? '-'}', style: const TextStyle(color: Color(0xFF16A34A), fontSize: 12, fontWeight: FontWeight.w600)),
                        const Divider(),
                        Text(itemsText, style: const TextStyle(fontSize: 13)),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Bayar: ${currencyFormatter.format(double.tryParse(t['pay_amount']?.toString() ?? t['payAmount']?.toString() ?? '0') ?? 0)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                Text('Kembali: ${currencyFormatter.format(double.tryParse(t['change_amount']?.toString() ?? t['change']?.toString() ?? '0') ?? 0)}', style: const TextStyle(fontSize: 12, color: Colors.red)),
                              ],
                            ),
                            Text(
                              'Tot: ${currencyFormatter.format(double.tryParse(t['total']?.toString() ?? '0') ?? 0)}', 
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF16A34A), fontSize: 16)
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
