import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../models/order.dart';
import 'order_detail_page.dart';
import 'order_actions.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});
  @override
  State<RiwayatPage> createState()=>_RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  String filter='Semua';
  final filters=['Semua','Diproses','Dikirim','Selesai'];
  List<Order> get orders {
    final all=OrderRepository().orders.reversed.toList();
    if(filter=='Semua') return all;
    if(filter=='Selesai') return all.where((o)=>o.status.toLowerCase().contains('bayar')||o.status.toLowerCase().contains('selesai')).toList();
    return all.where((o)=>o.status.toLowerCase().contains(filter.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context)=>TintaPage(
    title:'Riwayat Pesanan',
    subtitle:'Pantau status pembelianmu',
    showBack:false,
    bottomNavigationBar:const CustomBottomNav(selectedIndex:3),
    child:AnimatedBuilder(animation:OrderRepository(),builder:(context,_)=>Column(children:[
      SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:18),children:filters.map((f)=>Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(f),selected:filter==f,onSelected:(_)=>setState(()=>filter=f),selectedColor:TintaColors.blue,labelStyle:TextStyle(color:filter==f?Colors.white:TintaColors.ink,fontWeight:FontWeight.w700,fontSize:11),backgroundColor:Colors.white,side:const BorderSide(color:TintaColors.line)))).toList())),
      const SizedBox(height:8),
      Expanded(child:orders.isEmpty?tintaEmpty(Icons.receipt_long_outlined,'Belum ada pesanan','Pesanan yang sudah dibayar akan muncul di sini.') : ListView.separated(padding:const EdgeInsets.fromLTRB(18,8,18,18),itemCount:orders.length,separatorBuilder:(_,__)=>const SizedBox(height:12),itemBuilder:(context,i){
        final order=orders[i]; final first=order.orderItems.first;
        return InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>OrderDetailPage(order:order))),borderRadius:BorderRadius.circular(20),child:TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[const Icon(Icons.receipt_long_outlined,color:TintaColors.blue,size:19),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(order.id,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:11)),Text(formatTanggal(order.date),style:const TextStyle(fontSize:9,color:TintaColors.muted))])),TintaStatus(order.status,color:TintaColors.green)]),
          const Divider(height:22),
          Row(children:[
            Container(width:64,height:68,padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(12)),child:Image.asset(first['gambar']??'',fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.inventory_2_outlined,color:TintaColors.blue))),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(first['nama']??'',maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),const SizedBox(height:4),Text('${order.totalBarang} barang',style:const TextStyle(fontSize:10,color:TintaColors.muted)),if(order.orderItems.length>1)Text('+ ${order.orderItems.length-1} produk lainnya',style:const TextStyle(fontSize:10,color:TintaColors.muted))])),
          ]),
          const Divider(height:22),
          Row(children:[const Expanded(child:Text('Total Belanja',style:TextStyle(fontSize:10,color:TintaColors.muted))),Text(tintaRupiah(order.totalAmount),style:const TextStyle(fontWeight:FontWeight.w900,color:TintaColors.blue,fontSize:14)),const SizedBox(width:8),const Icon(Icons.chevron_right_rounded,color:TintaColors.muted)]),
        ])));
      })),
    ])),
  );
}
