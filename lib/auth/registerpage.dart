import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Import untuk koneksi internet
import 'dart:convert'; // Import untuk memproses data JSON

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // === LOGIKA KONEKSI DATABASE ===
  
  // Gunakan localhost jika di Browser, gunakan IP Laptop (192.168.x.x) jika di HP fisik
  final String registerUrl = "http://127.0.0.1:5000/register.php";

  Future<void> registerUser() async {
    final email = emailController.text.trim();
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();
    final confirm = confirmController.text.trim();

    // 1. Validasi input kosong
    if (email.isEmpty || username.isEmpty || password.isEmpty || confirm.isEmpty) {
      _showErrorSnackBar('Isi semua field terlebih dahulu!');
      return;
    }

    // 2. Validasi password tidak sama
    if (password != confirm) {
      _showErrorSnackBar('Password dan konfirmasi tidak cocok!');
      return;
    }

    try {
      // 3. Proses pengiriman data ke PHP (POST)
      final response = await http.post(
        Uri.parse(registerUrl),
        headers: {
          // PENTING: Header ini wajib ada agar PHP dapat membaca data $_POST
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "username": username,
          "email": email,
          "password": password,
        },
      );

      // Menampilkan response di console untuk debugging
      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      final data = json.decode(response.body);

      if (data['status'] == "success") {
        _showSuccessSnackBar('Pendaftaran berhasil! Silakan login.');
        // Navigasi ke halaman login setelah sukses
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pushReplacementNamed(context, '/login');
        });
      } else {
        _showErrorSnackBar(data['message'] ?? 'Terjadi kesalahan pada server');
      }
    } catch (e) {
      // Menangani error "Failed to fetch" biasanya karena masalah CORS atau server mati
      _showErrorSnackBar('Gagal terhubung ke server. Pastikan XAMPP Aktif & CORS diizinkan.');
      print("Error Detail: $e");
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE8A4A4),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFD4A5A5),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // === AKHIR KODE LOGIKA ===

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Sign Up",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE8A4A4),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Mulai perjalanan sehat Anda bersama WOMENSENSE!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 35),
              _buildTextField(
                controller: emailController,
                hintText: "Email",
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: usernameController,
                hintText: "Username",
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: passwordController,
                hintText: "Password",
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                isVisible: _isPasswordVisible,
                onToggleVisibility: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: confirmController,
                hintText: "Confirm Password",
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                isVisible: _isConfirmPasswordVisible,
                onToggleVisibility: () {
                  setState(() {
                    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                  });
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: registerUser, 
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8A4A4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                  ),
                  child: const Text(
                    "Sign Up",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    bool isPassword = false,
    bool isVisible = false,
    VoidCallback? onToggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? !isVisible : false,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, color: Colors.black45),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isVisible ? Icons.visibility_off : Icons.visibility,
                  color: Colors.black38,
                ),
                onPressed: onToggleVisibility,
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.black.withOpacity(0.1),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8A4A4), width: 1.5),
        ),
      ),
    );
  }
}