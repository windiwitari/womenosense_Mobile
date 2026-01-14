import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfilePage extends StatefulWidget {
  final String username;
  const ProfilePage({super.key, required this.username});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _image;
  String? _imageUrl;
  final picker = ImagePicker();

  // --- KONFIGURASI URL ---
  // Gunakan '10.0.2.2' jika menggunakan Android Emulator
  // Gunakan 'localhost' jika menggunakan Flutter Web
  final String baseUrl = "http://127.0.0.1:5000";

  @override
  void initState() {
    super.initState();
    getProfileData();
  }

  // 1. Fungsi Mengambil Data Profil (Foto & Info)
  Future<void> getProfileData() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/get_profile.php?username=${widget.username}"),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success' && data['profile_image'] != null) {
          setState(() {
            // Flask melayani gambar di route /uploads/<filename>
            // Cache busting (?v=...) digunakan agar gambar langsung terupdate saat diganti
            _imageUrl = "$baseUrl/uploads/${data['profile_image']}?v=${DateTime.now().millisecondsSinceEpoch}";
          });
        }
      }
    } catch (e) {
      debugPrint("Error Get Profile: $e");
    }
  }

  // 2. Fungsi Memilih & Upload Gambar ke Python
  Future _pickAndUploadImage() async {
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery, 
      imageQuality: 50 // Kompresi agar upload lebih cepat
    );

    if (pickedFile != null) {
      setState(() => _image = File(pickedFile.path));

      // Membuat request multipart (Sama seperti PHP tapi ke port 5000)
      var request = http.MultipartRequest(
        'POST', 
        Uri.parse("$baseUrl/update_profile.php")
      );

      request.fields['username'] = widget.username;
      request.files.add(await http.MultipartFile.fromPath('image', _image!.path));

      try {
        var response = await request.send();
        if (response.statusCode == 200) {
          // Setelah berhasil, ambil ulang data terbaru dari server
          getProfileData();
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Foto Profil Berhasil Diperbarui"))
            );
          }
        }
      } catch (e) {
        debugPrint("Error Upload: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffafafa),
      appBar: AppBar(
        title: const Text("PROFIL", 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.2)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xffd28b8b),
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            
            // Komponen Avatar (Bisa diklik untuk ganti foto)
            _buildAvatar(),
            
            const SizedBox(height: 16),
            Text(widget.username, 
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text("Member WomenoSense", 
              style: TextStyle(color: Colors.grey, fontSize: 13)),
            
            const SizedBox(height: 40),
            
            // Menu-menu profil
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  _buildSimpleMenu(Icons.history_rounded, "Riwayat Siklus", () {
                    // Navigasi ke Riwayat jika ada
                  }),
                  const SizedBox(height: 12),
                  _buildSimpleMenu(Icons.health_and_safety_outlined, "Hasil Analisis AI", () {
                    // Navigasi ke Riwayat AI
                  }),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Tombol Logout
            TextButton.icon(
              onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text("Logout", style: TextStyle(fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: const Color(0xffe47e7e)),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Avatar dengan logic: 
  // File Lokal > Network Image > Icon Default
  Widget _buildAvatar() {
    return GestureDetector(
      onTap: _pickAndUploadImage,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 55,
            backgroundColor: const Color(0xfff4d7d7),
            backgroundImage: _image != null 
                ? FileImage(_image!) 
                : (_imageUrl != null ? NetworkImage(_imageUrl!) : null) as ImageProvider?,
            child: (_image == null && _imageUrl == null) 
                ? const Icon(Icons.person, size: 55, color: Colors.white) 
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 4,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xffd28b8b), 
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white, 
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleMenu(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icon, color: const Color(0xffd89292)),
      title: Text(title, 
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
    );
  }
}