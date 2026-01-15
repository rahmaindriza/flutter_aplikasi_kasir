import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class ProductService {
  static const String baseUrl = 'http://10.11.13.120:8000';

  /// =========================
  /// AMBIL TOKEN
  /// =========================
  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('Token tidak ditemukan, silakan login ulang');
    }
    return token;
  }

  /// =========================
  /// GET PRODUCT MILIK USER LOGIN
  /// =========================
  Future<List<Product>> getMyProducts() async {
    final token = await _getToken();

    final res = await http.get(
      Uri.parse('$baseUrl/products/my'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Gagal mengambil produk: ${res.body}');
    }

    final body = jsonDecode(res.body);

    if (body is List) {
      return body
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    if (body is Map && body['data'] is List) {
      return (body['data'] as List)
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return [];
  }

  /// =========================
  /// CREATE PRODUCT (FULL FIELD)
  /// =========================
  Future<bool> createProduct(Map<String, dynamic> data) async {
    final token = await _getToken();

    final res = await http.post(
      Uri.parse('$baseUrl/products'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    print('CREATE PRODUCT RESPONSE: ${res.statusCode} ${res.body}');
    return res.statusCode == 200 || res.statusCode == 201;
  }

  /// =========================
  /// UPDATE PRODUCT
  /// =========================
  Future<bool> updateProduct(int id, Map<String, dynamic> data) async {
    final token = await _getToken();

    // Pastikan category_id dikirim
    if (!data.containsKey('category_id')) {
      throw Exception('category_id wajib dikirim untuk update');
    }

    final res = await http.put(
      Uri.parse('$baseUrl/products/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    print('UPDATE PRODUCT RESPONSE: ${res.statusCode} ${res.body}');
    return res.statusCode == 200 || res.statusCode == 201;
  }

  /// =========================
  /// DELETE PRODUCT
  /// =========================
  Future<bool> deleteProduct(int id) async {
    final token = await _getToken();

    final res = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    print('DELETE PRODUCT RESPONSE: ${res.statusCode} ${res.body}');
    return res.statusCode == 200;
  }
}
