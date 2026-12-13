// Halaman login pengguna
import 'package:flutter/material.dart';
import '../customer/customer_login_page.dart';

// Halaman login diarahkan ke CustomerLoginPage
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomerLoginPage();
  }
}
