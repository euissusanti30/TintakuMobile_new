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
                _showSnackBar('Profil berhasil diperbarui', bgColor: Colors.green);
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
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password',
                  hintText: 'Ulangi password baru',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                _showSnackBar('Password tidak boleh kosong', bgColor: Colors.red);
                return;
              }
              if (pwd.length < 6) {
                _showSnackBar('Password minimal 6 karakter', bgColor: Colors.red);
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
                _showSnackBar('Password berhasil diubah', bgColor: Colors.green);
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

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final customerProvider = context.watch<CustomerProvider>();

    // Jika tidak login, tampilkan halaman login
    if (!authProvider.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.login, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Silakan login terlebih dahulu'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/customer-login'),
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    final customer = customerProvider.customer;
    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Akun'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Akun Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Akun',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    // Nama
                    Row(
                      children: [
                        const Icon(Icons.person, color: TintaColors.blue),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nama',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              customer.nama,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Email
                    Row(
                      children: [
                        const Icon(Icons.email, color: TintaColors.blue),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Email',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              customer.email,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Nomor Telp
                    Row(
                      children: [
                        const Icon(Icons.phone, color: TintaColors.blue),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nomor Telepon',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              customer.noTelp ?? '-',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Alamat
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: TintaColors.blue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Alamat',
                                style: TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              Text(
                                customer.alamat ?? '-',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tombol Aksi
            const Text(
              'Pengaturan Akun',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Tombol Edit Profil (Nama, Alamat, No Telp)
            ElevatedButton.icon(
              onPressed: _showEditProfileDialog,
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profil'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: TintaColors.blue,
              ),
            ),
            const SizedBox(height: 12),

            // Tombol Ubah Password
            ElevatedButton.icon(
              onPressed: _showChangePasswordDialog,
              icon: const Icon(Icons.lock),
              label: const Text('Ubah Password'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: TintaColors.blue,
              ),
            ),
            const SizedBox(height: 12),

            // Tombol Logout
            ElevatedButton.icon(
              onPressed: _showLogoutConfirmDialog,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
