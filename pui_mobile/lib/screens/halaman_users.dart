import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shimmer/shimmer.dart';

// Import your pages
import 'user/halaman_artikel.dart';
import 'user/halaman_konsultasi.dart';
import 'user/halaman_jadwal.dart';
import 'user/fast_cekstunting.dart';
import 'package:pui_mobile/screens/user/profile.dart';
import 'user/halaman_cekstunting.dart';
import 'user/riwayat.dart';
import 'user/setting.dart';

class DashboardUsers extends StatefulWidget {
  final User user;
  const DashboardUsers({super.key, required this.user});

  @override
  State<DashboardUsers> createState() => _DashboardUsersState();
}

class _DashboardUsersState extends State<DashboardUsers> {
  int _selectedIndex = 0;
  final Color _primaryColor = const Color(0xFF2D8D79);
  final Color _secondaryColor = const Color(0xFFE8F4F1);
  final Color _accentColor = const Color(0xFFF5A623);
  final Color _textColor = const Color(0xFF333333);
  final Color _lightTextColor = const Color(0xFF777777);

  Future<String> getUserName() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid)
          .get();
      return doc.exists ? doc['name'] ?? 'Pengguna' : 'Pengguna';
    } catch (e) {
      return 'Pengguna';
    }
  }

  Stream<QuerySnapshot> getRekomendasiDokter() {
    return FirebaseFirestore.instance.collection('dokter').snapshots();
  }

void _showProfileOptions(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ), // Tambahkan tanda kurung tutup di sini
    builder: (ctx) {
return Container(
  padding: const EdgeInsets.all(16),
  decoration: const BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      _buildProfileOption(
        context,
        icon: Icons.edit,
        label: 'Edit Profil',
        color: _primaryColor,
        onTap: () {
          Navigator.pop(ctx);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProfilScreen(user: widget.user),
            ),
          );
        },
      ),
      _buildProfileOption(
        context,
        icon: Icons.history,
        label: 'Riwayat',
        color: Colors.blue,
        onTap: () {
          Navigator.pop(ctx);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RiwayatScreen(user: widget.user),
            ),
          );
        },
      ),
      _buildProfileOption(
        context,
        icon: Icons.settings,
        label: 'Pengaturan',
        color: Colors.grey,
        onTap: () {
          Navigator.pop(ctx);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SettingScreen(user: widget.user),
            ),
          );
        },
      ),
      _buildProfileOption(
        context,
        icon: Icons.info_outline,
        label: 'Tentang Aplikasi',
        color: Colors.indigo,
        onTap: () {
          Navigator.pop(ctx);
          _showAboutDialog(context);
        },
      ),
      const SizedBox(height: 8),
      Divider(color: Colors.grey[300]),
      _buildProfileOption(
        context,
        icon: Icons.logout,
        label: 'Keluar',
        color: Colors.redAccent,
        onTap: () async {
          Navigator.pop(ctx);
          await FirebaseAuth.instance.signOut();
          Navigator.pushReplacementNamed(context, '/login');
        },
      ),
    ],
  ),
);

    },
  );
}

  Widget _buildProfileOption(BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color),
      ),
      title: Text(label, style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: _textColor)),
      onTap: onTap,
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
        title: Text('Tentang Aplikasi', style: TextStyle(
          color: _primaryColor,
          fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aplikasi Pemantauan Tumbuh Kembang Anak', style: TextStyle(
              color: _textColor,
              fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text('Versi 1.0.0', style: TextStyle(
              color: _lightTextColor,
              fontSize: 14)),
            const SizedBox(height: 16),
            Text('Dikembangkan untuk membantu orang tua memantau perkembangan anak dan mendeteksi risiko stunting sejak dini.',
              style: TextStyle(color: _lightTextColor, fontSize: 14)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tutup', style: TextStyle(color: _primaryColor)),
          ),
        ],
      ),
    );
  }

  String _formatWhatsappNumber(String number) {
    if (number.startsWith('0')) {
      number = '62${number.substring(1)}';
    }
    return number;
  }

  Future<void> _launchWhatsApp(String phone, String userName) async {
    final formattedPhone = _formatWhatsappNumber(phone);
    final url = 'https://wa.me/$formattedPhone?text=Halo%20saya%20$userName%20ingin%20konsultasi';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat membuka WhatsApp'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget buildTopFeatures() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Fitur Utama', style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _textColor)),
                GestureDetector(
                  onTap: () {
                    // Navigate to all features page
                  },
                  child: Text('Lihat Semua', style: TextStyle(
                    fontSize: 12,
                    color: _primaryColor,
                    fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildFeatureIcon(Icons.article_outlined, 'Artikel', ArtikelPage(), _primaryColor),
              _buildFeatureIcon(Icons.health_and_safety_outlined, 'Konsultasi', UserQuestionForm(userId: widget.user.uid), Colors.redAccent),
              _buildFeatureIcon(Icons.calendar_today_outlined, 'Jadwal', JadwalDokterPage(), Colors.orange),
              _buildFeatureIcon(Icons.flash_on_outlined, 'Fast Cek', UserInputPage(), Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureIcon(IconData icon, String title, Widget page, Color color) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _textColor))
        ],
      ),
    );
  }

  Widget buildArticleSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('Artikel Terbaru', style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _textColor)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 250,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('artikel').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildArticleShimmer();
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text('Belum ada artikel', style: TextStyle(
                    color: _lightTextColor)),
                );
              }

              final articles = snapshot.data!.docs;

return ListView.builder(
  scrollDirection: Axis.horizontal,
  itemCount: articles.length,
  itemBuilder: (context, index) {
    final data = articles[index].data() as Map<String, dynamic>;
    final title = data['judul'] ?? 'Tanpa Judul';
    final isi = data['konten'] ?? '';

    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bagian atas tanpa gambar, hanya ikon artikel
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: _secondaryColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Center(
              child: Icon(Icons.article, size: 40, color: _primaryColor),
            ),
          ),
          // Konten artikel
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: _lightTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 30),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailArtikelPage(doc: articles[index]),
                        ),
                      );
                    },
                    child: Text(
                      "Baca selengkapnya",
                      style: TextStyle(
                        color: _primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  },
);

            },
          ),
        ),
      ],
    );
  }

  Widget _buildArticleShimmer() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          width: 250,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[200]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 100,
                  width: double.infinity,
                  color: Colors.white,
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        height: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 100,
                        height: 12,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildRekomendasiDokter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('Dokter Rekomendasi', style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _textColor)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 250,
          child: StreamBuilder<QuerySnapshot>(
            stream: getRekomendasiDokter(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildDoctorShimmer();
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text('Belum ada data dokter', style: TextStyle(
                    color: _lightTextColor)),
                );
              }

              final dokterList = snapshot.data!.docs;

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: dokterList.length,
                itemBuilder: (context, index) {
                  final data = dokterList[index].data() as Map<String, dynamic>;
                  final name = data['name'] ?? 'Nama tidak tersedia';
                  final spesialis = data['spesialis'] ?? 'Spesialis tidak tersedia';
                  final jenisKelamin = data['jenis_kelamin'] ?? '-';
                  final whatsapp = data['whatsapp'] ?? '';


                  return Container(
                    width: 200,
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
Container(
  height: 100,
  decoration: BoxDecoration(
    color: _secondaryColor,
    borderRadius: const BorderRadius.vertical(
      top: Radius.circular(16)),
  ),
  child: Center(
    child: Icon(
      Icons.local_hospital,
      size: 48,
      color: _primaryColor,
    ),
  ),
),

                        Padding(
  padding: const EdgeInsets.all(12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        name,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: _textColor),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        spesialis,
        style: TextStyle(
          fontSize: 12,
          color: _lightTextColor),
      ),
      Text(
        'Jenis Kelamin: $jenisKelamin',
        style: TextStyle(
          fontSize: 12,
          color: _lightTextColor),
      ),
      const SizedBox(height: 8),
      if (whatsapp.isNotEmpty)
        SizedBox(
          width: double.infinity,
          height: 32,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.chat, size: 16),
            label: const Text('Chat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              elevation: 0,
            ),
            onPressed: () async {
              final userName = await getUserName();
              _launchWhatsApp(whatsapp, userName);
            },
          ),
        ),
    ],
  ),
),

                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDoctorShimmer() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          width: 160,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[200]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              children: [
                Container(
                  height: 100,
                  width: double.infinity,
                  color: Colors.white,
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120,
                        height: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 100,
                        height: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        height: 32,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: _primaryColor,
        elevation: 0,
        title: FutureBuilder<String>(
          future: getUserName(),
          builder: (context, snapshot) => Text(
            'Hai, ${snapshot.data ?? "..."}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {
              // Navigate to notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white),
            onPressed: () => _showProfileOptions(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        child: Column(
          children: [
            // Greeting card with quick stats
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_primaryColor.withOpacity(0.8), _primaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pantau Tumbuh Kembang Anak',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Cek stunting anak untuk deteksi dini stunting',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9)),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: _primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserInputPage()),
                              );
                            },
                            child: const Text('Cek Sekarang'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Image.asset(
                    'assets/stunting.png',
                    width: 100,
                    height: 100,
                    errorBuilder: (context, error, stackTrace) => 
                      Icon(Icons.child_care, size: 60, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            buildTopFeatures(),
            const SizedBox(height: 24),
            buildRekomendasiDokter(),
            const SizedBox(height: 24),
            buildArticleSlider(),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            selectedItemColor: _primaryColor,
            unselectedItemColor: _lightTextColor,
            backgroundColor: Colors.white,
            elevation: 10,
            type: BottomNavigationBarType.fixed,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            onTap: (index) {
              switch (index) {
                case 1:
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RiwayatScreen(user: widget.user)),
                  );
                  break;
                case 2:
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProfilScreen(user: widget.user)),
                  );
                  break;
                case 3:
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SettingScreen(user: widget.user)),
                  );
                  break;
                default:
                  setState(() {
                    _selectedIndex = index;
                  });
              }
            },
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 0 
                        ? _primaryColor.withOpacity(0.1) 
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.home_outlined),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.history),
                ),
                label: 'Beranda',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 1 
                        ? _primaryColor.withOpacity(0.1) 
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.history_outlined),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.history),
                ),
                label: 'Riwayat',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 2 
                        ? _primaryColor.withOpacity(0.1) 
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.person_outline),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.person),
                ),
                label: 'Profil',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 3 
                        ? _primaryColor.withOpacity(0.1) 
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.settings_outlined),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.settings),
                ),
                label: 'Pengaturan',
              ),
            ],
          ),
        ),
      ),
    );
  }
}