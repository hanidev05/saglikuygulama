import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
class IlacService {
  String get baseUrl => dotenv.env['BASE_URL'] ?? "http://localhost:3000";
  final String token;

  IlacService({required this.token});

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<List<dynamic>> getIlaclar() async {
    print(' GET İlaçlar');
    final response = await http.get(
      Uri.parse('$baseUrl/hasta/ilaclar'), 
      headers: _headers
    );
    
    print(' GET Status: ${response.statusCode}');
    print('GET Body: ${response.body}');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print(' GET Data: $data');
      return data;
    } else {
      throw Exception('İlaçlar alınamadı: ${response.statusCode}');
    }
  }

  // POST: Yeni ilaç ekle
  Future<void> addIlac(String isim, String doz) async {
    print(' ADD İlaç: $isim, doz: $doz');
    
    // "151mg" -> 151 çevir
    final cleanDoz = doz.replaceAll(RegExp(r'[^0-9]'), '');
    final dozInt = int.tryParse(cleanDoz) ?? 0;
    
    print('Clean doz: $cleanDoz -> $dozInt');
    
    final now = DateTime.now().toIso8601String().split('T')[0];
    final body = {
      'ilac_adi': isim,
      'doz': dozInt,
      'baslangic_tarih': now,
      'bitis_tarih': now,
    };
    
    print('POST Body: $body');
    
    final response = await http.post(
      Uri.parse('$baseUrl/hasta/ilaclar'),
      headers: _headers,
      body: jsonEncode(body),
    );
    
    print(' POST Response: ${response.statusCode} - ${response.body}');
    
    if (response.statusCode != 201) {
      throw Exception('İlaç eklenemedi: ${response.statusCode}');
    }
  }

  // PUT: Mevcut ilacı güncelle
  Future<void> updateIlac(int id, String isim, String doz) async {
    print(' UPDATE İlaç ID: $id, İsim: $isim, Doz: $doz');
    
    // "151mg" -> 151 çevir
    final cleanDoz = doz.replaceAll(RegExp(r'[^0-9]'), '');
    final dozInt = int.tryParse(cleanDoz);
    
    print(' Clean doz: "$doz" -> "$cleanDoz" -> $dozInt');
    
    if (dozInt == null) {
      print('HATA: Doz sayıya çevrilemedi: "$doz"');
      throw Exception('Geçerli bir doz girin (örnek: 100 veya 150mg)');
    }
    
    final now = DateTime.now().toIso8601String().split('T')[0];
    final body = {
      'ilac_adi': isim,
      'doz': dozInt,
      'baslangic_tarih': now,
      'bitis_tarih': now,
    };
    
    print(' PUT Body: $body');
    print(' URL: $baseUrl/hasta/ilaclar/$id');
    
    final response = await http.put(
      Uri.parse('$baseUrl/hasta/ilaclar/$id'),
      headers: _headers,
      body: jsonEncode(body),
    );
    
    print('PUT Response: ${response.statusCode}');
    print(' PUT Body: ${response.body}');
    
    if (response.statusCode != 200) {
      throw Exception('İlaç güncellenemedi: ${response.statusCode} - ${response.body}');
    }
    
    print(' UPDATE başarılı!');
  }
  // ilac_kaydi GET
Future<List<dynamic>> getIlacKayit(int ilacId) async {
  final response = await http.get(
    Uri.parse('$baseUrl/hasta/ilaclar/$ilacId/kaydi'),
    headers: _headers,
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception('İlaç kayıtları alınamadı: ${response.statusCode}');
  }
}

// ilac_kaydi POST
Future<void> addIlacKayit(int ilacId, DateTime alisTarihi, {String? ilacNotu}) async {
  final body = {
    'alis_tarihi': alisTarihi.toIso8601String(),
    'ilac_notu': ilacNotu ?? '',
  };

  final response = await http.post(
    Uri.parse('$baseUrl/hasta/ilaclar/$ilacId/kaydi'),
    headers: _headers,
    body: jsonEncode(body),
  );

  if (response.statusCode != 201) {
    throw Exception('İlaç alım kaydı eklenemedi: ${response.statusCode}');
  }
}
Future<String> getSonAlimTarihi(int ilacId) async {
  try {
    final kayitlar = await getIlacKayit(ilacId); // GET /hasta/ilaclar/:id/kaydi
    if (kayitlar.isEmpty) return 'Henüz alım yok';
    // En son alımı alıyoruz (backend zaten DESC sıralı)
    return kayitlar.first['alis_tarihi'].split('T')[0];
  } catch (e) {
    print(' Son alım alınamadı: $e');
    return 'Hata';
  }
}
}