import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../database/db_helper.dart';
import '../models/product.dart';
import '../utils/helpers.dart';
import 'auth_screen.dart';
import 'payment_screen.dart';
import 'update_user_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Product> _products = [];
  final Map<int, int> _cartQty = {};
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  bool _isLoading = true;

  static const List<String> _presetImages = [
    'assets/Skincare1.jpg',
    'assets/Skincare2.jpg',
    'assets/Skincare3.jpg',
    'assets/Skincare4.jpg',
    'assets/Skincare5.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final data = await DBHelper.instance.getProducts();
    if (!mounted) return;
    setState(() {
      _products = data;
      _isLoading = false;
    });
  }

  List<Product> get _filteredProducts {
    if (_searchQuery.isEmpty) return _products;
    return _products
        .where((p) => p.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  int get _totalJual {
    int total = 0;
    for (final prod in _products) {
      final id = prod.id;
      if (id != null) {
        total += prod.harga * (_cartQty[id] ?? 0);
      }
    }
    return total;
  }

  int get _totalItems {
    int count = 0;
    for (final qty in _cartQty.values) {
      count += qty;
    }
    return count;
  }

  void _tambahQty(Product prod, {bool showNotif = false}) {
    final id = prod.id;
    if (id == null) return;
    setState(() {
      _cartQty[id] = (_cartQty[id] ?? 0) + 1;
    });
    if (showNotif) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${prod.nama} ditambahkan ke keranjang'),
          duration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  void _kurangiQty(Product prod) {
    final id = prod.id;
    if (id == null) return;
    final current = _cartQty[id] ?? 0;
    if (current > 0) {
      setState(() {
        if (current == 1) {
          _cartQty.remove(id);
        } else {
          _cartQty[id] = current - 1;
        }
      });
    }
  }

  void _resetKeranjang() {
    setState(() {
      _cartQty.clear();
    });
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka aksi ini')),
      );
    }
  }

  void _showProductForm({Product? existingProduct}) {
    final isEdit = existingProduct != null;
    final namaCtrl = TextEditingController(text: existingProduct?.nama ?? '');
    final hargaCtrl = TextEditingController(
      text: existingProduct != null ? existingProduct.harga.toString() : '',
    );
    final descCtrl = TextEditingController(
      text: existingProduct?.deskripsi ?? '',
    );
    String selectedImage = existingProduct?.gambar ?? _presetImages.first;
    final customUrlCtrl = TextEditingController(
      text: _presetImages.contains(selectedImage) ? '' : selectedImage,
    );
    bool useCustomUrl = !_presetImages.contains(selectedImage);

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                isEdit ? 'Edit Produk' : 'Tambah Produk Baru',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 360,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: namaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Produk',
                          hintText: 'Contoh: Skintific 5X Ceramide',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: hargaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Harga (Rp)',
                          hintText: 'Contoh: 135000',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi Produk',
                          hintText: 'Tulis manfaat atau detail produk...',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Gambar Bawaan'),
                            selected: !useCustomUrl,
                            onSelected: (val) {
                              setDialogState(() {
                                useCustomUrl = false;
                                if (!_presetImages.contains(selectedImage)) {
                                  selectedImage = _presetImages.first;
                                }
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('URL Gambar'),
                            selected: useCustomUrl,
                            onSelected: (val) {
                              setDialogState(() => useCustomUrl = true);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (!useCustomUrl)
                        DropdownButtonFormField<String>(
                          value: _presetImages.contains(selectedImage)
                              ? selectedImage
                              : _presetImages.first,
                          decoration: const InputDecoration(
                            labelText: 'Pilih Foto Produk',
                          ),
                          items: _presetImages.asMap().entries.map((entry) {
                            return DropdownMenuItem(
                              value: entry.value,
                              child: Text('Foto Skincare ${entry.key + 1}'),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedImage = val);
                            }
                          },
                        )
                      else
                        TextField(
                          controller: customUrlCtrl,
                          decoration: const InputDecoration(
                            labelText: 'URL Gambar (https://...)',
                            hintText: 'https://example.com/foto.jpg',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final nama = namaCtrl.text.trim();
                    final harga = int.tryParse(hargaCtrl.text.trim()) ?? 0;
                    final desc = descCtrl.text.trim();
                    final gambar = useCustomUrl
                        ? customUrlCtrl.text.trim()
                        : selectedImage;

                    if (nama.isEmpty || harga <= 0 || desc.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Nama, harga (> 0), dan deskripsi wajib diisi!',
                          ),
                        ),
                      );
                      return;
                    }

                    final product = Product(
                      id: existingProduct?.id,
                      nama: nama,
                      harga: harga,
                      deskripsi: desc,
                      gambar: gambar.isEmpty ? _presetImages.first : gambar,
                    );

                    if (isEdit) {
                      await DBHelper.instance.updateProduct(product);
                    } else {
                      await DBHelper.instance.insertProduct(product);
                    }

                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    await _loadProducts();

                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEdit
                              ? 'Produk "$nama" berhasil diperbarui!'
                              : 'Produk "$nama" berhasil ditambahkan!',
                        ),
                        backgroundColor: const Color(0xFF0F766E),
                      ),
                    );
                  },
                  child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteProduct(Product prod) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Produk?'),
        content: Text(
          'Yakin mau menghapus "${prod.nama}" dari database SQLite?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              final id = prod.id;
              if (id != null) {
                await DBHelper.instance.deleteProduct(id);
                _cartQty.remove(id);
              }
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              await _loadProducts();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Produk "${prod.nama}" telah dihapus.')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showProductDetail(Product prod) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: SizedBox(
                height: 180,
                child: buildProductImage(prod.gambar),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prod.nama,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatRupiah(prod.harga),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F766E),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Deskripsi Produk',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prod.deskripsi,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _tambahQty(prod, showNotif: true);
            },
            child: const Text('+ Tambah ke Keranjang'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayed = _filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.spa_rounded, color: Color(0xFF0F766E)),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Velora Skin',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Katalog & Kasir Skincare',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'call') _launchURL('tel:081234567890');
              if (value == 'sms') _launchURL('sms:081234567890');
              if (value == 'maps') {
                _launchURL(
                  'https://www.google.com/maps/search/?api=1&query=udinus',
                );
              }
              if (value == 'update') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UpdateUserScreen(),
                  ),
                );
              }
              if (value == 'logout') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const AuthScreen()),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'call',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.phone_outlined, size: 20),
                  title: Text('Call Center'),
                ),
              ),
              PopupMenuItem(
                value: 'sms',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.sms_outlined, size: 20),
                  title: Text('SMS Center'),
                ),
              ),
              PopupMenuItem(
                value: 'maps',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.location_on_outlined, size: 20),
                  title: Text('Lokasi / Maps'),
                ),
              ),
              PopupMenuItem(
                value: 'update',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.manage_accounts_outlined, size: 20),
                  title: Text('Update User & Password'),
                ),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.logout,
                    size: 20,
                    color: Colors.redAccent,
                  ),
                  title: Text(
                    'Keluar',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Cari produk skincare...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : displayed.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 56,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Belum ada produk di database.'
                              : 'Produk "$_searchQuery" tidak ditemukan.',
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 90),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.60,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: displayed.length,
                    itemBuilder: (context, index) {
                      final prod = displayed[index];
                      final qty = prod.id != null
                          ? (_cartQty[prod.id!] ?? 0)
                          : 0;

                      return Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  InkWell(
                                    onTap: () =>
                                        _tambahQty(prod, showNotif: true),
                                    child: buildProductImage(prod.gambar),
                                  ),
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: Row(
                                      children: [
                                        _MiniActionButton(
                                          icon: Icons.edit_rounded,
                                          color: const Color(0xFF0F766E),
                                          tooltip: 'Edit Produk',
                                          onTap: () => _showProductForm(
                                            existingProduct: prod,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        _MiniActionButton(
                                          icon: Icons.delete_rounded,
                                          color: Colors.redAccent,
                                          tooltip: 'Hapus Produk',
                                          onTap: () =>
                                              _confirmDeleteProduct(prod),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                              child: Column(
                                children: [
                                  InkWell(
                                    onTap: () => _showProductDetail(prod),
                                    child: Text(
                                      prod.nama,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E293B),
                                        decoration: TextDecoration.underline,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    formatRupiah(prod.harga),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF0F766E),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                          color: Colors.redAccent,
                                          size: 24,
                                        ),
                                        onPressed: () => _kurangiQty(prod),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Text(
                                          '$qty',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        icon: const Icon(
                                          Icons.add_circle,
                                          color: Color(0xFF0F766E),
                                          size: 24,
                                        ),
                                        onPressed: () => _tambahQty(prod),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductForm(),
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Produk'),
      ),
      bottomNavigationBar: SafeArea(
        child: InkWell(
          onTap: () {
            if (_totalJual > 0) {
              final keranjang = _products
                  .where((p) => p.id != null && (_cartQty[p.id!] ?? 0) > 0)
                  .map((p) => CartItem(product: p, qty: _cartQty[p.id!]!))
                  .toList();

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentScreen(
                    totalBayar: _totalJual,
                    keranjang: keranjang,
                  ),
                ),
              ).then((value) {
                if (value == true) {
                  _resetKeranjang();
                }
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Keranjang masih kosong! Ketuk produk dulu.'),
                ),
              );
            }
          },
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            color: const Color(0xFF0F766E),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Jual ($_totalItems item)',
                      style: const TextStyle(
                        color: Color(0xCCFFFFFF),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      formatRupiah(_totalJual),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Bayar',
                        style: TextStyle(
                          color: Color(0xFF0F766E),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: Color(0xFF0F766E),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _MiniActionButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xEBFFFFFF),
        shape: const CircleBorder(),
        elevation: 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 16, color: color),
          ),
        ),
      ),
    );
  }
}
