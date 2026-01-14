import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../server/api_service.dart';

class CatatanHarianPage extends StatefulWidget {
  final int userId;
  const CatatanHarianPage({super.key, required this.userId});

  @override
  State<CatatanHarianPage> createState() => _CatatanHarianPageState();
}

class _CatatanHarianPageState extends State<CatatanHarianPage> {
  final Color primaryRose = const Color(0xFFC27676);
  final Color charcoalText = const Color(0xFF4A4A4A);
  final Color accentPink = const Color(0xFFFDEFEF);

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<String, Map<String, dynamic>> _dailyChecklist = {};
  Set<String> tanggalChecklist = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    final data = await ApiService.getHistoryPromil(widget.userId);

    Map<String, Map<String, dynamic>> temp = {};
    Set<String> tanggalTemp = {};

    for (var item in data) {
      tanggalTemp.add(item['tanggal']);
      temp[item['tanggal']] = Map<String, dynamic>.from(item);
    }

    setState(() {
      _dailyChecklist = temp;
      tanggalChecklist = tanggalTemp;
      isLoading = false;
    });
  }

  final Map<String, String> checklistLabel = {
    "vitamin": "Minum Vitamin",
    "air": "Minum Air",
    "hubungan": "Hubungan di Masa Subur",
    "olahraga": "Olahraga",
    "kafein": "Kurangi Kafein",
    "tidur": "Tidur Cukup",
    "makan": "Makan Sehat",
    "stres": "Kelola Stres",
    "rokok": "Hindari Rokok & Alkohol",
    "ovulasi": "Masa Ovulasi",
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Catatan Harian Promil"),
        backgroundColor: Colors.white,
        foregroundColor: charcoalText,
        elevation: 0.5,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TableCalendar(
                  firstDay: DateTime(2025, 12, 1),
                  lastDay: DateTime(2026, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, _) {
                      String dateKey =
                          "${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}";

                      bool isToday = isSameDay(day, DateTime.now());
                      bool hasChecklist = tanggalChecklist.contains(dateKey);

                      // 🌸 TANGGAL ADA CHECKLIST (BUKAN HARI INI)
                      if (hasChecklist && !isToday) {
                        return Container(
                          margin: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: accentPink, // warna checklist
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              color: charcoalText,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }

                      return null;
                    },
                  ),

                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },

                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),

                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: primaryRose.withOpacity(0.4), // HARI INI
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: BoxDecoration(
                      color: primaryRose, // SELECTED
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _buildChecklistCard(),
              ],
            ),
    );
  }

  Widget _buildChecklistCard() {
    if (_selectedDay == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text("Pilih tanggal untuk melihat catatan"),
      );
    }

    String dateKey =
        "${_selectedDay!.year.toString().padLeft(4, '0')}-${_selectedDay!.month.toString().padLeft(2, '0')}-${_selectedDay!.day.toString().padLeft(2, '0')}";

    Map<String, dynamic>? data = _dailyChecklist[dateKey];

    if (data == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          "Belum ada catatan untuk ${_selectedDay!.day}-${_selectedDay!.month}-${_selectedDay!.year}",
          textAlign: TextAlign.center,
        ),
      );
    }

    String formatDate(DateTime date) {
      return "${date.year.toString().padLeft(4, '0')}-"
          "${date.month.toString().padLeft(2, '0')}-"
          "${date.day.toString().padLeft(2, '0')}";
    }

    /// 🔥 CARD NAIK KE ATAS
    return Padding(
      padding: const EdgeInsets.only(top: 20), // 👈 ATUR DI SINI
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Card(
            color: accentPink,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tanggal: ${_selectedDay!.day}-${_selectedDay!.month}-${_selectedDay!.year}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: charcoalText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Checklist:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const SizedBox(height: 6),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: checklistLabel.entries.map((entry) {
                      final key = entry.key;
                      final label = entry.value;

                      if (data[key] == 1) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text("- $label ✅"),
                        );
                      }
                      return const SizedBox();
                    }).toList(),
                  ),

                  const SizedBox(height: 10),
                  Text(
                    "Catatan: ${data['catatan'] ?? '-'}",
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
