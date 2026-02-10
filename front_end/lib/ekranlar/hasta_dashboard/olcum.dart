import 'package:flutter/material.dart';
import '/services/olcum_service.dart';

class SaglikVerileriSayfasi extends StatefulWidget {
  final String token;

  const SaglikVerileriSayfasi({Key? key, required this.token})
      : super(key: key);

  @override
  _SaglikVerileriSayfasiState createState() => _SaglikVerileriSayfasiState();
}

class _SaglikVerileriSayfasiState extends State<SaglikVerileriSayfasi> {
  late OlcumService olcumService;

  @override
  void initState() {
    super.initState();
    print('🔧 SaglikVerileriSayfasi başlatılıyor...');
    print(
        '🔑 Token (ilk 20): ${widget.token.substring(0, widget.token.length > 20 ? 20 : widget.token.length)}...');
    olcumService = OlcumService(token: widget.token);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('📱 Widget build edildi, boyutlar kontrol ediliyor...');
    });
  }

  @override
  Widget build(BuildContext context) {
    print('🔄 SaglikVerileriSayfasi build çağrıldı');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sağlık Verileri'),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFe0f7fa), Color(0xFF80deea)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildOlcumCard(
                title: 'Kan Basınçları',
                color: Colors.blue.shade400,
                icon: Icons.monitor_heart,
                getOlcumler: olcumService.getKanBasinclari,
                addOlcum: (data) => olcumService.addKanBasinclari(
                  sistolic: data['sistolic'].toInt(),
                  diyastolic: data['diyastolic'].toInt(),
                  nabiz: data['nabiz'].toInt(),
                ),
                fields: [
                  {'label': 'Sistolik', 'key': 'sistolic'},
                  {'label': 'Diyastolik', 'key': 'diyastolic'},
                  {'label': 'Nabız', 'key': 'nabiz'},
                ],
              ),

              _buildOlcumCard(
                title: 'Kan Şekeri',
                color: Colors.teal.shade400,
                icon: Icons.bloodtype,
                getOlcumler: olcumService.getKanSekeri,
                addOlcum: (data) => olcumService.addKanSekeri(
                  degerMgDl: data['deger_mg_dl'].toInt(),
                ),
                fields: [
                  {'label': 'Değer (mg/dL)', 'key': 'deger_mg_dl'},
                ],
              ),

              _buildOlcumCard(
                title: 'Satürasyonlar',
                color: Colors.cyan.shade400,
                icon: Icons.air,
                getOlcumler: olcumService.getSatursayon,
                addOlcum: (data) => olcumService.addSatursayon(
                  yuzdeDegeri: data['yuzde_degeri'].toInt(),
                ),
                fields: [
                  {'label': 'Yüzde Değeri (%)', 'key': 'yuzde_degeri'},
                ],
              ),

              _buildOlcumCard(
                title: 'Sıcaklıklar',
                color: Colors.orange.shade400,
                icon: Icons.thermostat,
                getOlcumler: olcumService.getSicakliklar,
                addOlcum: (data) => olcumService.addSicaklik(
                  sicaklik: data['sicaklik'].toDouble(),
                ),
                fields: [
                  {'label': 'Sıcaklık (°C)', 'key': 'sicaklik'},
                ],
              ),

              _buildOlcumCard(
                title: 'Kilolar',
                color: Colors.indigo.shade400,
                icon: Icons.monitor_weight,
                getOlcumler: olcumService.getKilolar,
                addOlcum: (data) => olcumService.addKilo(
                  kilo: data['kilo'].toDouble(),
                ),
                fields: [
                  {'label': 'Kilo (kg)', 'key': 'kilo'},
                ],
              ),

              // DEBUG BUTONU
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: ElevatedButton(
                  onPressed: () {
                    print('🐛 DEBUG: Tüm kartlar yenileniyor...');
                    setState(() {});
                  },
                  child: Text('Refresh'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOlcumCard({
    required String title,
    required Color color,
    required IconData icon,
    required Future<List<dynamic>> Function() getOlcumler,
    required Function(Map<String, dynamic>) addOlcum,
    required List<Map<String, String>> fields,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => _showOlcumDialog(
            title: title,
            getOlcumler: getOlcumler,
            addOlcum: addOlcum,
            fields: fields,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 4),
                      FutureBuilder<List<dynamic>>(
                        future: getOlcumler(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                            final count = snapshot.data!.length;
                            return Text(
                              '$count ölçüm kaydedildi',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                            );
                          }
                          return Text(
                            'Henüz ölçüm yok',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                // TREND BUTONU KALDIRILDI
                IconButton(
                  icon: Icon(Icons.arrow_forward_ios, color: Colors.white),
                  tooltip: 'Ölçümleri Göster/Ekle',
                  onPressed: () => _showOlcumDialog(
                    title: title,
                    getOlcumler: getOlcumler,
                    addOlcum: addOlcum,
                    fields: fields,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showOlcumDialog({
    required String title,
    required Future<List<dynamic>> Function() getOlcumler,
    required Function(Map<String, dynamic>) addOlcum,
    required List<Map<String, String>> fields,
  }) async {
    print('📋 Dialog açılıyor: $title');

    try {
      final olcumler = await getOlcumler();
      print('📋 Dialog için alınan ölçüm sayısı: ${olcumler.length}');

      final Map<String, TextEditingController> controllers = {};
      for (var f in fields) {
        controllers[f['key']!] = TextEditingController();
      }

      await showDialog(
        context: context,
        builder: (_) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...fields.map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(bottom: 15),
                            child: TextField(
                              controller: controllers[f['key']!],
                              keyboardType: TextInputType.numberWithOptions(
                                  decimal: true),
                              decoration: InputDecoration(
                                labelText: f['label'],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        if (olcumler.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Son Ölçümler:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 10),
                              Container(
                                height: 150,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: ListView.builder(
                                  padding: EdgeInsets.all(8),
                                  itemCount: olcumler.length,
                                  itemBuilder: (_, index) {
                                    final item = olcumler[index];
                                    String displayText = '';

                                    if (item.containsKey('sistolic')) {
                                      displayText =
                                          '${item['olcum_tarihi'].split('T')[0]}: ${item['sistolic']}/${item['diyastolic']} (N:${item['nabiz']})';
                                    } else if (item.containsKey('deger_mg_dl')) {
                                      displayText =
                                          '${item['olcum_tarihi'].split('T')[0]}: ${item['deger_mg_dl']} mg/dL';
                                    } else if (item.containsKey('yuzde_degeri')) {
                                      displayText =
                                          '${item['olcum_tarihi'].split('T')[0]}: ${item['yuzde_degeri']}%';
                                    } else if (item.containsKey('sicaklik')) {
                                      displayText =
                                          '${item['olcum_tarihi'].split('T')[0]}: ${item['sicaklik']}°C';
                                    } else if (item.containsKey('kilo')) {
                                      displayText =
                                          '${item['olcum_tarihi'].split('T')[0]}: ${item['kilo']}kg';
                                    }

                                    return ListTile(
                                      title: Text(displayText),
                                      dense: true,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          print('💾 Ölçüm ekleniyor: $title');
                          try {
                            Map<String, dynamic> data = {};
                            for (var f in fields) {
                              final text = controllers[f['key']!]!.text.trim();
                              if (text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${f['label']} boş olamaz!'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }

                              final value = double.tryParse(text);
                              if (value == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '${f['label']} geçerli bir sayı olmalı!'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }

                              data[f['key']!] = value;
                            }

                            await addOlcum(data);
                            print('✅ Ölçüm başarıyla eklendi');

                            Navigator.pop(context);
                            setState(() {});

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$title ölçümü başarıyla eklendi'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            print('❌ Ölçüm ekleme hatası: $e');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Ölçüm eklenemedi: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Text('EKLE'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          minimumSize: Size(120, 50),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          print('❌ Dialog kapatılıyor');
                          Navigator.pop(context);
                        },
                        child: Text('KAPAT', style: TextStyle(color: Colors.red)),
                        style: TextButton.styleFrom(
                          minimumSize: Size(120, 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      print('❌ Dialog hatası: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ölçümler yüklenemedi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
