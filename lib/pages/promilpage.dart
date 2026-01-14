import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'catatanharianpage.dart';
import '../server/api_service.dart';

class PromilPage extends StatefulWidget {
  final int userId;
  final DateTime startDate;
  final int cycleLength;
  final int menstruationLength;

  const PromilPage({
    super.key,
    required this.userId,
    required this.startDate,
    required this.cycleLength,
    required this.menstruationLength,
  });

  @override
  State<PromilPage> createState() => _PromilPageState();
}

class _PromilPageState extends State<PromilPage> {
  final Map<String, bool> checklist = {
    'vitamin': false,
    'air': false,
    'hubungan': false,
    'olahraga': false,
    'kafein': false,
    'tidur': false,
    'makan': false,
    'stres': false,
    'rokok': false,
    'ovulasi': false,
  };

  // ===== KALENDER OVULASI =====
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  // DateTime ovulationDay = DateTime.now().add(const Duration(days: 2));

  // ===== HASIL CHEKLIST PROMIL HARIAN =====
  double skorPromil = 0;
  String? hasilDeteksi;

  // ===== LOGIC DETEKSI =====
  // ===== DATA HISTORI MENSTRUASI =====
  // Contoh: hari pertama haid terakhir
  DateTime lastMenstruationStart = DateTime(2026, 1, 1);

  // Rata-rata siklus & lama haid
  int cycleLength = 28;
  int menstruationLength = 5;

  // ===== HITUNG TANGGAL =====
  DateTime? ovulationDay;
  List<DateTime> fertileDays = [];
  List<DateTime> menstruationDays = [];

  @override
  void initState() {
    super.initState();
    hitungKalender();

    setMenstruationData(
      startDate: widget.startDate,
      cycle: widget.cycleLength,
      length: widget.menstruationLength,
    );
  }

  void setMenstruationData({
    required DateTime startDate,
    required int cycle,
    required int length,
  }) {
    lastMenstruationStart = startDate;
    cycleLength = cycle;
    menstruationLength = length;
    hitungKalender();
  }

  void hitungKalender() {
    ovulationDay = lastMenstruationStart.add(Duration(days: cycleLength - 14));

    fertileDays = List.generate(
      6,
      (i) => ovulationDay!.subtract(Duration(days: 5 - i)),
    );

    menstruationDays = List.generate(
      menstruationLength,
      (i) => lastMenstruationStart.add(Duration(days: i)),
    );

    setState(() {});
  }

  // ================= KALENDER OVULASI =================
  Widget kalenderOvulasi() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Kalender Ovulasi",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: CalendarFormat.week,
            headerStyle: const HeaderStyle(formatButtonVisible: false),

            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },

            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, _) {
                if (menstruationDays.any((d) => isSameDay(d, day))) {
                  return buildCircleDay(day, Colors.redAccent);
                }

                if (ovulationDay != null && isSameDay(day, ovulationDay!)) {
                  return buildCircleDay(day, const Color(0xFFE26D8A));
                }

                if (fertileDays.any((d) => isSameDay(d, day))) {
                  return buildCircleDay(day, Colors.pink.shade200);
                }

                return null;
              },
            ),

            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
          ),

          const SizedBox(height: 12),

          /// ===== LEGEND =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              Legend(color: Colors.redAccent, label: "Menstruasi"),
              Legend(color: Colors.pink, label: "Masa Subur"),
              Legend(color: Color(0xFFE26D8A), label: "Ovulasi"),
            ],
          ),
        ],
      ),
    );
  }

  // ================= SIMPAN PROMIL KE DATABASE =================
  Future<void> simpanPromilKeDatabase() async {
    try {
      final response = await ApiService.simpanPromil(
        userId: widget.userId,
        checklist: checklist,
        skor: skorPromil.toInt(),
        hasil: hasilDeteksi ?? "",
      );

      if (response) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data promil berhasil disimpan 💕")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menyimpan data promil ❌")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void deteksiPromil() async {
    // ===== SKOR AWAL IDEAL =====
    double skor = 100;

    // ===== PENALTI FAKTOR POSITIF =====
    if (!checklist['vitamin']!) skor -= 10;
    if (!checklist['air']!) skor -= 5;
    if (!checklist['hubungan']!) skor -= 15;
    if (!checklist['olahraga']!) skor -= 5;
    if (!checklist['tidur']!) skor -= 10;
    if (!checklist['makan']!) skor -= 10;
    if (!checklist['ovulasi']!) skor -= 15;

    // ===== PENALTI FAKTOR NEGATIF =====
    if (checklist['kafein']!) skor -= 5;
    if (checklist['stres']!) skor -= 10;
    if (checklist['rokok']!) skor -= 15;

    // ===== BATAS MINIMAL =====
    if (skor < 0) skor = 0;

    // ===== STATUS PROMIL =====
    String status;
    if (skor >= 80) {
      status = "Kondisi tubuh sangat optimal untuk promil 💕";
    } else if (skor >= 60) {
      status = "Kondisi tubuh cukup baik, tetap jaga konsistensi 🌸";
    } else if (skor >= 40) {
      status = "Kondisi tubuh perlu ditingkatkan ⚠️";
    } else {
      status = "Kondisi tubuh belum optimal untuk promil ❗";
    }

    // ===== SET STATE =====
    setState(() {
      skorPromil = skor;
      hasilDeteksi = status;
    });

    // ===== SIMPAN KE DATABASE =====
    await simpanPromilKeDatabase();
  }

  // ================= CHEKLIST ITEM =================
  Widget checklistItem({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool?) onChanged,
  }) {
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFFE26D8A),
      checkboxShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        centerTitle: true,
        title: const Text(
          "JOURNEY PROMIL",
          style: TextStyle(
            color: Color(0xFFE26D8A),
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: const Icon(
                Icons.history,
                color: Color(0xFFE26D8A),
                size: 28,
              ),
              splashRadius: 24,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CatatanHarianPage(userId: widget.userId),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// === MASA SUBUR CARD ===
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 70,
                        height: 70,
                        child: CircularProgressIndicator(
                          value: 0.95,
                          strokeWidth: 7,
                          backgroundColor: Colors.pink.shade50,
                          valueColor: const AlwaysStoppedAnimation(
                            Color(0xFFE26D8A),
                          ),
                        ),
                      ),
                      const Text(
                        "95%",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Masa Subur Puncak",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Kondisi rahim dan hormon Anda saat ini sangat optimal untuk pembuahan.",
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// === KALENDER OVULASI ===
            kalenderOvulasi(),

            const SizedBox(height: 20),

            /// === CHECKLIST PROMIL ===
            const Text(
              "Checklist Promil Harian",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  checklistItem(
                    title: "Minum vitamin promil",
                    subtitle: "asam folat, vitamin D, zat besi",
                    value: checklist['vitamin']!,
                    onChanged: (v) => setState(() => checklist['vitamin'] = v!),
                  ),
                  checklistItem(
                    title: "Minum air putih cukup",
                    subtitle: "≥ 8 gelas",
                    value: checklist['air']!,
                    onChanged: (v) => setState(() => checklist['air'] = v!),
                  ),
                  checklistItem(
                    title: "Hubungan di masa subur",
                    subtitle: "muncul saat fertile window",
                    value: checklist['hubungan']!,
                    onChanged: (v) =>
                        setState(() => checklist['hubungan'] = v!),
                  ),
                  checklistItem(
                    title: "Olahraga ringan",
                    subtitle: "jalan kaki / stretching ±15 menit",
                    value: checklist['olahraga']!,
                    onChanged: (v) =>
                        setState(() => checklist['olahraga'] = v!),
                  ),
                  checklistItem(
                    title: "Kurangi kafein",
                    subtitle: "maks. 1 cangkir kopi",
                    value: checklist['kafein']!,
                    onChanged: (v) => setState(() => checklist['kafein'] = v!),
                  ),
                  checklistItem(
                    title: "Tidur cukup & berkualitas",
                    subtitle: "7–8 jam",
                    value: checklist['tidur']!,
                    onChanged: (v) => setState(() => checklist['tidur'] = v!),
                  ),
                  checklistItem(
                    title: "Konsumsi makanan bernutrisi",
                    subtitle: "sayur hijau, protein, buah",
                    value: checklist['makan']!,
                    onChanged: (v) => setState(() => checklist['makan'] = v!),
                  ),
                  checklistItem(
                    title: "Kelola stres",
                    subtitle: "napas dalam / me-time",
                    value: checklist['stres']!,
                    onChanged: (v) => setState(() => checklist['stres'] = v!),
                  ),
                  checklistItem(
                    title: "Hindari rokok & alkohol",
                    subtitle: "aktif / pasif",
                    value: checklist['rokok']!,
                    onChanged: (v) => setState(() => checklist['rokok'] = v!),
                  ),
                  checklistItem(
                    title: "Catat tanda ovulasi",
                    subtitle: "keputihan, nyeri ringan",
                    value: checklist['ovulasi']!,
                    onChanged: (v) => setState(() => checklist['ovulasi'] = v!),
                  ),

                  const SizedBox(height: 16),

                  /// === BUTTON DETEKSI ===
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE26D8A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: deteksiPromil,
                      child: const Text(
                        " Simpan",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// === HASIL DETEKSI (LANGSUNG MUNCUL) ===
            if (hasilDeteksi != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Hasil Cheklist Promil Hari Ini",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(hasilDeteksi!),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: skorPromil / 100,
                      color: const Color(0xFFE26D8A),
                      backgroundColor: Colors.grey.shade200,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Skor Promil: ${skorPromil.toStringAsFixed(0)}%",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),

            //// === HUBUNGAN SEKSUAL ===
            // GestureDetector(
            //   onTap: () async {
            //     final result = await Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //         builder: (_) => const HubunganSeksualPage(),
            //       ),
            //     );

            //     if (result != null) {
            //       simpanHubunganSeksual(
            //         tanggal: result['tanggal'],
            //         tanpaPengaman: result['tanpaPengaman'],
            //         puncakNafsu: result['puncakNafsu'],
            //         frekuensi: result['frekuensi'],
            //       );
            //     }
            //   },
            //   child: hubunganSeksualCard(),
            // ),
            const SizedBox(height: 24),

            /// === EDUKASI ===
            const Text(
              "Edukasi Untukmu",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      image: const DecorationImage(
                        image: AssetImage("assets/detox.jpg"),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: const Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          "Detox Rahim",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      image: const DecorationImage(
                        image: AssetImage("assets/posisi.jpg"),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: const Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          "Posisi Konsepsi",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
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
      ),
    );
  }
}

// ================= ITEM ICON =================
class SexualItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const SexualItem({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE1EA),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.pinkAccent),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

Widget buildCircleDay(DateTime day, Color color) {
  return Container(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: Text(
      '${day.day}',
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
  );
}

class Legend extends StatelessWidget {
  final Color color;
  final String label;

  const Legend({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
