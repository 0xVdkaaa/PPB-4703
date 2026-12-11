// Praktikum 14 (perbaikan): cek status pembayaran Midtrans yang
// sebenarnya — pengganti klaim LUNAS trust-based.
//
// Sebelum perbaikan ini aplikasi menandai pesanan LUNAS begitu Snap token
// dibuat, tanpa memverifikasi hasil bayar. Service ini memanggil endpoint
// midtrans_status.php di server, yang mengecek status langsung ke Midtrans
// Status API server-side (memakai Server Key — key tidak pernah masuk ke
// aplikasi). Dipanggil dari PaymentScreen._selesai() setelah pengguna
// kembali dari halaman pembayaran Snap dan menekan "Selesai & Lihat Struk".
//
// Makna transaction_status dari Midtrans:
//   "settlement" / "capture" -> benar-benar dibayar (boleh LUNAS + kurangi stok)
//   "pending"                -> belum dibayar (tampilkan "Menunggu Pembayaran")
//   "deny" / "expire" / "cancel" -> gagal / kedaluwarsa / dibatalkan
//
// Kegagalan apa pun (timeout, jaringan, respons tak terduga) TIDAK melempar
// exception dan TIDAK boleh memblokir struk — pemanggil melanjutkan dengan
// status "belum terverifikasi" (lihat PaymentScreen._selesai).
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Hasil cek status ke server.
///
/// [transactionStatus] berisi transaction_status dari Midtrans (mis.
/// "settlement", "pending"), atau null bila status tidak diketahui.
/// [endpointMissing] true bila server membalas 404 — artinya endpoint
/// midtrans_status.php belum di-upload ke server, sehingga pemanggil
/// boleh jatuh ke perilaku lama (LUNAS + kurangi stok, dengan catatan
/// status belum terverifikasi). False pada semua kegagalan lain.
class MidtransStatusResult {
  final String? transactionStatus;
  final bool endpointMissing;

  const MidtransStatusResult({
    required this.transactionStatus,
    required this.endpointMissing,
  });

  /// True hanya bila Midtrans memastikan pembayaran berhasil.
  bool get isPaid =>
      transactionStatus == 'settlement' || transactionStatus == 'capture';

  /// True bila Midtrans memastikan pembayaran belum selesai.
  bool get isPending => transactionStatus == 'pending';
}

class MidtransStatusService {
  // Alamat dasar API Velora, diisi lewat --dart-define=VELORA_API=...
  // (mekanisme yang sama seperti StockApiService dan RajaOngkirService).
  // Kosong = API belum dikonfigurasi -> tidak ada yang dicek.
  static const String baseUrl =
      String.fromEnvironment('VELORA_API', defaultValue: '');

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  Uri _statusUri(String orderId) {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final endpoint = trimmed.endsWith('/midtrans_status.php')
        ? trimmed
        : '$trimmed/midtrans_status.php';
    return Uri.parse('$endpoint?order_id=${Uri.encodeComponent(orderId)}');
  }

  /// Cek status transaksi [orderId] ke Midtrans (lewat server).
  /// Mengembalikan null pada jalur gagal apa pun (timeout, jaringan,
  /// respons tak terduga, API belum dikonfigurasi) — pemanggil harus
  /// melanjutkan normal (struk tetap tampil, status belum terverifikasi).
  /// Mengembalikan [MidtransStatusResult] bila server menjawab, termasuk
  /// saat server menjawab 404 (endpoint belum ada di server).
  Future<MidtransStatusResult?> checkStatus(String orderId) async {
    if (!isConfigured || orderId.trim().isEmpty) {
      return null;
    }
    try {
      final response = await http
          .get(_statusUri(orderId.trim()))
          .timeout(const Duration(seconds: 10));
      // Endpoint belum di-upload ke server: beri tahu pemanggil supaya
      // bisa jatuh ke perilaku lama (bukan sekadar "gagal").
      if (response.statusCode == 404) {
        return const MidtransStatusResult(
          transactionStatus: null,
          endpointMissing: true,
        );
      }
      if (response.statusCode != 200) {
        return null;
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        return null;
      }
      final status = (data['transaction_status'] as String?)?.trim();
      return MidtransStatusResult(
        transactionStatus:
            (status == null || status.isEmpty) ? null : status,
        endpointMissing: false,
      );
    } catch (_) {
      // Timeout / jaringan / respons tak terduga: jangan blokir struk.
      return null;
    }
  }
}
