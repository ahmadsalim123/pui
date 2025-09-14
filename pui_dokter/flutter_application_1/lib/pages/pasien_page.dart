import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'detail_pasien_page.dart';
class PasienPage extends StatelessWidget {
  final String doctorId;

  PasienPage({required this.doctorId});

  Future<void> _initializeStatuses() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('cekstunting')
        .where('doctorId', isEqualTo: doctorId)
        .get();

    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (!data.containsKey('status')) {
        await doc.reference.update({'status': 'belum_dibaca'});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Jalankan init status saat halaman dibangun
    _initializeStatuses();

    return Scaffold(
      appBar: AppBar(title: Text('Daftar Pasien')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('cekstunting')
            .where('doctorId', isEqualTo: doctorId)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return Center(child: Text('Terjadi error: ${snapshot.error}'));
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final cekList = snapshot.data!.docs;

          if (cekList.isEmpty)
            return Center(child: Text('Tidak ada data pasien.'));

          return ListView.builder(
            itemCount: cekList.length,
            itemBuilder: (context, index) {
              final cekDoc = cekList[index];
              final data = cekDoc.data() as Map<String, dynamic>;
              final uid = data['uid'];
              final status = data['status'] ?? 'belum_dibaca';

              return FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .where('uid', isEqualTo: uid)
                    .limit(1)
                    .get(),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return ListTile(title: Text('Memuat data pengguna...'));
                  }

                  if (userSnapshot.hasError) {
                    return ListTile(title: Text('Error mengambil data pengguna'));
                  }

                  if (!userSnapshot.hasData || userSnapshot.data!.docs.isEmpty) {
                    return ListTile(title: Text('Pengguna tidak ditemukan'));
                  }

                  final userDoc = userSnapshot.data!.docs.first;
                  final userData = userDoc.data() as Map<String, dynamic>;

                  final userName = userData['name'] ?? 'Tanpa nama';
                  final gender = userData['jenisKelamin'] ?? '-';

                  return Card(
                    color: status == 'belum_dibaca' ? Colors.blue[50] : Colors.white,
                    child: ListTile(
                      title: Text(userName),
                      subtitle: Text('Jenis Kelamin: $gender'),
                      trailing: Text(status == 'belum_dibaca' ? '🔵 Baru' : '✅ Dibuka'),
onTap: () async {
  await FirebaseFirestore.instance
      .collection('cekstunting')
      .doc(cekDoc.id)
      .update({'status': 'dibuka'});

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DetailPasienPage(
        cekStuntingId: cekDoc.id,
        cekData: data,
        userName: userName,
      ),
    ),
  );
},

                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
