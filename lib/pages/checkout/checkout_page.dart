// Mengatur alamat, pengiriman, dan ringkasan sebelum pesanan dibuat.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/tintaku_ui.dart';
import '../../providers/auth_provider.dart';
import '../../models/address_store.dart';
import '../../models/saved_address.dart';
import '../../services/address_service.dart';
import '../address/address_list_page.dart';
import '../payment/payment_page.dart';
import '../login/login_page.dart';
import '../keranjang/keranjang_page.dart';
import '../../services/order_service.dart';

class CheckoutPage extends StatefulWidget {
  final AddressRepository? addressRepository;

  const CheckoutPage({super.key, this.addressRepository});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _Courier {
  final String name, eta;
  final int price;
  final IconData icon;
  final String? badge;
  const _Courier(this.name, this.eta, this.price, this.icon, {this.badge});
}

class _CheckoutPageState extends State<CheckoutPage> {
  late final AddressRepository _addressRepository =
      widget.addressRepository ?? SupabaseAddressRepository();
  SavedAddress? _selectedAddress;
  bool _isAddressLoading = true;
  String? _addressError;

  static const _couriers = <_Courier>[
    _Courier(
      'JNE Reguler',
      'Estimasi 2–3 hari',
      15000,
      Icons.local_shipping_outlined,
    ),
    _Courier(
      'J&T Express',
      'Estimasi 1–2 hari',
      15000,
      Icons.delivery_dining_outlined,
      badge: 'Populer',
    ),
    _Courier(
      'Instant (Same Day)',
      'Tiba hari ini',
      35000,
      Icons.bolt_rounded,
      badge: 'Tercepat',
    ),
  ];

  static const _vouchers = <String, String>{};

  String courier = 'JNE Reguler';
  String? appliedVoucher;
  bool _protection = false;
  static const int _protectionFee = 2500;

  final voucherController = TextEditingController();
  final noteController = TextEditingController();

  List<Map<String, dynamic>> get items => globalCheckoutItems;
  _Courier get _courier => _couriers.firstWhere((c) => c.name == courier);
  int get shipping => _courier.price;
  int get subtotal =>
      items.fold(0, (s, e) => s + (e['harga'] as int) * (e['jumlah'] as int));
  int get totalQty => items.fold(0, (s, e) => s + (e['jumlah'] as int));
  int get discount => 0;

  int get protectionFee => _protection ? _protectionFee : 0;
  int get total => subtotal + shipping + protectionFee - discount;

  SavedAddress? get address => _selectedAddress;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  // ---------- styling helpers ----------
  static List<BoxShadow> get _shadow => [
    BoxShadow(
      color: TintaColors.blue.withValues(alpha: .08),
      blurRadius: 22,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: .04),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  static const _green = Color(0xFF16A34A);

  @override
  void dispose() {
    voucherController.dispose();
    noteController.dispose();
    super.dispose();
  }

  // ---------- actions ----------
  Future<void> _loadAddresses() async {
    setState(() {
      _isAddressLoading = true;
      _addressError = null;
    });
    try {
      final addresses = await _addressRepository.getAddresses();
      if (!mounted) return;
      SavedAddress? selected;
      SavedAddress? defaultAddress;
      for (final savedAddress in addresses) {
        if (savedAddress.id == _selectedAddress?.id) {
          selected = savedAddress;
        }
        if (savedAddress.isDefault) defaultAddress = savedAddress;
      }
      setState(() {
        _selectedAddress = selected ?? defaultAddress;
        _addressError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _addressError = error.toString());
    } finally {
      if (mounted) setState(() => _isAddressLoading = false);
    }
  }

  Future<void> _selectAddress() async {
    final selected = await Navigator.push<SavedAddress>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddressListPage(selectMode: true, repository: _addressRepository),
      ),
    );
    if (selected != null && mounted) {
      setState(() => _selectedAddress = selected);
    }
  }

  Future<void> _addAddress() => _selectAddress();

  Future<void> _chooseAddress() => _selectAddress();

  void _toast(String msg, {bool ok = true}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          backgroundColor: ok ? _green : Colors.redAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              Icon(
                ok ? Icons.check_circle_rounded : Icons.error_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  msg,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
  }

  void _applyVoucher([String? preset]) {
    final code = (preset ?? voucherController.text).trim().toUpperCase();
    if (_vouchers.containsKey(code)) {
      HapticFeedback.mediumImpact();
      setState(() => appliedVoucher = code);
      voucherController.clear();
      FocusScope.of(context).unfocus();
      _toast('Voucher $code berhasil digunakan.');
    } else {
      HapticFeedback.heavyImpact();
      _toast('Voucher tidak tersedia.', ok: false);
    }
  }

  // ---------- build ----------
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    if (!authProvider.isLoggedIn) return _loginRequired();

    final sections = <Widget>[
      _stepper(),
      _section(
        Icons.location_on_rounded,
        'Alamat Pengiriman',
        action: address == null ? 'Tambah' : 'Ubah',
        onAction: address == null ? _addAddress : _chooseAddress,
        child: _addressCard(),
      ),
      _section(
        Icons.shopping_bag_rounded,
        'Produk yang Dibeli',
        trailing: '$totalQty item',
        child: _productCard(),
      ),
      _section(
        Icons.local_shipping_rounded,
        'Metode Pengiriman',
        child: _courierCard(),
      ),
      _section(
        Icons.confirmation_number_rounded,
        'Voucher & Promo',
        child: _voucherCard(),
      ),
      _section(
        Icons.edit_note_rounded,
        'Catatan untuk Penjual',
        trailing: 'Opsional',
        child: _noteCard(),
      ),
      _section(
        Icons.verified_user_rounded,
        'Layanan Tambahan',
        child: _protectionCard(),
      ),
      _section(
        Icons.receipt_long_rounded,
        'Ringkasan Belanja',
        child: _summaryCard(),
      ),
      _trustRow(),
    ];

    return TintaPage(
      title: 'Checkout',
      subtitle: 'Periksa pesanan sebelum pembayaran',
      floatingActionButton: null,
      bottomNavigationBar: _bottomBar(),
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 130),
        itemCount: sections.length,
        itemBuilder: (_, i) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 350 + i * 70),
          curve: Curves.easeOutCubic,
          builder: (_, v, w) => Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, 18 * (1 - v)),
              child: w,
            ),
          ),
          child: sections[i],
        ),
      ),
    );
  }

  Widget _loginRequired() => Scaffold(
    backgroundColor: TintaColors.canvas,
    body: Stack(
      children: [
        Positioned(
          top: -105,
          right: -90,
          child: _decorativeCircle(
            250,
            TintaColors.blue.withValues(alpha: .055),
          ),
        ),
        Positioned(
          bottom: -120,
          left: -95,
          child: _decorativeCircle(
            280,
            TintaColors.royal.withValues(alpha: .06),
          ),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48)
                      .clamp(0.0, constraints.maxHeight)
                      .toDouble(),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: TintaColors.line),
                        boxShadow: _shadow,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(27),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 166,
                              width: double.infinity,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          TintaColors.navy,
                                          TintaColors.blue,
                                          TintaColors.royal,
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: -52,
                                    right: -20,
                                    child: _decorativeCircle(
                                      140,
                                      Colors.white.withValues(alpha: .07),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: -90,
                                    left: -25,
                                    child: _decorativeCircle(
                                      150,
                                      Colors.white.withValues(alpha: .055),
                                    ),
                                  ),
                                  Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 70,
                                          height: 70,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              23,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: .14,
                                                ),
                                                blurRadius: 18,
                                                offset: const Offset(0, 7),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.lock_outline_rounded,
                                            color: TintaColors.blue,
                                            size: 32,
                                          ),
                                        ),
                                        const SizedBox(height: 11),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: .13,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha: .22,
                                              ),
                                            ),
                                          ),
                                          child: const Text(
                                            'AKUN DIPERLUKAN',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              letterSpacing: 1,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                25,
                                24,
                                22,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Center(
                                    child: Text(
                                      'Masuk untuk Checkout',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: TintaColors.ink,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -.3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  const Text(
                                    'Masuk terlebih dahulu agar pesanan dan pembayaranmu dapat diproses.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: TintaColors.muted,
                                      fontSize: 12,
                                      height: 1.55,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  SizedBox(
                                    width: double.infinity,
                                    child: TintaButton(
                                      label: 'Masuk ke akun',
                                      icon: Icons.arrow_forward_rounded,
                                      onPressed: () =>
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const LoginPage(),
                                            ),
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 13),
                                  const Center(
                                    child: Text(
                                      'Silakan masuk atau daftar untuk melanjutkan.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: TintaColors.muted,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _decorativeCircle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  // ---------- generic pieces ----------
  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: _shadow,
    ),
    child: child,
  );

  Widget _section(
    IconData icon,
    String title, {
    required Widget child,
    String? action,
    VoidCallback? onAction,
    String? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10, left: 2),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: TintaColors.blue.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 16, color: TintaColors.blue),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: TintaColors.ink,
                    ),
                  ),
                ),
                if (trailing != null)
                  Text(
                    trailing,
                    style: const TextStyle(
                      fontSize: 11,
                      color: TintaColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (action != null)
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onAction,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: TintaColors.blue.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        action,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: TintaColors.blue,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }

  // ---------- stepper ----------
  Widget _stepper() => _card(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepItem(number: '1', title: 'Keranjang', done: true),
        _stepLine(true),
        const _StepItem(
          number: '2',
          title: 'Checkout',
          done: true,
          active: true,
        ),
        _stepLine(false),
        const _StepItem(number: '3', title: 'Bayar'),
      ],
    ),
  );

  Widget _stepLine(bool done) => Expanded(
    child: Padding(
      padding: const EdgeInsets.only(top: 14, left: 6, right: 6),
      child: Container(
        height: 3,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          gradient: done
              ? LinearGradient(
                  colors: [
                    TintaColors.blue,
                    TintaColors.blue.withValues(alpha: .75),
                  ],
                )
              : null,
          color: done ? null : TintaColors.line,
        ),
      ),
    ),
  );

  // ---------- address ----------
  Widget _addressCard() {
    if (_isAddressLoading) {
      return _card(
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (_addressError != null) {
      return _card(
        child: Column(
          children: [
            Text(
              'Gagal memuat alamat: $_addressError',
              style: const TextStyle(color: TintaColors.red, fontSize: 11),
            ),
            TextButton.icon(
              onPressed: _loadAddresses,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    final savedAddress = address;
    if (savedAddress == null) {
      return InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _addAddress,
        child: _card(
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: TintaColors.blue.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.add_location_alt_outlined,
                  color: TintaColors.blue,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tambahkan alamat pengiriman',
                      style: TextStyle(
                        color: TintaColors.blue,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Diperlukan untuk melanjutkan pembayaran',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: TintaColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: TintaColors.blue),
            ],
          ),
        ),
      );
    }

    final a = savedAddress.toFormValues();
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: _shadow,
        color: Colors.white,
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    TintaColors.blue,
                    TintaColors.blue.withValues(alpha: .4),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: TintaColors.blue.withValues(alpha: .1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: TintaColors.blue,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  a['nama'] ?? '',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _green.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Dipilih',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: _green,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            a['phone'] ?? '',
                            style: const TextStyle(
                              color: TintaColors.muted,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            formatFullAddress(a),
                            style: const TextStyle(
                              fontSize: 11.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- products ----------
  Widget _productCard() {
    if (items.isEmpty) {
      return _card(
        child: const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text(
              'Belum ada produk dipilih',
              style: TextStyle(color: TintaColors.muted, fontSize: 12),
            ),
          ),
        ),
      );
    }
    return _card(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: TintaColors.line.withValues(alpha: .8)),
            _productRow(items[i]),
          ],
        ],
      ),
    );
  }

  Widget _productRow(Map<String, dynamic> e) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Container(
          width: 60,
          height: 64,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: TintaColors.canvas,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: TintaColors.line.withValues(alpha: .7)),
          ),
          child: Image.asset(
            e['gambar'],
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(Icons.inventory_2_outlined),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                e['nama'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: TintaColors.canvas,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'x${e['jumlah']}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: TintaColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    tintaRupiah(e['harga'] as int),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: TintaColors.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          tintaRupiah((e['harga'] as int) * (e['jumlah'] as int)),
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: TintaColors.ink,
          ),
        ),
      ],
    ),
  );

  // ---------- courier ----------
  Widget _courierCard() =>
      Column(children: [for (final c in _couriers) _courierTile(c)]);

  Widget _courierTile(_Courier c) {
    final sel = courier == c.name;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => courier = c.name);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: sel ? TintaColors.blue.withValues(alpha: .05) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: sel ? TintaColors.blue : TintaColors.line,
            width: sel ? 1.6 : 1,
          ),
          boxShadow: sel
              ? _shadow
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: sel
                    ? TintaColors.blue
                    : TintaColors.blue.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                c.icon,
                color: sel ? Colors.white : TintaColors.blue,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          c.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      if (c.badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            c.badge!,
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    c.eta,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: TintaColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tintaRupiah(c.price),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    color: sel ? TintaColors.blue : TintaColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: sel ? TintaColors.blue : Colors.transparent,
                    border: Border.all(
                      color: sel ? TintaColors.blue : TintaColors.line,
                      width: 1.6,
                    ),
                  ),
                  child: sel
                      ? const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------- voucher ----------
  Widget _voucherCard() {
    if (appliedVoucher != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _green.withValues(alpha: .12),
              _green.withValues(alpha: .04),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _green.withValues(alpha: .4)),
          boxShadow: [
            BoxShadow(
              color: _green.withValues(alpha: .1),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: _green,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appliedVoucher!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hemat ${tintaRupiah(discount)} • ${_vouchers[appliedVoucher]}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: _green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => setState(() => appliedVoucher = null),
              child: const Text(
                'Hapus',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: voucherController,
                  textCapitalization: TextCapitalization.characters,
                  onSubmitted: (_) => _applyVoucher(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Masukkan kode voucher',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: TintaColors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: const Icon(
                      Icons.confirmation_number_outlined,
                      color: TintaColors.blue,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: TintaColors.canvas,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TintaButton(
                label: 'Gunakan',
                compact: true,
                onPressed: _applyVoucher,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Voucher tersedia',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: TintaColors.muted,
            ),
          ),
          const SizedBox(height: 8),
          if (_vouchers.isEmpty)
            const Text(
              'Belum ada voucher tersedia.',
              style: TextStyle(fontSize: 10.5, color: TintaColors.muted),
            )
          else
            for (final e in _vouchers.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _applyVoucher(e.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: TintaColors.blue.withValues(alpha: .3),
                      ),
                      color: TintaColors.blue.withValues(alpha: .04),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_offer_rounded,
                          size: 18,
                          color: TintaColors.blue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                e.value,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: TintaColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Pakai',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: TintaColors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  // ---------- note ----------
  Widget _noteCard() => _card(
    padding: const EdgeInsets.all(12),
    child: TextField(
      controller: noteController,
      maxLines: 3,
      maxLength: 120,
      style: const TextStyle(fontSize: 12.5),
      decoration: InputDecoration(
        hintText: 'Contoh: tolong dikemas rapi / bungkus kado',
        hintStyle: const TextStyle(fontSize: 12, color: TintaColors.muted),
        filled: true,
        fillColor: TintaColors.canvas,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );

  // ---------- extra service ----------
  Widget _protectionCard() => GestureDetector(
    onTap: () => setState(() => _protection = !_protection),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _protection
            ? TintaColors.blue.withValues(alpha: .05)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _protection ? TintaColors.blue : Colors.transparent,
          width: 1.4,
        ),
        boxShadow: _shadow,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: TintaColors.blue.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.shield_outlined, color: TintaColors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Proteksi Pengiriman',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ganti rugi jika paket rusak / hilang • ${tintaRupiah(_protectionFee)}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: TintaColors.muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: _protection,
            activeThumbColor: TintaColors.blue,
            onChanged: (v) => setState(() => _protection = v),
          ),
        ],
      ),
    ),
  );

  // ---------- summary ----------
  Widget _summaryCard() => _card(
    child: Column(
      children: [
        _summary('Total Produk ($totalQty item)', tintaRupiah(subtotal)),
        _summary('Ongkos Kirim', tintaRupiah(shipping)),
        if (_protection)
          _summary('Proteksi Pengiriman', tintaRupiah(protectionFee)),
        _summary(
          'Diskon',
          discount == 0 ? '-' : '-${tintaRupiah(discount)}',
          color: discount == 0 ? null : _green,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Divider(
            height: 1,
            color: TintaColors.line.withValues(alpha: .9),
          ),
        ),
        _summary('Total Pembayaran', tintaRupiah(total), bold: true),
        if (discount > 0) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.savings_outlined, size: 16, color: _green),
                const SizedBox(width: 8),
                Text(
                  'Kamu hemat ${tintaRupiah(discount)} di pesanan ini!',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );

  Widget _summary(
    String label,
    String value, {
    bool bold = false,
    Color? color,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 13 : 12,
              color: bold ? TintaColors.ink : TintaColors.muted,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 12,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
            color: color ?? (bold ? TintaColors.blue : TintaColors.ink),
          ),
        ),
      ],
    ),
  );

  // ---------- trust badges ----------
  Widget _trustRow() => Padding(
    padding: const EdgeInsets.only(top: 22),
    child: Row(
      children: const [
        Expanded(
          child: _TrustItem(
            icon: Icons.lock_outline_rounded,
            label: 'Pembayaran\nAman',
          ),
        ),
        Expanded(
          child: _TrustItem(
            icon: Icons.verified_outlined,
            label: 'Produk\nOriginal',
          ),
        ),
        Expanded(
          child: _TrustItem(
            icon: Icons.support_agent_rounded,
            label: 'Bantuan\n24/7',
          ),
        ),
      ],
    ),
  );

  // ---------- bottom bar ----------
  Widget _bottomBar() {
    final canPay =
        items.isNotEmpty &&
        address != null &&
        !_isAddressLoading &&
        _addressError == null;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .09),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (address == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: Colors.orange.shade800,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _addressError == null
                            ? 'Tambahkan alamat pengiriman terlebih dahulu'
                            : 'Alamat belum berhasil dimuat',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: TintaColors.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (c, a) =>
                              FadeTransition(opacity: a, child: c),
                          child: Text(
                            tintaRupiah(total),
                            key: ValueKey(total),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: TintaColors.blue,
                              fontSize: 19,
                            ),
                          ),
                        ),
                        if (discount > 0)
                          Text(
                            'Hemat ${tintaRupiah(discount)}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: _green,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TintaButton(
                      label: 'Lanjut Bayar',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: !canPay
                          ? null
                          : () async {
                              // Buat pesanan ke database sebelum pembayaran
                              try {
                                final orderService = OrderService();
                                final shippingAddressStr = address != null
                                    ? formatFullAddress(address!.toFormValues())
                                    : 'Alamat default';

                                final orderItemsData = items.map((e) {
                                  return {
                                    'product_id':
                                        e['product_id'] ??
                                        e['id'] ??
                                        e['productId'],
                                    'product_name': e['nama'],
                                    'quantity': e['jumlah'] ?? 1,
                                    'unit_price': e['harga'] ?? 0,
                                  };
                                }).toList();

                                final orderId = await orderService.createOrder(
                                  totalAmount: total,
                                  shippingAddress: shippingAddressStr,
                                  paymentMethod: 'Midtrans / Transfer',
                                  items: orderItemsData,
                                );

                                if (!mounted) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PaymentPage(
                                      orderId: orderId,
                                      orderItems: items,
                                      totalAmount: total,
                                      kurir: courier,
                                      ongkir: shipping,
                                      diskon: discount,
                                      deliveryAddress: address?.toFormValues(),
                                    ),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Gagal membuat pesanan: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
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
}

class _StepItem extends StatelessWidget {
  final String number, title;
  final bool done, active;
  const _StepItem({
    required this.number,
    required this.title,
    this.done = false,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? TintaColors.blue : TintaColors.line,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: TintaColors.blue.withValues(alpha: .35),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: done && !active
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
            : Text(
                number,
                style: TextStyle(
                  color: done ? Colors.white : TintaColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
      const SizedBox(height: 6),
      Text(
        title,
        style: TextStyle(
          fontSize: 10,
          color: done ? TintaColors.blue : TintaColors.muted,
          fontWeight: active ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    ],
  );
}

class _TrustItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TrustItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: TintaColors.blue.withValues(alpha: .1),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(icon, color: TintaColors.blue, size: 21),
      ),
      const SizedBox(height: 8),
      Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 10,
          color: TintaColors.muted,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
      ),
    ],
  );
}
