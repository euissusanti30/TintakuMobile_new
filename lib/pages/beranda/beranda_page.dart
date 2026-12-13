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
  const BerandaPage({super.key});
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  // ───────────── Service ─────────────
  final SupabaseService _supabaseService = SupabaseService();
  List<Product> _supabaseProducts = [];

  // ───────────── Data member (sementara statis) ─────────────
  // TODO: hubungkan dengan data member/poin asli.
  static const bool _showMemberBar = true;
  static const int _poin = 80;
  static const int _poinTarget = 200; // target naik tier
  static const String _tier = 'Premium';
  static const String _nextTier = 'Platinum';
  static const String _voucherCode = 'TINTA15';

  // ───────────── Ukuran hero ─────────────
  static const double _rowH = 44;
  static const double _gapTop = 12;
  static const double _gapMid = 22;
  static const double _overlap = 74;

  static const Color _line = Color(0xFFE8EDF6);
  static const Color _gold = Color(0xFFC9951B);
  static const Color _orange = Color(0xFFFF8A00);
  static const Color _red = Color(0xFFFF4D4F);

  final _bannerController = PageController(viewportFraction: .93);
  final _bannerIndex = ValueNotifier<int>(0);
  final _remaining = ValueNotifier<Duration>(Duration.zero);
  Timer? _bannerTimer;
  Timer? _flashTimer;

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
        },
      )
      .toList();

  @override
  void initState() {
    super.initState();
    _tickFlash();
    _flashTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _tickFlash(),
    );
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat produk: $e')),
        );
      }
    }
  }

  // Flash sale berakhir tiap tengah malam
  void _tickFlash() {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day + 1);
    _remaining.value = end.difference(now);
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _flashTimer?.cancel();
    _bannerController.dispose();
    _bannerIndex.dispose();
    _remaining.dispose();
    super.dispose();
  }

  // ───────────── Helper ─────────────
  void _go(Widget page) {
    HapticFeedback.selectionClick();
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _showSoon(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _copyVoucher() async {
    await Clipboard.setData(const ClipboardData(text: _voucherCode));
    HapticFeedback.mediumImpact();
    _showSoon('Kode $_voucherCode disalin');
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

  String _two(int n) => n.toString().padLeft(2, '0');

  Widget _circle(double d, double alpha) => Container(
    width: d,
    height: d,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );

  List<BoxShadow> _softShadow([double a = .08]) => [
    BoxShadow(
      color: TintaColors.navy.withValues(alpha: a),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  // ───────────── Build ─────────────
  @override
  Widget build(BuildContext context) {
    final all = products;
    final grid = all.take(4).toList();
    final flash = all.length > 4 ? all.sublist(4) : all.reversed.toList();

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
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Reveal(0, child: _bannerSection()),
                      const SizedBox(height: 22),
                      _Reveal(1, child: _finderCard()),
                      const SizedBox(height: 24),
                      const TintaSectionTitle('Kategori'),
                      const SizedBox(height: 12),
                      _Reveal(2, child: _categoryRow()),
                      if (flash.isNotEmpty) ...[
                        const SizedBox(height: 26),
                        _flashHeader(),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
              if (flash.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 252,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: flash.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final p = flash[i];
                        return SizedBox(
                          width: 160,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: _productCard(
                                  p['name']!,
                                  p['image']!,
                                  p['price']!,
                                  p['id'],
                                ),
                              ),
                              Positioned(
                                top: 8,
                                left: 8,
                                child: _discountBadge('-${10 + (i % 4) * 5}%'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TintaSectionTitle('Pilih Merek Printer'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _brand(
                            context,
                            'Canon',
                            'assets/img/brand/CANON.png',
                          ),
                          const SizedBox(width: 10),
                          _brand(
                            context,
                            'Epson',
                            'assets/img/brand/EPSON.png',
                          ),
                          const SizedBox(width: 10),
                          _brand(context, 'HP', 'assets/img/brand/HP.png'),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _voucherCard(),
                      const SizedBox(height: 22),
                      _benefitRow(),
                      const SizedBox(height: 26),
                      TintaSectionTitle(
                        'Produk Terlaris',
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
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final p = grid[i];
                      return _productCard(p['name']!, p['image']!, p['price']!, p['id']);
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
    padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
    child: Column(
      children: const [
        Icon(Icons.inventory_2_outlined, size: 48, color: TintaColors.blue),
        SizedBox(height: 10),
        Text(
          'Belum ada produk tersedia',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: TintaColors.ink,
          ),
        ),
        SizedBox(height: 3),
        Text(
          'Tarik ke bawah untuk memuat ulang',
          style: TextStyle(fontSize: 11, color: TintaColors.muted),
        ),
      ],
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

  Widget _heroBackground() => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
    child: Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [TintaColors.navy, TintaColors.royal, TintaColors.blue],
                stops: [0, .6, 1],
              ),
            ),
          ),
        ),
        Positioned(top: -50, right: -40, child: _circle(190, .08)),
        Positioned(top: 70, left: -60, child: _circle(140, .05)),
        Positioned(bottom: -40, right: 60, child: _circle(100, .05)),
        Positioned(
          top: 30,
          right: 6,
          child: Icon(
            Icons.print_rounded,
            size: 120,
            color: Colors.white.withValues(alpha: .07),
          ),
        ),
        Positioned(
          top: 90,
          left: 150,
          child: Icon(
            Icons.water_drop_rounded,
            size: 46,
            color: Colors.white.withValues(alpha: .06),
          ),
        ),
        // Gelap tipis di bawah agar kartu melayang lebih menonjol
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 50,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  TintaColors.navy.withValues(alpha: .25),
                ],
              ),
            ),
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
    final customerName = customerProvider.customerName ?? 'Pelanggan';
    
    final Widget avatarFallback = isUserLoggedIn
        ? Text(
            customerName.characters.first.toUpperCase(),
            style: const TextStyle(
              color: TintaColors.blue,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          )
        : const Icon(Icons.person_rounded, color: TintaColors.blue, size: 25);
    
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: .6),
              width: 2,
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFFFFB84D), _orange],
            ),
          ),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFEAF3FF),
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
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: .85),
                ),
              ),
              const SizedBox(height: 2),
              if (!isUserLoggedIn)
                GestureDetector(
                  onTap: () => _go(const LoginPage()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .4),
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
                              color: Colors.white.withValues(alpha: .6),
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
          badge: '2',
          onTap: () => _go(const NotifikasiPage()),
        ),
      ],
    );
  }



  Widget _walletCard() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: TintaColors.navy.withValues(alpha: .22),
          blurRadius: 30,
          offset: const Offset(0, 14),
        ),
      ],
    ),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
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
          if (_showMemberBar) ...[
            const Divider(height: 1, color: _line),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFFBF0), Colors.white],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFFFB84D), _orange],
                          ),
                        ),
                        child: const Icon(
                          Icons.toll_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$_poin',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: _orange,
                              ),
                            ),
                            const TextSpan(
                              text: '  Poin Tinta',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: TintaColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _premiumPill(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Progress menuju tier berikutnya
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: _poin / _poinTarget),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, _) => LinearProgressIndicator(
                              value: v,
                              minHeight: 6,
                              backgroundColor: const Color(0xFFFFE9BF),
                              valueColor: const AlwaysStoppedAnimation(_orange),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${_poinTarget - _poin} poin lagi ke $_nextTier',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: TintaColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
                fontWeight: FontWeight.w900,
                color: TintaColors.navy,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      const Text(
        'Tinta tepat untuk printermu',
        style: TextStyle(fontSize: 10, height: 1.3, color: TintaColors.muted),
      ),
    ],
  );

  Widget _premiumPill() => Material(
    color: const Color(0xFFFFF4D6),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _showSoon('Program member segera hadir'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 5, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium_rounded, size: 20, color: _gold),
            const SizedBox(width: 5),
            const Text(
              _tier,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF7A5A10),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: _gold,
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // ───────────── Banner ─────────────
  Widget _bannerSection() => Column(
    children: [
      SizedBox(
        height: 160,
        child: PageView.builder(
          itemCount: banners.length,
          controller: _bannerController,
          onPageChanged: (i) => _bannerIndex.value = i,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.only(right: 10, bottom: 10),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: _softShadow(.14),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  banners[i],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, _, _) => Container(
                    color: TintaColors.pale,
                    child: const Center(
                      child: Icon(
                        Icons.local_offer_rounded,
                        size: 46,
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
                color: i == idx ? TintaColors.blue : const Color(0xFFCBD5E8),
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
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: TintaColors.navy.withValues(alpha: .28),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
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
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned(right: -24, top: -28, child: _circle(110, .08)),
              Positioned(right: 48, bottom: -38, child: _circle(80, .06)),
              Padding(
                padding: const EdgeInsets.all(17),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .15),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .25),
                        ),
                      ),
                      child: const Icon(
                        Icons.manage_search_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 13),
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
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _orange,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'BARU',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Temukan tinta yang cocok dengan tipe printermu',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 32,
                      height: 32,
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
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            child: InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: () => _go(ProdukPage(searchQuery: query)),
              child: Ink(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: TintaColors.line),
                  boxShadow: [
                    BoxShadow(
                      color: TintaColors.navy.withValues(alpha: .035),
                      blurRadius: 9,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      label: label,
                      child: SizedBox(
                        width: 52,
                        height: 52,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: ColoredBox(
                                  color: color.withValues(alpha: .10),
                                ),
                              ),
                              Positioned(
                                right: -14,
                                top: -18,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .48),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: -17,
                                bottom: -24,
                                child: Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .42),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Center(child: Icon(icon, color: color, size: 30)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: TintaColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: TintaColors.pale,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: TintaColors.blue,
                        size: 16,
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

  // ───────────── Flash Sale ─────────────
  Widget _flashHeader() => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), _red]),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 18),
      ),
      const SizedBox(width: 8),
      const Text(
        'Flash Sale',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: TintaColors.ink,
        ),
      ),
      const SizedBox(width: 10),
      ValueListenableBuilder<Duration>(
        valueListenable: _remaining,
        builder: (_, d, _) => Row(
          children: [
            _timeBox(_two(d.inHours)),
            _colon(),
            _timeBox(_two(d.inMinutes % 60)),
            _colon(),
            _timeBox(_two(d.inSeconds % 60)),
          ],
        ),
      ),
      const Spacer(),
      GestureDetector(
        onTap: () => _go(const ProdukPage()),
        child: const Text(
          'Lihat Semua',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: TintaColors.blue,
          ),
        ),
      ),
    ],
  );

  Widget _timeBox(String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
    decoration: BoxDecoration(
      color: TintaColors.navy,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      t,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    ),
  );

  Widget _colon() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 2),
    child: Text(
      ':',
      style: TextStyle(fontWeight: FontWeight.w900, color: TintaColors.navy),
    ),
  );

  Widget _discountBadge(String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), _red]),
      borderRadius: BorderRadius.circular(8),
      boxShadow: [
        BoxShadow(
          color: _red.withValues(alpha: .35),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Text(
      t,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w900,
      ),
    ),
  );

  // ───────────── Voucher ─────────────
  Widget _voucherCard() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: _orange.withValues(alpha: .3),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFB84D), _orange],
          ),
        ),
        child: Stack(
          children: [
            Positioned(right: -20, top: -24, child: _circle(100, .12)),
            Positioned(right: 70, bottom: -34, child: _circle(70, .1)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.confirmation_number_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Diskon 15% Pembelian Pertama',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Gunakan kode saat checkout',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _copyVoucher,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Text(
                              _voucherCode,
                              style: TextStyle(
                                color: _orange,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                                letterSpacing: .5,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(Icons.copy_rounded, size: 14, color: _orange),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // ───────────── Keunggulan ─────────────
  Widget _benefitRow() => Row(
    children: const [
      _Benefit(Icons.verified_rounded, '100%', 'Original'),
      SizedBox(width: 10),
      _Benefit(Icons.local_shipping_rounded, 'Cepat', 'Pengiriman'),
      SizedBox(width: 10),
      _Benefit(Icons.shield_rounded, 'Garansi', 'Produk'),
    ],
  );

  // ───────────── Merek & Produk ─────────────
  Widget _brand(BuildContext context, String name, String asset) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _go(ProdukPage(searchQuery: name)),
      child: TintaCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            SizedBox(
              height: 34,
              child: Image.asset(
                asset,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: TintaColors.blue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              name,
              style: const TextStyle(
                fontSize: 11,
                color: TintaColors.ink,
                fontWeight: FontWeight.w700,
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
  ) => TintaProductCard(
    name: name,
    image: image,
    price: price,
    brand: name.toLowerCase().contains('epson')
        ? 'Epson'
        : name.toLowerCase().contains('canon')
        ? 'Canon'
        : 'HP',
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
      child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: c),
    ),
    child: child,
  );
}

/// Kartu keunggulan kecil.
class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.title, this.sub);
  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: TintaColors.navy.withValues(alpha: .06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: TintaColors.blue, size: 24),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: TintaColors.ink,
            ),
          ),
          Text(
            sub,
            style: const TextStyle(fontSize: 10, color: TintaColors.muted),
          ),
        ],
      ),
    ),
  );
}

/// Tombol bulat semi-transparan di header, opsional dengan badge.
class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badge,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.white.withValues(alpha: .18),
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
            children: [
              Icon(icon, color: Colors.white, size: 20),
              if (badge != null)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D4F),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
            ],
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
                  TintaColors.blue.withValues(alpha: .15),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: TintaColors.blue, size: 23),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: TintaColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}
