// Menampilkan, memilih, dan mengelola daftar alamat pengguna.
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../models/address_store.dart';
import 'add_edit_address_page.dart';

class AddressListPage extends StatefulWidget {
  final bool selectMode;
  const AddressListPage({super.key,this.selectMode=false});
  @override
  State<AddressListPage> createState()=>_AddressListPageState();
}
class _AddressListPageState extends State<AddressListPage> {
  // Membuka form tambah/edit lalu menyimpan hasilnya di penyimpanan alamat.
  Future<void> _form({int? index}) async {
    final result=await Navigator.push<Map<String,dynamic>>(context,MaterialPageRoute(builder:(_)=>AddEditAddressPage(initialAddress:index==null?null:globalAddresses[index],addressIndex:index)));
    if(result==null||!mounted)return;
    final address=Map<String,String>.from(result['address']);
    setState((){
      if(index==null){globalAddresses.add(address);globalSelectedAddress=globalAddresses.length-1;}
      else{globalAddresses[index]=address;globalSelectedAddress=index;}
    });
  }
  // Minta konfirmasi sebelum alamat dihapus.
  Future<void> _delete(int index) async {
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Hapus alamat?'),content:const Text('Alamat ini akan dihapus dari daftar.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Hapus'))]));
    if(ok==true&&mounted)setState(()=>removeAddressAt(index));
  }
  // Daftar alamat; dalam selectMode, memilih item mengembalikan index.
  @override
  Widget build(BuildContext context)=>TintaPage(
    title:'Alamat Pengiriman',
    subtitle:widget.selectMode?'Pilih alamat tujuan pesanan':'Kelola alamat yang tersimpan',
    actions:[IconButton(onPressed:()=>_form(),icon:const Icon(Icons.add_rounded,color:TintaColors.blue))],
    child:globalAddresses.isEmpty?tintaEmpty(Icons.location_on_outlined,'Belum ada alamat','Tambahkan alamat agar proses checkout lebih cepat.') : ListView.separated(
      padding:const EdgeInsets.fromLTRB(18,6,18,24),itemCount:globalAddresses.length,separatorBuilder:(_,__)=>const SizedBox(height:10),
      itemBuilder:(context,i){
        final a=globalAddresses[i];final selected=globalSelectedAddress==i;
        return InkWell(onTap:()=>widget.selectMode?Navigator.pop(context,i):_form(index:i),borderRadius:BorderRadius.circular(20),child:TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Expanded(child:Text(a['nama']??'',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:13))),if(selected)const TintaStatus('Utama',color:TintaColors.blue),PopupMenuButton<String>(onSelected:(v){if(v=='edit')_form(index:i);if(v=='delete')_delete(i);},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Ubah')),PopupMenuItem(value:'delete',child:Text('Hapus'))])]),
          Text(a['phone']??'',style:const TextStyle(fontSize:11,color:TintaColors.muted)),
          const SizedBox(height:8),
          Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.location_on_outlined,color:TintaColors.blue,size:18),const SizedBox(width:7),Expanded(child:Text(formatFullAddress(a),style:const TextStyle(fontSize:11,height:1.45)))]),
          if(widget.selectMode)...[const SizedBox(height:10),TintaButton(label:selected?'Alamat Dipilih':'Gunakan Alamat',compact:true,onPressed:()=>Navigator.pop(context,i))],
        ])));
      },
    ),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>_form(),backgroundColor:TintaColors.blue,foregroundColor:Colors.white,icon:const Icon(Icons.add_location_alt_outlined),label:const Text('Tambah Alamat')),
  );
}
