import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../admin/admin_pages.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../login/login_page.dart';
import '../riwayat/riwayat_page.dart';
import '../keranjang/keranjang_page.dart';
import '../address/address_list_page.dart';
import '../../models/address_store.dart';
import 'edit_profile_page.dart';
import '../favorit/favorit_page.dart';
import '../../models/favorite_store.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState()=>_ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  void _deleteAccount() {
    showDialog(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Hapus akun?'),
      content:const Text('Data lokal akun, alamat, dan keranjang akan dihapus dari sesi aplikasi ini.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),ElevatedButton(onPressed:(){
        registeredUsers.removeWhere((u)=>u['email']==loggedInEmail);
        globalAddresses.clear(); globalSelectedAddress=-1; globalCartItems.clear(); globalFavorites.clear();
        loggedInName=''; loggedInEmail=''; loggedInPhone=''; loggedInProfileImage=null; isLoggedIn=false;
        Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const LoginPage()),(r)=>false);
      },child:const Text('Hapus Akun'))],
    ));
  }

  void _logout() {
    showDialog(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Keluar dari akun?'),
      content:const Text('Kamu perlu login kembali untuk melakukan checkout.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),ElevatedButton(onPressed:(){isLoggedIn=false;Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const LoginPage()),(r)=>false);},child:const Text('Keluar'))],
    ));
  }

  @override
  Widget build(BuildContext context)=>TintaPage(
    title:'Profil Saya',
    subtitle:'Kelola akun dan preferensi',
    showBack:false,
    bottomNavigationBar:const CustomBottomNav(selectedIndex:4),
    child:ListView(padding:const EdgeInsets.fromLTRB(18,6,18,24),children:[
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[TintaColors.navy,TintaColors.royal]),borderRadius:BorderRadius.circular(24)),child:Column(children:[
        CircleAvatar(radius:38,backgroundColor:Colors.white,backgroundImage:loggedInProfileImage==null?null:MemoryImage(loggedInProfileImage!),child:loggedInProfileImage==null?const Icon(Icons.person_rounded,size:42,color:TintaColors.blue):null),
        const SizedBox(height:12),
        Text(isLoggedIn?loggedInName:'Pelanggan TintaKu',style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900)),
        const SizedBox(height:4),
        Text(isLoggedIn?loggedInEmail:'Login untuk mengelola akun',style:const TextStyle(color:Colors.white70,fontSize:11)),
        const SizedBox(height:14),
        if(isLoggedIn)OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const EditProfilePage())).then((_)=>setState((){})),icon:const Icon(Icons.edit_outlined,size:16),label:const Text('Edit Profil'),style:OutlinedButton.styleFrom(foregroundColor:Colors.white,side:const BorderSide(color:Colors.white70)))
        else ElevatedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const LoginPage())),child:const Text('Login / Daftar')),
      ])),
      const SizedBox(height:18),
      const TintaSectionTitle('Aktivitas Belanja'),
      TintaCard(padding:const EdgeInsets.symmetric(vertical:8),child:Column(children:[
        _menu(Icons.print_outlined,'Printer Saya','Kelola daftar printer',()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Daftar printer akan tersedia pada pembaruan berikutnya.')))),
        _divider(),
        _menu(Icons.favorite_border_rounded,'Produk Favorit','${globalFavorites.length} produk tersimpan',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const FavoritPage()))),
        _divider(),
        _menu(Icons.receipt_long_outlined,'Riwayat Pesanan','Lihat transaksi sebelumnya',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const RiwayatPage()))),
        _divider(),
        _menu(Icons.shopping_bag_outlined,'Keranjang','Lanjutkan belanja',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const KeranjangPage()))),
        _divider(),
        _menu(Icons.location_on_outlined,'Alamat Saya','${globalAddresses.length} alamat tersimpan',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AddressListPage())).then((_)=>setState((){}))),
      ])),
      const SizedBox(height:18),
      const TintaSectionTitle('Bantuan & Pengaturan'),
      TintaCard(padding:const EdgeInsets.symmetric(vertical:8),child:Column(children:[
        _menu(Icons.help_outline_rounded,'Pusat Bantuan','Pertanyaan dan dukungan',()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pusat bantuan lokal.')))),
        _divider(),
        _menu(Icons.settings_outlined,'Pengaturan Akun','Preferensi aplikasi',()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pengaturan akun.')))),
        _divider(),
        _menu(Icons.admin_panel_settings_outlined,'Panel Admin','Masuk ke pengelolaan toko',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdminWelcomePage()))),
      ])),
      const SizedBox(height:18),
      TintaButton(label:isLoggedIn?'Keluar dari Akun':'Masuk ke Akun',icon:isLoggedIn?Icons.logout_rounded:Icons.login_rounded,outlined:!isLoggedIn,onPressed:isLoggedIn?_logout:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const LoginPage()))),
      if(isLoggedIn)...[const SizedBox(height:8),SizedBox(width:double.infinity,child:TextButton.icon(onPressed:_deleteAccount,icon:const Icon(Icons.delete_outline_rounded,color:TintaColors.red),label:const Text('Hapus Akun',style:TextStyle(color:TintaColors.red,fontWeight:FontWeight.w700))))],
    ]),
  );

  Widget _menu(IconData icon,String title,String subtitle,VoidCallback action)=>ListTile(
    onTap:action,
    leading:Container(width:40,height:40,decoration:BoxDecoration(color:TintaColors.pale,borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:TintaColors.blue,size:20)),
    title:Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),
    subtitle:Text(subtitle,style:const TextStyle(fontSize:10,color:TintaColors.muted)),
    trailing:const Icon(Icons.chevron_right_rounded,color:TintaColors.muted),
  );
  Widget _divider()=>const Divider(height:1,indent:54,color:TintaColors.line);
}
