// Database SQLite untuk produk (Praktikum 8 & 9)
// CRUD: insert, read, update, delete produk
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('velora_skin.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Migrasi v1 -> v2: tambah kolom stok (default 20 untuk produk lama).
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
          'ALTER TABLE products ADD COLUMN stok INTEGER NOT NULL DEFAULT 20');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL,
        deskripsi TEXT NOT NULL,
        gambar TEXT NOT NULL,
        stok INTEGER NOT NULL DEFAULT 20
      )
    ''');

    // Data awal produk
    for (final product in seedProducts) {
      await db.insert('products', product.toMap());
    }
  }

  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert('products', product.toMap());
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final result = await db.query('products', orderBy: 'id ASC');
    return result.map((e) => Product.fromMap(e)).toList();
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  /// Kurangi stok produk sebanyak [qty] (tidak sampai di bawah 0).
  /// Dipakai setelah pembayaran berhasil.
  Future<void> decrementStock(int id, int qty) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE products SET stok = MAX(0, stok - ?) WHERE id = ?',
      [qty, id],
    );
  }

  static const List<Product> seedProducts = [
    Product(
      nama: 'COSRX Set',
      harga: 150000,
      deskripsi:
          'Satu set perawatan wajah COSRX Low pH Good Morning untuk membersihkan kulit secara lembut.',
      gambar: 'assets/Skincare1.jpg',
      stok: 20,
    ),
    Product(
      nama: 'Lacoco Serum',
      harga: 250000,
      deskripsi:
          'Lacoco En Nature Bust Fit Concentrate Serum untuk perawatan intensif dan menjaga elastisitas kulit.',
      gambar: 'assets/Skincare2.jpg',
      stok: 15,
    ),
    Product(
      nama: 'Tonskin Set',
      harga: 180000,
      deskripsi:
          'Paket lengkap Tonskin Brightening diformulasikan untuk membantu mencerahkan warna kulit merata.',
      gambar: 'assets/Skincare3.jpg',
      stok: 12,
    ),
    Product(
      nama: 'Y.O.U Hydra',
      harga: 200000,
      deskripsi:
          'Y.O.U Hydra moisturizer untuk hidrasi maksimal kulit kering dan sensitif sepanjang hari.',
      gambar: 'assets/Skincare4.jpg',
      stok: 18,
    ),
    Product(
      nama: 'Velora Glow Cream',
      harga: 175000,
      deskripsi:
          'Krim pencerah Velora dengan niacinamide untuk kulit tampak lebih cerah dan sehat.',
      gambar: 'assets/Skincare5.jpg',
      stok: 25,
    ),
  ];
}
