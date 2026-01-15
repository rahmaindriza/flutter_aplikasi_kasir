import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _tokenKey = 'token';
  static const String _baseUrl = 'http://10.11.13.120:3001';

  // ================= LOGIN =================
  Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/users/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);

      final token = body['token'];
      final namaToko = body['nama_toko'];
      final emailUser = body['email'] ?? email;

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString('email', emailUser);
      await prefs.setString('nama_toko', namaToko);

      return;
    }

    throw Exception('Email atau password salah');
  }

  // ================= REGISTER =================
  Future<void> register(
      String username,
      String email,
      String password,
      String namaToko,
      ) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/users/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'nama_toko': namaToko,
      }),
    );

    if (res.statusCode != 201) {
      throw Exception('Registrasi gagal');
    }
  }

  // ================= GET TOKEN =================
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // ================= IS LOGGED IN =================
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey) != null;
  }

  // ================= PROFILE =================
  Future<Map<String, String>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'email': prefs.getString('email') ?? '-',
      'nama_toko': prefs.getString('nama_toko') ?? '-',
    };
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
