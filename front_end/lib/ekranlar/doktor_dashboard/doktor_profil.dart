import 'package:flutter/material.dart';
import '/services/doktor_service.dart'; // DoktorProfilService

class DoktorProfil extends StatefulWidget {
  const DoktorProfil({super.key});

  @override
  State<DoktorProfil> createState() => _DoktorProfilState();
}

class _DoktorProfilState extends State<DoktorProfil> {
  final _nameCtrl = TextEditingController();
  final _uzmanlikCtrl = TextEditingController();

  String cinsiyet = "ERKEK";
  bool loading = true;
  bool editing = false;
  Map<String, dynamic>? doktorBilgi;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchProfil();
    });
  }

  Future<void> fetchProfil() async {
    try {
      final data = await DoktorProfilService.getDoktorProfil();
      doktorBilgi = data;

      _nameCtrl.text = doktorBilgi?["d_isim"] ?? "";
      _uzmanlikCtrl.text = doktorBilgi?["uzmanlik"] ?? "";

      setState(() {
        cinsiyet = doktorBilgi?["cinsiyet"] ?? "ERKEK";
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: $e")),
      );
    }
  }

  Future<void> saveProfil() async {
    try {
      await DoktorProfilService.updateDoktorProfil(
        name: _nameCtrl.text,
        uzmanlik: _uzmanlikCtrl.text,
        cinsiyet: cinsiyet,
      );

      setState(() => editing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profil güncellendi")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Güncelleme hatası: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Doktor Profili"),
        centerTitle: true,
        backgroundColor: Colors.deepPurpleAccent.shade700,
        actions: [
          IconButton(
            icon: Icon(editing ? Icons.save : Icons.edit),
            onPressed: () {
              if (editing) {
                saveProfil();
              } else {
                setState(() => editing = true);
              }
            },
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.deepPurpleAccent.shade100,
              Colors.blue.shade600,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Image.asset(
                'assets/doktor_profil.png',
                height: 250,
                width: 200,
              ),
              const SizedBox(height: 16),
              _input(controller: _nameCtrl, label: "Ad Soyad", icon: Icons.person),
              _input(controller: _uzmanlikCtrl, label: "Uzmanlık", icon: Icons.medical_services),
              const SizedBox(height: 14),
              _cinsiyetDropdown(),
              const SizedBox(height: 20),
              if (!editing)
                Text(
                  "Düzenlemek için sağ üstten kaleme basınız",
                  style: TextStyle(color: Colors.grey[300], fontSize: 12),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            enabled: editing,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            style: const TextStyle(color: Colors.black87),
            decoration: InputDecoration(
              hintText: label,
              prefixIcon: Icon(icon, color: Colors.deepPurpleAccent),
              filled: true,
              fillColor: editing ? Colors.white.withOpacity(0.7) : Colors.white.withOpacity(0.2),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cinsiyetDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Cinsiyet",
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: cinsiyet,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.wc, color: Colors.deepPurple),
            filled: true,
            fillColor: editing ? Colors.white.withOpacity(0.7) : Colors.white.withOpacity(0.2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          items: const [
            DropdownMenuItem(value: "ERKEK", child: Text("Erkek")),
            DropdownMenuItem(value: "KADIN", child: Text("Kadın")),
          ],
          onChanged: editing ? (v) => setState(() => cinsiyet = v!) : null,
        ),
      ],
    );
  }
}
