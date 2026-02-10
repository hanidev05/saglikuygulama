import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
class AuthService {
  static String get baseUrl => dotenv.env['BASE_URL'] ?? 'http://localhost:3000';

  static Future<String> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode != 200) {
      final err = jsonDecode(res.body);
      throw Exception(err['message']);
    }

    final data = jsonDecode(res.body);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', data['accesstoken']);
    await prefs.setString('role', data['role']);
    await prefs.setInt('userId', data['u_id']);

    return data['role'];
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
