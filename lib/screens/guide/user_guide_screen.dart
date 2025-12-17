import 'package:flutter/material.dart';

class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panduan Penggunaan'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _GuideItem(
            icon: Icons.login,
            title: 'Masuk Parkiran',
            desc: 'Pastikan kendaraan terdaftar sebelum masuk.',
          ),
          _GuideItem(
            icon: Icons.logout,
            title: 'Keluar Parkiran',
            desc: 'Kendaraan akan tercatat keluar secara otomatis.',
          ),
          _GuideItem(
            icon: Icons.history,
            title: 'Riwayat Parkir',
            desc: 'Lihat riwayat parkir kamu di menu Riwayat.',
          ),
        ],
      ),
    );
  }
}

class _GuideItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _GuideItem({
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF059669)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(desc),
      ),
    );
  }
}
