import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category_model.dart';

class CategoryService {
  final String baseUrl = 'http://10.11.13.120:8000';
  // GANTI sesuai backend kamu (docker → biasanya 10.0.2.2)

  // ================= TOKEN =================
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  // ================= GET =================
  Future<List<Category>> getCategories() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final res = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: _headers(token),
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);

      // ⛔ BACKEND BALAS ERROR TAPI STATUS 200
      if (body is Map && body.containsKey('error')) {
        throw Exception(body['error']);
      }

      return (body as List)
          .map((e) => Category.fromJson(e))
          .toList();
    }

    if (res.statusCode == 401) {
      throw Exception('Silakan login terlebih dahulu');
    }

    throw Exception('Gagal mengambil data kategori');
  }

  // ================= CREATE =================
  Future<void> createCategory(String nama) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final res = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: _headers(token),
      body: jsonEncode({'nama_kategori': nama}),
    );

    if (res.statusCode != 201 && res.statusCode != 200) {
      final body = jsonDecode(res.body);
      if (body is Map && body.containsKey('error')) {
        throw Exception(body['error']);
      }
      throw Exception('Gagal menambah kategori');
    }
  }

  // ================= UPDATE =================
  Future<void> updateCategory(int id, String nama) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final res = await http.put(
      Uri.parse('$baseUrl/categories/$id'),
      headers: _headers(token),
      body: jsonEncode({'nama_kategori': nama}),
    );

    if (res.statusCode != 200) {
      final body = jsonDecode(res.body);
      if (body is Map && body.containsKey('error')) {
        throw Exception(body['error']);
      }
      throw Exception('Gagal update kategori');
    }
  }

  // ================= DELETE =================
  Future<void> deleteCategory(int id) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final res = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: _headers(token),
    );

    if (res.statusCode != 200) {
      final body = jsonDecode(res.body);
      if (body is Map && body.containsKey('error')) {
        throw Exception(body['error']);
      }
      throw Exception('Gagal menghapus kategori');
    }
  }
}
