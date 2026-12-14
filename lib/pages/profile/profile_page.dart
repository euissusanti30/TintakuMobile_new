// Halaman profil customer dengan info akun, edit alamat, ubah password, dan logout.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/tintaku_ui.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../welcome/welcome_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Controller untuk form edit
  late TextEditingController _namaController;
  late TextEditingController _alamatController;
  late TextEditingController _noTelpController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _alamatController = TextEditingController();
    _noTelpController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _noTelpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Fungsi untuk tampilkan snackbar
  void _showSnackBar(String message, {Color bgColor = Colors.black87}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // Dialog edit profil lengkap (nama, alamat, no telp)
  void _showEditProfileDialog() {
    final customerProvider = context.read<CustomerProvider>();
    final customer = customerProvider.customer;

    if (customer == null) return;

    _namaController.text = customer.nama;
    _alamatController.text = customer.alamat ?? '';
    _noTelpController.text = customer.noTelp ?? '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profil'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _noTelpController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor Telepon',
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _alamatController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                  prefixIcon: Icon(Icons.location_on),
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_namaController.text.trim().isEmpty) {
                _showSnackBar('Nama tidak boleh kosong', bgColor: Colors.red);
                return;
              }

              final success = await customerProvider.updateProfile(
                nama: _namaController.text.trim(),
                alamat: _alamatController.text.trim(),
                noTelp: _noTelpController.text.trim(),
              );

              if (success) {
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                _showSnackBar(
                  'Profil berhasil diperbarui',
                  bgColor: Colors.green,
                );
              } else {
                _showSnackBar(
                  'Gagal update profil: ${customerProvider.errorMessage}',
                  bgColor: Colors.red,
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // Dialog edit alamat
  // Dialog ubah password
  void _showChangePasswordDialog() {
    _passwordController.clear();
    _confirmPasswordController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Password'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password Baru',
                  hintText: 'Minimal 6 karakter',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password',
                  hintText: 'Ulangi password baru',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final pwd = _passwordController.text;
              final confirmPwd = _confirmPasswordController.text;

              // Validasi
              if (pwd.isEmpty || confirmPwd.isEmpty) {
                _showSnackBar(
                  'Password tidak boleh kosong',
                  bgColor: Colors.red,
                );
                return;
              }
              if (pwd.length < 6) {
                _showSnackBar(
                  'Password minimal 6 karakter',
                  bgColor: Colors.red,
                );
                return;
              }
              if (pwd != confirmPwd) {
                _showSnackBar('Password tidak cocok', bgColor: Colors.red);
                return;
              }

              // Update password via AuthProvider
              final authProvider = context.read<AuthProvider>();
              final success = await authProvider.updatePassword(pwd);

              if (success) {
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                _showSnackBar(
                  'Password berhasil diubah',
                  bgColor: Colors.green,
                );
              } else {
                _showSnackBar(
                  'Gagal ubah password: ${authProvider.errorMessage}',
                  bgColor: Colors.red,
                );
              }
            },
            child: const Text('Ubah'),
          ),
        ],
      ),
    );
  }

  // Dialog konfirmasi logout
  void _showLogoutConfirmDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final authProvider = context.read<AuthProvider>();
              final customerProvider = context.read<CustomerProvider>();

              // Logout
              await authProvider.logout();
              customerProvider.clearCustomer();

              if (!ctx.mounted) return;
              Navigator.pop(ctx);

              // Redirect ke WelcomePage
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const WelcomePage()),
                (route) => false,
              );
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _profileInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    final displayValue = value.trim().isEmpty ? 'Belum diisi' : value.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: TintaColors.pale,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: TintaColors.blue, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: TintaColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  style: const TextStyle(
                    color: TintaColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool destructive = false,
  }) {
    final color = destructive ? TintaColors.red : TintaColors.blue;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TintaColors.line),
        boxShadow: [
          BoxShadow(
            color: TintaColors.navy.withValues(alpha: .035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: destructive ? color : TintaColors.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: TintaColors.muted,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: destructive ? color : TintaColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final customerProvider = context.watch<CustomerProvider>();

    if (!authProvider.isLoggedIn) {
      return TintaPage(
        title: 'Profil',
        subtitle: 'Masuk untuk mengelola akunmu',
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: TintaCard(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [TintaColors.navy, TintaColors.royal],
                      ),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Profilmu menunggu',
                    style: TextStyle(
                      color: TintaColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Masuk untuk melihat informasi akun dan mengelola pengaturan profil.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: TintaColors.muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TintaButton(
                    label: 'Masuk ke Akun',
                    icon: Icons.login_rounded,
                    onPressed: () =>
                        Navigator.pushNamed(context, '/customer-login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final customer = customerProvider.customer;
    if (customer == null) {
      return TintaPage(
        title: 'Profil',
        subtitle: 'Memuat informasi akun',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final displayName = customer.nama.trim().isEmpty
        ? 'Pelanggan'
        : customer.nama.trim();
    final initial = displayName.characters.first.toUpperCase();

    return TintaPage(
      title: 'Profil Akun',
      subtitle: 'Kelola informasi dan keamanan akunmu',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(26),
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
                    right: -38,
                    top: -50,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .07),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 76,
                    bottom: -48,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .05),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: .32),
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Text(
                              initial,
                              style: const TextStyle(
                                color: TintaColors.blue,
                                fontSize: 27,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                customer.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .16),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: .22),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      customer.isAdmin
                                          ? Icons.verified_user_rounded
                                          : Icons.person_rounded,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      customer.isAdmin
                                          ? 'Akun Admin'
                                          : 'Akun Pelanggan',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const TintaSectionTitle('Informasi Akun'),
          const SizedBox(height: 10),
          TintaCard(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
            child: Column(
              children: [
                _profileInfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Nama lengkap',
                  value: customer.nama,
                ),
                const Divider(height: 1, color: TintaColors.line),
                _profileInfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: customer.email,
                ),
                const Divider(height: 1, color: TintaColors.line),
                _profileInfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Nomor telepon',
                  value: customer.noTelp ?? '',
                ),
                const Divider(height: 1, color: TintaColors.line),
                _profileInfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Alamat',
                  value: customer.alamat ?? '',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const TintaSectionTitle('Pengaturan Akun'),
          const SizedBox(height: 10),
          _accountAction(
            icon: Icons.edit_rounded,
            title: 'Edit Profil',
            subtitle: 'Perbarui nama, nomor telepon, dan alamat',
            onTap: _showEditProfileDialog,
          ),
          _accountAction(
            icon: Icons.lock_outline_rounded,
            title: 'Ubah Kata Sandi',
            subtitle: 'Jaga keamanan akunmu',
            onTap: _showChangePasswordDialog,
          ),
          _accountAction(
            icon: Icons.logout_rounded,
            title: 'Keluar dari Akun',
            subtitle: 'Logout dari perangkat ini',
            onTap: _showLogoutConfirmDialog,
            destructive: true,
          ),
        ],
      ),
    );
  }
}
