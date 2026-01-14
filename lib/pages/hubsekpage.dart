// import 'package:flutter/material.dart';

// class HubunganSeksualPage extends StatefulWidget {
//   const HubunganSeksualPage({super.key});

//   @override
//   State<HubunganSeksualPage> createState() => _HubunganSeksualPageState();
// }

// class _HubunganSeksualPageState extends State<HubunganSeksualPage> {
//   bool kondom = true;
//   bool puncakNafsu = true;
//   int kali = 0;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         leading: const BackButton(color: Colors.black),
//         title: const Text(
//           "Hubungan Seksual",
//           style: TextStyle(
//             color: Colors.black,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         centerTitle: true,
//       ),

//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [

//             /// ===== KONDOM =====
//             const Text(
//               "Kondom",
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 optionItem(
//                   label: "Terlindung",
//                   selected: kondom,
//                   onTap: () => setState(() => kondom = true),
//                   icon: Icons.shield,
//                 ),
//                 optionItem(
//                   label: "Tak terlindung",
//                   selected: !kondom,
//                   onTap: () => setState(() => kondom = false),
//                   icon: Icons.shield_outlined,
//                 ),
//               ],
//             ),

//             const SizedBox(height: 32),

//             /// ===== PUNCAK NAFSU =====
//             const Text(
//               "Puncak nafsu wanita",
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 optionItem(
//                   label: "Ya",
//                   selected: puncakNafsu,
//                   onTap: () => setState(() => puncakNafsu = true),
//                   icon: Icons.favorite,
//                 ),
//                 optionItem(
//                   label: "Tak Ada",
//                   selected: !puncakNafsu,
//                   onTap: () => setState(() => puncakNafsu = false),
//                   icon: Icons.favorite_border,
//                 ),
//               ],
//             ),

//             const SizedBox(height: 32),

//             /// ===== KALI =====
//             const Text(
//               "kali",
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 counterButton(
//                   icon: Icons.remove,
//                   onTap: () {
//                     if (kali > 0) setState(() => kali--);
//                   },
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: Text(
//                     "$kali",
//                     style: const TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//                 counterButton(
//                   icon: Icons.add,
//                   onTap: () => setState(() => kali++),
//                 ),
//               ],
//             ),

//             const Spacer(),

//             /// ===== SIMPAN =====
//             SizedBox(
//               width: double.infinity,
//               height: 52,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFFFF6FAE),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                 ),
//                 onPressed: () {
//                   Navigator.pop(context, {
//                     'tanggal': DateTime.now(),
//                     'tanpaPengaman': !kondom,
//                     'puncakNafsu': puncakNafsu,
//                     'frekuensi': kali,
//                   });
//                 },
//                 child: const Text(
//                   "Simpan",
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// ===== OPTION ITEM =====
//   Widget optionItem({
//     required String label,
//     required bool selected,
//     required VoidCallback onTap,
//     required IconData icon,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Column(
//         children: [
//           Container(
//             width: 70,
//             height: 70,
//             decoration: BoxDecoration(
//               color: selected ? const Color(0xFFFFD6E5) : const Color(0xFFFFF0F5),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, color: Colors.pink),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             label,
//             style: TextStyle(
//               color: selected ? Colors.black : Colors.grey,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// ===== COUNTER BUTTON =====
//   Widget counterButton({
//     required IconData icon,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 44,
//         height: 44,
//         decoration: const BoxDecoration(
//           color: Color(0xFFFFD6E5),
//           shape: BoxShape.circle,
//         ),
//         child: Icon(icon, color: Colors.pink),
//       ),
//     );
//   }
// }
