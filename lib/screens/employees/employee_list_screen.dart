import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_access/providers/employee_provider.dart';
import 'package:smart_access/models/employee.dart';
import 'package:smart_access/services/pdf_service.dart'; // 📄 laporan
import 'package:smart_access/services/card_service.dart'; // 🪪 kartu
import 'employee_form_screen.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<EmployeeProvider>().loadEmployees();
    });
  }

  Future<void> _confirmDelete(BuildContext context, Employee e) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Pegawai'),
        content: Text('Yakin ingin menghapus ${e.name} (${e.nip}) ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && e.id != null) {
      await context.read<EmployeeProvider>().deleteEmployee(e.id!);
    }
  }

  void _exportPdf(BuildContext context) {
    final employees = context.read<EmployeeProvider>().employees;

    if (employees.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data pegawai masih kosong')),
      );
      return;
    }

    PdfService.generateEmployeePdf(employees);
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<EmployeeProvider>();
    final employees = prov.employees;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pegawai'),
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _exportPdf(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => prov.loadEmployees(),
        child: employees.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('Belum ada data pegawai')),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tabel Data Pegawai',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EmployeeFormScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 20,
                        headingRowColor:
                            MaterialStateProperty.all(Colors.grey.shade200),
                        columns: const [
                          DataColumn(label: Text('No')),
                          DataColumn(label: Text('NIP')),
                          DataColumn(label: Text('Nama')),
                          DataColumn(label: Text('Jabatan')),
                          DataColumn(label: Text('No. HP')),
                          DataColumn(label: Text('Aksi')),
                        ],
                        rows: List.generate(employees.length, (index) {
                          final e = employees[index];
                          return DataRow(
                            cells: [
                              DataCell(Text('${index + 1}')),
                              DataCell(Text(e.nip)),
                              DataCell(Text(e.name)),
                              DataCell(Text(e.position)),
                              DataCell(Text(e.phone)),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // ✏️ EDIT
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon:
                                          const Icon(Icons.edit, size: 20),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                EmployeeFormScreen(
                                                    employee: e),
                                          ),
                                        );
                                      },
                                    ),

                                    // 🪪 CETAK KARTU
                                    IconButton(
                                      tooltip: 'Cetak Kartu',
                                      icon: const Icon(
                                        Icons.credit_card,
                                        size: 20,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () {
                                        CardService.employeeCard(e);
                                      },
                                    ),

                                    // 🗑️ HAPUS
                                    IconButton(
                                      tooltip: 'Hapus',
                                      icon: const Icon(
                                        Icons.delete,
                                        size: 20,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          _confirmDelete(context, e),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '* Geser ke samping jika kolom tidak muat di layar.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const EmployeeFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
