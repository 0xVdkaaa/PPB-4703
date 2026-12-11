// Pembayaran (Praktikum 14): Payment Gateway Midtrans (sandbox)
// + upload bukti bayar. Setelah pembayaran berhasil, tampil struk.
// Mode nyata (MIDTRANS_BACKEND di-set): snap token dibuat backend PHP,
// halaman pembayaran Snap dibuka di browser; pesanan disimpan ke riwayat
// dan stok produk dikurangi. Mode simulasi: token lokal, tanpa browser.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/product_repository.dart';
import '../models/cart.dart';
import '../models/order.dart';
import '../services/auth_service.dart';
import '../services/midtrans_service.dart';
import '../services/order_history_service.dart';
import '../services/rajaongkir_service.dart';
import '../services/stock_api_service.dart';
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
  final ProductRepository _repository = createProductRepository();
  final OrderHistoryService _history = OrderHistoryService();
  final StockApiService _stockApi = StockApiService();

  /// Order yang stok servernya sudah disinkronkan. Set statis (hidup
  /// selama sesi aplikasi) supaya _selesai() yang terpanggil dua kali
  /// untuk order yang sama — mis. tap ganda sebelum navigasi — tidak
  /// mengurangi stok server dua kali.
  static final Set<String> _syncedStockOrderIds = <String>{};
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

  /// Item untuk Midtrans: produk di keranjang + satu baris ongkir, supaya
  /// jumlah item_details sama dengan totalBayar (Midtrans mensyaratkannya).
  List<Map<String, dynamic>> _itemDetailsForMidtrans() {
    final items = _cart.items.map((item) {
      final id = item.product.id;
      return {
        'id': id == null ? 'BRG' : 'BRG$id',
        'price': item.product.harga,
        'quantity': item.qty,
        'name': item.product.nama,
      };
    }).toList();
    if (widget.ongkir.biaya > 0) {
      items.add({
        'id': 'ONGKIR',
        'price': widget.ongkir.biaya,
        'quantity': 1,
        'name': 'Ongkir ${widget.ongkir.kurir} ${widget.ongkir.layanan}',
      });
    }
    return items;
  }

  Future<void> _bayar() async {
    setState(() => _processing = true);
    try {
      final user = await AuthService().getUser();
      final result = await _midtrans.createTransaction(
        grossAmount: widget.totalBayar,
        customerName: widget.namaPenerima,
        customerEmail: user['email'] ?? '',
        itemDetails: _itemDetailsForMidtrans(),
      );
      // Mode nyata: buka halaman pembayaran Snap di browser agar pengguna
      // benar-benar membayar. Catatan: aplikasi belum memverifikasi status
      // bayar lewat webhook Midtrans — layar ini menganggap pembayaran
      // selesai saat pengguna kembali dan menekan "Selesai & Lihat Struk",
      // sama seperti alur simulasi sebelumnya.
      if (result.redirectUrl != null) {
        final launched = await launchUrl(
          Uri.parse(result.redirectUrl!),
          mode: LaunchMode.externalApplication,
        );
        if (!launched && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Tidak dapat membuka halaman Midtrans, lanjutkan pembayaran dari struk.')),
          );
        }
      }
      setState(() => _orderId = result.orderId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.simulasi
              ? 'Pembayaran sandbox Midtrans berhasil (simulasi). Order: ${result.orderId}'
              : 'Transaksi Midtrans dibuat. Order: ${result.orderId} — selesaikan pembayaran di halaman Midtrans.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pembayaran gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _uploadBukti() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() => _buktiBayar = bytes);
    }
  }

  Future<void> _selesai() async {
    final items = List.of(_cart.items);
    final subtotal = _cart.totalHarga;
    // Satu order hanya disinkronkan sekali ke server (Set.add bernilai
    // true bila orderId ini baru pertama kali diproses). Tanpa orderId
    // yang valid, lewati sinkronisasi server (stok lokal tetap jalan).
    final orderId = _orderId ?? '-';
    final syncStock = orderId != '-' && _syncedStockOrderIds.add(orderId);
    // Simpan pesanan ke riwayat (agar struk tidak hilang) dan kurangi stok
    // produk yang dibeli: stok lokal (SQLite/memory) DAN stok di server
    // MySQL (api_stok.php). Bila panggilan server gagal, struk tetap
    // tampil — stok lokal sudah berkurang seperti sebelumnya.
    await _history.saveOrder(OrderRecord(
      orderId: _orderId ?? '-',
      tanggal: DateTime.now().toIso8601String(),
      namaPenerima: widget.namaPenerima,
      alamat: widget.alamat,
      kota: widget.kota,
      items: items
          .map((item) => OrderItemRecord(
                nama: item.product.nama,
                harga: item.product.harga,
                qty: item.qty,
              ))
          .toList(),
      subtotal: subtotal,
      ongkir: widget.ongkir.biaya,
      totalBayar: widget.totalBayar,
      metode: _metode,
    ));
    for (final item in items) {
      final id = item.product.id;
      if (id != null) {
        await _repository.decrementStock(id, item.qty);
      }
    }
    if (syncStock) {
      // Sinkronkan stok ke server MySQL (paralel, masing-masing max
      // 10 detik). Kegagalan di sini ditelan StockApiService (false)
      // dan TIDAK memblokir struk.
      await Future.wait(items.map((item) async {
        final id = item.product.id;
        if (id != null) {
          await _stockApi.decrementStock(id, item.qty);
        }
      }));
    }
    _cart.clear();
    if (!mounted) return;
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
