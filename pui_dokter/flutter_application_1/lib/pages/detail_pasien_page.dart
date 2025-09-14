import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DetailPasienPage extends StatefulWidget {
  final String cekStuntingId;
  final Map<String, dynamic> cekData;
  final String userName;

  DetailPasienPage({
    required this.cekStuntingId,
    required this.cekData,
    required this.userName,
  });

  @override
  _DetailPasienPageState createState() => _DetailPasienPageState();
}

class _DetailPasienPageState extends State<DetailPasienPage> {
  String? hasilPenilaian;
  bool isLoading = false;

  Map<String, Map<String, dynamic>> daftarPertanyaan = {};
  bool isPertanyaanLoaded = false;

  Future<void> loadPertanyaan() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('questions').get();
      final Map<String, Map<String, dynamic>> loaded = {};

      for (var doc in snapshot.docs) {
        loaded[doc.id] = {
          'questionText': doc['questionText'] ?? doc.id,
          'category': doc['category'] ?? 'lainnya',
        };
      }

      setState(() {
        daftarPertanyaan = loaded;
        isPertanyaanLoaded = true;
      });
    } catch (e) {
      print("Gagal memuat pertanyaan: $e");
    }
  }

  Future<void> simpanPenilaian() async {
    if (hasilPenilaian == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pilih hasil penilaian terlebih dahulu')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('cekstunting')
          .doc(widget.cekStuntingId)
          .update({
        'status': 'dibuka',
        'hasilPenilaian': hasilPenilaian,
        'waktuPenilaian': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Penilaian berhasil disimpan')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan penilaian: $e')),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadPertanyaan();
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> jawabanMap =
        widget.cekData['answers'] != null
            ? Map<String, dynamic>.from(widget.cekData['answers'])
            : {};

    final List<MapEntry<String, dynamic>> jawabanList = jawabanMap.entries.toList();

    // Kelompokkan berdasarkan kategori
    final Map<String, List<MapEntry<String, dynamic>>> jawabanBerdasarkanKategori = {};

    for (var entry in jawabanList) {
      final pertanyaan = daftarPertanyaan[entry.key];
      final kategori = pertanyaan?['category'] ?? 'lainnya';

      if (!jawabanBerdasarkanKategori.containsKey(kategori)) {
        jawabanBerdasarkanKategori[kategori] = [];
      }

      jawabanBerdasarkanKategori[kategori]!.add(entry);
    }

    // Urutan kategori
    final List<String> urutanKategori = ['identitas', 'riwayat_kesehatan', 'pola_asuh'];

    return Scaffold(
      appBar: AppBar(title: Text('Detail Pasien: ${widget.userName}')),
      body: isPertanyaanLoaded
          ? Padding(
              padding: EdgeInsets.all(16),
              child: ListView(
                children: [
                  Text('Jawaban Pasien:', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),

                  // Tampilkan berdasarkan kategori
                  ...urutanKategori.map((kategori) {
                    final listJawaban = jawabanBerdasarkanKategori[kategori] ?? [];

                    if (listJawaban.isEmpty) return SizedBox();

                    String labelKategori = kategori
                        .replaceAll('_', ' ')
                        .split(' ')
                        .map((e) => e[0].toUpperCase() + e.substring(1))
                        .join(' ');

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(labelKategori, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(height: 6),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: listJawaban.length,
                          itemBuilder: (context, index) {
                            final entry = listJawaban[index];
                            final teksPertanyaan = daftarPertanyaan[entry.key]?['questionText'] ?? entry.key;
                            final jawaban = entry.value;

                            return ListTile(
                              leading: CircleAvatar(
                                radius: 14,
                                backgroundColor: Colors.green,
                                child: Text('${index + 1}', style: TextStyle(color: Colors.white, fontSize: 14)),
                              ),
                              title: Text(teksPertanyaan),
                              subtitle: Text(jawaban.toString()),
                            );
                          },
                        ),
                        SizedBox(height: 16),
                      ],
                    );
                  }),

                  SizedBox(height: 24),
                  Text('Penilaian Dokter:', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  RadioListTile<String>(
                    title: Text('Terindikasi Stunting'),
                    value: 'terindikasi',
                    groupValue: hasilPenilaian,
                    onChanged: (value) => setState(() => hasilPenilaian = value),
                  ),
                  RadioListTile<String>(
                    title: Text('Tidak Terindikasi'),
                    value: 'tidak_terindikasi',
                    groupValue: hasilPenilaian,
                    onChanged: (value) => setState(() => hasilPenilaian = value),
                  ),

                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: isLoading ? null : simpanPenilaian,
                    child: isLoading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text('Simpan Penilaian'),
                  ),
                ],
              ),
            )
          : Center(child: CircularProgressIndicator()),
    );
  }
}
