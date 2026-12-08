// Halaman akun pengguna berisi menu profil, pesanan, dan preferensi.
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../admin/admin_pages.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../login/login_page.dart';
import '../riwayat/riwayat_page.dart';
import '../keranjang/keranjang_page.dart';
import '../address/address_list_page.dart';
import '../../models/address_store.dart';
import 'edit_profile_page.dart';
import '../favorit/favorit_page.dart';
import '../../models/favorite_store.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _notifEnabled = true;

  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x0F0F172A), blurRadius: 4, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x140F172A), blurRadius: 18, offset: Offset(0, 8)),
  ];

  // ---------- Navigation helpers ----------

  void _push(Widget page, {bool refresh = false}) {
    final route = Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (refresh) route.then((_) => setState(() {}));
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: TintaColors.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          content: Text(message, style: const TextStyle(fontSize: 12)),
        ),
      );
  }

  // ---------- Dialogs ----------

  void _confirmDialog({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color.withAlpha(28),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: TintaColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: TintaColors.muted,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: TintaColors.ink,
                        side: const BorderSide(color: TintaColors.line),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        confirmLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteAccount() {
    _confirmDialog(
      icon: Icons.delete_outline_rounded,
      color: TintaColors.red,
      title: 'Hapus akun?',
      message:
          'Data lokal akun, alamat, dan keranjang akan dihapus dari sesi aplikasi ini.',
      confirmLabel: 'Hapus Akun',
      onConfirm: () {
        registeredUsers.removeWhere((u) => u['email'] == loggedInEmail);
        globalAddresses.clear();
        globalSelectedAddress = -1;
        globalCartItems.clear();
        globalFavorites.clear();
        loggedInName = '';
        loggedInEmail = '';
        loggedInPhone = '';
        loggedInProfileImage = null;
        isLoggedIn = false;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (r) => false,
        );
      },
    );
  }

  void _logout() {
    _confirmDialog(
      icon: Icons.logout_rounded,
      color: TintaColors.blue,
      title: 'Keluar dari akun?',
      message: 'Kamu perlu login kembali untuk melakukan checkout.',
      confirmLabel: 'Keluar',
      onConfirm: () {
        isLoggedIn = false;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (r) => false,
        );
      },
    );
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Profil Saya',
    subtitle: 'Kelola akun dan preferensi',
    extendBody: true,
    bottomNavigationBar: const CustomBottomNav(selectedIndex: 4),
    child: ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
      children: [
        _buildHeader(),
        const SizedBox(height: 22),
        if (isLoggedIn) ...[_buildOrderShortcuts(), const SizedBox(height: 22)],
        _sectionTitle('Aktivitas Belanja'),
        _menuGroup([
          _menu(
            Icons.print_outlined,
            'Printer Saya',
            'Kelola daftar printer',
            () => _snack(
              'Daftar printer akan tersedia pada pembaruan berikutnya.',
            ),
          ),
          _menu(
            Icons.favorite_border_rounded,
            'Produk Favorit',
            '${globalFavorites.length} produk tersimpan',
            () => _push(const FavoritPage(), refresh: true),
            badge: globalFavorites.length,
          ),
          _menu(
            Icons.receipt_long_outlined,
            'Riwayat Pesanan',
            'Lihat transaksi sebelumnya',
            () => _push(const RiwayatPage()),
          ),
          _menu(
            Icons.shopping_bag_outlined,
            'Keranjang',
            'Lanjutkan belanja',
            () => _push(const KeranjangPage(), refresh: true),
            badge: globalCartItems.length,
          ),
          _menu(
            Icons.location_on_outlined,
            'Alamat Saya',
            '${globalAddresses.length} alamat tersimpan',
            () => _push(const AddressListPage(), refresh: true),
          ),
        ]),
        const SizedBox(height: 22),
        _sectionTitle('Bantuan & Pengaturan'),
        _menuGroup([
          _switchTile(),
          _menu(
            Icons.help_outline_rounded,
            'Pusat Bantuan',
            'Pertanyaan dan dukungan',
            () => _snack('Pusat bantuan lokal.'),
          ),
          _menu(
            Icons.settings_outlined,
            'Pengaturan Akun',
            'Preferensi aplikasi',
            () => _snack('Pengaturan akun.'),
          ),
          _menu(
            Icons.admin_panel_settings_outlined,
            'Panel Admin',
            'Masuk ke pengelolaan toko',
            () => _push(const AdminWelcomePage()),
          ),
        ]),
        const SizedBox(height: 24),
        _buildAuthButton(),
        if (isLoggedIn) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: _deleteAccount,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: TintaColors.red,
                size: 18,
              ),
              label: const Text(
                'Hapus Akun',
                style: TextStyle(
                  color: TintaColors.red,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'TintaKu  |  Versi 1.0.0',
            style: TextStyle(fontSize: 10, color: TintaColors.muted),
          ),
        ),
      ],
    ),
  );

  // ---------- Header ----------

  Widget _buildHeader() {
    final hasPhoto = loggedInProfileImage != null;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [TintaColors.navy, TintaColors.royal],
                  ),
                ),
              ),
            ),
            Positioned(
              top: -40,
              right: -30,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(18),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Avatar
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(90),
                        ),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          backgroundImage: hasPhoto
                              ? MemoryImage(loggedInProfileImage!)
                              : null,
                          child: hasPhoto
                              ? null
                              : const Icon(
                                  Icons.person_rounded,
                                  size: 44,
                                  color: TintaColors.blue,
                                ),
                        ),
                      ),
                      if (isLoggedIn)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () =>
                                _push(const EditProfilePage(), refresh: true),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x33000000),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.photo_camera_outlined,
                                size: 15,
                                color: TintaColors.blue,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isLoggedIn ? loggedInName : 'Pelanggan TintaKu',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (isLoggedIn) ...[
                    _headerChip(Icons.mail_outline_rounded, loggedInEmail),
                    if (loggedInPhone.toString().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _headerChip(
                        Icons.phone_outlined,
                        loggedInPhone.toString(),
                      ),
                    ],
                  ] else
                    const Text(
                      'Login untuk mengelola akun',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  const SizedBox(height: 16),
                  if (isLoggedIn) ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _push(const EditProfilePage(), refresh: true),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text(
                          'Edit Profil',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withAlpha(130)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildStats(),
                  ] else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _push(const LoginPage()),
                        icon: const Icon(Icons.login_rounded, size: 18),
                        label: const Text(
                          'Login / Daftar',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: TintaColors.blue,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerChip(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withAlpha(30),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.white70),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ],
    ),
  );

  Widget _buildStats() => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withAlpha(28),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        _stat(
          Icons.favorite_border_rounded,
          '${globalFavorites.length}',
          'Favorit',
          () => _push(const FavoritPage(), refresh: true),
        ),
        _statDivider(),
        _stat(
          Icons.shopping_bag_outlined,
          '${globalCartItems.length}',
          'Keranjang',
          () => _push(const KeranjangPage(), refresh: true),
        ),
        _statDivider(),
        _stat(
          Icons.location_on_outlined,
          '${globalAddresses.length}',
          'Alamat',
          () => _push(const AddressListPage(), refresh: true),
        ),
      ],
    ),
  );

  Widget _stat(IconData icon, String value, String label, VoidCallback onTap) =>
      Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Column(
            children: [
              Icon(icon, color: Colors.white70, size: 18),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              ),
            ],
          ),
        ),
      );

  Widget _statDivider() =>
      Container(width: 1, height: 36, color: Colors.white.withAlpha(40));

  // ---------- Order shortcuts ----------

  Widget _buildOrderShortcuts() => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: _cardShadow,
    ),
    child: Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pesanan Saya',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  color: TintaColors.ink,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _push(const RiwayatPage()),
              child: const Row(
                children: [
                  Text(
                    'Lihat semua',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: TintaColors.blue,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: TintaColors.blue,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _shortcut(Icons.account_balance_wallet_outlined, 'Dibayar'),
            _shortcut(Icons.hourglass_top_rounded, 'Diproses'),
            _shortcut(Icons.local_shipping_outlined, 'Dikirim'),
            _shortcut(Icons.check_circle_outline_rounded, 'Selesai'),
          ],
        ),
      ],
    ),
  );

  Widget _shortcut(IconData icon, String label) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _push(const RiwayatPage()),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: TintaColors.pale,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: TintaColors.blue, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: TintaColors.ink,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // ---------- Menu building blocks ----------

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 10),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w900,
        fontSize: 13,
        color: TintaColors.ink,
      ),
    ),
  );

  Widget _menuGroup(List<Widget> children) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i != children.length - 1) rows.add(_divider());
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: _cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: Colors.transparent,
          child: Column(children: rows),
        ),
      ),
    );
  }

  Widget _iconTile(IconData icon) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: TintaColors.pale,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Icon(icon, color: TintaColors.blue, size: 20),
  );

  Widget _menu(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback action, {
    int badge = 0,
  }) => ListTile(
    onTap: action,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    leading: _iconTile(icon),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(fontSize: 10, color: TintaColors.muted),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (badge > 0)
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: TintaColors.blue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$badge',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        const Icon(Icons.chevron_right_rounded, color: TintaColors.muted),
      ],
    ),
  );

  Widget _switchTile() => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    leading: _iconTile(Icons.notifications_none_rounded),
    title: const Text(
      'Notifikasi',
      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
    ),
    subtitle: Text(
      _notifEnabled ? 'Aktif' : 'Nonaktif',
      style: const TextStyle(fontSize: 10, color: TintaColors.muted),
    ),
    trailing: Switch(
      value: _notifEnabled,
      activeColor: TintaColors.blue,
      onChanged: (v) => setState(() => _notifEnabled = v),
    ),
    onTap: () => setState(() => _notifEnabled = !_notifEnabled),
  );

  Widget _divider() => const Divider(
    height: 1,
    indent: 70,
    endIndent: 16,
    color: TintaColors.line,
  );

  // ---------- Auth button ----------

  Widget _buildAuthButton() {
    final loggedIn = isLoggedIn;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: loggedIn
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x332563EB),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: loggedIn
            ? OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: TintaColors.ink,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: TintaColors.line),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              )
            : ElevatedButton.icon(
                onPressed: () => _push(const LoginPage()),
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text(
                  'Masuk ke Akun',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: TintaColors.blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
      ),
    );
  }
}
