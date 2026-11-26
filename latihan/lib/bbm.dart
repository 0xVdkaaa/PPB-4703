// Praktikum 5 - Latihan: Aplikasi Menghitung BBM (penghitung_bbm)
import 'package:flutter/material.dart';

class BBM {
  String nama;
  int harga;
  BBM({required this.nama, required this.harga});

  @override
  String toString() => '$nama : $harga';
}

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Kalkulator BBM',
      debugShowCheckedModeBanner: false,
      home: MainHomePage(),
    );
  }
}

class MainHomePage extends StatefulWidget {
  const MainHomePage({super.key});

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  var listBbm = <BBM>[
    BBM(nama: 'Premium', harga: 10000),
    BBM(nama: 'Pertamax', harga: 14000),
    BBM(nama: 'Pertamax Turbo', harga: 16600),
    BBM(nama: 'Solar', harga: 6800),
  ];

  TextEditingController tujuanCtrl = TextEditingController();
  TextEditingController jarakCtrl = TextEditingController();
  String textHasil = '';
  BBM? selectedBBM;

  _MainHomePageState() {
    selectedBBM = listBbm[0];
  }

  // Konsumsi BBM diasumsikan 10 km per liter
  void setHasil() {
    final jarak = double.tryParse(jarakCtrl.text) ?? 0;
    double liter = jarak / 10;
    double biaya = selectedBBM!.harga * liter;
    setState(() {
      textHasil =
          'Tujuan: ${tujuanCtrl.text}\nJarak: ${jarak.toStringAsFixed(0)} km\n'
          'Kebutuhan BBM: ${liter.toStringAsFixed(1)} liter\n'
          'Perkiraan Biaya: Rp ${biaya.toStringAsFixed(0)}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator BBM')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 40, bottom: 30),
                  child: const Center(
                    child: Text(
                      'Hitung BBM & Biaya',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const Text('Nama Tujuan'),
                TextField(controller: tujuanCtrl),
                const SizedBox(height: 20),
                const Text('Jarak Tempuh (km)'),
                TextField(
                  controller: jarakCtrl,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                const Text('Pilihan BBM'),
                DropdownButton<BBM>(
                  isExpanded: true,
                  value: selectedBBM,
                  items: listBbm.map((BBM item) {
                    return DropdownMenuItem<BBM>(
                      value: item,
                      child: Text(item.toString()),
                    );
                  }).toList(),
                  onChanged: (BBM? newVal) {
                    setState(() {
                      selectedBBM = newVal;
                    });
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: setHasil,
                    child: const Text('Hitung BBM'),
                  ),
                ),
                const SizedBox(height: 16),
                Text(textHasil, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
