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
  String? namaDokter;
  List<Map<String, dynamic>> jadwalList = [];
  String? selectedHari;

  final List<String> hariList = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  @override
  void initState() {
    super.initState();
    _loadNamaDokter();
  }

  Future<void> _loadNamaDokter() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final userDoc =
          await FirebaseFirestore.instance.collection('dokter').doc(uid).get();

      final nama = userDoc.data()?['name'];
      if (nama != null) {
        setState(() {
          namaDokter = nama;
        });
        _loadJadwal(nama);
      }
    } catch (e) {
      _showAlert('Gagal', 'Gagal mengambil nama dokter.');
    }
  }

  Future<void> _loadJadwal(String namaDokter) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('jadwal')
          .where('dokter', isEqualTo: namaDokter)
          .get();

      final jadwalData = querySnapshot.docs.map((doc) => doc.data()).toList();

      setState(() {
        jadwalList = List<Map<String, dynamic>>.from(jadwalData);
      });
    } catch (e) {
      _showAlert('Gagal', 'Gagal memuat jadwal.');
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
            child: Text('Tutup'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  bool isJamDalamJadwal(String jamSlot, Map<String, dynamic> jadwal) {
    final format = DateFormat('HH:mm');
    final jam = format.parse(jamSlot);
    final start = format.parse(jadwal['jamStart']);
    final end = format.parse(jadwal['jamEnd']);
    return !jam.isBefore(start) && !jam.isAfter(end);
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

  bool isHariDalamMingguIni(String hari) {
    final now = DateTime.now();
    final currentMonday = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek = currentMonday;
    final endOfWeek = currentMonday.add(Duration(days: 5));
    final tanggalHariItu = _getDateForDay(hari);

    return tanggalHariItu.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
        tanggalHariItu.isBefore(endOfWeek.add(Duration(days: 1)));
  }

  @override
  Widget build(BuildContext context) {
    final jadwalHariIni = jadwalList
        .where((j) => j['hari'] == selectedHari)
        .toList();

    final hariMingguIni = hariList.where(isHariDalamMingguIni).toList();
    if (selectedHari == null && hariMingguIni.isNotEmpty) {
      selectedHari = hariMingguIni.first;
    }

    return Scaffold(
      appBar: AppBar(title: Text('Jadwal bekerja')),
      body: namaDokter == null
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: hariMingguIni.map((hari) {
                      final selected = hari == selectedHari;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: SizedBox(
                          width: 70, // Lebar kotak dikurangi
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedHari = hari;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: selected
                                    ? Colors.blue.shade100
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    hari,
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    DateFormat('dd MMM').format(_getDateForDay(hari)),
                                    style: TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: 9, // jam 08:00 - 16:00
                    itemBuilder: (context, index) {
                      final jam =
                          (8 + index).toString().padLeft(2, '0') + ':00';

                      final isInJadwal = jadwalHariIni.any(
                        (jadwal) => isJamDalamJadwal(jam, jadwal),
                      );

                      return Card(
                        margin:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        color: isInJadwal
                            ? Colors.blue.shade100
                            : Colors.grey.shade200,
                        child: ListTile(
                          title: Text(
                            'Jam $jam',
                            style: TextStyle(
                              color: isInJadwal
                                  ? Colors.blue.shade900
                                  : Colors.black87,
                              fontWeight: isInJadwal
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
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
