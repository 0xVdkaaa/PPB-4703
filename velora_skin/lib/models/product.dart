// Model produk Velora Skin (dipakai database SQLite & repository)
class Product {
  final int? id;
  final String nama;
  final int harga;
  final String deskripsi;
  final String gambar;

  const Product({
    this.id,
    required this.nama,
    required this.harga,
    required this.deskripsi,
    required this.gambar,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'harga': harga,
      'deskripsi': deskripsi,
      'gambar': gambar,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      harga: map['harga'] as int,
      deskripsi: map['deskripsi'] as String,
      gambar: map['gambar'] as String,
    );
  }

  Product copyWith({
    int? id,
    String? nama,
    int? harga,
    String? deskripsi,
    String? gambar,
  }) {
    return Product(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      deskripsi: deskripsi ?? this.deskripsi,
      gambar: gambar ?? this.gambar,
    );
  }
}
