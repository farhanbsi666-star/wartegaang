import 'package:http/http.dart' as http;
import 'dart:convert';
import 'api_config.dart';
import '../models/bahan_baku.dart';

class ApiBahanBaku {
  Future<List<BahanBaku>> getBahanBaku() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bahan_baku');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((item) => BahanBaku.fromJson(item)).toList();
      } else {
        throw 'Gagal mengambil data bahan baku (Status: ${response.statusCode})';
      }
    } catch (e) {
      if (e.toString().contains('ClientException') ||
          e.toString().contains('Failed to fetch')) {
        throw 'Tidak ada koneksi internet!';
      }
      throw 'Terjadi kesalahan Bahan Baku: $e';
    }
  }

  Future<bool> postBahanBaku(BahanBaku bahanBaku) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bahan_baku');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(bahanBaku.toJson()),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw 'Gagal menambah bahan baku karena masalah koneksi jaringan.';
    }
  }

  Future<bool> putBahanBaku(String id, BahanBaku bahanBaku) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bahan_baku/$id');
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(bahanBaku.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw 'Gagal mengubah bahan baku karena masalah koneksi jaringan.';
    }
  }

  Future<bool> deleteBahanBaku(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bahan_baku/$id');
    try {
      final response = await http.delete(url);
      return response.statusCode == 200;
    } catch (e) {
      throw 'Gagal menghapus bahan baku karena masalah koneksi jaringan.';
    }
  }
}
