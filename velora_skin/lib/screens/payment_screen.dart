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
import '../services/midtrans_status_service.dart';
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
  final MidtransStatusService _statusService = MidtransStatusService();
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

  /// True bila transaksi dibuat dalam mode simulasi (tanpa backend
  /// Midtrans): tidak ada status yang bisa dicek ke Midtrans, jadi
  /// _selesai() memakai perilaku lama untuk mode ini saja.
  bool _simulasi = false;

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
      // benar-benar membayar. Perhatian: transaksi BARU DIBUAT di titik
      // ini, belum tentu dibayar — status yang sebenarnya baru dicek di
      // _selesai() lewat MidtransStatusService (server-side) sebelum
      // pesanan ditandai LUNAS dan stok dikurangi.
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
      setState(() {
        _orderId = result.orderId;
        _simulasi = result.simulasi;
      });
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

  /// Label struk untuk status Midtrans yang bukan settlement/capture.
  String _labelUntukStatus(String status) {
    switch (status) {
      case 'deny':
        return 'Pembayaran Ditolak';
      case 'expire':
        return 'Pembayaran Kedaluwarsa';
      case 'cancel':
        return 'Pembayaran Dibatalkan';
      default:
        return 'Status: $status';
    }
  }

  Future<void> _selesai() async {
    if (_processing) return;
    setState(() => _processing = true);
    bool navigated = false;
    try {
      final items = List.of(_cart.items);
      final subtotal = _cart.totalHarga;
      final orderId = _orderId ?? '-';

      // 1. CEK STATUS dulu ke Midtrans (server-side, lewat
      //    midtrans_status.php) SEBELUM menandai LUNAS / mengurangi stok.
      //    Hanya "settlement" / "capture" yang berarti benar-benar dibayar.
      String statusPembayaran;
      bool lunas;
      if (_simulasi) {
        // Mode simulasi (tanpa backend): tidak ada status yang bisa dicek.
        lunas = true;
        statusPembayaran = 'LUNAS (simulasi)';
      } else if (orderId == '-') {
        lunas = false;
        statusPembayaran = 'Belum terverifikasi';
      } else {
        final hasil = await _statusService.checkStatus(orderId);
        if (hasil == null) {
          // Cek status GAGAL (timeout / jaringan / server error): struk
          // tetap tampil, tapi stok TIDAK dikurangi karena pembayaran
          // belum bisa dipastikan.
          lunas = false;
          statusPembayaran = 'Belum terverifikasi — cek di halaman Midtrans';
        } else if (hasil.isPaid) {
          lunas = true;
          statusPembayaran = 'LUNAS';
        } else if (hasil.isPending) {
          // Masih pending: struk tetap bisa dilihat dengan status ini.
          lunas = false;
          statusPembayaran = 'Menunggu Pembayaran';
        } else if (hasil.transactionStatus != null) {
          lunas = false;
          statusPembayaran = _labelUntukStatus(hasil.transactionStatus!);
        } else if (hasil.endpointMissing) {
          // Endpoint status belum di-upload ke server: jatuh ke perilaku
          // lama (LUNAS + kurangi stok) dengan catatan jujur di struk.
          lunas = true;
          statusPembayaran = 'LUNAS (belum terverifikasi)';
        } else {
          lunas = false;
          statusPembayaran = 'Belum terverifikasi — cek di halaman Midtrans';
        }
      }

      // Satu order hanya disinkronkan sekali ke server (Set.add bernilai
      // true bila orderId ini baru pertama kali diproses). Tanpa orderId
      // yang valid, lewati sinkronisasi server (stok lokal tetap jalan).
      // Dipakai hanya bila lunas (lihat langkah 3).
      final syncStock = orderId != '-' && _syncedStockOrderIds.add(orderId);

      // 2. Simpan pesanan ke riwayat (agar struk tidak hilang) — selalu,
      //    apa pun hasil cek statusnya.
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
        statusPembayaran: statusPembayaran,
      ));

      // 3. Kurangi stok HANYA bila pembayaran terverifikasi lunas
      //    (settlement/capture — atau fallback perilaku lama di atas):
      //    stok lokal (SQLite/memory) DAN stok di server MySQL
      //    (api_stok.php). Bila panggilan server gagal, struk tetap
      //    tampil — stok lokal sudah berkurang seperti sebelumnya.
      //    Bila masih pending / belum terverifikasi, stok TIDAK dikurangi.
      if (lunas) {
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
      }
      _cart.clear();
      if (!mounted) return;
      navigated = true;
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
            statusPembayaran: statusPembayaran,
          ),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyelesaikan pesanan: $e')),
        );
      }
    } finally {
      if (mounted && !navigated) setState(() => _processing = false);
    }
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
            // Transaksi BARU DIBUAT — belum tentu dibayar. Jangan tampilkan
            // LUNAS di sini: status yang sebenarnya baru dicek saat pengguna
            // menekan "Selesai & Lihat Struk" (lihat _selesai()).
            const ListTile(
              leading: Icon(Icons.receipt_long, color: Colors.teal),
              title: Text('Transaksi Dibuat'),
              subtitle: Text(
                  'Status: Belum diverifikasi — selesaikan pembayaran di halaman Midtrans, lalu tekan "Selesai & Lihat Struk" untuk memeriksa status.'),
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
              onPressed: _processing ? null : _selesai,
              child: _processing
                  ? const Text('Memeriksa status pembayaran...')
                  : const Text('Selesai & Lihat Struk'),
            ),
          ],
        ],
      ),
    );
  }
}
