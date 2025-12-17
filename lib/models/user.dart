class User {
  final String username;
  String password;
  final String role; // 'admin' atau 'pengguna'
  String name;
  String? avatarPath; // path lokal foto profil (optional)
  String? avatarUrl;  // alternatif kalau pakai URL gambar

  User({
    required this.username,
    required this.password,
    required this.role,
    required this.name,
    this.avatarPath,
    this.avatarUrl,
  });

  // kalau nanti mau disimpan ke DB bisa tambah toMap/fromMap
}
