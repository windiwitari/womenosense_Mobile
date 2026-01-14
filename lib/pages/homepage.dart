import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'profile.dart'; 
import 'quiz_page.dart';
import 'promilpage.dart';

class HomePage extends StatefulWidget {
  final int userId;
  final String username;

  const HomePage({
    super.key,
    required this.userId,
    required this.username,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Palet Warna Profesional
  final Color primaryRose = const Color(0xFFC27676);
  final Color charcoalText = const Color(0xFF4A4A4A);
  final Color softBg = const Color(0xFFFAFAFA);
  final Color accentPink = const Color(0xFFFDEFEF);

  // Variabel State
  int _selectedIndex = 0; 
  String _cycleStatus = "Memuat data...";
  String _subStatus = "Pantau siklusmu hari ini";
      // Di dalam State HomePage
  // String? _profileImageUrl;
  String? _profilePicUrl;

  @override
  void initState() {
    super.initState();
    fetchCycleData(); 
    fetchProfilePic();
  }

Future<void> fetchProfilePic() async {
  try {
    final response = await http.get(
      Uri.parse("http://127.0.0.1:5000/get_profile.php?username=${widget.username}"),
    );
    
    // Tambahkan mounted check untuk menghindari error BuildContext async gaps
    if (!mounted) return;

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'success' && data['profile_image'] != null) {
        setState(() {
          // Tambahkan v= agar tidak terkena cache browser/emulator
          _profilePicUrl = "http://127.0.0.1:5000/uploads/${data['profile_image']}?v=${DateTime.now().millisecondsSinceEpoch}";
        });
      }
    }
  } catch (e) {
    debugPrint("Error: $e");
  }
}



  // === FUNGSI NAVIGASI ===
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      Navigator.pushNamed(context, '/faceanalysis');
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProfilePage(username: widget.username),
        ),
      ).then((_) {
        // PERBAIKAN: Fungsi ini berjalan saat user kembali dari ProfilePage
        setState(() {
          _selectedIndex = 0; // Kembalikan indikator icon ke Home
        });
        
        // Panggil kembali fungsi pengambil foto agar gambar di Home ikut terupdate
        fetchProfilePic(); 
      });
    }
  }

  // === FUNGSI AMBIL DATA SIKLUS ===
  Future<void> fetchCycleData() async {
    try {
      var response = await http.get(
        Uri.parse("http://127.0.0.1:5000/get_menstruasi.php"),
      );

      var data = jsonDecode(response.body);
      if (data["status"] == true) {
        String startStr = data["data"]["start_date"];
        DateTime start = DateTime.parse(startStr);
        DateTime today = DateTime.now();
        int diff = today.difference(start).inDays + 1;

        setState(() {
          if (diff >= 1 && diff <= 7) {
            _cycleStatus = "Hari ke-$diff - Fase Menstruasi";
            _subStatus = "Tetap hidrasi dan istirahat cukup";
          } else if (diff >= 12 && diff <= 16) {
            _cycleStatus = "Hari ke-$diff - Fase Ovulasi";
            _subStatus = "Masa Subur (Sangat Tinggi)";
          } else {
            _cycleStatus = "Hari ke-$diff - Siklus Berjalan";
            _subStatus = "Kondisi Tubuh: Normal";
          }
        });
      }
    } catch (e) {
      setState(() {
        _cycleStatus = "Belum Ada Data";
        _subStatus = "Klik untuk atur siklus";
      });
    }
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tidak bisa membuka link")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          "WOMENOSENSE",
          style: TextStyle(
            color: primaryRose,
            fontWeight: FontWeight.w800,
            letterSpacing: 3.0,
            fontSize: 16,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/chatbot'),
        backgroundColor: primaryRose,
        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: fetchCycleData,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 25),
              // PERBAIKAN: Kartu Terpadu (Kulit & Siklus Menyatu)
              _buildUnifiedHealthCard(),
              const SizedBox(height: 35),
              _buildFiturSection(context),
              const SizedBox(height: 35),
              // SECTION KUIS KESEHATAN
              _buildQuizSection(), 
              const SizedBox(height: 35),
              _buildHealthContentSection(), 
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Halo, ${widget.username}!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: charcoalText)),
              const SizedBox(height: 4),
              // const Text("Pantau kesehatan kulit & siklusmu.",
              //     style: TextStyle(fontSize: 14, color: Colors.black45)),
            ],
          ),
        ),
      ],
    );
  }

  // DESAIN BARU: Menggabungkan Kulit dan Siklus dalam satu Card (Lingkaran Merah)
  Widget _buildUnifiedHealthCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Analisis Kulit
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 65,
                      height: 65,
                      child: CircularProgressIndicator(
                        value: 0.82,
                        strokeWidth: 8,
                        backgroundColor: accentPink,
                        valueColor: AlwaysStoppedAnimation<Color>(primaryRose),
                      ),
                    ),
                    Text("82", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: charcoalText)),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Kondisi Kulit: Stabil", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: charcoalText)),
                      const SizedBox(height: 4),
                      const Text("Analisis AI menunjukkan hidrasi optimal.", style: TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: accentPink, indent: 20, endIndent: 20),
          // Siklus Menstruasi (Interaktif)
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/menstruasi'),
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: primaryRose.withOpacity(0.9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_cycleStatus, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(_subStatus, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiturSection(BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Fitur WomenoSense",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: charcoalText,
        ),
      ),
      const SizedBox(height: 18),
      Center(
        child: Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            _quickMenu(context, "Menstruasi", Icons.water_drop_rounded, '/menstruasi'),
            _quickMenu(context, "Menopause", Icons.wb_twilight_rounded, '/menopause'),
            _quickMenu(context, "Chat Dokter", Icons.medical_services_rounded, '/chatdoctor'),
            _quickMenu(
              context,
              "Promil",
              Icons.favorite_border_rounded,
              null, // route null karena kita pakai onTap khusus
              onTap: () {
                // Ambil data dari state HomePage atau default
                DateTime startDate = DateTime(2026, 1, 1);
                int cycleLength = 28;
                int menstruationLength = 5;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PromilPage(
                      userId: widget.userId,
                      startDate: startDate,
                      cycleLength: cycleLength,
                      menstruationLength: menstruationLength,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    ],
  );
}

// Modifikasi _quickMenu supaya bisa menerima onTap custom
Widget _quickMenu(BuildContext context, String title, IconData icon, String? route, {VoidCallback? onTap}) {
  return SizedBox(
    width: 70,
    child: Column(
      children: [
        GestureDetector(
          onTap: onTap ?? () {
            if (route != null) {
              Navigator.pushNamed(context, route);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accentPink, width: 2),
            ),
            child: Icon(icon, color: primaryRose, size: 26),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: charcoalText),
        ),
      ],
    ),
  );
}

  // WIDGET KUIS KESEHATAN
  Widget _buildQuizSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: accentPink.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryRose.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.psychology_alt_rounded, color: primaryRose, size: 28),
              const SizedBox(width: 10),
              Text(
                "Kuis Kesehatan Harian",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: charcoalText),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "Tes pengetahuanmu tentang kesehatan kulit hari ini!",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: 180,
            child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const QuizPage()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryRose,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Mulai Kuis Sekarang", style: TextStyle(color: Colors.white)),
          )
          ),
        ],
      ),
    );
  }

  Widget _buildHealthContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Tips & Video Hidup Sehat", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: charcoalText)),
        const SizedBox(height: 15),
        SizedBox(
          height: 170,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildContentCard("Cara Menghilangkan Jerawat", "Tips untuk kulit berjerawat",Icons.play_circle_fill_rounded, Colors.blue, () => _launchURL("https://youtu.be/8CTL_XJG5Hw?si=ldCdWGvUSlZpSwTv")),
              _buildContentCard("Yoga Pagi", "Latihan 10 menit untuk energi", Icons.play_circle_fill_rounded, Colors.orange, () => _launchURL("https://youtu.be/SvPKFsCiMsw?si=gYoOLhwJUpTgp9VP")),
              _buildContentCard("Nyeri Haid", "Tips meredakan nyeri haid", Icons.article_rounded, Colors.purple, () => _launchURL("https://www.alodokter.com/7-cara-mengurangi-nyeri-haid")),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContentCard(String title, String subtitle, IconData icon, Color iconCol, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: accentPink)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconCol, size: 40),
            const Spacer(),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  // Widget _quickMenu(BuildContext context, String title, IconData icon, String route) {
  //   return SizedBox(
  //     width: 70,
  //     child: Column(
  //       children: [
  //         GestureDetector(
  //           onTap: () => Navigator.pushNamed(context, route),
  //           child: Container(
  //             padding: const EdgeInsets.all(15),
  //             decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: accentPink, width: 2)),
  //             child: Icon(icon, color: primaryRose, size: 26),
  //           ),
  //         ),
  //         const SizedBox(height: 8),
  //         Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: charcoalText)),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildBottomNav(BuildContext context) {
    return BottomNavigationBar(
      selectedItemColor: primaryRose,
      unselectedItemColor: Colors.black26,
      currentIndex: _selectedIndex, 
      type: BottomNavigationBarType.fixed,
      onTap: _onItemTapped, 
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.face_retouching_natural_rounded), label: 'Skin'),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
      ],
    );
  }
}