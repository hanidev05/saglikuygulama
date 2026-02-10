import 'package:flutter/material.dart';
import '../../services/doktor_baglanti_service.dart';
import 'doktor_hasta_listesi.dart';
import '../../services/hasta_dgoruntule.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'doktor_ilac.dart';


class DoktorBaglantilar extends StatefulWidget {
  const DoktorBaglantilar({super.key});

  @override
  State<DoktorBaglantilar> createState() => _DoktorBaglantilarState();
}

class _DoktorBaglantilarState extends State<DoktorBaglantilar> {
  final DoktorBaglantiService _service = DoktorBaglantiService();
  bool _loading = true;

  List<BaglantiTalep> _talepler = [];
  List<BaglantiTalep> _kabulEdilenler = [];

  @override
  void initState() {
    super.initState();
    _fetchTalepler();
  }

  Future<void> _fetchTalepler() async {
    setState(() => _loading = true);
    try {
      final talepler = await _service.getGelenTalepler();
      setState(() {
        _talepler = talepler.where((t) => t.durum == 'BEKLEMEDE').toList();
        _kabulEdilenler = talepler.where((t) => t.durum == 'KABUL').toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _kabulEt(BaglantiTalep talep) async {
    try {
      await _service.kabulEt(talep.tId);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Talep kabul edildi')));
      _fetchTalepler();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  Future<void> _reddet(BaglantiTalep talep) async {
    try {
      await _service.reddet(talep.tId);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Talep reddedildi')));
      _fetchTalepler();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasta Bağlantıları'),
        backgroundColor: Colors.deepPurple,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gelen Talepler',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _talepler.isEmpty
                        ? const Text('Henüz gelen talep yok')
                        : Column(
                            children: _talepler
                                .map((t) => _talepCard(t))
                                .toList(),
                          ),
                    const SizedBox(height: 24),
                    const Text(
                      'Kabul Edilen Hastalar',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _kabulEdilenler.isEmpty
                        ? const Text('Henüz kabul edilmiş hasta yok')
                        : Column(
                            children: _kabulEdilenler
                                .map((t) => _kabulCard(t))
                                .toList(),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  // 🔹 Gelen talepler card
  Widget _talepCard(BaglantiTalep t) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            // İlaç Gör butonu
            SizedBox(
              width: 48,
              child: IconButton(
                icon: const Icon(
                  Icons.medical_services,
                  color: Colors.deepPurple,
                ),
                tooltip: 'İlaç Gör',
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  final token = prefs.getString('token') ?? '';
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DoktorHastaIlacSayfasi(hastaId: t.hId, token: token),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hasta: ${t.hIsim}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('Durum: ${t.durum}'),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () => _kabulEt(t),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () => _reddet(t),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Kabul edilen hastalar card
  // 🔹 Kabul edilen hastalar card
  Widget _kabulCard(BaglantiTalep t) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.green.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            // İlaç Gör butonu
            IconButton(
              icon: const Icon(
                Icons.medical_services,
                color: Colors.deepPurple,
              ),
              tooltip: 'İlaç Gör',
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final token = prefs.getString('token') ?? '';
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        DoktorHastaIlacSayfasi(hastaId: t.hId, token: token),
                  ),
                );
              },
            ),

            const SizedBox(width: 8),

            // Hasta bilgisi
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hasta: ${t.hIsim}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('Durum: ${t.durum}'),
                ],
              ),
            ),

            // Ölçümleri Gör butonu
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  final token = prefs.getString('token') ?? '';
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          D_HastaOlcumlerSayfasi(hastaId: t.hId, token: token),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(80, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'Ölçümleri Gör',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),

            const SizedBox(width: 8),

          
          ],
        ),
      ),
    );
  }

  // 🔹 Talep detay modal
  void _showTalepModal(BaglantiTalep talep) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.65,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFFF5FAFF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dragHandle(),
            const SizedBox(height: 12),
            const Text(
              'Hasta Bilgileri',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            _infoRow('İsim', talep.hIsim),
            _infoRow('Cinsiyet', talep.hCinsiyet),
            _infoRow('Talep Tarihi', talep.talepTarihi),
            const SizedBox(height: 20),
            if (talep.durum == 'BEKLEMEDE')
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('Kabul Et'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () {
                      _kabulEt(talep);
                      Navigator.pop(context);
                    },
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.close),
                    label: const Text('Reddet'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () {
                      _reddet(talep);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text('$title: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _dragHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade400,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
