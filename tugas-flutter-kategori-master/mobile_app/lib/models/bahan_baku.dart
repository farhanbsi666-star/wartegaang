class BahanBaku {
  final int? id;
  final String namaBahan;
  final double stok;
  final String satuan;
  final double hargaBeli;

  BahanBaku({
    this.id,
    required this.namaBahan,
    required this.stok,
    required this.satuan,
    required this.hargaBeli,
  });

  factory BahanBaku.fromJson(Map<String, dynamic> json) {
    return BahanBaku(
      id: json['id'] != null ? int.parse(json['id'].toString()) : null,
      namaBahan: json['nama_bahan'] ?? '',
      stok: json['stok'] != null ? double.parse(json['stok'].toString()) : 0.0,
      satuan: json['satuan'] ?? '',
      hargaBeli: json['harga_beli'] != null ? double.parse(json['harga_beli'].toString()) : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_bahan': namaBahan,
      'stok': stok,
      'satuan': satuan,
      'harga_beli': hargaBeli,
    };
  }
}
