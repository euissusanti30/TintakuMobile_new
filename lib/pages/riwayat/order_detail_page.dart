// Rincian pesanan pengguna termasuk alamat, pembayaran, dan pelacakan status.
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../models/order.dart';
import '../../models/address_store.dart';
import 'order_actions.dart';

class OrderDetailPage extends StatelessWidget {
  final Order order;
  const OrderDetailPage({super.key,required this.order});

  @override
  Widget build(BuildContext context)=>TintaPage(
    title:'Detail Pesanan',
    subtitle:order.id,
    child:ListView(padding:const EdgeInsets.fromLTRB(18,6,18,28),children:[
      // Status pesanan dan indikator perjalanan pesanan.
      TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[const Icon(Icons.local_shipping_outlined,color:TintaColors.blue,size:25),const SizedBox(width:10),const Expanded(child:Text('Status Pesanan',style:TextStyle(fontWeight:FontWeight.w800))),TintaStatus(order.status,color:TintaColors.green)]),
        const SizedBox(height:8),
        Text('Pesanan dibuat ${formatTanggal(order.date)}',style:const TextStyle(fontSize:10,color:TintaColors.muted)),
        const SizedBox(height:16),
        const Row(children:[_TrackStep(label:'Pesanan dibuat',active:true),_TrackLine(),_TrackStep(label:'Diproses',active:true),_TrackLine(),_TrackStep(label:'Selesai',active:true)]),
      ])),
      const SizedBox(height:14),
      // Alamat tujuan dan informasi kurir.
      TintaSectionTitle('Informasi Pengiriman'),
      TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[const Icon(Icons.location_on_outlined,color:TintaColors.blue),const SizedBox(width:8),Expanded(child:Text(order.alamat?['nama']??'Alamat pengiriman',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)))]),
        const SizedBox(height:5),
        Text(order.alamat==null?'Alamat tidak tersedia':formatFullAddress(order.alamat!),style:const TextStyle(fontSize:11,color:TintaColors.muted,height:1.5)),
        const Divider(height:22),
        _line('Kurir',order.kurir),
      ])),
      const SizedBox(height:14),
      // Rincian item produk yang termasuk dalam pesanan.
      const TintaSectionTitle('Produk Pesanan'),
      TintaCard(child:Column(children:order.orderItems.map((e)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[
        Container(width:62,height:66,padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(12)),child:Image.asset(e['gambar']??'',fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.inventory_2_outlined,color:TintaColors.blue))),
        const SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e['nama']??'',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:11)),Text('${e['jumlah']} x ${tintaRupiah(e['harga'] as int)}',style:const TextStyle(color:TintaColors.muted,fontSize:10))])),
        Text(tintaRupiah((e['harga'] as int)*(e['jumlah'] as int)),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:11)),
      ]))).toList())),
      const SizedBox(height:14),
      // Metode bayar, subtotal, ongkir, diskon, dan total akhir.
      const TintaSectionTitle('Rincian Pembayaran'),
      TintaCard(child:Column(children:[
        _line('Metode Pembayaran',order.metodePembayaran),
        _line('Subtotal',tintaRupiah(order.subtotal)),
        _line('Ongkos Kirim',tintaRupiah(order.ongkir)),
        _line('Diskon',order.diskon>0?'-${tintaRupiah(order.diskon)}':'-'),
        const Divider(height:20),
        _line('Total Pembayaran',tintaRupiah(order.totalAmount),bold:true),
      ])),
      const SizedBox(height:16),
      // Aksi untuk membeli ulang atau mengelola ulasan.
      Row(children:[
        Expanded(child:TintaButton(label:'Beli Lagi',icon:Icons.shopping_bag_outlined,outlined:true,onPressed:()=>buyAgain(context,order))),
        const SizedBox(width:10),
        Expanded(child:TintaButton(label:order.sudahDiulas?'Ubah Ulasan':'Beri Ulasan',icon:Icons.star_outline_rounded,onPressed:()=>openReview(context,order))),
      ]),
    ]),
  );

  // Menyusun satu baris label dan nilai pada ringkasan pesanan.
  Widget _line(String l,String v,{bool bold=false})=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[Expanded(child:Text(l,style:const TextStyle(color:TintaColors.muted,fontSize:11))),Flexible(child:Text(v,textAlign:TextAlign.right,style:TextStyle(fontSize:bold?14:11,fontWeight:bold?FontWeight.w900:FontWeight.w700,color:bold?TintaColors.blue:TintaColors.ink)))]));
}

// Komponen kecil untuk titik dan garis pada indikator status.
class _TrackStep extends StatelessWidget {
  final String label;final bool active;
  const _TrackStep({required this.label,required this.active});
  @override
  Widget build(BuildContext context)=>Column(children:[Icon(active?Icons.check_circle_rounded:Icons.circle_outlined,color:active?TintaColors.green:TintaColors.line,size:19),const SizedBox(height:5),Text(label,style:const TextStyle(fontSize:8,color:TintaColors.muted))]);
}
class _TrackLine extends StatelessWidget {
  const _TrackLine();
  @override
  Widget build(BuildContext context)=>const Expanded(child:Padding(padding:EdgeInsets.only(bottom:13),child:Divider(color:TintaColors.green,thickness:1.5)));
}
