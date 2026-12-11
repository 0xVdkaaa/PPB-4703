// Praktikum 13: Shipping Gateway RajaOngkir (perbaikan Fase 2)
// API key RajaOngkir TIDAK ADA di aplikasi — key hanya disimpan di server
// (env var RAJAONGKIR_KEY / ongkir_config.php) dan dipakai oleh endpoint
// proxy velora_api/ongkir.php. Aplikasi memanggil proxy itu, bukan
// RajaOngkir langsung.
//
// Alasan perbaikan (terverifikasi live 11 Des 2026): versi lama memanggil
// endpoint LEGACY api.rajaongkir.com/starter/cost langsung dari browser
// dengan key baru dari Komerce, tanpa try/catch dan tanpa timeout —
// panggilan itu tidak pernah kembali, sehingga tombol "Cek Ongkir"
// menggantung selamanya (spinner tidak selesai, tanpa opsi, tanpa error).
// Versi ini: proxy server-side + timeout 10 detik + try/catch di semua
// jalur gagal. Bila proxy tidak bisa dihubungi / gagal, dipakai tarif
// simulasi lokal agar alur checkout tetap dapat berjalan.
import 'dart:convert';
import 'package:http/http.dart' as http;

class OngkirOption {
  final String kurir;
  final String layanan;
  final int biaya;
  final String estimasi;
  const OngkirOption(this.kurir, this.layanan, this.biaya, this.estimasi);
}

class RajaOngkirService {
  // Alamat dasar API Velora, diisi lewat --dart-define=VELORA_API=...
  // (mekanisme yang sama seperti ProductApiService). Endpoint proxy
  // ongkir.php ditambahkan otomatis bila yang diisi alamat dasar.
  // Kosong = proxy belum dikonfigurasi -> langsung pakai tarif simulasi.
  static const String baseUrl =
      String.fromEnvironment('VELORA_API', defaultValue: '');

  bool get hasProxy => baseUrl.trim().isNotEmpty;

  Uri _ongkirUri() {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final endpoint = trimmed.endsWith('/ongkir.php')
        ? trimmed
        : '$trimmed/ongkir.php';
    return Uri.parse(endpoint);
  }

  /// Hitung ongkir dari kota asal (Semarang) ke kota tujuan.
  /// [destinationName] adalah nama kota tujuan (mis. "Jakarta Pusat");
  /// proxy di server yang menerjemahkannya ke ID sub-district Komerce.
  /// [weightGram] berat paket. [courier] opsional (mis. "jne:jnt");
  /// kosong = pakai default proxy ("jne:jnt:sicepat").
  /// SEMUA jalur gagal mengembalikan [simulasiCost] — checkout tidak
  /// boleh menggantung.
  Future<List<OngkirOption>> getCost({
    required String destinationName,
    required int weightGram,
    String courier = '',
  }) async {
    if (!hasProxy) {
      return simulasiCost(weightGram);
    }
    try {
      final response = await http
          .post(
            _ongkirUri(),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'destination': destinationName,
              'weight': weightGram,
              if (courier.trim().isNotEmpty) 'courier': courier.trim(),
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        return simulasiCost(weightGram);
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true || data['options'] is! List) {
        return simulasiCost(weightGram);
      }
      final options = <OngkirOption>[];
      for (final o in (data['options'] as List)) {
        if (o is! Map) {
          continue;
        }
        final biaya = o['biaya'];
        final kurir = (o['kurir'] ?? '').toString().trim();
        final layanan = (o['layanan'] ?? '').toString().trim();
        if (kurir.isEmpty || layanan.isEmpty || biaya is! num) {
          continue;
        }
        options.add(OngkirOption(
          kurir,
          layanan,
          biaya.toInt(),
          (o['estimasi'] ?? '').toString(),
        ));
      }
      if (options.isEmpty) {
        return simulasiCost(weightGram);
      }
      return options;
    } catch (_) {
      // Jalur gagal apa pun (timeout, jaringan, respons tak terduga):
      // checkout tidak boleh menggantung — pakai tarif simulasi.
      return simulasiCost(weightGram);
    }
  }

  /// Tarif simulasi (dipakai bila API key belum diisi):
  /// dihitung per kg, dibulatkan ke atas.
  List<OngkirOption> simulasiCost(int weightGram) {
    final kg = (weightGram / 1000).ceil();
    return [
      OngkirOption('JNE', 'REG (Simulasi)', 10000 * kg, '2-3 hari'),
      OngkirOption('JNE', 'YES (Simulasi)', 20000 * kg, '1 hari'),
      OngkirOption('J&T', 'EZ (Simulasi)', 9000 * kg, '2-4 hari'),
      OngkirOption('SiCepat', 'BEST (Simulasi)', 15000 * kg, '1-2 hari'),
    ];
  }
}
