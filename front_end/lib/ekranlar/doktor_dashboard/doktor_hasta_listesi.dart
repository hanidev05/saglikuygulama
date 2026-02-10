import 'package:flutter/material.dart';
import '/services/doktorbagolcum_service.dart';

class D_HastaOlcumlerSayfasi extends StatefulWidget {
  final int hastaId;
  final String token;

  const D_HastaOlcumlerSayfasi({super.key, required this.hastaId, required this.token});

  @override
  State<D_HastaOlcumlerSayfasi> createState() => _HastaOlcumlerSayfasiState();
}

class _HastaOlcumlerSayfasiState extends State<D_HastaOlcumlerSayfasi> {
  late DoktorBagOlcumService _service; // ✅ Düzeltildi
  bool _loading = true;
  Map<String, List<dynamic>> _olcumler = {};

  @override
  void initState() {
    super.initState();
    _service = DoktorBagOlcumService(token: widget.token);
    _fetchOlcumler();
  }

  Future<void> _fetchOlcumler() async {
    setState(() => _loading = true);
    try {
      final kanBasinc = await _service.getKanBasinclari(widget.hastaId);
      final kanSeker = await _service.getKanSekerleri(widget.hastaId);
      final kilolar = await _service.getKilolar(widget.hastaId);
      final saturasyon = await _service.getSaturasyonlar(widget.hastaId);
      final sicaklik = await _service.getSicakliklar(widget.hastaId);

      setState(() {
        _olcumler = {
          'Kan Basıncı': kanBasinc,
          'Kan Şekeri': kanSeker,
          'Kilo': kilolar,
          'Saturasyon': saturasyon,
          'Sıcaklık': sicaklik,
        };
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _olcumList(String title, List<dynamic> data) {
    if (data.isEmpty) return const Text('Veri yok');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        children: data.map((e) {
          return ListTile(
            title: Text(
                e.keys.where((k) => k != 'olcum_tarihi').map((k) => '$k: ${e[k]}').join(', ')),
            subtitle: Text('Tarih: ${e['olcum_tarihi'] ?? '-'}'),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasta Ölçümleri'),
        backgroundColor: Colors.deepPurple,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: _olcumler.entries
                    .map((entry) => _olcumList(entry.key, entry.value))
                    .toList(),
              ),
            ),
    );
  }
}
