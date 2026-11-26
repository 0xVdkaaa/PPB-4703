// Praktikum 6 - Latihan: Aplikasi Banyak Halaman (menu_makanan)
// Alur: MenuPage -> PesanPage -> NotaPage
import 'package:flutter/material.dart';

class Menu {
  String nama;
  String deskripsi;
  int harga;
  IconData ikon;
  Menu({
    required this.nama,
    required this.deskripsi,
    required this.harga,
    required this.ikon,
  });
}

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Pemesanan Makanan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.red, useMaterial3: true),
      home: MenuPage(),
    );
  }
}

// ignore: must_be_immutable
class MenuPage extends StatelessWidget {
  MenuPage({super.key});

  List<Menu> listMenu = [];

  void dummyMenu() {
    listMenu = [
      Menu(
          nama: 'Sate Ayam',
          deskripsi: 'Sate yang dibuat dari Ayam',
          harga: 20000,
          ikon: Icons.kebab_dining),
      Menu(
          nama: 'Soto Ayam',
          deskripsi: 'Soto ayam gurih kuah kental kentul',
          harga: 15000,
          ikon: Icons.soup_kitchen),
      Menu(
          nama: 'Bubur Ayam',
          deskripsi: 'Bubur Ayam Jakarta',
          harga: 18000,
          ikon: Icons.rice_bowl),
      Menu(
          nama: 'Steak',
          deskripsi: 'Steak ala Waroeng',
          harga: 25000,
          ikon: Icons.dinner_dining),
      Menu(
          nama: 'Es Teh Ajib',
          deskripsi: 'Es Teh Ajib segar menyegarkan #estehajib',
          harga: 3000,
          ikon: Icons.local_drink),
    ];
  }

  @override
  Widget build(BuildContext context) {
    dummyMenu();
    return Scaffold(
      appBar: AppBar(title: const Text('Aplikasi Menu Makanan')),
      body: Column(
        children: [
          const SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text('Pilih Menu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listMenu.length,
              shrinkWrap: true,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  leading: CircleAvatar(
                    radius: 26,
                    child: Icon(listMenu[index].ikon, size: 26),
                  ),
                  title: Container(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(listMenu[index].nama),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(listMenu[index].deskripsi),
                      Text('Rp. ${listMenu[index].harga}'),
                    ],
                  ),
                  trailing: ElevatedButton(
                    child: const Text('Pesan'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PesanPage(pesananMenu: listMenu[index]),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: must_be_immutable
class PesanPage extends StatefulWidget {
  final Menu pesananMenu;
  const PesanPage({super.key, required this.pesananMenu});

  @override
  State<PesanPage> createState() => _PesanPageState();
}

class _PesanPageState extends State<PesanPage> {
  int total = 0;
  int curJml = 0;
  TextEditingController jmlCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    jmlCtrl.text = '0';
  }

  void changeJml(String op) {
    if (op == '+') {
      curJml++;
    } else {
      if (curJml > 0) curJml--;
    }
    jmlCtrl.text = curJml.toString();
    setState(() {
      total = curJml * widget.pesananMenu.harga;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pesananMenu = widget.pesananMenu;
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Anda')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(radius: 48, child: Icon(pesananMenu.ikon, size: 48)),
            Container(
              margin: const EdgeInsets.only(top: 20),
              child: Text(pesananMenu.nama,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            Container(
              margin: const EdgeInsets.only(top: 10),
              child: Text(pesananMenu.deskripsi),
            ),
            Container(
              margin: const EdgeInsets.only(top: 6),
              child: Text('Rp. ${pesananMenu.harga}',
                  style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Ink(
                  decoration: const ShapeDecoration(
                    shape: CircleBorder(),
                    color: Colors.pink,
                  ),
                  child: IconButton(
                    onPressed: () => changeJml('-'),
                    color: Colors.white,
                    tooltip: 'Kurangi',
                    icon: const Icon(Icons.remove, size: 20),
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: TextField(
                    controller: jmlCtrl,
                    textAlign: TextAlign.center,
                    readOnly: true,
                  ),
                ),
                Ink(
                  decoration: const ShapeDecoration(
                    shape: CircleBorder(),
                    color: Colors.green,
                  ),
                  child: IconButton(
                    onPressed: () => changeJml('+'),
                    color: Colors.white,
                    tooltip: 'Tambah',
                    icon: const Icon(Icons.add, size: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Text('Total: Rp $total',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotaPage(
                        pesanan: pesananMenu,
                        jumlah: curJml,
                      ),
                    ),
                  );
                },
                child: const Text('Pesan Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ignore: must_be_immutable
class NotaPage extends StatelessWidget {
  final Menu pesanan;
  final int jumlah;
  const NotaPage({super.key, required this.pesanan, required this.jumlah});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nota Anda')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Pemesanan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(pesanan.nama, style: const TextStyle(fontSize: 18)),
            Text('${pesanan.harga} x $jumlah'),
            const SizedBox(height: 8),
            const Text('Berhasil Disimpan',
                style: TextStyle(color: Colors.green)),
            const SizedBox(height: 16),
            const Text('Total Bayar:'),
            Text(
              'Rp ${(pesanan.harga * jumlah)}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => MenuPage()),
                  (Route<dynamic> r) => false,
                );
              },
              child: const Text('Kembali ke Menu'),
            ),
          ],
        ),
      ),
    );
  }
}
