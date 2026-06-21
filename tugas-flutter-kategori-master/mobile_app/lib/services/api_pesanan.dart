import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ApiPesanan {
  Future<Map<String, dynamic>> postPesanan(Map<String, dynamic> pesananData) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/pesanan'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(pesananData),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'status': 'error', 'message': 'Gagal menyimpan pesanan'};
      }
    } catch (e) {
      return {'status': 'error', 'message': 'Error koneksi server'};
    }
  }

  Future<List<dynamic>> getPesanan() async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/pesanan'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return data['data'];
        }
      }
      return [];
    } catch (e) {
      print('Error fetching pesanan: $e');
      return [];
    }
  }
}
