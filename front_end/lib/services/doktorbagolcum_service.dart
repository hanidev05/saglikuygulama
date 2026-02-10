import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
class DoktorBagOlcumService {
  static String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";
  final String token;

  DoktorBagOlcumService({required this.token});

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };


  Future<Map<String, dynamic>> getHastaOlcumler(int hId) async {
    print('GET Hasta ölçümleri -> hId: $hId');

    final response = await http.get(
      Uri.parse('$baseUrl/doktor/hasta/$hId/olcumler'),
      headers: _headers,
    );

    print('Status: ${response.statusCode}');
    print(' Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data; // data['kanBasinc'], data['kanSeker'], vb
    } else if (response.statusCode == 403) {
      throw Exception('Bu hastaya erişiminiz yok');
    } else if (response.statusCode == 404) {
      throw Exception('Hasta veya doktor bulunamadı');
    } else {
      throw Exception('Ölçümler alınamadı: ${response.statusCode}');
    }
  }


  Future<List<dynamic>> getKanBasinclari(int hId) async {
    final olcumler = await getHastaOlcumler(hId);
    return olcumler['kanBasinc'] ?? [];
  }

 
  Future<List<dynamic>> getKanSekerleri(int hId) async {
    final olcumler = await getHastaOlcumler(hId);
    return olcumler['kanSeker'] ?? [];
  }

 
  Future<List<dynamic>> getKilolar(int hId) async {
    final olcumler = await getHastaOlcumler(hId);
    return olcumler['kilolar'] ?? [];
  }

  
  Future<List<dynamic>> getSaturasyonlar(int hId) async {
    final olcumler = await getHastaOlcumler(hId);
    return olcumler['saturasyon'] ?? [];
  }


  Future<List<dynamic>> getSicakliklar(int hId) async {
    final olcumler = await getHastaOlcumler(hId);
    return olcumler['sicaklik'] ?? [];
  }
}
