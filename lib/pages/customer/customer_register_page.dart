// Halaman registrasi untuk customer baru dengan email, password, nama, dan alamat
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/customer_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';

class CustomerRegisterPage extends StatefulWidget {
  const CustomerRegisterPage({super.key});

  @override
  State<CustomerRegisterPage> createState() => _CustomerRegisterPageState();
}

class _CustomerRegisterPageState extends State<CustomerRegisterPage> {
  // Controller untuk input form
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final namaController = TextEditingController();
  final alamatController = TextEditingController();
  final noTelpController = TextEditingController();

  // State untuk loading dan visibility password
  bool isLoading = false;
  bool showPassword = false;
  bool showConfirmPassword = false;

  // Instance service untuk registrasi customer
  final _customerService = CustomerService();

  @override
  void dispose() {
    // Bersihkan controller saat widget dihapus
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    namaController.dispose();
    alamatController.dispose();
    noTelpController.dispose();
    super.dispose();
  }

  // Fungsi untuk validasi form sebelum register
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
    if (passwordController.text.length < 6) {
      return "Password minimal 6 karakter";
    }
    if (passwordController.text != confirmPasswordController.text) {
      return "Password tidak cocok";
    }
    if (namaController.text.isEmpty) {
      return "Nama tidak boleh kosong";
    }
    if (alamatController.text.isEmpty) {
      return "Alamat tidak boleh kosong";
    }
    if (noTelpController.text.isEmpty) {
      return "Nomor telepon tidak boleh kosong";
    }
    return null;
  }

  // Fungsi untuk proses registrasi customer
  Future<void> _register() async {
    // Validasi form terlebih dahulu
    final validationError = validateForm();
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // Gunakan AuthProvider untuk register via Supabase Auth
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.register(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Registrasi gagal: ${authProvider.errorMessage}")),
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

      // Simpan data user ke tabel 'users' dengan role 'customer'
      await _customerService.createUserRecord(
        authId: userId,
        email: emailController.text.trim(),
        nama: namaController.text.trim(),
        alamat: alamatController.text.trim(),
        noTelp: noTelpController.text.trim(),
        role: 'customer',
      );

      // Fetch data user dari Supabase
      if (!mounted) return;
      final navCtx = context;
      // ignore: use_build_context_synchronously
      final customerProvider = navCtx.read<CustomerProvider>();
      await customerProvider.fetchCustomer(userId);

      // Tampilkan pesan sukses dan redirect
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(navCtx).showSnackBar(
        const SnackBar(content: Text("Registrasi berhasil! Login berhasil.")),
      );

      if (!mounted) return;
      // ignore: use_build_context_synchronously
      Navigator.of(navCtx).pushReplacementNamed('/beranda');
    } catch (e) {
      // Tampilkan pesan error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun Customer'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Buat Akun Baru',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Daftarkan akun untuk melakukan pemesanan dan memantau status pesanan',
              style: TextStyle(fontSize: 13, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // Email TextField
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Masukkan email Anda',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Password TextField
            TextField(
              controller: passwordController,
              obscureText: !showPassword,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Masukkan password minimal 6 karakter',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(showPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => showPassword = !showPassword),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Confirm Password TextField
            TextField(
              controller: confirmPasswordController,
              obscureText: !showConfirmPassword,
              decoration: InputDecoration(
                labelText: 'Konfirmasi Password',
                hintText: 'Masukkan ulang password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(showConfirmPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => showConfirmPassword = !showConfirmPassword),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nama TextField
            TextField(
              controller: namaController,
              decoration: InputDecoration(
                labelText: 'Nama Lengkap',
                hintText: 'Masukkan nama Anda',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nomor Telepon TextField
            TextField(
              controller: noTelpController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Nomor Telepon',
                hintText: 'Masukkan nomor telepon (WA aktif)',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Alamat TextField
            TextField(
              controller: alamatController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Alamat',
                hintText: 'Masukkan alamat lengkap Anda',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Register
            ElevatedButton(
              onPressed: isLoading ? null : _register,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Daftar', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 16),

            // Tombol kembali ke login
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Sudah punya akun? Login di sini'),
            ),
          ],
        ),
      ),
    );
  }
}
