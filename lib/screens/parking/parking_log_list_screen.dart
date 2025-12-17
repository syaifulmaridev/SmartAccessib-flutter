import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_access/screens/widgets/empty_state.dart';
import 'package:smart_access/services/pdf_service.dart';

import '../../providers/parking_log_provider.dart';
import '../../providers/auth_provider.dart'; // ⬅️ TAMBAH
import '../../utils/formatters.dart';
import 'parking_log_form_screen.dart';

class ParkingLogListScreen extends StatelessWidget {
  const ParkingLogListScreen({super.key});

  void _exportPdf(BuildContext context) {
    final logs = context.read<ParkingLogProvider>().logs;

    if (logs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log parkir masih kosong')),
      );
      return;
    }

    PdfService.generateLogPdf(
      logs.map((e) => {
            'plateNumber': e.plateNumber,
            'timeIn': formatDateTime(e.timeIn),
            'timeOut':
                e.timeOut != null ? formatDateTime(e.timeOut!) : '-',
          }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final logProv = context.watch<ParkingLogProvider>();
    final logs = logProv.logs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Parkir'),
        centerTitle: true,
        actions: [
          // 🔒 PDF HANYA UNTUK ADMIN
          if (auth.isAdmin)
            IconButton(
              tooltip: 'Export PDF',
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () => _exportPdf(context),
            ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          if (auth.isAdmin) {
            await logProv.loadAllLogs();
          } else {
            await logProv.loadLogsByUser(auth.currentUserId);
          }
        },
        child: logs.isEmpty
            ? const EmptyState(message: 'Belum ada log parkir')
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final log = logs[index];
                  final isActive = log.timeOut == null;

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isActive
                            ? Colors.orange.shade100
                            : Colors.green.shade100,
                        child: Icon(
                          Icons.local_parking,
                          color:
                              isActive ? Colors.orange : Colors.green,
                        ),
                      ),
                      title: Text(
                        log.plateNumber,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.login,
                                  size: 16, color: Colors.green),
                              const SizedBox(width: 6),
                              Text(
                                "Masuk: ${formatDateTime(log.timeIn)}",
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.logout,
                                size: 16,
                                color: isActive
                                    ? Colors.grey
                                    : Colors.red,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isActive
                                    ? "Keluar: -"
                                    : "Keluar: ${formatDateTime(log.timeOut!)}",
                              ),
                            ],
                          ),
                        ],
                      ),

                      // 🔒 MENU EDIT / HAPUS HANYA ADMIN
                      trailing: auth.isAdmin
                          ? PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ParkingLogFormScreen(
                                        parkingLog: log,
                                      ),
                                    ),
                                  );
                                } else if (value == 'delete') {
                                  final confirm =
                                      await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title:
                                          const Text('Hapus'),
                                      content: const Text(
                                          'Yakin ingin menghapus log parkir ini?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(
                                                  context, false),
                                          child:
                                              const Text('Batal'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(
                                                  context, true),
                                          child:
                                              const Text('Hapus'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await context
                                        .read<
                                            ParkingLogProvider>()
                                        .deleteLog(log.id!);
                                  }
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Hapus'),
                                ),
                              ],
                            )
                          : null,
                    ),
                  );
                },
              ),
      ),

      // 🔒 TAMBAH LOG BOLEH UNTUK USER & ADMIN
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ParkingLogFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
