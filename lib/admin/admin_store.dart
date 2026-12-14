// Memuat dan mengubah data operasional admin melalui Supabase.
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';
import '../services/supabase_service.dart';

class AdminStore extends ChangeNotifier {
  AdminStore._();
  static final AdminStore instance = AdminStore._();

  final List<Map<String, dynamic>> products = [];
  final List<Map<String, dynamic>> orders = [];
  final List<Map<String, String>> customers = [];

  bool isLoadingProducts = false;
  bool isLoadingOrders = false;
  bool isLoadingCustomers = false;
  String? productsError;
  String? ordersError;
  String? customersError;

  Future<void> loadProducts() async {
    isLoadingProducts = true;
    productsError = null;
    products.clear();
    notifyListeners();
    try {
      final remote = await SupabaseService().getAllProducts();
      products
        ..clear()
        ..addAll(remote.map(_productToMap));
    } catch (error) {
      productsError = error.toString();
    } finally {
      isLoadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> loadOrders() async {
    isLoadingOrders = true;
    ordersError = null;
    orders.clear();
    notifyListeners();
    try {
      final rows = await Supabase.instance.client
          .from('orders')
          .select('*, order_items(*, products(name, image_url))')
          .order('created_at', ascending: false);
      orders
        ..clear()
        ..addAll((rows as List).map(_orderToMap));
      _attachCustomerNames();
    } catch (error) {
      ordersError = error.toString();
    } finally {
      isLoadingOrders = false;
      notifyListeners();
    }
  }

  Future<void> loadCustomers() async {
    isLoadingCustomers = true;
    customersError = null;
    customers.clear();
    notifyListeners();
    try {
      final rows = await Supabase.instance.client
          .from('users')
          .select('id, nama, email, no_telp')
          .eq('role', 'customer')
          .order('nama');
      customers
        ..clear()
        ..addAll(
          (rows as List).map((row) {
            final customer = row as Map<String, dynamic>;
            return {
              'id': customer['id']?.toString() ?? '',
              'name': customer['nama']?.toString() ?? '',
              'email': customer['email']?.toString() ?? '',
              'phone': customer['no_telp']?.toString() ?? '',
            };
          }),
        );
      _attachCustomerNames();
    } catch (error) {
      customersError = error.toString();
    } finally {
      isLoadingCustomers = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _productToMap(Product product) => {
    'id': product.id,
    'name': product.name,
    'brand': product.brand ?? '',
    'category': product.category,
    'price': product.price.toInt(),
    'stock': product.stock,
    'image': product.imageUrl ?? '',
    'imageUrl': product.imageUrl,
    'active': product.stock > 0,
  };

  Map<String, dynamic> _orderToMap(dynamic value) {
    final row = value as Map<String, dynamic>;
    final items = (row['order_items'] as List?) ?? const [];
    final first = items.isNotEmpty
        ? items.first as Map<String, dynamic>
        : <String, dynamic>{};
    final product = first['products'] as Map<String, dynamic>?;
    final customerId = row['customer_id']?.toString() ?? '';
    return {
      'id': row['id']?.toString() ?? '',
      'customerId': customerId,
      'date': row['created_at']?.toString() ?? '',
      'customer': _customerName(customerId),
      'image': product?['image_url'] ?? '',
      'product': product?['name'] ?? '-',
      'qty': items.fold<int>(
        0,
        (sum, item) => sum + ((item['quantity'] as num?)?.toInt() ?? 0),
      ),
      'total': (row['total_amount'] as num?)?.toInt() ?? 0,
      'status': _displayStatus(row['order_status']?.toString()),
      'payment': row['payment_method']?.toString() ?? '-',
      'address': row['shipping_address']?.toString() ?? '-',
    };
  }

  String _customerName(String id) {
    for (final customer in customers) {
      if (customer['id'] == id) {
        final name = customer['name'] ?? '';
        return name.isEmpty ? (customer['email'] ?? '-') : name;
      }
    }
    return '-';
  }

  void _attachCustomerNames() {
    for (final order in orders) {
      order['customer'] = _customerName(order['customerId'] as String);
    }
  }

  static String _displayStatus(String? value) => switch (value) {
    'pending' => 'Menunggu Pembayaran',
    'processing' => 'Diproses',
    'shipping' => 'Dikirim',
    'delivered' => 'Selesai',
    'cancelled' => 'Dibatalkan',
    _ => value ?? 'Diproses',
  };

  static String _databaseStatus(String value) => switch (value) {
    'Menunggu Pembayaran' => 'pending',
    'Diproses' => 'processing',
    'Dikirim' => 'shipping',
    'Selesai' => 'delivered',
    'Dibatalkan' => 'cancelled',
    _ => throw ArgumentError.value(
      value,
      'value',
      'Status pesanan tidak valid',
    ),
  };

  int get activeProducts => products.where((p) => p['active'] == true).length;
  int get totalStock =>
      products.fold<int>(0, (sum, product) => sum + (product['stock'] as int));
  int get totalRevenue => orders
      .where((order) => order['status'] == 'Selesai')
      .fold<int>(0, (sum, order) => sum + (order['total'] as int));
  int get totalOrders => orders.length;

  void saveProduct(Product product) {
    final saved = _productToMap(product);
    final index = products.indexWhere((item) => item['id'] == product.id);
    if (index == -1) {
      products.insert(0, saved);
    } else {
      products[index] = saved;
    }
    notifyListeners();
  }

  Future<void> deleteProduct(String id) async {
    final index = products.indexWhere((product) => product['id'] == id);
    if (index < 0) return;
    final product = products[index];
    await SupabaseService().deleteProduct(id, product['imageUrl'] as String?);
    products.removeAt(index);
    notifyListeners();
  }

  Future<void> updateOrderStatus(String id, String status) async {
    await Supabase.instance.client
        .from('orders')
        .update({'order_status': _databaseStatus(status)})
        .eq('id', id);
    await loadOrders();
  }
}
