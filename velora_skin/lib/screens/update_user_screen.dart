// Update User & Password (menu dashboard, Praktikum 9)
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
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _auth.getUser().then((user) {
      setState(() {
        _namaCtrl.text = user['nama'] ?? '';
        _emailCtrl.text = user['email'] ?? '';
      });
    });
  }

  Future<void> _save() async {
    await _auth.updateUser(_namaCtrl.text.trim(), _passwordCtrl.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data user berhasil diperbarui')),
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
            controller: _emailCtrl,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Email (tidak dapat diubah)',
              prefixIcon: Icon(Icons.email),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password Baru (kosongkan jika tidak diubah)',
              prefixIcon: Icon(Icons.lock),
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
