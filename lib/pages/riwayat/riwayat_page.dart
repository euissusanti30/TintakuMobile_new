// Menampilkan riwayat pesanan dengan filter dan pengurutan.
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../models/order.dart';
import 'order_detail_page.dart';
import 'order_actions.dart';

enum _Sort { terbaru, terlama, totalTertinggi, totalTerendah }

class _StatusStyle {
  final Color fg;
  final Color bg;
  final IconData icon;
  const _StatusStyle(this.fg, this.bg, this.icon);
}

class _FilterItem {
  final String label;
  final IconData icon;
  const _FilterItem(this.label, this.icon);
}

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});
  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String filter = 'Semua';
  String query = '';
  _Sort sort = _Sort.terbaru;

  static const List<_FilterItem> filters = [
    _FilterItem('Semua', Icons.apps_rounded),
    _FilterItem('Diproses', Icons.hourglass_top_rounded),
    _FilterItem('Dikirim', Icons.local_shipping_outlined),
    _FilterItem('Selesai', Icons.check_circle_outline_rounded),
  ];

  static const List<BoxShadow> _softShadow = [
    BoxShadow(color: Color(0x0F0F172A), blurRadius: 4, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x140F172A), blurRadius: 18, offset: Offset(0, 8)),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ---------- Data ----------

  List<Order> get _allOrders => OrderRepository().orders.reversed.toList();

  bool _matchesFilter(Order o, String f) {
    final s = o.status.toLowerCase();
    if (f == 'Semua') return true;
    if (f == 'Selesai') return s.contains('bayar') || s.contains('selesai');
    return s.contains(f.toLowerCase());
  }

  List<Order> get orders {
    final q = query.trim().toLowerCase();
    var list = _allOrders.where((o) => _matchesFilter(o, filter)).where((o) {
      if (q.isEmpty) return true;
      if (o.id.toString().toLowerCase().contains(q)) return true;
      return o.orderItems.any(
        (it) => (it['nama']?.toString() ?? '').toLowerCase().contains(q),
      );
    }).toList();

    switch (sort) {
      case _Sort.terbaru:
        break; // repository order reversed = newest first
      case _Sort.terlama:
        list = list.reversed.toList();
        break;
      case _Sort.totalTertinggi:
        list.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
        break;
      case _Sort.totalTerendah:
        list.sort((a, b) => a.totalAmount.compareTo(b.totalAmount));
        break;
    }
    return list;
  }

  String _sortLabel(_Sort s) {
    switch (s) {
      case _Sort.terbaru:
        return 'Terbaru';
      case _Sort.terlama:
        return 'Terlama';
      case _Sort.totalTertinggi:
        return 'Total tertinggi';
      case _Sort.totalTerendah:
        return 'Total terendah';
    }
  }

  _StatusStyle _statusStyle(String status) {
    final s = status.toLowerCase();
    if (s.contains('batal')) {
      return const _StatusStyle(
        Color(0xFFDC2626),
        Color(0xFFFEE2E2),
        Icons.cancel_outlined,
      );
    }
    if (s.contains('selesai') || s.contains('bayar')) {
      return const _StatusStyle(
        Color(0xFF15803D),
        Color(0xFFDCFCE7),
        Icons.check_circle_outline_rounded,
      );
    }
    if (s.contains('kirim')) {
      return const _StatusStyle(
        Color(0xFF1D4ED8),
        Color(0xFFDBEAFE),
        Icons.local_shipping_outlined,
      );
    }
    if (s.contains('proses')) {
      return const _StatusStyle(
        Color(0xFFB45309),
        Color(0xFFFEF3C7),
        Icons.hourglass_top_rounded,
      );
    }
    return const _StatusStyle(
      Color(0xFF475569),
      Color(0xFFE2E8F0),
      Icons.info_outline_rounded,
    );
  }

  // ---------- Actions ----------

  void _openSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: TintaColors.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Urutkan Pesanan',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: TintaColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              ..._Sort.values.map((s) {
                final selected = s == sort;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() => sort = s);
                    Navigator.pop(ctx);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _sortLabel(s),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: selected
                                  ? TintaColors.blue
                                  : TintaColors.ink,
                            ),
                          ),
                        ),
                        if (selected)
                          const Icon(
                            Icons.check_rounded,
                            color: TintaColors.blue,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() {});
  }

  void _openDetail(Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderDetailPage(order: order)),
    );
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Riwayat Pesanan',
    subtitle: 'Pantau status pembelianmu',
    extendBody: true,
    child: AnimatedBuilder(
      animation: OrderRepository(),
      builder: (context, _) {
        final all = _allOrders;
        final shown = orders;
        return Column(
          children: [
            if (all.isNotEmpty) _buildSummary(all),
            _buildSearchRow(),
            _buildFilters(all),
            const SizedBox(height: 4),
            Expanded(child: _buildList(all, shown)),
          ],
        );
      },
    ),
  );

  Widget _buildSummary(List<Order> all) {
    num total = 0;
    for (final o in all) {
      total += o.totalAmount;
    }
    final active = all.where((o) => !_matchesFilter(o, 'Selesai')).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              TintaColors.blue,
              Color.lerp(TintaColors.blue, Colors.black, 0.28)!,
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: TintaColors.navy.withValues(alpha: .18),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              Positioned(
                right: -25,
                top: -45,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .06),
                  ),
                ),
              ),
              Positioned(
                right: 68,
                bottom: -62,
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .045),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .16),
                            ),
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RINGKASAN PEMBELIAN',
                                style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 1.1,
                                  color: Colors.white.withValues(alpha: .78),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Aktivitas belanjamu',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.auto_graph_rounded,
                          color: Colors.white.withValues(alpha: .7),
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 17),
                    Text(
                      'Total belanja tercatat',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: .78),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        tintaRupiah(total.toInt()),
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _summaryStat('${all.length}', 'Pesanan'),
                          ),
                          Container(
                            width: 1,
                            height: 26,
                            color: Colors.white.withValues(alpha: .24),
                          ),
                          Expanded(child: _summaryStat('$active', 'Aktif')),
                        ],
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
  }

  Widget _summaryStat(String value, String label) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 15,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: .78),
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

  Widget _buildSearchRow() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
    child: Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TintaColors.line),
              boxShadow: _softShadow,
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => query = v),
              style: const TextStyle(
                fontSize: 12,
                color: TintaColors.ink,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Cari ID pesanan atau nama produk',
                hintStyle: const TextStyle(
                  fontSize: 11,
                  color: TintaColors.muted,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: TintaColors.blue,
                  size: 20,
                ),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: TintaColors.muted,
                          size: 18,
                        ),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => query = '');
                        },
                      ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _openSortSheet,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: TintaColors.line),
                boxShadow: _softShadow,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    color: TintaColors.ink,
                    size: 21,
                  ),
                  if (sort != _Sort.terbaru)
                    Positioned(
                      top: 9,
                      right: 9,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: TintaColors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildFilters(List<Order> all) => SizedBox(
    height: 50,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      children: filters.map((f) {
        final selected = filter == f.label;
        final count = all.where((o) => _matchesFilter(o, f.label)).length;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => filter = f.label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? TintaColors.blue : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: selected ? TintaColors.blue : TintaColors.line,
                ),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                          color: Color(0x332563EB),
                          blurRadius: 12,
                          offset: Offset(0, 5),
                        ),
                      ]
                    : const [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    f.icon,
                    size: 15,
                    color: selected ? Colors.white : TintaColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    f.label,
                    style: TextStyle(
                      color: selected ? Colors.white : TintaColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white.withAlpha(50)
                          : TintaColors.canvas,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : TintaColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );

  Widget _buildList(List<Order> all, List<Order> shown) {
    if (all.isEmpty) {
      return tintaEmpty(
        Icons.receipt_long_outlined,
        'Belum ada pesanan',
        'Pesanan yang sudah dibayar akan muncul di sini.',
      );
    }
    if (shown.isEmpty) {
      return tintaEmpty(
        Icons.search_off_rounded,
        'Pesanan tidak ditemukan',
        'Coba ubah kata kunci atau filter yang digunakan.',
      );
    }
    return RefreshIndicator(
      color: TintaColors.blue,
      onRefresh: _refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        itemCount: shown.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          final delay = i > 6 ? 6 : i;
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 300 + delay * 60),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(
                offset: Offset(0, 18 * (1 - v)),
                child: child,
              ),
            ),
            child: _buildOrderCard(shown[i]),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    final style = _statusStyle(order.status);
    final items = order.orderItems;
    final first = items.isNotEmpty ? items.first : null;
    final firstName = first?['nama']?.toString() ?? '';
    final firstImage = first?['gambar']?.toString() ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: TintaColors.line),
        boxShadow: _softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _openDetail(order),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            TintaColors.blue.withValues(alpha: .13),
                            TintaColors.royal.withValues(alpha: .07),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        color: TintaColors.blue,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.id.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: TintaColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 10,
                                color: TintaColors.muted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formatTanggal(order.date),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: TintaColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _statusBadge(order.status, style),
                  ],
                ),
                const SizedBox(height: 14),
                // Product preview
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: TintaColors.blue.withValues(alpha: .06),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: TintaColors.line),
                        ),
                        child: Image.asset(
                          firstImage,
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
                            Text(
                              firstName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: TintaColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _infoPill(
                                  Icons.shopping_bag_outlined,
                                  '${order.totalBarang} barang',
                                ),
                                if (items.length > 1)
                                  _infoPill(
                                    Icons.layers_outlined,
                                    '+${items.length - 1} produk lainnya',
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Footer
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Belanja',
                            style: TextStyle(
                              fontSize: 10,
                              color: TintaColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tintaRupiah(order.totalAmount),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: TintaColors.blue,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: TintaColors.blue,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .12),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Lihat Detail',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 14,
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
      ),
    );
  }

  Widget _statusBadge(String status, _StatusStyle s) => Container(
    constraints: const BoxConstraints(maxWidth: 118),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: s.bg,
      border: Border.all(color: s.fg.withValues(alpha: .1)),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(s.icon, size: 12, color: s.fg),
        const SizedBox(width: 4),
        Text(
          status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: s.fg,
          ),
        ),
      ],
    ),
  );

  Widget _infoPill(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: TintaColors.line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: TintaColors.muted),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 9,
            color: TintaColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
