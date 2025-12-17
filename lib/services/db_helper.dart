import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/employee.dart';
import '../models/student.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'smartgate.db');

    return openDatabase(
      path,
      version: 5,
      onCreate: (db, version) async {
        // ================= PEGAWAI =================
        await db.execute('''
          CREATE TABLE employees(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nip TEXT,
            name TEXT,
            position TEXT,
            phone TEXT
          )
        ''');

        // ================= MAHASISWA =================
        await db.execute('''
          CREATE TABLE students(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nim TEXT,
            name TEXT,
            major TEXT,
            phone TEXT
          )
        ''');

        // ================= LOG PARKIR =================
        await db.execute('''
          CREATE TABLE parking_logs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            plateNumber TEXT,
            timeIn TEXT,
            timeOut TEXT,
            userId TEXT
          )
        ''');
      },

      // ================= MIGRASI =================
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 5) {
          await db.execute(
            'ALTER TABLE parking_logs ADD COLUMN userId TEXT',
          );
        }
      },
    );
  }

  // ================= PEGAWAI =================
  Future<int> insertEmployee(Employee e) async {
    final db = await database;
    return db.insert('employees', e.toMap());
  }

  Future<List<Map<String, dynamic>>> getEmployees() async {
    final db = await database;
    return db.query('employees', orderBy: 'id DESC');
  }

  Future<int> updateEmployee(Employee e) async {
    final db = await database;
    return db.update(
      'employees',
      e.toMap(),
      where: 'id = ?',
      whereArgs: [e.id],
    );
  }

  Future<int> deleteEmployee(int id) async {
    final db = await database;
    return db.delete(
      'employees',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= MAHASISWA =================
  Future<int> insertStudent(Student s) async {
    final db = await database;
    return db.insert('students', s.toMap());
  }

  Future<List<Map<String, dynamic>>> getStudents() async {
    final db = await database;
    return db.query('students', orderBy: 'id DESC');
  }

  Future<int> updateStudent(Student s) async {
    final db = await database;
    return db.update(
      'students',
      s.toMap(),
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= LOG PARKIR =================
  Future<int> insertLog({
    required String plateNumber,
    required String timeIn,
    required String userId,
  }) async {
    final db = await database;
    return db.insert('parking_logs', {
      'plateNumber': plateNumber,
      'timeIn': timeIn,
      'timeOut': null,
      'userId': userId,
    });
  }

  Future<int> updateLogOut(int id, String timeOut) async {
    final db = await database;
    return db.update(
      'parking_logs',
      {'timeOut': timeOut},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= ADMIN =================
  Future<List<Map<String, dynamic>>> getLogs() async {
    final db = await database;
    return db.query('parking_logs', orderBy: 'id DESC');
  }

  // ================= USER (FINAL FIX) =================
  Future<List<Map<String, dynamic>>> getLogsByUser(String userId) async {
    final db = await database;
    return db.query(
      'parking_logs',
      where: 'userId = ? AND userId != ?',
      whereArgs: [userId, 'SYSTEM'], // ⬅️ BLOK LOG ADMIN
      orderBy: 'id DESC',
    );
  }

  Future<int> deleteLog(int id) async {
    final db = await database;
    return db.delete(
      'parking_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= DASHBOARD =================
  Future<int> countMasukHariIni() async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) 
      FROM parking_logs 
      WHERE date(timeIn) = ? AND userId != 'SYSTEM'
      ''',
      [today],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countKeluarHariIni() async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) 
      FROM parking_logs
      WHERE timeOut IS NOT NULL 
      AND date(timeOut) = ?
      AND userId != 'SYSTEM'
      ''',
      [today],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countSedangParkir() async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) 
      FROM parking_logs 
      WHERE timeOut IS NULL
      AND userId != 'SYSTEM'
      ''',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
