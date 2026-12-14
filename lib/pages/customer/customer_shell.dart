import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../providers/auth_provider.dart';
import '../../services/order_service.dart';
import '../../services/supabase_service.dart';
import '../beranda/beranda_page.dart';
import 'order_history_page.dart';
import '../profile/profile_page.dart';
import '../produk/produk_page.dart';
import '../keranjang/keranjang_page.dart';
import '../customer/customer_login_page.dart';

class CustomerShell extends StatefulWidget {
  final OrderService? orderService;
  final SupabaseService? productService;

  const CustomerShell({
    super.key,
    this.orderService,
    this.productService,
  });

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  late int _currentIndex = 0;

  late final List<Widget> _pages = [
    BerandaPage(productService: widget.productService),
    const KeranjangPage(),
    const ProdukPage(),
    OrderHistoryPage(
      orderService: widget.orderService,
      onContinueShopping: _showHome,
    ),
    const ProfilePage(),
  ];

  void _showHome() {
    setState(() => _currentIndex = 0);
  }

  void _onTabSelected(int index) {
    final authProvider = context.read<AuthProvider>();
    
    // Proteksi tabs yang butuh login (Keranjang=1, Pesanan=3, Profil=4)
    if ((index == 1 || index == 3 || index == 4) && !authProvider.isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CustomerLoginPage()),
      );
      return;
    }
    
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _currentIndex,
        onTabSelected: _onTabSelected,
        cartCount: 0, // TODO: integrate with cart provider
      ),
    );
  }
}