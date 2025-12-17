import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../services/db_helper.dart';

class VehicleProvider extends ChangeNotifier {
  final List<Vehicle> _vehicles = [];
  final DBHelper _dbHelper = DBHelper();

  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);

  Future<void> loadVehicles() async {
    final db = await _dbHelper.database;
    final result = await db.query('vehicles', orderBy: 'id DESC');
    _vehicles
      ..clear()
      ..addAll(result.map((e) => Vehicle.fromMap(e)).toList());
    notifyListeners();
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    final db = await _dbHelper.database;
    final id = await db.insert('vehicles', vehicle.toMap());
    _vehicles.insert(
      0,
      Vehicle(
        id: id,
        plateNumber: vehicle.plateNumber,
        ownerName: vehicle.ownerName,
        type: vehicle.type,
        category: vehicle.category,
      ),
    );
    notifyListeners();
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    if (vehicle.id == null) return;
    final db = await _dbHelper.database;
    await db.update(
      'vehicles',
      vehicle.toMap(),
      where: 'id = ?',
      whereArgs: [vehicle.id],
    );

    final index = _vehicles.indexWhere((v) => v.id == vehicle.id);
    if (index != -1) {
      _vehicles[index] = vehicle;
      notifyListeners();
    }
  }

  Future<void> deleteVehicle(int id) async {
    final db = await _dbHelper.database;
    await db.delete('vehicles', where: 'id = ?', whereArgs: [id]);
    _vehicles.removeWhere((v) => v.id == id);
    notifyListeners();
  }
}
