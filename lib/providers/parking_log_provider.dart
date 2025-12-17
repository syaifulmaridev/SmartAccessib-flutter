import 'package:flutter/material.dart';

import '../models/parking_log.dart';
import '../services/db_helper.dart';
import '../services/notification_service.dart';

class ParkingLogProvider extends ChangeNotifier {
  final List<ParkingLog> _logs = [];
  final DBHelper _dbHelper = DBHelper();

  List<ParkingLog> get logs => List.unmodifiable(_logs);

  // ================= LOAD (ADMIN) =================
  Future<void> loadAllLogs() async {
    final result = await _dbHelper.getLogs();

    _logs
      ..clear()
      ..addAll(result.map((e) => ParkingLog.fromMap(e)));

    notifyListeners();
  }

  // ================= LOAD (USER) =================
  Future<void> loadLogsByUser(String userId) async {
    final result = await _dbHelper.getLogsByUser(userId);

    _logs
      ..clear()
      ..addAll(result.map((e) => ParkingLog.fromMap(e)));

    notifyListeners();
  }

  // ================= INSERT =================
  Future<void> addLog(ParkingLog log) async {
    final id = await _dbHelper.insertLog(
      plateNumber: log.plateNumber,
      timeIn: log.timeIn.toIso8601String(),
      userId: log.userId, // ⬅️ KUNCI USER
    );

    final newLog = ParkingLog(
      id: id,
      plateNumber: log.plateNumber,
      timeIn: log.timeIn,
      timeOut: log.timeOut,
      userId: log.userId,
    );

    _logs.insert(0, newLog);
    notifyListeners();

    // 🔔 NOTIFIKASI MASUK
    NotificationService.show(
      title: 'Kendaraan Masuk',
      body: 'Plat ${log.plateNumber} masuk parkiran',
    );
  }

  // ================= UPDATE =================
  Future<void> updateLog(ParkingLog log) async {
    if (log.id == null || log.timeOut == null) return;

    await _dbHelper.updateLogOut(
      log.id!,
      log.timeOut!.toIso8601String(),
    );

    final index = _logs.indexWhere((l) => l.id == log.id);
    if (index != -1) {
      _logs[index] = log;
      notifyListeners();

      // 🔔 NOTIFIKASI KELUAR
      NotificationService.show(
        title: 'Kendaraan Keluar',
        body: 'Plat ${log.plateNumber} telah keluar',
      );
    }
  }

  // ================= DELETE (ADMIN ONLY) =================
  Future<void> deleteLog(int id) async {
    await _dbHelper.deleteLog(id);

    final removed =
        _logs.firstWhere((l) => l.id == id, orElse: () => _logs.first);

    _logs.removeWhere((l) => l.id == id);
    notifyListeners();

    NotificationService.show(
      title: 'Log Parkir Dihapus',
      body: 'Log plat ${removed.plateNumber} dihapus',
    );
  }

  // =====================================================
  // ============ RINGKASAN RIWAYAT (USER) ==============
  // =====================================================

  /// Total parkir user pada bulan & tahun sekarang
  int totalParkirBulanIni(String userId) {
    final now = DateTime.now();
    return _logs.where((log) {
      return log.userId == userId &&
          log.timeIn.month == now.month &&
          log.timeIn.year == now.year;
    }).length;
  }

  /// Tanggal parkir terakhir user
  DateTime? terakhirParkir(String userId) {
    final userLogs =
        _logs.where((log) => log.userId == userId).toList();

    if (userLogs.isEmpty) return null;

    // karena data sudah order DESC
    return userLogs.first.timeIn;
  }
}
