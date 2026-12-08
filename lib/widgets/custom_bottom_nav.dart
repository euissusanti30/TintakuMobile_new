// Navigasi bawah bersama untuk berpindah antarhalaman utama aplikasi.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/tintaku_ui.dart';
import '../pages/beranda/beranda_page.dart';
import '../pages/produk/produk_page.dart';
import '../pages/keranjang/keranjang_page.dart';
import '../pages/riwayat/riwayat_page.dart';
import '../pages/profile/profile_page.dart';
import '../pages/login/login_page.dart';

bool isLoggedIn = false;
String loggedInEmail = 'chairul@email.com';
String loggedInName = 'Chairul Anwar';
String loggedInPhone = '';
Uint8List? loggedInProfileImage;

List<Map<String, String>> registeredUsers = [
  {'nama': 'Chairul Anwar', 'email': 'chairul@email.com'},
];

/// Data satu item navigasi.
/// [index] = nilai selectedIndex yang dipakai screen lama
/// (Beranda=0, Keranjang=1, Produk=2, Pesanan=3, Profil=4).
class _NavItem {
  final int index;
  final IconData activeIcon;
  final IconData icon;
  final String label;
  const _NavItem(this.index, this.activeIcon, this.icon, this.label);
}

class CustomBottomNav extends StatelessWidget {
  final int selectedIndex;

  /// Opsional: tampilkan badge jumlah item di tombol keranjang.
  final int cartCount;

  const CustomBottomNav({
    super.key,
    required this.selectedIndex,
    this.cartCount = 0,
  });

  static const _productIndex = 2;
  static const _cartSlotWidth = 80.0;

  // Dimensi
  static const _barHeight = 70.0;
  static const _centerButtonSize = 58.0;
  static const _totalHeight = 100.0;

  static const _beranda = _NavItem(
    0,
    Icons.home_rounded,
    Icons.home_outlined,
    'Beranda',
  );
  static const _produk = _NavItem(
    2,
    Icons.grid_view_rounded,
    Icons.grid_view_outlined,
    'Produk',
  );
  static const _keranjang = _NavItem(
    1,
    Icons.shopping_bag_rounded,
    Icons.shopping_bag_outlined,
    'Keranjang',
  );
  static const _pesanan = _NavItem(
    3,
    Icons.receipt_long_rounded,
    Icons.receipt_long_outlined,
    'Pesanan',
  );
  static const _profil = _NavItem(
    4,
    Icons.person_rounded,
    Icons.person_outline_rounded,
    'Profil',
  );

  void _go(BuildContext context, int index, Widget page) {
    if (selectedIndex == index) return; // sudah di halaman ini
    HapticFeedback.selectionClick();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    _NavItem item,
    Widget page, {
    int badgeCount = 0,
  }) {
    final active = selectedIndex == item.index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: item.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _go(context, item.index, page),
            borderRadius: BorderRadius.circular(22),
            splashColor: TintaColors.pale,
            highlightColor: TintaColors.pale.withValues(alpha: .5),
            child: SizedBox(
              height: 58,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: active ? 46 : 34,
                    height: 30,
                    decoration: BoxDecoration(
                      color: active ? TintaColors.pale : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Stack(
                        key: ValueKey(active),
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            active ? item.activeIcon : item.icon,
                            size: 22,
                            color: active
                                ? TintaColors.blue
                                : TintaColors.muted,
                          ),
                          if (badgeCount > 0)
                            Positioned(
                              top: -7,
                              right: -9,
                              child: _badge(badgeCount),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 240),
                    style: TextStyle(
                      fontSize: 10,
                      height: 1,
                      letterSpacing: .1,
                      color: active ? TintaColors.blue : TintaColors.muted,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    ),
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(int count) => Container(
    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
    padding: const EdgeInsets.symmetric(horizontal: 4),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Colors.redAccent,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: Colors.white, width: 1.5),
    ),
    child: Text(
      count > 99 ? '99+' : '$count',
      style: const TextStyle(
        fontSize: 9,
        height: 1,
        color: Colors.white,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  Widget _productButton(BuildContext context) {
    final active = selectedIndex == _productIndex;
    return Semantics(
      button: true,
      selected: active,
      label: 'Produk',
      child: Tooltip(
        message: 'Produk',
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _go(context, _productIndex, const ProdukPage()),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  width: _centerButtonSize,
                  height: _centerButtonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [TintaColors.blue, TintaColors.royal],
                    ),
                    border: Border.all(
                      color: Colors.white,
                      width: active ? 3 : 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: TintaColors.blue.withValues(
                          alpha: active ? .45 : .30,
                        ),
                        blurRadius: active ? 20 : 14,
                        spreadRadius: active ? 1 : 0,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: AnimatedScale(
                    scale: active ? 1.08 : 1,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      active ? _produk.activeIcon : _produk.icon,
                      size: 26,
                      color: Colors.white,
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

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
    child: SizedBox(
      height: _totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bar dengan notch
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _barHeight,
            child: PhysicalShape(
              clipper: const _FloatingNotchClipper(),
              color: Colors.white,
              elevation: 16,
              shadowColor: TintaColors.navy.withValues(alpha: .20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _item(context, _beranda, const BerandaPage()),
                    _item(
                      context,
                      _keranjang,
                      const KeranjangPage(),
                      badgeCount: cartCount,
                    ),
                    // Slot kosong untuk tombol Produk + labelnya
                    SizedBox(
                      width: _cartSlotWidth,
                      height: 58,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 240),
                            style: TextStyle(
                              fontSize: 10,
                              height: 1,
                              letterSpacing: .1,
                              fontWeight: selectedIndex == _productIndex
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: selectedIndex == _productIndex
                                  ? TintaColors.blue
                                  : TintaColors.muted,
                            ),
                            child: const Text(
                              'Produk',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _item(context, _pesanan, const RiwayatPage()),
                    _item(
                      context,
                      _profil,
                      isLoggedIn ? const ProfilePage() : const LoginPage(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Tombol Produk mengambang di atas notch
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(child: _productButton(context)),
          ),
        ],
      ),
    ),
  );
}

class _FloatingNotchClipper extends CustomClipper<Path> {
  const _FloatingNotchClipper();

  @override
  Path getClip(Size size) {
    const r = 30.0; // radius sudut bar
    const notchHalfWidth = 48.0; // lebar notch (setengah)
    const notchDepth = 33.0; // kedalaman notch
    final c = size.width / 2;

    return Path()
      ..moveTo(r, 0)
      ..lineTo(c - notchHalfWidth, 0)
      // sisi kiri notch (lengkung halus)
      ..cubicTo(
        c - notchHalfWidth * .45,
        0,
        c - notchHalfWidth * .55,
        notchDepth,
        c,
        notchDepth,
      )
      // sisi kanan notch
      ..cubicTo(
        c + notchHalfWidth * .55,
        notchDepth,
        c + notchHalfWidth * .45,
        0,
        c + notchHalfWidth,
        0,
      )
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(size.width, 0, size.width, r)
      ..lineTo(size.width, size.height - r)
      ..quadraticBezierTo(size.width, size.height, size.width - r, size.height)
      ..lineTo(r, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _FloatingNotchClipper oldClipper) => false;
}
