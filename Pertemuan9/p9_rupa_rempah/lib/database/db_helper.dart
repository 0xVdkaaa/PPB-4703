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

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL,
        deskripsi TEXT NOT NULL,
        gambar TEXT NOT NULL
      )
    ''');

    final List<Product> initialProducts = [
      const Product(
        nama: 'COSRX Set',
        harga: 150000,
        deskripsi:
            'Satu set perawatan wajah COSRX Low pH Good Morning untuk membersihkan kulit secara lembut.',
        gambar: 'assets/Skincare1.jpg',
      ),
      const Product(
        nama: 'Lacoco Serum',
        harga: 250000,
        deskripsi:
            'Lacoco En Nature Bust Fit Concentrate Serum untuk perawatan intensif dan menjaga elastisitas kulit.',
        gambar: 'assets/Skincare2.jpg',
      ),
      const Product(
        nama: 'Tonskin Set',
        harga: 180000,
        deskripsi:
            'Paket lengkap Tonskin Brightening diformulasikan untuk membantu mencerahkan warna kulit merata.',
        gambar: 'assets/Skincare3.jpg',
      ),
      const Product(
        nama: 'Y.O.U Hydra',
        harga: 200000,
        deskripsi:
            'Rangkaian skincare Y.O.U HydraRescue Series dengan 9D Hyaluronic Acid untuk hidrasi maksimal.',
        gambar: 'assets/Skincare4.jpg',
      ),
      const Product(
        nama: 'Aqua+ Series',
        harga: 125000,
        deskripsi:
            'Aqua+ Series HYA 8D PLUS Revitalizing Skindrops untuk menjaga kelembapan kulit sepanjang hari.',
        gambar: 'assets/Skincare5.jpg',
      ),
    ];

    for (final product in initialProducts) {
      await db.insert('products', product.toMap());
    }
  }

  Future<List<Product>> getProducts() async {
    final db = await instance.database;
    final rows = await db.query('products', orderBy: 'id DESC');
    return rows.map((row) => Product.fromMap(row)).toList();
  }

  Future<int> insertProduct(Product product) async {
    final db = await instance.database;
    return await db.insert('products', product.toMap());
  }

  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
