import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../models/address_store.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../address/add_edit_address_page.dart';
import '../address/address_list_page.dart';
import '../payment/payment_page.dart';
import '../login/login_page.dart';
import '../keranjang/keranjang_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String courier = 'JNE Reguler';
  static const int shipping = 15000;
  int discount = 0;
  final voucherController = TextEditingController();
  List<Map<String,dynamic>> get items => globalCheckoutItems;
  int get subtotal => items.fold(0, (s,e) => s + (e['harga'] as int)*(e['jumlah'] as int));
  int get total => subtotal + shipping - discount;
  Map<String,String>? get address => globalSelectedAddress >= 0 && globalSelectedAddress < globalAddresses.length ? globalAddresses[globalSelectedAddress] : null;

  @override
  void dispose() { voucherController.dispose(); super.dispose(); }

  Future<void> _addAddress() async {
    final result = await Navigator.push<Map<String,dynamic>>(context, MaterialPageRoute(builder: (_) => const AddEditAddressPage()));
    if (result == null || !mounted) return;
    setState(() { globalAddresses.add(Map<String,String>.from(result['address'])); globalSelectedAddress = globalAddresses.length-1; });
  }

  Future<void> _chooseAddress() async {
    final index = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => const AddressListPage(selectMode: true)));
    if (index != null && mounted) setState(() => globalSelectedAddress = index);
  }

  void _applyVoucher() {
    if (voucherController.text.trim().toUpperCase() == 'TINTAKU10') {
      setState(() => discount = 10000);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Voucher TINTAKU10 berhasil digunakan.')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode voucher tidak valid. Coba TINTAKU10.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoggedIn) {
      return Scaffold(body: Center(child: TintaButton(label: 'Login untuk melanjutkan', onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())))));
    }
    return TintaPage(
      title: 'Checkout',
      subtitle: 'Periksa pesanan sebelum pembayaran',
      child: ListView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 110), children: [
        Row(children: const [
          _StepItem(number:'1',title:'Keranjang',done:true), Expanded(child: Divider(color:TintaColors.blue)), _StepItem(number:'2',title:'Checkout',done:true), Expanded(child: Divider()), _StepItem(number:'3',title:'Bayar'),
        ]),
        const SizedBox(height: 20),
        TintaSectionTitle('Alamat Pengiriman', action: address == null ? 'Tambah' : 'Ubah', onAction: address == null ? _addAddress : _chooseAddress),
        TintaCard(child: address == null ? InkWell(onTap: _addAddress, child: const Row(children: [Icon(Icons.add_location_alt_outlined, color: TintaColors.blue), SizedBox(width: 10), Expanded(child: Text('Tambahkan alamat pengiriman', style: TextStyle(color: TintaColors.blue, fontWeight: FontWeight.w700))), Icon(Icons.chevron_right_rounded)])) : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.location_on_outlined, color: TintaColors.blue, size: 24), const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(address!['nama'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(address!['phone'] ?? '', style: const TextStyle(color: TintaColors.muted, fontSize: 11)),
            const SizedBox(height: 5),
            Text(formatFullAddress(address!), style: const TextStyle(fontSize: 11, height: 1.4)),
          ])),
        ])),
        const SizedBox(height: 18),
        const TintaSectionTitle('Produk yang Dibeli'),
        TintaCard(child: Column(children: items.map((e) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
          Container(width: 54,height: 58,padding: const EdgeInsets.all(4),decoration: BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(10)),child:Image.asset(e['gambar'],fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.inventory_2_outlined))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e['nama'],style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700)),Text('${e['jumlah']} produk',style:const TextStyle(fontSize:10,color:TintaColors.muted))])),
          Text(tintaRupiah((e['harga'] as int)*(e['jumlah'] as int)),style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800)),
        ]))).toList())),
        const SizedBox(height: 18),
        const TintaSectionTitle('Metode Pengiriman'),
        TintaCard(child: Column(children: [
          RadioListTile<String>(contentPadding: EdgeInsets.zero, value:'JNE Reguler', groupValue:courier, onChanged:(v)=>setState(()=>courier=v!), title:const Text('JNE Reguler',style:TextStyle(fontWeight:FontWeight.w700,fontSize:12)), subtitle:const Text('Estimasi 2–3 hari • Rp 15.000',style:TextStyle(fontSize:10)), secondary:const Icon(Icons.local_shipping_outlined,color:TintaColors.blue)),
          const Divider(height:1),
          RadioListTile<String>(contentPadding: EdgeInsets.zero, value:'J&T Express', groupValue:courier, onChanged:(v)=>setState(()=>courier=v!), title:const Text('J&T Express',style:TextStyle(fontWeight:FontWeight.w700,fontSize:12)), subtitle:const Text('Estimasi 1–2 hari • Rp 15.000',style:TextStyle(fontSize:10)), secondary:const Icon(Icons.delivery_dining_outlined,color:TintaColors.blue)),
        ])),
        const SizedBox(height: 18),
        const TintaSectionTitle('Voucher'),
        Row(children: [Expanded(child: TextField(controller:voucherController,decoration:const InputDecoration(hintText:'Masukkan kode voucher',prefixIcon:Icon(Icons.confirmation_number_outlined)))), const SizedBox(width:8), TintaButton(label:'Gunakan',compact:true,outlined:true,onPressed:_applyVoucher)]),
        const SizedBox(height: 18),
        const TintaSectionTitle('Ringkasan Belanja'),
        TintaCard(child: Column(children: [
          _summary('Total Produk',tintaRupiah(subtotal)),
          _summary('Ongkos Kirim',tintaRupiah(shipping)),
          _summary('Diskon',discount==0?'-':'-${tintaRupiah(discount)}'),
          const Divider(height:20),
          _summary('Total Pembayaran',tintaRupiah(total),bold:true),
        ])),
      ]),
      floatingActionButton: null,
      bottomNavigationBar: SafeArea(top: false, child: Container(padding: const EdgeInsets.fromLTRB(18,12,18,12),decoration:const BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:TintaColors.line))),child:Row(children:[
        Expanded(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Total Pembayaran',style:TextStyle(fontSize:10,color:TintaColors.muted)),Text(tintaRupiah(total),style:const TextStyle(fontWeight:FontWeight.w900,color:TintaColors.blue,fontSize:17))])),
        const SizedBox(width:12),
        Expanded(child:TintaButton(label:'Lanjut Bayar',icon:Icons.arrow_forward_rounded,onPressed:items.isEmpty || address==null ? null : () => Navigator.push(context,MaterialPageRoute(builder:(_)=>PaymentPage(orderItems:items,totalAmount:total,kurir:courier,ongkir:shipping,diskon:discount,deliveryAddress:address))))),
      ]))),
    );
  }

  Widget _summary(String label,String value,{bool bold=false}) => Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[Expanded(child:Text(label,style:TextStyle(fontSize:12,color:bold?TintaColors.ink:TintaColors.muted,fontWeight:bold?FontWeight.w800:FontWeight.w500))),Text(value,style:TextStyle(fontSize:12,fontWeight:bold?FontWeight.w900:FontWeight.w600,color:bold?TintaColors.blue:TintaColors.ink))]));
}

class _StepItem extends StatelessWidget {
  final String number,title; final bool done;
  const _StepItem({required this.number,required this.title,this.done=false});
  @override
  Widget build(BuildContext context)=>Column(children:[CircleAvatar(radius:15,backgroundColor:done?TintaColors.blue:TintaColors.line,child:Text(number,style:TextStyle(color:done?Colors.white:TintaColors.muted,fontSize:11,fontWeight:FontWeight.w800))),const SizedBox(height:5),Text(title,style:TextStyle(fontSize:9,color:done?TintaColors.blue:TintaColors.muted,fontWeight:FontWeight.w700))]);
}
