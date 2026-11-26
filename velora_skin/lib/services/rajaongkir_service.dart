// Praktikum 13: Shipping Gateway RajaOngkir
// Jika API key tersedia (diisi lewat --dart-define=RAJAONGKIR_KEY=...),
// biaya ongkir diambil dari API RajaOngkir Starter
// (GET /province, GET /city, POST /cost).
// Jika belum ada API key, digunakan tarif simulasi lokal agar
// alur checkout tetap dapat berjalan & didokumentasikan.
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
  static const String apiKey =
      String.fromEnvironment('RAJAONGKIR_KEY', defaultValue: '');
  static const String _baseUrl = 'https://api.rajaongkir.com/starter';

  bool get hasApiKey => apiKey.isNotEmpty;

  /// Hitung ongkir dari kota asal (Semarang, id 399) ke kota tujuan.
  /// [destinationCityId] adalah id kota RajaOngkir; [weightGram] berat paket.
  Future<List<OngkirOption>> getCost({
    required String destinationCityId,
    required int weightGram,
    String courier = 'jne',
  }) async {
    if (!hasApiKey) {
      return simulasiCost(weightGram);
    }
    final response = await http.post(
      Uri.parse('$_baseUrl/cost'),
      headers: {'key': apiKey, 'content-type': 'application/x-www-form-urlencoded'},
      body: {
        'origin': '399', // Semarang
        'destination': destinationCityId,
        'weight': weightGram.toString(),
        'courier': courier,
      },
    );
    if (response.statusCode != 200) {
      return simulasiCost(weightGram);
    }
    final data = jsonDecode(response.body);
    final results = data['rajaongkir']['results'] as List;
    final options = <OngkirOption>[];
    for (final r in results) {
      final code = (r['code'] as String).toUpperCase();
      for (final cost in (r['costs'] as List)) {
        final first = (cost['cost'] as List).first;
        options.add(OngkirOption(
          code,
          cost['service'] as String,
          first['value'] as int,
          first['etd'] as String,
        ));
      }
    }
    return options;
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
