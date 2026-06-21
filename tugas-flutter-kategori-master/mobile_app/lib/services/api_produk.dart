import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../models/produk_model.dart';

class ApiProduk {
  Future<List<Produk>> getProduk() async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/produk'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return (data['data'] as List).map((p) => Produk.fromJson(p)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching produk: $e');
      return [];
    }
  }

  Future<bool> addProduk(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/produk'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      print('Error add produk: $e');
      return false;
    }
  }

  Future<bool> updateProduk(String id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/produk/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      print('Error update produk: $e');
      return false;
    }
  }

  Future<bool> deleteProduk(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/produk/$id'),
      );
      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      print('Error delete produk: $e');
      return false;
    }
  }
}
