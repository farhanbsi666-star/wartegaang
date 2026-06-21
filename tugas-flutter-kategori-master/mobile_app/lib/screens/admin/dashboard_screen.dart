import 'package:flutter/material.dart';
import '../../services/api_produk.dart';
import '../../services/api_kategori.dart';
import '../../services/api_pesanan.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _totalMenu = 0;
  int _totalKategori = 0;
  int _transaksiHariIni = 0;
  double _pendapatanHariIni = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final produk = await ApiProduk().getProduk();
      final kategori = await ApiKategori().getKategori();
      final pesanan = await ApiPesanan().getPesanan();

      double totalIncome = 0;
      int totalTrx = 0;
      
      String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

      for (var trx in pesanan) {
        String date = trx['date'] ?? trx['created_at'] ?? '';
        if (date.startsWith(todayStr)) {
          totalTrx++;
          totalIncome += double.tryParse(trx['total']?.toString() ?? '0') ?? 0;
        }
      }

      setState(() {
        _totalMenu = produk.length;
        _totalKategori = kategori.length;
        _transaksiHariIni = totalTrx;
        _pendapatanHariIni = totalIncome;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  final NumberFormat currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadStats,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildStatCard('Total Menu', '$_totalMenu', Icons.fastfood, Colors.orange),
                    _buildStatCard('Kategori', '$_totalKategori', Icons.folder, Colors.blue),
                    _buildStatCard('Trx Hari Ini', '$_transaksiHariIni', Icons.receipt, Colors.purple),
                    _buildStatCard('Pendapatan', currencyFormatter.format(_pendapatanHariIni), Icons.attach_money, Colors.green),
                  ],
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          ),
        ],
      ),
    );
  }
}
