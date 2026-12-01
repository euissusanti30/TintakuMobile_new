import 'package:flutter/material.dart';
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

  @override
  void dispose() { namaController.dispose(); emailController.dispose(); passwordController.dispose(); confirmPasswordController.dispose(); super.dispose(); }

  void _register() {
    final name = namaController.text.trim();
    final email = emailController.text.trim();
    final pass = passwordController.text;
    if (name.isEmpty || email.isEmpty || pass.isEmpty || confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lengkapi semua data terlebih dahulu.'))); return;
    }
    if (!email.contains('@')) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Format email belum valid.'))); return; }
    if (pass.length < 6) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password minimal 6 karakter.'))); return; }
    if (pass != confirmPasswordController.text) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konfirmasi password tidak sama.'))); return; }
    if (!agree) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Setujui syarat dan ketentuan terlebih dahulu.'))); return; }
    setState(() => loading = true);
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      if (registeredUsers.any((u) => u['email']?.toLowerCase() == email.toLowerCase())) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email sudah terdaftar. Silakan login.')));
        return;
      }
      registeredUsers.add({'nama': name, 'email': email});
      AdminStore.instance.customers.add({'name': name, 'email': email, 'phone': '-'});
      AdminStore.instance.notifyListeners();
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Akun berhasil dibuat. Silakan login.')));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.canvas,
    body: SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded)),
        TintaHero(eyebrow: 'Bergabung dengan TintaKu', title: 'Buat akun baru', subtitle: 'Daftar untuk menyimpan alamat, produk favorit, dan riwayat pesanan.', trailing: Image.asset('assets/img/logo_tintaku.png', width: 54, height: 64, errorBuilder: (_,__,___) => const Icon(Icons.storefront, color: Colors.white, size: 42))),
        const SizedBox(height: 22),
        TintaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TintaField(label: 'Nama Lengkap', hint: 'Masukkan nama lengkap', controller: namaController, icon: Icons.badge_outlined),
          TintaField(label: 'Email atau No. HP', hint: 'nama@email.com', controller: emailController, icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
          TintaField(label: 'Password', hint: 'Minimal 6 karakter', controller: passwordController, icon: Icons.lock_outline_rounded, obscure: obscure1, suffix: IconButton(onPressed: () => setState(() => obscure1 = !obscure1), icon: Icon(obscure1 ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
          TintaField(label: 'Konfirmasi Password', hint: 'Ulangi password', controller: confirmPasswordController, icon: Icons.lock_reset_rounded, obscure: obscure2, suffix: IconButton(onPressed: () => setState(() => obscure2 = !obscure2), icon: Icon(obscure2 ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
          CheckboxListTile(contentPadding: EdgeInsets.zero, value: agree, onChanged: (v) => setState(() => agree = v ?? false), controlAffinity: ListTileControlAffinity.leading, title: const Text('Saya menyetujui syarat dan ketentuan TintaKu.', style: TextStyle(fontSize: 11))),
          const SizedBox(height: 8),
          SizedBox(height: 50, child: ElevatedButton(onPressed: loading ? null : _register, child: loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Buat Akun'))),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Sudah punya akun? ', style: TextStyle(fontSize: 12, color: TintaColors.muted)),
            GestureDetector(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())), child: const Text('Login', style: TextStyle(color: TintaColors.blue, fontSize: 12, fontWeight: FontWeight.w800))),
          ]),
        ])),
      ]),
    )),
  );
}
