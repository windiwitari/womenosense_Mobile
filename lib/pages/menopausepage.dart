import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MenopausePage extends StatefulWidget {
  const MenopausePage({super.key});

  @override
  State<MenopausePage> createState() => _MenopausePageState();
}

class _MenopausePageState extends State<MenopausePage> {
  final Color roseGold = const Color(0xFFD4A5A5);
  final Color softPink = const Color(0xFFFFF7F7);

  final Map<String, bool> symptoms = {
    'Hot Flashes': false,
    'Gangguan Tidur': false,
    'Perubahan Mood': false,
    'Nyeri Sendi': false,
    'Keringat Malam': false,
    'Siklus Menstruasi Tidak Teratur': false,
  };

  final TextEditingController noteController = TextEditingController();
  File? _selectedImage;

  // void addSymptom() {
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       TextEditingController newSymptom = TextEditingController();
  //       return AlertDialog(
  //         title: const Text('Tambah Gejala Lain 💕'),
  //         content: TextField(
  //           controller: newSymptom,
  //           decoration: const InputDecoration(hintText: 'Masukkan gejala baru'),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () {
  //               if (newSymptom.text.isNotEmpty) {
  //                 setState(() {
  //                   symptoms[newSymptom.text] = false;
  //                 });
  //                 Navigator.pop(context);
  //               }
  //             },
  //             child: const Text('Tambah'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // 🔹 FUNGSI BARU UNTUK MENAMPILKAN HASIL DETEKSI 🔹
  void _showDetectionResult() {
    // Hitung jumlah gejala yang dicentang
    int selectedCount = symptoms.values.where((v) => v).length;

    String detectedPhase = "";
    String message = "";

    // 🔹 Logika sederhana untuk menentukan fase
    if (selectedCount <= 2) {
      detectedPhase = "Perimenopause";
      message =
          "Anda mungkin sedang dalam fase perimenopause, di mana hormon mulai berubah. Jaga pola makan dan istirahat cukup ya 💕";
    } else if (selectedCount <= 4) {
      detectedPhase = "Menopause";
      message =
          "Anda menunjukkan tanda-tanda menopause. Jaga kesehatan fisik dan mental, serta tetap aktif bergerak 🌸";
    } else {
      detectedPhase = "Pascamenopause";
      message =
          "Gejala Anda menunjukkan pascamenopause. Fokus pada asupan kalsium, vitamin D, dan aktivitas yang menenangkan 💖";
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green),
              SizedBox(width: 10),
              Text(
                'Hasil Deteksi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Fase Terdeteksi:',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
                Text(
                  detectedPhase,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: roseGold,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '💖 MenoCare: Tips untuk Anda',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Divider(height: 20),

                // 🔹 Daftar Tips MenoCare 🔹
                _buildMenoCareTip(
                  Icons.restaurant_menu_outlined,
                  'Pola Makan Sehat',
                  'Konsumsi makanan rendah lemak dan kaya kalsium serta serat (buah, sayur, biji-bijian). Kurangi kafein dan alkohol.',
                ),
                _buildMenoCareTip(
                  Icons.fitness_center_outlined,
                  'Olahraga Teratur',
                  'Lakukan olahraga intensitas sedang min. 30 menit setiap hari (jalan cepat, bersepeda, atau berenang).',
                ),
                _buildMenoCareTip(
                  Icons.bedtime_outlined,
                  'Tidur Cukup',
                  'Pastikan tidur 7-8 jam setiap malam dengan jadwal yang konsisten.',
                ),
                _buildMenoCareTip(
                  Icons.spa_outlined,
                  'Kelola Stres',
                  'Lakukan teknik relaksasi untuk mengurangi stres, seperti meditasi atau yoga.',
                ),
                _buildMenoCareTip(
                  Icons.smoke_free_outlined,
                  'Hindari Rokok',
                  'Berhenti merokok sangat penting untuk kesehatan dan dapat mengurangi hot flashes.',
                ),
                _buildMenoCareTip(
                  Icons.monitor_weight_outlined,
                  'Jaga Berat Badan Ideal',
                  'Mempertahankan berat badan yang sehat dapat membantu mengelola gejala perimenopause.',
                ),
                _buildMenoCareTip(
                  Icons.favorite_border_outlined,
                  'Tetap Aktif Seksual',
                  'Aktivitas seksual dapat membantu meningkatkan aliran darah ke vagina dan mengurangi kekeringan.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Mengerti',
                style: TextStyle(color: roseGold, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  // 🔹 WIDGET BANTUAN BARU UNTUK DAFTAR TIPS 🔹
  Widget _buildMenoCareTip(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: roseGold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softPink,
      appBar: AppBar(
        title: const Text(
          'Fitur Menopause',
          style: TextStyle(color: Color(0xffd28b8b), fontWeight: FontWeight.w600),
        ),
        backgroundColor: softPink,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: roseGold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== Gejala =====
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.favorite_outline, color: roseGold),
                      const SizedBox(width: 8),
                      const Text(
                        'Gejala yang Sering Muncul',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...symptoms.keys.map((symptom) {
                    return CheckboxListTile(
                      activeColor: roseGold,
                      title: Text(symptom),
                      value: symptoms[symptom],
                      onChanged: (val) {
                        setState(() {
                          symptoms[symptom] = val!;
                        });
                      },
                    );
                  }).toList(),
                  // const SizedBox(height: 4),
                  // TextButton.icon(
                  //   onPressed: addSymptom,
                  //   icon: const Icon(Icons.add_circle_outline),
                  //   label: const Text('Tambah Gejala Lain'),
                  //   style: TextButton.styleFrom(foregroundColor: roseGold),
                  // ),
                ],
              ),
            ),

            const SizedBox(height: 20),

          
            // 🔹 TOMBOL BARU UNTUK MELAKUKAN DETEKSI 🔹
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showDetectionResult,
                icon: const Icon(Icons.analytics_outlined),
                label: const Text('Deteksi Fase Saya'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: roseGold,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
