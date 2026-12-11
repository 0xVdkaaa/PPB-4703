// Checkout (Praktikum 9: form pembayaran; Praktikum 13: ongkir
// RajaOngkir digabungkan ke checkout sehingga total pembayaran
// sudah termasuk biaya ongkir ke pelanggan)
import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/rajaongkir_service.dart';
import '../utils/format.dart';
import 'payment_screen.dart';

class KotaTujuan {
  final String nama;
  // ID kota legacy RajaOngkir (starter) — tidak lagi dipakai; proxy
  // ongkir.php menerjemahkan nama kota ke ID sub-district Komerce.
  // Disimpan agar daftar 6 kota tetap utuh seperti sebelumnya.
  final String rajaOngkirId;
  const KotaTujuan(this.nama, this.rajaOngkirId);
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final Cart _cart = Cart.instance;
  final RajaOngkirService _ongkir = RajaOngkirService();
  final _namaCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();

  static const List<KotaTujuan> _kota = [
    KotaTujuan('Semarang', '399'),
    KotaTujuan('Jakarta Pusat', '152'),
    KotaTujuan('Bandung', '23'),
    KotaTujuan('Surabaya', '444'),
    KotaTujuan('Yogyakarta', '501'),
    KotaTujuan('Denpasar', '114'),
  ];
  KotaTujuan _selectedKota = _kota[0];

  List<OngkirOption> _options = [];
  OngkirOption? _selectedOngkir;
  bool _loadingOngkir = false;

  // Asumsi berat 200 gram per produk
  int get _beratGram => _cart.totalItems * 200;
  int get _totalBayar => _cart.totalHarga + (_selectedOngkir?.biaya ?? 0);

  Future<void> _cekOngkir() async {
    setState(() {
      _loadingOngkir = true;
      _selectedOngkir = null;
    });
    try {
      final options = await _ongkir.getCost(
        destinationName: _selectedKota.nama,
        weightGram: _beratGram,
      );
      if (!mounted) return;
      setState(() {
        _options = options;
      });
    } catch (_) {
      // getCost() sendiri sudah mengembalikan tarif simulasi di semua
      // jalur gagal, jadi blok ini hanya pengaman terakhir: spinner
      // tetap harus berhenti dan pengguna diberi tahu.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal cek ongkir, coba lagi.')),
        );
      }
    } finally {
      // Spinner SELALU dimatikan — checkout tidak boleh menggantung.
      if (mounted) {
        setState(() {
          _loadingOngkir = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Ringkasan Pesanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._cart.items.map(
            (item) => ListTile(
              dense: true,
              title: Text(item.product.nama),
              subtitle: Text(
                  '${formatRupiah(item.product.harga)} x ${item.qty}'),
              trailing: Text(formatRupiah(item.subtotal)),
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal'),
              Text(formatRupiah(_cart.totalHarga),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Data Penerima',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _namaCtrl,
            decoration: const InputDecoration(labelText: 'Nama Penerima'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _alamatCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Alamat Lengkap'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<KotaTujuan>(
            value: _selectedKota,
            decoration: const InputDecoration(labelText: 'Kota Tujuan'),
            items: _kota
                .map((k) => DropdownMenuItem(value: k, child: Text(k.nama)))
                .toList(),
            onChanged: (v) {
              setState(() {
                _selectedKota = v!;
                _options = [];
                _selectedOngkir = null;
              });
            },
          ),
          const SizedBox(height: 8),
          Text('Berat paket: $_beratGram gram',
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _loadingOngkir ? null : _cekOngkir,
            icon: const Icon(Icons.local_shipping),
            label: Text(_ongkir.hasProxy
                ? 'Cek Ongkir (RajaOngkir)'
                : 'Cek Ongkir'),
          ),
          if (_loadingOngkir)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ..._options.map(
            (o) => RadioListTile<OngkirOption>(
              value: o,
              groupValue: _selectedOngkir,
              onChanged: (v) => setState(() => _selectedOngkir = v),
              title: Text('${o.kurir} - ${o.layanan}'),
              subtitle: Text('Estimasi ${o.estimasi}'),
              secondary: Text(formatRupiah(o.biaya),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Ongkir'),
              Text(formatRupiah(_selectedOngkir?.biaya ?? 0)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Bayar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(formatRupiah(_totalBayar),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F766E))),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _selectedOngkir == null
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentScreen(
                          namaPenerima: _namaCtrl.text,
                          alamat: _alamatCtrl.text,
                          kota: _selectedKota.nama,
                          ongkir: _selectedOngkir!,
                          totalBayar: _totalBayar,
                        ),
                      ),
                    );
                  },
            child: const Text('Lanjut ke Pembayaran'),
          ),
        ],
      ),
    );
  }
}
