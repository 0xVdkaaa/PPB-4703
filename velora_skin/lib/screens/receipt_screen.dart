// Struk pembayaran (fitur struk dari aplikasi UTS/P9, dipertahankan
// di versi final sebagai bukti transaksi)
import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/rajaongkir_service.dart';
import '../utils/format.dart';

class ReceiptScreen extends StatelessWidget {
  final String orderId;
  final String namaPenerima;
  final String alamat;
  final String kota;
  final List<CartItem> items;
  final int subtotal;
  final OngkirOption ongkir;
  final int totalBayar;
  final String metode;

  /// Status pembayaran hasil verifikasi ke Midtrans (lihat
  /// PaymentScreen._selesai): "LUNAS" hanya bila transaction_status
  /// "settlement"/"capture"; "Menunggu Pembayaran" bila "pending";
  /// "Belum terverifikasi ..." bila cek status gagal; "LUNAS (belum
  /// terverifikasi)" bila endpoint status belum ada di server (fallback
  /// perilaku lama); "LUNAS (simulasi)" untuk mode simulasi.
  /// Default "LUNAS" menjaga pemanggil lama tetap jalan.
  final String statusPembayaran;

  const ReceiptScreen({
    super.key,
    required this.orderId,
    required this.namaPenerima,
    required this.alamat,
    required this.kota,
    required this.items,
    required this.subtotal,
    required this.ongkir,
    required this.totalBayar,
    required this.metode,
    this.statusPembayaran = 'LUNAS',
  });

  /// Warna status di struk: hijau bila lunas (termasuk "LUNAS (...)"
  /// untuk simulasi / fallback belum terverifikasi), oranye bila masih
  /// menunggu atau belum terverifikasi, merah bila ditolak/kedaluwarsa/
  /// dibatalkan.
  Color get _statusColor {
    if (statusPembayaran == 'LUNAS' ||
        statusPembayaran.startsWith('LUNAS (')) {
      return Colors.green;
    }
    if (statusPembayaran.startsWith('Menunggu') ||
        statusPembayaran.startsWith('Belum terverifikasi')) {
      return Colors.orange;
    }
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Struk Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Column(
                      children: [
                        Icon(Icons.spa, size: 40, color: Color(0xFF0F766E)),
                        Text('Velora Skin',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Struk Pembayaran',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                  const Divider(height: 24),
                  Text('Order ID : $orderId'),
                  Text('Penerima : $namaPenerima'),
                  Text('Alamat   : $alamat, $kota'),
                  Text('Metode   : $metode'),
                  const Divider(height: 24),
                  ...items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.product.nama} x ${item.qty}'),
                          Text(formatRupiah(item.subtotal)),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal'),
                      Text(formatRupiah(subtotal)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ongkir (${ongkir.kurir} ${ongkir.layanan})'),
                      Text(formatRupiah(ongkir.biaya)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TOTAL',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(formatRupiah(totalBayar),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F766E))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text('Status: $statusPembayaran',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: _statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                  ),
                  const Center(
                    child: Text('Terima kasih sudah berbelanja!',
                        style: TextStyle(color: Colors.grey)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kembali ke Dashboard'),
          ),
        ],
      ),
    );
  }
}
