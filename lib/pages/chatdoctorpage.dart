import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatDoctorPage extends StatelessWidget {
  const ChatDoctorPage({super.key});

  // Fungsi Konfirmasi Chat
  void _showChatConfirmation(BuildContext context, String doctorName, String phoneNumber) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Mulai Konsultasi",
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFEAA4A4)),
        ),
        content: Text(
          "Anda akan diarahkan ke WhatsApp untuk mengobrol dengan $doctorName. Lanjutkan?",
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAA4A4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              _openWhatsApp(context, phoneNumber, doctorName);
            },
            child: const Text("Lanjut ke WA", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Fungsi untuk membuka WhatsApp
  Future<void> _openWhatsApp(BuildContext context, String phoneNumber, String doctorName) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Membuka WhatsApp..."),
        duration: Duration(seconds: 1),
        backgroundColor: Color(0xFFEAA4A4),
      ),
    );

    final String message = "Halo $doctorName, saya ingin berkonsultasi mengenai kesehatan saya melalui aplikasi Womenosense.";
    
    final Uri whatsappUrl = Uri.parse(
      "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}"
    );

    try {
      if (!await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication)) {
        throw 'Tidak dapat membuka WhatsApp';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal membuka WhatsApp. Pastikan aplikasi terinstal."),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Chat Dokter',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kartu Dokter 1
            _doctorCard(
              context: context,
              name: 'Dr. Amelia Putri, SpOG',
              specialty: 'Obstetri & Ginekologi',
              // Menggunakan placeholder URL jika aset lokal belum terdeteksi
              image: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTJ2bVDrdgPBDN5hrmvzz24Xv83Vw2B-dAs-g&s', 
              online: true,
              phoneNumber: '6281904278232',
              buttonText: 'Mulai Chat',
            ),
            const SizedBox(height: 16),
            
            // Kartu Dokter 2
            _doctorCard(
              context: context,
              name: 'Dr. Siti Rahmawati, SpKK',
              specialty: 'Spesialis Kulit & Kelamin',
              image: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTL4C1WHITqyiEqjxbLMHlRwn6KDeV22KravQ&s',
              online: true,
              phoneNumber: '6281904278232',
              buttonText: 'Mulai Chat',
            ),
            
            // TAMPILAN RIWAYAT CHAT TELAH DIHAPUS DARI SINI
          ],
        ),
      ),
    );
  }

  Widget _doctorCard({
    required BuildContext context,
    required String name,
    required String specialty,
    required String image,
    required bool online,
    required String phoneNumber,
    required String buttonText,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Perbaikan: Menggunakan NetworkImage untuk memastikan gambar muncul saat testing
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[200],
            backgroundImage: NetworkImage(image), 
            // Catatan: Jika ingin menggunakan aset lokal, ganti kembali ke:
            // backgroundImage: AssetImage(image), 
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  specialty,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: online ? Colors.green : Colors.grey,
                      size: 10,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      online ? 'Online' : 'Offline',
                      style: TextStyle(
                        color: online ? Colors.green : Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _showChatConfirmation(context, name, phoneNumber),
            style: ElevatedButton.styleFrom(
              backgroundColor: online ? const Color(0xFFEAA4A4) : Colors.grey[300],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
            child: Text(
              buttonText,
              style: TextStyle(
                color: online ? Colors.white : Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}