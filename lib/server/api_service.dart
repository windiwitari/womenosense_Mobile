import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      "http://127.0.0.1:5000/womenosense_api/";

  //  Ambil data promil hari ini
  static Future<bool> simpanPromil({
  required int userId,
  required Map<String, bool> checklist,
  required int skor,
  required String hasil,
}) async {
  final response = await http.post(
    Uri.parse("http://127.0.0.1:5000/simpan_promil.php"),
    headers: {
      "Content-Type": "application/json",
    },
    body: jsonEncode({
      "user_id": userId,
      "tanggal": DateTime.now().toIso8601String().substring(0, 10),

      "vitamin": checklist['vitamin']! ? 1 : 0,
      "air": checklist['air']! ? 1 : 0,
      "hubungan": checklist['hubungan']! ? 1 : 0,
      "olahraga": checklist['olahraga']! ? 1 : 0,
      "kafein": checklist['kafein']! ? 1 : 0,
      "tidur": checklist['tidur']! ? 1 : 0,
      "makan": checklist['makan']! ? 1 : 0,
      "stres": checklist['stres']! ? 1 : 0,
      "rokok": checklist['rokok']! ? 1 : 0,
      "ovulasi": checklist['ovulasi']! ? 1 : 0,

      "skor": skor,
      "hasil": hasil,
    }),
  );

  final data = jsonDecode(response.body);
  return data['status'] == "success";
}

// HISTORY PROMIL
static Future<List<dynamic>> getHistoryPromil(int userId) async {
  final response = await http.get(
    Uri.parse(
      "http://127.0.0.1:5000/get_promil_history.php?user_id=$userId"
    ),
  );

   final json = jsonDecode(response.body);

  if (json['status'] == 'success') {
    return json['data'];
  } else {
    return [];
  }
}
}