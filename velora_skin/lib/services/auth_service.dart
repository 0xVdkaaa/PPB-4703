// Auth dengan Shared Preferences (Praktikum 7):
// user & password disimpan di SharedPreferences.
// Jika user belum ada, dapat membuat/register user baru;
// jika sudah ada, user langsung dapat login.
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _keyNama = 'user_nama';
  static const _keyEmail = 'user_email';
  static const _keyPassword = 'user_password';
  static const _keyLogin = 'is_login';

  Future<bool> register(String nama, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNama, nama);
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyPassword, password);
    await prefs.setBool(_keyLogin, true);
    return true;
  }

  Future<bool> hasUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyEmail) != null;
  }

  Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_keyEmail);
    final savedPassword = prefs.getString(_keyPassword);
    if (savedEmail == email && savedPassword == password) {
      await prefs.setBool(_keyLogin, true);
      return true;
    }
    return false;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLogin) ?? false;
  }

  Future<Map<String, String>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nama': prefs.getString(_keyNama) ?? '',
      'email': prefs.getString(_keyEmail) ?? '',
      'password': prefs.getString(_keyPassword) ?? '',
    };
  }

  // Menu Update User & Password (Praktikum 9)
  Future<void> updateUser(String nama, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNama, nama);
    if (password.isNotEmpty) {
      await prefs.setString(_keyPassword, password);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLogin, false);
  }
}
