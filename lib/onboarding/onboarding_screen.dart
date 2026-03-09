import 'dart:ui'; // Wajib untuk efek blur (Glassmorphism)
import 'package:flutter/material.dart';
import 'package:growpaca/app_colors.dart';
import 'package:growpaca/authentication/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Data Onboarding (Bisa diganti image dummy-nya nanti)
  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Manajemen Peternakan Cerdas",
      "description": "Pantau seluruh populasi alpaca, silsilah genetika, dan status kehamilan dalam satu dasbor yang rapi dan mudah diakses.",
      "image": "assets/alpaca_bg.jpg", // Pakai image dummy yang kamu punya
      "icon": Icons.pets_outlined,
    },
    {
      "title": "Pantau Kurva Pertumbuhan",
      "description": "Catat berat dan tinggi badan secara rutin. Gunakan grafik interaktif kami untuk memastikan tidak ada Cria yang mengalami stunting.",
      "image": "assets/alpaca_bg.jpg", 
      "icon": Icons.show_chart_rounded,
    },
    {
      "title": "Rekam Medis Terpusat",
      "description": "Jangan lewatkan lagi jadwal penting. Dapatkan kemudahan mencatat riwayat vaksinasi dan jadwal cukur bulu tahunan.",
      "image": "assets/alpaca_bg.jpg", 
      "icon": Icons.medical_services_outlined,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgOffWhite,
      body: Stack(
        children: [
          // 1. PAGE VIEW (Gambar Background + Kontainer Teks)
          PageView.builder(
            controller: _pageController,
            onPageChanged: (value) => setState(() => _currentPage = value),
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  // A. GAMBAR BACKGROUND FULL SCREEN
                  Image.asset(
                    _onboardingData[index]["image"],
                    fit: BoxFit.cover,
                  ),
                  
                  // B. LOGO / IKON DI ATAS GAMBAR
                  Positioned(
                    top: 80, // Jarak dari atas layar
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        // Kita beri padding sedikit (misal 5) kalau kamu mau ada "bingkai" putihnya.
                        // Kalau mau full gambar, hapus saja baris padding ini.
                        padding: const EdgeInsets.all(5), 
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)
                          ],
                        ),
                        // ClipOval ini sihirnya yang memaksa gambar jadi bulat sempurna
                        child: ClipOval(
                          child: Image.asset(
                            "assets/logo_only.png",
                            width: 100,  // Lebar gambar dibuat fix 50
                            height: 100, // Tinggi gambar dibuat fix 50
                            fit: BoxFit.contain
                            , // Memastikan gambar tidak gepeng
                          ),
                        ),
                      ),
                    ),
                  ),

                  // C. CONTAINER TEKS DENGAN EFEK OPACITY (GLASSMORPHISM)
                  Positioned(
                    bottom: 120, // Disisakan ruang untuk tombol navigasi di bawah
                    left: 20,
                    right: 20,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // Efek kaca buram
                        child: Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.75), // Sedikit transparan
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.white.withOpacity(0.5), width: 1.5),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min, // Agar tinggi container menyesuaikan isi
                            children: [
                              Text(
                                _onboardingData[index]["title"],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textDark,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 15),
                              Text(
                                _onboardingData[index]["description"],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // 2. NAVIGASI BAWAH (Lewati, Dots, Selanjutnya)
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Tombol Lewati
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  child: const Text(
                    "Lewati",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),

                // Dot Indicators
                Row(
                  children: List.generate(
                    _onboardingData.length,
                    (index) => buildDot(index),
                  ),
                ),

                // Tombol Selanjutnya / Mulai
                ElevatedButton(
                  onPressed: () {
                    if (_currentPage == _onboardingData.length - 1) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primarySage,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                    elevation: 5,
                  ),
                  child: Text(
                    _currentPage == _onboardingData.length - 1 ? "Mulai" : "Lanjut",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper untuk animasi titik
  Widget buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: 8,
      width: _currentPage == index ? 24 : 8, // Memanjang kalau aktif
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _currentPage == index ? AppColors.primarySage : Colors.white.withOpacity(0.5),
      ),
    );
  }
}