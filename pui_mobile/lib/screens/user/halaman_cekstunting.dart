import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class UserQuestionForm extends StatefulWidget {
  final String userId;
  UserQuestionForm({required this.userId});

  @override
  _UserQuestionFormState createState() => _UserQuestionFormState();
}

class _UserQuestionFormState extends State<UserQuestionForm> {
  final List<String> categories = ['identitas', 'riwayat_kesehatan', 'pola_asuh'];
  int currentIndex = 0;

  Map<String, String> answers = {};
  Map<String, TextEditingController> controllers = {};

  void _saveAnswersFromControllers() {
    controllers.forEach((key, controller) {
      answers[key] = controller.text.trim();
    });
  }

  void _submitAnswers() async {
    _saveAnswersFromControllers();

    try {
      final doctorSnapshot = await FirebaseFirestore.instance.collection('dokter').get();
      final dokterList = doctorSnapshot.docs;

      if (dokterList.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak ada dokter tersedia')),
        );
        return;
      }

      final filteredDoctors = dokterList.where((doc) {
        final count = doc.data()['assignedCount'];
        return count != null && count is int;
      }).toList();

      if (filteredDoctors.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak ada dokter dengan assignedCount yang valid')),
        );
        return;
      }

      filteredDoctors.sort((a, b) => (a['assignedCount'] as int).compareTo(b['assignedCount'] as int));
      final selectedDoctor = filteredDoctors.first;
      final selectedDoctorId = selectedDoctor.id;
      final assignedCount = (selectedDoctor['assignedCount'] as int) + 1;

      await FirebaseFirestore.instance.collection('cekstunting').add({
        'uid': widget.userId,
        'doctorId': selectedDoctorId,
        'answers': answers,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'belum_dibaca',
      });

      await FirebaseFirestore.instance.collection('dokter').doc(selectedDoctorId).update({
        'assignedCount': assignedCount,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Semua jawaban berhasil disimpan')),
      );

      Navigator.pop(context);
    } catch (e) {
      print('❌ Gagal menyimpan ke Firestore: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    }
  }

  void _nextCategory() {
    _saveAnswersFromControllers();

    if (currentIndex < categories.length - 1) {
      setState(() {
        currentIndex++;
      });
    } else {
      _submitAnswers();
    }
  }

  void _prevCategory() {
    _saveAnswersFromControllers();

    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String currentCategory = categories[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Kategori ${currentCategory.replaceAll('_', ' ')}'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('questions')
            .where('category', isEqualTo: currentCategory)
            .orderBy('timestamp')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(child: Text('Belum ada pertanyaan di kategori ini.'));
          }

          return ListView(
            padding: EdgeInsets.all(16),
            children: [
              ...docs.map((doc) {
                final docId = doc.id;
                final questionText = doc['questionText'].toString().toLowerCase();

                if (!controllers.containsKey(docId)) {
                  controllers[docId] = TextEditingController(
                    text: answers[docId] ?? '',
                  );
                }

                if (questionText.contains('jenis kelamin')) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<String>(
                      value: answers[docId]?.isNotEmpty == true ? answers[docId] : null,
                      items: ['Laki-laki', 'Perempuan']
                          .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          answers[docId] = val!;
                          controllers[docId]?.text = val;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: doc['questionText'],
                        border: OutlineInputBorder(),
                      ),
                    ),
                  );
                } else if (questionText.contains('tanggal lahir')) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: controllers[docId],
                      readOnly: true,
                      onTap: () async {
                        DateTime? selectedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime(2010),
                          firstDate: DateTime(1990),
                          lastDate: DateTime.now(),
                        );

                        if (selectedDate != null) {
                          String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
                          setState(() {
                            controllers[docId]?.text = formattedDate;
                            answers[docId] = formattedDate;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: doc['questionText'],
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: controllers[docId],
                    decoration: InputDecoration(
                      labelText: doc['questionText'],
                      border: OutlineInputBorder(),
                    ),
                  ),
                );
              }).toList(),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (currentIndex > 0)
                    ElevatedButton.icon(
                      onPressed: _prevCategory,
                      icon: Icon(Icons.arrow_back),
                      label: Text('Sebelumnya'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                        textStyle: TextStyle(fontSize: 16),
                      ),
                    )
                  else
                    SizedBox(),
                  ElevatedButton.icon(
                    onPressed: _nextCategory,
                    icon: Icon(currentIndex < categories.length - 1 ? Icons.arrow_forward : Icons.save),
                    label: Text(currentIndex < categories.length - 1 ? 'Selanjutnya' : 'Simpan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue.shade600,
                      padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                      textStyle: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    controllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }
}
