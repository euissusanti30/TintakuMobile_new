import 'package:flutter/material.dart';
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
  bool obscure = true;
  bool loading = false;

  @override
  void dispose() { emailController.dispose(); passwordController.dispose(); super.dispose(); }

  void _login() {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Masukkan email dan password terlebih dahulu.')));
      return;
    }
    setState(() => loading = true);
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      final user = registeredUsers.where((u) => (u['email'] ?? '').toLowerCase() == email.toLowerCase()).toList();
      isLoggedIn = true;
      loggedInEmail = email;
      loggedInName = user.isNotEmpty ? (user.first['nama'] ?? 'Pelanggan TintaKu') : email.split('@').first;
      setState(() => loading = false);
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const BerandaPage()), (r) => false);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.canvas,
    body: SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded, color: TintaColors.ink)),
        const SizedBox(height: 12),
        Center(child: Container(width: 76, height: 76, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: TintaColors.line)), child: Image.asset('assets/img/logo_tintaku.png'))),
        const SizedBox(height: 18),
        const Center(child: Text('Selamat Datang!', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: TintaColors.ink))),
        const SizedBox(height: 6),
        const Center(child: Text('Masuk untuk melanjutkan belanja', style: TextStyle(fontSize: 12, color: TintaColors.muted))),
        const SizedBox(height: 28),
        TintaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TintaField(label: 'Email atau Nomor HP', hint: 'nama@email.com', controller: emailController, icon: Icons.person_outline_rounded, keyboardType: TextInputType.emailAddress),
          TintaField(label: 'Password', hint: 'Masukkan password', controller: passwordController, icon: Icons.lock_outline_rounded, obscure: obscure, suffix: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19))),
          Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fitur reset password belum tersedia pada mode lokal.'))), child: const Text('Lupa Password?'))),
          const SizedBox(height: 8),
          SizedBox(height: 50, child: ElevatedButton(onPressed: loading ? null : _login, child: loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Login'))),
          const SizedBox(height: 18),
          Row(children: [const Expanded(child: Divider()), Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('atau', style: TextStyle(color: Colors.grey.shade500, fontSize: 12))), const Expanded(child: Divider())]),
          const SizedBox(height: 14),
          OutlinedButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login Google belum diaktifkan pada mode lokal.'))), icon: const Icon(Icons.g_mobiledata_rounded, size: 24), label: const Text('Lanjutkan dengan Google')),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login Apple belum diaktifkan pada mode lokal.'))), icon: const Icon(Icons.phone_iphone_rounded, size: 21), label: const Text('Lanjutkan dengan Apple')),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Belum punya akun? ', style: TextStyle(fontSize: 12, color: TintaColors.muted)),
            GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrasiPage())), child: const Text('Daftar', style: TextStyle(fontSize: 12, color: TintaColors.blue, fontWeight: FontWeight.w800))),
          ]),
        ])),
        const SizedBox(height: 8),
        Center(child: TextButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminWelcomePage())),
          icon: const Icon(Icons.admin_panel_settings_outlined, size: 17),
          label: const Text('Masuk sebagai Admin'),
          style: TextButton.styleFrom(foregroundColor: TintaColors.blue),
        )),
        const Center(child: Text('Dengan masuk, kamu menyetujui Syarat & Ketentuan TintaKu.', textAlign: TextAlign.center, style: TextStyle(color: TintaColors.muted, fontSize: 10))),
      ]),
    )),
  );
}
