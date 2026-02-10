import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
class OlcumService {
  String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";
  final String token;

  OlcumService({required this.token});

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  
  Future<List<dynamic>> getKanBasinclari() async {
    final response = await http.get(
      Uri.parse('$baseUrl/hasta/olcum/kan_basinclari'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Kan basınçları yüklenemedi');
    }
  }

  Future<void> addKanBasinclari({
    required int sistolic,
    required int diyastolic,
    required int nabiz,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/hasta/olcum/kan_basinclari'),
      headers: _headers,
      body: jsonEncode({
        'sistolic': sistolic,
        'diyastolic': diyastolic,
        'nabiz': nabiz,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Kan basıncı eklenemedi');
    }
  }

  
  Future<List<dynamic>> getKanSekeri() async {
    final response = await http.get(
      Uri.parse('$baseUrl/hasta/olcum/kan_sekerleri'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Kan şekeri yüklenemedi');
    }
  }

  Future<void> addKanSekeri({required int degerMgDl}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/hasta/olcum/kan_sekerleri'),
      headers: _headers,
      body: jsonEncode({'deger_mg_dl': degerMgDl}),
    );
    if (response.statusCode != 201) {
      throw Exception('Kan şekeri eklenemedi');
    }
  }


  Future<List<dynamic>> getSatursayon() async {
    final response = await http.get(
      Uri.parse('$baseUrl/hasta/olcum/satursayonlar'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Satürasyonlar yüklenemedi');
    }
  }

  Future<void> addSatursayon({required int yuzdeDegeri}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/hasta/olcum/satursayonlar'),
      headers: _headers,
      body: jsonEncode({'yuzde_degeri': yuzdeDegeri}),
    );
    if (response.statusCode != 201) {
      throw Exception('Satürasyon eklenemedi');
    }
  }

  Future<List<dynamic>> getSicakliklar() async {
    final response = await http.get(
      Uri.parse('$baseUrl/hasta/olcum/sicakliklar'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Sıcaklıklar yüklenemedi');
    }
  }

  Future<void> addSicaklik({required double sicaklik}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/hasta/olcum/sicakliklar'),
      headers: _headers,
      body: jsonEncode({'sicaklik': sicaklik}),
    );
    if (response.statusCode != 201) {
      throw Exception('Sıcaklık eklenemedi');
    }
  }

  // ------------------ 5️⃣ Kilolar ------------------
  Future<List<dynamic>> getKilolar() async {
    final response = await http.get(
      Uri.parse('$baseUrl/hasta/olcum/kilolar'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Kilolar yüklenemedi');
    }
  }

  Future<void> addKilo({required double kilo}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/hasta/olcum/kilolar'),
      headers: _headers,
      body: jsonEncode({'kilo': kilo}),
    );
    if (response.statusCode != 201) {
      throw Exception('Kilo eklenemedi');
    }
  }
}
