import 'package:flutter/foundation.dart';
import '../models/student.dart';
import '../services/db_helper.dart';

class StudentProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper();

  List<Student> _students = [];
  List<Student> get students => _students;

  /// LOAD DATA DARI SQLITE
  Future<void> loadStudents() async {
    final data = await _db.getStudents();
    _students = data.map((e) => Student.fromMap(e)).toList();
    notifyListeners();
  }

  /// TAMBAH MAHASISWA (MASUK KE DB)
  Future<void> addStudent(Student s) async {
    final id = await _db.insertStudent(s);
    s.id = id;
    _students.insert(0, s);
    notifyListeners();
  }

  /// UPDATE MAHASISWA
  Future<void> updateStudent(Student s) async {
    await _db.updateStudent(s);
    await loadStudents();
  }

  /// HAPUS MAHASISWA
  Future<void> deleteStudent(int id) async {
    await _db.deleteStudent(id);
    _students.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
