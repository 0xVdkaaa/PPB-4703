// Detail produk: tampil saat nama produk diketuk di dashboard
import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../utils/format.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.nama)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              product.gambar,
              height: 240,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F766E), Color(0xFF5EEAD4)],
                  ),
                ),
                child: Center(
                  child: Text(
                    product.nama.isNotEmpty ? product.nama[0] : 'V',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 96,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            product.nama,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            formatRupiah(product.harga),
            style: const TextStyle(
                fontSize: 20,
                color: Color(0xFF0F766E),
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Deskripsi Produk',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(product.deskripsi, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Cart.instance.add(product);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content:
                        Text('${product.nama} ditambahkan ke penjualan')),
              );
              Navigator.pop(context);
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Tambah ke Penjualan'),
          ),
        ],
      ),
    );
  }
}
