// Menyimpan data toko admin sementara dan memberi tahu UI saat data berubah.
import 'package:flutter/foundation.dart';
import '../models/order.dart';

class AdminStore extends ChangeNotifier {
  AdminStore._();
  static final AdminStore instance = AdminStore._();

  // Data contoh katalog yang dibaca dan diubah oleh halaman admin.
  final List<Map<String, dynamic>> products = [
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
  final List<Map<String, dynamic>> orders = [
    {'id':'#TK20251029001','date':'29 Okt 2025','customer':'Andi Saputra','product':'Epson 003 Black','image':'assets/img/epson_hitam.png.jpeg','qty':2,'total':305000,'status':'Diproses','payment':'Transfer Bank','address':'Bandung'},
    {'id':'#TK20251028002','date':'28 Okt 2025','customer':'Siti Rahma','product':'Canon GI-790 Color','image':'assets/img/canon_magenta.png.jpeg','qty':1,'total':160000,'status':'Dikirim','payment':'QRIS','address':'Jakarta'},
    {'id':'#TK20251027003','date':'27 Okt 2025','customer':'Budi Santoso','product':'HP GT53S Black','image':'assets/img/hp_hitam.png.jpeg','qty':1,'total':275000,'status':'Menunggu Pembayaran','payment':'Virtual Account','address':'Depok'},
  ];

  final List<Map<String, String>> customers = [
    {'name':'Andi Saputra','email':'andi@email.com','phone':'081234567890'},
    {'name':'Siti Rahma','email':'siti@email.com','phone':'081298765432'},
    {'name':'Budi Santoso','email':'budi@email.com','phone':'082112223333'},
    {'name':'Euis Susanti','email':'euis@email.com','phone':'081234567891'},
  ];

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
  void deleteProduct(String id){products.removeWhere((p)=>p['id']==id);notifyListeners();}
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
