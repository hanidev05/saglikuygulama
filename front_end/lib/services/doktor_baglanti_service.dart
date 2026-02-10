import 'siniflar.dart';
import 'hasta_dgoruntule.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
class DoktorBaglantiService {
  static String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";

  
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

 
  Future<List<BaglantiTalep>> getGelenTalepler() async {
    final token = await _getToken();
    if (token == null) throw Exception('Token bulunamadı');

    final url = Uri.parse('$baseUrl/doktor/talepler');


    final response = await http.get(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });


    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => BaglantiTalep.fromJson(json)).toList();
    } else {
      throw Exception('Talepler alınamadı: ${response.statusCode}');
    }
  }

  Future<void> kabulEt(int tId) async {
    final token = await _getToken();
    if (token == null) throw Exception('Token bulunamadı');

    final url = Uri.parse('$baseUrl/doktor/talepler/$tId/kabul');

   
    final response = await http.post(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });

   
    if (response.statusCode != 200) {
      throw Exception('Talep kabul edilirken hata oluştu: ${response.body}');
    } else {
      print('Talep kabul edildi');
    }
  }

 
  Future<void> reddet(int tId) async {
    final token = await _getToken();
    if (token == null) throw Exception('Token bulunamadı');

    final url = Uri.parse('$baseUrl/doktor/talepler/$tId/red');

    print('➖ Talep reddediliyor -> tId: $tId');

    final response = await http.post(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });

    print('📡 POST Status: ${response.statusCode}');
    print('📡 POST Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Talep reddedilirken hata oluştu: ${response.body}');
    } else {
      print('✅ Talep reddedildi');
    }
  }
}