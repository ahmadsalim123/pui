import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'halaman_users.dart';

class IsiIdentitasScreen extends StatefulWidget {
  final User user;

  const IsiIdentitasScreen({super.key, required this.user});

  @override
  State<IsiIdentitasScreen> createState() => _IsiIdentitasScreenState();
}

class _IsiIdentitasScreenState extends State<IsiIdentitasScreen> {
  final TextEditingController namaAnakController = TextEditingController();
  final TextEditingController tempatLahirController = TextEditingController();
  final TextEditingController namaIbuController = TextEditingController();
  DateTime? tanggalLahir;
  String? jenisKelamin;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _simpanIdentitas() async {
    if (namaAnakController.text.isEmpty ||
        tempatLahirController.text.isEmpty ||
        namaIbuController.text.isEmpty ||
        jenisKelamin == null ||
        tanggalLahir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap isi semua data.')),
      );
      return;
    }

    await _firestore.collection('users').doc(widget.user.uid).set({
      'namaAnak': namaAnakController.text,
      'tempatLahir': tempatLahirController.text,
      'tanggalLahir': tanggalLahir,
      'jenisKelamin': jenisKelamin,
      'namaIbu': namaIbuController.text,
    }, SetOptions(merge: true));

    // Tampilkan dialog sukses, lalu redirect ke HalamanUsers
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Berhasil'),
          content: const Text('Data identitas berhasil disimpan.'),
          actions: [
TextButton(
  onPressed: () {
    Navigator.of(context).pop(); // Tutup dialog
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardUsers(user: widget.user),
      ),
    );
  },
  child: const Text('OK'),
),

          ],
        );
      },
    );
  }

  @override
  void dispose() {
    namaAnakController.dispose();
    tempatLahirController.dispose();
    namaIbuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Isi Identitas Anak')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: namaAnakController,
              decoration: const InputDecoration(labelText: 'Nama Anak'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: jenisKelamin,
              hint: const Text('Pilih Jenis Kelamin'),
              items: ['Laki-laki', 'Perempuan']
                  .map((jk) => DropdownMenuItem(value: jk, child: Text(jk)))
                  .toList(),
              onChanged: (value) => setState(() => jenisKelamin = value),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: tempatLahirController,
              decoration: const InputDecoration(labelText: 'Tempat Lahir'),
            ),
            const SizedBox(height: 10),
            ListTile(
              title: Text(
                tanggalLahir == null
                    ? 'Tanggal Lahir'
                    : 'Tanggal Lahir: ${tanggalLahir!.toLocal().toString().split(' ')[0]}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2015),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => tanggalLahir = picked);
                }
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: namaIbuController,
              decoration: const InputDecoration(labelText: 'Nama Ibu Kandung'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _simpanIdentitas,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
