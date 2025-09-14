import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfilePage extends StatefulWidget {
  final User user;

  const ProfilePage({Key? key, required this.user}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _placeOfBirthController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('dokter').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data();
          _nameController.text = data?['name'] ?? '';
          _genderController.text = data?['jenis_kelamin'] ?? '';
          _placeOfBirthController.text = data?['tanggal_lahir'] ?? '';
          _whatsappController.text = data?['whatsapp'] ?? '';
        }
      } catch (e) {
        _showAlert('Error', 'Gagal memuat data pengguna: $e');
      }
    }
  }

  Future<void> _saveUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && _formKey.currentState?.validate() == true) {
      try {
        await FirebaseFirestore.instance.collection('dokter').doc(user.uid).set({
          'name': _nameController.text,
          'jenis_kelamin': _genderController.text,
          'tanggal_lahir': _placeOfBirthController.text,
          'whatsapp': _whatsappController.text,
        }, SetOptions(merge: true));

        setState(() {
          _isEditing = false;
        });

        _showAlert('Berhasil', 'Data berhasil diperbarui.');
      } catch (e) {
        _showAlert('Error', 'Gagal menyimpan data: $e');
      }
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

  @override
  void dispose() {
    _nameController.dispose();
    _genderController.dispose();
    _placeOfBirthController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profil Pengguna'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveUserData();
              } else {
                setState(() {
                  _isEditing = true;
                });
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  readOnly: !_isEditing,
                  decoration: InputDecoration(labelText: 'Nama'),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Nama tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _genderController,
                  readOnly: !_isEditing,
                  decoration: InputDecoration(labelText: 'Jenis Kelamin'),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Jenis kelamin tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _placeOfBirthController,
                  readOnly: !_isEditing,
                  decoration: InputDecoration(labelText: 'Tanggal Lahir'),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Tanggal lahir tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _whatsappController,
                  readOnly: !_isEditing,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'Nomor WhatsApp'),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Nomor WhatsApp tidak boleh kosong';
                    }
                    if (!RegExp(r'^[0-9]{10,15}$').hasMatch(value!)) {
                      return 'Masukkan nomor WhatsApp yang valid';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
