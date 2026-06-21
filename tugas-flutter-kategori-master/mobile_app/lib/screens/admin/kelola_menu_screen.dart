import 'package:flutter/material.dart';
import '../../services/api_produk.dart';
import '../../models/produk_model.dart';
import 'form_menu_screen.dart';
import 'package:intl/intl.dart';

class KelolaMenuScreen extends StatefulWidget {
  const KelolaMenuScreen({super.key});

  @override
  State<KelolaMenuScreen> createState() => _KelolaMenuScreenState();
}

class _KelolaMenuScreenState extends State<KelolaMenuScreen> {
  final ApiProduk _apiProduk = ApiProduk();

  Future<List<Produk>> _fetchData() {
    return _apiProduk.getProduk();
  }

  Future<void> _deleteProduk(String id) async {
    bool success = await _apiProduk.deleteProduk(id);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menu dihapus')));
      setState(() {});
    }
  }

  void _confirmDelete(Produk p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Menu?'),
        content: Text('Yakin menghapus ${p.namaProduk}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              _deleteProduk(p.id);
            },
            child: const Text('Hapus'),
          ),
        ],
      )
    );
  }

  final NumberFormat currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String _getImageAsset(String productName) {
    final name = productName.toLowerCase();
    if (name.contains('ayam')) return 'assets/images/ayam_goreng.png';
    if (name.contains('sop')) return 'assets/images/sayur_sop.png';
    if (name.contains('teh') || name.contains('minuman')) return 'assets/images/es_teh_manis.png';
    return 'assets/images/placeholder.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      body: FutureBuilder<List<Produk>>(
        future: _fetchData(),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          final items = snapshot.data ?? [];
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final p = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: AssetImage(_getImageAsset(p.namaProduk)),
                    backgroundColor: Colors.transparent,
                  ),
                  title: Text(p.namaProduk, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(currencyFormatter.format(double.parse(p.harga.toString())), style: const TextStyle(color: Color(0xFF16A34A))),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () async {
                          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => FormMenuScreen(produk: p)));
                          if (res == true) setState(() {});
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(p),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF16A34A),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const FormMenuScreen()));
          if (res == true) setState(() {});
        },
      ),
    );
  }
}
