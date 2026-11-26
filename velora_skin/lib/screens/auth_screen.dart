// Halaman Login & Register (Praktikum 7 & 9):
// user disimpan di SharedPreferences. Jika belum punya akun,
// pengguna membuat akun lewat mode Register.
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
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isRegister = false;
  bool _hasUser = false;

  @override
  void initState() {
    super.initState();
    _auth.hasUser().then((v) {
      setState(() {
        _hasUser = v;
        _isRegister = !v;
      });
    });
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) {
      _showMessage('Email dan password wajib diisi');
      return;
    }
    if (_isRegister) {
      if (_namaCtrl.text.trim().isEmpty) {
        _showMessage('Nama wajib diisi');
        return;
      }
      await _auth.register(_namaCtrl.text.trim(), email, password);
      _showMessage('Akun berhasil dibuat, selamat datang!');
      _goDashboard();
    } else {
      final ok = await _auth.login(email, password);
      if (ok) {
        _goDashboard();
      } else {
        _showMessage('Email atau password salah');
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
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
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
