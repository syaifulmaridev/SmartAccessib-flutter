import 'package:flutter/material.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;

  final List<User> _users = [
    User(
      username: 'admin',
      password: '123456',
      role: 'admin',
      name: 'Admin Parkir',
    ),
    User(
      username: 'user',
      password: '123456',
      role: 'pengguna',
      name: 'Pengguna Parkir',
    ),
  ];

  // ================= GETTER =================
  bool get isLoggedIn => _currentUser != null;
  User? get currentUser => _currentUser;
  String? get role => _currentUser?.role;

  /// dipakai parking log
  String get currentUserId => _currentUser?.username ?? '';

  /// cek admin
  bool get isAdmin => _currentUser?.role == 'admin';

  /// LIST USER (KHUSUS PENGGUNA, ADMIN TIDAK IKUT)
  List<User> get users =>
      _users.where((u) => u.role == 'pengguna').toList();

  // ================= AUTH =================
  bool usernameExists(String username) {
    return _users.any((u) => u.username == username);
  }

  Future<bool> login(String username, String password) async {
    try {
      final user = _users.firstWhere(
        (u) => u.username == username && u.password == password,
      );
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> register({
    required String username,
    required String password,
    required String name,
  }) async {
    if (usernameExists(username)) {
      return 'Username sudah digunakan';
    }

    final newUser = User(
      username: username,
      password: password,
      role: 'pengguna',
      name: name,
    );

    _users.add(newUser);
    notifyListeners();
    return null;
  }

  // ================= ADMIN FEATURE =================
  /// HAPUS USER (AMAN)
  void deleteUser(String username) {
    // ❌ admin tidak boleh dihapus
    if (username == 'admin') return;

    _users.removeWhere((u) => u.username == username);

    // 🔐 kalau user yg dihapus sedang login → logout
    if (_currentUser?.username == username) {
      _currentUser = null;
    }

    notifyListeners();
  }

  // ================= PROFILE =================
  Future<void> updateProfile({
    String? name,
    String? avatarPath,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) return;

    _currentUser!.name = name ?? _currentUser!.name;
    _currentUser!.avatarPath = avatarPath ?? _currentUser!.avatarPath;
    _currentUser!.avatarUrl = avatarUrl ?? _currentUser!.avatarUrl;

    notifyListeners();
  }

  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) return 'Tidak ada user aktif';

    if (_currentUser!.password != oldPassword) {
      return 'Password lama salah';
    }

    _currentUser!.password = newPassword;

    final index = _users.indexWhere(
      (u) => u.username == _currentUser!.username,
    );
    if (index != -1) {
      _users[index].password = newPassword;
    }

    notifyListeners();
    return null;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
