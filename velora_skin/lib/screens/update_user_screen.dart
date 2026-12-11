// Update User & Password (menu dashboard, Praktikum 9)
// Username tidak dapat diubah. Dalam mode API (VELORA_API di-set),
// password tidak bisa diubah dari aplikasi — ubah langsung di database
// MySQL; yang disimpan hanya perubahan nama tampilan.
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class UpdateUserScreen extends StatefulWidget {
  const UpdateUserScreen({super.key});

  @override
  State<UpdateUserScreen> createState() => _UpdateUserScreenState();
}

class _UpdateUserScreenState extends State<UpdateUserScreen> {
  final _auth = AuthService();
  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String _role = '';

  @override
  void initState() {
    super.initState();
    _auth.getUser().then((user) {
      setState(() {
        _namaCtrl.text = user['nama'] ?? '';
        _usernameCtrl.text = user['username'] ?? '';
        _role = user['role'] ?? '';
        _roleCtrl.text = _role;
      });
    });
  }

  Future<void> _save() async {
    await _auth.updateUser(_namaCtrl.text.trim(), _passwordCtrl.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_auth.isApiMode
            ? 'Nama berhasil diperbarui (password server tidak dapat diubah dari aplikasi)'
            : 'Data user berhasil diperbarui'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update User & Password')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _namaCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap',
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _usernameCtrl,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Username (tidak dapat diubah)',
              prefixIcon: Icon(Icons.account_circle),
            ),
          ),
          if (_role.isNotEmpty) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _roleCtrl,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Role',
                prefixIcon: Icon(Icons.badge),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _passwordCtrl,
            obscureText: true,
            enabled: !_auth.isApiMode,
            decoration: InputDecoration(
              labelText: _auth.isApiMode
                  ? 'Password Baru (ubah lewat database server)'
                  : 'Password Baru (kosongkan jika tidak diubah)',
              prefixIcon: const Icon(Icons.lock),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _save,
            child: const Text('Simpan Perubahan'),
          ),
        ],
      ),
    );
  }
}
