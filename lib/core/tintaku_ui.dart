// Palet warna, transisi, dan komponen UI bersama yang dipakai aplikasi.
import 'package:flutter/material.dart';

// Palet dasar agar warna tetap konsisten di seluruh halaman.
class TintaColors {
  static const navy = Color(0xFF0B2F70);
  static const blue = Color(0xFF1557C0);
  static const royal = Color(0xFF2678E8);
  static const sky = Color(0xFF80B9FF);
  static const pale = Color(0xFFEAF3FF);
  static const canvas = Color(0xFFF4F8FF);
  static const ink = Color(0xFF14284B);
  static const muted = Color(0xFF75839B);
  static const line = Color(0xFFE4ECF7);
  static const green = Color(0xFF169B68);
  static const red = Color(0xFFE65363);
}

// Transisi halaman bersama dengan gerakan dan fade yang halus.
class TintaPageTransitionsBuilder extends PageTransitionsBuilder {
  const TintaPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final routeAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final secondaryCurve = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeInOutCubic,
    );
    final incomingOffset = Tween<Offset>(
      begin: const Offset(.025, 0),
      end: Offset.zero,
    ).animate(routeAnimation);
    final outgoingOffset = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-.015, 0),
    ).animate(secondaryCurve);
    final outgoingOpacity = Tween<double>(
      begin: 1,
      end: .985,
    ).animate(secondaryCurve);

    return SlideTransition(
      position: outgoingOffset,
      child: FadeTransition(
        opacity: outgoingOpacity,
        child: FadeTransition(
          opacity: routeAnimation,
          child: SlideTransition(position: incomingOffset, child: child),
        ),
      ),
    );
  }
}

const tintaPageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: TintaPageTransitionsBuilder(),
    TargetPlatform.fuchsia: TintaPageTransitionsBuilder(),
    TargetPlatform.iOS: TintaPageTransitionsBuilder(),
    TargetPlatform.linux: TintaPageTransitionsBuilder(),
    TargetPlatform.macOS: TintaPageTransitionsBuilder(),
    TargetPlatform.windows: TintaPageTransitionsBuilder(),
  },
);

String tintaRupiah(int value) {
  return 'Rp ${value.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
}

// Kerangka halaman standar: app bar, konten, dan slot navigasi.
class TintaPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry padding;
  final Widget? floatingActionButton;
  final bool extendBody;

  const TintaPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.leading,
    this.actions,
    this.bottomNavigationBar,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
    this.floatingActionButton,
    this.extendBody = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TintaColors.canvas,
      extendBody: extendBody,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: TintaColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: leading,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: TintaColors.ink,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: const TextStyle(
                  color: TintaColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        actions: actions,
      ),
      body: child,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}

// Judul bagian yang dapat menampilkan aksi di sisi kanan.
class TintaSectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const TintaSectionTitle(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: TintaColors.ink,
          ),
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onAction,
          child: Text(
            action!,
            style: const TextStyle(
              color: TintaColors.blue,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
    ],
  );
}

// Kartu standar dengan border dan bayangan ringan.
class TintaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color color;
  const TintaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: margin,
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: TintaColors.line),
      boxShadow: [
        BoxShadow(
          color: TintaColors.navy.withValues(alpha: .045),
          blurRadius: 18,
          offset: const Offset(0, 7),
        ),
      ],
    ),
    child: child,
  );
}

// Banner utama untuk judul dan ringkasan halaman.
class TintaHero extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;
  const TintaHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [TintaColors.navy, TintaColors.blue, TintaColors.royal],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: TintaColors.blue.withValues(alpha: .18),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .82),
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    ),
  );
}

// Tombol aksi utama dengan gaya konsisten.
class TintaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  final bool compact;
  const TintaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.outlined = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: compact ? 12 : 14,
          ),
        ),
      ],
    );
    return SizedBox(
      height: compact ? 38 : 50,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: TintaColors.blue,
                side: const BorderSide(color: TintaColors.blue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: child,
            )
          : ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: TintaColors.blue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: child,
            ),
    );
  }
}

// Field input berlabel dengan dekorasi tema aplikasi.
class TintaField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final int maxLines;
  const TintaField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: TintaColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          maxLines: obscure ? 1 : maxLines,
          style: const TextStyle(fontSize: 13, color: TintaColors.ink),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null
                ? null
                : Icon(icon, size: 19, color: TintaColors.muted),
            suffixIcon: suffix,
            filled: true,
            fillColor: const Color(0xFFF8FAFE),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: TintaColors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: TintaColors.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: TintaColors.blue, width: 1.5),
            ),
          ),
        ),
      ],
    ),
  );
}

// Label status berbentuk chip dengan warna aksen.
class TintaStatus extends StatelessWidget {
  final String label;
  final Color color;
  const TintaStatus(this.label, {super.key, this.color = TintaColors.green});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
    ),
  );
}

Widget tintaEmpty(IconData icon, String title, String subtitle) => Center(
  child: Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: const BoxDecoration(
            color: TintaColors.pale,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: TintaColors.blue, size: 42),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            color: TintaColors.ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          style: const TextStyle(
            color: TintaColors.muted,
            fontSize: 12,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  ),
);

// Tombol aksi ringkas untuk ditempatkan di header.
class TintaHeaderAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final String? badge;
  const TintaHeaderAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 5),
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: TintaColors.line),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, color: TintaColors.navy, size: 21),
              if (badge != null)
                Positioned(
                  right: 5,
                  top: 4,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 15,
                      minHeight: 15,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: const BoxDecoration(
                      color: TintaColors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
