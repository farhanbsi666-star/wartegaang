class Produk {
  final String id;
  final String namaProduk;
  final String kategoriId;
  final dynamic harga;

  Produk({
    required this.id,
    required this.namaProduk,
    required this.kategoriId,
    required this.harga,
  });

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: json['id']?.toString() ?? '',
      namaProduk: json['nama_produk']?.toString() ?? '',
      kategoriId: json['kategori_id']?.toString() ?? '',
      harga: json['harga'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_produk': namaProduk,
      'kategori_id': kategoriId,
      'harga': harga,
    };
  }
}
