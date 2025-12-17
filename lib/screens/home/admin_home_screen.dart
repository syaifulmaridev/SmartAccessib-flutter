import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_access/providers/auth_provider.dart';
import 'package:smart_access/providers/dashboard_provider.dart';
import 'package:smart_access/providers/parking_log_provider.dart';

import 'package:smart_access/screens/vehicles/vehicle_list_screen.dart';
import 'package:smart_access/screens/parking/parking_log_list_screen.dart';
import 'package:smart_access/screens/gate/gate_control_screen.dart';
import 'package:smart_access/screens/admin/manage_users_screen.dart';
import 'package:smart_access/screens/profile/profile_screen.dart';
import 'package:smart_access/screens/students/student_list_screen.dart';
import 'package:smart_access/screens/employees/employee_list_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // ================= LOAD AWAL (WAJIB URUT) =================
    Future.microtask(() async {
      await context.read<ParkingLogProvider>().loadAllLogs();
      await context.read<DashboardProvider>().loadStatistik();
    });

    // ================= REFRESH REALTIME =================
    _timer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!mounted) return;
      await context.read<ParkingLogProvider>().loadAllLogs();
      await context.read<DashboardProvider>().loadStatistik();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onBottomTap(int index) {
    setState(() => _currentIndex = index);

    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const VehicleListScreen()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ParkingLogListScreen()),
      );
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final name = user?.name ?? 'Admin';
    final role = user?.role ?? 'admin';

    final today = DateTime.now();
    final hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ][today.weekday - 1];

    final tanggal = today.day.toString().padLeft(2, '0');
    final bulan = today.month.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: Column(
        children: [
          // ================= HEADER =================
          Container(
            padding: const EdgeInsets.only(
              top: 48,
              left: 16,
              right: 16,
              bottom: 16,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF059669),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== BAR ATAS =====
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.white,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'A',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Admin - $role',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.notifications_none, color: Colors.white),
                    const SizedBox(width: 8),
                    const Icon(Icons.help_outline, color: Colors.white),
                  ],
                ),

                const SizedBox(height: 16),

                // ===== TANGGAL + STATISTIK =====
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hari Ini',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$hari, $tanggal $bulan',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ===== STATISTIK REALTIME =====
                      Consumer<DashboardProvider>(
                        builder: (context, stats, _) {
                          return Row(
                            children: [
                              _StatBox(
                                title: 'Masuk',
                                value: stats.masukHariIni,
                                color: Colors.green,
                              ),
                              _StatBox(
                                title: 'Keluar',
                                value: stats.keluarHariIni,
                                color: Colors.orange,
                              ),
                              _StatBox(
                                title: 'Parkir',
                                value: stats.sedangParkir,
                                color: Colors.blue,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ================= MENU =================
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              children: [
                const Text(
                  'Perlu kamu kerjakan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                _TaskCard(
                  title: 'Kelola Data Kendaraan',
                  subtitle: 'Tambah, edit, dan hapus kendaraan',
                  icon: Icons.directions_car,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const VehicleListScreen(),
                    ),
                  ),
                ),
                _TaskCard(
                  title: 'Kontrol Palang Parkir',
                  subtitle: 'Buka / tutup palang',
                  icon: Icons.garage,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GateControlScreen(),
                    ),
                  ),
                ),
                _TaskCard(
                  title: 'Kelola Akun Pengguna',
                  subtitle: 'Tambah & hapus akun pengguna',
                  icon: Icons.manage_accounts,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageUsersScreen(),
                    ),
                  ),
                ),
                _TaskCard(
                  title: 'Data Mahasiswa',
                  subtitle: 'Kelola data mahasiswa',
                  icon: Icons.school,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentListScreen(),
                    ),
                  ),
                ),
                _TaskCard(
                  title: 'Data Pegawai',
                  subtitle: 'Kelola data pegawai',
                  icon: Icons.co_present,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EmployeeListScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // ================= BOTTOM NAV =================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomTap,
        selectedItemColor: const Color(0xFF059669),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.directions_car), label: 'Kendaraan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.history), label: 'Log'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
    );
  }
}

// ================= STAT BOX =================
class _StatBox extends StatelessWidget {
  final String title;
  final int value;
  final Color color;

  const _StatBox({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

// ================= TASK CARD =================
class _TaskCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _TaskCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE0F2F1),
          child: Icon(icon, color: const Color(0xFF059669)),
        ),
        title:
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
