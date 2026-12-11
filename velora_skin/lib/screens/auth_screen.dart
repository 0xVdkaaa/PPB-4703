// Halaman Login & Register (Praktikum 7 & 9, diubah: login berbasis
// USERNAME dengan role admin/user):
// - Mode API (VELORA_API di-set): hanya login, dicek ke server MySQL
//   lewat api_login.php; tidak ada register dari aplikasi.
// - Mode lokal: akun disimpan di SharedPreferences (multi-user).
//   Jika belum punya akun, pengguna membuat akun lewat mode Register;
//   akun lokal pertama menjadi admin.
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _auth = AuthService();
  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isRegister = false;
  bool _hasUser = false;

  bool get _apiMode => _auth.isApiMode;

  @override
  void initState() {
    super.initState();
    _auth.hasUser().then((v) {
      setState(() {
        _hasUser = v;
        // Mode API: tidak ada register, selalu tampilkan form login.
        _isRegister = !_apiMode && !v;
      });
    });
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (username.isEmpty || password.isEmpty) {
      _showMessage('Username dan password wajib diisi');
      return;
    }
    if (_isRegister) {
      if (_namaCtrl.text.trim().isEmpty) {
        _showMessage('Nama wajib diisi');
        return;
      }
      final ok = await _auth.register(
        _namaCtrl.text.trim(),
        username,
        password,
      );
      if (!ok) {
        _showMessage('Username sudah dipakai, pilih username lain');
        return;
      }
      _showMessage('Akun berhasil dibuat, selamat datang!');
      _goDashboard();
    } else {
      final ok = await _auth.login(username, password);
      if (ok) {
        _goDashboard();
      } else {
        _showMessage('Username atau password salah');
      }
    }
  }

  void _goDashboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const DashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.spa, size: 72, color: Color(0xFF0F766E)),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Velora Skin',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
              ),
              Center(
                child: Text(
                  _isRegister ? 'Buat akun baru' : 'Masuk ke akun Anda',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              if (_apiMode)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Center(
                    child: Text(
                      'Login dengan akun dari server',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              if (_isRegister) ...[
                TextField(
                  controller: _namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.account_circle),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text(_isRegister ? 'Daftar' : 'Login'),
              ),
              // Mode API: tidak ada register dari aplikasi.
              if (!_apiMode)
                TextButton(
                  onPressed: () {
                    setState(() => _isRegister = !_isRegister);
                  },
                  child: Text(_isRegister
                      ? 'Sudah punya akun? Login'
                      : (_hasUser
                          ? 'Belum punya akun? Daftar'
                          : 'Buat akun baru')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
