import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import 'giris_ve_Login.dart';
import '../services/auth_service.dart';

// AdminPanel
class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => AdminPanelState();
}

class AdminPanelState extends State<AdminPanel> {
  bool showDoctors = true; // Switch: true = doktor, false = hasta
  int? selectedId; // Seçili satırın ID'si
  List<Map<String, dynamic>> dataList = [];
  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      if (showDoctors) {
        dataList = await AdminService.getDoctors();
      } else {
        dataList = await AdminService.getPatients();
      }

      // Tüm null değerleri güvenli hale getir
      dataList = dataList.map((item) {
        return {
          'id': item['id'] ?? item['h_id'] ?? item['d_id'] ?? 0,
          'name': item['d_isim'] ?? item['h_isim'] ?? 'Ad yok',
          'uzmanlik': item['uzmanlik'] ?? 'Belirtilmemiş',
          'onaylanmis_mi': item['onaylanmis_mi'] ?? 0,
          'cinsiyet': item['cinsiyet'] ?? 'Bilinmiyor',
          'boy': item['boy']?.toString() ?? '-',
        };
      }).toList();

      setState(() {});
    } catch (e) {
      print("Fetch hatası: $e");
    }
  }

  Future<void> approveDoctor(int id) async {
    // API çağrısı yap, doktoru onayla
    await AdminService.approveDoctor(id);
    fetchData(); // Listeyi güncelle
  }

  Future<void> rejectDoctor(int id) async {
    await AdminService.rejectDoctor(id);
    fetchData();
  }

  Future<void> deleteUser(int id, bool isDoctor) async {
    await AdminService.deleteUser(id, isDoctor);
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false,
        title: const Text("Admin Paneli"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const GirisEkrani()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: SweepGradient(
            colors: [
              const Color.fromARGB(153, 228, 224, 224),
              const Color.fromARGB(255, 11, 110, 191),
            ],
            center: Alignment.topRight,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Görüntülenenler: ${showDoctors ? 'Doktorlar' : 'Hastalar'}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Switch(
                    value: showDoctors,
                    onChanged: (val) {
                      setState(() {
                        showDoctors = val;
                        selectedId = null; // Seçimi sıfırla
                        fetchData(); // Yeni listeyi fetch et
                      });
                    },
                    activeThumbColor: Colors.greenAccent,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: dataList.length,
                itemBuilder: (context, index) {
                  final item = dataList[index];
                  final isSelected = selectedId == item['id'];
                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: Colors.blue.withOpacity(0.3),
                    title: Text(item['name']),
                    subtitle: showDoctors
                        ? RichText(
                            text: TextSpan(
                              text:
                                  'Cinsiyet: ${item['cinsiyet']} | Uzmanlık: ${item['uzmanlik']} - Durum: ',
                              style: TextStyle(color: Colors.white),
                              children: [
                                TextSpan(
                                  text: item['onaylanmis_mi'] == 1
                                      ? 'Onaylı'
                                      : item['onaylanmis_mi'] == -1
                                      ? 'Reddedildi'
                                      : 'Beklemede',
                                  style: TextStyle(
                                    color: item['onaylanmis_mi'] == 1
                                        ? const Color.fromARGB(255, 47, 178, 10)
                                        : item['onaylanmis_mi'] == -1
                                        ? Colors.redAccent
                                        : Colors.purple,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Text(
                            'Cinsiyet: ${item['cinsiyet']} - Boy: ${item['boy']}',
                          ),

                    onTap: () {
                      setState(() {
                        selectedId = item['id'];
                      });
                    },
                  );
                },
              ),
            ),
            if (selectedId != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 20,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (showDoctors)
                      ElevatedButton(
                        onPressed: () => approveDoctor(selectedId!),
                        child: Text('Onayla'),
                      ),
                    if (showDoctors)
                      ElevatedButton(
                        onPressed: () => rejectDoctor(selectedId!),
                        child: Text('Reddet'),
                      ),
                    ElevatedButton(
                      onPressed: () => deleteUser(selectedId!, showDoctors),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: Text('Sil'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
