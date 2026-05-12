import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../auth/login_screen.dart';
import '../main_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Beri jeda 2 detik biar logonya kelihatan
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;

    // Cek apakah ada user yang sedang login di Supabase
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      // Kalau sudah login, langsung ke halaman utama
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigation()),
      );
    } else {
      // Kalau belum, arahkan ke halaman login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primaryNavy,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ikon atau Logo Aplikasi
            Icon(
              Icons.fastfood_rounded,
              size: 100,
              color: AppColors.accentSoftPink,
            ),
            SizedBox(height: 24),
            // Nama Aplikasi
            Text(
              'Aplikasi Pemesanan Makanan',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 48),
            // Animasi Loading
            CircularProgressIndicator(
              color: AppColors.accentSoftPink,
            ),
          ],
        ),
      ),
    );
  }
}