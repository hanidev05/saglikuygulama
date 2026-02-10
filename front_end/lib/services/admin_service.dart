import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AdminService {
  static String get baseUrl =>
      '${dotenv.env['BASE_URL'] ?? "http://localhost:3000"}/admin';

  static Future<List<Map<String, dynamic>>> getDoctors() async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse('$baseUrl/doktorlar'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(res.body));
    } else {
      throw Exception('Doktorlar alınamadı');
    }
  }

  static Future<List<Map<String, dynamic>>> getPatients() async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse('$baseUrl/hastalar'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(res.body));
    } else {
      throw Exception('Hastalar alınamadı');
    }
  }

  static Future<void> approveDoctor(int id) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('$baseUrl/doktorlar/talep/$id/onayla'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode != 200) throw Exception('Onaylama başarısız');
  }

  static Future<void> rejectDoctor(int id) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('$baseUrl/doktorlar/talep/$id/reddet'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode != 200) throw Exception('Reddetme başarısız');
  }

  static Future<void> deleteUser(int id, bool isDoctor) async {
    final token = await getToken();
    final type = isDoctor ? 'doktorlar' : 'hastalar';
    final res = await http.delete(
      Uri.parse('$baseUrl/$type/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode != 200) throw Exception('Silme başarısız');
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}
