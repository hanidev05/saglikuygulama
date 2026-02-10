import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
class DoktorProfilService {
   static String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";

  // Token SharedPreferences'tan alınacak
  static Future<Map<String, dynamic>> getDoktorProfil() async {
    final token = await AuthService.getToken();
    if (token == null) throw Exception('Kullanıcı girişi bulunamadı');

    final url = Uri.parse("$baseUrl/doktor/profil");
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final err = jsonDecode(response.body);
      throw Exception(err['message'] ?? 'Doktor profili alınamadı');
    }
  }

  // 🔹 Doktor profili güncelleme
  static Future<Map<String, dynamic>> updateDoktorProfil({
  required String name,
  required String cinsiyet,
  required String uzmanlik,
}) async {
  final token = await AuthService.getToken();
  if (token == null) throw Exception('Kullanıcı girişi bulunamadı');

  final url = Uri.parse("$baseUrl/doktor/profil");
  final response = await http.put(
    url,
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'name': name,          // 🔹 backend ile uyumlu
      'cinsiyet': cinsiyet,
      'uzmanlik': uzmanlik,
    }),
  );

  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    final err = jsonDecode(response.body);
    throw Exception(err['message'] ?? 'Doktor profili güncellenemedi');
  }
}
}
