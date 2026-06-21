import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_produk.dart';
import '../../services/api_pesanan.dart';
import '../../models/produk_model.dart';
import 'kasir_history_screen.dart';

class KasirScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const KasirScreen({super.key, this.userData});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  final ApiProduk _apiProduk = ApiProduk();
  final ApiPesanan _apiPesanan = ApiPesanan();
  
  List<Produk> _produkList = [];
  bool _isLoading = true;
  
  // Cart: Produk -> Qty
  final Map<Produk, int> _cart = {};

  @override
  void initState() {
    super.initState();
    _fetchProduk();
  }

  Future<void> _fetchProduk() async {
    final data = await _apiProduk.getProduk();
    setState(() {
      _produkList = data;
      _isLoading = false;
    });
  }

  void _addToCart(Produk p) {
    setState(() {
      _cart[p] = (_cart[p] ?? 0) + 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.namaProduk} ditambahkan ke keranjang'),
        duration: const Duration(milliseconds: 500),
      )
    );
  }

  double get _cartTotal {
    double total = 0;
    _cart.forEach((p, qty) {
      total += double.parse(p.harga.toString()) * qty;
    });
    return total;
  }

  int get _cartItemCount {
    int count = 0;
    for (var qty in _cart.values) {
      count += qty;
    }
    return count;
  }

  void _showCartDialog() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang masih kosong'))
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 16, right: 16, top: 16,
              ),
              child: _CartWidget(
                cart: _cart,
                total: _cartTotal,
                kasirName: widget.userData?['identifier'] ?? 'Kasir',
                onClearCart: () {
                  setState(() {
                    _cart.clear();
                  });
                  Navigator.pop(ctx);
                },
                apiPesanan: _apiPesanan,
              ),
            );
          }
        );
      }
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
      backgroundColor: const Color(0xFF15803D), // hijau-tua seperti di web
      appBar: AppBar(
        title: const Text('🍽️ Warteg Kasir', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF15803D),
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const KasirHistoryScreen()));
            },
            icon: const Icon(Icons.history, color: Colors.white),
            label: const Text('Riwayat', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF0FDF4),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text('~ Menu Hari Ini ~', style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF15803D)
                  )),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.builder(
                      itemCount: _produkList.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemBuilder: (ctx, i) {
                        final p = _produkList[i];
                        
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                  child: Image.asset(
                                    _getImageAsset(p.namaProduk),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  children: [
                                    Text(
                                      p.namaProduk,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      currencyFormatter.format(double.parse(p.harga.toString())),
                                      style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600, fontSize: 13),
                                    ),
                                    const SizedBox(height: 8),
                                    ElevatedButton(
                                      onPressed: () => _addToCart(p),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF16A34A),
                                        minimumSize: const Size(100, 32),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: const Text('Tambah', style: TextStyle(color: Colors.white, fontSize: 12)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFF59E0B),
        onPressed: _showCartDialog,
        icon: const Icon(Icons.shopping_cart, color: Colors.white),
        label: Text('$_cartItemCount Item - ${currencyFormatter.format(_cartTotal)}', 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _CartWidget extends StatefulWidget {
  final Map<Produk, int> cart;
  final double total;
  final String kasirName;
  final VoidCallback onClearCart;
  final ApiPesanan apiPesanan;

  const _CartWidget({
    required this.cart,
    required this.total,
    required this.kasirName,
    required this.onClearCart,
    required this.apiPesanan,
  });

  @override
  State<_CartWidget> createState() => _CartWidgetState();
}

class _CartWidgetState extends State<_CartWidget> {
  final TextEditingController _payController = TextEditingController();
  double _change = 0;
  bool _isLoading = false;

  final NumberFormat currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  void _calculateChange() {
    double payAmount = double.tryParse(_payController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    setState(() {
      _change = payAmount - widget.total;
    });
  }

  Future<void> _submitOrder() async {
    double payAmount = double.tryParse(_payController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (payAmount < widget.total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal bayar kurang!'))
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    List<Map<String, dynamic>> items = [];
    widget.cart.forEach((p, qty) {
      items.add({
        'id': p.id,
        'nama_produk': p.namaProduk,
        'harga': double.parse(p.harga.toString()),
        'qty': qty
      });
    });

    final pesananData = {
      'id': 'TRX-' + DateTime.now().millisecondsSinceEpoch.toString(),
      'kasir': widget.kasirName,
      'total': widget.total,
      'payAmount': payAmount,
      'change': _change > 0 ? _change : 0,
      'items': items,
    };

    final res = await widget.apiPesanan.postPesanan(pesananData);
    setState(() {
      _isLoading = false;
    });

    if (res['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembayaran Berhasil Disimpan!'))
      );
      widget.onClearCart();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: ${res['message']}'))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Keranjang Pesanan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF15803D)), textAlign: TextAlign.center,),
          const Divider(),
          Expanded(
            child: ListView(
              children: widget.cart.entries.map((e) {
                final p = e.key;
                final qty = e.value;
                final subtotal = double.parse(p.harga.toString()) * qty;
                return ListTile(
                  title: Text(p.namaProduk, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${qty}x @ ${currencyFormatter.format(double.parse(p.harga.toString()))}'),
                  trailing: Text(currencyFormatter.format(subtotal), style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                );
              }).toList(),
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(currencyFormatter.format(widget.total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _payController,
            keyboardType: TextInputType.number,
            onChanged: (val) => _calculateChange(),
            decoration: InputDecoration(
              labelText: 'Nominal Bayar',
              prefixText: 'Rp ',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Kembalian:', style: TextStyle(fontSize: 16)),
              Text(
                _change < 0 ? 'Kurang bayar!' : currencyFormatter.format(_change),
                style: TextStyle(
                  fontSize: 16, 
                  fontWeight: FontWeight.bold,
                  color: _change < 0 ? Colors.red : const Color(0xFFF59E0B)
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isLoading ? null : _submitOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('KONFIRMASI BAYAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
