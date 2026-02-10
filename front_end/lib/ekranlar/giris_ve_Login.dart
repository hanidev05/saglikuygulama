import 'package:flutter/material.dart';
import 'package:saglik_uyg/ekranlar/olustur.dart';
import '../services/auth_service.dart';
import 'admin_panel.dart';
import 'doktor_panel.dart';
import 'hasta_panel.dart';

class GirisEkrani extends StatelessWidget {
  const GirisEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,

        title: Text(
          "Tıpmedya'ya hoşgeldiniz !",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color.fromARGB(255, 5, 88, 196),
                Color.fromARGB(255, 9, 28, 97),
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            //mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('assets/basitlogo.png', width: 100, height: 200),
              SizedBox(height: MediaQuery.of(context).size.height * 0.007),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginEkrani()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800], 
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      4,
                    ), 
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),

                child: Text("Giriş Yap"),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.077),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Olustur()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[400], 
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      15,
                    ), 
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),

                child: Text("Hesap Oluştur"),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.22),
              Column(
                children: [
                  //Image.asset('assets/Klogo.png', width: 600, height: 60),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                  Text(
                    'Hasan Nizamlı Tarafından oluşturuldu',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 11.2,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//LOGIN EKRANI
class LoginEkrani extends StatefulWidget {
  const LoginEkrani({super.key});
  @override
  State<LoginEkrani> createState() => _LoginEkraniState();
}

class _LoginEkraniState extends State<LoginEkrani> {
  bool loading = false;
  String? error;
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();

  Future<void> login() async {
  if (emailCtrl.text.isEmpty || passwordCtrl.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Email ve şifre boş olamaz")),
    );
    return;
  }

  setState(() => loading = true);

  try {
    final role = await AuthService.login(
      emailCtrl.text,
      passwordCtrl.text,
    );

    if (role == 'HASTA') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HastaPanel()),
      );
    } else if (role == 'DOKTOR') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DoktorPanel()),
      );
    } else if (role == 'ADMIN') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AdminPanel()),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Giriş başarısız: $e")),
    );
  } finally {
    setState(() => loading = false);
  }
}

  Future<void> _checkAutoLogin() async {
  final role = await AuthService.getRole();
  final token = await AuthService.getToken();

  if (role != null && token != null) {
    if (role == 'HASTA') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HastaPanel()),
      );
    } else if (role == 'DOKTOR') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DoktorPanel()),
      );
    } else if (role == 'ADMIN') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AdminPanel()),
      );
    }
  }
}

    @override
    void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _checkAutoLogin();
  });
}

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 74, 157, 199),
              Color.fromARGB(255, 9, 28, 97),
            ],
            end: Alignment.topCenter,
            begin: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 47),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/loginresim.png',
                    width: 200,
                    fit: BoxFit.cover,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 25),
                    child: Text(
                      'Hesap Bilgilerinizi giriniz.',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ),
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.12),
                  TextField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Şifre',
                      labelStyle: TextStyle(color: Colors.white54),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.057),
                  ElevatedButton(
                    onPressed: loading ? null : () => login(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[500], // mavi arka plan
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          0,
                        ), // az yuvarlak, 0 olursa tamamen dik
                        side: BorderSide(color: Colors.transparent, width: 2),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 16,
                      ),
                    ),
                    child: loading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text("Giriş"),
                  ),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.057),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Olustur()),
                      );
                    },
                    child: Text(
                      'Hesabınız yok mu? \n Hesap oluşturun',
                      style: TextStyle(
                        color: const Color.fromARGB(255, 172, 199, 98),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
