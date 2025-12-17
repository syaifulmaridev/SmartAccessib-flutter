import 'package:flutter/foundation.dart';
import '../models/employee.dart';
import '../services/db_helper.dart';

class EmployeeProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper();

  List<Employee> _employees = [];
  List<Employee> get employees => _employees;

  /// LOAD DARI SQLITE
  Future<void> loadEmployees() async {
    final data = await _db.getEmployees();
    _employees = data.map((e) => Employee.fromMap(e)).toList();
    notifyListeners();
  }

  /// TAMBAH PEGAWAI
  Future<void> addEmployee(Employee e) async {
    final id = await _db.insertEmployee(e);
    e.id = id;
    _employees.insert(0, e);
    notifyListeners();
  }

  /// UPDATE PEGAWAI
  Future<void> updateEmployee(Employee e) async {
    await _db.updateEmployee(e);
    await loadEmployees();
  }

  /// HAPUS PEGAWAI
  Future<void> deleteEmployee(int id) async {
    await _db.deleteEmployee(id);
    _employees.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
