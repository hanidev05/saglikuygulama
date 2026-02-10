import 'package:flutter/material.dart';
import '/services/olustur_api.dart';

class Olustur extends StatefulWidget {
  const Olustur({super.key});

  @override
  State<Olustur> createState() => _OlusturState();
}

class _OlusturState extends State<Olustur> {
  bool isDoctor = false;
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController birthCtrl = TextEditingController();
  final TextEditingController genderCtrl = TextEditingController();
  final TextEditingController heightCtrl = TextEditingController();
  final TextEditingController weightCtrl = TextEditingController();
  final TextEditingController specialtyCtrl = TextEditingController();
  Future<void> _hesapOlustur() async {
  String formattedBirth = '';

  // 1️⃣ Zorunlu alanlar
  if (emailCtrl.text.isEmpty ||
      passwordCtrl.text.isEmpty ||
      nameCtrl.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Email, şifre ve ad soyad boş bırakılamaz!"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  // 2️⃣ Cinsiyet kontrolü
  String cinsiyet = genderCtrl.text.trim().toUpperCase();
  if (cinsiyet != "ERKEK" && cinsiyet != "KADIN") {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Cinsiyet sadece ERKEK veya KADIN olmalı!"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  // 3️⃣ Doktor → uzmanlık zorunlu
  if (isDoctor && specialtyCtrl.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Uzmanlık alanı boş bırakılamaz!"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  // 4️⃣ Hasta → boy, kilo, doğum tarihi
  if (!isDoctor) {
    int? boy = int.tryParse(heightCtrl.text);
    double? kilo = double.tryParse(weightCtrl.text);

    if (boy == null || kilo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Boy ve kilo sayısal olmalı!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    List<String> parts = birthCtrl.text.split('.');
    if (parts.length == 3) {
      formattedBirth =
          '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Doğum tarihi formatı DD.MM.YYYY olmalı!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
  }

  // 5️⃣ API çağrısı
  final result = await ApiService.registerUser(
    isDoctor: isDoctor,
    email: emailCtrl.text.trim(),
    password: passwordCtrl.text,
    name: nameCtrl.text.trim(),
    birth: formattedBirth,
    cinsiyet: cinsiyet, // 🔥 ÖNEMLİ
    height: heightCtrl.text,
    weight: weightCtrl.text,
    specialty: specialtyCtrl.text.trim(),
  );

  // 6️⃣ Sonuç
  if (result['success']) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Başarılı!'),
        content: Text('Hesabınız başarıyla oluşturuldu.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text('Giriş Yap'),
          ),
        ],
      ),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message']),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(20, 20, 20, 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: Duration(seconds: 3),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.blueAccent),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'Geri',
                      style: TextStyle(
                        color: Colors.deepPurpleAccent,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hesap Türü: ${isDoctor ? 'Doktor' : 'Hasta'}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Switch(
                      value: isDoctor,
                      onChanged: (val) => setState(() => isDoctor = val),
                    ),
                  ],
                ),
                TextField(
                  controller: emailCtrl,
                  decoration: InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: passwordCtrl,
                  decoration: InputDecoration(labelText: 'Şifre'),
                ),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: 'Ad Soyad'),
                ),
                TextField(
                    controller: genderCtrl,
                    decoration: InputDecoration(labelText: 'Cinsiyet'),
                  ),
                if (!isDoctor) ...[
                  TextField(
                    controller: birthCtrl,
                    decoration: InputDecoration(labelText: 'Doğum Tarihi'),
                  ),
                  
                  TextField(
                    controller: heightCtrl,
                    decoration: InputDecoration(labelText: 'Boy'),
                  ),
                  TextField(
                    controller: weightCtrl,
                    decoration: InputDecoration(labelText: 'Kilo'),
                  ),
                ],
                if (isDoctor)
                  TextField(
                    controller: specialtyCtrl,
                    decoration: InputDecoration(labelText: 'Uzmanlık'),
                  ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.13),
                ElevatedButton(
                  onPressed: _hesapOlustur,
                  style: ElevatedButton.styleFrom(
                    shape: StadiumBorder(
                      side: BorderSide(color: Colors.white, width: 2),
                    ),
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Hesap Oluştur'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
