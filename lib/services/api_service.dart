class ApiService {
  // simulasi kirim perintah ke palang.
  // kalau mau beneran pakai HTTP, tinggal ubah isi fungsi ini.
  static Future<bool> toggleGate(bool open) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // di sini nanti bisa dipanggil HTTP / MQTT ke perangkat IoT
    return true;
  }
}
