// Menampilkan detail produk dan menyediakan aksi favorit atau pembelian.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/tintaku_ui.dart';
import '../../widgets/favorite_button.dart';

import '../keranjang/keranjang_page.dart';
import '../checkout/checkout_page.dart';
import '../chat/chat_page.dart';

class DetailPage extends StatefulWidget {
  final String? productId;
  final String namaProduk;
  final String deskripsi;
  final String harga;
  final String gambar;
  const DetailPage({
    super.key,
    this.productId,
    required this.namaProduk,
    required this.deskripsi,
    required this.harga,
    required this.gambar,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage>
    with SingleTickerProviderStateMixin {
  int _qty = 1;
  bool _descExpanded = false;
  bool _cartAdded = false;
  late final AnimationController _bump;
  late final ScrollController _scrollController;
  late final ValueNotifier<double> _headerTitleOpacity;

  static const int _maxQty = 99;
  static const int _descLimit = 140;
  static const _green = Color(0xFF16A34A);

  static List<BoxShadow> get _cardShadow => [
    BoxShadow(
      color: TintaColors.blue.withValues(alpha: .07),
      blurRadius: 22,
      offset: const Offset(0, 10),
    ),
    const BoxShadow(
      color: Color(0x0F0F172A),
      blurRadius: 5,
      offset: Offset(0, 2),
    ),
  ];

  int get _price =>
      int.tryParse(widget.harga.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  @override
  void initState() {
    super.initState();
    _headerTitleOpacity = ValueNotifier<double>(0);
    _scrollController = ScrollController()
      ..addListener(_updateHeaderTitleOpacity);
    _bump = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  void _updateHeaderTitleOpacity() {
    if (!_scrollController.hasClients) return;
    final topPad = MediaQuery.of(context).padding.top;
    final collapseDistance = 400 - (64 + topPad);
    final progress = (_scrollController.offset / collapseDistance).clamp(
      0.0,
      1.0,
    );
    _headerTitleOpacity.value = ((progress - .35) / .3)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateHeaderTitleOpacity)
      ..dispose();
    _headerTitleOpacity.dispose();
    _bump.dispose();
    super.dispose();
  }

  // ---------- Logic ----------

  void _addCart({bool buyNow = false}) {
    final nama = widget.namaProduk;
    final productId = widget.productId?.trim();
    if (productId == null || productId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID produk tidak tersedia.')),
      );
      return;
    }

    final index = globalCartItems.indexWhere(
      (e) => (e['product_id'] ?? e['id'] ?? e['productId'])?.toString() == productId,
    );
    if (index >= 0) {
      globalCartItems[index]['product_id'] = productId;
      globalCartItems[index].remove('id');
      globalCartItems[index]['jumlah'] =
          (globalCartItems[index]['jumlah'] as int) + _qty;
      globalCartItems[index]['dipilih'] = true;
    } else {
      globalCartItems.add({
        'product_id': productId,
        'nama': nama,
        'gambar': widget.gambar,
        'harga': _price,
        'jumlah': _qty,
        'dipilih': true,
      });
    }

    if (buyNow) {
      globalCheckoutItems = [
        Map<String, dynamic>.from(
          globalCartItems.firstWhere(
            (e) =>
                (e['product_id'] ?? e['id'] ?? e['productId'])?.toString() ==
                productId,
          ),
        ),
      ];
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CheckoutPage()),
      );
    } else {
      HapticFeedback.mediumImpact();
      _bump.forward(from: 0);
      setState(() => _cartAdded = true);
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _cartAdded = false);
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 3),
            persist: false,
            behavior: SnackBarBehavior.floating,
            backgroundColor: TintaColors.ink,
            margin: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: const Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF4ADE80),
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Produk ditambahkan ke keranjang.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: 'Lihat',
              textColor: Colors.white,
              onPressed: _openCart,
            ),
          ),
        );
    }
  }

  void _openCart() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KeranjangPage()),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openChat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChatPage()),
    );
  }

  void _zoomImage() {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              padding: const EdgeInsets.all(18),
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Image.asset(
                  widget.gambar,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox(
                    height: 240,
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: TintaColors.blue,
                      size: 90,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton.filled(
                onPressed: () => Navigator.pop(ctx),
                style: IconButton.styleFrom(
                  backgroundColor: TintaColors.ink,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.canvas,
    body: CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        _sliverHeader(),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _anim(0, _buildTitleCard()),
                const SizedBox(height: 14),
                _anim(1, _buildQuantityCard()),
                const SizedBox(height: 14),
                _anim(2, _buildDescriptionCard()),
                const SizedBox(height: 14),
                _anim(3, _buildInfoCard()),
                const SizedBox(height: 14),
                _anim(4, _buildShippingCard()),
                const SizedBox(height: 14),
                _anim(5, _buildBenefitsCard()),
                const SizedBox(height: 14),
                _anim(6, _buildHelpCard()),
              ],
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: _buildBottomBar(),
  );

  Widget _anim(int i, Widget child) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 400 + i * 80),
    curve: Curves.easeOutCubic,
    builder: (_, v, w) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: w),
    ),
    child: child,
  );

  // ---------- header imersif ----------
  Widget _sliverHeader() => SliverAppBar(
    pinned: true,
    expandedHeight: 400,
    automaticallyImplyLeading: false,
    backgroundColor: TintaColors.canvas,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    toolbarHeight: 64,
    titleSpacing: 12,
    title: ValueListenableBuilder<double>(
      valueListenable: _headerTitleOpacity,
      builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
      child: Text(
        widget.namaProduk,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 14,
          color: TintaColors.ink,
        ),
      ),
    ),
    leadingWidth: 64,
    leading: Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Center(
        child: _circleButton(
          child: const Icon(
            Icons.arrow_back_rounded,
            size: 21,
            color: TintaColors.ink,
          ),
          onTap: () => Navigator.maybePop(context),
        ),
      ),
    ),
    actions: [
      _circleButton(
        child: FittedBox(
          child: FavoriteButton(
            nama: widget.namaProduk,
            gambar: widget.gambar,
            harga: _price,
            inactiveColor: TintaColors.navy,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Padding(padding: const EdgeInsets.only(right: 16), child: _cartAction()),
    ],
    flexibleSpace: LayoutBuilder(
      builder: (context, c) {
        final topPad = MediaQuery.of(context).padding.top;
        final collapsedH = 64 + topPad;
        final t = ((c.maxHeight - collapsedH) / (400 - collapsedH)).clamp(
          0.0,
          1.0,
        );
        final scrollOffset = 400 - c.maxHeight;
        return Stack(
          fit: StackFit.expand,
          children: [
            // latar gradien
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFDCE8FB), Color(0xFFF1F6FE)],
                ),
              ),
            ),
            Positioned(
              right: -60,
              top: -40,
              child: Opacity(
                opacity: t,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: TintaColors.blue.withValues(alpha: .08),
                  ),
                ),
              ),
            ),
            // gambar produk
            Positioned(
              top: topPad + 64 - scrollOffset,
              left: 40,
              right: 40,
              height: 260,
              child: Opacity(
                opacity: t,
                child: GestureDetector(
                  onTap: _zoomImage,
                  child: Hero(
                    tag: widget.namaProduk,
                    child: Image.asset(
                      widget.gambar,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.inventory_2_outlined,
                        color: TintaColors.blue,
                        size: 100,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // badge tersedia
            Positioned(
              left: 18,
              bottom: 52,
              child: Opacity(
                opacity: t,
                child: _pill(
                  Icons.check_circle_rounded,
                  'Produk tersedia',
                  _green,
                  const Color(0xFFDCFCE7),
                ),
              ),
            ),
            // tombol perbesar
            Positioned(
              right: 18,
              bottom: 52,
              child: Opacity(
                opacity: t,
                child: GestureDetector(
                  onTap: _zoomImage,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.zoom_in_rounded,
                          size: 15,
                          color: TintaColors.ink,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Perbesar',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: TintaColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // lengkung ke konten
            Positioned(
              bottom: -1,
              left: 0,
              right: 0,
              height: 30,
              child: Container(
                decoration: const BoxDecoration(
                  color: TintaColors.canvas,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _circleButton({required Widget child, VoidCallback? onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .1),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: child,
        ),
      );

  Widget _cartAction() {
    final count = globalCartItems.length;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _circleButton(
          onTap: _openCart,
          child: const Icon(
            Icons.shopping_bag_outlined,
            size: 21,
            color: TintaColors.ink,
          ),
        ),
        if (count > 0)
          Positioned(
            right: -4,
            top: -4,
            child: ScaleTransition(
              scale: Tween(begin: 1.0, end: 1.0).animate(_bump),
              child: AnimatedBuilder(
                animation: _bump,
                builder: (_, w) {
                  final s =
                      1 +
                      0.5 * (1 - (_bump.value - .5).abs() * 2).clamp(0.0, 1.0);
                  return Transform.scale(scale: s, child: w);
                },
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: TintaColors.red,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _pill(IconData icon, String text, Color fg, Color bg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: fg),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: fg,
          ),
        ),
      ],
    ),
  );

  Widget _card({required Widget child, EdgeInsets? padding}) => Container(
    width: double.infinity,
    padding: padding ?? const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: _cardShadow,
    ),
    child: child,
  );

  Widget _sectionHeading(IconData icon, String text) => Row(
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [TintaColors.blue, TintaColors.royal],
          ),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: Colors.white, size: 17),
      ),
      const SizedBox(width: 10),
      Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 14,
          color: TintaColors.ink,
        ),
      ),
    ],
  );

  // ---------- Sections ----------

  Widget _buildTitleCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _pill(
              Icons.verified_rounded,
              'Original',
              TintaColors.blue,
              TintaColors.pale,
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 15),
                  SizedBox(width: 3),
                  Text(
                    '4.8',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              '12 ulasan',
              style: TextStyle(
                color: TintaColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          widget.namaProduk,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            height: 1.25,
            color: TintaColors.ink,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [
                TintaColors.pale,
                TintaColors.pale.withValues(alpha: .4),
              ],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Harga',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: TintaColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.harga,
                      style: const TextStyle(
                        color: TintaColors.blue,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: _cardShadow,
                ),
                child: const Icon(
                  Icons.local_offer_rounded,
                  color: TintaColors.blue,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildQuantityCard() => _card(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jumlah',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: TintaColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  'Subtotal ${tintaRupiah(_price * _qty)}',
                  key: ValueKey(_qty),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: TintaColors.blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: TintaColors.line),
            boxShadow: [
              BoxShadow(
                color: TintaColors.blue.withValues(alpha: .08),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              _qtyButton(
                Icons.remove_rounded,
                _qty > 1 ? () => setState(() => _qty--) : null,
              ),
              SizedBox(
                width: 40,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (c, a) => ScaleTransition(
                    scale: a,
                    child: FadeTransition(opacity: a, child: c),
                  ),
                  child: Text(
                    '$_qty',
                    key: ValueKey(_qty),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: TintaColors.ink,
                    ),
                  ),
                ),
              ),
              _qtyButton(
                Icons.add_rounded,
                _qty < _maxQty ? () => setState(() => _qty++) : null,
                filled: true,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _qtyButton(
    IconData icon,
    VoidCallback? onTap, {
    bool filled = false,
  }) => Padding(
    padding: const EdgeInsets.all(4),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap();
            },
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onTap == null
              ? TintaColors.canvas
              : (filled ? TintaColors.blue : TintaColors.pale),
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap == null
              ? TintaColors.line
              : (filled ? Colors.white : TintaColors.blue),
        ),
      ),
    ),
  );

  Widget _buildDescriptionCard() {
    final text = widget.deskripsi;
    final long = text.length > _descLimit;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(Icons.description_outlined, 'Deskripsi Produk'),
          const SizedBox(height: 14),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            alignment: Alignment.topCenter,
            child: Text(
              text,
              maxLines: (long && !_descExpanded) ? 3 : null,
              overflow: (long && !_descExpanded)
                  ? TextOverflow.ellipsis
                  : TextOverflow.visible,
              style: const TextStyle(
                color: TintaColors.muted,
                fontSize: 12.5,
                height: 1.65,
              ),
            ),
          ),
          if (long) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => setState(() => _descExpanded = !_descExpanded),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _descExpanded
                        ? 'Tampilkan lebih sedikit'
                        : 'Baca selengkapnya',
                    style: const TextStyle(
                      color: TintaColors.blue,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
                  ),
                  Icon(
                    _descExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: TintaColors.blue,
                    size: 19,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(Icons.info_outline_rounded, 'Informasi Produk'),
        const SizedBox(height: 12),
        _infoRow(Icons.new_releases_outlined, 'Kondisi', 'Baru', shaded: true),
        _infoRow(
          Icons.inventory_2_outlined,
          'Ketersediaan',
          'Tersedia',
          valueColor: _green,
        ),
        _infoRow(
          Icons.shopping_basket_outlined,
          'Minimal pembelian',
          '1 pcs',
          shaded: true,
        ),
      ],
    ),
  );

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    bool shaded = false,
    Color? valueColor,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 2),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: shaded ? TintaColors.canvas : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(icon, size: 17, color: TintaColors.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: TintaColors.muted),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: valueColor ?? TintaColors.ink,
          ),
        ),
      ],
    ),
  );

  Widget _buildShippingCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(Icons.local_shipping_outlined, 'Pengiriman'),
        const SizedBox(height: 14),
        _shipRow(
          Icons.local_shipping_outlined,
          'JNE Reguler',
          'Estimasi 2–3 hari',
        ),
        const SizedBox(height: 10),
        _shipRow(
          Icons.delivery_dining_outlined,
          'J&T Express',
          'Estimasi 1–2 hari',
        ),
        const SizedBox(height: 12),
        const Text(
          'Pilih kurir saat checkout. Ongkir dihitung otomatis.',
          style: TextStyle(fontSize: 10.5, color: TintaColors.muted),
        ),
      ],
    ),
  );

  Widget _shipRow(IconData icon, String name, String eta) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: TintaColors.line),
    ),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: TintaColors.pale,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: TintaColors.blue, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
              Text(
                eta,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: TintaColors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildBenefitsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(Icons.workspace_premium_outlined, 'Keunggulan TintaKu'),
        const SizedBox(height: 18),
        const Row(
          children: [
            Expanded(
              child: _Benefit(
                icon: Icons.verified_user_outlined,
                title: 'Produk original',
              ),
            ),
            Expanded(
              child: _Benefit(
                icon: Icons.local_shipping_outlined,
                title: 'Pengiriman aman',
              ),
            ),
            Expanded(
              child: _Benefit(
                icon: Icons.support_agent_rounded,
                title: 'Bantuan admin',
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildHelpCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [TintaColors.navy, TintaColors.royal],
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: TintaColors.royal.withValues(alpha: .4),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.support_agent_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Butuh bantuan memilih tinta?',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Tanya admin TintaKu',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
        ElevatedButton(
          onPressed: _openChat,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: TintaColors.blue,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.chat_bubble_outline_rounded, size: 15),
              SizedBox(width: 6),
              Text(
                'Chat',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ---------- Bottom bar ----------

  Widget _buildBottomBar() => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      boxShadow: [
        BoxShadow(
          color: TintaColors.navy.withValues(alpha: .14),
          blurRadius: 26,
          offset: const Offset(0, -8),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total • $_qty item',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: TintaColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (c, a) =>
                        FadeTransition(opacity: a, child: c),
                    child: Text(
                      tintaRupiah(_price * _qty),
                      key: ValueKey(_qty),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: TintaColors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                color: _cartAdded ? _green : Colors.white,
                border: Border.all(
                  color: _cartAdded ? _green : TintaColors.blue,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_cartAdded ? _green : TintaColors.blue).withValues(
                      alpha: .2,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(17),
                  onTap: () => _addCart(),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      _cartAdded
                          ? Icons.check_rounded
                          : Icons.add_shopping_cart_rounded,
                      key: ValueKey(_cartAdded),
                      size: 23,
                      color: _cartAdded ? Colors.white : TintaColors.blue,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 4,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  gradient: LinearGradient(
                    colors: [TintaColors.blue, TintaColors.royal],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: TintaColors.blue.withValues(alpha: .42),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(17),
                    onTap: () => _addCart(buyNow: true),
                    child: const Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 5),
                          Text(
                            'Beli Sekarang',
                            maxLines: 1,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
  final IconData icon;
  final String title;
  const _Benefit({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: TintaColors.pale,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: TintaColors.blue.withValues(alpha: .12),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(icon, color: TintaColors.blue, size: 25),
      ),
      const SizedBox(height: 9),
      Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 10.5,
          color: TintaColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
