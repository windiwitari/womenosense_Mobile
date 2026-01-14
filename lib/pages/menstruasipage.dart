import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

class MenstruasiPage extends StatefulWidget {
  const MenstruasiPage({super.key});

  @override
  State<MenstruasiPage> createState() => _MenstruasiPageState();
}

class _MenstruasiPageState extends State<MenstruasiPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  DateTime? startPeriod;
  int periodLength = 5;

  List<DateTime> menstruationDays = [];
  List<DateTime> fertileDays = [];
  List<DateTime> predictedNextPeriod = [];
  DateTime? ovulationDay;

  List<DateTime> selectedPeriodDates = [];

  bool isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// ================== HITUNG LOGIC SIKLUS =====================
  int cycleLength = 28;

  void calculateCycle() {
    fertileDays.clear();
    predictedNextPeriod.clear();
    ovulationDay = null;

    if (menstruationDays.isEmpty) return;

    menstruationDays.sort((a, b) => a.compareTo(b));

    DateTime firstDay = menstruationDays.first;

    ovulationDay = firstDay.add(Duration(days: cycleLength - 14));

    DateTime fertileStart = ovulationDay!.subtract(const Duration(days: 5));
    DateTime fertileEnd = ovulationDay!.add(const Duration(days: 1));

    for (int i = 0; i <= fertileEnd.difference(fertileStart).inDays; i++) {
      fertileDays.add(
        DateTime(fertileStart.year, fertileStart.month, fertileStart.day + i),
      );
    }

    DateTime predictedStart = firstDay.add(Duration(days: cycleLength));

    for (int i = 0; i < periodLength; i++) {
      predictedNextPeriod.add(
        DateTime(
          predictedStart.year,
          predictedStart.month,
          predictedStart.day + i,
        ),
      );
    }

    setState(() {});
  }

  // Line 71
  String getPeriodStatus() {
      if (menstruationDays.isEmpty) return "Belum mengatur tanggal haid";

      // Gunakan tanggal yang dipilih (_selectedDay), jika tidak ada baru gunakan hari ini
      DateTime checkDate = _selectedDay ?? DateTime.now();

      for (int i = 0; i < menstruationDays.length; i++) {
        if (isSameDate(checkDate, menstruationDays[i])) {
          return "Periode haid: Hari ${i + 1}";
        }
      }
      return "Tidak dalam periode haid";
    }

  int? getDayIndex(DateTime day) {
    if (menstruationDays.isEmpty) return null;
    menstruationDays.sort((a, b) => a.compareTo(b));

    for (int i = 0; i < menstruationDays.length; i++) {
      if (isSameDate(menstruationDays[i], day)) {
        return i + 1;
      }
    }
    return null;
  }

  /// ===================== FUNGSI BUKA LINK ARTIKEL =====================
  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tidak dapat membuka link artikel")),
      );
    }
  }

  /// ===================== KIRIM API =====================
  Future<void> sendToAPI() async {
    if (menstruationDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Silahkan pilih tanggal haid dulu")),
      );
      return;
    }

    menstruationDays.sort((a, b) => a.compareTo(b));

    String startDate =
        "${menstruationDays.first.year}-${menstruationDays.first.month.toString().padLeft(2, '0')}-${menstruationDays.first.day.toString().padLeft(2, '0')}";

    String endDate =
        "${menstruationDays.last.year}-${menstruationDays.last.month.toString().padLeft(2, '0')}-${menstruationDays.last.day.toString().padLeft(2, '0')}";

    var response = await http.post(
      Uri.parse("http://127.0.0.1:5000/menstruasi.php"),
      body: {
        "user_id": "1",
        "start_date": startDate,
        "end_date": endDate,
        "cycle_length": cycleLength.toString(),
      },
    );

    try {
      var data = jsonDecode(response.body);
      if (data["status"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Berhasil disimpan ke database")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Gagal menyimpan")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Response tidak valid dari server")),
      );
    }
  }

  bool _isLoading = true; // State untuk loading
  Future<void> fetchData() async {
    try {
      var response = await http.get(
        Uri.parse("http://127.0.0.1:5000/get_menstruasi.php"),
      );

      var data = jsonDecode(response.body);
      if (data["status"] == true) {
        String startStr = data["data"]["start_date"];
        String endStr = data["data"]["end_date"];

        DateTime dbStart = DateTime.parse(startStr);
        DateTime dbEnd = DateTime.parse(endStr);

        List<DateTime> loadedDays = [];
        for (int i = 0; i <= dbEnd.difference(dbStart).inDays; i++) {
          loadedDays.add(dbStart.add(Duration(days: i)));
        }

        setState(() {
          menstruationDays = loadedDays;
          cycleLength = int.parse(data["data"]["cycle_length"].toString());
          calculateCycle();
        });
      }
    } catch (e) {
      print("Error fetching: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  // ================= NEW WIDGET: DYNAMIC INSIGHT =================
  Widget _buildDynamicInsight() {
    String title = "Tips Hari Ini";
    String message = "Pantau terus siklusmu untuk kesehatan yang lebih baik.";
    IconData icon = Icons.lightbulb_outline;

    DateTime dateToCheck = _selectedDay ?? DateTime.now();  

    bool isHaid = menstruationDays.any((d) => isSameDate(d, dateToCheck));
    bool isSubur = fertileDays.any((d) => isSameDate(d, dateToCheck));

    if (isHaid) {
      title = "Fase Menstruasi";
      message = "Minum air hangat untuk meredakan kram dan kurangi kafein.";
      icon = Icons.water_drop;
    } else if (isSubur) {
      title = "Masa Subur";
      message = "Waktu yang tepat untuk promil. Jaga asupan nutrisi.";
      icon = Icons.favorite;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.pink.shade100),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.pink, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.pink)),
                Text(message,
                    style:
                        const TextStyle(fontSize: 13, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= NEW WIDGET: ARTICLE CAROUSEL (DENGAN LINK) =================
  Widget _buildArticleCarousel() {
    final List<Map<String, String>> articles = [
      {
        "title": "Masa Ovulasi & Cara Hitungnya",
        "img": "https://res.cloudinary.com/dk0z4ums3/image/upload/v1641189895/attached_image/menghitung-masa-subur-wanita-setelah-haid-0-alodokter.jpg",
        "url": "https://www.alodokter.com/menghitung-masa-subur-wanita-setelah-haid"
      },
      {
        "title": "Makanan Sehat Saat Haid",
        "img": "https://cdn.hellosehat.com/wp-content/uploads/2020/12/a95b9e82-shutterstock_1382373449.jpg?w=1080&q=100",
        "url": "https://hellosehat.com/wanita/menstruasi/makanan-saat-haid-yang-dianjurkan/"
      },
      {
        "title": "Olahraga Aman Saat Haid",
        "img": "https://cdn.hellosehat.com/wp-content/uploads/2023/10/99842153-olahraga-saat-menstruasi.jpg?w=1080&q=100",
        "url": "https://hellosehat.com/wanita/menstruasi/makanan-saat-haid-yang-dianjurkan/"
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Edukasi Kesehatan",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: articles.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () => _launchURL(articles[index]['url']!),
                child: Container(
                  width: 250,
                  margin: const EdgeInsets.only(right: 15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: DecorationImage(
                      image: NetworkImage(articles[index]['img']!),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                          Colors.black.withOpacity(0.3), BlendMode.darken),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        articles[index]['title']!,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= CUSTOM CALENDAR =================
  void openCustomCalendar() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        List<DateTime> tempSelectedDates = [...menstruationDays];

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          minChildSize: 0.60,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setStateSheet) {
                return SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          "Pilih Tanggal Haid",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TableCalendar(
                          firstDay: DateTime.utc(2020, 1, 1),
                          lastDay: DateTime.utc(2035, 12, 31),
                          focusedDay: _focusedDay,
                          selectedDayPredicate: (day) => tempSelectedDates
                              .any((d) => isSameDate(d, day)),
                          onDaySelected: (day, focusedDay) {
                            setStateSheet(() {
                              bool alreadySelected = tempSelectedDates
                                  .any((d) => isSameDate(d, day));

                              if (alreadySelected) {
                                tempSelectedDates.removeWhere(
                                    (d) => isSameDate(d, day));
                              } else {
                                tempSelectedDates.add(day);
                              }
                            });
                          },
                          calendarStyle: CalendarStyle(
                            todayDecoration: BoxDecoration(
                              color: Colors.pink.shade200,
                              shape: BoxShape.circle,
                            ),
                            selectedDecoration: const BoxDecoration(
                              color: Colors.pink,
                              shape: BoxShape.circle,
                            ),
                          ),
                          headerStyle: const HeaderStyle(
                            formatButtonVisible: false,
                            titleCentered: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                "Batal",
                                style: TextStyle(color: Colors.pink),
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pink,
                              ),
                              onPressed: () async {
                                menstruationDays = tempSelectedDates;
                                calculateCycle();
                                setState(() {});
                                Navigator.pop(context);
                                await sendToAPI();
                              },
                              child: const Text("Simpan", style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Siklus Menstruasi",
          style: TextStyle(
            color: Color(0xffd28b8b),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TableCalendar(
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (context, day, focusedDay) {
                          bool isMenstruation = menstruationDays
                              .any((d) => isSameDate(d, day));
                          bool isFertile =
                              fertileDays.any((d) => isSameDate(d, day));
                          bool isPredicted = predictedNextPeriod
                              .any((d) => isSameDate(d, day));
                          bool isOvulation = ovulationDay != null &&
                              isSameDate(day, ovulationDay!);

                          if (isMenstruation) {
                            return circle(day.day, const Color(0xffFF7C9E));
                          } else if (isOvulation) {
                            return circle(day.day, Colors.purple);
                          } else if (isFertile) {
                            return circle(day.day, Colors.green);
                          } else if (isPredicted) {
                            return circle(day.day, Colors.blueAccent);
                          }
                          return null;
                        },
                      ),
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2035, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDay, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      calendarStyle: const CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: Color(0xFFE8A4A4),
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: Color(0xFFDA6D8B),
                          shape: BoxShape.circle,
                        ),
                      ),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Dynamic Insight Card
                  _buildDynamicInsight(),
                  
                  const SizedBox(height: 20),

              /// SINKRONISASI LOGIKA TAMPILAN KARTU
              if (_selectedDay != null && menstruationDays.any((d) => isSameDate(d, _selectedDay!)))
                infoCard()
              else if (menstruationDays.isNotEmpty)
                statusCard(),
                
                  const SizedBox(height: 25),
                  
                  // Article Carousel
                  _buildArticleCarousel(),
                  
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8678A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: openCustomCalendar,
                      child: const Text(
                        "Edit tanggal periode haid",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// ==== WIDGET KECIL ====
  Widget circle(int day, Color color) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        "$day",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget infoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: box(),
      child: Column(
        children: [
          const Text(
            "Sedang Haid",
            style: TextStyle(
              color: Color(0xffE8678A),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Hari ke-${getDayIndex(_selectedDay!) ?? '-'}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget statusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: box(),
      child: Center(
        child: Text(
          getPeriodStatus(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  BoxDecoration box() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black12.withOpacity(0.05),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}