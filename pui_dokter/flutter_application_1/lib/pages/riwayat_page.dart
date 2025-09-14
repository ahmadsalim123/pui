import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class RiwayatPage extends StatefulWidget {
  @override
  _RiwayatPageState createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  late Future<List<Map<String, dynamic>>> _riwayatFuture;

  @override
  void initState() {
    super.initState();
    _riwayatFuture = fetchRiwayat();
  }

  Future<List<Map<String, dynamic>>> fetchRiwayat() async {
    final String uidDokter = FirebaseAuth.instance.currentUser!.uid;

    final cekStuntingSnapshot = await FirebaseFirestore.instance
        .collection('cekstunting')
        .where('hasilPenilaian', isNotEqualTo: null)
        .where('doctorId', isEqualTo: uidDokter)
        .orderBy('timestamp', descending: true)
        .get();

    List<Map<String, dynamic>> result = [];

    for (var doc in cekStuntingSnapshot.docs) {
      final data = doc.data();

      String userName = 'Tidak Diketahui';
      String? uidUser = data['uid'];

      if (uidUser != null) {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uidUser)
            .get();

        if (userDoc.exists) {
          userName = userDoc.data()?['name'] ?? 'Tidak Diketahui';
        }
      }

      result.add({
        'id': doc.id,
        'userName': userName,
        'hasilPenilaian': data['hasilPenilaian'],
        'waktuPenilaian': data['waktuPenilaian'],
      });
    }

    return result;
  }

  String formatWaktu(Timestamp? timestamp) {
    if (timestamp == null) return 'Tidak diketahui';
    final dateTime = timestamp.toDate();
    return DateFormat('dd MMM yyyy - HH:mm').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Riwayat Pasien')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _riwayatFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Belum ada riwayat penilaian.'));
          }

          final riwayatList = snapshot.data!;

          return ListView.builder(
            itemCount: riwayatList.length,
            itemBuilder: (context, index) {
              final item = riwayatList[index];
              final hasil = item['hasilPenilaian'] == 'terindikasi'
                  ? 'Terindikasi Stunting'
                  : 'Tidak Terindikasi';
              final waktu = formatWaktu(item['waktuPenilaian']);

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Icon(
                    item['hasilPenilaian'] == 'terindikasi'
                        ? Icons.warning
                        : Icons.check_circle,
                    color: item['hasilPenilaian'] == 'terindikasi'
                        ? Colors.red
                        : Colors.green,
                  ),
                  title: Text(item['userName']),
                  subtitle: Text('$hasil\n$waktu'),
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
