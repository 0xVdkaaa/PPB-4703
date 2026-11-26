// Praktikum 14: Payment Gateway Midtrans (mode Sandbox)
// Alur resmi Midtrans Snap:
// 1. Aplikasi meminta transaksi ke server merchant (backend Next.js/PHP)
//    yang memegang SERVER KEY (tidak boleh disimpan di aplikasi).
// 2. Server membalas snap token.
// 3. Aplikasi membuka halaman pembayaran Snap dengan token tersebut.
//
// Server key & client key dibaca dari environment server (.env),
// TIDAK dari aplikasi. Selama backend sandbox belum dijalankan,
// service ini mengembalikan token simulasi agar alur pembayaran
// (pilih metode -> bayar -> struk) tetap dapat didemonstrasikan.

class MidtransResult {
  final String orderId;
  final String snapToken;
  final bool simulasi;
  const MidtransResult(this.orderId, this.snapToken, this.simulasi);
}

class MidtransService {
  // Kosong = backend sandbox belum dikonfigurasi
  static const String backendUrl =
      String.fromEnvironment('MIDTRANS_BACKEND', defaultValue: '');

  Future<MidtransResult> createTransaction({
    required int grossAmount,
    required String customerName,
    required String customerEmail,
  }) async {
    final orderId = 'VELORA-${DateTime.now().millisecondsSinceEpoch}';
    if (backendUrl.isEmpty) {
      // Mode simulasi sandbox lokal
      await Future.delayed(const Duration(milliseconds: 600));
      return MidtransResult(orderId, 'SIMULASI-$orderId', true);
    }
    // Mode nyata: panggil backend merchant untuk membuat snap token.
    // (diimplementasikan saat backend Next.js Midtrans dijalankan)
    throw UnimplementedError(
        'Backend Midtrans belum dijalankan: $backendUrl');
  }
}
