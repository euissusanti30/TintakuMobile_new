// Pendaftaran akun pengguna beserta validasi data dan input.
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/tintaku_ui.dart';
import '../../admin/admin_store.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../login/login_page.dart';

class RegistrasiPage extends StatefulWidget {
  const RegistrasiPage({super.key});
  @override
  State<RegistrasiPage> createState() => _RegistrasiPageState();
}

class _RegistrasiPageState extends State<RegistrasiPage> {
  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool obscure1 = true, obscure2 = true, agree = false, loading = false;

  static const _cyan = Color(0xFF22D3EE);
  static const _red = Color(0xFFE5484D);
  static const _green = Color(0xFF16A34A);

  @override
  void initState() {
    super.initState();
    for (final c in [
      namaController,
      emailController,
      passwordController,
      confirmPasswordController,
    ]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _toast(String msg, {bool error = true}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(22, 0, 22, 20),
          backgroundColor: error ? _red : _green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              Icon(
                error ? Icons.error_rounded : Icons.check_circle_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  msg,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  // ---------- LOGIC (tidak diubah) ----------
  void _register() {
    final name = namaController.text.trim();
    final email = emailController.text.trim();
    final pass = passwordController.text;
    if (name.isEmpty ||
        email.isEmpty ||
        pass.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      HapticFeedback.heavyImpact();
      _toast('Lengkapi semua data terlebih dahulu.');
      return;
    }
    if (!email.contains('@')) {
      HapticFeedback.heavyImpact();
      _toast('Format email belum valid.');
      return;
    }
    if (pass.length < 6) {
      HapticFeedback.heavyImpact();
      _toast('Password minimal 6 karakter.');
      return;
    }
    if (pass != confirmPasswordController.text) {
      HapticFeedback.heavyImpact();
      _toast('Konfirmasi password tidak sama.');
      return;
    }
    if (!agree) {
      HapticFeedback.heavyImpact();
      _toast('Setujui syarat dan ketentuan terlebih dahulu.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => loading = true);
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      if (registeredUsers.any(
        (u) => u['email']?.toLowerCase() == email.toLowerCase(),
      )) {
        setState(() => loading = false);
        _toast('Email sudah terdaftar. Silakan login.');
        return;
      }
      registeredUsers.add({'nama': name, 'email': email});
      AdminStore.instance.customers.add({
        'name': name,
        'email': email,
        'phone': '-',
      });
      AdminStore.instance.notifyListeners();
      setState(() => loading = false);
      _toast('Akun berhasil dibuat. Silakan login.', error: false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    });
  }

  // ---------- kekuatan password ----------
  String get _pw => passwordController.text;
  bool get _okLen6 => _pw.length >= 6;
  bool get _okLen8 => _pw.length >= 8;
  bool get _okCase =>
      RegExp(r'[a-z]').hasMatch(_pw) && RegExp(r'[A-Z]').hasMatch(_pw);
  bool get _okDigit => RegExp(r'\d').hasMatch(_pw);
  bool get _okSymbol => RegExp(r'[^A-Za-z0-9]').hasMatch(_pw);

  // 0 = kosong, 1 = terlalu pendek/lemah, 2 = sedang, 3 = kuat, 4 = sangat kuat
  int get _level {
    if (_pw.isEmpty) return 0;
    if (!_okLen6) return 1;
    final score = [
      _okLen8,
      _okCase,
      _okDigit,
      _okSymbol,
    ].where((e) => e).length;
    if (score <= 1) return 1;
    if (score == 2) return 2;
    if (score == 3) return 3;
    return 4;
  }

  static const _levelNames = ['', 'Lemah', 'Sedang', 'Kuat', 'Sangat Kuat'];
  static const _levelColors = [
    Colors.transparent,
    Color(0xFFE5484D),
    Color(0xFFF59E0B),
    Color(0xFF84CC16),
    Color(0xFF16A34A),
  ];

  double get _completion {
    int n = 0;
    if (namaController.text.trim().isNotEmpty) n++;
    if (emailController.text.contains('@')) n++;
    if (_okLen6) n++;
    if (confirmPasswordController.text.isNotEmpty &&
        confirmPasswordController.text == _pw)
      n++;
    return n / 4;
  }

  // ---------- gradient glow ----------
  Widget _glow({
    required Widget child,
    required double radius,
    double blur = 18,
    double opacity = .5,
    double inset = 14,
    double dy = 16,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: inset,
          right: inset,
          top: dy,
          bottom: -dy * .6,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: LinearGradient(
                  colors: [
                    TintaColors.blue.withValues(alpha: opacity),
                    TintaColors.royal.withValues(alpha: opacity),
                    _cyan.withValues(alpha: opacity * .8),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.canvas,
    body: Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 300,
          child: _headerBackground(),
        ),
        SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(22, 6, 22, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _backButton(),
                const SizedBox(height: 6),
                _brandHeader(),
                const SizedBox(height: 24),
                _anim(0, _formCard()),
                const SizedBox(height: 22),
                _anim(1, _footer()),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _anim(int i, Widget child) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 550 + i * 150),
    curve: Curves.easeOutCubic,
    builder: (_, v, w) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 26 * (1 - v)), child: w),
    ),
    child: child,
  );

  Widget _headerBackground() => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(42)),
    child: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TintaColors.blue, TintaColors.royal, TintaColors.navy],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .08),
              ),
            ),
          ),
          Positioned(
            left: -60,
            bottom: -30,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .06),
              ),
            ),
          ),
          Positioned(
            right: 36,
            bottom: 50,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _cyan.withValues(alpha: .18),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _backButton() => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Material(
      color: Colors.white.withValues(alpha: .18),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.maybePop(context),
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
        ),
      ),
    ),
  );

  Widget _brandHeader() => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Bergabung dengan TintaKu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Buat akun baru',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Simpan alamat, produk favorit, dan riwayat pesananmu.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: .82),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 14),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: .6, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.elasticOut,
        builder: (_, v, w) => Transform.scale(scale: v, child: w),
        child: Container(
          width: 74,
          height: 74,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .22),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Image.asset(
            'assets/img/logo_tintaku.png',
            errorBuilder: (_, __, ___) => const Icon(
              Icons.storefront_rounded,
              color: TintaColors.blue,
              size: 34,
            ),
          ),
        ),
      ),
    ],
  );

  // ---------- kartu form ----------
  Widget _formCard() {
    final email = emailController.text.trim();
    final emailOk = email.contains('@') && email.contains('.');
    final confirm = confirmPasswordController.text;
    final confirmFilled = confirm.isNotEmpty;
    final match = confirmFilled && confirm == _pw;

    return _glow(
      radius: 28,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _progress(),
            const SizedBox(height: 20),
            _label('Nama Lengkap'),
            _GlowField(
              controller: namaController,
              hint: 'Masukkan nama lengkap',
              leading: _iconTile(Icons.badge_rounded),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            _label('Email atau No. HP'),
            _GlowField(
              controller: emailController,
              hint: 'nama@email.com',
              leading: _iconTile(Icons.mail_rounded),
              keyboardType: TextInputType.emailAddress,
              suffix: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: emailOk
                    ? const Padding(
                        key: ValueKey('ok'),
                        padding: EdgeInsets.only(right: 10),
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: _green,
                          size: 20,
                        ),
                      )
                    : const SizedBox(key: ValueKey('no'), width: 10),
              ),
            ),
            const SizedBox(height: 16),
            _label('Password'),
            _GlowField(
              controller: passwordController,
              hint: 'Minimal 6 karakter',
              leading: _iconTile(Icons.lock_rounded),
              obscure: obscure1,
              suffix: _eye(
                obscure1,
                () => setState(() => obscure1 = !obscure1),
              ),
            ),
            _strengthMeter(),
            const SizedBox(height: 16),
            _label('Konfirmasi Password'),
            _GlowField(
              controller: confirmPasswordController,
              hint: 'Ulangi password',
              leading: _iconTile(Icons.lock_reset_rounded),
              obscure: obscure2,
              error: confirmFilled && !match,
              suffix: _eye(
                obscure2,
                () => setState(() => obscure2 = !obscure2),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topLeft,
              child: confirmFilled
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6, left: 4),
                      child: Row(
                        children: [
                          Icon(
                            match
                                ? Icons.check_circle_rounded
                                : Icons.error_outline_rounded,
                            size: 14,
                            color: match ? _green : _red,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            match ? 'Password cocok' : 'Password belum sama',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: match ? _green : _red,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: 16),
            _agreeRow(),
            const SizedBox(height: 18),
            _registerButton(),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Divider(color: TintaColors.line.withValues(alpha: .9)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'atau daftar dengan',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(color: TintaColors.line.withValues(alpha: .9)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _socialButton(
                    label: 'Google',
                    logo: const SizedBox(
                      width: 22,
                      height: 22,
                      child: CustomPaint(painter: _GoogleLogoPainter()),
                    ),
                    onTap: () => _toast(
                      'Daftar dengan Google belum diaktifkan pada mode lokal.',
                      error: false,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _socialButton(
                    label: 'Apple',
                    logo: const Icon(
                      Icons.apple,
                      size: 25,
                      color: Colors.black,
                    ),
                    onTap: () => _toast(
                      'Daftar dengan Apple belum diaktifkan pada mode lokal.',
                      error: false,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Sudah punya akun? ',
                  style: TextStyle(fontSize: 12.5, color: TintaColors.muted),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  ),
                  child: const Text(
                    'Login',
                    style: TextStyle(
                      color: TintaColors.blue,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _progress() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Text(
            'Kelengkapan data',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: TintaColors.muted,
            ),
          ),
          const Spacer(),
          Text(
            '${(_completion * 100).round()}%',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: TintaColors.blue,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Container(height: 7, color: TintaColors.canvas),
            AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              widthFactor: _completion.clamp(0.02, 1.0),
              child: Container(
                height: 7,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [TintaColors.blue, _cyan]),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 2),
    child: Text(
      t,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 12.5,
        color: TintaColors.ink,
      ),
    ),
  );

  Widget _iconTile(IconData icon) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(11),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [TintaColors.blue, TintaColors.royal],
      ),
    ),
    child: Icon(icon, size: 18, color: Colors.white),
  );

  Widget _eye(bool obscure, VoidCallback onTap) => IconButton(
    onPressed: onTap,
    icon: Icon(
      obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      size: 20,
      color: TintaColors.muted,
    ),
  );

  // ---------- meter tingkat kesulitan password ----------
  Widget _strengthMeter() {
    final lv = _level;
    final color = _levelColors[lv];
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: _pw.isEmpty
          ? const SizedBox(width: double.infinity)
          : Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: .25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        lv >= 3 ? Icons.shield_rounded : Icons.shield_outlined,
                        size: 18,
                        color: color,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Kekuatan password',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: TintaColors.muted,
                        ),
                      ),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _levelNames[lv],
                          key: ValueKey(lv),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (int i = 1; i <= 4; i++) ...[
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            height: 7,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              color: i <= lv ? color : TintaColors.line,
                              boxShadow: i <= lv
                                  ? [
                                      BoxShadow(
                                        color: color.withValues(alpha: .4),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        ),
                        if (i < 4) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _req('Min. 6 karakter', _okLen6),
                      _req('8+ karakter', _okLen8),
                      _req('Huruf besar & kecil', _okCase),
                      _req('Angka', _okDigit),
                      _req('Simbol (!@#)', _okSymbol),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _req(String text, bool ok) => AnimatedContainer(
    duration: const Duration(milliseconds: 220),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: ok ? _green.withValues(alpha: .12) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: ok ? _green.withValues(alpha: .4) : TintaColors.line,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          ok
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 13,
          color: ok ? _green : TintaColors.muted,
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: ok ? _green : TintaColors.muted,
          ),
        ),
      ],
    ),
  );

  Widget _agreeRow() => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => agree = !agree),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: agree ? TintaColors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: agree ? TintaColors.blue : TintaColors.line,
              width: 1.6,
            ),
            boxShadow: agree
                ? [
                    BoxShadow(
                      color: TintaColors.blue.withValues(alpha: .3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: agree
              ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
              : null,
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 2),
            child: Text(
              'Saya menyetujui syarat dan ketentuan TintaKu.',
              style: TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: TintaColors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _registerButton() => Container(
    height: 54,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      gradient: LinearGradient(colors: [TintaColors.blue, TintaColors.royal]),
      boxShadow: [
        BoxShadow(
          color: TintaColors.blue.withValues(alpha: .45),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: _cyan.withValues(alpha: .25),
          blurRadius: 22,
          offset: const Offset(6, 12),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: loading ? null : _register,
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: loading
                ? const SizedBox(
                    key: ValueKey('l'),
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    key: ValueKey('t'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_add_alt_1_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 9),
                      Text(
                        'Buat Akun',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .3,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    ),
  );

  Widget _socialButton({
    required String label,
    required Widget logo,
    required VoidCallback onTap,
  }) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: TintaColors.line),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .06),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              logo,
              const SizedBox(width: 9),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _footer() => const Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline_rounded, size: 13, color: TintaColors.muted),
          SizedBox(width: 5),
          Text(
            'Data kamu aman bersama TintaKu',
            style: TextStyle(
              color: TintaColors.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ],
  );
}

// ---------- kolom input dengan glow saat fokus ----------
class _GlowField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final Widget leading;
  final bool obscure;
  final bool error;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final Widget? suffix;
  const _GlowField({
    required this.controller,
    required this.hint,
    required this.leading,
    this.obscure = false,
    this.error = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.suffix,
  });

  @override
  State<_GlowField> createState() => _GlowFieldState();
}

class _GlowFieldState extends State<_GlowField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
      decoration: BoxDecoration(
        color: focused ? Colors.white : TintaColors.canvas,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.error
              ? const Color(0xFFE5484D)
              : (focused ? TintaColors.blue : Colors.transparent),
          width: 1.6,
        ),
        boxShadow: focused
            ? [
                BoxShadow(
                  color: TintaColors.blue.withValues(alpha: .22),
                  blurRadius: 16,
                  offset: const Offset(-2, 6),
                ),
                BoxShadow(
                  color: const Color(0xFF22D3EE).withValues(alpha: .16),
                  blurRadius: 16,
                  offset: const Offset(4, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          widget.leading,
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              obscureText: widget.obscure,
              keyboardType: widget.keyboardType,
              textCapitalization: widget.textCapitalization,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: TintaColors.muted,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          widget.suffix ?? const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// Logo Google "G" empat warna resmi, digambar sebagai vektor
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * .2;
    final r = s / 2 - stroke / 2;
    final c = Offset(s / 2, s / 2);
    final rect = Rect.fromCircle(center: c, radius: r);
    double rad(double deg) => deg * 3.1415926535 / 180;

    Paint p(Color col) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(rect, rad(-45), rad(-95), false, p(const Color(0xFFEA4335)));
    canvas.drawArc(
      rect,
      rad(-140),
      rad(-85),
      false,
      p(const Color(0xFFFBBC05)),
    );
    canvas.drawArc(rect, rad(135), rad(-95), false, p(const Color(0xFF34A853)));
    canvas.drawArc(rect, rad(45), rad(-45), false, p(const Color(0xFF4285F4)));

    final bar = Paint()..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTRB(s / 2 - .5, s / 2 - stroke / 2, s - .5, s / 2 + stroke / 2),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
