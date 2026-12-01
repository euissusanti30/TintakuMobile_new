import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../admin/admin_store.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../widgets/tinta_product_card.dart';
import '../detail/detail_page.dart';

class ProdukPage extends StatefulWidget {
  const ProdukPage({super.key, this.initialCategory = 0, this.searchQuery = ''});
  final int initialCategory;
  final String searchQuery;
  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {
  late int selectedCategory;
  late final TextEditingController searchController;
  String searchText = '';
  final categories = ['Semua', 'Epson', 'HP', 'Canon'];
  List<Map<String,String>> get products => AdminStore.instance.products
      .where((p) => p['active'] == true)
      .map((p) => {
        'name': p['name'] as String,
        'image': p['image'] as String,
        'price': tintaRupiah(p['price'] as int),
        'brand': p['brand'] as String,
      }).toList();


  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory.clamp(0, 3).toInt();
    if (widget.initialCategory > 0 && widget.initialCategory <= 3) selectedCategory = widget.initialCategory;
    searchText = widget.searchQuery;
    searchController = TextEditingController(text: widget.searchQuery);
  }
  @override
  void dispose() { searchController.dispose(); super.dispose(); }

  List<Map<String,String>> get filtered {
    return products.where((p) {
      final categoryOk = selectedCategory == 0 || p['brand'] == categories[selectedCategory];
      final queryOk = searchText.isEmpty || ('${p['name']} ${p['brand']}').toLowerCase().contains(searchText.toLowerCase());
      return categoryOk && queryOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Katalog Produk',
    subtitle: '${filtered.length} produk tersedia',
    showBack: false,
    bottomNavigationBar: const CustomBottomNav(selectedIndex: 2),
    child: Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 12), child: Column(children: [
      TextField(controller: searchController, onChanged: (v) => setState(() => searchText = v), decoration: InputDecoration(hintText: 'Cari nama tinta atau merek...', prefixIcon: const Icon(Icons.search_rounded, color: TintaColors.blue), suffixIcon: searchText.isEmpty ? null : IconButton(onPressed: () { searchController.clear(); setState(() => searchText = ''); }, icon: const Icon(Icons.close_rounded)))),
      const SizedBox(height: 14),
      SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: List.generate(categories.length, (i) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(categories[i]), selected: selectedCategory == i, onSelected: (_) => setState(() => selectedCategory = i), selectedColor: TintaColors.blue, labelStyle: TextStyle(color: selectedCategory == i ? Colors.white : TintaColors.ink, fontWeight: FontWeight.w700, fontSize: 11), backgroundColor: Colors.white, side: const BorderSide(color: TintaColors.line)))))),
      const SizedBox(height: 14),
      Expanded(child: filtered.isEmpty ? tintaEmpty(Icons.search_off_rounded, 'Produk tidak ditemukan', 'Coba kata kunci atau merek printer yang lain.') : GridView.builder(itemCount: filtered.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .69), itemBuilder: (_, i) {
        final p=filtered[i]; final name=p['name']!, image=p['image']!, price=p['price']!;
        return TintaProductCard(
          name: name,
          image: image,
          price: price,
          brand: p['brand']!,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(
            namaProduk: name,
            harga: price,
            gambar: image,
            deskripsi: 'Tinta ${p['brand']} original untuk kebutuhan cetak harian.',
          ))),
        );
      })),
    ])),
  );
}
