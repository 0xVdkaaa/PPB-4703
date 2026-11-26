// Praktikum 5 - Tugas: Aplikasi Profil Resto
// Resto "Warung Ajib" - profil, jam buka, dan daftar menu andalan
import 'package:flutter/material.dart';

void main() => runApp(const RestoApp());

class MenuResto {
  final String nama;
  final String deskripsi;
  final int harga;
  final IconData ikon;
  const MenuResto(this.nama, this.deskripsi, this.harga, this.ikon);
}

class RestoApp extends StatelessWidget {
  const RestoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profil Resto Warung Ajib',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const RestoPage(),
    );
  }
}

class RestoPage extends StatelessWidget {
  const RestoPage({super.key});

  static const List<MenuResto> menuAndalan = [
    MenuResto('Sate Ayam Ajib', 'Sate ayam bumbu kacang khas Warung Ajib',
        20000, Icons.kebab_dining),
    MenuResto('Soto Ayam', 'Soto ayam gurih kuah kental', 15000,
        Icons.soup_kitchen),
    MenuResto('Bubur Ayam Jakarta', 'Bubur ayam dengan cakwe dan suwiran ayam',
        18000, Icons.rice_bowl),
    MenuResto('Steak Waroeng', 'Steak ala waroeng saus lada hitam', 25000,
        Icons.dinner_dining),
    MenuResto('Es Teh Ajib', 'Es teh segar menyegarkan #estehajib', 3000,
        Icons.local_drink),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Resto')),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            color: Colors.deepOrange.shade400,
            child: const Column(
              children: [
                Icon(Icons.restaurant, size: 64, color: Colors.white),
                SizedBox(height: 8),
                Text(
                  'Warung Ajib',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                Text(
                  'Masakan Nusantara - Semarang',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),
          const ListTile(
            leading: Icon(Icons.location_on),
            title: Text('Jl. Nakula I No. 5-11, Semarang'),
            subtitle: Text('Dekat Kampus UDINUS'),
          ),
          const ListTile(
            leading: Icon(Icons.schedule),
            title: Text('Jam Buka'),
            subtitle: Text('Senin - Sabtu, 08.00 - 21.00 WIB'),
          ),
          const ListTile(
            leading: Icon(Icons.phone),
            title: Text('Telepon / WhatsApp'),
            subtitle: Text('0812-3456-7890'),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Menu Andalan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          ...menuAndalan.map(
            (m) => ListTile(
              leading: CircleAvatar(child: Icon(m.ikon)),
              title: Text(m.nama),
              subtitle: Text(m.deskripsi),
              trailing: Text(
                'Rp ${m.harga}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
