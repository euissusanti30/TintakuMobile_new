import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../admin/admin_store.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../widgets/tinta_product_card.dart';
import '../produk/produk_page.dart';
import '../detail/detail_page.dart';
import '../keranjang/keranjang_page.dart';
import '../chat/chat_page.dart';
import '../notifikasi/notifikasi_page.dart';
import '../smart_ink_finder/smart_ink_finder_page.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final searchController = TextEditingController();
  final banners = ['assets/img/banner1.png','assets/img/banner2.png','assets/img/banner3.png','assets/img/banner4.png','assets/img/banner5.png'];
  List<Map<String,String>> get products => AdminStore.instance.products
      .where((p) => p['active'] == true)
      .take(4)
      .map((p) => {
        'name': p['name'] as String,
        'image': p['image'] as String,
        'price': tintaRupiah(p['price'] as int),
      }).toList();


  @override
  void dispose() { searchController.dispose(); super.dispose(); }

  void _openSearch() => Navigator.push(context, MaterialPageRoute(builder: (_) => ProdukPage(searchQuery: searchController.text.trim())));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.canvas,
    body: SafeArea(child: CustomScrollView(slivers: [
      SliverPadding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Image.asset('assets/img/logo_tintaku.png', width: 42, height: 44, fit: BoxFit.contain),
          const SizedBox(width: 10),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('TintaKu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: TintaColors.navy)),
            Text('Temukan tinta yang tepat untuk printermu', style: TextStyle(fontSize: 9, color: TintaColors.muted)),
          ])),
          TintaHeaderAction(
            icon: Icons.notifications_active_outlined,
            tooltip: 'Notifikasi',
            badge: '2',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifikasiPage())),
          ),
          TintaHeaderAction(
            icon: Icons.chat_bubble_outline_rounded,
            tooltip: 'Chat Admin',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage())),
          ),
          TintaHeaderAction(
            icon: Icons.shopping_bag_outlined,
            tooltip: 'Keranjang',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KeranjangPage())),
          ),
        ]),
        const SizedBox(height: 16),
        Text('Halo, ${isLoggedIn ? loggedInName.split(' ').first : 'Pelanggan'}! 👋', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: TintaColors.ink)),
        const SizedBox(height: 3),
        const Text('Mau cari tinta apa hari ini?', style: TextStyle(fontSize: 12, color: TintaColors.muted)),
        const SizedBox(height: 13),
        TextField(controller: searchController, onSubmitted: (_) => _openSearch(), decoration: InputDecoration(hintText: 'Cari tinta, printer, atau produk...', prefixIcon: const Icon(Icons.search_rounded, color: TintaColors.blue), suffixIcon: IconButton(onPressed: _openSearch, icon: const Icon(Icons.arrow_forward_rounded, color: TintaColors.blue)), contentPadding: const EdgeInsets.symmetric(vertical: 12))),
        const SizedBox(height: 18),
        SizedBox(
          height: 158,
          child: PageView.builder(
            itemCount: banners.length,
            controller: PageController(viewportFraction: .93),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  banners[i],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: TintaColors.pale,
                    child: const Center(child: Icon(Icons.local_offer_rounded, size: 46, color: TintaColors.blue)),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SmartInkFinderPage())),
          child: Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [TintaColors.navy, TintaColors.royal]), borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.manage_search_rounded, color: Colors.white, size: 28)),
              const SizedBox(width: 13),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Smart Ink Finder', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text('Temukan tinta yang cocok dengan tipe printermu', style: TextStyle(color: Colors.white70, fontSize: 10)),
              ])),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        const TintaSectionTitle('Pilih Merek Printer'),
        const SizedBox(height: 9),
        Row(children: [
          _brand(context, 'Canon', 'assets/img/brand/CANON.png'),
          const SizedBox(width: 9),
          _brand(context, 'Epson', 'assets/img/brand/EPSON.png'),
          const SizedBox(width: 9),
          _brand(context, 'HP', 'assets/img/brand/HP.png'),
        ]),
        const SizedBox(height: 20),
        TintaSectionTitle('Produk Terlaris', action: 'Lihat Semua', onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProdukPage()))),
      ]))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(20, 10, 20, 24), sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, i) {
          final p = products[i];
          final name=p['name']!, image=p['image']!, price=p['price']!;
          return _productCard(name,image,price);
        }, childCount: products.length),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 14, childAspectRatio: .69),
      )),
    ])),
    bottomNavigationBar: const CustomBottomNav(selectedIndex: 0),
  );

  Widget _brand(BuildContext context, String name, String asset) => Expanded(child: InkWell(
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProdukPage(searchQuery: name))),
    child: TintaCard(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8), child: Column(children: [
      SizedBox(height: 34, child: Image.asset(asset, fit: BoxFit.contain, errorBuilder: (_,__,___) => Text(name, style: const TextStyle(fontWeight: FontWeight.w900, color: TintaColors.blue)))),
      const SizedBox(height: 7), Text(name, style: const TextStyle(fontSize: 11, color: TintaColors.ink, fontWeight: FontWeight.w700)),
    ])),
  ));

  Widget _productCard(String name, String image, String price) => TintaProductCard(
    name: name,
    image: image,
    price: price,
    brand: name.toLowerCase().contains('epson') ? 'Epson' : name.toLowerCase().contains('canon') ? 'Canon' : 'HP',
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(
      namaProduk: name,
      harga: price,
      gambar: image,
      deskripsi: 'Tinta printer berkualitas untuk hasil cetak tajam dan konsisten.',
    ))),
  );
}
