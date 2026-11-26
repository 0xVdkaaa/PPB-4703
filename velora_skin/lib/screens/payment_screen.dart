// Pembayaran (Praktikum 14): Payment Gateway Midtrans (sandbox)
// + upload bukti bayar. Setelah pembayaran berhasil, tampil struk.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/cart.dart';
import '../services/auth_service.dart';
import '../services/midtrans_service.dart';
import '../services/rajaongkir_service.dart';
import '../utils/format.dart';
import 'receipt_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String namaPenerima;
  final String alamat;
  final String kota;
  final OngkirOption ongkir;
  final int totalBayar;

  const PaymentScreen({
    super.key,
    required this.namaPenerima,
    required this.alamat,
    required this.kota,
    required this.ongkir,
    required this.totalBayar,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final Cart _cart = Cart.instance;
  final MidtransService _midtrans = MidtransService();
  String _metode = 'Transfer Bank';
  bool _processing = false;
  Uint8List? _buktiBayar;
  String? _orderId;

  static const List<String> _metodeList = [
    'Transfer Bank',
    'QRIS',
    'E-Wallet',
    'Kartu Kredit',
  ];

  Future<void> _bayar() async {
    setState(() => _processing = true);
    final user = await AuthService().getUser();
    final result = await _midtrans.createTransaction(
      grossAmount: widget.totalBayar,
      customerName: widget.namaPenerima,
      customerEmail: user['email'] ?? '',
    );
    setState(() {
      _processing = false;
      _orderId = result.orderId;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.simulasi
            ? 'Pembayaran sandbox Midtrans berhasil (simulasi). Order: ${result.orderId}'
            : 'Pembayaran berhasil. Order: ${result.orderId}'),
      ),
    );
  }

  Future<void> _uploadBukti() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() => _buktiBayar = bytes);
    }
  }

  void _selesai() {
    final items = List.of(_cart.items);
    final subtotal = _cart.totalHarga;
    _cart.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => ReceiptScreen(
          orderId: _orderId ?? '-',
          namaPenerima: widget.namaPenerima,
          alamat: widget.alamat,
          kota: widget.kota,
          items: items,
          subtotal: subtotal,
          ongkir: widget.ongkir,
          totalBayar: widget.totalBayar,
          metode: _metode,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final paid = _orderId != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total yang harus dibayar',
                      style: TextStyle(color: Colors.grey)),
                  Text(
                    formatRupiah(widget.totalBayar),
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F766E)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                      'Termasuk ongkir ${widget.ongkir.kurir} ${widget.ongkir.layanan} (${formatRupiah(widget.ongkir.biaya)}) ke ${widget.kota}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Metode Pembayaran (Midtrans Sandbox)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ..._metodeList.map(
            (m) => RadioListTile<String>(
              value: m,
              groupValue: _metode,
              onChanged: paid
                  ? null
                  : (v) => setState(() => _metode = v!),
              title: Text(m),
            ),
          ),
          const SizedBox(height: 8),
          if (!paid)
            ElevatedButton.icon(
              onPressed: _processing ? null : _bayar,
              icon: _processing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.payment),
              label: const Text('Bayar Sekarang'),
            ),
          if (paid) ...[
            const ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Pembayaran Berhasil'),
              subtitle: Text('Status: LUNAS'),
            ),
            const SizedBox(height: 8),
            const Text('Upload Bukti Bayar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_buktiBayar != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(_buktiBayar!, height: 200),
              ),
            OutlinedButton.icon(
              onPressed: _uploadBukti,
              icon: const Icon(Icons.upload_file),
              label: Text(_buktiBayar == null
                  ? 'Pilih Gambar Bukti Bayar'
                  : 'Ganti Bukti Bayar'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _selesai,
              child: const Text('Selesai & Lihat Struk'),
            ),
          ],
        ],
      ),
    );
  }
}
