import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'pasien_page.dart';
import 'jadwal_page.dart';
import 'konsultasi_page.dart';
import 'riwayat_page.dart';
import 'profilePage.dart'; // Import ProfilePage

class HalamanDokter extends StatelessWidget {
  final User user;
  final String doctorId;

  const HalamanDokter({super.key, required this.user, required this.doctorId}); // ✅ Perbaikan di sini



  // Fungsi untuk mengambil nama dokter dari Firestore
  Future<String> getUserName() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('dokter') // Ganti jika nama koleksi berbeda
        .doc(user.uid)
        .get();

    if (doc.exists && doc.data() != null) {
      final data = doc.data() as Map<String, dynamic>;
      return data['name'] ?? 'Dokter';
    } else {
      return 'Dokter';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlue[50],
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          child: AppBar(
            backgroundColor: Colors.blue,
            toolbarHeight: 50,
            title: FutureBuilder<String>(
              future: getUserName(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Text('Halo, ...');
                } else if (snapshot.hasError) {
                  return const Text('Halo, Dokter');
                } else {
                  return Text('Halo, dr. ${snapshot.data}');
                }
              },
            ),
            actions: [
              IconButton(
                iconSize: 30,
                icon: const Icon(Icons.notifications),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tidak ada notifikasi baru')),
                  );
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.account_circle, size: 30),
                onSelected: (value) async {
                  if (value == 'Profile') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfilePage(user: user)),
                    );
                  } else if (value == 'Logout') {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pop(context); // Kembali ke halaman login
                  }
                },
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem<String>(
                    value: 'Profile',
                    child: const Text('Profile'),
                  ),
                  PopupMenuItem<String>(
                    value: 'Logout',
                    child: const Text('Logout'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.1,
          children: [
            _buildTile(context, Icons.people, 'Pasien', PasienPage(doctorId: doctorId)),
            _buildTile(context, Icons.schedule, 'Jadwal', JadwalDokterPage()),
            // _buildTile(context, Icons.chat, 'Konsultasi', const KonsultasiPage()),
            _buildTile(context, Icons.history, 'Riwayat', RiwayatPage()),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, IconData icon, String label, Widget page) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(2, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue,
              radius: 30,
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}
