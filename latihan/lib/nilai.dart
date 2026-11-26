// Praktikum 4 - Tugas 2: Aplikasi Menghitung Nilai PPB
// Bobot: UTS 30%, Tugas 35%, UAS 35%
import 'package:flutter/material.dart';

void main() => runApp(const NilaiApp());

class NilaiApp extends StatelessWidget {
  const NilaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hitung Nilai PPB',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const NilaiPage(),
    );
  }
}

class NilaiPage extends StatefulWidget {
  const NilaiPage({super.key});

  @override
  State<NilaiPage> createState() => _NilaiPageState();
}

class _NilaiPageState extends State<NilaiPage> {
  final nimCtrl = TextEditingController(text: 'A11.2020.13139');
  final namaCtrl = TextEditingController(text: 'Rizqy Akbar Dinul Putra');
  final utsCtrl = TextEditingController(text: '80');
  final tugasCtrl = TextEditingController(text: '90');
  final uasCtrl = TextEditingController(text: '85');

  double? nilaiAkhir;
  String? nHuruf;
  String? predikat;

  String _getNilaiHuruf(double nilai) {
    if (nilai >= 85) return 'A';
    if (nilai >= 70) return 'B';
    if (nilai >= 60) return 'C';
    if (nilai >= 50) return 'D';
    return 'E';
  }

  String _getPredikat(String huruf) {
    switch (huruf) {
      case 'A':
        return 'Sangat Memuaskan';
      case 'B':
        return 'Memuaskan';
      case 'C':
        return 'Cukup';
      case 'D':
        return 'Kurang';
      default:
        return 'Tidak Lulus';
    }
  }

  void _hitungNilai() {
    final uts = double.tryParse(utsCtrl.text) ?? 0;
    final tugas = double.tryParse(tugasCtrl.text) ?? 0;
    final uas = double.tryParse(uasCtrl.text) ?? 0;
    final akhir = (30 / 100 * uts) + (35 / 100 * tugas) + (35 / 100 * uas);
    setState(() {
      nilaiAkhir = akhir;
      nHuruf = _getNilaiHuruf(akhir);
      predikat = _getPredikat(nHuruf!);
    });
  }

  Widget _field(String label, TextEditingController ctrl,
      {bool angka = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: angka ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hitung Nilai PPB')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _field('NIM', nimCtrl),
              _field('Nama', namaCtrl),
              _field('Nilai UTS (30%)', utsCtrl, angka: true),
              _field('Nilai Tugas (35%)', tugasCtrl, angka: true),
              _field('Nilai UAS (35%)', uasCtrl, angka: true),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _hitungNilai,
                  child: const Text('Hitung Nilai'),
                ),
              ),
              if (nilaiAkhir != null) ...[
                const SizedBox(height: 20),
                Card(
                  color: Colors.teal.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('NIM        : ${nimCtrl.text}'),
                        Text('Nama       : ${namaCtrl.text}'),
                        Text(
                            'Nilai Akhir: ${nilaiAkhir!.toStringAsFixed(2)}'),
                        Text('Nilai Huruf: $nHuruf'),
                        Text('Predikat   : $predikat'),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
