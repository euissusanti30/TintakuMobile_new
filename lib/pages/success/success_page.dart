import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../models/order.dart';
import '../beranda/beranda_page.dart';
import '../riwayat/order_detail_page.dart';

class SuccessPage extends StatelessWidget {
  final Order order;
  const SuccessPage({super.key,required this.order});
  @override
  Widget build(BuildContext context)=>PopScope(canPop:false,child:Scaffold(
    backgroundColor:TintaColors.canvas,
    body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      Container(width:118,height:118,decoration:const BoxDecoration(shape:BoxShape.circle,gradient:LinearGradient(colors:[TintaColors.blue,TintaColors.royal])),child:const Icon(Icons.check_rounded,size:66,color:Colors.white)),
      const SizedBox(height:25),
      const Text('Pembayaran Berhasil!',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:TintaColors.ink)),
      const SizedBox(height:8),
      const Text('Terima kasih telah berbelanja di TintaKu.',textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:TintaColors.muted)),
      const SizedBox(height:25),
      TintaCard(child:Column(children:[
        _row('Nomor Pesanan',order.id),
        _row('Metode Pembayaran',order.metodePembayaran),
        _row('Total Pembayaran',tintaRupiah(order.totalAmount),bold:true),
      ])),
      const SizedBox(height:22),
      SizedBox(width:double.infinity,child:TintaButton(label:'Lihat Detail Pesanan',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>OrderDetailPage(order:order))))),
      const SizedBox(height:10),
      SizedBox(width:double.infinity,child:TintaButton(label:'Kembali ke Beranda',outlined:true,onPressed:()=>Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const BerandaPage()),(r)=>false))),
    ])))),
  ));

  Widget _row(String label,String value,{bool bold=false})=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[Expanded(child:Text(label,style:const TextStyle(color:TintaColors.muted,fontSize:11))),Flexible(child:Text(value,textAlign:TextAlign.right,style:TextStyle(color:bold?TintaColors.blue:TintaColors.ink,fontSize:12,fontWeight:bold?FontWeight.w900:FontWeight.w700)))]));
}
