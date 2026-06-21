import 'package:flutter/material.dart';
import '../../models/produk_model.dart';
import '../../services/api_produk.dart';
import '../../services/api_kategori.dart';
import '../../models/kategori.dart';

class FormMenuScreen extends StatefulWidget {
  final Produk? produk;
  const FormMenuScreen({super.key, this.produk});

  @override
  State<FormMenuScreen> createState() => _FormMenuScreenState();
}

class _FormMenuScreenState extends State<FormMenuScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  String? _selectedKategori;
  List<Kategori> _kategoriList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadKategori();
    if (widget.produk != null) {
      _namaController.text = widget.produk!.namaProduk;
      _hargaController.text = widget.produk!.harga.toString();
      _selectedKategori = widget.produk!.kategoriId;
    }
  }

  Future<void> _loadKategori() async {
    final list = await ApiKategori().getKategori();
    setState(() {
      _kategoriList = list;
      if (widget.produk != null) {
        // Ensure selected kategori exists in the list
        if (!list.any((k) => k.id == widget.produk!.kategoriId)) {
          _selectedKategori = null;
        }
      } else if (list.isNotEmpty) {
        _selectedKategori = list.first.id;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedKategori == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih kategori!')));
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      'nama_produk': _namaController.text,
      'kategori_id': _selectedKategori,
      'harga': double.tryParse(_hargaController.text) ?? 0,
    };

    bool success;
    if (widget.produk == null) {
      success = await ApiProduk().addProduk(data);
    } else {
      success = await ApiProduk().updateProduk(widget.produk!.id, data);
    }

    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan menu!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: Text(widget.produk == null ? 'Tambah Menu' : 'Edit Menu', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF15803D),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Menu', border: OutlineInputBorder()),
                validator: (val) => val == null || val.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hargaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga (Rp)', border: OutlineInputBorder()),
                validator: (val) => val == null || val.isEmpty ? 'Harga tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedKategori,
                decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
                items: _kategoriList.map((k) => DropdownMenuItem(value: k.id, child: Text(k.namaKategori))).toList(),
                onChanged: (val) => setState(() => _selectedKategori = val),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), padding: const EdgeInsets.all(16)),
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('SIMPAN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
