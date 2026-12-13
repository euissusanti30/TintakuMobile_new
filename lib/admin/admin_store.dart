// Menyimpan data toko admin sementara dan memberi tahu UI saat data berubah.
import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminStore extends ChangeNotifier {
  AdminStore._();
  static final AdminStore instance = AdminStore._();

  // Data contoh katalog yang dibaca dan diubah oleh halaman admin.
  final List<Map<String, dynamic>> products = [];
  Future<void> loadProducts() async {
    try {
      final remote = await SupabaseService().getAllProducts();
      products
        ..clear()
        ..addAll(remote.map((p) => {
          'id': p.id,
          'name': p.name,
          'brand': p.brand ?? '',
          'category': p.category,
          'price': p.price.toInt(),
          'stock': p.stock,
          'image': p.imageUrl ?? '',
          'imageUrl': p.imageUrl,
          'active': p.stock > 0,
        }));
      notifyListeners();
    } catch (_) {}
  }

  final List<Map<String, dynamic>> legacyProducts = [
    {'id':'PRD001','name':'Epson 003 Black','brand':'Epson','price':145000,'stock':50,'image':'assets/img/epson_hitam.png.jpeg','active':true},
    {'id':'PRD002','name':'Canon GI-790 Color','brand':'Canon','price':160000,'stock':38,'image':'assets/img/canon_magenta.png.jpeg','active':true},
    {'id':'PRD003','name':'HP GT53S Black','brand':'HP','price':155000,'stock':40,'image':'assets/img/hp_hitam.png.jpeg','active':true},
    {'id':'PRD004','name':'Canon GI-790 Yellow','brand':'Canon','price':160000,'stock':22,'image':'assets/img/canon_yellow.png.jpeg','active':true},
    {'id':'PRD005','name':'Epson 003 Cyan','brand':'Epson','price':145000,'stock':0,'image':'assets/img/epson_cyan.png.jpeg','active':false},
    {'id':'PRD006','name':'Epson 003 Magenta','brand':'Epson','price':145000,'stock':18,'image':'assets/img/epson_magenta.png.jpeg','active':true},
    {'id':'PRD007','name':'HP GT52 Yellow','brand':'HP','price':155000,'stock':12,'image':'assets/img/hp_yellow.png.jpeg','active':true},
    {'id':'PRD008','name':'Canon GI-790 Black','brand':'Canon','price':160000,'stock':48,'image':'assets/img/canon_hitam.png.jpeg','active':true},
  ];

  // Data contoh pesanan dan pelanggan untuk panel admin.
  final List<Map<String, dynamic>> orders = [];

  Future<void> loadOrders() async {
    try {
      final rows = await Supabase.instance.client.from('orders').select('*, users!orders_customer_id_fkey(nama,email,no_telp), order_items(*, products(name,image_url))').order('created_at', ascending: false);
      orders
        ..clear()
        ..addAll((rows as List).map((row) {
          final items = (row['order_items'] as List?) ?? [];
          final first = items.isNotEmpty ? items.first as Map<String, dynamic> : <String, dynamic>{};
          final product = first['products'] as Map<String, dynamic>?;
          final user = row['users'] as Map<String, dynamic>?;
          return {
            'id': row['id'].toString(),
            'date': row['created_at']?.toString() ?? '',
            'customer': user?['nama'] ?? user?['email'] ?? 'Pelanggan',
            'image': product?['image_url'] ?? '',
            'product': product?['name'] ?? first['product_name'] ?? '-',
            'qty': items.fold<int>(0, (sum, item) => sum + ((item['quantity'] as num?)?.toInt() ?? 0)),
            'total': (row['total_amount'] as num?)?.toInt() ?? 0,
            'status': _displayStatus(row['order_status']?.toString()),
            'payment': row['payment_method'] ?? '-',
            'address': row['shipping_address'] ?? '-',
          };
        }));
      notifyListeners();
    } catch (_) {}
  }

  static String _displayStatus(String? value) => switch (value) {
    'pending' => 'Menunggu Pembayaran',
    'processing' => 'Diproses',
    'shipping' => 'Dikirim',
    'delivered' => 'Selesai',
    _ => value ?? 'Diproses',
  };

  final List<Map<String, dynamic>> legacyOrders = [];

  final List<Map<String, String>> customers = [];

  // Ringkasan angka toko yang ditampilkan pada dashboard dan laporan.
  int get activeProducts => products.where((p)=>p['active']==true).length;
  int get totalStock => products.fold<int>(0,(s,p)=>s+(p['stock'] as int));
  int get totalRevenue => orders.where((o)=>o['status']=='Selesai'||o['status']=='Dikirim').fold<int>(0,(s,o)=>s+(o['total'] as int));
  int get totalOrders => orders.length;

  // Mutasi data admin selalu memberi tahu widget yang mendengarkan.
  void saveProduct(Map<String,dynamic> product,{String? id}) {
    if(id==null) {
      product['id']='PRD${(products.length+1).toString().padLeft(3,'0')}';
      products.insert(0,product);
    } else {
      final i=products.indexWhere((p)=>p['id']==id);
      if(i>=0) products[i]={...products[i],...product};
    }
    notifyListeners();
  }
  Future<void> deleteProduct(String id) async {
    final index = products.indexWhere((p) => p['id'].toString() == id);
    if (index < 0) return;
    final product = products[index];
    await SupabaseService().deleteProduct(id, product['imageUrl'] as String?);
    products.removeAt(index);
    notifyListeners();
  }
  void toggleProduct(String id,bool active){final i=products.indexWhere((p)=>p['id']==id);if(i>=0){products[i]['active']=active;notifyListeners();}}
  void updateOrderStatus(String id,String status){
    final i=orders.indexWhere((o)=>o['id']==id);
    if(i>=0){
      orders[i]['status']=status;
      final orderRef=orders[i]['orderRef'];
      if(orderRef is Order) OrderRepository().updateStatus(orderRef,status);
      notifyListeners();
    }
  }
  void addOrder(Map<String,dynamic> order){orders.insert(0,order);notifyListeners();}
}
