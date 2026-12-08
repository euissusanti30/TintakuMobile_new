// Model pesanan dan repository untuk status pesanan serta ulasan.
import 'dart:typed_data';
import 'package:flutter/foundation.dart';

class Order {
  // Identitas, barang, nilai transaksi, dan status pesanan.
  late final String id;
  final List<Map<String, dynamic>> orderItems;
  final int totalAmount;
  String status; // e.g., 'Diproses', 'Dikirim', 'Selesai'
  final DateTime date;

  // Detail tambahan untuk halaman "Detail Pesanan"
  final String metodePembayaran;
  final String kurir;
  final int ongkir;
  final int diskon;
  final Map<String, String>? alamat;

  // Ulasan: bisa dibuat, diubah, dan dihapus oleh user
  int? rating;
  String? ulasan;
  List<Uint8List> fotoUlasan = <Uint8List>[];

  Order({
    required this.orderItems,
    required this.totalAmount,
    required this.status,
    DateTime? date,
    this.metodePembayaran = '-',
    this.kurir = '-',
    this.ongkir = 0,
    this.diskon = 0,
    this.alamat,
    String? id,
  }) : date = date ?? DateTime.now() {
    this.id = id ?? _generateId(this.date);
  }

  int get subtotal => orderItems.fold<int>(
        0,
        (sum, i) => sum + (i['harga'] as int) * (i['jumlah'] as int),
      );

  int get totalBarang =>
      orderItems.fold<int>(0, (sum, i) => sum + (i['jumlah'] as int));

  bool get sudahDiulas => rating != null;

  static String _generateId(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'TNT-${d.year}${two(d.month)}${two(d.day)}-'
        '${two(d.hour)}${two(d.minute)}${two(d.second)}';
  }
}

class OrderRepository extends ChangeNotifier {
  static final OrderRepository _instance = OrderRepository._internal();
  factory OrderRepository() => _instance;
  OrderRepository._internal();

  final List<Order> _orders = [];

  // Salinan read-only mencegah daftar internal diubah langsung dari UI.
  List<Order> get orders => List.unmodifiable(_orders);

  void addOrder(Order order) {
    _orders.add(order);
    notifyListeners();
  }

  void updateStatus(Order order, String status) {
    order.status = status;
    notifyListeners();
  }

  /// Membuat atau mengubah ulasan sebuah pesanan.
  void saveReview(Order order, int rating, String text, {List<Uint8List>? photos}) {
    order.rating = rating;
    order.ulasan = text;
    if (photos != null) order.fotoUlasan = List<Uint8List>.from(photos);
    notifyListeners();
  }

  /// Menghapus ulasan sebuah pesanan.
  void deleteReview(Order order) {
    order.rating = null;
    order.ulasan = null;
    order.fotoUlasan.clear();
    notifyListeners();
  }
}
