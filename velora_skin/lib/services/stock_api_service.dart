// Praktikum 11 (perbaikan Fase 2): kurangi stok di MySQL setelah
// pembelian berhasil.
//
// Sebelum perbaikan ini stok hanya berkurang di salinan lokal aplikasi
// (SQLite/memory), sehingga Kelola Produk admin tetap menampilkan stok
// lama setelah pembelian — terverifikasi live 11 Des 2026: pembelian
// 1x COSRX Set (LUNAS) meninggalkan Stok: 20 di server (seharusnya 19).
// Service ini memanggil endpoint api_stok.php di server, di titik yang
// sama dengan pengurangan stok lokal (PaymentScreen._selesai).
//
// Kegagalan apa pun (timeout, jaringan, respons tak terduga) TIDAK
// melempar exception dan TIDAK boleh memblokir struk — pemanggil
// melanjutkan normal dengan stok lokal saja, seperti sebelum perbaikan.
import 'dart:convert';
import 'package:http/http.dart' as http;

class StockApiService {
  // Alamat dasar API Velora, diisi lewat --dart-define=VELORA_API=...
  // (mekanisme yang sama seperti ProductApiService dan RajaOngkirService).
  // Kosong = API belum dikonfigurasi -> tidak ada yang disinkronkan.
  static const String baseUrl =
      String.fromEnvironment('VELORA_API', defaultValue: '');

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  Uri _stokUri() {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final endpoint = trimmed.endsWith('/api_stok.php')
        ? trimmed
        : '$trimmed/api_stok.php';
    return Uri.parse(endpoint);
  }

  /// Kurangi stok produk [id] sebanyak [jumlah] di server MySQL.
  /// Mengembalikan true bila server mengonfirmasi pengurangan.
  /// Mengembalikan false pada jalur gagal apa pun — pemanggil harus
  /// melanjutkan normal (struk tetap tampil).
  Future<bool> decrementStock(int id, int jumlah) async {
    if (!isConfigured || id <= 0 || jumlah <= 0) {
      return false;
    }
    try {
      final response = await http
          .post(
            _stokUri(),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'id': id, 'jumlah': jumlah}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        return false;
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['success'] == true;
    } catch (_) {
      // Timeout / jaringan / respons tak terduga: jangan blokir struk.
      return false;
    }
  }
}
