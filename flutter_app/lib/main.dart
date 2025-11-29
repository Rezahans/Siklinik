import 'package:flutter/material.dart';
import 'screens/patient_home.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clinic AI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B0000), // Dark Red
          primary: const Color(0xFF8B0000),
          secondary: Colors.pinkAccent,
          surface: Colors.white,
          background: Colors.white,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF8B0000),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B0000),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      // Simple routing for MVP
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/patient': (context) => const PatientHome(),
        '/doctor': (context) => const LoginScreen(),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_hospital, size: 80, color: Color(0xFF8B0000)),
            const SizedBox(height: 20),
            const Text('Clinic AI', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.person),
              label: const Text('Masuk sebagai Pasien'),
              onPressed: () => Navigator.pushNamed(context, '/patient'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              icon: const Icon(Icons.medical_services),
              label: const Text('Masuk sebagai Dokter'),
              onPressed: () => Navigator.pushNamed(context, '/doctor'),
            ),
          ],
        ),
      ),
    );
  }
}
