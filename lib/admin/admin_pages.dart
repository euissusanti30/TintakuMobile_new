// Halaman admin: sambutan, login, dashboard, produk, pesanan, pelanggan, dan laporan.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../core/tintaku_ui.dart';
import '../providers/auth_provider.dart';
import '../providers/customer_provider.dart';
import '../services/auth_service.dart';
import '../services/supabase_service.dart';
import '../models/product_model.dart';
import '../admin/admin_store.dart';
import '../pages/customer/customer_shell.dart';

// ═════════════════════════ Palet & helper visual ═════════════════════════
// Warna aksen dibuat lebih lembut (muted) agar tidak mencolok.
const _amber = Color(0xFFE8A33D);
const _teal = Color(0xFF3BA99C);
const _violet = Color(0xFF7B6FD0);
const _rose = Color(0xFFD9667F);
const _cyan = Color(0xFF4AA3BC);

/// Shadow berlapis: bayangan lebar yang lembut + bayangan tipis di dekat tepi.
List<BoxShadow> _shadow([double a = .07, double blur = 26, double dy = 12]) => [
  BoxShadow(
    color: TintaColors.navy.withValues(alpha: a),
    blurRadius: blur,
    offset: Offset(0, dy),
  ),
  BoxShadow(
    color: TintaColors.navy.withValues(alpha: a * .6),
    blurRadius: 4,
    offset: const Offset(0, 1),
  ),
];

/// Shadow berwarna yang sangat halus untuk elemen beraksen.
List<BoxShadow> _tintShadow(Color c, [double a = .22]) => [
  BoxShadow(
    color: c.withValues(alpha: a),
    blurRadius: 16,
    offset: const Offset(0, 8),
  ),
];

LinearGradient _grad(Color c) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color.lerp(c, Colors.white, .18)!, c],
);

Widget _adminOrb(double size, Color color) => Container(
  width: size,
  height: size,
  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
);

Color _statusColor(String status) => switch (status) {
  'Selesai' => _teal,
  'Dikirim' => _cyan,
  'Menunggu Pembayaran' => _amber,
  _ => TintaColors.blue,
};

IconData _statusIcon(String status) => switch (status) {
  'Selesai' => Icons.check_circle_rounded,
  'Dikirim' => Icons.local_shipping_rounded,
  'Menunggu Pembayaran' => Icons.schedule_rounded,
  _ => Icons.autorenew_rounded,
};

/// Kartu putih dengan border tipis & shadow berlapis; opsional bisa di-tap.
class _AdminCard extends StatelessWidget {
  const _AdminCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
  });
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
    margin: margin,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: TintaColors.line.withValues(alpha: .55)),
      boxShadow: _shadow(),
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// Ikon dengan latar tint lembut.
class _IconBadge extends StatelessWidget {
  const _IconBadge(this.icon, this.color, {this.size = 40});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .34),
      color: color.withValues(alpha: .12),
    ),
    child: Icon(icon, color: color, size: size * .5),
  );
}

/// Kotak gambar produk dengan latar lembut.
Widget _imageBox(String path, {double w = 68, double h = 76}) => Container(
  width: w,
  height: h,
  padding: const EdgeInsets.all(7),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [TintaColors.canvas, TintaColors.pale],
    ),
    border: Border.all(color: TintaColors.line.withValues(alpha: .5)),
  ),
  child: Image.asset(
    path,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) =>
        const Icon(Icons.inventory_2_outlined, color: TintaColors.blue),
  ),
);

/// Pil status berwarna (tint lembut).
Widget _pill(String label, Color color, {IconData? icon}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  decoration: BoxDecoration(
    color: color.withValues(alpha: .11),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ...[
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 4),
      ],
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  ),
);

/// Banner header bergradasi navy yang tenang untuk halaman admin.
class _AdminBanner extends StatelessWidget {
  const _AdminBanner({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.child,
  });
  final String eyebrow, title, subtitle;
  final IconData icon;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      boxShadow: _shadow(.22, 30, 14),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [TintaColors.navy, TintaColors.royal],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -50,
              child: _adminOrb(170, Colors.white.withValues(alpha: .05)),
            ),
            Positioned(
              left: -50,
              bottom: -60,
              child: _adminOrb(140, TintaColors.blue.withValues(alpha: .18)),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              eyebrow,
                              style: TextStyle(
                                color: TintaColors.sky.withValues(alpha: .9),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: .3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.2,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .18),
                          ),
                        ),
                        child: Icon(icon, color: Colors.white, size: 26),
                      ),
                    ],
                  ),
                  if (child != null) ...[const SizedBox(height: 18), child!],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _searchField({
  required TextEditingController controller,
  required String hint,
  required String query,
  required ValueChanged<String> onChanged,
  required VoidCallback onClear,
}) => Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(18),
    boxShadow: _shadow(.05, 18, 8),
  ),
  child: TextField(
    controller: controller,
    onChanged: onChanged,
    style: const TextStyle(fontSize: 13),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: TintaColors.muted),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      prefixIcon: const Icon(Icons.search_rounded, color: TintaColors.muted),
      suffixIcon: query.isEmpty
          ? null
          : IconButton(
              tooltip: 'Hapus pencarian',
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded),
            ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: TintaColors.line.withValues(alpha: .6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: TintaColors.blue, width: 1.2),
      ),
    ),
  ),
);

/// Chip filter: terpilih = tint lembut + teks berwarna (bukan blok warna penuh).
Widget _adminFilterChip({
  required String label,
  required bool selected,
  required VoidCallback onSelected,
  Color color = TintaColors.blue,
}) => ChoiceChip(
  label: Text(label),
  selected: selected,
  onSelected: (_) => onSelected(),
  selectedColor: color.withValues(alpha: .13),
  elevation: 0,
  pressElevation: 0,
  labelStyle: TextStyle(
    color: selected ? color : TintaColors.muted,
    fontSize: 11,
    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
  ),
  backgroundColor: Colors.white,
  side: BorderSide(
    color: selected ? color.withValues(alpha: .5) : TintaColors.line,
  ),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  showCheckmark: false,
);

// ═════════════════════════ Welcome ═════════════════════════
// Perubahan: halaman sambutan admin dan pintasan menuju login.
class AdminWelcomePage extends StatefulWidget {
  const AdminWelcomePage({super.key});

  @override
  State<AdminWelcomePage> createState() => _AdminWelcomePageState();
}

class _AdminWelcomePageState extends State<AdminWelcomePage> {
  bool _isReturningToStore = false;

  Future<void> _returnToStore() async {
    setState(() => _isReturningToStore = true);
    try {
      final authProvider = context.read<AuthProvider>();
      await authProvider.logout();
      if (!mounted) return;
      if (authProvider.isLoggedIn) {
        throw StateError(
          authProvider.errorMessage ?? 'Gagal keluar dari akun admin.',
        );
      }

      context.read<CustomerProvider>().clearCustomer();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const CustomerShell()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal keluar dari akun admin: $error')),
      );
    } finally {
      if (mounted) setState(() => _isReturningToStore = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TintaColors.navy, TintaColors.royal],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -85,
            top: -95,
            child: _adminOrb(280, Colors.white.withValues(alpha: .05)),
          ),
          Positioned(
            left: -100,
            bottom: -110,
            child: _adminOrb(330, TintaColors.blue.withValues(alpha: .18)),
          ),
          Positioned(
            left: 44,
            top: 130,
            child: _adminOrb(56, _amber.withValues(alpha: .08)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .22),
                              blurRadius: 36,
                              offset: const Offset(0, 16),
                            ),
                            BoxShadow(
                              color: TintaColors.sky.withValues(alpha: .18),
                              blurRadius: 40,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/img/logo_tintaku.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'TintaKu',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pusat Kontrol Toko',
                        style: TextStyle(
                          color: TintaColors.sky.withValues(alpha: .9),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: .4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Kelola katalog, pesanan, dan performa toko dalam satu tempat.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: const [
                          _WelcomeChip(Icons.inventory_2_rounded, 'Katalog'),
                          _WelcomeChip(Icons.receipt_long_rounded, 'Pesanan'),
                          _WelcomeChip(Icons.bar_chart_rounded, 'Laporan'),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Container(
                        width: 260,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .22),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminLoginPage(),
                            ),
                          ),
                          icon: const Icon(Icons.login_rounded, size: 18),
                          label: const Text(
                            'Masuk Sebagai Admin',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: TintaColors.navy,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _isReturningToStore
                            ? null
                            : _returnToStore,
                        child: const Text(
                          'Kembali ke aplikasi toko',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _WelcomeChip extends StatelessWidget {
  const _WelcomeChip(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: .16)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: TintaColors.sky, size: 14),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

// ═════════════════════════ Login ═════════════════════════
// Perubahan: validasi kredensial admin, status proses, dan pesan login.
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final _authService = AuthService();
  bool obscure = true;
  bool loading = false;

  bool get _canSubmit => email.text.trim().isNotEmpty && password.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    email.addListener(_onCredentialsChanged);
    password.addListener(_onCredentialsChanged);
  }

  @override
  void dispose() {
    email.removeListener(_onCredentialsChanged);
    password.removeListener(_onCredentialsChanged);
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void _onCredentialsChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _login() async {
    if (loading || !_canSubmit) return;

    setState(() => loading = true);
    try {
      final success = await _authService.login(
        email.text.trim(),
        password.text,
      );
      if (!success) {
        _showAdminMessage(
          'Email, kata sandi, atau akses admin tidak valid.',
        );
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminShell()),
      );
    } catch (error) {
      if (!mounted) return;
      _showAdminMessage('Login admin gagal: $error');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _showAdminMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: TintaColors.navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final hasCredentials = _canSubmit;
    final canSubmit = hasCredentials && !loading;
    return Scaffold(
    backgroundColor: TintaColors.canvas,
    body: Stack(
      children: [
        // Header bergradasi di bagian atas
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 300,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [TintaColors.navy, TintaColors.royal],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -60,
                    top: -70,
                    child: _adminOrb(220, Colors.white.withValues(alpha: .05)),
                  ),
                  Positioned(
                    left: -50,
                    bottom: -60,
                    child: _adminOrb(
                      170,
                      TintaColors.blue.withValues(alpha: .16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminWelcomePage(),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 17),
                        label: const Text('Portal Admin'),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: _shadow(.22, 30, 14),
                        ),
                        child: Image.asset(
                          'assets/img/logo_tintaku.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Masuk sebagai Admin',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Kelola aktivitas toko TintaKu dengan aman.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 26),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: _shadow(.13, 36, 18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TintaField(
                            label: 'Email Admin',
                            hint: 'Email yang terdaftar',
                            controller: email,
                            icon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          TintaField(
                            label: 'Kata Sandi',
                            hint: 'Masukkan kata sandi',
                            controller: password,
                            icon: Icons.lock_outline_rounded,
                            obscure: obscure,
                            suffix: IconButton(
                              tooltip: obscure
                                  ? 'Tampilkan kata sandi'
                                  : 'Sembunyikan kata sandi',
                              onPressed: () =>
                                  setState(() => obscure = !obscure),
                              icon: Icon(
                                obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: hasCredentials ? null : TintaColors.line,
                              gradient: hasCredentials
                                  ? const LinearGradient(
                                      colors: [
                                        TintaColors.navy,
                                        TintaColors.royal,
                                      ],
                                    )
                                  : null,
                              boxShadow: hasCredentials
                                  ? _tintShadow(TintaColors.navy, .28)
                                  : null,
                            ),
                            child: ElevatedButton(
                              onPressed: canSubmit ? _login : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                disabledBackgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                disabledForegroundColor: TintaColors.muted,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.login_rounded, size: 18),
                                        SizedBox(width: 8),
                                        Text(
                                          'Masuk',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Akses ini hanya untuk pengelola toko.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: TintaColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
  }
}

// ═════════════════════════ Shell ═════════════════════════
// Perubahan: navigasi halaman admin, notifikasi perhatian, dan menu keluar.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    AdminStore.instance.loadProducts();
    AdminStore.instance.loadOrders();
    AdminStore.instance.loadCustomers();
  }

  late final List<Widget> pages = [
    AdminDashboardPage(onNavigate: (i) => setState(() => index = i)),
    const AdminProductsPage(),
    const AdminOrdersPage(),
    const AdminCustomersPage(),
    const AdminReportsPage(),
  ];
  final titles = const [
    'Dashboard',
    'Produk',
    'Pesanan',
    'Pelanggan',
    'Laporan',
  ];
  final icons = const [
    Icons.dashboard_rounded,
    Icons.inventory_2_rounded,
    Icons.receipt_long_rounded,
    Icons.people_alt_rounded,
    Icons.bar_chart_rounded,
  ];

  int get _attentionCount {
    final pendingOrders = AdminStore.instance.orders
        .where((order) => order['status'] == 'Menunggu Pembayaran')
        .length;
    final lowStock = AdminStore.instance.products
        .where((product) => (product['stock'] as int) <= 5)
        .length;
    return pendingOrders + lowStock;
  }

  Future<void> _showNotifications() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      final store = AdminStore.instance;
      final waiting = store.orders
          .where((order) => order['status'] == 'Menunggu Pembayaran')
          .length;
      final lowStock = store.products
          .where((product) => (product['stock'] as int) <= 5)
          .length;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Perlu Perhatian',
                style: TextStyle(
                  color: TintaColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              _notificationTile(
                Icons.receipt_long_outlined,
                'Pesanan menunggu pembayaran',
                '$waiting pesanan',
                _amber,
              ),
              const SizedBox(height: 10),
              _notificationTile(
                Icons.inventory_2_outlined,
                'Stok produk 5 atau kurang',
                '$lowStock produk',
                TintaColors.red,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: TintaButton(
                  label: 'Tutup',
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _notificationTile(
    IconData icon,
    String title,
    String count,
    Color color,
  ) => _AdminCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      children: [
        _IconBadge(icon, color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: TintaColors.ink,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        _pill(count, color),
      ],
    ),
  );

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Keluar dari Admin?'),
        content: const Text('Kamu perlu masuk kembali untuk mengelola toko.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final authProvider = context.read<AuthProvider>();
    await authProvider.logout();
    if (!mounted) return;
    if (authProvider.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? 'Gagal keluar dari akun admin.',
          ),
        ),
      );
      return;
    }
    context.read<CustomerProvider>().clearCustomer();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AdminWelcomePage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.canvas,
    appBar: AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 18,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      shadowColor: TintaColors.navy.withValues(alpha: .10),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: TintaColors.line.withValues(alpha: .6)),
              boxShadow: _shadow(.08, 10, 4),
            ),
            child: Image.asset(
              'assets/img/logo_tintaku.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TintaKu Admin',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: TintaColors.navy,
                    letterSpacing: -.1,
                  ),
                ),
                Text(
                  titles[index],
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: TintaColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: _showNotifications,
          icon: Badge(
            isLabelVisible: _attentionCount > 0,
            label: Text('$_attentionCount'),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: TintaColors.navy,
            ),
          ),
        ),
        PopupMenuButton<String>(
          tooltip: 'Akun admin',
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          onSelected: (value) {
            if (value == 'logout') _logout();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout_rounded, size: 18),
                  SizedBox(width: 10),
                  Text('Keluar Admin'),
                ],
              ),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _grad(TintaColors.blue),
                boxShadow: _tintShadow(TintaColors.blue, .22),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ),
      ],
    ),
    body: IndexedStack(index: index, children: pages),
    bottomNavigationBar: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: _shadow(.10, 28, -6),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(titles.length, (i) {
              final active = index == i;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: active,
                  label: titles[i],
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => index = i);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          width: active ? 50 : 38,
                          height: 30,
                          decoration: BoxDecoration(
                            color: active
                                ? TintaColors.blue.withValues(alpha: .12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            icons[i],
                            color: active
                                ? TintaColors.blue
                                : TintaColors.muted,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          titles[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: active
                                ? TintaColors.blue
                                : TintaColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    ),
  );
}

// ═════════════════════════ Dashboard ═════════════════════════
// Perubahan: ringkasan toko, status pesanan, dan daftar stok menipis.
class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key, this.onNavigate});
  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AdminStore.instance,
    builder: (context, _) {
      final store = AdminStore.instance;
      final lowStock =
          store.products
              .where((product) => (product['stock'] as int) <= 5)
              .toList()
            ..sort((a, b) => (a['stock'] as int).compareTo(b['stock'] as int));
      final statuses = [
        for (final s in [
          'Menunggu Pembayaran',
          'Diproses',
          'Dikirim',
          'Selesai',
        ])
          (
            s,
            store.orders.where((order) => order['status'] == s).length,
            _statusColor(s),
          ),
      ];
      final maxStatusCount = statuses.fold<int>(
        0,
        (maximum, item) => item.$2 > maximum ? item.$2 : maximum,
      );

      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        physics: const BouncingScrollPhysics(),
        children: [
          _AdminBanner(
            eyebrow: 'Ringkasan toko',
            title: 'Selamat datang, Admin',
            subtitle: 'Pantau operasional toko TintaKu dari satu tempat.',
            icon: Icons.storefront_rounded,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: .16)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pendapatan terealisasi',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tintaRupiah(store.totalRevenue),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF63E6BE).withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.trending_up_rounded,
                      color: Color(0xFF8FE3CB),
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _quickActions(context),
          const SizedBox(height: 24),
          const TintaSectionTitle('Ikhtisar'),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _stat(
                'Produk aktif',
                '${store.activeProducts}',
                Icons.inventory_2_rounded,
                TintaColors.blue,
              ),
              _stat(
                'Total pesanan',
                '${store.totalOrders}',
                Icons.receipt_long_rounded,
                _violet,
              ),
              _stat(
                'Pelanggan',
                '${store.customers.length}',
                Icons.people_alt_rounded,
                _cyan,
              ),
              _stat(
                'Total stok',
                '${store.totalStock}',
                Icons.warehouse_rounded,
                _amber,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const TintaSectionTitle('Status pesanan'),
          const SizedBox(height: 12),
          _AdminCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              children: [
                for (var i = 0; i < statuses.length; i++) ...[
                  _statusSummary(
                    statuses[i].$1,
                    statuses[i].$2,
                    maxStatusCount,
                    statuses[i].$3,
                  ),
                  if (i < statuses.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: TintaSectionTitle('Pantau stok')),
              _pill(
                '${lowStock.length} perlu dicek',
                lowStock.isEmpty ? _teal : TintaColors.red,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (lowStock.isEmpty)
            _AdminCard(
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: _teal),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Semua stok produk dalam kondisi aman.',
                      style: TextStyle(
                        color: TintaColors.ink,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ...lowStock.take(3).map((product) {
              final stock = product['stock'] as int;
              final color = stock == 0 ? TintaColors.red : _amber;
              return _AdminCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    _IconBadge(Icons.inventory_2_outlined, color),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        product['name'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: TintaColors.ink,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _pill(stock == 0 ? 'Habis' : 'Sisa $stock', color),
                  ],
                ),
              );
            }),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(child: TintaSectionTitle('Pesanan terbaru')),
              TextButton(
                onPressed: () => onNavigate?.call(2),
                child: const Text('Lihat semua'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (store.orders.isEmpty)
            tintaEmpty(
              Icons.receipt_long_outlined,
              'Belum ada pesanan',
              'Pesanan baru akan muncul di sini.',
            )
          else
            ...store.orders.take(3).map((order) => _recentOrder(order)),
        ],
      );
    },
  );

  /// Aksi cepat dalam satu kartu; ikon pakai tint lembut, bukan blok warna penuh.
  Widget _quickActions(BuildContext context) {
    final items = <(String, IconData, Color, VoidCallback)>[
      (
        'Tambah\nProduk',
        Icons.add_box_rounded,
        TintaColors.blue,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminProductFormPage()),
        ),
      ),
      (
        'Kelola\nPesanan',
        Icons.receipt_long_rounded,
        _violet,
        () => onNavigate?.call(2),
      ),
      (
        'Data\nPelanggan',
        Icons.people_alt_rounded,
        _cyan,
        () => onNavigate?.call(3),
      ),
      (
        'Lihat\nLaporan',
        Icons.bar_chart_rounded,
        _teal,
        () => onNavigate?.call(4),
      ),
    ];
    return _AdminCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      child: Row(
        children: [
          for (final it in items)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  HapticFeedback.selectionClick();
                  it.$4();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    children: [
                      _IconBadge(it.$2, it.$3, size: 52),
                      const SizedBox(height: 8),
                      Text(
                        it.$1,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: TintaColors.ink,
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
  }

  /// Kartu statistik putih bersih dengan aksen warna lembut.
  Widget _stat(String title, String value, IconData icon, Color color) =>
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: TintaColors.line.withValues(alpha: .55)),
          boxShadow: _shadow(),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: _adminOrb(80, color.withValues(alpha: .07)),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _IconBadge(icon, color, size: 36),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: TintaColors.ink,
                            letterSpacing: -.3,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: TintaColors.muted,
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

  Widget _statusSummary(String label, int count, int maximum, Color color) {
    final progress = maximum == 0 ? 0.0 : count / maximum;
    return Row(
      children: [
        _IconBadge(_statusIcon(label), color, size: 32),
        const SizedBox(width: 10),
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: const TextStyle(
              color: TintaColors.ink,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: color.withValues(alpha: .10),
                color: color,
              ),
            ),
          ),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: TextStyle(
              color: color,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _recentOrder(Map<String, dynamic> order) {
    final color = _statusColor(order['status'] as String);
    return _AdminCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          _IconBadge(_statusIcon(order['status'] as String), color),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order['id'] as String,
                  style: const TextStyle(
                    color: TintaColors.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  order['customer'] as String,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: TintaColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tintaRupiah(order['total'] as int),
                style: const TextStyle(
                  color: TintaColors.blue,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 4),
              _pill(order['status'] as String, color),
            ],
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════ Produk ═════════════════════════
// Perubahan: pencarian/filter katalog dan aksi aktif, ubah, atau hapus produk.
class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});
  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final _searchController = TextEditingController();
  String query = '';
  String brand = 'Semua';
  String stockFilter = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus produk?'),
        content: Text('Produk "$name" akan dihapus dari katalog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: TintaColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await AdminStore.instance.deleteProduct(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$name dihapus dari katalog.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menghapus produk: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AdminStore.instance,
    builder: (context, _) {
      final store = AdminStore.instance;
      final allProducts = store.products;
      final brands =
          allProducts
              .map((product) => product['brand']?.toString() ?? '')
              .where((value) => value.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
      final lowStockCount = allProducts
          .where((product) => (product['stock'] as int) <= 5)
          .length;
      final products = allProducts.where((product) {
        final stock = product['stock'] as int;
        final matchesBrand = brand == 'Semua' || product['brand'] == brand;
        final matchesQuery =
            '${product['name']} ${product['brand']} ${product['id']}'
                .toLowerCase()
                .contains(query.trim().toLowerCase());
        final matchesStock = switch (stockFilter) {
          'Stok menipis' => stock > 0 && stock <= 5,
          'Habis' => stock == 0,
          'Aktif' => product['active'] == true,
          _ => true,
        };
        return matchesBrand && matchesQuery && matchesStock;
      }).toList();

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Column(
              children: [
                _searchField(
                  controller: _searchController,
                  hint: 'Cari nama, merek, atau ID produk',
                  query: query,
                  onChanged: (v) => setState(() => query = v),
                  onClear: () {
                    _searchController.clear();
                    setState(() => query = '');
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['Semua', ...brands]
                        .map(
                          (value) => Padding(
                            padding: const EdgeInsets.only(right: 7),
                            child: _adminFilterChip(
                              label: value,
                              selected: brand == value,
                              onSelected: () => setState(() => brand = value),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['Semua', 'Aktif', 'Stok menipis', 'Habis']
                        .map(
                          (value) => Padding(
                            padding: const EdgeInsets.only(right: 7),
                            child: _adminFilterChip(
                              label: value,
                              selected: stockFilter == value,
                              onSelected: () =>
                                  setState(() => stockFilter = value),
                              color: value == 'Habis'
                                  ? TintaColors.red
                                  : value == 'Stok menipis'
                                  ? _amber
                                  : value == 'Aktif'
                                  ? _teal
                                  : TintaColors.blue,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${products.length} produk ditampilkan',
                          style: const TextStyle(
                            color: TintaColors.muted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      _pill(
                        '$lowStockCount stok perlu dicek',
                        lowStockCount == 0 ? _teal : TintaColors.red,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: store.productsError != null
                ? ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      _AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Produk gagal dimuat dari Supabase.',
                              style: TextStyle(
                                color: TintaColors.red,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            SelectableText(
                              store.productsError!,
                              style: const TextStyle(
                                color: TintaColors.muted,
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TintaButton(
                              label: 'Coba Lagi',
                              icon: Icons.refresh_rounded,
                              compact: true,
                              onPressed: store.isLoadingProducts
                                  ? null
                                  : store.loadProducts,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : store.isLoadingProducts
                ? const Center(child: CircularProgressIndicator())
                : products.isEmpty
                ? tintaEmpty(
                    Icons.inventory_2_outlined,
                    allProducts.isEmpty
                        ? 'Belum ada produk'
                        : 'Produk tidak ditemukan',
                    allProducts.isEmpty
                        ? 'Produk dari database akan tampil setelah ditambahkan.'
                        : 'Ubah kata kunci atau filter untuk melihat produk lainnya.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                    physics: const BouncingScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final stock = product['stock'] as int;
                      final productId = product['id'] as String;
                      final productName = product['name'] as String;
                      final stockColor = stock == 0
                          ? TintaColors.red
                          : stock <= 5
                          ? _amber
                          : _teal;
                      return _AdminCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            _imageBox(product['image'] as String),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    productName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: TintaColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      _pill(
                                        '${product['brand']}',
                                        TintaColors.royal,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          productId,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            color: TintaColors.muted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    tintaRupiah(product['price'] as int),
                                    style: const TextStyle(
                                      color: TintaColors.blue,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  _pill(
                                    stock == 0
                                        ? 'Stok habis'
                                        : stock <= 5
                                        ? 'Stok menipis • $stock'
                                        : 'Stok • $stock',
                                    stockColor,
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                PopupMenuButton<String>(
                                  tooltip: 'Aksi produk',
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AdminProductFormPage(
                                            product: Map<String, dynamic>.from(
                                              product,
                                            ),
                                          ),
                                        ),
                                      );
                                    } else if (value == 'delete') {
                                      _confirmDelete(productId, productName);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Ubah produk'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Hapus produk'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              boxShadow: _shadow(.07, 20, -4),
            ),
            child: SizedBox(
              width: double.infinity,
              child: TintaButton(
                label: 'Tambah Produk',
                icon: Icons.add_rounded,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminProductFormPage(),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class AdminProductFormPage extends StatefulWidget {
  // Perubahan: form tambah/ubah produk beserta validasi input.
  final Map<String, dynamic>? product;
  const AdminProductFormPage({super.key, this.product});
  @override
  State<AdminProductFormPage> createState() => _AdminProductFormPageState();
}

class _AdminProductFormPageState extends State<AdminProductFormPage> {
  late final TextEditingController name, category, price, stock;
  late String brand, image;
  XFile? _imageFile;
  Uint8List? _imageBytes;
  String? _uploadedImageUrl;
  bool _isUploading = false;
  final _imagePicker = ImagePicker();
  final _supabaseService = SupabaseService();
  final imageOptions = {
    'Canon Black': 'assets/img/canon_hitam.png.jpeg',
    'Canon Color': 'assets/img/canon_magenta.png.jpeg',
    'Epson Black': 'assets/img/epson_hitam.png.jpeg',
    'Epson Cyan': 'assets/img/epson_cyan.png.jpeg',
    'Epson Magenta': 'assets/img/epson_magenta.png.jpeg',
    'HP Black': 'assets/img/hp_hitam.png.jpeg',
    'HP Yellow': 'assets/img/hp_yellow.png.jpeg',
  };

  @override
  void initState() {
    super.initState();
    final p = widget.product ?? {};
    name = TextEditingController(text: p['name'] ?? '');
    category = TextEditingController(text: p['category'] ?? '');
    price = TextEditingController(text: p['price']?.toString() ?? '');
    stock = TextEditingController(text: p['stock']?.toString() ?? '');
    brand = p['brand'] ?? 'Canon';
    image = p['image'] ?? imageOptions.values.first;
    _uploadedImageUrl = p['imageUrl'] as String?;
  }

  Future<void> _pickProductImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _imageFile = picked;
      _imageBytes = bytes;
    });
  }

  Future<void> _uploadProductImage() async {
    if (_imageFile == null) return;
    setState(() => _isUploading = true);
    try {
      _uploadedImageUrl = await _supabaseService.uploadProductImageBytes(
        _imageBytes!,
        'product_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Foto berhasil diupload')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Upload foto gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    category.dispose();
    price.dispose();
    stock.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (_imageBytes != null && _uploadedImageUrl == null) {
      await _uploadProductImage();
      if (_uploadedImageUrl == null) return;
    }

    if (!mounted) return;
    final n = name.text.trim(),
        v = int.tryParse(price.text.trim()),
        s = int.tryParse(stock.text.trim());
    if (n.isEmpty || v == null || v <= 0 || s == null || s < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nama, harga positif, dan stok valid.'),
        ),
      );
      return;
    }
    final product = Product(
      id: widget.product?['id']?.toString() ?? '',
      name: n,
      description: category.text.trim(),
      category: category.text.trim(),
      brand: brand,
      stock: s,
      price: v.toDouble(),
      imageUrl: _uploadedImageUrl,
      createdAt: DateTime.now(),
    );
    try {
      late final Product savedProduct;
      if (widget.product == null) {
        savedProduct = await _supabaseService.addProduct(product);
      } else {
        savedProduct = await _supabaseService.updateProduct(
          product.id,
          product,
        );
      }
      AdminStore.instance.saveProduct(savedProduct);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan ke database: $e')),
        );
      }
    }
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        t,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: TintaColors.ink,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => TintaPage(
    title: widget.product == null ? 'Tambah Produk' : 'Ubah Produk',
    subtitle: 'Lengkapi informasi katalog toko',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
      children: [
        _AdminCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 140,
                height: 142,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [TintaColors.canvas, TintaColors.pale],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: TintaColors.line.withValues(alpha: .5),
                  ),
                  boxShadow: _shadow(.07, 18, 8),
                ),
                child: _imageBytes != null
                    ? Image.memory(_imageBytes!, fit: BoxFit.contain)
                    : (_uploadedImageUrl != null
                          ? Image.network(
                              _uploadedImageUrl!,
                              fit: BoxFit.contain,
                            )
                          : Image.asset(image, fit: BoxFit.contain)),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isUploading ? null : _pickProductImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Pilih Foto dari Galeri'),
              ),
              if (_imageFile != null)
                OutlinedButton.icon(
                  onPressed: _isUploading ? null : _uploadProductImage,
                  icon: _isUploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(_isUploading ? 'Mengupload...' : 'Upload Foto'),
                ),
              const SizedBox(height: 10),
              const SizedBox(height: 20),
              TintaField(
                label: 'Nama Produk',
                hint: 'Contoh: Canon GI-790 Black',
                controller: name,
                icon: Icons.inventory_2_outlined,
              ),
              _label('Merek'),
              DropdownButtonFormField<String>(
                initialValue: brand,
                items: ['Canon', 'Epson', 'HP', 'Brother']
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) => setState(() => brand = v ?? brand),
              ),
              TintaField(
                label: 'Kategori',
                hint: 'Contoh: Tinta Hitam, Tinta Warna, Printer',
                controller: category,
                icon: Icons.category_outlined,
              ),
              const SizedBox(height: 14),
              TintaField(
                label: 'Harga (Rupiah)',
                hint: '160000',
                controller: price,
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
              ),
              TintaField(
                label: 'Stok',
                hint: '50',
                controller: stock,
                icon: Icons.warehouse_outlined,
                keyboardType: TextInputType.number,
              ),
              SizedBox(
                width: double.infinity,
                child: TintaButton(
                  label: 'Simpan Produk',
                  icon: Icons.check_rounded,
                  onPressed: save,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// ═════════════════════════ Pesanan ═════════════════════════
// Perubahan: pencarian pesanan, filter status, dan akses ke detail pesanan.
class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  final _searchController = TextEditingController();
  String query = '';
  String filter = 'Semua';
  final filters = const [
    'Semua',
    'Menunggu Pembayaran',
    'Diproses',
    'Dikirim',
    'Selesai',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AdminStore.instance,
    builder: (context, _) {
      final store = AdminStore.instance;
      final allOrders = store.orders;
      final orders = allOrders.where((order) {
        final matchesStatus = filter == 'Semua' || order['status'] == filter;
        final searchable =
            '${order['id']} ${order['customer']} ${order['product']}'
                .toLowerCase();
        return matchesStatus && searchable.contains(query.trim().toLowerCase());
      }).toList();
      final waitingCount = allOrders
          .where((order) => order['status'] == 'Menunggu Pembayaran')
          .length;
      final inProgressCount = allOrders
          .where((order) => order['status'] == 'Diproses')
          .length;

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
            child: _searchField(
              controller: _searchController,
              hint: 'Cari nomor pesanan, pelanggan, produk',
              query: query,
              onChanged: (v) => setState(() => query = v),
              onClear: () {
                _searchController.clear();
                setState(() => query = '');
              },
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: filters
                  .map(
                    (value) => Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: _adminFilterChip(
                        label: value,
                        selected: filter == value,
                        onSelected: () => setState(() => filter = value),
                        color: value == 'Semua'
                            ? TintaColors.blue
                            : _statusColor(value),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${orders.length} pesanan ditemukan',
                    style: const TextStyle(
                      color: TintaColors.muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                _pill('$waitingCount menunggu', _amber),
                const SizedBox(width: 6),
                _pill('$inProgressCount diproses', TintaColors.blue),
              ],
            ),
          ),
          Expanded(
            child: store.ordersError != null
                ? ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      _AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pesanan gagal dimuat dari Supabase.',
                              style: TextStyle(
                                color: TintaColors.red,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            SelectableText(
                              store.ordersError!,
                              style: const TextStyle(
                                color: TintaColors.muted,
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TintaButton(
                              label: 'Coba Lagi',
                              icon: Icons.refresh_rounded,
                              compact: true,
                              onPressed: store.isLoadingOrders
                                  ? null
                                  : store.loadOrders,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : store.isLoadingOrders
                ? const Center(child: CircularProgressIndicator())
                : orders.isEmpty
                ? tintaEmpty(
                    Icons.receipt_long_outlined,
                    allOrders.isEmpty
                        ? 'Belum ada pesanan'
                        : 'Pesanan tidak ditemukan',
                    allOrders.isEmpty
                        ? 'Pesanan dari database akan tampil setelah dibuat.'
                        : 'Coba status atau kata kunci pencarian yang lain.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                    physics: const BouncingScrollPhysics(),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      final status = order['status'] as String;
                      final color = _statusColor(status);
                      return _AdminCard(
                        padding: EdgeInsets.zero,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AdminOrderDetailPage(order: order),
                          ),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: 4,
                                color: color.withValues(alpha: .75),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      _imageBox(
                                        order['image'] as String,
                                        w: 60,
                                        h: 64,
                                      ),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              order['id'] as String,
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                                color: TintaColors.navy,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              order['product'] as String,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: TintaColors.ink,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${order['date']}  •  ${order['customer']}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 9.5,
                                                color: TintaColors.muted,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              tintaRupiah(
                                                order['total'] as int,
                                              ),
                                              style: const TextStyle(
                                                color: TintaColors.blue,
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          _pill(
                                            status,
                                            color,
                                            icon: _statusIcon(status),
                                          ),
                                          const SizedBox(height: 8),
                                          const Icon(
                                            Icons.chevron_right_rounded,
                                            color: TintaColors.muted,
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
                    },
                  ),
          ),
        ],
      );
    },
  );
}

class AdminOrderDetailPage extends StatefulWidget {
  // Perubahan: tampilan informasi dan pengelolaan status detail pesanan.
  final Map<String, dynamic> order;
  const AdminOrderDetailPage({super.key, required this.order});
  @override
  State<AdminOrderDetailPage> createState() => _AdminOrderDetailPageState();
}

class _AdminOrderDetailPageState extends State<AdminOrderDetailPage> {
  static const _flow = [
    'Menunggu Pembayaran',
    'Diproses',
    'Dikirim',
    'Selesai',
  ];

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AdminStore.instance,
    builder: (context, _) {
      final status = widget.order['status'] as String;
      final color = _statusColor(status);
      return TintaPage(
        title: 'Detail Pesanan',
        subtitle: widget.order['id'],
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 25),
          children: [
            // Kartu status: tint lembut, bukan blok warna penuh
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: color.withValues(alpha: .22)),
                boxShadow: _shadow(.05, 20, 8),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      gradient: _grad(color),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _tintShadow(color, .25),
                    ),
                    child: Icon(_statusIcon(status), color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Status Pesanan',
                          style: TextStyle(
                            color: TintaColors.muted,
                            fontSize: 10.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          status,
                          style: TextStyle(
                            color: color,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _AdminCard(
              child: Row(
                children: [
                  const _IconBadge(Icons.person_rounded, _violet, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.order['customer'],
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: TintaColors.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${widget.order['date']} • ${widget.order['address']}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: TintaColors.muted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const TintaSectionTitle('Produk Dipesan'),
            const SizedBox(height: 10),
            _AdminCard(
              child: Row(
                children: [
                  _imageBox(widget.order['image'], w: 76, h: 82),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.order['product'],
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            color: TintaColors.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Jumlah: ${widget.order['qty']}',
                          style: const TextStyle(
                            color: TintaColors.muted,
                            fontSize: 10.5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          tintaRupiah(widget.order['total']),
                          style: const TextStyle(
                            color: TintaColors.blue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const TintaSectionTitle('Informasi Pembayaran'),
            const SizedBox(height: 10),
            _AdminCard(
              child: Column(
                children: [
                  _pair('Metode Pembayaran', widget.order['payment']),
                  Divider(
                    height: 20,
                    color: TintaColors.line.withValues(alpha: .7),
                  ),
                  _pair(
                    'Total Tagihan',
                    tintaRupiah(widget.order['total']),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const TintaSectionTitle('Perbarui Status Pesanan'),
            const SizedBox(height: 10),
            _AdminCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final s in _flow) _statusOption(s, s == status),
                  const SizedBox(height: 4),
                  const Text(
                    'Perubahan status disimpan ke database.',
                    style: TextStyle(fontSize: 10, color: TintaColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _statusOption(String s, bool selected) {
    final c = _statusColor(s);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: selected
            ? null
            : () async {
                HapticFeedback.selectionClick();
                try {
                  await AdminStore.instance.updateOrderStatus(
                    widget.order['id'].toString(),
                    s,
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Status pesanan diperbarui.'),
                      ),
                    );
                  }
                } catch (error) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal memperbarui status: $error'),
                      ),
                    );
                  }
                }
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? c.withValues(alpha: .08) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? c.withValues(alpha: .6) : TintaColors.line,
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Row(
            children: [
              _IconBadge(_statusIcon(s), c, size: 32),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  s,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? c : TintaColors.ink,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: c, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pair(String l, String v, {bool bold = false}) => Row(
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
          fontSize: bold ? 13.5 : 11.5,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          color: bold ? TintaColors.blue : TintaColors.ink,
        ),
      ),
    ],
  );
}

// ═════════════════════════ Pelanggan ═════════════════════════
// Perubahan: daftar pelanggan, pencarian, dan salin nomor telepon.
class AdminCustomersPage extends StatefulWidget {
  const AdminCustomersPage({super.key});

  @override
  State<AdminCustomersPage> createState() => _AdminCustomersPageState();
}

class _AdminCustomersPageState extends State<AdminCustomersPage> {
  final _searchController = TextEditingController();
  String query = '';
  static const _avatarColors = [
    TintaColors.blue,
    _violet,
    _teal,
    _rose,
    _amber,
    _cyan,
  ];

  Color _colorFor(String name) =>
      _avatarColors[name.codeUnits.fold(0, (a, b) => a + b) %
          _avatarColors.length];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyPhone(String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Nomor telepon berhasil disalin.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Widget _avatar(String name, double radius) {
    final c = _colorFor(name);
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _grad(c),
        boxShadow: _tintShadow(c, .2),
      ),
      child: Text(
        name.isEmpty ? 'P' : name[0].toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * .85,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  void _showCustomerDetails(
    Map<String, String> customer,
    int orderCount,
    int totalSpent,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _avatar(customer['name']!, 32),
              const SizedBox(height: 12),
              Text(
                customer['name']!,
                style: const TextStyle(
                  color: TintaColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                customer['email']!,
                style: const TextStyle(
                  color: TintaColors.muted,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                customer['phone']!,
                style: const TextStyle(
                  color: TintaColors.muted,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _customerMetric(
                      'Pesanan',
                      '$orderCount',
                      Icons.receipt_long_outlined,
                      _violet,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _customerMetric(
                      'Total belanja',
                      tintaRupiah(totalSpent),
                      Icons.payments_outlined,
                      _teal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: TintaButton(
                  label: 'Salin Nomor Telepon',
                  icon: Icons.copy_rounded,
                  onPressed: () async {
                    await _copyPhone(customer['phone']!);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customerMetric(
    String label,
    String value,
    IconData icon,
    Color color,
  ) => _AdminCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    child: Row(
      children: [
        _IconBadge(icon, color, size: 36),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9.5, color: TintaColors.muted),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: TintaColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AdminStore.instance,
    builder: (context, _) {
      final store = AdminStore.instance;
      final allCustomers = store.customers;
      final customers = allCustomers.where((customer) {
        final searchable =
            '${customer['name']} ${customer['email']} ${customer['phone']}'
                .toLowerCase();
        return searchable.contains(query.trim().toLowerCase());
      }).toList();
      final orderCount = store.orders.length;

      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        physics: const BouncingScrollPhysics(),
        children: [
          const _AdminBanner(
            eyebrow: 'Relasi pelanggan',
            title: 'Pelanggan TintaKu',
            subtitle: 'Temukan kontak dan aktivitas belanja pelanggan.',
            icon: Icons.groups_rounded,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _customerMetric(
                  'Pelanggan terdaftar',
                  '${allCustomers.length}',
                  Icons.people_alt_outlined,
                  _cyan,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _customerMetric(
                  'Total pesanan',
                  '$orderCount',
                  Icons.receipt_long_outlined,
                  _violet,
                ),
              ),
            ],
          ),
          if (store.customersError != null) ...[
            const SizedBox(height: 14),
            _AdminCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data pelanggan gagal dimuat dari Supabase.',
                    style: TextStyle(
                      color: TintaColors.red,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    store.customersError!,
                    style: const TextStyle(
                      color: TintaColors.muted,
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TintaButton(
                    label: 'Coba Lagi',
                    icon: Icons.refresh_rounded,
                    compact: true,
                    onPressed: store.isLoadingCustomers
                        ? null
                        : store.loadCustomers,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          _searchField(
            controller: _searchController,
            hint: 'Cari nama, email, atau nomor telepon',
            query: query,
            onChanged: (v) => setState(() => query = v),
            onClear: () {
              _searchController.clear();
              setState(() => query = '');
            },
          ),
          const SizedBox(height: 12),
          if (store.isLoadingCustomers)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (store.customersError == null) ...[
            Text(
              '${customers.length} pelanggan ditemukan',
              style: const TextStyle(
                color: TintaColors.muted,
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            if (customers.isEmpty)
              tintaEmpty(
                Icons.person_search_rounded,
                query.trim().isEmpty
                    ? 'Belum ada pelanggan'
                    : 'Pelanggan tidak ditemukan',
                query.trim().isEmpty
                    ? 'Pelanggan yang terdaftar akan tampil di sini.'
                    : 'Periksa kembali nama atau informasi kontak yang dicari.',
              )
            else
              ...customers.map((customer) {
                final name = customer['name']?.isNotEmpty == true
                    ? customer['name']!
                    : (customer['email']?.isNotEmpty == true
                          ? customer['email']!
                          : 'Tanpa nama');
                final orders = store.orders
                    .where((order) => order['customerId'] == customer['id'])
                    .toList();
                final totalSpent = orders.fold<int>(
                  0,
                  (sum, order) =>
                      sum + ((order['total'] as num?)?.toInt() ?? 0),
                );
                return _AdminCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  onTap: () =>
                      _showCustomerDetails(customer, orders.length, totalSpent),
                  child: Row(
                    children: [
                      _avatar(name, 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: TintaColors.ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              customer['email']?.isNotEmpty == true
                                  ? customer['email']!
                                  : 'Email tidak tersedia',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: TintaColors.muted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              customer['phone']?.isNotEmpty == true
                                  ? customer['phone']!
                                  : 'Telepon tidak tersedia',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: TintaColors.muted,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 6,
                              children: [
                                _pill('${orders.length} pesanan', _violet),
                                _pill(tintaRupiah(totalSpent), _teal),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: TintaColors.muted,
                      ),
                    ],
                  ),
                );
              }),
          ],
        ],
      );
    },
  );
}

// ═════════════════════════ Laporan ═════════════════════════
// Perubahan: ringkasan penjualan, status pesanan, produk terlaris, dan salin laporan.
class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  Future<void> _copyReport(
    AdminStore store,
    List<(String, int)> statuses,
    List<MapEntry<String, Map<String, dynamic>>> topProducts,
  ) async {
    final lines = <String>[
      'Laporan Penjualan TintaKu',
      'Total pesanan,${store.totalOrders}',
      'Produk aktif,${store.activeProducts}',
      'Total stok,${store.totalStock}',
      'Pendapatan terealisasi,${tintaRupiah(store.totalRevenue)}',
      'Status pesanan',
      ...statuses.map((status) => '${status.$1},${status.$2}'),
      'Produk terlaris',
      ...topProducts.map(
        (product) =>
            '${product.key},${product.value['qty']},${tintaRupiah(product.value['revenue'] as int)}',
      ),
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Ringkasan laporan disalin ke clipboard.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AdminStore.instance,
    builder: (context, _) {
      final store = AdminStore.instance;
      final statuses = [
        for (final s in [
          'Menunggu Pembayaran',
          'Diproses',
          'Dikirim',
          'Selesai',
        ])
          (s, store.orders.where((order) => order['status'] == s).length),
      ];
      final productSales = <String, Map<String, dynamic>>{};
      for (final order in store.orders) {
        final name = order['product']?.toString() ?? 'Produk';
        final sales = productSales.putIfAbsent(
          name,
          () => {
            'qty': 0,
            'revenue': 0,
            'image': order['image']?.toString() ?? '',
          },
        );
        sales['qty'] = (sales['qty'] as int) + ((order['qty'] as int?) ?? 0);
        sales['revenue'] =
            (sales['revenue'] as int) + ((order['total'] as int?) ?? 0);
      }
      final topProducts = productSales.entries.toList()
        ..sort(
          (a, b) => (b.value['qty'] as int).compareTo(a.value['qty'] as int),
        );

      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        physics: const BouncingScrollPhysics(),
        children: [
          _AdminBanner(
            eyebrow: 'Analitik bisnis',
            title: 'Laporan Penjualan',
            subtitle: 'Ringkasan performa berdasarkan data toko saat ini.',
            icon: Icons.query_stats_rounded,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: .16)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pendapatan terealisasi',
                    style: TextStyle(color: Colors.white70, fontSize: 10.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tintaRupiah(store.totalRevenue),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Dari pesanan berstatus Dikirim dan Selesai',
                    style: TextStyle(color: Color(0xFF8FE3CB), fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _reportMetric(
                  'Total pesanan',
                  '${store.totalOrders}',
                  Icons.receipt_long_outlined,
                  _violet,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _reportMetric(
                  'Produk aktif',
                  '${store.activeProducts}',
                  Icons.inventory_2_outlined,
                  TintaColors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const TintaSectionTitle('Distribusi pesanan'),
          const SizedBox(height: 12),
          _AdminCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              children: [
                for (var i = 0; i < statuses.length; i++) ...[
                  _reportStatusRow(statuses[i].$1, statuses[i].$2),
                  if (i < statuses.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: TintaSectionTitle('Produk terlaris')),
              TextButton.icon(
                onPressed: () => _copyReport(store, statuses, topProducts),
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('Salin ringkasan'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (topProducts.isEmpty)
            _AdminCard(
              child: const Text(
                'Data produk akan muncul setelah pesanan tercatat.',
                style: TextStyle(color: TintaColors.muted, fontSize: 11.5),
              ),
            )
          else
            ...topProducts.take(5).toList().asMap().entries.map((e) {
              final rank = e.key;
              final entry = e.value;
              final medal = switch (rank) {
                0 => const Color(0xFFE3B341),
                1 => const Color(0xFF9AA5B1),
                2 => const Color(0xFFC48A55),
                _ => TintaColors.muted,
              };
              return _AdminCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _grad(medal),
                        boxShadow: _tintShadow(medal, .18),
                      ),
                      child: Text(
                        '${rank + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _imageBox(entry.value['image'] as String, w: 48, h: 50),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: TintaColors.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${entry.value['qty']} unit terjual',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: TintaColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _pill(tintaRupiah(entry.value['revenue'] as int), _teal),
                  ],
                ),
              );
            }),
        ],
      );
    },
  );

  Widget _reportMetric(
    String label,
    String value,
    IconData icon,
    Color color,
  ) => _AdminCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    child: Row(
      children: [
        _IconBadge(icon, color, size: 38),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 9.5, color: TintaColors.muted),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: TintaColors.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _reportStatusRow(String label, int count) {
    final total = AdminStore.instance.orders.length;
    final value = total == 0 ? 0.0 : count / total;
    final color = _statusColor(label);
    return Row(
      children: [
        _IconBadge(_statusIcon(label), color, size: 32),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: TintaColors.ink,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          width: 90,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: color.withValues(alpha: .10),
                color: color,
              ),
            ),
          ),
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
