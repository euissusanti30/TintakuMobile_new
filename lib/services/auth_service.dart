// Service untuk authentication admin sederhana
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Konstanta untuk username dan password admin
  static const String _adminUsername = 'admin';
  static const String _adminPassword = 'admin';
  
  // Key untuk menyimpan status login di SharedPreferences
  static const String _isLoggedInKey = 'is_admin_logged_in';

  // Fungsi untuk login admin
  // Return true jika username dan password benar, false jika salah
  Future<bool> login(String username, String password) async {
    // Cek apakah username dan password sesuai
    if (username == _adminUsername && password == _adminPassword) {
      // Simpan status login ke SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      return true;
    }
    return false;
  }

  // Fungsi untuk logout admin
  // Hapus status login dari SharedPreferences
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
  }

  // Fungsi untuk cek apakah admin sudah login
  // Return true jika sudah login, false jika belum
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }
}
