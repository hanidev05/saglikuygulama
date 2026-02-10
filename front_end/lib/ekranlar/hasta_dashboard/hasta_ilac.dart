import 'package:flutter/material.dart';
import '/services/ilac_service.dart';
import '/services/auth_service.dart';

class IlacScreen extends StatefulWidget {
  const IlacScreen({super.key});

  @override
  State<IlacScreen> createState() => _IlacScreenState();
}

class _IlacScreenState extends State<IlacScreen> {
  late IlacService ilacService;
  List<dynamic> ilaclar = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTokenAndFetchIlaclar();
  }

  Future<void> loadTokenAndFetchIlaclar() async {
    final token = await AuthService.getToken();
    if (token == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    ilacService = IlacService(token: token);
    fetchIlaclar();
  }

  Future<void> fetchIlaclar() async {
    setState(() => isLoading = true);
    try {
      ilaclar = await ilacService.getIlaclar();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("İlaçlar alınamadı: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  void showIlacKayitDialog(Map<String, dynamic> ilac) {
    final notController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${ilac['ilac_adi']} - Alım Kaydı Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: notController,
              decoration: const InputDecoration(labelText: 'Not (opsiyonel)'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Alım Tarihi: ${selectedDate.toLocal().toString().split(' ')[0]}',
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => selectedDate = picked);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ilacService.addIlacKayit(
                  ilac['ilac_id'],
                  selectedDate,
                  ilacNotu: notController.text.trim(),
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alım kaydı eklendi')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Alım kaydı eklenemedi: $e')),
                );
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void showIlacDialog({Map<String, dynamic>? ilac}) {
    final isimController = TextEditingController(text: ilac?['ilac_adi'] ?? '');
    final dozController = TextEditingController(
      text: ilac?['doz']?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(ilac != null ? 'İlaç Güncelle' : 'Yeni İlaç Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: isimController,
              decoration: const InputDecoration(labelText: 'İsim'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: dozController,
              decoration: const InputDecoration(labelText: 'Doz'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final isim = isimController.text.trim();
              final doz = dozController.text.trim();
              if (isim.isEmpty || doz.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("İsim ve doz boş olamaz!")),
                );
                return;
              }

              try {
                if (ilac != null) {
                  await ilacService.updateIlac(ilac['ilac_id'], isim, doz);
                } else {
                  await ilacService.addIlac(isim, doz);
                }
                Navigator.pop(context);
                fetchIlaclar();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("İlaç eklenemedi/güncellenemedi: $e")),
                );
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  Widget buildTable() {
    if (ilaclar.isEmpty) {
      return Center(
        child: Text(
          "İlacınız henüz yok",
          style: TextStyle(color: Colors.white70, fontSize: 18),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: 400), // Yeterli genişlik
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: DataTable(
              headingRowColor: MaterialStateProperty.resolveWith<Color>(
                (states) => Colors.blue.shade600,
              ),
              headingTextStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              dataRowColor: MaterialStateProperty.resolveWith<Color>(
                (states) => Colors.white,
              ),
              dataTextStyle: const TextStyle(color: Colors.black87),
              dividerThickness: 1,
              columns: const [
                DataColumn(label: Text("İlaç Adı")),
                DataColumn(label: Text("Doz")),
                DataColumn(label: Text("İşlemler")),
              ],
              rows: ilaclar.map((ilac) {
                return DataRow(
                  cells: [
                    DataCell(Text(ilac['ilac_adi'] ?? '')),
                    DataCell(Text(ilac['doz']?.toString() ?? '')),
                    DataCell(
                      Row(
                        children: [
                          // 1. Düzenle
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            color: Colors.blue.shade700,
                            onPressed: () => showIlacDialog(ilac: ilac),
                          ),
                          // 2. Alım Kaydı Ekle
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 20,
                            ),
                            color: Colors.green.shade700,
                            tooltip: 'Alım Kaydı Ekle',
                            onPressed: () => showIlacKayitDialog(ilac),
                          ),
                          // 3. Son Alımı Göster
                          IconButton(
                            icon: const Icon(Icons.remove_red_eye, size: 20),
                            color: Colors.orange.shade700,
                            tooltip: 'Son Alımı Göster',
                            onPressed: () async {
                              final sonAlim = await ilacService
                                  .getSonAlimTarihi(ilac['ilac_id']);
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text('${ilac['ilac_adi']} - Son Alım'),
                                  content: Text('Son alım tarihi: $sonAlim'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Kapat'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İlaçlar')),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6DD5FA), Color(0xFF2980B9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: fetchIlaclar,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: buildTable(),
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showIlacDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
