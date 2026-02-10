import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
class ApiService {
  static String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";

  static Future<Map<String, dynamic>> registerUser({
    required bool isDoctor,
    required String email,
    required String password,
    required String name,
    required String cinsiyet,
    String? birth,
    String? height,
    String? weight,
    String? specialty,
  }) async {
    final url = Uri.parse(
      isDoctor ? "$baseUrl/register/doktor" : "$baseUrl/register/hasta",
    );

    Map<String, dynamic> body = {
      'email': email,
      'password': password,
      'name': name,
    };

    if (!isDoctor) {
      body.addAll({
        'birth': birth,
        'cinsiyet': cinsiyet,
        'height': int.tryParse(height ?? '0') ?? 0,
        'weight': double.tryParse(weight ?? '0') ?? 0.0,
      });
    } else {
      body.addAll({'specialty': specialty,'cinsiyet':cinsiyet});
    }

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return {'success': true, 'data': jsonDecode(response.body)};
    } else {
      return {'success': false, 'message': jsonDecode(response.body)['message'] ?? 'Hata oluştu'};
    }
  }
}