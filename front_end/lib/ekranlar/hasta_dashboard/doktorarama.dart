import 'package:flutter/material.dart';
import '/services/hasta_dgoruntule.dart'; // ← doğru servis
import '/services/siniflar.dart'; // Doktor modeli burada

class DoktorAraModal extends StatefulWidget {
  const DoktorAraModal({super.key});

  @override
  State<DoktorAraModal> createState() => _DoktorAraModalState();
}

class _DoktorAraModalState extends State<DoktorAraModal> {
  final HastaDoktorService _doktorService = HastaDoktorService();

  String search = '';
  String? selectedUzmanlik;
  bool loading = true;
  Set<int> istekGonderilenler = {};

  List<Doktor> doktorlar = [];

  @override
  void initState() {
    super.initState();
    _loadDoktorlar();
  }

  Future<void> _loadDoktorlar() async {
  try {
    
    final data = await _doktorService.getUygunDoktorlar();

    
    final talepEdilenler = await _doktorService.getHastaTalepleri(); 
   

    setState(() {
      istekGonderilenler = talepEdilenler.toSet();
     
      doktorlar = data.where((d) => !istekGonderilenler.contains(d.dId)).toList();
      loading = false;
    });
  } catch (e) {
    loading = false;
    debugPrint('❌ Doktor yükleme hatası: $e');
  }
}

  @override
  Widget build(BuildContext context) {
    final uniqueUzmanliklar = doktorlar
        .map((d) => d.uzmanlik)
        .whereType<String>()
        .toSet()
        .toList();

    final filtered = doktorlar.where((d) {
      final matchSearch =
          d.isim.toLowerCase().contains(search.toLowerCase());
      final matchUzmanlik =
          selectedUzmanlik == null || d.uzmanlik == selectedUzmanlik;
      return matchSearch && matchUzmanlik;
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Color(0xFFF5FAFF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _dragHandle(),
          _searchField(),
          const SizedBox(height: 12),
          _filterButton(uniqueUzmanliklar),
          const SizedBox(height: 16),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : _doktorList(filtered),
          ),
          _taleplerButton(),
          const SizedBox(height: 12)
        ],
      ),
    );
  }
Widget _taleplerButton() {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      icon: const Icon(Icons.list_alt),
      label: const Text("Gönderilen Talepler"),
      onPressed: () async {
        try {
          // Hasta tarafından gönderilmiş talepler: BaglantiTalep objeleri
          final giden = await _doktorService.getHastaTalepleri3();

          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) {
              return StatefulBuilder(
                builder: (context, setModalState) {
                  return Container(
                    height: MediaQuery.of(context).size.height * 0.75,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5FAFF),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const Text(
                          "Giden Talepler",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: giden.isEmpty
                              ? const Center(child: Text("Giden bağlantı talebi yok"))
                              : ListView.separated(
                                  itemCount: giden.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                                  itemBuilder: (_, i) {
                                    final d = giden[i];
                                    return Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.9),
                                        borderRadius: BorderRadius.circular(18),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.blue.withOpacity(0.08),
                                            blurRadius: 12,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.person, color: Color(0xFF1565C0)),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  d.dIsim,
                                                  style: const TextStyle(
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 15),
                                                ),
                                                Text(
                                                  '', 
                                                  style: TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.blueGrey.shade600),
                                                ),
                                              ],
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () async {
                                              final confirm = await showDialog<bool>(
                                                context: context,
                                                builder: (_) => AlertDialog(
                                                  title: const Text('Talebi Sil'),
                                                  content: const Text('Silmek istediğinizden emin misiniz?'),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.pop(context, false),
                                                      child: const Text('Hayır'),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () => Navigator.pop(context, true),
                                                      child: const Text('Evet'),
                                                    ),
                                                  ],
                                                ),
                                              );

                                              if (confirm == true) {
                                                try {
                                                  
                                                  await _doktorService.baglantiTalepSil(d.tId);

                                                  setModalState(() {
                                                    giden.removeAt(i);
                                                    istekGonderilenler.remove(d.dId);
                                                  });

                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Talep başarıyla silindi')),
                                                  );
                                                } catch (e) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text('Talep silinemedi: $e')),
                                                  );
                                                }
                                              }
                                            },
                                            child: const Text('Kaldır'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Talepler yüklenemedi: $e')),
          );
        }
      },
    ),
  );
}

  Widget _searchField() {
    return TextField(
      onChanged: (v) => setState(() => search = v),
      decoration: InputDecoration(
        hintText: "Doktor adı ara",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _filterButton(List<String> uzmanliklar) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        icon: const Icon(Icons.filter_list),
        label: Text(selectedUzmanlik ?? "Uzmanlığa göre filtrele"),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (_) => ListView(
              padding: const EdgeInsets.all(12),
              children: [
                ListTile(
                  title: const Text("Tümü"),
                  onTap: () {
                    setState(() => selectedUzmanlik = null);
                    Navigator.pop(context);
                  },
                ),
                ...uzmanliklar.map(
                  (u) => ListTile(
                    title: Text(u),
                    onTap: () {
                      setState(() => selectedUzmanlik = u);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _doktorList(List<Doktor> list) {
    if (list.isEmpty) {
      return const Center(child: Text("Doktor bulunamadı"));
    }

    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final d = list[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.person, color: Color(0xFF1565C0)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.isim,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      d.uzmanlik ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
  onPressed: istekGonderilenler.contains(d.dId)
      ? null // buton disable
      : () async {
          try {
            await _doktorService.baglantiIstegiGonder(d.dId);
            setState(() {
              istekGonderilenler.add(d.dId); // isteği gönderdik, butonu disable et
            });
            Navigator.pop(context);
          } catch (e) {
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('İstek gönderilemedi: $e')),
            );
          }
        },
  child: Text(
    istekGonderilenler.contains(d.dId) ? "İstek Gönderildi" : "İstek Gönder",
  ),
),
            ],
          ),
        );
      },
    );
  }

  Widget _dragHandle() {
    return Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade400,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
