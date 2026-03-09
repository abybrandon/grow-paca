import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:growpaca/app_colors.dart' show AppColors;
import 'package:growpaca/db/db_helper.dart';
import 'package:growpaca/wrapper/main_wrapper_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controller untuk mengambil teks inputan
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _obscureText = true;
  bool _isLoading = false;

  // --- TAMBAHAN UNTUK AKUN GOOGLE REVIEWER ---
  @override
  void initState() {
    super.initState();
    _prepareReviewerAccount();
  }

  Future<void> _prepareReviewerAccount() async {
    // Memanggil fungsi dari db_helper untuk menyiapkan akun admin secara otomatis
    await DatabaseHelper.instance.setupGoogleReviewerAccount();
  }
  // ------------------------------------------

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Fungsi Login dipisah agar rapi
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // --- TAMBAHAN DELAY 2 DETIK ---
      await Future.delayed(const Duration(seconds: 2));

      // Cek ke database lokal
      final user = await DatabaseHelper.instance.loginUser(
        _emailController.text.trim(),
        _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (user != null) {
        // LOGIN SUKSES! Simpan sesi
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('userId', user['id'] as int);
        await prefs.setString('farmName', user['farmName'] as String);

        // Opsional: Pastikan email tersimpan juga untuk keperluan profil
        await prefs.setString('userEmail', user['email'] as String);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Selamat datang, ${user['farmName']}!', style: const TextStyle(color: Colors.white)),
            backgroundColor: Colors.green,
          ),
        );

        // Pindah ke MainWrapper dan hapus rute sebelumnya
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainWrapper()),
          (route) => false,
        );
      } else {
        // LOGIN GAGAL
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email atau Password salah!', style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/alpaca.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Column(
            children: [
                  const SizedBox(height: 60,),
               Center(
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
                       "assets/logo_new.png",
                       width: 100,  // Lebar gambar dibuat fix 50
                       height: 100, // Tinggi gambar dibuat fix 50
                       fit: BoxFit.contain, // Memastikan gambar tidak gepeng
                     ),
                   ),
                 ),
               ),
                  const SizedBox(height: 150,),
              Center(
                child: SingleChildScrollView(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20.0),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                      child: Container(
                        width: 350,
                        padding: const EdgeInsets.all(30.0),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'GROWPACA',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32.0,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark, // Memanggil dari AppColors
                                letterSpacing: 2.0,
                              ),
                            ),
                            const SizedBox(height: 40.0),
                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  TextFormField(
                                    controller: _emailController,
                                    style: const TextStyle(color: Colors.black87),
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
                                      labelStyle: TextStyle(color: Colors.black54),
                                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black38)),
                                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primarySage, width: 2)),
                                    ),
                                    validator: (val) => val!.isEmpty ? 'Harap masukkan email' : null,
                                  ),
                                  const SizedBox(height: 25.0),
                                  TextFormField(
                                    controller: _passwordController,
                                    style: const TextStyle(color: Colors.black87),
                                    obscureText: _obscureText,
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      labelStyle: const TextStyle(color: Colors.black54),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                          color: Colors.black54,
                                        ),
                                        onPressed: () => setState(() => _obscureText = !_obscureText),
                                      ),
                                      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black38)),
                                      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primarySage, width: 2)),
                                    ),
                                    validator: (val) => val!.isEmpty ? 'Harap masukkan password' : null,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40.0),
                            ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primarySage, // Memanggil dari AppColors
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 18.0),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('LOGIN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                            ),
                            const SizedBox(height: 20.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: () {},
                                  child: const Text('Lupa Password?', style: TextStyle(color: Colors.black87)),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                                    );
                                  },
                                  child: const Text('Daftar Akun Baru', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}