// Layar pembuka sebelum pengguna masuk ke halaman utama.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/tintaku_ui.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../customer/customer_shell.dart';
import '../../admin/admin_pages.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with TickerProviderStateMixin {
  // Durasi loading (ubah di sini kalau mau lebih cepat / lebih lama)
  static const _loadingDuration = Duration(milliseconds: 4800);

  late final AnimationController _progress;
  late final AnimationController _loop;
  late final AnimationController _entry;
  bool _navigated = false;

  static const _messages = [
    'Menyiapkan aplikasi…',
    'Memuat katalog tinta…',
    'Menyinkronkan produk…',
    'Mengecek printer kompatibel…',
    'Hampir selesai…',
  ];

  @override
  void initState() {
    super.initState();
    _entry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
    _progress = AnimationController(vsync: this, duration: _loadingDuration);
    _progress.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 450), () => _go());
      }
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _progress.forward();
    });
  }

  @override
  void dispose() {
    _progress.dispose();
    _loop.dispose();
    _entry.dispose();
    super.dispose();
  }

  void _go() async {
    if (!mounted || _navigated) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _navigated = true;

    final authProvider = context.read<AuthProvider>();
    final customerProvider = context.read<CustomerProvider>();

    Widget destination;

    // Default ke CustomerShell (Beranda) agar bisa browse produk
    destination = const CustomerShell();
    
    // Cek apakah user sudah login untuk restore data profil
    if (authProvider.user != null) {
      if (customerProvider.customer == null) {
        await customerProvider.fetchCustomer(authProvider.userId!);
      }
      if (customerProvider.customer?.role == 'admin') {
        destination = const AdminShell();
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  String get _message {
    final v = _progress.value;
    if (v >= 1) return 'Siap digunakan!';
    final i = (v * _messages.length).floor().clamp(0, _messages.length - 1);
    return _messages[i];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.navy,
    body: Stack(
      children: [
        // gradien dasar
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  TintaColors.navy,
                  Color.lerp(TintaColors.navy, TintaColors.royal, .55)!,
                ],
              ),
            ),
          ),
        ),
        // lingkaran dekoratif yang melayang pelan
        AnimatedBuilder(
          animation: _loop,
          builder: (_, _) {
            final t = _loop.value * 2 * math.pi;
            return Stack(
              children: [
                Positioned(
                  right: -100 + math.sin(t) * 14,
                  top: -70 + math.cos(t) * 14,
                  child: _blob(300, Colors.white.withValues(alpha: .06)),
                ),
                Positioned(
                  left: -90 + math.cos(t) * 16,
                  bottom: -130 + math.sin(t) * 16,
                  child: _blob(340, TintaColors.royal.withValues(alpha: .35)),
                ),
                Positioned(
                  left: 40 + math.sin(t + 1) * 10,
                  top: 140 + math.cos(t + 1) * 12,
                  child: _blob(46, TintaColors.sky.withValues(alpha: .14)),
                ),
                Positioned(
                  right: 50 + math.cos(t + 2) * 10,
                  bottom: 220 + math.sin(t + 2) * 12,
                  child: _blob(32, TintaColors.sky.withValues(alpha: .12)),
                ),
              ],
            );
          },
        ),
        SafeArea(
          child: Column(
            children: [
              Expanded(child: Center(child: _center())),
              _bottom(),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  // ---------- logo + judul + progress ----------
  Widget _center() => SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _logo(),
          const SizedBox(height: 24),
          _fadeUp(
            .25,
            .7,
            const Text(
              'TintaKu',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 32,
                letterSpacing: -.8,
              ),
            ),
          ),
          const SizedBox(height: 6),
          _fadeUp(
            .35,
            .8,
            const Text(
              'Temukan tinta yang tepat untuk printermu',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
            ),
          ),
          const SizedBox(height: 32),
          _fadeUp(.5, 1, _progressBlock()),
        ],
      ),
    ),
  );

  Widget _fadeUp(double from, double to, Widget child) => AnimatedBuilder(
    animation: _entry,
    builder: (_, w) {
      final v = Curves.easeOutCubic.transform(
        Interval(from, to).transform(_entry.value),
      );
      return Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: w),
      );
    },
    child: child,
  );

  Widget _logo() => SizedBox(
    width: 250,
    height: 250,
    child: AnimatedBuilder(
      animation: Listenable.merge([_loop, _entry]),
      builder: (_, _) {
        final entry = Curves.elasticOut.transform(
          Interval(0, .6).transform(_entry.value),
        );
        final breathe = 1 + math.sin(_loop.value * 2 * math.pi) * .025;
        return Stack(
          alignment: Alignment.center,
          children: [
            // ripple
            for (int i = 0; i < 3; i++) _ripple((_loop.value + i / 3) % 1),
            // glow
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: TintaColors.sky.withValues(alpha: .35),
                    blurRadius: 60,
                    spreadRadius: 6,
                  ),
                ],
              ),
            ),
            Transform.scale(
              scale: entry.clamp(0.0, 1.2) * breathe,
              child: Container(
                width: 128,
                height: 128,
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .25),
                      blurRadius: 36,
                      offset: const Offset(0, 16),
                    ),
                    BoxShadow(
                      color: TintaColors.sky.withValues(alpha: .25),
                      blurRadius: 24,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Transform.translate(
                  offset: const Offset(0, -3),
                  child: Image.asset(
                    'assets/img/logo_tintaku.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.water_drop_rounded,
                      color: TintaColors.blue,
                      size: 54,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _ripple(double phase) {
    final size = 130 + phase * 120;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: TintaColors.sky.withValues(alpha: (1 - phase) * .35),
          width: 1.6,
        ),
      ),
    );
  }

  Widget _progressBlock() => AnimatedBuilder(
    animation: _progress,
    builder: (_, _) {
      final v = Curves.easeInOutCubic.transform(_progress.value);
      return SizedBox(
        width: 230,
        child: Column(
          children: [
            // bar gradien dengan glow
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: v.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(
                        colors: [TintaColors.sky, Colors.white],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: TintaColors.sky.withValues(alpha: .7),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (c, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, .4),
                          end: Offset.zero,
                        ).animate(a),
                        child: c,
                      ),
                    ),
                    child: Align(
                      key: ValueKey(_message),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _message,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .75),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  '${(v * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  // ---------- bagian bawah ----------
  Widget _bottom() => FadeTransition(
    opacity: CurvedAnimation(parent: _entry, curve: const Interval(.5, 1)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _badge(Icons.verified_rounded, 'Produk Original'),
              const SizedBox(width: 10),
              _badge(Icons.bolt_rounded, 'Cepat'),
              const SizedBox(width: 10),
              _badge(Icons.lock_rounded, 'Aman'),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Versi 1.0.0',
            style: TextStyle(
              color: Colors.white.withValues(alpha: .4),
              fontSize: 10,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _badge(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: .12)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: TintaColors.sky),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
