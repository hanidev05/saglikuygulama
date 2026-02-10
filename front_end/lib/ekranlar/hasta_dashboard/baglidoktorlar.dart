import 'package:flutter/material.dart';
import '/services/hasta_bagservice.dart';

class BagliDoktorlarSayfasi extends StatefulWidget {
  const BagliDoktorlarSayfasi({super.key});

  @override
  State<BagliDoktorlarSayfasi> createState() => _BagliDoktorlarSayfasiState();
}

class _BagliDoktorlarSayfasiState extends State<BagliDoktorlarSayfasi> {
  bool _loading = true;
  List<Map<String, dynamic>> _doktorlar = [];

  @override
  void initState() {
    super.initState();
    _fetchBagliDoktorlar();
  }

  Future<void> _fetchBagliDoktorlar() async {
    setState(() => _loading = true);
    try {
      final doktorlar = await getBagliDoktorlar();
      setState(() {
        _doktorlar = doktorlar;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bağlı Doktorlar')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _doktorlar.isEmpty
          ? const Center(child: Text('Henüz bağlı doktor yok'))
          : ListView.builder(
              itemCount: _doktorlar.length,
              itemBuilder: (context, index) {
                final d = _doktorlar[index];
                return ListTile(
                  leading: const Icon(Icons.medical_services_outlined),
                  title: Text(d['d_isim'] ?? 'İsim yok'),
                  subtitle: Text(d['uzmanlik'] ?? 'Uzmanlık yok'),
                );
              },
            ),
    );
  }
}
