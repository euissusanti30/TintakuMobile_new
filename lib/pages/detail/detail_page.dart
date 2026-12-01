import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../models/favorite_store.dart';
import '../../widgets/favorite_button.dart';

import '../keranjang/keranjang_page.dart';
import '../checkout/checkout_page.dart';
import '../chat/chat_page.dart';
import '../login/login_page.dart';

class DetailPage extends StatelessWidget {
  final String namaProduk;
  final String deskripsi;
  final String harga;
  final String gambar;
  const DetailPage({super.key, required this.namaProduk, required this.deskripsi, required this.harga, required this.gambar});

  int get _price => int.tryParse(harga.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  void _addCart(BuildContext context, {bool buyNow = false}) {
    final index = globalCartItems.indexWhere((e) => e['nama'] == namaProduk);
    if (index >= 0) {
      globalCartItems[index]['jumlah'] = (globalCartItems[index]['jumlah'] as int) + 1;
      globalCartItems[index]['dipilih'] = true;
    } else {
      globalCartItems.add({'nama': namaProduk, 'gambar': gambar, 'harga': _price, 'jumlah': 1, 'dipilih': true});
    }
    if (buyNow) {
      globalCheckoutItems = [Map<String,dynamic>.from(globalCartItems.firstWhere((e) => e['nama'] == namaProduk))];
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutPage()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk ditambahkan ke keranjang.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.canvas,
    appBar: AppBar(
      title: const Text('Detail Produk', style: TextStyle(fontWeight: FontWeight.w800)),
      actions: [
        FavoriteButton(nama: namaProduk, gambar: gambar, harga: _price, inactiveColor: TintaColors.navy),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 14),
          child: TintaHeaderAction(
            icon: Icons.shopping_bag_outlined,
            tooltip: 'Keranjang',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KeranjangPage())),
          ),
        ),
      ],
    ),
    body: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TintaCard(padding: const EdgeInsets.all(12), child: Container(height: 250, width: double.infinity, padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFF8FAFE), borderRadius: BorderRadius.circular(16)), child: Hero(tag: namaProduk, child: Image.asset(gambar, fit: BoxFit.contain, errorBuilder: (_,__,___) => const Icon(Icons.inventory_2_outlined, color: TintaColors.blue, size: 90))))),
      const SizedBox(height: 16),
      TintaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const TintaStatus('Produk tersedia'),
        const SizedBox(height: 10),
        Text(namaProduk, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: TintaColors.ink)),
        const SizedBox(height: 8),
        const Row(children: [Icon(Icons.star_rounded, color: Color(0xFFFFB323), size: 18), SizedBox(width: 4), Text('4.8', style: TextStyle(fontWeight: FontWeight.w800)), SizedBox(width: 6), Text('(12 ulasan)', style: TextStyle(color: TintaColors.muted, fontSize: 11))]),
        const SizedBox(height: 12),
        Text(harga, style: const TextStyle(color: TintaColors.blue, fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        const Divider(color: TintaColors.line),
        const Text('Deskripsi Produk', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const SizedBox(height: 7),
        Text(deskripsi, style: const TextStyle(color: TintaColors.muted, fontSize: 12, height: 1.55)),
      ])),
      const SizedBox(height: 14),
      TintaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Keunggulan TintaKu', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        const Row(children: [
          Expanded(child: _Benefit(icon: Icons.verified_user_outlined, title: 'Produk original')),
          Expanded(child: _Benefit(icon: Icons.local_shipping_outlined, title: 'Pengiriman aman')),
          Expanded(child: _Benefit(icon: Icons.support_agent_rounded, title: 'Bantuan admin')),
        ]),
      ])),
      const SizedBox(height: 14),
      TintaCard(child: Row(children: [
        const CircleAvatar(backgroundColor: TintaColors.pale, child: Icon(Icons.support_agent_rounded, color: TintaColors.blue)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Butuh bantuan memilih tinta?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), Text('Tanya admin TintaKu', style: TextStyle(fontSize: 11, color: TintaColors.muted))])),
        IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage())), icon: const Icon(Icons.arrow_forward_rounded, color: TintaColors.blue)),
      ])),
    ])),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: TintaColors.line)),
          boxShadow: [BoxShadow(color: Color(0x0A0B2F70), blurRadius: 14, offset: Offset(0, -4))],
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => _addCart(context),
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                  label: const Text('Keranjang', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TintaColors.blue,
                    side: const BorderSide(color: TintaColors.blue, width: 1.3),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _addCart(context, buyNow: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TintaColors.blue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('Beli Sekarang', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Benefit extends StatelessWidget {
  final IconData icon; final String title;
  const _Benefit({required this.icon, required this.title});
  @override
  Widget build(BuildContext context) => Column(children: [Icon(icon, color: TintaColors.blue, size: 24), const SizedBox(height: 6), Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9, color: TintaColors.muted, fontWeight: FontWeight.w600))]);
}
