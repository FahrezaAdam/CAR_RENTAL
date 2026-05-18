import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';

class AuthService {
  static final AuthService instance = AuthService._();
  AuthService._();

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConfig.tokenKey);
  }

  Map<String, String> _headers({String? token}) {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (token != null) h['Authorization'] = 'Bearer $token';
    return h;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.login}'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    
    // Sesuaikan pengecekan error dengan format backend
    if (res.statusCode != 200 && res.statusCode != 201 && body['success'] != true) {
      throw Exception(body['message'] ?? 'Login gagal');
    }

    // Mengambil token dari data -> accessToken
    final token = body['data']?['accessToken']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('Token tidak ditemukan');
    }

    // Mengambil data user dari data -> user
    final userData = body['data']?['user'];
    if (userData == null) {
      throw Exception('Data user tidak ditemukan');
    }
    
    final user = UserModel.fromJson(userData);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConfig.tokenKey, token);
    await prefs.setString(ApiConfig.userKey, jsonEncode(user.toJson()));
    await prefs.setString(ApiConfig.roleKey, user.role);
    
    return {'user': user, 'token': token};
  }
  Future<void> register({required String name, required String email,
      required String password, String? phone}) async {
    final body = <String, dynamic>{
      'name': name, 'email': email, 'password': password,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    };
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.register}'),
      headers: _headers(),
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 30));

    final resBody = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception(resBody['message'] ?? 'Registrasi gagal');
    }
  }

  Future<UserModel?> getLocalUser() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(ApiConfig.userKey);
    if (s == null) return null;
    try { return UserModel.fromJson(jsonDecode(s)); } catch (_) { return null; }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConfig.tokenKey) != null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiConfig.tokenKey);
    await prefs.remove(ApiConfig.userKey);
    await prefs.remove(ApiConfig.roleKey);
  }
}