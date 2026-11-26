// Praktikum 11: REST API - daftar produk dibaca dari MySQL
// melalui web service PHP (api_produk.php) sehingga daftar produk
// dinamis mengikuti data di server (tambah/update/hapus di admin web).
// Dipakai sebagai sumber data alternatif selain SQLite (Praktikum 9).
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductApiService {
  // Alamat server API, diisi lewat --dart-define=VELORA_API=http://localhost:8078
  static const String baseUrl =
      String.fromEnvironment('VELORA_API', defaultValue: '');

  bool get isConfigured => baseUrl.isNotEmpty;

  Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse('$baseUrl/api_produk.php'));
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat produk dari API: ${response.statusCode}');
    }
    final List data = jsonDecode(response.body);
    return data
        .map((e) => Product(
              id: int.tryParse(e['id'].toString()),
              nama: e['nmbrg'].toString(),
              harga: int.tryParse(e['hrgjual'].toString()) ?? 0,
              deskripsi: (e['deskripsi'] ?? '').toString(),
              gambar: (e['gambar'] ?? 'assets/Skincare1.jpg').toString(),
            ))
        .toList();
  }
}
