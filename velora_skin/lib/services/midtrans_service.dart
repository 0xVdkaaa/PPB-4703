// Praktikum 14: Payment Gateway Midtrans (mode Sandbox)
// Alur resmi Midtrans Snap:
// 1. Aplikasi meminta transaksi ke server merchant (backend PHP
//    velora_api/midtrans_charge.php) yang memegang SERVER KEY
//    (tidak boleh disimpan di aplikasi).
// 2. Server membalas snap token + redirect URL.
// 3. Aplikasi membuka halaman pembayaran Snap dengan token tersebut.
//
// Server key & client key dibaca dari environment server (.env),
// TIDAK dari aplikasi. Selama backend belum dikonfigurasi
// (MIDTRANS_BACKEND kosong), service ini mengembalikan token simulasi
// agar alur pembayaran (pilih metode -> bayar -> struk) tetap dapat
// didemonstrasikan.
import 'dart:convert';
import 'package:http/http.dart' as http;

class MidtransResult {
  final String orderId;
  final String snapToken;
  final bool simulasi;

  /// URL halaman pembayaran Snap (hanya mode nyata; null saat simulasi).
  final String? redirectUrl;

  const MidtransResult(this.orderId, this.snapToken, this.simulasi,
      {this.redirectUrl});
}

class MidtransService {
  // URL endpoint backend merchant. Diisi lewat
  // --dart-define=MIDTRANS_BACKEND=https://DOMAIN/velora_api/midtrans_charge.php
  // Boleh juga diisi alamat dasar API (mis. https://DOMAIN/velora_api) —
  // dalam hal itu '/midtrans_charge.php' ditambahkan otomatis.
  // Kosong = backend belum dikonfigurasi -> mode simulasi.
  static const String backendUrl =
      String.fromEnvironment('MIDTRANS_BACKEND', defaultValue: '');

  bool get hasBackend => backendUrl.trim().isNotEmpty;

  Uri _chargeUri() {
    final trimmed = backendUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final endpoint = trimmed.endsWith('.php')
        ? trimmed
        : '$trimmed/midtrans_charge.php';
    return Uri.parse(endpoint);
  }

  Future<MidtransResult> createTransaction({
    required int grossAmount,
    required String customerName,
    required String customerEmail,
    List<Map<String, dynamic>>? itemDetails,
  }) async {
    final orderId = 'VELORA-${DateTime.now().millisecondsSinceEpoch}';
    if (!hasBackend) {
      // Mode simulasi sandbox lokal
      await Future.delayed(const Duration(milliseconds: 600));
      return MidtransResult(orderId, 'SIMULASI-$orderId', true);
    }
    // Mode nyata: panggil backend merchant untuk membuat snap token.
    final response = await http
        .post(
          _chargeUri(),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'order_id': orderId,
            'gross_amount': grossAmount,
            'customer_name': customerName,
            'customer_email': customerEmail,
            if (itemDetails != null && itemDetails.isNotEmpty)
              'item_details': itemDetails,
          }),
        )
        .timeout(const Duration(seconds: 30));
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(
          (data['error'] ?? 'Gagal membuat transaksi Midtrans.').toString());
    }
    final snapToken = (data['snap_token'] ?? '').toString();
    if (snapToken.isEmpty) {
      throw Exception('Midtrans tidak mengembalikan snap token.');
    }
    return MidtransResult(
      (data['order_id'] ?? orderId).toString(),
      snapToken,
      false,
      redirectUrl: (data['redirect_url'] as String?)?.isNotEmpty == true
          ? data['redirect_url'] as String
          : null,
    );
  }
}
