import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RiwayatScreen extends StatelessWidget {
  final User user;

  const RiwayatScreen({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Konsultasi'),
        backgroundColor: Colors.lightBlue.shade600,
      ),
      body: Center(
        child: Text(
          'Belum ada riwayat konsultasi untuk akun:\n${user.email}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
