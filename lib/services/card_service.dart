import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../models/employee.dart';
import '../models/student.dart';

class CardService {
  static Future<void> employeeCard(Employee e) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          85 * PdfPageFormat.mm,
          54 * PdfPageFormat.mm,
        ),
        build: (_) => pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('KARTU PEGAWAI',
                  style: pw.TextStyle(
                      fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.Text('Nama : ${e.name}'),
              pw.Text('NIP  : ${e.nip}'),
              pw.Text('Jab. : ${e.position}'),
            ],
          ),
        ),
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'kartu_pegawai_${e.nip}.pdf',
    );
  }

  static Future<void> studentCard(Student s) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          85 * PdfPageFormat.mm,
          54 * PdfPageFormat.mm,
        ),
        build: (_) => pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('KARTU MAHASISWA',
                  style: pw.TextStyle(
                      fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.Text('Nama : ${s.name}'),
              pw.Text('NIM  : ${s.nim}'),
              pw.Text('Prodi: ${s.major}'),
            ],
          ),
        ),
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'kartu_mahasiswa_${s.nim}.pdf',
    );
  }
}
