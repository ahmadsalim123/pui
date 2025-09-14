import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'halaman_konsultasi.dart';

class UserInputPage extends StatefulWidget {
  @override
  _UserInputPageState createState() => _UserInputPageState();
}

class _UserInputPageState extends State<UserInputPage> {
  final _formKey = GlobalKey<FormState>();
  final _focusNodeUmur = FocusNode();
  final _focusNodeTinggi = FocusNode();
    final Color _primaryColor = const Color(0xFF2D8D79);
  final Color _secondaryColor = const Color(0xFFE8F4F1);
  final Color _accentColor = const Color(0xFFF5A623);
  final Color _textColor = const Color(0xFF333333);
  final Color _lightTextColor = const Color(0xFF777777);

  int umurBulan = 0;
  double tinggiBadan = 0;
  String jenisKelamin = 'Laki-laki';
  bool _isLoading = false;

  String statusTinggi = '';
  String hasilStatus = '';

  @override
  void dispose() {
    _focusNodeUmur.dispose();
    _focusNodeTinggi.dispose();
    super.dispose();
  }

Future<void> cekStatus() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _isLoading = true;
    hasilStatus = '';
  });

  try {
    final snapshot = await FirebaseFirestore.instance
        .collection('standar_tb_u')
        .where('jenis_kelamin', isEqualTo: jenisKelamin)
        .where('umur_bulan', isEqualTo: umurBulan)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      setState(() {
        hasilStatus =
            'Data standar untuk umur dan jenis kelamin ini belum tersedia. Silakan coba dengan data lain.';
        statusTinggi = '';
      });
      return;
    }

    final data = snapshot.docs.first.data();

    final median = (data['median'] as num?) ?? 0.0;
    final plus1sd = (data['plus_1sd'] as num?) ?? 0.0;
    final minus1sd = (data['minus_1sd'] as num?) ?? 0.0;

    // Hitung standar deviasi dari selisih median dan +/- 1 SD
    final stdDev = ((plus1sd - median).abs() + (median - minus1sd).abs()) / 2;

    if (stdDev <= 0) {
      setState(() {
        hasilStatus = 'Data standar deviasi tidak valid.';
        statusTinggi = '';
      });
      return;
    }

    final zScore = (tinggiBadan - median) / stdDev;

    // Menentukan status berdasarkan z-score WHO
    if (zScore < -3) {
      statusTinggi = 'Sangat Pendek';
    } else if (zScore >= -3 && zScore < -2) {
      statusTinggi = 'Pendek';
    } else if (zScore >= -2 && zScore <= 3) {
      statusTinggi = 'Normal';
    } else {
      statusTinggi = 'Tinggi';
    }

    setState(() {
      if (statusTinggi == 'Sangat Pendek' || statusTinggi == 'Pendek') {
        hasilStatus =
            'Hasil Pemeriksaan: $statusTinggi\n\nAnak Anda mungkin memerlukan perhatian lebih untuk tumbuh kembang optimal. Kami sarankan untuk melakukan konsultasi dengan dokter atau ahli kesehatan anak.';
      } else if (statusTinggi == 'Normal') {
        hasilStatus =
            'Hasil Pemeriksaan: Normal\n\nTinggi badan anak sesuai dengan standar pertumbuhan. Terus dukung dengan pola makan sehat dan stimulasi yang baik!';
      } else if (statusTinggi == 'Tinggi') {
        hasilStatus =
            'Hasil Pemeriksaan: Tinggi\n\nTinggi badan anak berada di atas rata-rata. Pastikan nutrisi dan aktivitas fisik tetap seimbang.';
      } else {
        hasilStatus =
            'Data tinggi badan tidak cukup untuk analisis yang akurat. Silakan periksa kembali data yang dimasukkan.';
      }
    });
  } catch (e) {
    setState(() {
      hasilStatus =
          'Terjadi kesalahan saat memeriksa data. Mohon coba lagi.\nError: $e';
      statusTinggi = '';
    });
  } finally {
    setState(() => _isLoading = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cek Tinggi Badan Anak', style: TextStyle(fontSize: 18,
              fontWeight: FontWeight.bold, color:Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: _primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeaderSection(),
              SizedBox(height: 32),
              _buildInputSection(),
              SizedBox(height: 24),
              _buildSubmitButton(),
              SizedBox(height: 32),
              if (_isLoading) _buildLoadingIndicator(),
              if (hasilStatus.isNotEmpty) _buildResultSection(),
              if (statusTinggi == 'Pendek' || statusTinggi == 'Sangat Pendek') 
                _buildConsultationButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pemeriksaan Tinggi Badan Anak',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color:_primaryColor,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Masukkan data anak Anda untuk memeriksa status tinggi badan berdasarkan standar WHO',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade700,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildInputSection() {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          value: jenisKelamin,
          decoration: InputDecoration(
            labelText: 'Jenis Kelamin',
            labelStyle: TextStyle(color:_primaryColor),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: _primaryColor, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            prefixIcon: Icon(Icons.people_alt_outlined, color: _primaryColor),
          ),
          items: const [
            DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
            DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
          ],
          onChanged: (val) => setState(() => jenisKelamin = val!),
          dropdownColor: Colors.white,
        ),
        SizedBox(height: 16),
        TextFormField(
          focusNode: _focusNodeUmur,
          decoration: InputDecoration(
            labelText: 'Umur Anak (bulan)',
            labelStyle: TextStyle(color: _focusNodeUmur.hasFocus ?_primaryColor : Colors.grey.shade700),
            hintText: 'Contoh: 24',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: _primaryColor, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            prefixIcon: Icon(Icons.calendar_today_outlined, color: _primaryColor),
          ),
          keyboardType: TextInputType.number,
          validator: (val) {
            if (val == null || val.isEmpty) return 'Harap isi umur anak';
            final num = int.tryParse(val);
            if (num == null || num <= 0) return 'Umur harus angka positif';
            return null;
          },
          onChanged: (val) => umurBulan = int.tryParse(val) ?? 0,
        ),
        SizedBox(height: 16),
        TextFormField(
          focusNode: _focusNodeTinggi,
          decoration: InputDecoration(
            labelText: 'Tinggi Badan (cm)',
            labelStyle: TextStyle(color: _focusNodeTinggi.hasFocus ? Colors.blue.shade700 : Colors.grey.shade700),
            hintText: 'Contoh: 85.5',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: _primaryColor, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            prefixIcon: Icon(Icons.height, color:_primaryColor),
          ),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (val) {
            if (val == null || val.isEmpty) return 'Harap isi tinggi badan';
            final num = double.tryParse(val);
            if (num == null || num <= 0) return 'Tinggi harus angka positif';
            return null;
          },
          onChanged: (val) => tinggiBadan = double.tryParse(val) ?? 0,
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : cekStatus,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'PERIKSA STATUS',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      style: ElevatedButton.styleFrom(
  backgroundColor:_primaryColor, // ganti dari 'primary'
  foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: 2,
        shadowColor: Colors.blue.shade100,
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
          ),
          SizedBox(height: 16),
          Text(
            'Memeriksa data...',
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    Color cardColor;
    IconData statusIcon;
    
    if (statusTinggi == 'Sangat Pendek' || statusTinggi == 'Pendek') {
      cardColor = Colors.orange.shade50;
      statusIcon = Icons.warning_amber_rounded;
    } else if (statusTinggi == 'Normal') {
      cardColor = Colors.green.shade50;
      statusIcon = Icons.check_circle_outline;
    } else if (statusTinggi == 'Tinggi') {
      cardColor = Colors.blue.shade50;
      statusIcon = Icons.arrow_upward_rounded;
    } else {
      cardColor = Colors.grey.shade50;
      statusIcon = Icons.error_outline;
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: cardColor.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, size: 28, color: Colors.blue.shade800),
              SizedBox(width: 8),
              Text(
                'Hasil Pemeriksaan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            hasilStatus,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade800,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => KonsultasiPage()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.chat_bubble_outline, color: Colors.blue.shade700),
              SizedBox(width: 8),
              Text(
                'KONSULTASI DENGAN AHLI',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.blue.shade700, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: Colors.blue.shade50,
        ),
      ),
    );
  }
}