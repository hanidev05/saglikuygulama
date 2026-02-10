import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'siniflar.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';


// lib/models/baglanti_talep.dart
class BaglantiTalep {
  final int tId;
  final int hId;
  final int dId;
  final int bId; // <- Ekledik
  final String durum;
  final String talepTarihi;
  final String hIsim;
  final String hCinsiyet;
  final String dIsim;
  final String dUzmanlik;

  BaglantiTalep({
    required this.tId,
    required this.hId,
    required this.dId,
    required this.bId, // <- constructora ekledik
    required this.durum,
    required this.talepTarihi,
    required this.hIsim,
    required this.hCinsiyet,
    required this.dIsim,
    required this.dUzmanlik,
  });

  factory BaglantiTalep.fromJson(Map<String, dynamic> json) {
    return BaglantiTalep(
      tId: json['t_id'] ?? 0,
      hId: json['h_id'] ?? 0,
      dId: json['d_id'] ?? 0,
      bId: json['b_id'] ?? 0, // <- JSON’dan geliyor
      durum: json['durum'] ?? '',
      talepTarihi: json['talep_tarihi'] ?? '',
      hIsim: json['h_isim'] ?? '',
      hCinsiyet: json['cinsiyet'] ?? '',
      dIsim: json['d_isim'] ?? 'İsim yok',
      dUzmanlik: json['uzmanlik'] ?? '',
    );
  }
}


class HastaDoktorService {
  String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";

  /// SharedPref'ten token çekiyoruz
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  /// GET: Hastaya bağlı OLMAYAN doktorları getir
  Future<List<Doktor>> getUygunDoktorlar() async {
    final token = await _getToken();

    if (token == null) {
      throw Exception('Token bulunamadı');
    }

    

    final response = await http.get(
      Uri.parse('$baseUrl/hasta/doktorlar'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print(' Status: ${response.statusCode}');
    print(' Body: ${response.body}');

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      final doktorlar = data
          .map((json) => Doktor.fromJson(json))
          .toList();

      print(' Doktor sayısı: ${doktorlar.length}');
      return doktorlar;
    } else {
      throw Exception(
        'Doktorlar alınamadı: ${response.statusCode}',
      );
    }
  }

  /// Hasta bir doktora bağlantı isteği gönderir
Future<void> baglantiIstegiGonder(int doktorId) async {
  final token = await _getToken();
  if (token == null) {
    throw Exception('Token bulunamadı');
  }

  final url = Uri.parse('$baseUrl/hasta/doktorlar/$doktorId/baglanti');

  print(' Bağlantı isteği gönderiliyor -> doktorId: $doktorId');

  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  print(' POST Status: ${response.statusCode}');
  print(' POST Body: ${response.body}');

  if (response.statusCode == 201) {
   
  } else if (response.statusCode == 400) {
    // Örneğin daha önce istek atılmış
    final err = jsonDecode(response.body);
    throw Exception(err['message'] ?? 'Bu doktora zaten istek göndermişsiniz');
  } else if (response.statusCode == 404) {
    throw Exception('Hasta veya doktor bulunamadı');
  } else {
    throw Exception('Bağlantı isteği gönderilemedi');
  }
}
/// GET: Hastanın daha önce gönderdiği bağlantı taleplerini al
/// 
Future<List<BaglantiTalep>> getHastaTalepleri3() async {
  final token = await _getToken();
  if (token == null) throw Exception('Token bulunamadı');

  final response = await http.get(
    Uri.parse('$baseUrl/hasta/doktorlar/talepler'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    final List data = jsonDecode(response.body);
    return data.map((json) => BaglantiTalep.fromJson(json)).toList();
  } else {
    throw Exception('Talepler alınamadı: ${response.statusCode}');
  }
}
Future<List<int>> getHastaTalepleri() async {
  final token = await _getToken();
  if (token == null) {
    throw Exception('Token bulunamadı');
  }

  print(' GET Hasta talepleri');

  final response = await http.get(
    Uri.parse('$baseUrl/hasta/doktorlar/talepler'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  print('Status: ${response.statusCode}');
  print(' Body: ${response.body}');

  if (response.statusCode == 200) {
    final List data = jsonDecode(response.body);
    // Sadece doktor ID'lerini liste olarak döndür
    return data.map<int>((json) => json['d_id'] as int).toList();
  } else {
    throw Exception('Hasta talepleri alınamadı: ${response.statusCode}');
  }
}
Future<List<Doktor>> getHastaTalepleri2() async {
  final token = await _getToken();
  if (token == null) throw Exception('Token bulunamadı');

  final response = await http.get(
    Uri.parse('$baseUrl/hasta/doktorlar/talepler'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    final List data = jsonDecode(response.body);
    return data.map((json) => Doktor.fromJson(json)).toList();
  } else {
    throw Exception('Talepler alınamadı: ${response.statusCode}');
  }
}
 /// DELETE: Hasta bir bağlantı talebini siler
  Future<void> baglantiTalepSil(int tId) async {
    final token = await _getToken();
    if (token == null) throw Exception('Token bulunamadı');

    final response = await http.delete(
      Uri.parse('$baseUrl/hasta/doktorlar/talepler/$tId'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      print(' Bağlantı talebi silindi');
    } else if (response.statusCode == 404) {
      throw Exception('Talep bulunamadı');
    } else {
      throw Exception('Talep silinemedi: ${response.statusCode}');
    }
  }
}
