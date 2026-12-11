// Riwayat pesanan: pesanan yang sudah dibayar disimpan lokal
// (SharedPreferences, lewat OrderHistoryService) agar struk tidak hilang
// setelah layar struk ditutup. Model ini hanya data — tanpa logika UI.
class OrderItemRecord {
  final String nama;
  final int harga;
  final int qty;

  const OrderItemRecord({
    required this.nama,
    required this.harga,
    required this.qty,
  });

  int get subtotal => harga * qty;

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'harga': harga,
        'qty': qty,
      };

  factory OrderItemRecord.fromJson(Map<String, dynamic> json) {
    return OrderItemRecord(
      nama: (json['nama'] ?? '').toString(),
      harga: (json['harga'] as num?)?.toInt() ?? 0,
      qty: (json['qty'] as num?)?.toInt() ?? 0,
    );
  }
}

class OrderRecord {
  final String orderId;
  final String tanggal; // ISO 8601
  final String namaPenerima;
  final String alamat;
  final String kota;
  final List<OrderItemRecord> items;
  final int subtotal;
  final int ongkir;
  final int totalBayar;
  final String metode;
  /// Status pembayaran terverifikasi saat pesanan disimpan (mis.
  /// "LUNAS", "Menunggu Pembayaran", "Belum terverifikasi — cek di
  /// halaman Midtrans"). Riwayat lama tanpa field ini dianggap "LUNAS"
  /// (perilaku lama sebelum status dicek ke Midtrans).
  final String statusPembayaran;

  const OrderRecord({
    required this.orderId,
    required this.tanggal,
    required this.namaPenerima,
    required this.alamat,
    required this.kota,
    required this.items,
    required this.subtotal,
    required this.ongkir,
    required this.totalBayar,
    required this.metode,
    this.statusPembayaran = 'LUNAS',
  });

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'tanggal': tanggal,
        'namaPenerima': namaPenerima,
        'alamat': alamat,
        'kota': kota,
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'ongkir': ongkir,
        'totalBayar': totalBayar,
        'metode': metode,
        'statusPembayaran': statusPembayaran,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ?? [];
    return OrderRecord(
      orderId: (json['orderId'] ?? '-').toString(),
      tanggal: (json['tanggal'] ?? '').toString(),
      namaPenerima: (json['namaPenerima'] ?? '').toString(),
      alamat: (json['alamat'] ?? '').toString(),
      kota: (json['kota'] ?? '').toString(),
      items: rawItems
          .map((e) =>
              OrderItemRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
      ongkir: (json['ongkir'] as num?)?.toInt() ?? 0,
      totalBayar: (json['totalBayar'] as num?)?.toInt() ?? 0,
      metode: (json['metode'] ?? '').toString(),
      statusPembayaran: (json['statusPembayaran'] ?? 'LUNAS').toString(),
    );
  }
}
