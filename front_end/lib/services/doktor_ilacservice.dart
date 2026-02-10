import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DoktorIlacService {
   static String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";

  
  static Future<String> _getToken() async {
    final token = await AuthService.getToken();
    if (token == null) throw Exception('Kullanıcı girişi bulunamadı');
    return token;
  }

  
  static Future<List<dynamic>> getHastalarinIlaclari() async {
    final token = await _getToken();
    final url = Uri.parse('$baseUrl/doktor/hastalar/ilaclar');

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
      final err = json.decode(response.body);
      throw Exception(err['message'] ?? 'İlaçlar alınamadı');
    }
  }

  // 🔹 Doktor bir hastanın ilacını güncelle
  static Future<void> updateIlac({
    required int ilacId,
    required String ilacAdi,
    required String doz,
    required String baslangicTarih,
    required String bitisTarih,
    required int aktifMi,
  }) async {
    final token = await _getToken();
    final url = Uri.parse('$baseUrl/doktor/ilaclar/$ilacId');

    final response = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'ilac_adi': ilacAdi,
        'doz': doz,
        'baslangic_tarih': baslangicTarih,
        'bitis_tarih': bitisTarih,
        'aktif_mi': aktifMi,
      }),
    );

    if (response.statusCode != 200) {
      final err = json.decode(response.body);
      throw Exception(err['message'] ?? 'İlaç güncellenemedi');
    }
  }

  // 🔹 Doktor bir hastanın ilacını sil
  static Future<void> deleteIlac(int ilacId) async {
    final token = await _getToken();
    final url = Uri.parse('$baseUrl/doktor/ilaclar/$ilacId');

    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      final err = json.decode(response.body);
      throw Exception(err['message'] ?? 'İlaç silinemedi');
    }
  }

  // 🔹 Doktor bir hastanın ilac kayıtlarını gör
  static Future<List<dynamic>> getIlacKayitlari(int ilacId) async {
    final token = await _getToken();
    final url = Uri.parse('$baseUrl/doktor/ilaclar/$ilacId/kaydi');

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
      final err = json.decode(response.body);
      throw Exception(err['message'] ?? 'İlaç kayıtları alınamadı');
    }
  }
}
