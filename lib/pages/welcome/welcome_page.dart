import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../pages/beranda/beranda_page.dart';
import '../login/login_page.dart';
import '../../admin/admin_pages.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BerandaPage()));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TintaColors.navy,
    body: Stack(children: [
      Positioned(right: -100, top: -70, child: Container(width: 300, height: 300, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .06), shape: BoxShape.circle))),
      Positioned(left: -90, bottom: -130, child: Container(width: 340, height: 340, decoration: BoxDecoration(color: TintaColors.royal.withValues(alpha: .35), shape: BoxShape.circle))),
      SafeArea(child: Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 124, height: 124, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(34), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 35, offset: const Offset(0, 14))]), child: Image.asset('assets/img/logo_tintaku.png', fit: BoxFit.contain)),
          const SizedBox(height: 24),
          const Text('TintaKu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 34, letterSpacing: -.8)),
          const SizedBox(height: 8),
          const Text('Temukan tinta yang tepat untuk printermu', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 34),
          SizedBox(width: 180, child: ClipRRect(borderRadius: BorderRadius.circular(20), child: const LinearProgressIndicator(minHeight: 5, backgroundColor: Colors.white24, valueColor: AlwaysStoppedAnimation<Color>(TintaColors.sky)))),
          const SizedBox(height: 36),
          TintaButton(label: 'Mulai Belanja', onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BerandaPage()))),
          const SizedBox(height: 12),
          TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())), child: const Text('Masuk ke akun', style: TextStyle(color: Colors.white))),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminWelcomePage())),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 16, color: Colors.white70),
            label: const Text('Masuk sebagai Admin', style: TextStyle(color: Colors.white70, fontSize: 11)),
          ),
        ]),
      ))),
    ]),
  );
}
