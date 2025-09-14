import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Untuk menggunakan Firebase Authentication

class KonsultasiPage extends StatelessWidget {
Future<List<Map<String, dynamic>>> fetchDokterWithJadwal() async {
  final dokterSnapshot = await FirebaseFirestore.instance.collection('dokter').get();
  final dokterDocs = dokterSnapshot.docs;

  List<Map<String, dynamic>> dokterList = [];

  for (var doc in dokterDocs) {
    final data = doc.data();

    // Validasi kelengkapan data dasar
    if (data['name'] == null || data['spesialis'] == null || data['jenis_kelamin'] == null || data['whatsapp'] == null) {
      continue; // Lewati jika ada yang kosong
    }

    // Ambil semua jadwal berdasarkan nama dokter
    final jadwalSnapshot = await FirebaseFirestore.instance
        .collection('jadwal')
        .where('dokter', isEqualTo: data['name']) // cocokkan dengan field 'dokter'
        .get();

    // Lewati jika tidak ada jadwal
    if (jadwalSnapshot.docs.isEmpty) {
      continue;
    }

    String jadwalText = jadwalSnapshot.docs.map((doc) {
      final hari = doc['hari'] ?? '';
      final jamStart = doc['jamStart'] ?? '';
      final jamEnd = doc['jamEnd'] ?? '';
      return '$hari, $jamStart - $jamEnd';
    }).join(', ');

    dokterList.add({
      'nama': data['name'],
      'spesialis': data['spesialis'],
      'jenisKelamin': data['jenis_kelamin'],
      'jadwal': jadwalText,
      'whatsapp': _formatWhatsappNumber(data['whatsapp']),
    });
  }

  return dokterList;
}


  // Fungsi untuk memformat nomor WhatsApp menjadi format internasional
  String _formatWhatsappNumber(String number) {
    // Pastikan nomor dimulai dengan '0' diubah menjadi '62' (kode negara Indonesia)
    if (number.startsWith('0')) {
      number = '62${number.substring(1)}';
    }
    return number;
  }

  // Fungsi untuk mengambil nama pengguna dari Firestore (menggunakan uid yang didapat dari FirebaseAuth)
  Future<String> _getUserName() async {
    final user = FirebaseAuth.instance.currentUser; // Dapatkan pengguna yang sedang login
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid) // Gunakan uid dari Firebase Authentication
          .get();

      if (doc.exists) {
        return doc['name'] ?? 'Pengguna'; // Ambil nama pengguna
      } else {
        return 'Pengguna';
      }
    } else {
      return 'Pengguna';
    }
  }

  void _launchWhatsApp(String number, String name) async {
    final message = Uri.encodeComponent("Halo Dokter, saya $name ingin berkonsultasi.");
    final uri = Uri.parse("https://wa.me/$number?text=$message");

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Tidak dapat membuka WhatsApp.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Jadwal Konsultasi Dokter")),
      body: FutureBuilder<List<Map<String, dynamic>>>( 
        future: fetchDokterWithJadwal(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Data dokter tidak tersedia."));
          }

          final dokterList = snapshot.data!;

          return ListView.builder(
            itemCount: dokterList.length,
            itemBuilder: (context, index) {
              final dokter = dokterList[index];

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  leading: Icon(Icons.person, size: 40),
                  title: Text(dokter['nama']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Spesialis: ${dokter['spesialis']}'),
                      Text('Jenis Kelamin: ${dokter['jenisKelamin']}'),
                      Text('Jadwal: ${dokter['jadwal']}'),
                    ],
                  ),
                  trailing: dokter['whatsapp'].isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.chat, color: Colors.green),
                          onPressed: () async {
                            // Ambil nama pengguna dari Firestore
                            final userName = await _getUserName();
                            _launchWhatsApp(dokter['whatsapp'], userName);
                          },
                        )
                      : null,
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
