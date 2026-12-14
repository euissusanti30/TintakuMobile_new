// Halaman utama pengguna berisi ringkasan toko, promosi, dan pintasan fitur.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/tintaku_ui.dart';
import '../../services/supabase_service.dart';
import '../../models/product_model.dart';
import '../../widgets/tinta_product_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../produk/produk_page.dart';
import '../detail/detail_page.dart';
import '../keranjang/keranjang_page.dart';
import '../chat/chat_page.dart';
import '../login/login_page.dart';
import '../notifikasi/notifikasi_page.dart';
import '../smart_ink_finder/smart_ink_finder_page.dart';
import '../admin/admin_login_page.dart';

class BerandaPage extends StatefulWidget {
  final SupabaseService? productService;

  const BerandaPage({super.key, this.productService});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  // ───────────── Service ─────────────
  late final SupabaseService _supabaseService =
      widget.productService ?? SupabaseService();
  List<Product> _supabaseProducts = [];

  // ───────────── Ukuran hero ─────────────
  static const double _rowH = 56;
  static const double _gapTop = 12;
  static const double _gapMid = 22;
  static const double _overlap = 74;

  // ───────────── Token tampilan ─────────────
  static const double _radiusCard = 18; // card, banner, tile
  static const double _radiusIcon = 14; // kotak ikon
  static const Color _line = Color(0xFFE6EBF3);
  static const Color _orange = Color(0xFFFF8A00);

  final _bannerController = PageController(viewportFraction: .93);
  final _bannerIndex = ValueNotifier<int>(0);
  Timer? _bannerTimer;

  final banners = [
    'assets/img/banner1.png',
    'assets/img/banner2.png',
    'assets/img/banner3.png',
    'assets/img/banner4.png',
    'assets/img/banner5.png',
  ];

  // Kategori cepat (label, ikon, kata kunci pencarian, warna)
  final _categories = const [
    ('Tinta Hitam', Icons.opacity_rounded, 'hitam', Color(0xFF263238)),
    ('Tinta Warna', Icons.palette_rounded, 'warna', Color(0xFF7C4DFF)),
    ('Refill Kit', Icons.science_rounded, 'refill', Color(0xFF00B8A9)),
    ('Printer', Icons.print_rounded, 'printer', Color(0xFFFF8A00)),
  ];

  // Fungsi untuk mengambil 8 produk terbaru dari Supabase untuk halaman beranda
  List<Map<String, String>> get products => _supabaseProducts
      .take(8)
      .map(
        (p) => {
          'id': p.id,
          'name': p.name,
          'image': p.imageUrl ?? '',
          'price': tintaRupiah(p.price.toInt()),
          'brand': (p.brand ?? p.category).trim(),
        },
      )
      .toList();

  @override
  void initState() {
    super.initState();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final next = (_bannerIndex.value + 1) % banners.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });

    // Fungsi untuk mengambil data produk dari Supabase saat halaman dimuat
    _fetchProductsFromSupabase();
  }

  // Fungsi untuk fetch produk dari Supabase
  Future<void> _fetchProductsFromSupabase() async {
    try {
      final list = await _supabaseService.getAllProducts();
      if (mounted) {
        setState(() {
          _supabaseProducts = list;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat produk: $e')));
      }
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _bannerIndex.dispose();
    super.dispose();
  }

  // ───────────── Helper ─────────────
  void _go(Widget page) {
    HapticFeedback.selectionClick();
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() {});
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat Pagi';
    if (h < 15) return 'Selamat Siang';
    if (h < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  Widget _circle(double d, double alpha) => Container(
    width: d,
    height: d,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );

  List<BoxShadow> _softShadow([double a = .06]) => [
    BoxShadow(
      color: TintaColors.navy.withValues(alpha: a),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];

  // ───────────── Build ─────────────
  @override
  Widget build(BuildContext context) {
    final all = products;
    final grid = all.take(4).toList();
    final otherProducts = all.length > 4
        ? all.sublist(4)
        : <Map<String, String>>[];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: TintaColors.canvas,
        extendBody: true,
        body: RefreshIndicator(
          color: TintaColors.blue,
          edgeOffset: MediaQuery.of(context).padding.top + 16,
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _hero(context)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Reveal(0, child: _bannerSection()),
                      const SizedBox(height: 22),
                      _Reveal(1, child: _finderCard()),
                      const SizedBox(height: 30),
                      const TintaSectionTitle('Kategori'),
                      const SizedBox(height: 14),
                      _Reveal(2, child: _categoryRow()),
                      if (otherProducts.isNotEmpty) ...[
                        const SizedBox(height: 30),
                        const TintaSectionTitle('Produk lainnya'),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
              ),
              if (otherProducts.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 252,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: otherProducts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final p = otherProducts[i];
                        return SizedBox(
                          width: 160,
                          child: _productCard(
                            p['name']!,
                            p['image']!,
                            p['price']!,
                            p['id'],
                            p['brand']!,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TintaSectionTitle('Pilih Merek Printer'),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _supabaseProducts
                            .map(
                              (product) =>
                                  (product.brand ?? product.category).trim(),
                            )
                            .where((brand) => brand.isNotEmpty)
                            .toSet()
                            .toList()
                            .map((brand) => _brand(context, brand))
                            .toList(),
                      ),
                      const SizedBox(height: 28),
                      _benefitRow(),
                      const SizedBox(height: 30),
                      TintaSectionTitle(
                        'Produk Terbaru',
                        action: 'Lihat Semua',
                        onAction: () => _go(const ProdukPage()),
                      ),
                    ],
                  ),
                ),
              ),
              if (grid.isEmpty)
                SliverToBoxAdapter(child: _emptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final p = grid[i];
                      return _productCard(
                        p['name']!,
                        p['image']!,
                        p['price']!,
                        p['id'],
                        p['brand']!,
                      );
                    }, childCount: grid.length),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 14,
                          childAspectRatio: .69,
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 36, 20, 44),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_radiusCard),
        border: Border.all(color: _line),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: TintaColors.pale,
              borderRadius: BorderRadius.circular(_radiusIcon + 4),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 30,
              color: TintaColors.blue,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum ada produk tersedia',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: TintaColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tarik ke bawah untuk memuat ulang',
            style: TextStyle(fontSize: 12, color: TintaColors.muted),
          ),
        ],
      ),
    ),
  );

  // ───────────── HERO ─────────────
  Widget _hero(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final bgHeight = top + _gapTop + _rowH + _gapMid + _overlap;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: bgHeight,
          child: _heroBackground(),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, top + _gapTop, 20, 0),
          child: Column(
            children: [
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.1,
                child: SizedBox(height: _rowH, child: _headerRow()),
              ),
              const SizedBox(height: _gapMid),
              _walletCard(),
            ],
          ),
        ),
      ],
    );
  }

  // Latar hero: gradasi biru satu keluarga dengan aksen bentuk yang sangat tipis.
  Widget _heroBackground() => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
    child: Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [TintaColors.navy, TintaColors.royal, TintaColors.blue],
                stops: [0, .65, 1],
              ),
            ),
          ),
        ),
        Positioned(top: -70, right: -50, child: _circle(230, .06)),
        Positioned(bottom: -60, left: -40, child: _circle(150, .04)),
        Positioned(
          top: 24,
          right: 20,
          child: Icon(
            Icons.print_rounded,
            size: 96,
            color: Colors.white.withValues(alpha: .05),
          ),
        ),
      ],
    ),
  );

  Widget _headerRow() {
    // Ambil data dari Provider
    final authProvider = context.watch<AuthProvider>();
    final customerProvider = context.watch<CustomerProvider>();

    final isUserLoggedIn = authProvider.isLoggedIn;
    final name = customerProvider.customerName?.trim() ?? '';
    final customerName = name.isEmpty ? 'Pelanggan' : name;

    final Widget avatarFallback = isUserLoggedIn
        ? Text(
            customerName.characters.first.toUpperCase(),
            style: const TextStyle(
              color: TintaColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          )
        : const Icon(Icons.person_rounded, color: TintaColors.navy, size: 24);

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: .4),
              width: 1.5,
            ),
          ),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFEAF1FB),
            child: avatarFallback,
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isUserLoggedIn ? '$_greeting, $customerName' : _greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: .95),
                ),
              ),
              const SizedBox(height: 4),
              if (!isUserLoggedIn)
                GestureDetector(
                  onTap: () => _go(const LoginPage()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '|',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: .5),
                            ),
                          ),
                        ),
                        const Text(
                          'Daftar',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        _GlassButton(
          icon: Icons.shopping_cart_outlined,
          tooltip: 'Keranjang',
          onTap: () => _go(const KeranjangPage()),
        ),
        const SizedBox(width: 8),
        _GlassButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifikasi',
          onTap: () => _go(const NotifikasiPage()),
        ),
      ],
    );
  }

  Widget _walletCard() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: TintaColors.navy.withValues(alpha: .16),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ],
    ),
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: _line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
            child: Row(
              children: [
                Expanded(flex: 10, child: _brandBlock()),
                Container(
                  width: 1,
                  height: 56,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: _line,
                ),
                Expanded(
                  flex: 17,
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.manage_search_rounded,
                          label: 'Finder',
                          onTap: () => _go(const SmartInkFinderPage()),
                        ),
                      ),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.grid_view_rounded,
                          label: 'Produk',
                          onTap: () => _go(const ProdukPage()),
                        ),
                      ),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.support_agent_rounded,
                          label: 'Chat',
                          onTap: () => _go(const ChatPage()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _brandBlock() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          GestureDetector(
            onLongPress: () {
              // Long press logo untuk akses admin
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminLoginPage()),
              );
            },
            child: Image.asset(
              'assets/img/logo_tintaku.png',
              width: 26,
              height: 28,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.water_drop_rounded,
                color: TintaColors.blue,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Flexible(
            child: Text(
              'TintaKu',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: TintaColors.navy,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      const Text(
        'Tinta tepat untuk printermu',
        style: TextStyle(fontSize: 11, height: 1.3, color: TintaColors.muted),
      ),
    ],
  );

  // ───────────── Banner ─────────────
  Widget _bannerSection() => Column(
    children: [
      SizedBox(
        height: 164,
        child: PageView.builder(
          itemCount: banners.length,
          controller: _bannerController,
          onPageChanged: (i) => _bannerIndex.value = i,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.only(right: 10, bottom: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radiusCard),
                boxShadow: _softShadow(.10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_radiusCard),
                child: Image.asset(
                  banners[i],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, _, _) => Container(
                    color: TintaColors.pale,
                    child: const Center(
                      child: Icon(
                        Icons.local_offer_rounded,
                        size: 40,
                        color: TintaColors.blue,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      ValueListenableBuilder<int>(
        valueListenable: _bannerIndex,
        builder: (_, idx, _) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == idx ? 22 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == idx ? TintaColors.blue : const Color(0xFFCFD8E6),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  // ───────────── Smart Ink Finder ─────────────
  Widget _finderCard() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(_radiusCard),
      boxShadow: [
        BoxShadow(
          color: TintaColors.navy.withValues(alpha: .20),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(_radiusCard),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [TintaColors.navy, TintaColors.royal],
          ),
        ),
        child: InkWell(
          onTap: () => _go(const SmartInkFinderPage()),
          splashColor: Colors.white.withValues(alpha: .08),
          highlightColor: Colors.white.withValues(alpha: .04),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned(right: -26, top: -30, child: _circle(110, .06)),
              Positioned(right: 50, bottom: -42, child: _circle(80, .04)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(_radiusIcon),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .22),
                        ),
                      ),
                      child: const Icon(
                        Icons.manage_search_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Smart Ink Finder',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _orange,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: const Text(
                                  'BARU',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: .4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Temukan tinta yang cocok dengan tipe printermu',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .75),
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: TintaColors.navy,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  // ───────────── Kategori ─────────────
  Widget _categoryRow() => Row(
    children: _categories.map((category) {
      final (label, icon, query, color) = category;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(_radiusCard),
            child: InkWell(
              borderRadius: BorderRadius.circular(_radiusCard),
              onTap: () => _go(ProdukPage(searchQuery: query)),
              child: Ink(
                padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_radiusCard),
                  border: Border.all(color: TintaColors.line),
                  boxShadow: _softShadow(.04),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      label: label,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              color.withValues(alpha: .18),
                              color.withValues(alpha: .07),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(_radiusIcon),
                        ),
                        child: Icon(icon, color: color, size: 25),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: TintaColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }).toList(),
  );

  // ───────────── Keunggulan ─────────────
  Widget _benefitRow() => Container(
    padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(_radiusCard),
      border: Border.all(color: TintaColors.line),
      boxShadow: _softShadow(.04),
    ),
    child: const Row(
      children: [
        _Benefit(Icons.verified_rounded, '100%', 'Original'),
        _BenefitDivider(),
        _Benefit(Icons.local_shipping_rounded, 'Cepat', 'Pengiriman'),
        _BenefitDivider(),
        _Benefit(Icons.shield_rounded, 'Garansi', 'Produk'),
      ],
    ),
  );

  // ───────────── Merek & Produk ─────────────
  Widget _brand(BuildContext context, String name) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(30),
    child: InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => _go(ProdukPage(searchQuery: name)),
      child: Ink(
        padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: TintaColors.line),
          boxShadow: _softShadow(.03),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: TintaColors.pale,
              child: Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: TintaColors.blue,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: TintaColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _productCard(
    String name,
    String image,
    String price,
    String? productId,
    String brand,
  ) => TintaProductCard(
    name: name,
    image: image,
    price: price,
    brand: brand,
    productId: productId,
    onTap: () => _go(
      DetailPage(
        productId: productId,
        namaProduk: name,
        harga: price,
        gambar: image,
        deskripsi:
            'Tinta printer berkualitas untuk hasil cetak tajam dan konsisten.',
      ),
    ),
  );
}

// ═════════════════════════ Widget pendukung ═════════════════════════

/// Animasi muncul (fade + geser naik) berurutan.
class _Reveal extends StatelessWidget {
  const _Reveal(this.index, {required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 450 + index * 120),
    curve: Curves.easeOutCubic,
    builder: (_, v, c) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: c),
    ),
    child: child,
  );
}

/// Satu kolom keunggulan di dalam panel gabungan.
class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.title, this.sub);
  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                TintaColors.pale,
                TintaColors.blue.withValues(alpha: .14),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: TintaColors.blue, size: 21),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: TintaColors.ink,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          sub,
          style: const TextStyle(fontSize: 11, color: TintaColors.muted),
        ),
      ],
    ),
  );
}

/// Garis pemisah vertikal antar kolom keunggulan.
class _BenefitDivider extends StatelessWidget {
  const _BenefitDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 52, color: TintaColors.line);
}

/// Tombol bulat semi-transparan di header, opsional dengan badge.
class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.white.withValues(alpha: .14),
      shape: CircleBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: .25)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [Icon(icon, color: Colors.white, size: 20)],
          ),
        ),
      ),
    ),
  );
}

/// Aksi cepat di dalam kartu melayang (ikon + label).
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  TintaColors.pale,
                  TintaColors.blue.withValues(alpha: .16),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: TintaColors.blue, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: TintaColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}
