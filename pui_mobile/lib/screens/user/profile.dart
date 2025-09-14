import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../screens/isi_identitas_screen.dart';

class ProfilScreen extends StatelessWidget {
  final User user;

  const ProfilScreen({super.key, required this.user});

  Future<DocumentSnapshot> getUserData() async {
    return await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Anak'),
        backgroundColor: Colors.blue,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: getUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Data tidak ditemukan.'));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildProfileItem('Nama Anak', data['namaAnak']),
              _buildProfileItem('Jenis Kelamin', data['jenisKelamin']),
              _buildProfileItem('Tempat Lahir', data['tempatLahir']),
              _buildProfileItem('Tanggal Lahir', _formatTanggal(data['tanggalLahir'])),
              _buildProfileItem('Nama Ibu Kandung', data['namaIbu']),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => IsiIdentitasScreen(user: user)),
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profil'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileItem(String title, String? value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title),
        subtitle: Text(value ?? 'Belum diisi'),
      ),
    );
  }

  String _formatTanggal(dynamic tanggal) {
    if (tanggal == null) return 'Belum diisi';
    try {
      final date = (tanggal as Timestamp).toDate();
      return '${date.day}-${date.month}-${date.year}';
    } catch (_) {
      return tanggal.toString(); // fallback
    }
  }
}
