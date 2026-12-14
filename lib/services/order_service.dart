// Service untuk mengelola pesanan (create, read, update)
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';

class OrderService {
  static final _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static List<Map<String, dynamic>> prepareOrderItems(
    List<Map<String, dynamic>> items,
  ) {
    if (items.isEmpty) {
      throw ArgumentError('Pesanan harus memiliki minimal satu produk.');
    }

    return items.map((item) {
      final rawProductId =
          item['product_id'] ?? item['id'] ?? item['productId'];
      final productId = rawProductId?.toString().trim();
      if (productId == null || !_uuidPattern.hasMatch(productId)) {
        throw ArgumentError('ID produk tidak ada atau bukan UUID yang valid.');
      }

      final quantityValue = item['quantity'] ?? item['jumlah'];
      final quantity = _toInteger(quantityValue);
      if (quantity == null || quantity <= 0) {
        throw ArgumentError('Jumlah produk harus berupa bilangan positif.');
      }

      final priceValue = item['unit_price'] ?? item['harga'];
      final unitPrice = _toInteger(priceValue);
      if (unitPrice == null || unitPrice < 0) {
        throw ArgumentError('Harga produk tidak valid.');
      }

      return {
        'product_id': productId,
        'quantity': quantity,
        'unit_price': unitPrice,
      };
    }).toList();
  }

  static int? _toInteger(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '');
  }

  // Buat pesanan baru untuk customer yang sedang login
  Future<String> createOrder({
    required int totalAmount,
    required String shippingAddress,
    required String paymentMethod,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final preparedItems = prepareOrderItems(items);
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception("User tidak terautentikasi");

      // Langkah 1: Insert order ke tabel orders
      final orderData = {
        'customer_id': user.id,
        'total_amount': totalAmount,
        'shipping_address': shippingAddress,
        'payment_method': paymentMethod,
        'payment_status': 'pending',
        'order_status': 'processing',
      };

      final orderResponse = await Supabase.instance.client
          .from('orders')
          .insert(orderData)
          .select()
          .single();

      final orderId = orderResponse['id'];

      // Langkah 2: Insert order items ke tabel order_items
      final orderItems = preparedItems.map((item) {
        return {
          'order_id': orderId,
          ...item,
        };
      }).toList();

      await Supabase.instance.client
          .from('order_items')
          .insert(orderItems);

      return orderId;
    } catch (e) {
      throw Exception("Gagal membuat pesanan: $e");
    }
  }

  // Ambil semua pesanan customer yang sedang login
  Future<List<Order>> getMyOrders() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return [];

      final ordersData = await Supabase.instance.client
          .from('orders')
          .select('*, order_items (*, products (name))')
          .eq('customer_id', user.id)
          .order('created_at', ascending: false);

      return List<Order>.from(
        (ordersData as List).map((order) => Order.fromJson(order)),
      );
    } catch (e) {
      return [];
    }
  }

  // Ambil detail satu pesanan berdasarkan ID
  Future<Order?> getOrderDetail(String orderId) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return null;

      final orderData = await Supabase.instance.client
          .from('orders')
          .select('*, order_items (*, products (name))')
          .eq('id', orderId)
          .eq('customer_id', user.id)
          .single();

      return Order.fromJson(orderData);
    } catch (e) {
      return null;
    }
  }

  // Update status pembayaran pesanan (admin atau webhook dari Midtrans)
  Future<void> updatePaymentStatus(String orderId, String status) async {
    try {
      await Supabase.instance.client
          .from('orders')
          .update({'payment_status': status})
          .eq('id', orderId);
    } catch (e) {
      throw Exception("Gagal update status pembayaran: $e");
    }
  }

  // Update status pengiriman pesanan (admin atau tracking)
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await Supabase.instance.client
          .from('orders')
          .update({'order_status': status})
          .eq('id', orderId);
    } catch (e) {
      throw Exception("Gagal update status pengiriman: $e");
    }
  }

  // Batalkan pesanan (hanya jika status masih pending dan belum bayar)
  Future<void> cancelOrder(String orderId) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception("User tidak terautentikasi");

      final order = await getOrderDetail(orderId);
      if (order == null) throw Exception("Pesanan tidak ditemukan");

      if (order.paymentStatus != 'pending') {
        throw Exception("Hanya bisa batalkan pesanan yang belum dibayar");
      }

      await Supabase.instance.client
          .from('orders')
          .update({'order_status': 'cancelled'})
          .eq('id', orderId);
    } catch (e) {
      throw Exception("Gagal batalkan pesanan: $e");
    }
  }

  // Hitung total pesanan (sum dari semua order items)
  int calculateOrderTotal(Order order) {
    return order.items.fold<int>(0, (sum, item) => sum + item.getSubtotal());
  }
}
