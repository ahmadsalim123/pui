import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/isi_identitas.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // ❗ Navigasi aman setelah frame pertama selesai dirender
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLoginStatus();
    });
  }

  void _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final userId = prefs.getString('userId');

    if (isLoggedIn && userId != null) {
      final doc = await FirebaseFirestore.instance.collection('dokter').doc(userId).get();

      if (!doc.exists) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      } else {
        final data = doc.data() as Map<String, dynamic>;
final user = FirebaseAuth.instance.currentUser;

if (user == null) {
  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  return;
}

if (data['spesialis'] == null || data['spesialis'] == '') {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => InputDokterPage(user: user)),
  );
} else {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => HalamanDokter(user: user, doctorId: user.uid)),
  );
}

      }
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
