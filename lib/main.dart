import 'package:flutter/material.dart';
// import 'package:womenosenseapp/pages/faceanalysis.dart';
import 'auth/splashscreen.dart';
import 'auth/loginpage.dart';
import 'auth/registerpage.dart';
import 'pages/menstruasipage.dart';
// import 'pages/homepage.dart';
import 'pages/menopausepage.dart';
import 'pages/chatdoctorpage.dart';
import 'pages/chatbotpage.dart';
import 'pages/profile.dart';
import 'pages/faceanalysis.dart';
import 'pages/promilpage.dart';


void main() {
  runApp(const WomenoSenseApp());
}

class WomenoSenseApp extends StatelessWidget {
  const WomenoSenseApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WomenoSense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFC27676),
            primary: const Color(0xFFC27676), // Rose tegas
            surface: Colors.white,
            secondary: const Color(0xFF4A4A4A), // Charcoal
          ),
          scaffoldBackgroundColor: const Color(0xFFFAFAFA), // Abu-abu sangat muda agar kartu putih "pop up"
          fontFamily: 'Poppins', // Gunakan Poppins untuk kesan lebih premium
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Color(0xFF4A4A4A),
            elevation: 0.5,
          ),
        ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        // '/home': (context) => const HomePage(),
        '/menstruasi': (context) => const MenstruasiPage(),
        '/menopause': (context) => const MenopausePage(), 
        '/chatdoctor': (context) => const ChatDoctorPage(),
        '/chatbot': (context) => ChatbotPage(username: ""),
        '/profile': (context) => ProfilePage(username: ""),
        '/faceanalysis': (context) => FaceAnalysisPage(),
        // '/promil': (context) => const PromilPage(),
      },
    );
  }
}