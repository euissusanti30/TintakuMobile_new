// Layar konfirmasi setelah pesanan berhasil dibuat.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/tintaku_ui.dart';
import '../../models/order.dart';
import '../customer/customer_shell.dart';
import '../riwayat/order_detail_page.dart';

class SuccessPage extends StatefulWidget {
  final Order order;
  const SuccessPage({super.key, required this.order});
  @override
  State<SuccessPage> createState() => _SuccessPageState();
}

class _SuccessPageState extends State<SuccessPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confetti;
  late final List<_Particle> _particles;

  static const _green = Color(0xFF16A34A);
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static List<BoxShadow> get _shadow => [
    BoxShadow(
      color: TintaColors.blue.withValues(alpha: .10),
      blurRadius: 26,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: .04),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  Order get order => widget.order;

  @override
  void initState() {
    super.initState();
    final r = math.Random();
    const colors = [
      TintaColors.blue,
      Color(0xFFFFB020),
      Color(0xFF16A34A),
      Color(0xFFEF4444),
      Color(0xFF8B5CF6),
    ];
    _particles = List.generate(
      46,
      (_) => _Particle(
        x: r.nextDouble(),
        delay: r.nextDouble() * .35,
        speed: .6 + r.nextDouble() * .6,
        size: 5 + r.nextDouble() * 6,
        sway: r.nextDouble() * 2 * math.pi,
        color: colors[r.nextInt(colors.length)],
        round: r.nextBool(),
      ),
    );
    _confetti = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..forward();
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  String get _dateText {
    final d = order.date;
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${_months[d.month - 1]} ${d.year}, $h:$m WIB';
  }

  void _copyId(BuildContext context) {
    Clipboard.setData(ClipboardData(text: order.id));
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _green,
          margin: const EdgeInsets.fromLTRB(22, 0, 22, 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text(
                'Nomor pesanan disalin',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      backgroundColor: TintaColors.canvas,
      body: Stack(
        children: [
          // lapisan latar lembut
          Positioned(
            top: -120,
            left: -60,
            right: -60,
            child: Container(
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    TintaColors.blue.withValues(alpha: .18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Confetti stays behind the receipt and buttons.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _confetti,
                builder: (_, _) => CustomPaint(
                  painter: _ConfettiPainter(_particles, _confetti.value),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _checkBadge(),
                    const SizedBox(height: 26),
                    _fade(
                      200,
                      Column(
                        children: const [
                          Text(
                            'Pembayaran Berhasil!',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: TintaColors.ink,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Terima kasih telah berbelanja di TintaKu.\nPesananmu sedang kami siapkan.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: TintaColors.muted,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    _fade(350, _receipt(context)),
                    const SizedBox(height: 18),
                    _fade(500, _timeline()),
                    const SizedBox(height: 18),
                    _fade(650, _infoBanner()),
                    const SizedBox(height: 24),
                    _fade(
                      800,
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: TintaButton(
                              label: 'Lihat Detail Pesanan',
                              icon: Icons.receipt_long_rounded,
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => OrderDetailPage(order: order),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: TintaButton(
                              label: 'Kembali ke Beranda',
                              outlined: true,
                              onPressed: () => Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CustomerShell(),
                                ),
                                (r) => false,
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
          ),
        ],
      ),
    ),
  );

  Widget _fade(int ms, Widget child) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 500 + ms),
    curve: Curves.easeOutCubic,
    builder: (_, v, w) => Opacity(
      opacity: v.clamp(0.0, 1.0),
      child: Transform.translate(offset: Offset(0, 22 * (1 - v)), child: w),
    ),
    child: child,
  );

  // ---------- ikon centang animasi ----------
  Widget _checkBadge() => SizedBox(
    width: 190,
    height: 190,
    child: Stack(
      alignment: Alignment.center,
      children: [
        for (final s in const [190.0, 154.0])
          TweenAnimationBuilder<double>(
            tween: Tween(begin: .4, end: 1),
            duration: Duration(milliseconds: s > 160 ? 900 : 700),
            curve: Curves.easeOutBack,
            builder: (_, v, _) => Container(
              width: s * v,
              height: s * v,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: TintaColors.blue.withValues(alpha: s > 160 ? .06 : .10),
              ),
            ),
          ),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Container(
            width: 118,
            height: 118,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [TintaColors.blue, TintaColors.royal],
              ),
              boxShadow: [
                BoxShadow(
                  color: TintaColors.blue.withValues(alpha: .45),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 68,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );

  // ---------- struk ----------
  Widget _receipt(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: _shadow,
    ),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    'Detail Transaksi',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _green.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 7, color: _green),
                        SizedBox(width: 5),
                        Text(
                          'Lunas',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: _green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _row(
                'Nomor Pesanan',
                order.id,
                trailing: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _copyId(context),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.copy_rounded,
                      size: 15,
                      color: TintaColors.blue,
                    ),
                  ),
                ),
              ),
              _row('Tanggal', _dateText),
              _row('Jumlah Barang', '${order.totalBarang} item'),
              _row('Metode Pembayaran', order.metodePembayaran),
            ],
          ),
        ),
        _ticketDivider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Pembayaran',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              ),
              Text(
                tintaRupiah(order.totalAmount),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 19,
                  color: TintaColors.blue,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _ticketDivider() => SizedBox(
    height: 20,
    child: Row(
      children: [
        Container(
          width: 10,
          decoration: const BoxDecoration(
            color: TintaColors.canvas,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, c) {
              final n = (c.maxWidth / 9).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  n,
                  (_) =>
                      Container(width: 5, height: 1.5, color: TintaColors.line),
                ),
              );
            },
          ),
        ),
        Container(
          width: 10,
          decoration: const BoxDecoration(
            color: TintaColors.canvas,
            borderRadius: BorderRadius.horizontal(left: Radius.circular(10)),
          ),
        ),
      ],
    ),
  );

  Widget _row(String label, String value, {Widget? trailing}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: TintaColors.muted, fontSize: 11.5),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: TintaColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 4), trailing],
      ],
    ),
  );

  // ---------- timeline status ----------
  Widget _timeline() {
    const steps = [
      (Icons.payments_rounded, 'Dibayar'),
      (Icons.inventory_2_rounded, 'Diproses'),
      (Icons.local_shipping_rounded, 'Dikirim'),
      (Icons.home_rounded, 'Diterima'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Pesanan',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < steps.length; i++) ...[
                _timelineNode(
                  steps[i].$1,
                  steps[i].$2,
                  done: i == 0,
                  current: i == 1,
                ),
                if (i < steps.length - 1)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 17),
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i == 0 ? TintaColors.blue : TintaColors.line,
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _timelineNode(
    IconData icon,
    String label, {
    bool done = false,
    bool current = false,
  }) {
    final on = done || current;
    return SizedBox(
      width: 58,
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? TintaColors.blue
                  : (current
                        ? TintaColors.blue.withValues(alpha: .12)
                        : TintaColors.canvas),
              border: current
                  ? Border.all(color: TintaColors.blue, width: 1.6)
                  : null,
              boxShadow: done
                  ? [
                      BoxShadow(
                        color: TintaColors.blue.withValues(alpha: .35),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              done ? Icons.check_rounded : icon,
              size: 19,
              color: done
                  ? Colors.white
                  : (on ? TintaColors.blue : TintaColors.muted),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: on ? FontWeight.w800 : FontWeight.w600,
              color: on ? TintaColors.blue : TintaColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- info tambahan ----------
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
        Icon(
          Icons.notifications_active_outlined,
          color: TintaColors.blue,
          size: 22,
        ),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Kami akan memberi kabar saat pesananmu diproses dan dikirim. Pantau statusnya kapan saja lewat Riwayat Pesanan.',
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
}

// ---------- confetti ----------
class _Particle {
  final double x, delay, speed, size, sway;
  final Color color;
  final bool round;
  const _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.sway,
    required this.color,
    required this.round,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;
  _ConfettiPainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final progress = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (progress <= 0 || progress >= 1) continue;
      final travel = (progress * p.speed).clamp(0.0, 1.0);
      final dx = p.x * size.width + math.sin(travel * 8 + p.sway) * 22;
      final dy = -20 + travel * (size.height * 0.95);
      final fade = progress > .8 ? (1 - progress) / .2 : 1.0;
      final paint = Paint()..color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(travel * 10 + p.sway);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * .5,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
