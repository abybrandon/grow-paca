import 'package:flutter/material.dart';
import 'package:growpaca/onboarding/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Import file-file layarmu
import 'wrapper/main_wrapper_screen.dart';

void main() async {
  // Wajib ada kalau kita pakai SharedPreferences atau SQLite sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Cek apakah user sudah pernah login sebelumnya
  final prefs = await SharedPreferences.getInstance();
  final int? userId = prefs.getInt('userId');

  runApp(MyApp(isLoggedIn: userId != null));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GrowPaca',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      // LOGIKA PINTAR: 
      // Kalau sudah login -> langsung ke Dashboard
      // Kalau belum -> masuk ke Onboarding / Login
      home: isLoggedIn ? const MainWrapper() : const OnboardingScreen(), 
    );
  }
}