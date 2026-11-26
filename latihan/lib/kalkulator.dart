// Praktikum 4 - Tugas 1: Aplikasi Kalkulator Sederhana
import 'package:flutter/material.dart';

void main() => runApp(const KalkulatorApp());

class KalkulatorApp extends StatelessWidget {
  const KalkulatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulator Sederhana',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const KalkulatorPage(),
    );
  }
}

class KalkulatorPage extends StatefulWidget {
  const KalkulatorPage({super.key});

  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  String _display = '0';
  double? _operand;
  String? _operator;

  void _inputDigit(String d) {
    setState(() {
      if (_display == '0' || _display == 'Error') {
        _display = d;
      } else {
        _display += d;
      }
    });
  }

  void _inputOperator(String op) {
    final value = double.tryParse(_display);
    if (value == null) return;
    setState(() {
      _operand = value;
      _operator = op;
      _display = '0';
    });
  }

  void _hitung() {
    final value = double.tryParse(_display);
    if (value == null || _operand == null || _operator == null) return;
    double hasil;
    switch (_operator) {
      case '+':
        hasil = _operand! + value;
        break;
      case '-':
        hasil = _operand! - value;
        break;
      case 'x':
        hasil = _operand! * value;
        break;
      case '/':
        if (value == 0) {
          setState(() => _display = 'Error');
          return;
        }
        hasil = _operand! / value;
        break;
      default:
        return;
    }
    setState(() {
      _display = hasil == hasil.roundToDouble()
          ? hasil.toInt().toString()
          : hasil.toStringAsFixed(2);
      _operand = null;
      _operator = null;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _operand = null;
      _operator = null;
    });
  }

  Widget _tombol(String label, {VoidCallback? onTap, Color? warna}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            backgroundColor: warna,
          ),
          onPressed: onTap,
          child: Text(label, style: const TextStyle(fontSize: 20)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator Sederhana')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _operator != null ? '$_operand $_operator  $_display' : _display,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  _tombol('7', onTap: () => _inputDigit('7')),
                  _tombol('8', onTap: () => _inputDigit('8')),
                  _tombol('9', onTap: () => _inputDigit('9')),
                  _tombol('/', onTap: () => _inputOperator('/'),
                      warna: Colors.orange.shade100),
                ]),
                Row(children: [
                  _tombol('4', onTap: () => _inputDigit('4')),
                  _tombol('5', onTap: () => _inputDigit('5')),
                  _tombol('6', onTap: () => _inputDigit('6')),
                  _tombol('x', onTap: () => _inputOperator('x'),
                      warna: Colors.orange.shade100),
                ]),
                Row(children: [
                  _tombol('1', onTap: () => _inputDigit('1')),
                  _tombol('2', onTap: () => _inputDigit('2')),
                  _tombol('3', onTap: () => _inputDigit('3')),
                  _tombol('-', onTap: () => _inputOperator('-'),
                      warna: Colors.orange.shade100),
                ]),
                Row(children: [
                  _tombol('C', onTap: _clear, warna: Colors.red.shade100),
                  _tombol('0', onTap: () => _inputDigit('0')),
                  _tombol('=', onTap: _hitung, warna: Colors.green.shade100),
                  _tombol('+', onTap: () => _inputOperator('+'),
                      warna: Colors.orange.shade100),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
