import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../admin/admin_store.dart';
import '../../models/order.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../keranjang/keranjang_page.dart';
import '../login/login_page.dart';
import '../success/success_page.dart';

class PaymentPage extends StatefulWidget {
  final List<Map<String,dynamic>> orderItems;
  final int totalAmount;
  final Map<String,String>? deliveryAddress;
  final String kurir;
  final int ongkir;
  final int diskon;
  const PaymentPage({super.key,required this.orderItems,required this.totalAmount,this.deliveryAddress,this.kurir='-',this.ongkir=0,this.diskon=0});
  @override
  State<PaymentPage> createState()=>_PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String selectedMethod='';
  final methods = const [
    ('DANA','DANA','E-Wallet','account_balance_wallet_rounded',Color(0xFF1689E8)),
    ('OVO','OVO','E-Wallet','account_balance_wallet_rounded',Color(0xFF6C48B8)),
    ('GoPay','GoPay','E-Wallet','account_balance_wallet_rounded',Color(0xFF00A6A6)),
    ('BCA','BCA Virtual Account','Transfer Bank','account_balance_rounded',Color(0xFF1769AA)),
    ('Mandiri','Mandiri Virtual Account','Transfer Bank','account_balance_rounded',Color(0xFF3976C8)),
    ('BNI','BNI Virtual Account','Transfer Bank','account_balance_rounded',Color(0xFFEA7C24)),
    ('BRI','BRI Virtual Account','Transfer Bank','account_balance_rounded',Color(0xFF306EB6)),
    ('QRIS','QRIS','Lainnya','qr_code_2_rounded',Color(0xFF27364D)),
    ('COD','Bayar di Tempat','Lainnya','payments_outlined',Color(0xFF1B9B6C)),
  ];

  void _pay() {
    if (selectedMethod.isEmpty) return;
    if (!isLoggedIn) { Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const LoginPage())); return; }
    final order=Order(
      orderItems:widget.orderItems.map((e)=>Map<String,dynamic>.from(e)).toList(),
      totalAmount:widget.totalAmount,status:'Sudah Bayar',metodePembayaran:selectedMethod,
      kurir:widget.kurir,ongkir:widget.ongkir,diskon:widget.diskon,
      alamat:widget.deliveryAddress==null?null:Map<String,String>.from(widget.deliveryAddress!),
    );
    OrderRepository().addOrder(order);
    final firstItem = widget.orderItems.first;
    AdminStore.instance.addOrder({
      'id': order.id,
      'date': '${order.date.day.toString().padLeft(2,'0')} ${order.date.month}/${order.date.year}',
      'customer': isLoggedIn ? loggedInName : 'Pelanggan',
      'product': firstItem['nama'],
      'image': firstItem['gambar'],
      'qty': order.totalBarang,
      'total': order.totalAmount,
      'status': 'Diproses',
      'payment': selectedMethod,
      'address': widget.deliveryAddress == null ? '-' : (widget.deliveryAddress!['kota'] ?? '-'),
      'orderRef': order,
    });
    for(final item in widget.orderItems) {
      globalCartItems.removeWhere((e)=>e['nama']==item['nama']);
    }
    Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>SuccessPage(order:order)),(r)=>r.isFirst);
  }

  @override
  Widget build(BuildContext context)=>TintaPage(
    title:'Pembayaran',
    subtitle:'Pilih metode pembayaran yang tersedia',
    child:ListView(padding:const EdgeInsets.fromLTRB(18,6,18,24),children:[
      TintaHero(eyebrow:'Langkah terakhir',title:'Selesaikan pembayaran',subtitle:'Pilih metode pembayaran yang nyaman untuk kamu.',trailing:const Icon(Icons.lock_outline_rounded,color:Colors.white,size:42)),
      const SizedBox(height:18),
      TintaCard(child:Row(children:[const Icon(Icons.receipt_long_outlined,color:TintaColors.blue),const SizedBox(width:10),const Expanded(child:Text('Total tagihan',style:TextStyle(fontWeight:FontWeight.w700))),Text(tintaRupiah(widget.totalAmount),style:const TextStyle(color:TintaColors.blue,fontSize:17,fontWeight:FontWeight.w900))])),
      const SizedBox(height:20),
      for(final group in ['E-Wallet','Transfer Bank','Lainnya']) ...[
        TintaSectionTitle(group),
        const SizedBox(height:8),
        TintaCard(padding:EdgeInsets.zero,child:Column(children:[
          ...methods.where((m)=>m.$3==group).map((m){
            final active=selectedMethod==m.$1;
            return InkWell(onTap:()=>setState(()=>selectedMethod=m.$1),child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:14),decoration:BoxDecoration(color:active?TintaColors.pale:Colors.transparent,borderRadius:BorderRadius.circular(16)),child:Row(children:[
              Icon(active?Icons.radio_button_checked_rounded:Icons.radio_button_off_rounded,color:active?TintaColors.blue:TintaColors.muted,size:21),
              const SizedBox(width:12),
              Container(width:40,height:38,decoration:BoxDecoration(color:m.$5.withValues(alpha:.12),borderRadius:BorderRadius.circular(12)),child:Icon(_icon(m.$4),color:m.$5)),
              const SizedBox(width:12),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(m.$2,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),Text(m.$3=='E-Wallet'?'Bayar melalui ${m.$1}':m.$3=='Transfer Bank'?'Pembayaran Virtual Account':'Pembayaran langsung',style:const TextStyle(fontSize:10,color:TintaColors.muted))])),
              if(active)const TintaStatus('Dipilih',color:TintaColors.blue),
            ])));
          }),
        ])),
        const SizedBox(height:16),
      ],
      TintaCard(color:TintaColors.pale,child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.shield_outlined,color:TintaColors.blue),SizedBox(width:10),Expanded(child:Text('Pastikan nominal pembayaran sesuai dengan total tagihan. Mode pembayaran ini merupakan simulasi lokal dan tidak memproses transaksi sungguhan.',style:TextStyle(fontSize:11,color:TintaColors.navy,height:1.45)))])),
    ]),
    bottomNavigationBar:SafeArea(top:false,child:Container(padding:const EdgeInsets.fromLTRB(18,12,18,12),decoration:const BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:TintaColors.line))),child:Row(children:[
      Expanded(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Total Pembayaran',style:TextStyle(color:TintaColors.muted,fontSize:10)),Text(tintaRupiah(widget.totalAmount),style:const TextStyle(color:TintaColors.blue,fontWeight:FontWeight.w900,fontSize:17))])),
      const SizedBox(width:12),
      Expanded(child:TintaButton(label:'Bayar Sekarang',icon:Icons.verified_rounded,onPressed:selectedMethod.isEmpty?null:_pay)),
    ]))),
  );

  IconData _icon(String name)=>switch(name){'account_balance_wallet_rounded'=>Icons.account_balance_wallet_outlined,'account_balance_rounded'=>Icons.account_balance_outlined,'qr_code_2_rounded'=>Icons.qr_code_2_rounded,_=>Icons.payments_outlined};
}
