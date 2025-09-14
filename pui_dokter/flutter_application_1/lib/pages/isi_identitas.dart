import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard_page.dart';

class InputDokterPage extends StatefulWidget {
  final User user;
  const InputDokterPage({super.key, required this.user});

  @override
  State<InputDokterPage> createState() => _InputDokterPageState();
}

class _InputDokterPageState extends State<InputDokterPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _tempatLahirController = TextEditingController();
  final _tanggalLahirController = TextEditingController();
  final _spesialisController = TextEditingController();
  final _whatsappController = TextEditingController();

  String? _jenisKelamin;

  Future<void> _pilihTanggal() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        _tanggalLahirController.text =
            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
      });
    }
  }

  void _simpan() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance
          .collection('dokter')
          .doc(widget.user.uid)
          .set({
        'name': _namaController.text,
        'jenis_kelamin': _jenisKelamin,
        'tempat_lahir': _tempatLahirController.text,
        'tanggal_lahir': _tanggalLahirController.text,
        'spesialis': _spesialisController.text,
        'whatsapp': _whatsappController.text,
        'keywords': [
          _namaController.text.toLowerCase(),
          ..._namaController.text.toLowerCase().split(" ")
        ],
        'kode_dokter': '5220411',
        'role': 'dokter',
        'username': widget.user.email,
        'password': 'dokter3',
      }, SetOptions(merge: true));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HalamanDokter(
            user: widget.user,
            doctorId: widget.user.uid,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Isi Data Dokter')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
              ),
              DropdownButtonFormField<String>(
                value: _jenisKelamin,
                decoration: const InputDecoration(labelText: 'Jenis Kelamin'),
                items: const [
                  DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
                  DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
                ],
                onChanged: (value) {
                  setState(() {
                    _jenisKelamin = value;
                  });
                },
                validator: (value) => value == null ? 'Wajib dipilih' : null,
              ),
              TextFormField(
                controller: _tempatLahirController,
                decoration: const InputDecoration(labelText: 'Tempat Lahir'),
                validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _tanggalLahirController,
                readOnly: true,
                onTap: _pilihTanggal,
                decoration: const InputDecoration(labelText: 'Tanggal Lahir'),
                validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _spesialisController,
                decoration: const InputDecoration(labelText: 'Spesialis'),
                validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _whatsappController,
                decoration: const InputDecoration(labelText: 'Nomor WhatsApp'),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Wajib diisi';
                  if (!RegExp(r'^[0-9]{10,15}$').hasMatch(value)) {
                    return 'Format tidak valid (10-15 digit)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _simpan,
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
