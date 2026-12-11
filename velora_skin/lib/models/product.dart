// Model produk Velora Skin (dipakai database SQLite & repository)
// stok: jumlah tersedia. Nilai 0 berarti stok tidak diketahui / tidak
// dilacak (mis. produk lama sebelum migrasi); pembelian mengurangi stok.
class Product {
  final int? id;
  final String nama;
  final int harga;
  final String deskripsi;
  final String gambar;
  final int stok;

  const Product({
    this.id,
    required this.nama,
    required this.harga,
    required this.deskripsi,
    required this.gambar,
    this.stok = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'harga': harga,
      'deskripsi': deskripsi,
      'gambar': gambar,
      'stok': stok,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      harga: map['harga'] as int,
      deskripsi: map['deskripsi'] as String,
      gambar: map['gambar'] as String,
      stok: (map['stok'] as int?) ?? 0,
    );
  }

  Product copyWith({
    int? id,
    String? nama,
    int? harga,
    String? deskripsi,
    String? gambar,
    int? stok,
  }) {
    return Product(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      deskripsi: deskripsi ?? this.deskripsi,
      gambar: gambar ?? this.gambar,
      stok: stok ?? this.stok,
    );
  }
}
