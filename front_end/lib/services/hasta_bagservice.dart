import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";

/// Hastaya bağlı doktorları getirir
Future<List<Map<String, dynamic>>> getBagliDoktorlar() async {
  // Token al
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  if (token == null) throw Exception('Token bulunamadı');

  // GET request
  final response = await http.get(
    Uri.parse('$baseUrl/hasta/doktorlar/bagli'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    // JSON'dan doktor listesini döndür
    return List<Map<String, dynamic>>.from(data['doktorlar']);
  } else if (response.statusCode == 404) {
    throw Exception('Hasta veya doktor bulunamadı');
  } else if (response.statusCode == 403) {
    throw Exception('Yetkisiz erişim');
  } else {
    throw Exception('Doktorlar alınamadı: ${response.statusCode}');
  }
}
