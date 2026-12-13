// Pemilihan metode pembayaran dan konfirmasi pembayaran pesanan.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/tintaku_ui.dart';
import '../../admin/admin_store.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../keranjang/keranjang_page.dart';
import '../login/login_page.dart';
import '../success/success_page.dart';

/// Satu metode pembayaran. [asset] = path logo asli (taruh file di assets/img/payment/).
/// Kalau file logo belum ada, otomatis tampil badge teks bermerek (tidak error).
class _Method {
  const _Method(
    this.id,
    this.label,
    this.group,
    this.asset,
    this.color,
    this.icon,
  );
  final String id; // disimpan ke order sebagai metodePembayaran (jangan diubah)
  final String label;
  final String group;
  final String? asset;
  final Color color;
  final IconData icon;
}

const _logoDir = 'assets/img/payment';

const _methods = <_Method>[
  _Method(
    'DANA',
    'DANA',
    'E-Wallet',
    '$_logoDir/dana.png',
    Color(0xFF1689E8),
    Icons.account_balance_wallet_outlined,
  ),
  _Method(
    'OVO',
    'OVO',
    'E-Wallet',
    '$_logoDir/ovo.png',
    Color(0xFF4C2A86),
    Icons.account_balance_wallet_outlined,
  ),
  _Method(
    'GoPay',
    'GoPay',
    'E-Wallet',
    '$_logoDir/gopay.png',
    Color(0xFF00A6A6),
    Icons.account_balance_wallet_outlined,
  ),
  _Method(
    'BCA',
    'BCA Virtual Account',
    'Transfer Bank',
    '$_logoDir/bca.png',
    Color(0xFF1769AA),
    Icons.account_balance_outlined,
  ),
  _Method(
    'Mandiri',
    'Mandiri Virtual Account',
    'Transfer Bank',
    '$_logoDir/mandiri.png',
    Color(0xFF3976C8),
    Icons.account_balance_outlined,
  ),
  _Method(
    'BNI',
    'BNI Virtual Account',
    'Transfer Bank',
    '$_logoDir/bni.png',
    Color(0xFFEA7C24),
    Icons.account_balance_outlined,
  ),
  _Method(
    'BRI',
    'BRI Virtual Account',
    'Transfer Bank',
    '$_logoDir/bri.png',
    Color(0xFF306EB6),
    Icons.account_balance_outlined,
  ),
  _Method(
    'QRIS',
    'QRIS',
    'Lainnya',
    '$_logoDir/qris.png',
    Color(0xFF27364D),
    Icons.qr_code_2_rounded,
  ),
  _Method(
    'COD',
    'Bayar di Tempat',
    'Lainnya',
    null,
    Color(0xFF1B9B6C),
    Icons.payments_outlined,
  ),
];

class PaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> orderItems;
  final int totalAmount;
  final Map<String, String>? deliveryAddress;
  final String kurir;
  final int ongkir;
  final int diskon;
  const PaymentPage({
    super.key,
    required this.orderItems,
    required this.totalAmount,
    this.deliveryAddress,
    this.kurir = '-',
    this.ongkir = 0,
    this.diskon = 0,
  });
  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const _total = Duration(minutes: 15);
  static const _green = Color(0xFF16A34A);
  static const _filters = ['Semua', 'E-Wallet', 'Transfer Bank', 'Lainnya'];

  String selectedMethod = '';
  String _filter = 'Semua';
  bool _showDetail = false;
  Duration _remaining = _total;
  Timer? _timer;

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

  bool get _expired => _remaining == Duration.zero;

  _Method? get _selected {
    for (final m in _methods) {
      if (m.id == selectedMethod) return m;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remaining.inSeconds <= 1) {
        t.cancel();
        setState(() => _remaining = Duration.zero);
      } else {
        setState(() => _remaining -= const Duration(seconds: 1));
      }
    });
  }

  void _renewTime() {
    HapticFeedback.selectionClick();
    setState(() => _remaining = _total);
    _startTimer();
  }

  String get _timeText {
    final m = _remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _remaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get _subtotal => widget.orderItems.fold<int>(
    0,
    (s, e) => s + (e['harga'] as int) * (e['jumlah'] as int),
  );

  // ---------- LOGIC (tidak diubah) ----------
  void _pay() {
    if (selectedMethod.isEmpty) return;
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }
    final order = Order(
      orderItems: widget.orderItems
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      totalAmount: widget.totalAmount,
      status: 'Sudah Bayar',
      metodePembayaran: selectedMethod,
      kurir: widget.kurir,
      ongkir: widget.ongkir,
      diskon: widget.diskon,
      alamat: widget.deliveryAddress == null
          ? null
          : Map<String, String>.from(widget.deliveryAddress!),
    );
    OrderRepository().addOrder(order);
    final customerProvider = context.read<CustomerProvider>();
    final firstItem = widget.orderItems.first;
    AdminStore.instance.addOrder({
      'id': order.id,
      'date':
          '${order.date.day.toString().padLeft(2, '0')} ${order.date.month}/${order.date.year}',
      'customer': authProvider.isLoggedIn ? (customerProvider.customer?.nama ?? 'Pelanggan') : 'Pelanggan',
      'product': firstItem['nama'],
      'image': firstItem['gambar'],
      'qty': order.totalBarang,
      'total': order.totalAmount,
      'status': 'Diproses',
      'payment': selectedMethod,
      'address': widget.deliveryAddress == null
          ? '-'
          : (widget.deliveryAddress!['kota'] ?? '-'),
      'orderRef': order,
    });
    for (final item in widget.orderItems) {
      globalCartItems.removeWhere((e) => e['nama'] == item['nama']);
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => SuccessPage(order: order)),
      (r) => r.isFirst,
    );
  }

  // ---------- konfirmasi sebelum bayar ----------
  void _confirmPay() {
    final m = _selected;
    if (m == null) return;
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: TintaColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 22),
              _MethodLogo(m, size: 68),
              const SizedBox(height: 14),
              const Text(
                'Konfirmasi Pembayaran',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                'Kamu akan membayar dengan ${m.label}',
                style: const TextStyle(fontSize: 12, color: TintaColors.muted),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TintaColors.canvas,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total Bayar',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    Text(
                      tintaRupiah(widget.totalAmount),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                        color: TintaColors.blue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TintaButton(
                      label: 'Batal',
                      outlined: true,
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TintaButton(
                      label: 'Ya, Bayar',
                      icon: Icons.verified_rounded,
                      onPressed: () {
                        Navigator.pop(ctx);
                        _pay();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- build ----------
  @override
  Widget build(BuildContext context) {
    final groups = _filter == 'Semua'
        ? const ['E-Wallet', 'Transfer Bank', 'Lainnya']
        : [_filter];
    final sections = <Widget>[
      _header(),
      _stepper(),
      if (widget.deliveryAddress != null) _deliveryCard(),
      _orderSummary(),
      _filterBar(),
      for (final g in groups) _group(g),
      _methodDetail(),
      _securityNote(),
    ];

    return TintaPage(
      title: 'Pembayaran',
      subtitle: 'Pilih metode pembayaran yang tersedia',
      bottomNavigationBar: _bottomBar(),
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 130),
        itemCount: sections.length,
        itemBuilder: (_, i) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 350 + (i > 6 ? 6 : i) * 70),
          curve: Curves.easeOutCubic,
          builder: (_, v, w) => Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, 18 * (1 - v)),
              child: w,
            ),
          ),
          child: sections[i],
        ),
      ),
    );
  }

  // ---------- header + timer ----------
  Widget _bubble(double d, double a) => Container(
    width: d,
    height: d,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: a),
    ),
  );

  Widget _header() {
    final ratio = (_remaining.inSeconds / _total.inSeconds)
        .clamp(0.0, 1.0)
        .toDouble();
    final low = _remaining.inSeconds <= 180;
    final qty = widget.orderItems.fold<int>(
      0,
      (s, e) => s + (e['jumlah'] as int),
    );
    final radius = BorderRadius.circular(26);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TintaColors.blue, TintaColors.navy],
        ),
        boxShadow: [
          BoxShadow(
            color: TintaColors.blue.withValues(alpha: .35),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned(right: -34, top: -34, child: _bubble(150, .08)),
            Positioned(left: -40, bottom: -64, child: _bubble(160, .06)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                          'Langkah terakhir',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .16),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Total Tagihan',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .8),
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tintaRupiah(widget.totalAmount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$qty item • ${widget.kurir}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .75),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              _expired
                                  ? Icons.timer_off_outlined
                                  : Icons.timer_outlined,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _expired
                                    ? 'Waktu pembayaran habis'
                                    : 'Selesaikan pembayaran dalam',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (!_expired)
                              Text(
                                _timeText,
                                style: TextStyle(
                                  color: low
                                      ? const Color(0xFFFFD166)
                                      : Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 5,
                            backgroundColor: Colors.white.withValues(alpha: .2),
                            valueColor: AlwaysStoppedAnimation(
                              low ? const Color(0xFFFFD166) : Colors.white,
                            ),
                          ),
                        ),
                        if (_expired) ...[
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: _renewTime,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Perbarui waktu',
                                style: TextStyle(
                                  color: TintaColors.navy,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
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
  }

  Widget _stepper() => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _shadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _StepItem(number: '1', title: 'Keranjang', done: true),
          _line(true),
          const _StepItem(number: '2', title: 'Checkout', done: true),
          _line(true),
          const _StepItem(
            number: '3',
            title: 'Bayar',
            done: true,
            active: true,
          ),
        ],
      ),
    ),
  );

  Widget _line(bool done) => Expanded(
    child: Padding(
      padding: const EdgeInsets.only(top: 14, left: 6, right: 6),
      child: Container(
        height: 3,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          color: done ? TintaColors.blue : TintaColors.line,
        ),
      ),
    ),
  );

  // ---------- alamat pengiriman ----------
  Widget _deliveryCard() {
    final a = widget.deliveryAddress!;
    final parts = <String>[];
    for (final k in ['nama', 'alamat', 'kota']) {
      final v = a[k];
      if (v != null && v.trim().isNotEmpty) parts.add(v.trim());
    }
    final text = parts.isEmpty ? '-' : parts.join(', ');
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _shadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _iconBox(Icons.location_on_rounded),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dikirim ke',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: TintaColors.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.kurir != '-')
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: TintaColors.blue.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.kurir,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: TintaColors.blue,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon) => Container(
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: TintaColors.blue.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: TintaColors.blue, size: 20),
  );

  // ---------- ringkasan pesanan + rincian pembayaran ----------
  Widget _thumb(dynamic src) {
    final s = src?.toString() ?? '';
    const fallback = Icon(Icons.print_rounded, size: 20, color: Colors.black26);
    Widget img = fallback;
    if (s.startsWith('http')) {
      img = Image.network(
        s,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (s.isNotEmpty) {
      img = Image.asset(
        s,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Container(
      width: 40,
      height: 40,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: TintaColors.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: TintaColors.line),
      ),
      child: img,
    );
  }

  Widget _orderSummary() {
    final qty = widget.orderItems.fold<int>(
      0,
      (s, e) => s + (e['jumlah'] as int),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _shadow,
        ),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => setState(() => _showDetail = !_showDetail),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _iconBox(Icons.receipt_long_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ringkasan Pesanan',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '$qty item • ketuk untuk lihat produk',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: TintaColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _showDetail ? .5 : 0,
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
              child: _showDetail
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Column(
                        children: [
                          Divider(
                            height: 1,
                            color: TintaColors.line.withValues(alpha: .9),
                          ),
                          const SizedBox(height: 10),
                          for (final e in widget.orderItems)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  _thumb(e['gambar']),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${e['nama']}  x${e['jumlah']}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    tintaRupiah(
                                      (e['harga'] as int) *
                                          (e['jumlah'] as int),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  Divider(
                    height: 1,
                    color: TintaColors.line.withValues(alpha: .9),
                  ),
                  const SizedBox(height: 8),
                  _row('Subtotal', tintaRupiah(_subtotal)),
                  _row('Ongkos Kirim', tintaRupiah(widget.ongkir)),
                  if (widget.diskon > 0)
                    _row(
                      'Diskon',
                      '-${tintaRupiah(widget.diskon)}',
                      color: _green,
                    ),
                  const SizedBox(height: 4),
                  Divider(
                    height: 1,
                    color: TintaColors.line.withValues(alpha: .9),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        tintaRupiah(widget.totalAmount),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: TintaColors.blue,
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

  Widget _row(String l, String v, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            l,
            style: const TextStyle(fontSize: 11.5, color: TintaColors.muted),
          ),
        ),
        Text(
          v,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    ),
  );

  // ---------- filter grup ----------
  Widget _filterBar() => Padding(
    padding: const EdgeInsets.only(top: 22),
    child: SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          for (final f in _filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _filter = f);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: _filter == f ? TintaColors.blue : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _filter == f
                          ? Colors.transparent
                          : TintaColors.line,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _filter == f
                            ? TintaColors.blue.withValues(alpha: .35)
                            : Colors.black.withValues(alpha: .03),
                        blurRadius: _filter == f ? 14 : 8,
                        offset: Offset(0, _filter == f ? 6 : 3),
                      ),
                    ],
                  ),
                  child: Text(
                    f,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _filter == f ? Colors.white : TintaColors.ink,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  // ---------- grup metode ----------
  Widget _group(String group) {
    final list = _methods.where((m) => m.group == group).toList();
    final icon = group == 'E-Wallet'
        ? Icons.account_balance_wallet_rounded
        : group == 'Transfer Bank'
        ? Icons.account_balance_rounded
        : Icons.more_horiz_rounded;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: TintaColors.blue.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 16, color: TintaColors.blue),
                ),
                const SizedBox(width: 10),
                Text(
                  group,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${list.length} metode',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: TintaColors.muted,
                  ),
                ),
              ],
            ),
          ),
          for (final m in list) _methodTile(m),
        ],
      ),
    );
  }

  Widget _methodTile(_Method m) {
    final active = selectedMethod == m.id;
    return Opacity(
      opacity: _expired ? .5 : 1,
      child: GestureDetector(
        onTap: _expired
            ? null
            : () {
                HapticFeedback.selectionClick();
                setState(() => selectedMethod = m.id);
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: active
                ? TintaColors.blue.withValues(alpha: .05)
                : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? TintaColors.blue : TintaColors.line,
              width: active ? 1.6 : 1,
            ),
            boxShadow: active
                ? _shadow
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            children: [
              _MethodLogo(m),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _subtitle(m),
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: TintaColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? TintaColors.blue : Colors.transparent,
                  border: Border.all(
                    color: active ? TintaColors.blue : TintaColors.line,
                    width: 1.6,
                  ),
                ),
                child: active
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(_Method m) => m.group == 'E-Wallet'
      ? 'Bayar melalui ${m.id}'
      : m.group == 'Transfer Bank'
      ? 'Pembayaran Virtual Account'
      : m.id == 'QRIS'
      ? 'Scan dengan aplikasi apa pun'
      : 'Pembayaran langsung';

  // ---------- panduan metode terpilih ----------
  Widget _methodDetail() {
    final m = _selected;
    if (m == null) return const SizedBox.shrink();
    final steps = switch (m.group) {
      'E-Wallet' => [
        'Tekan "Bayar Sekarang"',
        'Buka aplikasi ${m.id} kamu',
        'Konfirmasi pembayaran dengan PIN',
      ],
      'Transfer Bank' => [
        'Tekan "Bayar Sekarang"',
        'Nomor Virtual Account dibuat otomatis',
        'Transfer via ATM / m-banking ${m.id}',
      ],
      _ =>
        m.id == 'QRIS'
            ? [
                'Tekan "Bayar Sekarang"',
                'Scan kode QR yang tampil',
                'Pembayaran terkonfirmasi otomatis',
              ]
            : [
                'Tekan "Bayar Sekarang"',
                'Siapkan uang tunai pas',
                'Bayar ke kurir saat paket tiba',
              ],
    };
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _shadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _MethodLogo(m, size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Cara bayar dengan ${m.label}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (int i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 11,
                      backgroundColor: TintaColors.blue.withValues(alpha: .12),
                      child: Text(
                        '${i + 1}',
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
                        steps[i],
                        style: const TextStyle(fontSize: 11.5, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------- catatan keamanan ----------
  Widget _securityNote() => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TintaColors.pale,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: TintaColors.blue.withValues(alpha: .15)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: TintaColors.blue, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pastikan nominal pembayaran sesuai dengan total tagihan. Mode pembayaran ini merupakan simulasi lokal dan tidak memproses transaksi sungguhan.',
              style: TextStyle(
                fontSize: 11,
                color: TintaColors.navy,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // ---------- bottom bar ----------
  Widget _bottomBar() {
    final m = _selected;
    final can = m != null && !_expired;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .09),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (m == null && !_expired)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: Colors.orange.shade800,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Pilih metode pembayaran terlebih dahulu',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            color: TintaColors.muted,
                            fontSize: 10.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tintaRupiah(widget.totalAmount),
                          style: const TextStyle(
                            color: TintaColors.blue,
                            fontWeight: FontWeight.w900,
                            fontSize: 19,
                          ),
                        ),
                        if (m != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _MethodLogo(m, size: 18),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'via ${m.id}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: TintaColors.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TintaButton(
                      label: 'Bayar Sekarang',
                      icon: Icons.verified_rounded,
                      onPressed: can ? _confirmPay : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Logo metode pembayaran. Memakai file logo asli dari assets; kalau belum ada,
/// tampil badge teks dengan warna merek.
class _MethodLogo extends StatelessWidget {
  const _MethodLogo(this.m, {this.size = 46});
  final _Method m;
  final double size;

  Widget _fallback() {
    if (m.asset == null) return Icon(m.icon, color: m.color, size: size * .5);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        m.id,
        style: TextStyle(
          color: m.color,
          fontWeight: FontWeight.w900,
          fontSize: size * .3,
          letterSpacing: -.3,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * .16),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(size * .3),
      border: Border.all(color: TintaColors.line),
      boxShadow: [
        BoxShadow(
          color: m.color.withValues(alpha: .14),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: m.asset == null
        ? _fallback()
        : Image.asset(
            m.asset!,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => _fallback(),
          ),
  );
}

class _StepItem extends StatelessWidget {
  final String number, title;
  final bool done, active;
  const _StepItem({
    required this.number,
    required this.title,
    this.done = false,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? TintaColors.blue : TintaColors.line,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: TintaColors.blue.withValues(alpha: .35),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: done && !active
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
            : Text(
                number,
                style: TextStyle(
                  color: done ? Colors.white : TintaColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
      const SizedBox(height: 6),
      Text(
        title,
        style: TextStyle(
          fontSize: 10,
          color: done ? TintaColors.blue : TintaColors.muted,
          fontWeight: active ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    ],
  );
}
