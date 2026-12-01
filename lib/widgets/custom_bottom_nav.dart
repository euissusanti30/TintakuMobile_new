import 'dart:typed_data';
import 'package:flutter/material.dart';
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

class CustomBottomNav extends StatelessWidget {
  final int selectedIndex;
  const CustomBottomNav({super.key, required this.selectedIndex});

  // Keep the selectedIndex values used by the existing screens: Produk=2, Keranjang=1.
  static const _items = [
    (0, Icons.home_rounded, Icons.home_outlined, 'Beranda'),
    (2, Icons.grid_view_rounded, Icons.grid_view_outlined, 'Produk'),
    (1, Icons.shopping_bag_rounded, Icons.shopping_bag_outlined, 'Keranjang'),
    (3, Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Pesanan'),
    (4, Icons.person_rounded, Icons.person_outline_rounded, 'Profil'),
  ];

  Widget _item(BuildContext context, int index, Widget page) {
    final item = _items[index];
    final active = selectedIndex == item.$1;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: item.$4,
        child: InkWell(
          onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page)),
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.only(top: 7, bottom: 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 42,
                  height: 31,
                  decoration: BoxDecoration(
                    color: active ? TintaColors.blue : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    active ? item.$2 : item.$3,
                    size: 20,
                    color: active ? Colors.white : const Color(0xFF8592A8),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.$4,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    height: 1.1,
                    color: active ? TintaColors.blue : TintaColors.muted,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: const Border(top: BorderSide(color: TintaColors.line)),
      boxShadow: [BoxShadow(color: TintaColors.navy.withValues(alpha: .055), blurRadius: 18, offset: const Offset(0, -5))],
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 61,
        child: Row(children: [
          _item(context, 0, const BerandaPage()),
          _item(context, 1, const ProdukPage()),
          _item(context, 2, const KeranjangPage()),
          _item(context, 3, const RiwayatPage()),
          _item(context, 4, isLoggedIn ? const ProfilePage() : const LoginPage()),
        ]),
      ),
    ),
  );
}
