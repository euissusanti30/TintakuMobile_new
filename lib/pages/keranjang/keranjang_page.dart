import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../models/favorite_store.dart';
import '../checkout/checkout_page.dart';
import '../login/login_page.dart';

List<Map<String, dynamic>> globalCartItems = [];
List<Map<String, dynamic>> globalCheckoutItems = [];
List<Map<String, dynamic>> globalOrderHistory = [];

class KeranjangPage extends StatefulWidget {
  const KeranjangPage({super.key});
  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  bool editMode = false;
  List<Map<String,dynamic>> get selected => globalCartItems.where((e) => e['dipilih'] == true).toList();
  int get total => selected.fold(0, (sum,e) => sum + (e['harga'] as int) * (e['jumlah'] as int));
  String rupiah(int n) => n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  void _checkout() {
    if (!isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login terlebih dahulu untuk checkout.')));
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage()));
      return;
    }
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih produk yang ingin dibeli.')));
      return;
    }
    globalCheckoutItems = selected.map((e) => Map<String,dynamic>.from(e)).toList();
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutPage())).then((_) { if (mounted) setState(() {}); });
  }

  void _removeSelected() => setState(() => globalCartItems.removeWhere((e) => e['dipilih'] == true));
  void _moveFavorite() {
    for (final e in selected) {
      if (!isFavorite(e['nama'])) {
        globalFavorites.add({'nama':e['nama'], 'gambar':e['gambar'], 'harga':e['harga']});
      }
    }
    setState(() { globalCartItems.removeWhere((e) => e['dipilih'] == true); editMode = false; });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk dipindahkan ke favorit.')));
  }

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Keranjang',
    subtitle: '${globalCartItems.length} produk di keranjang',
    showBack: false,
    bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
      if (globalCartItems.isNotEmpty) Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: TintaColors.line))),
        child: Column(children: [
          Row(children: [
            Expanded(child: Row(children: [
              Checkbox(value: globalCartItems.isNotEmpty && globalCartItems.every((e) => e['dipilih'] == true), onChanged: (v) => setState(() { for (final e in globalCartItems) { e['dipilih'] = v ?? false; } })),
              const Text('Pilih semua', style: TextStyle(fontSize: 12, color: TintaColors.muted)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('Total belanja', style: TextStyle(color: TintaColors.muted, fontSize: 10)),
              Text(tintaRupiah(total), style: const TextStyle(color: TintaColors.blue, fontSize: 18, fontWeight: FontWeight.w900)),
            ]),
          ]),
          const SizedBox(height: 8),
          if (!editMode) SizedBox(width: double.infinity, child: TintaButton(label: 'Checkout (${selected.length})', icon: Icons.arrow_forward_rounded, onPressed: selected.isEmpty ? null : _checkout))
          else Row(children: [
            Expanded(child: TintaButton(label: 'Pindah ke Favorit', compact: true, outlined: true, onPressed: selected.isEmpty ? null : _moveFavorite)),
            const SizedBox(width: 10),
            Expanded(child: TintaButton(label: 'Hapus Pilihan', compact: true, onPressed: selected.isEmpty ? null : _removeSelected)),
          ]),
        ]),
      ),
      const CustomBottomNav(selectedIndex: 1),
    ]),
    actions: [if (globalCartItems.isNotEmpty) TextButton(onPressed: () => setState(() => editMode = !editMode), child: Text(editMode ? 'Selesai' : 'Edit', style: const TextStyle(color: TintaColors.blue, fontWeight: FontWeight.w800)))],
    child: globalCartItems.isEmpty ? tintaEmpty(Icons.shopping_bag_outlined, 'Keranjang masih kosong', 'Produk yang kamu tambahkan akan tampil di sini.') : ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
      itemCount: globalCartItems.length,
      separatorBuilder: (_,__) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final e=globalCartItems[i];
        final price=e['harga'] as int;
        final qty=e['jumlah'] as int;
        return TintaCard(padding: const EdgeInsets.all(12), child: Row(children: [
          Checkbox(value: e['dipilih'] == true, onChanged: (v) => setState(() => e['dipilih'] = v ?? false)),
          Container(width: 76, height: 82, padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: TintaColors.canvas, borderRadius: BorderRadius.circular(14)), child: Image.asset(e['gambar'], fit: BoxFit.contain, errorBuilder: (_,__,___) => const Icon(Icons.inventory_2_outlined, color: TintaColors.blue))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e['nama'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: TintaColors.ink)),
            const SizedBox(height: 6),
            Text(tintaRupiah(price), style: const TextStyle(color: TintaColors.blue, fontWeight: FontWeight.w900, fontSize: 13)),
            const SizedBox(height: 8),
            Row(children: [
              _qtyButton(Icons.remove, () => setState(() { if (qty > 1) e['jumlah'] = qty-1; })),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.w800))),
              _qtyButton(Icons.add, () => setState(() => e['jumlah'] = qty+1)),
              const Spacer(),
              IconButton(onPressed: () => setState(() => globalCartItems.removeAt(i)), icon: const Icon(Icons.delete_outline_rounded, color: TintaColors.red), iconSize: 19, visualDensity: VisualDensity.compact),
            ]),
          ])),
        ]));
      },
    ),
  );

  Widget _qtyButton(IconData icon, VoidCallback onTap) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8), child: Container(width: 27, height: 27, decoration: BoxDecoration(color: TintaColors.pale, borderRadius: BorderRadius.circular(8)), child: Icon(icon, size: 15, color: TintaColors.blue)));
}
