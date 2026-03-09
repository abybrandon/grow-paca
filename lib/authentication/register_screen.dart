import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:growpaca/app_colors.dart';
import 'package:growpaca/db/db_helper.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Tambahkan ini

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controller untuk mengambil data pendaftaran
  final TextEditingController _userNameController = TextEditingController(); // TAMBAHAN: Controller Username
  final TextEditingController _farmNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _userNameController.dispose();
    _farmNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Fungsi Register dipisah agar rapi
  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // --- TAMBAHAN DELAY 3 DETIK ---
      await Future.delayed(const Duration(seconds: 3));

      // Simpan ke database lokal
      int result = await DatabaseHelper.instance.registerUser(
        _farmNameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (result != -1) {
        // --- SIMPAN USERNAME KE SHARED PREFERENCES ---
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userName', _userNameController.text.trim());
        // ---------------------------------------------

        // Jika sukses
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akun berhasil dibuat! Silakan Login.', style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Kembali ke halaman Login
      } else {
        // Jika email sudah dipakai
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email sudah terdaftar! Gunakan email lain.', style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // Biar background gak gepeng
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/alpaca.jpg', 
              fit: BoxFit.cover,
            ),
          ),
         
          // Menggunakan Positioned.fill & SingleChildScrollView agar form bisa di-scroll saat keyboard muncul
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 30, // Jarak dinamis untuk keyboard
              ),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(5), 
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          "assets/logo_new.png",
                          width: 100,  
                          height: 100, 
                          fit: BoxFit.contain, 
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                  Center(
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
                                'DAFTAR AKUN',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 28.0, fontWeight: FontWeight.w900, color: AppColors.textDark, letterSpacing: 1.5),
                              ),
                              const SizedBox(height: 10.0),
                              const Text(
                                'Mulai kelola peternakan GrowPaca Anda',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 14.0, color: Colors.black87),
                              ),
                              const SizedBox(height: 30.0),
                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    // FIELD BARU: Nama Pemilik / Username
                                    _buildTextField('Nama Pemilik', _userNameController, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
                                    const SizedBox(height: 20.0),
                                    
                                    _buildTextField('Nama Peternakan', _farmNameController, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
                                    const SizedBox(height: 20.0),
                                    _buildTextField('Email', _emailController, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
                                    const SizedBox(height: 20.0),
                                    _buildPasswordField('Password', _passwordController, _obscurePassword, (v) => setState(() => _obscurePassword = v),
                                        validator: (v) => v!.length < 6 ? 'Minimal 6 karakter' : null),
                                    const SizedBox(height: 20.0),
                                    _buildPasswordField('Konfirmasi Password', _confirmPasswordController, _obscureConfirmPassword, (v) => setState(() => _obscureConfirmPassword = v),
                                        validator: (v) => v != _passwordController.text ? 'Password tidak cocok' : null),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 40.0),
                              ElevatedButton(
                                onPressed: _isLoading ? null : _handleRegister,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primarySage,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 18.0),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
                                  elevation: 0,
                                ),
                                child: _isLoading
                                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                    : const Text('DAFTAR', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                              ),
                              const SizedBox(height: 20.0),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('Sudah punya akun?', style: TextStyle(color: Colors.black87)),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Login di sini', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widget agar kode form rapi
  Widget _buildTextField(String label, TextEditingController controller, {String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black38)),
        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primarySage, width: 2)),
      ),
      validator: validator,
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller, bool obscure, Function(bool) toggle, {String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.black54),
          onPressed: () => toggle(!obscure),
        ),
        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black38)),
        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primarySage, width: 2)),
      ),
      validator: validator,
    );
  }
}