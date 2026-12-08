// Form untuk menambah alamat baru atau mengubah alamat yang dipilih.
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';

class AddEditAddressPage extends StatefulWidget {
  final Map<String,String>? initialAddress;
  final int? addressIndex;
  const AddEditAddressPage({super.key,this.initialAddress,this.addressIndex});
  @override
  State<AddEditAddressPage> createState()=>_AddEditAddressPageState();
}
class _AddEditAddressPageState extends State<AddEditAddressPage> {
  late final TextEditingController namaController,phoneController,kotaController,kabController,kecController,kelController,detailController;
  bool get isEdit=>widget.initialAddress!=null;
  @override
  void initState(){
    super.initState();final a=widget.initialAddress??{};
    namaController=TextEditingController(text:a['nama']??'');phoneController=TextEditingController(text:a['phone']??'');kotaController=TextEditingController(text:a['kota']??'');kabController=TextEditingController(text:a['kabupaten']??'');kecController=TextEditingController(text:a['kecamatan']??'');kelController=TextEditingController(text:a['kelurahan']??'');detailController=TextEditingController(text:a['detail']??'');
  }
  @override
  void dispose(){namaController.dispose();phoneController.dispose();kotaController.dispose();kabController.dispose();kecController.dispose();kelController.dispose();detailController.dispose();super.dispose();}
  // Validasi field wajib lalu kembalikan data alamat ke halaman daftar.
  void _save(){
    final a={'nama':namaController.text.trim(),'phone':phoneController.text.trim(),'kota':kotaController.text.trim(),'kabupaten':kabController.text.trim(),'kecamatan':kecController.text.trim(),'kelurahan':kelController.text.trim(),'detail':detailController.text.trim()};
    if(a['nama']!.isEmpty||a['phone']!.isEmpty||a['detail']!.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Nama, nomor telepon, dan detail alamat wajib diisi.')));return;}
    Navigator.pop(context,{'address':a,'index':widget.addressIndex});
  }
  // Form penerima dan rincian lokasi, dipakai untuk tambah maupun edit.
  @override
  Widget build(BuildContext context)=>TintaPage(title:isEdit?'Ubah Alamat':'Tambah Alamat',subtitle:'Isi informasi penerima dan lokasi',child:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,28),children:[
    TintaCard(child:Column(children:[
      TintaField(label:'Nama Penerima',hint:'Nama lengkap',controller:namaController,icon:Icons.person_outline_rounded),
      TintaField(label:'Nomor Telepon',hint:'08xxxxxxxxxx',controller:phoneController,icon:Icons.phone_outlined,keyboardType:TextInputType.phone),
      TintaField(label:'Detail Alamat',hint:'Nama jalan, nomor rumah, RT/RW',controller:detailController,icon:Icons.home_outlined,maxLines:2),
      TintaField(label:'Kelurahan',hint:'Nama kelurahan',controller:kelController,icon:Icons.location_city_outlined),
      TintaField(label:'Kecamatan',hint:'Nama kecamatan',controller:kecController,icon:Icons.location_city_outlined),
      TintaField(label:'Kabupaten',hint:'Nama kabupaten',controller:kabController,icon:Icons.map_outlined),
      TintaField(label:'Kota',hint:'Nama kota',controller:kotaController,icon:Icons.location_on_outlined),
      SizedBox(width:double.infinity,child:TintaButton(label:'Simpan Alamat',icon:Icons.check_rounded,onPressed:_save)),
    ])),
  ]));
}
