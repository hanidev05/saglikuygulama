import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '/services/auth_service.dart';

class ProfilSayfasi extends StatefulWidget {
  const ProfilSayfasi({super.key});

  @override
  State<ProfilSayfasi> createState() => _ProfilSayfasiState();
}

class _ProfilSayfasiState extends State<ProfilSayfasi> {
  final _nameCtrl = TextEditingController();
  final _birthCtrl = TextEditingController();
  final _boyCtrl = TextEditingController();
  final _kiloCtrl = TextEditingController();

  String cinsiyet = "ERKEK";
  bool loading = true;
  bool editing = false;

  @override
  void initState() {
    super.initState();
    fetchProfil();
  }

  Future<void> fetchProfil() async {
    final token = await AuthService.getToken();

    final res = await http.get(
      Uri.parse("http://192.168.1.123:3000/hasta/profil"),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(res.body);

    setState(() {
      _nameCtrl.text = data['h_isim'];
      _birthCtrl.text = data['d_tarih'];
      _boyCtrl.text = data['boy'].toString();
      _kiloCtrl.text = data['kilo'].toString();
      cinsiyet = data['cinsiyet'];
      loading = false;
    });
  }

  Future<void> saveProfil() async {
    final token = await AuthService.getToken();

    await http.put(
      Uri.parse("http://192.168.1.123:3000/hasta/profil"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "name": _nameCtrl.text,
        "birth": _birthCtrl.text,
        "cinsiyet": cinsiyet,
        "boy": int.parse(_boyCtrl.text),
        "kilo": double.parse(_kiloCtrl.text),
      }),
    );

    setState(() => editing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profil güncellendi")),
    );
  }

  @override
  Widget build(BuildContext context) {
  if (loading) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  return Scaffold(
    appBar: AppBar(
      title: const Text("Profil Bilgileri"),
      centerTitle: true,
      backgroundColor: Colors.blueAccent,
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
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF6DD5FA),
            Color(0xFF2980B9),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.15), // CAM EFEKT
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: Colors.white24),
  ),
  child: Padding(
  padding: const EdgeInsets.all(20),
  child: Column(
    children: [
      Image.asset(
        'assets/hastaprofil.png',
        height: 300,
        width: 200,
      ),

      _input(
        controller: _nameCtrl,
        label: "Ad Soyad",
        icon: Icons.person,
      ),

      _input(
        controller: _birthCtrl,
        label: "Doğum Tarihi",
        icon: Icons.cake,
      ),

      // 🔽 CİNSİYET (aynı stil)
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Cinsiyet",
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: cinsiyet,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.wc),
                filled: true,
                fillColor: editing ? Colors.white : Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: const [
                DropdownMenuItem(value: "ERKEK", child: Text("Erkek")),
                DropdownMenuItem(value: "KADIN", child: Text("Kadın")),
              ],
              onChanged: editing
                  ? (v) => setState(() => cinsiyet = v!)
                  : null,
            ),
          ],
        ),
      ),

      _input(
        controller: _boyCtrl,
        label: "Boy (cm)",
        icon: Icons.height,
        isNumber: true,
      ),

      _input(
        controller: _kiloCtrl,
        label: "Kilo (kg)",
        icon: Icons.monitor_weight,
        isNumber: true,
      ),

      const SizedBox(height: 20),

      if (!editing)
        Text(
          "Düzenlemek için sağ üstten kaleme basınız",
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
    ],
  ),
),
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
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: editing,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: label,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: editing ? Colors.white : Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    ),
  );
}

}
