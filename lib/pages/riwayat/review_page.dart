// Form untuk memberi, mengubah, atau menghapus ulasan pesanan.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/tintaku_ui.dart';
import '../../models/order.dart';

class ReviewPage extends StatefulWidget {
  final Order order;
  const ReviewPage({super.key,required this.order});
  @override
  State<ReviewPage> createState()=>_ReviewPageState();
}
class _ReviewPageState extends State<ReviewPage> {
  late int rating;
  late final TextEditingController controller;
  final List<Uint8List> photos=[];
  bool get editing=>widget.order.sudahDiulas;
  @override
  void initState(){super.initState();rating=widget.order.rating??0;controller=TextEditingController(text:widget.order.ulasan??'');photos.addAll(widget.order.fotoUlasan);}
  @override
  void dispose(){controller.dispose();super.dispose();}
  // Menambahkan foto pendukung ulasan dari galeri.
  Future<void> _addPhoto() async {
    final file=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:80);
    if(file!=null){photos.add(await file.readAsBytes());if(mounted)setState((){});}
  }
  // Simpan ulasan setelah rating dipilih.
  void _save(){
    if(rating==0){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pilih rating terlebih dahulu.')));return;}
    OrderRepository().saveReview(widget.order,rating,controller.text.trim(),photos:photos);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(editing?'Ulasan diperbarui.':'Terima kasih atas ulasanmu!')));
    Navigator.pop(context);
  }
  // Hapus ulasan yang sudah tersimpan.
  void _delete(){
    OrderRepository().deleteReview(widget.order);Navigator.pop(context);
  }
  // Informasi produk, rating, teks ulasan, dan lampiran foto.
  @override
  Widget build(BuildContext context)=>TintaPage(title:editing?'Ubah Ulasan':'Beri Ulasan',subtitle:'Bagikan pengalaman belanjamu',child:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,26),children:[
    TintaCard(child:Row(children:[
      Container(width:62,height:64,padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(12)),child:Image.asset(widget.order.orderItems.first['gambar']??'',fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.inventory_2_outlined,color:TintaColors.blue))),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.order.orderItems.first['nama']??'',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),Text(widget.order.id,style:const TextStyle(color:TintaColors.muted,fontSize:10))])),
    ])),
    const SizedBox(height:18),
    TintaCard(child:Column(children:[
      const Text('Bagaimana pengalamanmu?',style:TextStyle(fontWeight:FontWeight.w800,fontSize:15)),
      const SizedBox(height:14),
      Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(5,(i)=>IconButton(onPressed:()=>setState(()=>rating=i+1),icon:Icon(i<rating?Icons.star_rounded:Icons.star_outline_rounded,color:const Color(0xFFFFB323),size:34)))),
      Text(['Pilih bintang','Sangat buruk','Kurang baik','Cukup','Bagus','Sangat bagus'][rating],style:const TextStyle(color:TintaColors.muted,fontSize:11,fontWeight:FontWeight.w700)),
      const SizedBox(height:20),
      Align(alignment:Alignment.centerLeft,child:Text('Ceritakan pengalamanmu',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12))),
      const SizedBox(height:8),
      TextField(controller:controller,maxLines:5,decoration:const InputDecoration(hintText:'Kualitas produk, pengiriman, atau pelayanan...',alignLabelWithHint:true)),
      const SizedBox(height:14),
      Row(children:[const Expanded(child:Text('Foto (opsional)',style:TextStyle(fontWeight:FontWeight.w800,fontSize:12))),TextButton.icon(onPressed:_addPhoto,icon:const Icon(Icons.add_a_photo_outlined,size:16),label:const Text('Tambah Foto'))]),
      if(photos.isNotEmpty)SizedBox(height:72,child:ListView(scrollDirection:Axis.horizontal,children:photos.map((p)=>Padding(padding:const EdgeInsets.only(right:8),child:ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.memory(p,width:70,height:70,fit:BoxFit.cover)))).toList())),
    ])),
    const SizedBox(height:18),
    SizedBox(width:double.infinity,child:TintaButton(label:editing?'Simpan Perubahan':'Kirim Ulasan',icon:Icons.send_rounded,onPressed:_save)),
    if(editing)...[const SizedBox(height:8),SizedBox(width:double.infinity,child:TintaButton(label:'Hapus Ulasan',outlined:true,onPressed:_delete))],
  ]));
}
