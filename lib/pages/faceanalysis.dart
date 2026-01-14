import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class FaceAnalysisPage extends StatefulWidget {
  const FaceAnalysisPage({super.key});

  @override
  State<FaceAnalysisPage> createState() => _FaceAnalysisPageState();
}

class _FaceAnalysisPageState extends State<FaceAnalysisPage> with SingleTickerProviderStateMixin {
  File? _image;
  bool _isAnalyzing = false;
  late AnimationController _scanController;

  // Palet Warna WomenoSense
  final Color primaryRose = const Color(0xFFC27676);
  final Color softPink = const Color(0xFFFDEFEF);
  final Color charcoal = const Color(0xFF4A4A4A);

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 85, 
      );
      
      // PERBAIKAN: Tambahkan mounted check untuk menghindari async gaps
      if (pickedFile != null && mounted) {
        setState(() {
          _image = File(pickedFile.path);
          _isAnalyzing = false;
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _startAnalysis() {
    if (_image == null) return;
    setState(() => _isAnalyzing = true);
    
    Future.delayed(const Duration(seconds: 3), () {
      // PERBAIKAN: Tambahkan mounted check sebelum memproses UI
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showResultSheet();
      }
    });
  }

  void _showResultSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Icon(Icons.auto_awesome, color: primaryRose),
                const SizedBox(width: 10),
                Text("Analisis Selesai", 
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: charcoal)),
              ],
            ),
            const SizedBox(height: 25),
            _resultCard("Masalah Kulit", "Papula & Jerawat Ringan", Icons.spa_outlined, Colors.orange),
            _resultCard("Tingkat Keparahan", "Medium", Icons.analytics_outlined, primaryRose),
            const SizedBox(height: 20),
            const Text("Saran Perawatan:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            _saranItem("Bersihkan wajah dengan pembersih lembut pH seimbang."),
            _saranItem("Gunakan sunscreen setiap pagi untuk cegah bekas jerawat."),
            _saranItem("Hindari menyentuh area wajah dengan tangan kotor."),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRose,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text("Tutup & Simpan", 
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _saranItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, size: 18, color: primaryRose),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: charcoal, fontSize: 14))),
        ],
      ),
    );
  }

  Widget _resultCard(String title, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        // PERBAIKAN: Menggunakan .withValues(alpha: ...)
        color: color.withValues(alpha: 0.08), 
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start, 
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: charcoal.withValues(alpha: 0.6))),
              Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: charcoal)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: Text("SKIN ANALYSIS", 
          style: TextStyle(color: primaryRose, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.5)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 18, color: charcoal), 
          onPressed: () => Navigator.pop(context)
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              // PERBAIKAN: Mengecilkan horizontal margin agar kotak lebih LEBAR ke samping
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              width: double.infinity, 
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: softPink, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04), 
                    blurRadius: 30, 
                    offset: const Offset(0, 10)
                  )
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_image != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(38),
                      child: Image.file(_image!, width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                    )
                  else
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center, 
                      children: [
                        Container(
                          padding: const EdgeInsets.all(40), // Ukuran bulatan ikon disesuaikan
                          decoration: BoxDecoration(color: softPink, shape: BoxShape.circle),
                          child: Icon(Icons.face_retouching_natural_rounded, size: 70, color: primaryRose),
                        ),
                        const SizedBox(height: 20),
                        Text("Pastikan wajah terlihat jelas", 
                          style: TextStyle(color: charcoal, fontWeight: FontWeight.w600, fontSize: 16)),
                        const SizedBox(height: 5),
                        const Text("Foto wajah tampak depan tanpa kacamata", 
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  
                  if (_isAnalyzing)
                    AnimatedBuilder(
                      animation: _scanController,
                      builder: (context, child) {
                        return Positioned(
                          // Bar scanning disesuaikan dengan area kotak yang baru
                          top: 100 + (_scanController.value * 300),
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.75,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [primaryRose.withValues(alpha: 0.1), primaryRose, primaryRose.withValues(alpha: 0.1)]
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryRose.withValues(alpha: 0.5), 
                                  blurRadius: 15, 
                                  spreadRadius: 2
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(30),
            decoration: const BoxDecoration(
              color: Colors.white, 
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))]
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: _pickButton("Kamera", Icons.camera_enhance_rounded, () => _pickImage(ImageSource.camera))),
                    const SizedBox(width: 15),
                    Expanded(child: _pickButton("Galeri", Icons.photo_library_rounded, () => _pickImage(ImageSource.gallery))),
                  ],
                ),
                if (_image != null) ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isAnalyzing ? null : _startAnalysis,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryRose,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      child: _isAnalyzing 
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                        : const Text("Analisis Sekarang", 
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pickButton(String label, IconData icon, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20, color: primaryRose),
      label: Text(label, style: TextStyle(color: charcoal, fontWeight: FontWeight.w600)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18),
        side: BorderSide(color: softPink, width: 2),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}