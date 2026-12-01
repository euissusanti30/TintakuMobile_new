import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';

class NotifikasiPage extends StatelessWidget {
  const NotifikasiPage({super.key});
  @override
  Widget build(BuildContext context)=>TintaPage(
    title:'Notifikasi',
    subtitle:'Informasi dan pembaruan TintaKu',
    child:ListView(padding:const EdgeInsets.all(18),children:[
      const TintaSectionTitle('Terbaru'),
      _tile(Icons.local_offer_rounded,'Promo spesial TintaKu','Pantau halaman beranda untuk menemukan penawaran produk terbaru.',TintaColors.blue,'Hari ini'),
      _tile(Icons.inventory_2_outlined,'Tips memilih tinta','Pastikan kode tinta sesuai dengan merek dan tipe printer.',TintaColors.green,'Kemarin'),
      _tile(Icons.support_agent_rounded,'Butuh bantuan?','Admin TintaKu siap membantu pertanyaan seputar produk.',TintaColors.royal,'2 hari lalu'),
      const SizedBox(height:10),
      TintaCard(color:TintaColors.pale,child:const Text('Notifikasi pada versi ini berupa contoh informasi lokal. Push notification belum diaktifkan.',style:TextStyle(fontSize:11,color:TintaColors.navy,height:1.5))),
    ]),
  );
  Widget _tile(IconData icon,String title,String body,Color color,String time)=>TintaCard(margin:const EdgeInsets.only(bottom:11),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Container(width:42,height:42,decoration:BoxDecoration(color:color.withValues(alpha:.10),borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:color)),
    const SizedBox(width:12),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),const SizedBox(height:4),Text(body,style:const TextStyle(fontSize:10,color:TintaColors.muted,height:1.4))])),
    Text(time,style:const TextStyle(fontSize:9,color:TintaColors.muted)),
  ]));
}
