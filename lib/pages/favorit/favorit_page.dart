// Menampilkan produk favorit dan menyediakan pintasan ke keranjang.
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../models/favorite_store.dart';
import '../keranjang/keranjang_page.dart';

class FavoritPage extends StatefulWidget {
  const FavoritPage({super.key});
  @override
  State<FavoritPage> createState()=>_FavoritPageState();
}
class _FavoritPageState extends State<FavoritPage> {
  // Menambahkan produk favorit ke keranjang atau menaikkan jumlahnya.
  void _addToCart(Map<String,dynamic> p){
    final productId=(p['product_id']??p['id']??p['productId'])?.toString().trim();
    if(productId==null||productId.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ID produk tidak tersedia. Hapus lalu simpan ulang produk favorit ini.')));
      return;
    }
    final i=globalCartItems.indexWhere((e)=>(e['product_id']??e['id']??e['productId'])?.toString()==productId);
    if(i>=0){globalCartItems[i]['jumlah']++;globalCartItems[i]['dipilih']=true;}
    else{globalCartItems.add({'product_id':productId,'nama':p['nama'],'gambar':p['gambar'],'harga':p['harga'],'jumlah':1,'dipilih':true});}
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ditambahkan ke keranjang.')));
  }
  // Menampilkan daftar favorit dan aksi tambah/hapus.
  @override
  Widget build(BuildContext context)=>TintaPage(
    title:'Produk Favorit',
    subtitle:'Produk yang kamu simpan',
    child:globalFavorites.isEmpty?tintaEmpty(Icons.favorite_border_rounded,'Belum ada favorit','Tekan ikon hati pada produk untuk menyimpannya.') : ListView.separated(
      padding:const EdgeInsets.fromLTRB(18,6,18,22),
      itemCount:globalFavorites.length,
      separatorBuilder:(_,_)=>const SizedBox(height:10),
      itemBuilder:(context,i){
        final p=globalFavorites[i];
        return TintaCard(child:Row(children:[
          Container(width:78,height:82,padding:const EdgeInsets.all(6),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(14)),child:Image.asset(p['gambar'],fit:BoxFit.contain,errorBuilder:(_,_,_)=>const Icon(Icons.inventory_2_outlined,color:TintaColors.blue))),
          const SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(p['nama'],maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),
            const SizedBox(height:5),
            Text(tintaRupiah(p['harga'] as int),style:const TextStyle(color:TintaColors.blue,fontWeight:FontWeight.w900)),
            const SizedBox(height:8),
            TintaButton(label:'Tambah ke Keranjang',compact:true,icon:Icons.add_shopping_cart_rounded,onPressed:()=>_addToCart(p)),
          ])),
          IconButton(onPressed:()=>setState(()=>globalFavorites.removeAt(i)),icon:const Icon(Icons.favorite_rounded,color:TintaColors.red)),
        ]));
      },
    ),
  );
}
