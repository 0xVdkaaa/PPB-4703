// Splash screen (Praktikum 7): tampil 3 detik, lalu cek status login.
// Jika sudah login -> Dashboard, jika belum -> halaman Login/Register.
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';
import 'dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () async {
      final loggedIn = await _auth.isLoggedIn();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              loggedIn ? const DashboardScreen() : const AuthScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0F766E),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: Icon(Icons.spa, size: 96, color: Colors.white),
          ),
          SizedBox(height: 24),
          Center(
            child: Text(
              'Velora Skin',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 35,
              ),
            ),
          ),
          Center(
            child: Text(
              'Katalog & Kasir Skincare',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
          SizedBox(height: 32),
          Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
