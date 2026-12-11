// Dashboard (Praktikum 7 Tugas 2, dimodifikasi Praktikum 9 & 11):
// - Daftar produk dibaca dari database SQLite atau REST API MySQL
// - Ketuk nama produk -> deskripsi produk
// - Ketuk gambar produk -> produk masuk keranjang, Total Jual bertambah
// - Ketuk Total Penjualan -> form pembayaran (checkout)
// - Menu pojok kanan atas: Call Center, SMS Center, Lokasi/Maps,
//   Update User & Password, Riwayat Pesanan, Logout —
//   plus Kelola Produk yang hanya tampil untuk role admin.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/product_repository.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/product_api_service.dart';
import '../utils/format.dart';
import 'auth_screen.dart';
import 'checkout_screen.dart';
import 'manage_products_screen.dart';
import 'order_history_screen.dart';
import 'product_detail_screen.dart';
import 'update_user_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ProductRepository _repository = createProductRepository();
  final ProductApiService _api = ProductApiService();
  final Cart _cart = Cart.instance;
  List<Product> _products = [];
  String _keyword = '';
  bool _loading = true;
  String _sourceLabel = 'SQLite';
  // Hanya admin yang boleh Kelola Produk (role dari AuthService).
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    AuthService().isAdmin().then((v) {
      if (mounted) setState(() => _isAdmin = v);
    });
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      if (_api.isConfigured) {
        // Praktikum 11: produk dari REST API MySQL
        _products = await _api.fetchProducts();
        _sourceLabel = 'REST API MySQL';
      } else {
        // Praktikum 9: produk dari SQLite
        _products = await _repository.getAll();
        _sourceLabel = 'SQLite';
      }
    } catch (e) {
      debugPrint('Error load REST API: $e');
      _products = await _repository.getAll();
      _sourceLabel = 'SQLite';
    }
    if (mounted) setState(() => _loading = false);
  }

  List<Product> get _filtered => _products
      .where((p) => p.nama.toLowerCase().contains(_keyword.toLowerCase()))
      .toList();

  Future<void> _launch(Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat membuka: $uri')),
        );
      }
    } catch (e) {
      debugPrint('Gagal membuka $uri: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Aplikasi pendukung tidak ditemukan untuk $uri')),
        );
      }
    }
  }

  void _onMenuSelected(String value) async {
    switch (value) {
      case 'call':
        _launch(Uri(scheme: 'tel', path: '+6281234567890'));
        break;
      case 'sms':
        _launch(Uri(scheme: 'sms', path: '+6281234567890'));
        break;
      case 'maps':
        _launch(Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=UDINUS+Semarang'));
        break;
      case 'update_user':
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const UpdateUserScreen()),
        );
        break;
      case 'kelola':
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ManageProductsScreen()),
        );
        _loadProducts();
        break;
      case 'riwayat':
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
        );
        break;
      case 'logout':
        await AuthService().logout();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthScreen()),
        );
        break;
    }
  }

  void _addToCart(Product product) {
    setState(() => _cart.add(product));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.nama} ditambahkan ke penjualan'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _openCheckout() {
    if (_cart.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
    ).then((_) => setState(() {}));
  }

  Widget _fallbackBox(Product p, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF5EEAD4)],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          p.nama.isNotEmpty ? p.nama[0] : 'V',
          style: TextStyle(
              color: Colors.white,
              fontSize: size / 2,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _productImage(Product p, {double size = 56}) {
    final path = p.gambar.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: path.startsWith('http')
          ? Image.network(
              path,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallbackBox(p, size),
            )
          : Image.asset(
              path,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallbackBox(p, size),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Velora Skin'),
        actions: [
          Center(
            child: ActionChip(
              label: Text(_sourceLabel, style: const TextStyle(fontSize: 11)),
              visualDensity: VisualDensity.compact,
              onPressed: _loadProducts,
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: _onMenuSelected,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'call', child: Text('Call Center')),
              const PopupMenuItem(value: 'sms', child: Text('SMS Center')),
              const PopupMenuItem(
                  value: 'maps', child: Text('Lokasi / Maps')),
              const PopupMenuItem(
                  value: 'update_user',
                  child: Text('Update User & Password')),
              const PopupMenuItem(
                  value: 'riwayat', child: Text('Riwayat Pesanan')),
              // Kelola Produk hanya untuk admin.
              if (_isAdmin)
                const PopupMenuItem(
                    value: 'kelola', child: Text('Kelola Produk')),
              const PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _keyword = v),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadProducts,
                    child: _filtered.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 120),
                              Center(child: Text('Tidak ada produk')),
                            ],
                          )
                        : ListView.builder(
                            itemCount: _filtered.length,
                            itemBuilder: (context, index) {
                              final p = _filtered[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                child: ListTile(
                                  // Ketuk gambar -> tambah ke penjualan
                                  leading: GestureDetector(
                                    onTap: () => _addToCart(p),
                                    child: _productImage(p),
                                  ),
                                  // Ketuk nama -> deskripsi produk
                                  title: GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ProductDetailScreen(product: p),
                                        ),
                                      ).then((_) => setState(() {}));
                                    },
                                    child: Text(
                                      p.nama,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  subtitle: Text(formatRupiah(p.harga)),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.add_shopping_cart,
                                        color: Color(0xFF0F766E)),
                                    onPressed: () => _addToCart(p),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
          // Bar Total Penjualan (ketuk -> checkout/pembayaran)
          InkWell(
            onTap: _openCheckout,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: const Color(0xFF0F766E),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Penjualan (${_cart.totalItems} item)',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formatRupiah(_cart.totalHarga),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
