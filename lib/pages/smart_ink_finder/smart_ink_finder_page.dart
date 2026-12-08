// Panduan memilih tinta berdasarkan kebutuhan atau tipe printer pengguna.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/tintaku_ui.dart';
import '../detail/detail_page.dart';

class SmartInkFinderPage extends StatefulWidget {
  const SmartInkFinderPage({super.key});
  @override
  State<SmartInkFinderPage> createState() => _SmartInkFinderPageState();
}

class _SmartInkFinderPageState extends State<SmartInkFinderPage> {
  String brand = 'Canon';
  String printer = 'G2010';
  bool searched = false;
  bool loading = false;
  bool showTips = false;
  String resultBrand = '';
  String resultPrinter = '';
  final List<(String, String)> history = [];
  final GlobalKey _resultKey = GlobalKey();

  final Map<String, List<String>> printers = const {
    'Canon': ['G2010', 'G3010', 'G4010', 'G1010'],
    'Epson': ['L3210', 'L3250', 'L3110', 'L3150'],
    'HP': ['Smart Tank 515', 'Smart Tank 520', 'Ink Tank 315'],
  };

  static const _brandColors = {
    'Canon': Color(0xFFD71920),
    'Epson': Color(0xFF1F4FA3),
    'HP': Color(0xFF0096D6),
  };

  static const _green = Color(0xFF16A34A);

  static List<BoxShadow> get _shadow => [
    BoxShadow(
      color: TintaColors.blue.withValues(alpha: .08),
      blurRadius: 22,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: .04),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  List<Map<String, String>> get recommended {
    final b = searched ? resultBrand : brand;
    if (b == 'Canon') {
      return [
        {
          'name': 'Canon GI-790 Black',
          'price': 'Rp 160.000',
          'image': 'assets/img/canon_hitam.png.jpeg',
          'desc': 'Tinta Canon GI-790 untuk printer seri G yang kompatibel.',
        },
        {
          'name': 'Canon GI-790 Color',
          'price': 'Rp 160.000',
          'image': 'assets/img/canon_magenta.png.jpeg',
          'desc':
              'Tinta warna Canon GI-790 untuk printer seri G yang kompatibel.',
        },
      ];
    }
    if (b == 'Epson') {
      return [
        {
          'name': 'Epson 003 Black',
          'price': 'Rp 200.000',
          'image': 'assets/img/epson_hitam.png.jpeg',
          'desc':
              'Tinta Epson 003 untuk printer EcoTank seri L yang kompatibel.',
        },
        {
          'name': 'Epson 003 Cyan',
          'price': 'Rp 200.000',
          'image': 'assets/img/epson_cyan.png.jpeg',
          'desc':
              'Tinta Epson 003 warna cyan untuk printer EcoTank seri L yang kompatibel.',
        },
      ];
    }
    return [
      {
        'name': 'HP GT53 Black',
        'price': 'Rp 220.000',
        'image': 'assets/img/hp_hitam.png.jpeg',
        'desc': 'Tinta HP GT53 untuk perangkat Smart Tank yang kompatibel.',
      },
      {
        'name': 'HP GT52 Yellow',
        'price': 'Rp 220.000',
        'image': 'assets/img/hp_yellow.png.jpeg',
        'desc':
            'Tinta HP GT52 warna yellow untuk perangkat Smart Tank yang kompatibel.',
      },
    ];
  }

  Color _inkColor(String name) {
    final n = name.toLowerCase();
    if (n.contains('black')) return const Color(0xFF1F2937);
    if (n.contains('cyan')) return const Color(0xFF06B6D4);
    if (n.contains('magenta')) return const Color(0xFFE11D8F);
    if (n.contains('yellow')) return const Color(0xFFFACC15);
    return TintaColors.blue;
  }

  Future<void> _search({String? b, String? p}) async {
    if (loading) return;
    HapticFeedback.mediumImpact();
    setState(() {
      if (b != null) {
        brand = b;
        printer = p ?? printers[b]!.first;
      }
      loading = true;
      searched = false;
    });
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      loading = false;
      searched = true;
      resultBrand = brand;
      resultPrinter = printer;
      history.removeWhere((h) => h.$1 == brand && h.$2 == printer);
      history.insert(0, (brand, printer));
      if (history.length > 4) history.removeLast();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _resultKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          alignment: .05,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Smart Ink Finder',
    subtitle: 'Cari tinta sesuai printer kamu',
    child: ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
      children: [
        _hero(),
        const SizedBox(height: 22),
        _selectorCard(),
        if (history.isNotEmpty) ...[const SizedBox(height: 18), _historyRow()],
        const SizedBox(height: 16),
        _tipsCard(),
        const SizedBox(height: 12),
        _infoBanner(),
        if (loading) _loadingSkeleton(),
        if (searched) _results(),
      ],
    ),
  );

  // ---------- hero ----------
  Widget _hero() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [TintaColors.blue, TintaColors.navy],
      ),
      boxShadow: [
        BoxShadow(
          color: TintaColors.blue.withValues(alpha: .35),
          blurRadius: 26,
          offset: const Offset(0, 12),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          right: -30,
          top: -30,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: .07),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Pencarian pintar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Jangan salah\npilih tinta.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih merek dan tipe printer untuk melihat tinta yang cocok.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .82),
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .16),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.manage_search_rounded,
                color: Colors.white,
                size: 38,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ---------- selector ----------
  Widget _selectorCard() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: _shadow,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepLabel('1', 'Pilih Merek Printer'),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final b in printers.keys) ...[
              Expanded(child: _brandTile(b)),
              if (b != printers.keys.last) const SizedBox(width: 10),
            ],
          ],
        ),
        const SizedBox(height: 22),
        _stepLabel('2', 'Pilih Tipe Printer'),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Wrap(
            key: ValueKey(brand),
            spacing: 8,
            runSpacing: 8,
            children: [for (final p in printers[brand]!) _printerChip(p)],
          ),
        ),
        const SizedBox(height: 22),
        TintaButton(
          label: loading ? 'Mencari…' : 'Cari Tinta Sekarang',
          icon: Icons.search_rounded,
          onPressed: loading ? null : () => _search(),
        ),
      ],
    ),
  );

  Widget _stepLabel(String n, String text) => Row(
    children: [
      CircleAvatar(
        radius: 11,
        backgroundColor: TintaColors.blue,
        child: Text(
          n,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
      ),
    ],
  );

  Widget _brandTile(String b) {
    final sel = brand == b;
    final c = _brandColors[b]!;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          brand = b;
          printer = printers[b]!.first;
          searched = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: sel ? c.withValues(alpha: .07) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: sel ? c : TintaColors.line,
            width: sel ? 1.8 : 1,
          ),
          boxShadow: sel
              ? [
                  BoxShadow(
                    color: c.withValues(alpha: .2),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              child: Text(
                b[0],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              b,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: sel ? c : TintaColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _printerChip(String p) {
    final sel = printer == p;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          printer = p;
          searched = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: sel ? TintaColors.blue : TintaColors.canvas,
          borderRadius: BorderRadius.circular(30),
          boxShadow: sel
              ? [
                  BoxShadow(
                    color: TintaColors.blue.withValues(alpha: .3),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.print_outlined,
              size: 15,
              color: sel ? Colors.white : TintaColors.muted,
            ),
            const SizedBox(width: 7),
            Text(
              p,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: sel ? Colors.white : TintaColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- riwayat ----------
  Widget _historyRow() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Icon(Icons.history_rounded, size: 18, color: TintaColors.blue),
          const SizedBox(width: 8),
          const Text(
            'Pencarian Terakhir',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(history.clear),
            child: const Text(
              'Hapus',
              style: TextStyle(
                fontSize: 11,
                color: TintaColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: history.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final h = history[i];
            return GestureDetector(
              onTap: () => _search(b: h.$1, p: h.$2),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 5,
                      backgroundColor: _brandColors[h.$1],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${h.$1} ${h.$2}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ],
  );

  // ---------- tips ----------
  Widget _tipsCard() => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: _shadow,
    ),
    child: Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => showTips = !showTips),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.lightbulb_outline_rounded,
                    color: Colors.orange.shade800,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tidak tahu tipe printermu?',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Lihat cara menemukannya',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: TintaColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: showTips ? .5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: TintaColors.blue,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: showTips
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    children: const [
                      _TipStep(
                        n: '1',
                        text:
                            'Lihat bagian depan atau atas printer, biasanya ada tulisan merek dan seri.',
                      ),
                      _TipStep(
                        n: '2',
                        text:
                            'Cek stiker di bagian belakang atau bawah printer untuk kode model lengkap.',
                      ),
                      _TipStep(
                        n: '3',
                        text:
                            'Cocokkan kode tersebut dengan pilihan tipe di atas.',
                      ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    ),
  );

  Widget _infoBanner() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: TintaColors.pale,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: TintaColors.blue.withValues(alpha: .15)),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, color: TintaColors.blue, size: 21),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Periksa kembali kode printer dan kode tinta pada label perangkat. Rekomendasi di sini merupakan pencocokan data lokal.',
            style: TextStyle(
              fontSize: 11,
              color: TintaColors.navy,
              height: 1.45,
            ),
          ),
        ),
      ],
    ),
  );

  // ---------- loading ----------
  Widget _loadingSkeleton() => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      children: [
        const SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: TintaColors.blue,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Mencocokkan tinta untuk printer kamu…',
          style: TextStyle(
            fontSize: 11.5,
            color: TintaColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < 2; i++)
          Container(
            height: 118,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: _shadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 86,
                  height: 96,
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: TintaColors.canvas,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 12,
                        width: 130,
                        decoration: BoxDecoration(
                          color: TintaColors.canvas,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 12,
                        width: 80,
                        decoration: BoxDecoration(
                          color: TintaColors.canvas,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        height: 30,
                        width: 100,
                        decoration: BoxDecoration(
                          color: TintaColors.canvas,
                          borderRadius: BorderRadius.circular(15),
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
  );

  // ---------- hasil ----------
  Widget _results() {
    final list = recommended;
    return Column(
      key: _resultKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _green.withValues(alpha: .14),
                _green.withValues(alpha: .05),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _green.withValues(alpha: .35)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: _green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$resultBrand $resultPrinter',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${list.length} tinta kompatibel ditemukan',
                      style: const TextStyle(
                        fontSize: 11,
                        color: _green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < list.length; i++)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 400 + i * 120),
            curve: Curves.easeOutCubic,
            builder: (_, v, w) => Opacity(
              opacity: v,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - v)),
                child: w,
              ),
            ),
            child: _productCard(list[i]),
          ),
      ],
    );
  }

  Widget _productCard(Map<String, String> p) {
    final ink = _inkColor(p['name']!);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _shadow,
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 92,
                height: 104,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: TintaColors.canvas,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Image.asset(
                  p['image']!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.inventory_2_outlined,
                    color: TintaColors.blue,
                    size: 38,
                  ),
                ),
              ),
              Positioned(
                left: 8,
                top: 8,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: ink.withValues(alpha: .4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _green.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded, size: 11, color: _green),
                      SizedBox(width: 4),
                      Text(
                        'Kompatibel',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: _green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  p['name']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p['price']!,
                  style: const TextStyle(
                    color: TintaColors.blue,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Rekomendasi data lokal',
                  style: TextStyle(fontSize: 10, color: TintaColors.muted),
                ),
                const SizedBox(height: 10),
                TintaButton(
                  label: 'Lihat Detail',
                  compact: true,
                  outlined: true,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        namaProduk: p['name']!,
                        harga: p['price']!,
                        gambar: p['image']!,
                        deskripsi: p['desc']!,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TipStep extends StatelessWidget {
  final String n, text;
  const _TipStep({required this.n, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: TintaColors.blue.withValues(alpha: .12),
          child: Text(
            n,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: TintaColors.blue,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 11.5, height: 1.4),
          ),
        ),
      ],
    ),
  );
}
