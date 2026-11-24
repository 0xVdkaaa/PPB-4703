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

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      harga: map['harga'] as int,
      deskripsi: map['deskripsi'] as String,
      gambar: map['gambar'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'harga': harga,
      'deskripsi': deskripsi,
      'gambar': gambar,
    };
  }
}

class CartItem {
  final Product product;
  final int qty;

  const CartItem({required this.product, required this.qty});
}
