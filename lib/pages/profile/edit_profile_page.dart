// Form untuk memperbarui informasi dan foto profil pengguna.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/tintaku_ui.dart';
import '../../widgets/custom_bottom_nav.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState()=>_EditProfilePageState();
}
class _EditProfilePageState extends State<EditProfilePage> {
  Uint8List? image=loggedInProfileImage;
  late final TextEditingController nameController,emailController,phoneController;
  @override
  void initState(){super.initState();nameController=TextEditingController(text:loggedInName);emailController=TextEditingController(text:loggedInEmail);phoneController=TextEditingController(text:loggedInPhone);}
  @override
  void dispose(){nameController.dispose();emailController.dispose();phoneController.dispose();super.dispose();}
  // Memilih foto profil dari galeri perangkat.
  Future<void> _pick() async {
    try{final file=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:85);if(file!=null){image=await file.readAsBytes();if(mounted)setState((){});}}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Foto tidak dapat dibuka.')));}
  }
  // Validasi dan simpan perubahan data profil.
  void _save(){
    final n=nameController.text.trim(),e=emailController.text.trim();
    if(n.isEmpty||!e.contains('@')){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Nama dan email harus diisi dengan benar.')));return;}
    final old=loggedInEmail;for(final u in registeredUsers){if(u['email']==old){u['nama']=n;u['email']=e;}}
    loggedInName=n;loggedInEmail=e;loggedInPhone=phoneController.text.trim();loggedInProfileImage=image;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Profil berhasil diperbarui.')));Navigator.pop(context);
  }
  // Foto profil dan field data akun.
  @override
  Widget build(BuildContext context)=>TintaPage(title:'Edit Profil',subtitle:'Perbarui informasi akun kamu',child:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,28),children:[
    TintaCard(child:Column(children:[
      InkWell(onTap:_pick,child:Stack(children:[CircleAvatar(radius:48,backgroundColor:TintaColors.pale,backgroundImage:image==null?null:MemoryImage(image!),child:image==null?const Icon(Icons.person_rounded,size:52,color:TintaColors.blue):null),Positioned(right:0,bottom:0,child:Container(width:30,height:30,decoration:const BoxDecoration(color:TintaColors.blue,shape:BoxShape.circle),child:const Icon(Icons.camera_alt_rounded,color:Colors.white,size:16)))])),
      const SizedBox(height:20),
      TintaField(label:'Nama Lengkap',hint:'Nama kamu',controller:nameController,icon:Icons.person_outline_rounded),
      TintaField(label:'Email',hint:'nama@email.com',controller:emailController,icon:Icons.mail_outline_rounded,keyboardType:TextInputType.emailAddress),
      TintaField(label:'Nomor Telepon',hint:'08xxxxxxxxxx',controller:phoneController,icon:Icons.phone_outlined,keyboardType:TextInputType.phone),
      SizedBox(width:double.infinity,child:TintaButton(label:'Simpan Perubahan',icon:Icons.check_rounded,onPressed:_save)),
    ])),
  ]));
}
