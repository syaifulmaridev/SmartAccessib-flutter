import 'package:flutter/material.dart';
import '../services/db_helper.dart';

class DashboardProvider extends ChangeNotifier {
  int masukHariIni = 0;
  int keluarHariIni = 0;
  int sedangParkir = 0;

  Future<void> loadStatistik() async {
    final logs = await DBHelper().getLogs();
    final now = DateTime.now();

    masukHariIni = 0;
    keluarHariIni = 0;
    sedangParkir = 0;

    for (final log in logs) {
      final timeIn = DateTime.parse(log['timeIn']);

      // MASUK HARI INI
      if (timeIn.year == now.year &&
          timeIn.month == now.month &&
          timeIn.day == now.day) {
        masukHariIni++;
      }

      // KELUAR HARI INI
      if (log['timeOut'] != null) {
        final timeOut = DateTime.parse(log['timeOut']);
        if (timeOut.year == now.year &&
            timeOut.month == now.month &&
            timeOut.day == now.day) {
          keluarHariIni++;
        }
      }

      // SEDANG PARKIR
      if (log['timeOut'] == null) {
        sedangParkir++;
      }
    }

    notifyListeners();
  }
}
