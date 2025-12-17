import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_access/providers/student_provider.dart';
import 'package:smart_access/models/student.dart';
import 'package:smart_access/services/pdf_service.dart'; // 📄 laporan
import 'package:smart_access/services/card_service.dart'; // 🪪 kartu
import 'student_form_screen.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<StudentProvider>().loadStudents();
    });
  }

  Future<void> _confirmDelete(BuildContext context, Student s) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Mahasiswa'),
        content: Text('Yakin ingin menghapus ${s.name} (${s.nim}) ?'),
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

    if (confirm == true && s.id != null) {
      await context.read<StudentProvider>().deleteStudent(s.id!);
    }
  }

  void _exportPdf(BuildContext context) {
    final students = context.read<StudentProvider>().students;

    if (students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data mahasiswa masih kosong')),
      );
      return;
    }

    PdfService.generateStudentPdf(students);
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<StudentProvider>();
    final students = prov.students;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa'),
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _exportPdf(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => prov.loadStudents(),
        child: students.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('Belum ada data mahasiswa')),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tabel Data Mahasiswa',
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
                              builder: (_) => const StudentFormScreen(),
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
                          DataColumn(label: Text('NIM')),
                          DataColumn(label: Text('Nama')),
                          DataColumn(label: Text('Prodi')),
                          DataColumn(label: Text('No. HP')),
                          DataColumn(label: Text('Aksi')),
                        ],
                        rows: List.generate(students.length, (index) {
                          final s = students[index];
                          return DataRow(
                            cells: [
                              DataCell(Text('${index + 1}')),
                              DataCell(Text(s.nim)),
                              DataCell(Text(s.name)),
                              DataCell(Text(s.major)),
                              DataCell(Text(s.phone)),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // ✏️ EDIT
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(Icons.edit, size: 20),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                StudentFormScreen(student: s),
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
                                        CardService.studentCard(s);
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
                                          _confirmDelete(context, s),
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
              builder: (_) => const StudentFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
