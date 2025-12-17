import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/employee.dart';
import '../models/student.dart';

class PdfService {
  // ================= PDF PEGAWAI =================
  static Future<void> generateEmployeePdf(
      List<Employee> employees) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Data Pegawai',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Table.fromTextArray(
                headers: ['No', 'NIP', 'Nama', 'Jabatan', 'No HP'],
                data: List.generate(employees.length, (i) {
                  final e = employees[i];
                  return [
                    '${i + 1}',
                    e.nip,
                    e.name,
                    e.position,
                    e.phone,
                  ];
                }),
              ),
            ],
          );
        },
      ),
    );

    await _share(pdf, 'data_pegawai.pdf');
  }

  // ================= PDF MAHASISWA =================
  static Future<void> generateStudentPdf(
      List<Student> students) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Data Mahasiswa',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Table.fromTextArray(
                headers: ['No', 'NIM', 'Nama', 'Prodi', 'No HP'],
                data: List.generate(students.length, (i) {
                  final s = students[i];
                  return [
                    '${i + 1}',
                    s.nim,
                    s.name,
                    s.major,
                    s.phone,
                  ];
                }),
              ),
            ],
          );
        },
      ),
    );

    await _share(pdf, 'data_mahasiswa.pdf');
  }

  // ================= PDF LOG PARKIR =================
  static Future<void> generateLogPdf(
      List<Map<String, dynamic>> logs) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Log Parkir',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Table.fromTextArray(
                headers: ['No', 'Plat', 'Masuk', 'Keluar'],
                data: List.generate(logs.length, (i) {
                  final l = logs[i];
                  return [
                    '${i + 1}',
                    l['plateNumber'],
                    l['timeIn'],
                    l['timeOut'] ?? '-',
                  ];
                }),
              ),
            ],
          );
        },
      ),
    );

    await _share(pdf, 'log_parkir.pdf');
  }

  // ================= SHARE PDF (ANTI ERROR) =================
  static Future<void> _share(
      pw.Document pdf, String fileName) async {
    final bytes = await pdf.save();

    await Printing.sharePdf(
      bytes: bytes,
      filename: fileName,
    );
  }
}
