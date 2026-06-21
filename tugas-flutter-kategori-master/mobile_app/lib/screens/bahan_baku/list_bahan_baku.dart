import 'package:flutter/material.dart';
import '../../services/api_bahan_baku.dart';
import '../../models/bahan_baku.dart';

class ListBahanBakuScreen extends StatefulWidget {
  const ListBahanBakuScreen({super.key});

  @override
  State<ListBahanBakuScreen> createState() => _ListBahanBakuScreenState();
}

class _ListBahanBakuScreenState extends State<ListBahanBakuScreen> {
  final ApiBahanBaku _apiBahanBaku = ApiBahanBaku();

  Future<List<BahanBaku>> _fetchData() {
    return _apiBahanBaku.getBahanBaku();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF15803D),
        elevation: 0,
        title: const Text(
          'Bahan Baku Warteg',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: FutureBuilder<List<BahanBaku>>(
            future: _fetchData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF15803D)));
              } else if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Terjadi kesalahan: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('Data bahan baku kosong', style: TextStyle(fontWeight: FontWeight.bold)));
              }

              final listBahanBaku = snapshot.data!.reversed.toList();

              return ListView.builder(
                itemCount: listBahanBaku.length,
                itemBuilder: (context, index) {
                  final item = listBahanBaku[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFD1D5DB), width: 1),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.namaBahan,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Stok: ${item.stok} ${item.satuan}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Harga: Rp ${item.hargaBeli.toStringAsFixed(0)} / ${item.satuan}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF16A34A),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
