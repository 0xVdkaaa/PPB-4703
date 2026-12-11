// Repository produk: SQLite untuk Android/desktop (Praktikum 9),
// in-memory untuk Web (sqflite tidak berjalan di browser).
// Keduanya memakai data seed & perilaku CRUD yang sama.
import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getAll();
  Future<void> insert(Product product);
  Future<void> update(Product product);
  Future<void> delete(int id);

  /// Kurangi stok produk sebanyak [qty] setelah pembelian berhasil.
  Future<void> decrementStock(int id, int qty);
}

class SqliteProductRepository implements ProductRepository {
  final DBHelper _db = DBHelper.instance;

  @override
  Future<List<Product>> getAll() => _db.getAllProducts();

  @override
  Future<void> insert(Product product) async =>
      _db.insertProduct(product);

  @override
  Future<void> update(Product product) async =>
      _db.updateProduct(product);

  @override
  Future<void> delete(int id) async => _db.deleteProduct(id);

  @override
  Future<void> decrementStock(int id, int qty) async =>
      _db.decrementStock(id, qty);
}

class MemoryProductRepository implements ProductRepository {
  final List<Product> _items = [];
  int _nextId = 1;

  MemoryProductRepository() {
    for (final p in DBHelper.seedProducts) {
      _items.add(p.copyWith(id: _nextId++));
    }
  }

  @override
  Future<List<Product>> getAll() async => List.unmodifiable(_items);

  @override
  Future<void> insert(Product product) async {
    _items.add(product.copyWith(id: _nextId++));
  }

  @override
  Future<void> update(Product product) async {
    final idx = _items.indexWhere((e) => e.id == product.id);
    if (idx >= 0) _items[idx] = product;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> decrementStock(int id, int qty) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      final p = _items[idx];
      final next = p.stok - qty;
      _items[idx] = p.copyWith(stok: next < 0 ? 0 : next);
    }
  }
}

ProductRepository createProductRepository() {
  if (kIsWeb) return MemoryProductRepository();
  return SqliteProductRepository();
}
