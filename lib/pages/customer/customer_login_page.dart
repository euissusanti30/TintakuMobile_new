// Halaman login untuk customer dengan email dan password
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import 'customer_register_page.dart';
import 'customer_shell.dart';
import '../../admin/admin_pages.dart';

class CustomerLoginPage extends StatefulWidget {
  const CustomerLoginPage({super.key});

  @override
  State<CustomerLoginPage> createState() => _CustomerLoginPageState();
}

class _CustomerLoginPageState extends State<CustomerLoginPage> {
  // Controller untuk input form
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // State untuk loading dan visibility password
  bool isLoading = false;
  bool showPassword = false;

  @override
  void dispose() {
    // Bersihkan controller saat widget dihapus
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Fungsi untuk validasi form sebelum login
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
    return null;
  }

  // Fungsi untuk proses login customer
  Future<void> _login() async {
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
      // Gunakan AuthProvider untuk login via Supabase Auth
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login gagal: ${authProvider.errorMessage}")),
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

      // Fetch data customer dari Supabase tabel 'users'
      if (!mounted) return;
      final navCtx = context;
      // ignore: use_build_context_synchronously
      final customerProvider = navCtx.read<CustomerProvider>();
      final customerFetched = await customerProvider.fetchCustomer(userId);

      if (!customerFetched) {
        if (mounted) {
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(navCtx).showSnackBar(
            SnackBar(content: Text("Gagal mengambil data user: ${customerProvider.errorMessage}")),
          );
        }
        return;
      }

      // Tampilkan pesan sukses dan cek role
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(navCtx).showSnackBar(
        const SnackBar(content: Text("Login berhasil!")),
      );

      if (!mounted) return;
      // Cek apakah admin atau customer
      if (customerProvider.customer != null && customerProvider.customer!.isAdmin) {
        // ignore: use_build_context_synchronously
        Navigator.of(navCtx).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AdminShell()),
          (route) => false,
        );
      } else {
        // ignore: use_build_context_synchronously
        Navigator.of(navCtx).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const CustomerShell()),
          (route) => false,
        );
      }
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
        title: const Text('Login Customer'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            const Text(
              'Masuk ke Akun Anda',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Login untuk memantau pesanan dan status pembayaran',
              style: TextStyle(fontSize: 13, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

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
                hintText: 'Masukkan password',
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
            const SizedBox(height: 24),

            // Tombol Login
            ElevatedButton(
              onPressed: isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Login', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 16),

            // Tombol ke halaman daftar
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CustomerRegisterPage()),
                );
              },
              child: const Text('Belum punya akun? Daftar di sini'),
            ),
          ],
        ),
      ),
    );
  }
}
