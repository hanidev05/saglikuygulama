import 'package:flutter/material.dart';
import '../../services/doktor_ilacservice.dart';

class DoktorHastaIlacSayfasi extends StatefulWidget {
  final int hastaId;
  final String token; // sadece navigasyon için, servis zaten token alıyor

  const DoktorHastaIlacSayfasi({
    super.key,
    required this.hastaId,
    required this.token,
  });

  @override
  State<DoktorHastaIlacSayfasi> createState() => _DoktorHastaIlacSayfasiState();
}

class _DoktorHastaIlacSayfasiState extends State<DoktorHastaIlacSayfasi> {
  bool _loading = true;
  List<dynamic> _ilaclar = [];

  @override
  void initState() {
    super.initState();
    _fetchIlaclar();
  }

  Future<void> _fetchIlaclar() async {
    setState(() => _loading = true);
    try {
      final ilaclar = await DoktorIlacService.getHastalarinIlaclari();
      // Hasta bazlı filtreleme
      setState(() {
        _ilaclar = ilaclar.where((i) => i['h_id'] == widget.hastaId).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _ilacCard(Map<String, dynamic> ilac) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(ilac['ilac_adi'] ?? 'İlaç adı yok'),
        subtitle: Text(
          'Doz: ${ilac['doz'] ?? '-'}\nBaşlangıç: ${ilac['baslangic_tarih'] ?? '-'}\nBitiş: ${ilac['bitis_tarih'] ?? '-'}\nAktif: ${ilac['aktif_mi'] == 1 ? 'Evet' : 'Hayır'}',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'Sil') {
              await _deleteIlac(ilac['ilac_id']);
            } else if (value == 'Kayıtlar') {
              _showIlacKayitlari(ilac['ilac_id']);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'Kayıtlar',
              child: Text('İlaç Kayıtları'),
            ),
            const PopupMenuItem(value: 'Sil', child: Text('Sil')),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteIlac(int ilacId) async {
    try {
      await DoktorIlacService.deleteIlac(ilacId);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('İlaç silindi')));
      _fetchIlaclar();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Silme hatası: $e')));
    }
  }

  void _showIlacKayitlari(int ilacId) async {
    try {
      final kayitlar = await DoktorIlacService.getIlacKayitlari(ilacId);

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => Container(
          height: MediaQuery.of(context).size.height * 0.6,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Divider(
                  thickness: 3,
                  color: Colors.grey,
                  indent: 120,
                  endIndent: 120,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'İlaç Kayıtları',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: kayitlar.isEmpty
                    ? const Center(child: Text('Kayıt bulunamadı'))
                    : ListView.builder(
                        itemCount: kayitlar.length,
                        itemBuilder: (context, index) {
                          final k = kayitlar[index];
                          return ListTile(
                            title: Text('Not: ${k['ilac_notu'] ?? '-'}'),
                            subtitle: Text('Tarih: ${k['alis_tarihi'] ?? '-'}'),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Kayıtları alırken hata: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hastanın İlaçları'),
        backgroundColor: const Color.fromARGB(255, 156, 137, 188),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _ilaclar.isEmpty
          ? const Center(child: Text('İlaç bulunamadı'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _ilaclar.length,
              itemBuilder: (context, index) => _ilacCard(_ilaclar[index]),
            ),
    );
  }
}
