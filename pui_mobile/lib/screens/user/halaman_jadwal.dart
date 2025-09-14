import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class JadwalDokterPage extends StatefulWidget {
  const JadwalDokterPage({Key? key}) : super(key: key);

  @override
  _JadwalDokterPageState createState() => _JadwalDokterPageState();
}

class _JadwalDokterPageState extends State<JadwalDokterPage> {
  List<String> daftarDokter = [];
  String? selectedDokter;
  List<Map<String, dynamic>> jadwalList = [];
  String? selectedHari;

  final List<String> hariList = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  @override
  void initState() {
    super.initState();
    _loadDaftarDokter();
  }

  Future<void> _loadDaftarDokter() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('dokter').get();
      final namaList = snapshot.docs.map((doc) => doc['name'].toString()).toList();
      setState(() {
        daftarDokter = namaList;
      });
    } catch (e) {
      _showAlert('Gagal', 'Gagal mengambil daftar dokter.');
    }
  }

  Future<void> _loadJadwal(String namaDokter) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('jadwal')
          .where('dokter', isEqualTo: namaDokter)
          .get();

      setState(() {
        jadwalList = snapshot.docs.map((doc) => Map<String, dynamic>.from(doc.data())).toList();
      });
    } catch (e) {
      _showAlert('Gagal', 'Gagal memuat jadwal.');
    }
  }

  DateTime _getDateForDay(String hari) {
    final now = DateTime.now();
    final hariKeInt = {
      'Senin': 1,
      'Selasa': 2,
      'Rabu': 3,
      'Kamis': 4,
      'Jumat': 5,
      'Sabtu': 6,
    };

    final currentMonday = now.subtract(Duration(days: now.weekday - 1));
    final hariIndex = hariKeInt[hari]!;
    return currentMonday.add(Duration(days: hariIndex - 1));
  }

  bool isJamDalamJadwal(String jamSlot, Map<String, dynamic> jadwal) {
    final format = DateFormat('HH:mm');
    final jam = format.parse(jamSlot);
    final start = format.parse(jadwal['jamStart']);
    final end = format.parse(jadwal['jamEnd']);
    return !jam.isBefore(start) && !jam.isAfter(end);
  }

  Future<void> simpanReservasi({
    required String dokter,
    required String hari,
    required String jam,
  }) async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        _showAlert('Error', 'User belum login.');
        return;
      }

      // Ambil data user dari Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists) {
        _showAlert('Error', 'Data pengguna tidak ditemukan.');
        return;
      }

      final namaUser = userDoc['name'];
      final jenisKelamin = userDoc['jenisKelamin'];

      // Simpan data reservasi
      await FirebaseFirestore.instance.collection('reservasi').add({
        'dokter': dokter,
        'hari': hari,
        'jam': jam,
        'namaUser': namaUser,
        'jenisKelamin': jenisKelamin,
        'uid': currentUser.uid,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _showAlert('Sukses', 'Reservasi berhasil disimpan!');
    } catch (e) {
      _showAlert('Error', 'Gagal menyimpan reservasi: $e');
    }
  }

  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jadwalHariIni = selectedHari == null
        ? []
        : jadwalList.where((j) => j['hari'] == selectedHari).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Jadwal Dokter')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Nama Dokter:', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: (selectedDokter == null ? daftarDokter : [selectedDokter!]).map((nama) {
                return GestureDetector(
                  onTap: selectedDokter == null
                      ? () {
                          setState(() {
                            selectedDokter = nama;
                            selectedHari = hariList.first;
                          });
                          _loadJadwal(nama);
                        }
                      : null,
                  child: Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: 8),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selectedDokter == nama ? Colors.blue : Colors.grey.shade400,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'dr. $nama',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 16),
          if (selectedDokter != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Pilih Hari:', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: hariList.map((hari) {
                      final isSelected = hari == selectedHari;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedHari = hari;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.green.shade100 : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Text(hari, style: TextStyle(fontSize: 12)),
                                Text(
                                  DateFormat('dd MMM').format(_getDateForDay(hari)),
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          SizedBox(height: 16),
          if (selectedDokter != null && selectedHari != null)
            Expanded(
              child: ListView.builder(
                itemCount: 9,
                itemBuilder: (context, index) {
                  final jam = '${(8 + index).toString().padLeft(2, '0')}:00';
                  final isInJadwal =
                      jadwalHariIni.any((jadwal) => isJamDalamJadwal(jam, jadwal));

                  final cardColor = isInJadwal ? Colors.green.shade400 : Colors.grey.shade600;
                  final textColor = Colors.white;
                  final statusText = isInJadwal ? 'Tersedia' : 'Tidak tersedia';
                  final statusIcon = isInJadwal ? Icons.check_circle : Icons.cancel;

                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    color: cardColor,
                    child: ListTile(
                      onTap: isInJadwal
                          ? () {
                              // Simpan reservasi ke Firestore
                              simpanReservasi(
                                dokter: selectedDokter!,
                                hari: selectedHari!,
                                jam: jam,
                              );
                            }
                          : null,
                      leading: Icon(statusIcon, color: Colors.white),
                      title: Text('Jam $jam',
                          style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                      trailing: Text(statusText,
                          style: TextStyle(fontStyle: FontStyle.italic, color: textColor)),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
