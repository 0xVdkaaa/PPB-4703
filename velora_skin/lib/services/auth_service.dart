// Auth multi-user berbasis USERNAME dengan role (admin / user).
//
// Dua mode, dipilih oleh dart-define VELORA_API (mekanisme yang sama dengan
// ProductApiService — JANGAN diubah):
//   - VELORA_API di-set  -> login lewat HTTP POST ke $VELORA_API/api_login.php
//     (dicek ke tabel `user` MySQL, password MD5). Username + role yang
//     dikembalikan server disimpan lokal; password TIDAK disimpan.
//   - VELORA_API kosong -> fallback lokal (Praktikum 7/9): akun-akun lokal
//     disimpan di SharedPreferences sebagai satu map JSON (multi-user).
//     Akun lokal PERTAMA yang didaftarkan menjadi 'admin', berikutnya 'user'.
//
// Role dipakai dashboard: hanya 'admin' yang melihat menu Kelola Produk.
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String apiBaseUrl =
      String.fromEnvironment('VELORA_API', defaultValue: '');

  // Kunci penyimpanan lokal.
  static const _keyLocalUsers = 'local_users'; // JSON: {username: {...}}
  static const _keyUsername = 'user_username';
  static const _keyNama = 'user_nama';
  static const _keyEmail = 'user_email';
  static const _keyPassword = 'user_password'; // hanya mode lokal
  static const _keyRole = 'user_role';
  static const _keyLogin = 'is_login';

  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';

  /// True bila login memakai API server (VELORA_API di-set).
  bool get isApiMode => apiBaseUrl.trim().isNotEmpty;

  Uri _loginUri() {
    final trimmed = apiBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final endpoint = trimmed.endsWith('/api_login.php')
        ? trimmed
        : '$trimmed/api_login.php';
    return Uri.parse(endpoint);
  }

  // ---------------------------------------------------------------------------
  // Akun lokal (mode fallback): satu map JSON username -> data akun.
  // ---------------------------------------------------------------------------
  Future<Map<String, Map<String, String>>> _readLocalUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLocalUsers);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((username, value) {
      final m = Map<String, dynamic>.from(value as Map);
      return MapEntry(username, {
        'nama': (m['nama'] ?? '').toString(),
        'email': (m['email'] ?? '').toString(),
        'password': (m['password'] ?? '').toString(),
        'role': (m['role'] ?? roleUser).toString(),
      });
    });
  }

  Future<void> _writeLocalUsers(
      Map<String, Map<String, String>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLocalUsers, jsonEncode(users));
  }

  Future<void> _saveSession({
    required String username,
    required String nama,
    required String email,
    required String role,
    String password = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyNama, nama);
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyRole, role);
    if (password.isNotEmpty) {
      await prefs.setString(_keyPassword, password);
    } else {
      await prefs.remove(_keyPassword);
    }
    await prefs.setBool(_keyLogin, true);
  }

  /// Daftar akun baru (hanya mode lokal — server tidak menyediakan
  /// endpoint register). Mengembalikan false bila username sudah dipakai
  /// atau bila sedang dalam mode API.
  Future<bool> register(String nama, String username, String password,
      {String email = ''}) async {
    if (isApiMode) return false;
    username = username.trim();
    if (username.isEmpty || password.isEmpty) return false;
    final users = await _readLocalUsers();
    if (users.containsKey(username)) return false;
    // Akun lokal pertama menjadi admin (pemilik toko), berikutnya user.
    final role = users.isEmpty ? roleAdmin : roleUser;
    users[username] = {
      'nama': nama.trim(),
      'email': email.trim(),
      'password': password,
      'role': role,
    };
    await _writeLocalUsers(users);
    await _saveSession(
      username: username,
      nama: nama.trim(),
      email: email.trim(),
      role: role,
      password: password,
    );
    return true;
  }

  /// True bila sudah ada akun yang bisa dipakai login. Dalam mode API
  /// selalu true (login selalu lewat server, tanpa register lokal).
  Future<bool> hasUser() async {
    if (isApiMode) return true;
    final users = await _readLocalUsers();
    return users.isNotEmpty;
  }

  /// Login berbasis username. Mode API: POST ke api_login.php, simpan
  /// username + role dari server. Mode lokal: cocokkan dengan map akun lokal.
  Future<bool> login(String username, String password) async {
    username = username.trim();
    if (username.isEmpty || password.isEmpty) return false;
    if (isApiMode) return _loginViaApi(username, password);
    final users = await _readLocalUsers();
    final account = users[username];
    if (account == null || account['password'] != password) return false;
    await _saveSession(
      username: username,
      nama: account['nama'] ?? '',
      email: account['email'] ?? '',
      role: account['role'] ?? roleUser,
      password: password,
    );
    return true;
  }

  Future<bool> _loginViaApi(String username, String password) async {
    try {
      final response = await http
          .post(
            _loginUri(),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return false;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final returnedUser = (data['username'] ?? '').toString();
      final role = (data['role'] ?? '').toString();
      if (returnedUser.isEmpty || role.isEmpty) return false;
      await _saveSession(
        username: returnedUser,
        nama: returnedUser,
        email: '',
        role: role,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLogin) ?? false;
  }

  /// Data user yang sedang login. Kunci: nama, username, email, role.
  /// Kunci 'password' hanya terisi dalam mode lokal (dipakai layar lama);
  /// dalam mode API selalu string kosong — password tidak disimpan.
  Future<Map<String, String>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nama': prefs.getString(_keyNama) ?? '',
      'username': prefs.getString(_keyUsername) ?? '',
      'email': prefs.getString(_keyEmail) ?? '',
      'role': prefs.getString(_keyRole) ?? roleUser,
      'password': prefs.getString(_keyPassword) ?? '',
    };
  }

  Future<String> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRole) ?? roleUser;
  }

  Future<bool> isAdmin() async => await getRole() == roleAdmin;

  // Menu Update User & Password (Praktikum 9).
  // Mode lokal: nama + password akun lokal diperbarui. Mode API: hanya nama
  // tampilan lokal yang diperbarui (password server tidak bisa diubah dari
  // aplikasi — ubah langsung di database MySQL).
  Future<void> updateUser(String nama, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNama, nama);
    if (isApiMode) return;
    final username = prefs.getString(_keyUsername) ?? '';
    if (username.isEmpty) return;
    if (password.isNotEmpty) {
      await prefs.setString(_keyPassword, password);
      final users = await _readLocalUsers();
      final account = users[username];
      if (account != null) {
        account['password'] = password;
        account['nama'] = nama;
        await _writeLocalUsers(users);
      }
    } else {
      final users = await _readLocalUsers();
      final account = users[username];
      if (account != null) {
        account['nama'] = nama;
        await _writeLocalUsers(users);
      }
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLogin, false);
  }
}
