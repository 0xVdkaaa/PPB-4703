// Kelola Produk: CRUD produk ke SQLite / REST API (Praktikum 9 & 11)
// Tambah, ubah, dan hapus produk; dashboard langsung membaca ulang data.
import 'package:flutter/material.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../services/product_api_service.dart';
import '../utils/format.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final ProductRepository _repository = createProductRepository();
  final ProductApiService _api = ProductApiService();
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _repository.getAll();
    // Stok yang ditampilkan harus stok server MySQL (bukan stok lokal):
    // pembelian mengurangi stok di server via api_stok.php, jadi tempel
    // stok dari API ke produk yang id-nya cocok. CRUD (tambah/ubah/hapus)
    // tetap lokal seperti sebelumnya; produk yang tidak ada di server
    // memakai stok lokalnya. Bila API gagal dimuat, tampilkan data lokal
    // apa adanya.
    try {
      if (_api.isConfigured) {
        final server = await _api.fetchProducts();
        final stokServer = <int, int>{
          for (final p in server)
            if (p.id != null) p.id!: p.stok,
        };
        final merged = data
            .map((p) => p.id != null && stokServer.containsKey(p.id)
                ? p.copyWith(stok: stokServer[p.id])
                : p)
            .toList();
        if (mounted) setState(() => _products = merged);
        return;
      }
    } catch (_) {
      // API tidak bisa dimuat: lanjut ke data lokal di bawah.
    }
    if (mounted) setState(() => _products = data);
  }

  Future<void> _openForm({Product? product}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(product: product),
      ),
    );
    if (result == true) _load();
  }

  Future<void> _delete(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Information'),
        content: Text('Yakin ingin menghapus data ${product.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );
    if (confirm == true && product.id != null) {
      await _repository.delete(product.id!);
      _load();
    }
  }

  Widget _buildProductImage(String path) {
    final cleanPath = path.trim();
    if (cleanPath.isEmpty) {
      return const CircleAvatar(child: Icon(Icons.spa));
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: cleanPath.startsWith('http')
          ? Image.network(
              cleanPath,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const CircleAvatar(child: Icon(Icons.spa)),
            )
          : Image.asset(
              cleanPath,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const CircleAvatar(child: Icon(Icons.spa)),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Produk')),
      body: ListView.builder(
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final p = _products[index];
          return ListTile(
            leading: _buildProductImage(p.gambar),
            title: Text(p.nama),
            subtitle: Text('${formatRupiah(p.harga)} • Stok: ${p.stok}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _openForm(product: p),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _delete(p),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final ProductRepository _repository = createProductRepository();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _hargaCtrl;
  late final TextEditingController _deskripsiCtrl;
  late final TextEditingController _gambarCtrl;
  late final TextEditingController _stokCtrl;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.product?.nama ?? '');
    _hargaCtrl =
        TextEditingController(text: widget.product?.harga.toString() ?? '');
    _deskripsiCtrl =
        TextEditingController(text: widget.product?.deskripsi ?? '');
    _gambarCtrl = TextEditingController(
        text: widget.product?.gambar ?? 'assets/Skincare1.jpg');
    _stokCtrl =
        TextEditingController(text: widget.product?.stok.toString() ?? '20');
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hargaCtrl.dispose();
    _deskripsiCtrl.dispose();
    _gambarCtrl.dispose();
    _stokCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final product = Product(
      id: widget.product?.id,
      nama: _namaCtrl.text.trim(),
      harga: int.tryParse(_hargaCtrl.text) ?? 0,
      deskripsi: _deskripsiCtrl.text.trim(),
      gambar: _gambarCtrl.text.trim(),
      stok: int.tryParse(_stokCtrl.text) ?? 0,
    );
    if (widget.product == null) {
      await _repository.insert(product);
    } else {
      await _repository.update(product);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Produk' : 'Tambah Produk')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _namaCtrl,
            decoration: const InputDecoration(labelText: 'Nama Produk'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _hargaCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Harga (Rp)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _stokCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Stok'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _deskripsiCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Deskripsi'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _gambarCtrl,
            decoration: const InputDecoration(labelText: 'Path Gambar'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _save,
            child: Text(isEdit ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }
}
