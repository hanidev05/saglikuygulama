import 'package:flutter/material.dart';
import 'doktorarama.dart';
import 'baglidoktorlar.dart';

class DoktorBaglantiSayfasi extends StatelessWidget {
  const DoktorBaglantiSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF42A5F5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds);
          },
          child: const Text(
            "Doktor Bağlantıları",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white, // ZORUNLU
            ),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [
              Color(0xFFFFFFFF), // ışık merkezi
              Color(0xFFE3F2FD),
              Color(0xFFBBDEFB),
              Color(0xFF90CAF9),
            ],
            stops: [0.0, 0.35, 0.65, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _softCard(
                  icon: Icons.medical_services_outlined,
                  title: "Benim Doktorlarım",
                  subtitle: "Bağlı olduğun doktorlar",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const BagliDoktorlarSayfasi(), // yeni sayfa
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _softCard(
                  icon: Icons.person_add_alt_1_outlined,
                  title: "Yeni Doktor Ekle",
                  subtitle: "Doktor ara ve bağlantı isteği gönder",
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const DoktorAraModal(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _softCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),

          
          color: const Color(0xFFEEF6FD).withValues(alpha: 0.75),

          // ⬇️ AYIRICI ÇİZGİ (renkle değil çizgiyle ayrım)
          border: Border.all(color: Colors.white.withValues(alpha:0.6), width: 1),

          // ⬇️ YUMUŞAK MAVİ GÖLGE
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF90CAF9).withValues(alpha:0.25),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 36, color: const Color(0xFF1565C0)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D47A1),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blueGrey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Color(0xFF1565C0),
            ),
          ],
        ),
      ),
    );
  }
}
