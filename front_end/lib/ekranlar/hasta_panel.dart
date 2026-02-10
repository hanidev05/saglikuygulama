import 'package:flutter/material.dart';
import 'giris_ve_Login.dart';
import '../services/auth_service.dart';
import './hasta_dashboard/profil.dart';
import 'hasta_dashboard/hasta_baglanti.dart';
import './hasta_dashboard/hasta_ilac.dart';
import 'hasta_dashboard/olcum.dart';

class HastaPanel extends StatefulWidget {
  const HastaPanel({super.key});

  @override
  State<HastaPanel> createState() => _HastaPanelState();
}

class _HastaPanelState extends State<HastaPanel> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Hasta Paneli"),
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: SweepGradient(
                center: Alignment.bottomRight,
                colors: [
                  Color.fromRGBO(13, 71, 161, 0.2), // opacity = 0.2
                  Color.fromRGBO(3, 169, 244, 0.4),
                  Color.fromRGBO(255, 255, 255, 0.05),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsetsGeometry.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      dashboardCard(
                        icon: Icons.person,
                        title: "Profil",
                        subtitle: "Kişisel bilgilerini görüntüle",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfilSayfasi(),
                            ),
                          );
                        },
                      ),

                      dashboardCard(
  icon: Icons.favorite,
  title: "Sağlık Verileri",
  subtitle: "Kilo, boy ve ölçümler",
  onTap: () async {
    final token = await AuthService.getToken();
    if (token == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SaglikVerileriSayfasi(token: token),
      ),
    );
  },
),

                      dashboardCard(
                        icon: Icons.link,
                        title: "Doktor Bağlantısı",
                        subtitle: "Bağlı doktor bilgileri",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DoktorBaglantiSayfasi(),
                            ),
                          );
                        },
                      ),
                      dashboardCard(
                        icon: Icons.medication,
                        title: "İlaçlarım",
                        subtitle: "Kullandığın ilaçlar ve geçmiş",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const IlacScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromARGB(220, 255, 255, 255),
              Color.fromARGB(180, 227, 242, 253),
            ],
          ),
          boxShadow: const [
            BoxShadow(
              blurRadius: 12,
              offset: Offset(0, 6),
              color: Colors.black12,
            ),
          ],
        ),

        child: Row(
          children: [
            Icon(icon, size: 36, color: Colors.blueAccent),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
