// Riwayat pesanan (SharedPreferences): daftar pesanan yang sudah dibayar,
// disimpan sebagai satu list JSON. Pesanan terbaru di urutan pertama;
// maksimal 50 pesanan terakhir disimpan.
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order.dart';

class OrderHistoryService {
  static const _keyOrders = 'order_history';
  static const _maxOrders = 50;

  Future<List<OrderRecord>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyOrders);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((e) => OrderRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveOrder(OrderRecord order) async {
    final orders = await getOrders();
    orders.removeWhere((e) => e.orderId == order.orderId);
    orders.insert(0, order);
    final trimmed =
        orders.length > _maxOrders ? orders.sublist(0, _maxOrders) : orders;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _keyOrders, jsonEncode(trimmed.map((e) => e.toJson()).toList()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyOrders);
  }
}
