// Katalog produk dengan pencarian, filter, dan pengurutan.
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../services/supabase_service.dart';
import '../../models/product_model.dart';
import '../../models/favorite_store.dart';
import '../../widgets/favorite_button.dart';
import '../detail/detail_page.dart';

enum _Sort { rekomendasi, termurah, termahal, nama }

const _sortLabels = {
  _Sort.rekomendasi: 'Rekomendasi',
  _Sort.termurah: 'Harga terendah',
  _Sort.termahal: 'Harga tertinggi',
  _Sort.nama: 'Nama A–Z',
};

// Warna gradasi per merek (dipakai di chip, badge, dan latar gambar produk)
const _brandColors = <String, List<Color>>{
  'Semua': [Color(0xFF2563EB), Color(0xFF38BDF8)],
  'Epson': [Color(0xFF2563EB), Color(0xFF38BDF8)],
  'HP': [Color(0xFF2563EB), Color(0xFF38BDF8)],
  'Canon': [Color(0xFF2563EB), Color(0xFF38BDF8)],
};

class ProdukPage extends StatefulWidget {
  const ProdukPage({
    super.key,
    this.initialCategory = 0,
    this.searchQuery = '',
    this.productService,
  });
  final int initialCategory;
  final String searchQuery;
  final SupabaseService? productService;
  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage>
    with SingleTickerProviderStateMixin {
  static const _catalogHeaderFadeDistance = 320.0;
  static const _gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: 14,
    mainAxisSpacing: 14,
    childAspectRatio: .68,
  );

  late final SupabaseService _supabaseService;
  List<Product> _supabaseProducts = [];

  late int selectedCategory;
  late final TextEditingController searchController;
  late final AnimationController _pulse;
  late final ScrollController _catalogScrollController;
  late final ValueNotifier<double> _catalogHeaderOpacity;
  String searchText = '';
  bool isGrid = true;
  bool onlyFavorite = false;
  bool isLoading = true;
  _Sort sort = _Sort.rekomendasi;
  RangeValues? priceRange; // null = semua harga
  List<String> get categories {
    final brands =
        _supabaseProducts
            .map((product) => (product.brand ?? product.category).trim())
            .where((brand) => brand.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return ['Semua', ...brands];
  }

  Color get _base => TintaColors.blue;
  Color get _dark => Color.lerp(_base, Colors.black, .35)!;
  Color get _light => Color.lerp(_base, Colors.white, .3)!;

  List<Map<String, dynamic>> get products => _supabaseProducts
      .map<Map<String, dynamic>>(
        (p) => {
          'id': p.id,
          'name': p.name,
          'image': p.imageUrl ?? '',
          'rawPrice': p.price.toInt(),
          'price': tintaRupiah(p.price.toInt()),
          'brand': (p.brand ?? p.category).trim(),
        },
      )
      .toList();

  RangeValues get _bounds {
    final prices = products.map((p) => p['rawPrice'] as int).toList();
    if (prices.isEmpty) return const RangeValues(0, 100000);
    prices.sort();
    final lo = (prices.first / 1000).floor() * 1000.0;
    var hi = (prices.last / 1000).ceil() * 1000.0;
    if (hi <= lo) hi = lo + 1000;
    return RangeValues(lo, hi);
  }

  int get _activeFilterCount =>
      (priceRange != null ? 1 : 0) +
      (onlyFavorite ? 1 : 0) +
      (sort != _Sort.rekomendasi ? 1 : 0);

  List<Map<String, dynamic>> get filtered {
    final q = searchText.trim().toLowerCase();
    final list = products.where((p) {
      final brand = p['brand'] as String;
      final name = p['name'] as String;
      final raw = p['rawPrice'] as int;
      final categoryOk =
          selectedCategory == 0 ||
          (selectedCategory < categories.length &&
              brand == categories[selectedCategory]);
      final queryOk = q.isEmpty || '$name $brand'.toLowerCase().contains(q);
      final favOk = !onlyFavorite || isFavorite(name);
      final priceOk =
          priceRange == null ||
          (raw >= priceRange!.start && raw <= priceRange!.end);
      return categoryOk && queryOk && favOk && priceOk;
    }).toList();

    switch (sort) {
      case _Sort.termurah:
        list.sort(
          (a, b) => (a['rawPrice'] as int).compareTo(b['rawPrice'] as int),
        );
        break;
      case _Sort.termahal:
        list.sort(
          (a, b) => (b['rawPrice'] as int).compareTo(a['rawPrice'] as int),
        );
        break;
      case _Sort.nama:
        list.sort(
          (a, b) => (a['name'] as String).toLowerCase().compareTo(
            (b['name'] as String).toLowerCase(),
          ),
        );
        break;
      case _Sort.rekomendasi:
        break;
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    _supabaseService = widget.productService ?? SupabaseService();
    selectedCategory = widget.initialCategory;
    searchText = widget.searchQuery;
    searchController = TextEditingController(text: widget.searchQuery);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _catalogHeaderOpacity = ValueNotifier<double>(1);
    _catalogScrollController = ScrollController();
    _catalogScrollController.addListener(_updateCatalogHeaderOpacity);

    _fetchProductsFromSupabase();
  }

  // Fungsi untuk mengambil data produk dari Supabase untuk halaman utama
  Future<void> _fetchProductsFromSupabase() async {
    setState(() => isLoading = true);
    try {
      final list = await _supabaseService.getAllProducts();
      setState(() {
        _supabaseProducts = list;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat produk: $e')));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _updateCatalogHeaderOpacity() {
    if (!_catalogScrollController.hasClients) return;
    _catalogHeaderOpacity.value =
        (1 - _catalogScrollController.offset / _catalogHeaderFadeDistance)
            .clamp(0.0, 1.0)
            .toDouble();
  }

  @override
  void dispose() {
    _catalogScrollController
      ..removeListener(_updateCatalogHeaderOpacity)
      ..dispose();
    _catalogHeaderOpacity.dispose();
    searchController.dispose();
    _pulse.dispose();
    super.dispose();
  }

  // ───────────────────────── Aksi ─────────────────────────

  Future<void> _open(Map<String, dynamic> p) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DetailPage(
          productId: p['id']?.toString(),
          namaProduk: p['name'] as String,
          harga: p['price'] as String,
          gambar: p['image'] as String,
          deskripsi:
              'Tinta ${p['brand']} original untuk kebutuhan cetak harian.',
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _resetAll() {
    searchController.clear();
    setState(() {
      searchText = '';
      selectedCategory = 0;
      sort = _Sort.rekomendasi;
      priceRange = null;
      onlyFavorite = false;
    });
  }

  void _openFilter() {
    final b = _bounds;
    var tempSort = sort;
    var tempFav = onlyFavorite;
    var tempRange = RangeValues(
      (priceRange?.start ?? b.start).clamp(b.start, b.end).toDouble(),
      (priceRange?.end ?? b.end).clamp(b.start, b.end).toDouble(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Filter & urutkan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: TintaColors.ink,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setSheet(() {
                        tempSort = _Sort.rekomendasi;
                        tempFav = false;
                        tempRange = RangeValues(b.start, b.end);
                      }),
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          color: _base,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Urutkan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: TintaColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _Sort.values
                      .map(
                        (s) => ChoiceChip(
                          label: Text(_sortLabels[s]!),
                          selected: tempSort == s,
                          showCheckmark: false,
                          onSelected: (_) => setSheet(() => tempSort = s),
                          selectedColor: _base,
                          backgroundColor: const Color(0xFFF1F4FA),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: tempSort == s
                                ? Colors.white
                                : TintaColors.ink,
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Text(
                      'Rentang harga',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: TintaColors.ink,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${tintaRupiah(tempRange.start.round())} – ${tintaRupiah(tempRange.end.round())}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _base,
                      ),
                    ),
                  ],
                ),
                RangeSlider(
                  values: tempRange,
                  min: b.start,
                  max: b.end,
                  divisions: ((b.end - b.start) / 1000)
                      .round()
                      .clamp(1, 100)
                      .toInt(),
                  activeColor: _base,
                  inactiveColor: _base.withValues(alpha: .15),
                  onChanged: (v) => setSheet(() => tempRange = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: tempFav,
                  activeThumbColor: _base,
                  onChanged: (v) => setSheet(() => tempFav = v),
                  title: const Text(
                    'Hanya favorit',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: TintaColors.ink,
                    ),
                  ),
                  subtitle: Text(
                    '${globalFavorites.length} produk disimpan',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                const SizedBox(height: 10),
                _gradientButton('Tampilkan hasil', () {
                  setState(() {
                    sort = tempSort;
                    onlyFavorite = tempFav;
                    priceRange =
                        (tempRange.start <= b.start && tempRange.end >= b.end)
                        ? null
                        : tempRange;
                  });
                  Navigator.pop(ctx);
                }),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Komponen kecil ─────────────────────────

  Widget _gradientButton(String label, VoidCallback onTap) => Container(
    width: double.infinity,
    height: 50,
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [_dark, _base, _light]),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: _base.withValues(alpha: .4),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _bubble(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: opacity),
    ),
  );

  Widget _glassButton(
    IconData icon,
    VoidCallback onTap, {
    bool active = false,
    int badge = 0,
  }) => GestureDetector(
    onTap: onTap,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: active ? .95 : .18),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: .28)),
          ),
          child: Icon(icon, size: 20, color: active ? _base : Colors.white),
        ),
        if (badge > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                '$badge',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _brandBadge(String brand) {
    final c = _brandColors[brand] ?? _brandColors['Semua']!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: c),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: c[0].withValues(alpha: .4),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        brand,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: .3,
        ),
      ),
    );
  }

  Widget _favButton(Map<String, dynamic> product, {double size = 34}) {
    final name = product['name'] as String;
    final fav = isFavorite(name);
    return FavoriteButton(
      nama: name,
      gambar: product['image'] as String,
      harga: product['rawPrice'] as int,
      productId: product['id']?.toString(),
      size: size * .55,
      buttonSize: size,
      inactiveColor: Colors.grey.shade500,
      inactiveBackgroundColor: Colors.white,
      activeBackgroundColor: Colors.white,
      boxShadow: [
        BoxShadow(
          color: (fav ? const Color(0xFFEF4444) : Colors.black).withValues(
            alpha: .18,
          ),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      showSnackBar: false,
      onChanged: (added) {
        setState(() {});
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                added ? 'Ditambahkan ke favorit' : 'Dihapus dari favorit',
              ),
              duration: const Duration(milliseconds: 1100),
              behavior: SnackBarBehavior.floating,
              backgroundColor: _dark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          );
      },
    );
  }

  Widget _productImage(String src) {
    const fallback = Icon(Icons.print_rounded, size: 42, color: Colors.black26);
    if (src.startsWith('http')) {
      return Image.network(
        src,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.asset(
      src,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => fallback,
    );
  }

  BoxDecoration _imageBg(String brand) => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
  );

  List<BoxShadow> get _cardShadow => [
    BoxShadow(
      color: _base.withValues(alpha: .14),
      blurRadius: 22,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: .04),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  // ───────────────────────── Header ─────────────────────────

  Widget _header(int total) {
    const radius = BorderRadius.vertical(bottom: Radius.circular(32));
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_dark, _base, _light],
        ),
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: _base.withValues(alpha: .38),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned(right: -40, top: -40, child: _bubble(170, .08)),
            Positioned(left: -30, bottom: -55, child: _bubble(130, .06)),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Katalog Produk',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$total produk tersedia',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: .8),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _glassButton(
                          onlyFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          () => setState(() => onlyFavorite = !onlyFavorite),
                          active: onlyFavorite,
                          badge: globalFavorites.length,
                        ),
                        const SizedBox(width: 10),
                        _glassButton(
                          isGrid
                              ? Icons.view_list_rounded
                              : Icons.grid_view_rounded,
                          () => setState(() => isGrid = !isGrid),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .14),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: searchController,
                              onChanged: (v) => setState(() => searchText = v),
                              style: const TextStyle(
                                fontSize: 13,
                                color: TintaColors.ink,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Cari nama tinta atau merek...',
                                hintStyle: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade500,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: _base,
                                ),
                                suffixIcon: searchText.isEmpty
                                    ? null
                                    : IconButton(
                                        onPressed: () {
                                          searchController.clear();
                                          setState(() => searchText = '');
                                        },
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 20,
                                        ),
                                      ),
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: _openFilter,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: .14,
                                      ),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Icon(Icons.tune_rounded, color: _base),
                              ),
                              if (_activeFilterCount > 0)
                                Positioned(
                                  right: -3,
                                  top: -3,
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF4444),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      '$_activeFilterCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Chip merek & info ─────────────────────────

  Widget _brandChip(int i) {
    final name = categories[i];
    final sel = selectedCategory == i;
    final c = _brandColors[name] ?? _brandColors['Semua']!;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () => setState(() => selectedCategory = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            gradient: sel ? LinearGradient(colors: c) : null,
            color: sel ? null : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: sel ? Colors.transparent : const Color(0xFFE5E9F2),
            ),
            boxShadow: [
              BoxShadow(
                color: sel
                    ? c[0].withValues(alpha: .4)
                    : Colors.black.withValues(alpha: .04),
                blurRadius: sel ? 14 : 8,
                offset: Offset(0, sel ? 6 : 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                i == 0 ? Icons.grid_view_rounded : Icons.print_rounded,
                size: 16,
                color: sel ? Colors.white : c[0],
              ),
              const SizedBox(width: 6),
              Text(
                name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : TintaColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniChip(String label, VoidCallback onRemove) => Container(
    margin: const EdgeInsets.only(right: 8),
    padding: const EdgeInsets.only(left: 10, right: 4, top: 4, bottom: 4),
    decoration: BoxDecoration(
      color: _base.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _base,
          ),
        ),
        const SizedBox(width: 2),
        GestureDetector(
          onTap: onRemove,
          child: Icon(Icons.close_rounded, size: 16, color: _base),
        ),
      ],
    ),
  );

  Widget _infoRow(int count) {
    final chips = <Widget>[
      if (priceRange != null)
        _miniChip(
          '${tintaRupiah(priceRange!.start.round())} – ${tintaRupiah(priceRange!.end.round())}',
          () => setState(() => priceRange = null),
        ),
      if (onlyFavorite)
        _miniChip('Favorit', () => setState(() => onlyFavorite = false)),
      if (sort != _Sort.rekomendasi)
        _miniChip(
          _sortLabels[sort]!,
          () => setState(() => sort = _Sort.rekomendasi),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count produk ditemukan',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: TintaColors.ink,
            ),
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: chips),
            ),
          ],
        ],
      ),
    );
  }

  // ───────────────────────── Kartu produk ─────────────────────────

  Widget _gridCard(Map<String, dynamic> p) {
    final name = p['name'] as String;
    final brand = p['brand'] as String;
    return GestureDetector(
      onTap: () => _open(p),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: _cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      clipBehavior: Clip.antiAlias,
                      decoration: _imageBg(brand),
                      child: _productImage(p['image'] as String),
                    ),
                  ),
                  Positioned(top: 14, left: 14, child: _brandBadge(brand)),
                  Positioned(top: 12, right: 12, child: _favButton(p)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: TintaColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p['price'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _base,
                          ),
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [_base, _light]),
                          borderRadius: BorderRadius.circular(11),
                          boxShadow: [
                            BoxShadow(
                              color: _base.withValues(alpha: .4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: Colors.white,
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

  Widget _listCard(Map<String, dynamic> p) {
    final name = p['name'] as String;
    final brand = p['brand'] as String;
    return GestureDetector(
      onTap: () => _open(p),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: _cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 92,
              height: 92,
              clipBehavior: Clip.antiAlias,
              decoration: _imageBg(brand),
              child: _productImage(p['image'] as String),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _brandBadge(brand),
                  const SizedBox(height: 8),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: TintaColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    p['price'] as String,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _base,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _favButton(p, size: 38),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Konten ─────────────────────────

  Widget _skeleton() {
    Widget bar(double w) => Container(
      width: w,
      height: 12,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return SliverFadeTransition(
      opacity: Tween<double>(begin: .45, end: 1).animate(_pulse),
      sliver: SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        sliver: SliverGrid(
          gridDelegate: _gridDelegate,
          delegate: SliverChildBuilderDelegate((_, _) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: _cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(double.infinity),
                        const SizedBox(height: 8),
                        bar(80),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }, childCount: 6),
        ),
      ),
    );
  }

  Widget _empty() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  _base.withValues(alpha: .12),
                  _light.withValues(alpha: .28),
                ],
              ),
            ),
            child: Icon(Icons.search_off_rounded, size: 44, color: _base),
          ),
          const SizedBox(height: 18),
          const Text(
            'Produk tidak ditemukan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: TintaColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Coba kata kunci, merek, atau filter yang lain.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 180,
            child: _gradientButton('Reset pencarian', _resetAll),
          ),
        ],
      ),
    ),
  );

  List<Widget> _contentSlivers(List<Map<String, dynamic>> items) {
    if (isLoading) return [_skeleton()];
    if (items.isEmpty) {
      return [SliverToBoxAdapter(child: _empty())];
    }
    final padding = const EdgeInsets.fromLTRB(20, 8, 20, 24);
    if (isGrid) {
      return [
        SliverPadding(
          padding: padding,
          sliver: SliverGrid(
            gridDelegate: _gridDelegate,
            delegate: SliverChildBuilderDelegate(
              (_, i) => _FadeSlideIn(
                key: ValueKey('g-${items[i]['name']}'),
                index: i,
                child: _gridCard(items[i]),
              ),
              childCount: items.length,
            ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: padding,
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => Padding(
              padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 14),
              child: _FadeSlideIn(
                key: ValueKey('l-${items[i]['name']}'),
                index: i,
                child: _listCard(items[i]),
              ),
            ),
            childCount: items.length,
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final total = products.length;
    final items = filtered;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      extendBody: true,
      body: RefreshIndicator(
        color: _base,
        onRefresh: () async {
          await _fetchProductsFromSupabase();
        },
        child: CustomScrollView(
          controller: _catalogScrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            ValueListenableBuilder<double>(
              valueListenable: _catalogHeaderOpacity,
              child: SliverToBoxAdapter(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _header(total),
                    SizedBox(
                      height: 66,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(20, 12, 10, 10),
                        children: List.generate(categories.length, _brandChip),
                      ),
                    ),
                    _infoRow(items.length),
                  ],
                ),
              ),
              builder: (_, opacity, header) =>
                  SliverOpacity(opacity: opacity, sliver: header!),
            ),
            ..._contentSlivers(items),
          ],
        ),
      ),
    );
  }
}

/// Animasi masuk halus (fade + geser naik) untuk tiap kartu.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ms = 320 + (index > 8 ? 8 : index) * 60;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: ms),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}
