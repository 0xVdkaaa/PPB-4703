import 'package:flutter/material.dart';
import '../models/product.dart';
import '../utils/helpers.dart';

class PaymentScreen extends StatefulWidget {
  final int totalBayar;
  final List<CartItem> keranjang;

  const PaymentScreen({
    super.key,
    required this.totalBayar,
    required this.keranjang,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _bayarCtrl = TextEditingController();
  int _kembalian = 0;
  bool _sudahHitung = false;

  @override
  void dispose() {
    _bayarCtrl.dispose();
    super.dispose();
  }

  void _hitungKembalian() {
    final jmlBayar = int.tryParse(_bayarCtrl.text.trim()) ?? 0;
    setState(() {
      _kembalian = jmlBayar - widget.totalBayar;
      _sudahHitung = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Belanja',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.keranjang.length,
                    separatorBuilder: (_, __) => const Divider(height: 12),
                    itemBuilder: (context, index) {
                      final item = widget.keranjang[index];
                      final subtotal = item.product.harga * item.qty;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${formatRupiah(item.product.harga)} x ${item.qty}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatRupiah(subtotal),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      );
                    },
                  ),
                  const Divider(height: 28, thickness: 1.5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Transaksi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        formatRupiah(widget.totalBayar),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F766E),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _bayarCtrl,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => _hitungKembalian(),
              decoration: const InputDecoration(
                labelText: 'Jumlah Pembayaran (Rp)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _hitungKembalian,
              icon: const Icon(Icons.calculate_outlined),
              label: const Text('Hitung Kembalian'),
            ),
            if (_sudahHitung) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _kembalian < 0
                      ? const Color(0xFFFFEBEE)
                      : const Color(0xFFE6F4F1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      _kembalian < 0 ? 'Pembayaran Kurang' : 'Kembalian',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _kembalian < 0
                            ? Colors.redAccent
                            : const Color(0xFF0F766E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah(_kembalian),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: _kembalian < 0
                            ? Colors.redAccent
                            : const Color(0xFF0F766E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () {
                if (!_sudahHitung || _kembalian < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Pastikan jumlah pembayaran sudah dihitung dan mencukupi!',
                      ),
                    ),
                  );
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Transaksi berhasil diselesaikan!'),
                    backgroundColor: Color(0xFF0F766E),
                  ),
                );
                Navigator.pop(context, true);
              },
              child: const Text(
                'Selesaikan Transaksi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
