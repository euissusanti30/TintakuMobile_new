// Halaman login untuk customer dengan email dan password
import 'package:flutter/material.dart';
// [UI] Import ditambahkan hanya untuk mengatur warna ikon status bar (terang).
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
// [UI] Import ditambahkan agar halaman ini memakai warna TintaColors yang sama
// dengan halaman lain (Beranda, Profil, Daftar). Tidak mempengaruhi logika.
import '../../core/tintaku_ui.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import 'customer_register_page.dart';
import 'customer_shell.dart';
import '../../admin/admin_pages.dart';

class CustomerLoginPage extends StatefulWidget {
  const CustomerLoginPage({super.key});

  @override
  State<CustomerLoginPage> createState() => _CustomerLoginPageState();
}

class _CustomerLoginPageState extends State<CustomerLoginPage> {
  // Controller untuk input form
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // State untuk loading dan visibility password
  bool isLoading = false;
  bool showPassword = false;

  @override
  void dispose() {
    // Bersihkan controller saat widget dihapus
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Fungsi untuk validasi form sebelum login
  String? validateForm() {
    if (emailController.text.isEmpty) {
      return "Email tidak boleh kosong";
    }
    if (!emailController.text.contains('@')) {
      return "Email tidak valid";
    }
    if (passwordController.text.isEmpty) {
      return "Password tidak boleh kosong";
    }
    return null;
  }

  // Fungsi untuk proses login customer
  Future<void> _login() async {
    // Validasi form terlebih dahulu
    final validationError = validateForm();
    if (validationError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(validationError)));
      return;
    }

    setState(() => isLoading = true);

    try {
      // Gunakan AuthProvider untuk login via Supabase Auth
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Login gagal: ${authProvider.errorMessage}"),
            ),
          );
        }
        return;
      }

      // Ambil user ID dari AuthProvider
      final userId = authProvider.userId;
      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("User ID tidak ditemukan")),
          );
        }
        return;
      }

      // Fetch data customer dari Supabase tabel 'users'
      if (!mounted) return;
      final navCtx = context;
      // ignore: use_build_context_synchronously
      final customerProvider = navCtx.read<CustomerProvider>();
      final customerFetched = await customerProvider.fetchCustomer(userId);

      if (!customerFetched) {
        if (mounted) {
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(navCtx).showSnackBar(
            SnackBar(
              content: Text(
                "Gagal mengambil data user: ${customerProvider.errorMessage}",
              ),
            ),
          );
        }
        return;
      }

      // Tampilkan pesan sukses dan cek role
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(
        navCtx,
      ).showSnackBar(const SnackBar(content: Text("Login berhasil!")));

      if (!mounted) return;
      // Cek apakah admin atau customer
      if (customerProvider.customer != null &&
          customerProvider.customer!.isAdmin) {
        // ignore: use_build_context_synchronously
        Navigator.of(navCtx).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AdminShell()),
          (route) => false,
        );
      } else {
        // ignore: use_build_context_synchronously
        Navigator.of(navCtx).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const CustomerShell()),
          (route) => false,
        );
      }
    } catch (e) {
      // Tampilkan pesan error
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ═══════════════════════ BAGIAN TAMPILAN (UI) ═══════════════════════

  // [UI] Gaya input seragam untuk Email dan Password:
  // latar abu muda, border tipis netral, border biru saat fokus, radius 12.
  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: TintaColors.muted),
      suffixIcon: suffix,
      labelStyle: const TextStyle(fontSize: 14, color: TintaColors.muted),
      hintStyle: const TextStyle(fontSize: 14, color: TintaColors.muted),
      filled: true,
      fillColor: TintaColors.canvas,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: border(TintaColors.line),
      enabledBorder: border(TintaColors.line),
      focusedBorder: border(TintaColors.blue, 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    // [UI] Tinggi area atas (status bar + AppBar) dipakai untuk mengatur
    // posisi header dan tinggi latar art agar pas di semua perangkat.
    final topInset = MediaQuery.of(context).padding.top + kToolbarHeight;
    final bandHeight = topInset + 250;

    return Scaffold(
      // [UI] Latar halaman memakai warna canvas yang sama dengan halaman lain.
      backgroundColor: TintaColors.canvas,

      // [UI] Body dibuat memanjang sampai di belakang AppBar supaya latar art
      // biru tampil penuh sampai ke atas layar.
      extendBodyBehindAppBar: true,

      // [UI] AppBar transparan (tanpa bayangan) dengan teks dan tombol kembali
      // berwarna putih agar terbaca di atas latar biru. Judul dan tombol
      // kembali tetap ada seperti sebelumnya.
      appBar: AppBar(
        title: const Text(
          'Login Customer',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Stack(
        children: [
          // [UI] Hiasan latar tetap (tidak ikut scroll): dua lingkaran biru
          // sangat tipis di sisi bawah layar supaya area putih tidak terasa
          // kosong. Murni dekorasi.
          Positioned(
            right: -70,
            bottom: 100,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: TintaColors.blue.withValues(alpha: .06),
              ),
            ),
          ),
          Positioned(
            left: -60,
            bottom: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: TintaColors.blue.withValues(alpha: .05),
              ),
            ),
          ),

          SingleChildScrollView(
            child: Stack(
              children: [
                // [UI] LATAR ART UTAMA: pita biru bergelombang di bagian atas
                // dengan cincin konsentris dan tetes tinta transparan, digambar
                // oleh _InkArtPainter (lihat bagian bawah file). Sama dengan
                // halaman Daftar agar tampilannya konsisten.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: bandHeight,
                  child: const CustomPaint(painter: _InkArtPainter()),
                ),

                // [UI] Lebar konten dibatasi 440 agar tetap proporsional di
                // tablet dan layar lebar (responsif).
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: topInset),

                          // [UI] Logo TintaKu (keranjang + tetes tinta) di kotak
                          // putih membulat dengan bayangan halus. Memakai file
                          // asset yang sama dengan Beranda; jika tidak
                          // ditemukan, tampil ikon tetes sebagai cadangan
                          // (errorBuilder).
                          Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: TintaColors.navy.withValues(
                                      alpha: .25,
                                    ),
                                    blurRadius: 22,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                'assets/img/logo_tintaku.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.water_drop_rounded,
                                  color: TintaColors.blue,
                                  size: 34,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // [UI] Judul dan subjudul berwarna putih (di atas
                          // latar biru). Isi teks tidak diubah.
                          const Text(
                            'Masuk ke Akun Anda',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'Login untuk memantau pesanan dan status pembayaran',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: Colors.white.withValues(alpha: .8),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 28),

                          // [UI] Kartu form: panel putih dengan border tipis
                          // dan shadow lembut yang membungkus kolom Email,
                          // Password, dan tombol Login. Tampil "mengambang" di
                          // atas pita biru.
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: TintaColors.line),
                              boxShadow: [
                                BoxShadow(
                                  color: TintaColors.navy.withValues(
                                    alpha: .08,
                                  ),
                                  blurRadius: 26,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // [UI] Kolom Email: gaya seragam via
                                // _inputDecoration, ikon versi outline.
                                TextField(
                                  controller: emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: _inputDecoration(
                                    label: 'Email',
                                    hint: 'Masukkan email Anda',
                                    icon: Icons.mail_outline_rounded,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // [UI] Kolom Password: gaya sama dengan Email.
                                // Tombol mata (tampil/sembunyi password) tetap
                                // berfungsi sama, hanya ikonnya versi outline.
                                TextField(
                                  controller: passwordController,
                                  obscureText: !showPassword,
                                  decoration: _inputDecoration(
                                    label: 'Password',
                                    hint: 'Masukkan password',
                                    icon: Icons.lock_outline_rounded,
                                    suffix: IconButton(
                                      icon: Icon(
                                        showPassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 20,
                                        color: TintaColors.muted,
                                      ),
                                      onPressed: () => setState(
                                        () => showPassword = !showPassword,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // [UI] Tombol Login: lebar penuh, tinggi 52,
                                // warna biru utama, sudut membulat 12, tanpa
                                // bayangan bawaan. Saat loading, indikator
                                // putih tampil di dalam tombol. onPressed tetap
                                // sama (_login, nonaktif saat loading).
                                ElevatedButton(
                                  onPressed: isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(52),
                                    backgroundColor: TintaColors.blue,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: TintaColors.blue
                                        .withValues(alpha: .6),
                                    disabledForegroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'Login',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // [UI] Tombol ke halaman daftar: tetap TextButton
                          // dengan navigasi yang sama, hanya diberi warna biru
                          // dan teks sedikit tebal agar terlihat bisa ditekan.
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CustomerRegisterPage(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: TintaColors.blue,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Belum punya akun? Daftar di sini',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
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
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════ [UI] LATAR ART (DEKORASI) ═══════════════════════

/// [UI] Menggambar latar art bertema tinta: pita biru bergelombang dengan
/// gradasi, cincin konsentris tipis, dan beberapa tetes tinta transparan
/// (satu tetes kecil beraksen oranye sebagai ciri khas merek).
/// Murni dekorasi, tidak berhubungan dengan logika aplikasi.
/// Kode ini sama dengan yang ada di halaman Daftar.
class _InkArtPainter extends CustomPainter {
  const _InkArtPainter();

  // Menggambar satu tetes tinta berpusat di (cx, cy) dengan ukuran s.
  void _drop(Canvas canvas, double cx, double cy, double s, Paint paint) {
    final p = Path()
      ..moveTo(cx, cy - s)
      ..cubicTo(
        cx + s * .15,
        cy - s * .55,
        cx + s * .8,
        cy - s * .1,
        cx + s * .8,
        cy + s * .25,
      )
      ..cubicTo(
        cx + s * .8,
        cy + s * .85,
        cx - s * .8,
        cy + s * .85,
        cx - s * .8,
        cy + s * .25,
      )
      ..cubicTo(
        cx - s * .8,
        cy - s * .1,
        cx - s * .15,
        cy - s * .55,
        cx,
        cy - s,
      )
      ..close();
    canvas.drawPath(p, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bentuk pita: sisi bawah bergelombang lembut.
    final band = Path()
      ..lineTo(w, 0)
      ..lineTo(w, h - 50)
      ..cubicTo(w * .75, h + 10, w * .35, h - 95, 0, h - 30)
      ..close();

    // Gradasi biru satu keluarga warna.
    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [TintaColors.navy, TintaColors.royal, TintaColors.blue],
        stops: [0, .65, 1],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(band, fill);

    // Semua hiasan dipotong mengikuti bentuk pita.
    canvas.save();
    canvas.clipPath(band);

    // Cincin konsentris di kanan atas.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: .09);
    for (final r in [60.0, 100.0, 140.0, 180.0]) {
      canvas.drawCircle(Offset(w * .9, h * .12), r, ring);
    }

    // Lingkaran lembut di kiri bawah pita.
    canvas.drawCircle(
      Offset(w * .05, h * .72),
      80,
      Paint()..color = Colors.white.withValues(alpha: .05),
    );

    // Tetes tinta transparan dengan ukuran berbeda.
    final dropSoft = Paint()..color = Colors.white.withValues(alpha: .08);
    final dropFaint = Paint()..color = Colors.white.withValues(alpha: .05);
    _drop(canvas, w * .12, h * .2, 26, dropSoft);
    _drop(canvas, w * .3, h * .1, 14, dropFaint);
    _drop(canvas, w * .78, h * .46, 20, dropSoft);
    _drop(canvas, w * .92, h * .62, 12, dropFaint);

    // Tetes kecil beraksen oranye (identitas merek), sangat halus.
    _drop(
      canvas,
      w * .2,
      h * .52,
      9,
      Paint()..color = const Color(0xFFFF8A00).withValues(alpha: .55),
    );

    // Titik-titik kecil sebagai tekstur.
    final dot = Paint()..color = Colors.white.withValues(alpha: .14);
    for (final o in [
      Offset(w * .42, h * .16),
      Offset(w * .47, h * .2),
      Offset(w * .62, h * .08),
      Offset(w * .84, h * .3),
      Offset(w * .08, h * .45),
    ]) {
      canvas.drawCircle(o, 2.2, dot);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
