// Halaman masuk pengguna dengan validasi dan navigasi akun.
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/tintaku_ui.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../beranda/beranda_page.dart';
import '../registrasi/registrasi_page.dart';
import '../../admin/admin_pages.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passFocus = FocusNode();
  bool obscure = true;
  bool loading = false;
  bool remember = true;
  bool emailError = false;
  bool passError = false;

  static const _cyan = Color(0xFF22D3EE);
  static const _red = Color(0xFFE5484D);

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() => setState(() {}));
    _passFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  void _toast(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(22, 0, 22, 20),
          backgroundColor: error ? _red : TintaColors.navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              Icon(
                error ? Icons.error_rounded : Icons.info_rounded,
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
  void _login() {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() {
        emailError = email.isEmpty;
        passError = password.isEmpty;
      });
      _toast('Masukkan email dan password terlebih dahulu.', error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      loading = true;
      emailError = false;
      passError = false;
    });
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      final user = registeredUsers
          .where((u) => (u['email'] ?? '').toLowerCase() == email.toLowerCase())
          .toList();
      isLoggedIn = true;
      loggedInEmail = email;
      loggedInName = user.isNotEmpty
          ? (user.first['nama'] ?? 'Pelanggan TintaKu')
          : email.split('@').first;
      setState(() => loading = false);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const BerandaPage()),
        (r) => false,
      );
    });
  }

  // ---------- gradient glow shadow ----------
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
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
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
        // header gradien
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 330,
          child: _headerBackground(),
        ),
        SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(22, 6, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _backButton(),
                const SizedBox(height: 4),
                _brandHeader(),
                const SizedBox(height: 26),
                _anim(0, _formCard()),
                const SizedBox(height: 22),
                _anim(1, _adminChip()),
                const SizedBox(height: 14),
                _anim(2, _footer()),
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
            bottom: -20,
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
            right: 40,
            bottom: 60,
            child: Container(
              width: 54,
              height: 54,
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
        onTap: () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const BerandaPage()),
          (route) => false,
        ),
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
        ),
      ),
    ),
  );

  Widget _brandHeader() => Center(
    child: Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: .6, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.elasticOut,
          builder: (_, v, w) => Transform.scale(scale: v, child: w),
          child: Container(
            width: 82,
            height: 82,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .22),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Image.asset(
              'assets/img/logo_tintaku.png',
              errorBuilder: (_, __, ___) => const Icon(
                Icons.water_drop_rounded,
                color: TintaColors.blue,
                size: 38,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Selamat Datang!',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masuk untuk melanjutkan belanja',
          style: TextStyle(
            fontSize: 12.5,
            color: Colors.white.withValues(alpha: .82),
          ),
        ),
      ],
    ),
  );

  // ---------- kartu form ----------
  Widget _formCard() => _glow(
    radius: 28,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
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
          _label('Email atau Nomor HP'),
          _field(
            controller: emailController,
            focus: _emailFocus,
            hint: 'nama@email.com',
            leading: _mailIcon(),
            keyboardType: TextInputType.emailAddress,
            error: emailError,
            onChanged: (_) {
              if (emailError) setState(() => emailError = false);
            },
          ),
          if (emailError) _errorText('Email atau nomor HP wajib diisi'),
          const SizedBox(height: 16),
          _label('Password'),
          _field(
            controller: passwordController,
            focus: _passFocus,
            hint: 'Masukkan password',
            leading: _iconTile(Icons.lock_rounded),
            obscure: obscure,
            error: passError,
            onChanged: (_) {
              if (passError) setState(() => passError = false);
            },
            onSubmitted: (_) => _login(),
            suffix: IconButton(
              onPressed: () => setState(() => obscure = !obscure),
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: TintaColors.muted,
              ),
            ),
          ),
          if (passError) _errorText('Password wajib diisi'),
          const SizedBox(height: 10),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => remember = !remember),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: remember ? TintaColors.blue : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: remember ? TintaColors.blue : TintaColors.line,
                          width: 1.6,
                        ),
                      ),
                      child: remember
                          ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Ingat saya',
                      style: TextStyle(
                        fontSize: 12,
                        color: TintaColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _toast(
                  'Fitur reset password belum tersedia pada mode lokal.',
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text(
                  'Lupa Password?',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _loginButton(),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Divider(color: TintaColors.line.withValues(alpha: .9)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'atau lanjutkan dengan',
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
                  onTap: () =>
                      _toast('Login Google belum diaktifkan pada mode lokal.'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _socialButton(
                  label: 'Apple',
                  logo: const Icon(Icons.apple, size: 25, color: Colors.black),
                  onTap: () =>
                      _toast('Login Apple belum diaktifkan pada mode lokal.'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Belum punya akun? ',
                style: TextStyle(fontSize: 12.5, color: TintaColors.muted),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegistrasiPage()),
                ),
                child: const Text(
                  'Daftar',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: TintaColors.blue,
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

  Widget _errorText(String t) => Padding(
    padding: const EdgeInsets.only(top: 6, left: 4),
    child: Row(
      children: [
        const Icon(Icons.error_outline_rounded, size: 14, color: _red),
        const SizedBox(width: 5),
        Text(
          t,
          style: const TextStyle(
            fontSize: 11,
            color: _red,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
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

  // ikon email (amplop dengan latar gradien)
  Widget _mailIcon() => _iconTile(Icons.mail_rounded);

  Widget _field({
    required TextEditingController controller,
    required FocusNode focus,
    required String hint,
    required Widget leading,
    bool obscure = false,
    bool error = false,
    TextInputType? keyboardType,
    Widget? suffix,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) {
    final focused = focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
      decoration: BoxDecoration(
        color: focused ? Colors.white : TintaColors.canvas,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: error
              ? _red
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
                  color: _cyan.withValues(alpha: .16),
                  blurRadius: 16,
                  offset: const Offset(4, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              obscureText: obscure,
              keyboardType: keyboardType,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: hint,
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
          if (suffix != null) suffix else const SizedBox(width: 8),
        ],
      ),
    );
  }

  // ---------- tombol login gradien dengan glow ----------
  Widget _loginButton() => Container(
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
        onTap: loading ? null : _login,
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
                      Text(
                        'Login',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .3,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 19,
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

  Widget _adminChip() => Center(
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: TintaColors.blue.withValues(alpha: .12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminWelcomePage()),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  size: 18,
                  color: TintaColors.blue,
                ),
                SizedBox(width: 8),
                Text(
                  'Masuk sebagai Admin',
                  style: TextStyle(
                    color: TintaColors.blue,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _footer() => Column(
    children: [
      const Row(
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
      const SizedBox(height: 8),
      const Text(
        'Dengan masuk, kamu menyetujui Syarat & Ketentuan TintaKu.',
        textAlign: TextAlign.center,
        style: TextStyle(color: TintaColors.muted, fontSize: 10),
      ),
    ],
  );
}

// Logo Google "G" dengan 4 warna resmi, digambar sebagai vektor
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

    canvas.drawArc(
      rect,
      rad(-45),
      rad(-90 - 5),
      false,
      p(const Color(0xFFEA4335)),
    ); // merah (atas)
    canvas.drawArc(
      rect,
      rad(-140),
      rad(-85),
      false,
      p(const Color(0xFFFBBC05)),
    ); // kuning (kiri)
    canvas.drawArc(
      rect,
      rad(135),
      rad(-95),
      false,
      p(const Color(0xFF34A853)),
    ); // hijau (bawah)
    canvas.drawArc(
      rect,
      rad(45),
      rad(-45),
      false,
      p(const Color(0xFF4285F4)),
    ); // biru (kanan bawah)

    // batang horizontal biru
    final bar = Paint()..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTRB(s / 2 - .5, s / 2 - stroke / 2, s - .5, s / 2 + stroke / 2),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
