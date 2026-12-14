// Mengelola isi keranjang, jumlah barang, dan ringkasan harga.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/tintaku_ui.dart';
import '../../providers/auth_provider.dart';
import '../../models/favorite_store.dart';
import '../checkout/checkout_page.dart';
import '../login/login_page.dart';

List<Map<String, dynamic>> globalCartItems = [];
List<Map<String, dynamic>> globalCheckoutItems = [];

class KeranjangPage extends StatefulWidget {
  const KeranjangPage({super.key});
  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  bool editMode = false;
  // ───────────── Hitungan ─────────────
  List<Map<String, dynamic>> get selected =>
      globalCartItems.where((e) => e['dipilih'] == true).toList();

  int get subtotal => selected.fold(
    0,
    (sum, e) => sum + (e['harga'] as int) * (e['jumlah'] as int),
  );

  int get total => subtotal;

  int get selectedQty =>
      selected.fold(0, (sum, e) => sum + (e['jumlah'] as int));

  bool get allSelected =>
      globalCartItems.isNotEmpty &&
      globalCartItems.every((e) => e['dipilih'] == true);

  // ───────────── Aksi ─────────────
  void _snack(String msg, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          action: action,
        ),
      );
  }

  void _checkout() {
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isLoggedIn) {
      _snack('Login terlebih dahulu untuk checkout.');
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }
    if (selected.isEmpty) {
      _snack('Pilih produk yang ingin dibeli.');
      return;
    }
    HapticFeedback.mediumImpact();
    globalCheckoutItems = selected
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutPage()),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _removeSelected() {
    HapticFeedback.selectionClick();
    setState(() => globalCartItems.removeWhere((e) => e['dipilih'] == true));
  }

  void _moveFavorite() {
    for (final e in selected) {
      if (!isFavorite(e['nama'])) {
        globalFavorites.add({
          'product_id': e['product_id'] ?? e['id'] ?? e['productId'],
          'nama': e['nama'],
          'gambar': e['gambar'],
          'harga': e['harga'],
        });
      }
    }
    setState(() {
      globalCartItems.removeWhere((e) => e['dipilih'] == true);
      editMode = false;
    });
    _snack('Produk dipindahkan ke favorit.');
  }

  void _toggleFavorite(Map<String, dynamic> e) {
    HapticFeedback.selectionClick();
    setState(() {
      if (isFavorite(e['nama'])) {
        globalFavorites.removeWhere((f) => f['nama'] == e['nama']);
      } else {
        globalFavorites.add({
          'product_id': e['product_id'] ?? e['id'] ?? e['productId'],
          'nama': e['nama'],
          'gambar': e['gambar'],
          'harga': e['harga'],
        });
      }
    });
  }

  void _removeWithUndo(int index) {
    final removed = globalCartItems[index];
    HapticFeedback.mediumImpact();
    setState(() => globalCartItems.removeAt(index));
    _snack(
      'Produk dihapus dari keranjang.',
      action: SnackBarAction(
        label: 'URUNGKAN',
        onPressed: () => setState(() {
          final i = index.clamp(0, globalCartItems.length);
          globalCartItems.insert(i, removed);
        }),
      ),
    );
  }

  // ───────────── Build ─────────────
  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Keranjang',
    subtitle: '${globalCartItems.length} produk di keranjang',
    extendBody: true,
    bottomNavigationBar: globalCartItems.isNotEmpty ? _bottomBar() : null,
    actions: [
      if (globalCartItems.isNotEmpty)
        TextButton(
          onPressed: () => setState(() => editMode = !editMode),
          child: Text(
            editMode ? 'Selesai' : 'Edit',
            style: const TextStyle(
              color: TintaColors.blue,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
    ],
    child: globalCartItems.isEmpty
        ? tintaEmpty(
            Icons.shopping_bag_outlined,
            'Keranjang masih kosong',
            'Produk yang kamu tambahkan akan tampil di sini.',
          )
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
            physics: const BouncingScrollPhysics(),
            itemCount: globalCartItems.length + 1,
            itemBuilder: (context, i) {
              if (i == globalCartItems.length) return _summaryCard();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _cartItem(i),
              );
            },
          ),
  );

  // ───────────── Kartu produk ─────────────
  Widget _cartItem(int i) {
    final e = globalCartItems[i];
    final price = e['harga'] as int;
    final qty = e['jumlah'] as int;
    final picked = e['dipilih'] == true;
    final fav = isFavorite(e['nama']);

    return Dismissible(
      key: ObjectKey(e),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeWithUndo(i),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF8A8A), TintaColors.red],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: picked
                ? TintaColors.blue.withValues(alpha: .45)
                : Colors.transparent,
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: TintaColors.blue.withValues(alpha: picked ? .14 : .06),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Checkbox(
              value: picked,
              activeColor: TintaColors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              onChanged: (v) => setState(() => e['dipilih'] = v ?? false),
            ),
            Container(
              width: 76,
              height: 82,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [TintaColors.canvas, TintaColors.pale],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Image.asset(
                e['gambar'],
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.inventory_2_outlined,
                  color: TintaColors.blue,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          e['nama'],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                            color: TintaColors.ink,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _toggleFavorite(e),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            fav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 19,
                            color: fav ? TintaColors.red : TintaColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    tintaRupiah(price),
                    style: const TextStyle(
                      color: TintaColors.blue,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                  if (qty > 1)
                    Text(
                      'Subtotal ${tintaRupiah(price * qty)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: TintaColors.muted,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _qtyStepper(e, qty),
                      const Spacer(),
                      InkWell(
                        onTap: () => _removeWithUndo(i),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: TintaColors.red.withValues(alpha: .09),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: TintaColors.red,
                            size: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyStepper(Map<String, dynamic> e, int qty) => Container(
    decoration: BoxDecoration(
      color: TintaColors.canvas,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: TintaColors.line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _qtyButton(Icons.remove, qty > 1, () {
          HapticFeedback.selectionClick();
          setState(() => e['jumlah'] = qty - 1);
        }),
        SizedBox(
          width: 30,
          child: Text(
            '$qty',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: TintaColors.ink,
            ),
          ),
        ),
        _qtyButton(Icons.add, true, () {
          HapticFeedback.selectionClick();
          setState(() => e['jumlah'] = qty + 1);
        }),
      ],
    ),
  );

  Widget _qtyButton(IconData icon, bool enabled, VoidCallback onTap) => InkWell(
    onTap: enabled ? onTap : null,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 16,
        color: enabled
            ? TintaColors.blue
            : TintaColors.muted.withValues(alpha: .5),
      ),
    ),
  );

  // ───────────── Ringkasan ─────────────
  Widget _summaryCard() => Container(
    margin: const EdgeInsets.only(top: 2),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: TintaColors.blue.withValues(alpha: .08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1, color: TintaColors.line),
        const SizedBox(height: 12),
        _row('Subtotal ($selectedQty barang)', tintaRupiah(subtotal)),
        const SizedBox(height: 8),
        _row('Ongkir', 'Dihitung di checkout'),
        const SizedBox(height: 12),
        const Divider(height: 1, color: TintaColors.line),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text(
              'Total',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: TintaColors.ink,
              ),
            ),
            const Spacer(),
            Text(
              tintaRupiah(total),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: TintaColors.blue,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _row(String l, String r, {Color? color}) => Row(
    children: [
      Text(l, style: const TextStyle(fontSize: 12, color: TintaColors.muted)),
      const Spacer(),
      Text(
        r,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color ?? TintaColors.ink,
        ),
      ),
    ],
  );

  // ───────────── Bar bawah ─────────────
  Widget _bottomBar() => Container(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: TintaColors.blue.withValues(alpha: .14),
          blurRadius: 24,
          offset: const Offset(0, -8),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() {
                  final v = !allSelected;
                  for (final e in globalCartItems) {
                    e['dipilih'] = v;
                  }
                }),
                child: Row(
                  children: [
                    Checkbox(
                      value: allSelected,
                      activeColor: TintaColors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onChanged: (v) => setState(() {
                        for (final e in globalCartItems) {
                          e['dipilih'] = v ?? false;
                        }
                      }),
                    ),
                    const Text(
                      'Semua',
                      style: TextStyle(fontSize: 12, color: TintaColors.muted),
                    ),
                  ],
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Total belanja',
                  style: TextStyle(color: TintaColors.muted, fontSize: 10),
                ),
                Text(
                  tintaRupiah(total),
                  style: const TextStyle(
                    color: TintaColors.blue,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (!editMode)
          _checkoutButton()
        else
          Row(
            children: [
              Expanded(
                child: TintaButton(
                  label: 'Pindah ke Favorit',
                  compact: true,
                  outlined: true,
                  onPressed: selected.isEmpty ? null : _moveFavorite,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TintaButton(
                  label: 'Hapus Pilihan',
                  compact: true,
                  onPressed: selected.isEmpty ? null : _removeSelected,
                ),
              ),
            ],
          ),
      ],
    ),
  );

  Widget _checkoutButton() {
    final enabled = selected.isNotEmpty;
    return Opacity(
      opacity: enabled ? 1 : .5,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [TintaColors.navy, TintaColors.blue],
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: TintaColors.blue.withValues(alpha: .35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? _checkout : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Checkout (${selected.length})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
