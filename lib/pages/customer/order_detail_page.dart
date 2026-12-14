// Halaman untuk melihat detail lengkap satu pesanan dengan semua item dan status
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../services/order_service.dart';
import '../../models/order_model.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  // Service untuk mengambil detail pesanan
  final _orderService = OrderService();

  // State untuk loading dan data pesanan
  bool isLoading = true;
  Order? order;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    // Ambil detail pesanan saat halaman dibuka
    _fetchOrderDetail();
  }

  // Fungsi untuk mengambil detail pesanan berdasarkan ID
  Future<void> _fetchOrderDetail() async {
    setState(() => isLoading = true);
    try {
      final fetchedOrder = await _orderService.getOrderDetail(widget.orderId);
      if (fetchedOrder == null) {
        setState(() {
          errorMessage = 'Pesanan tidak ditemukan';
          isLoading = false;
        });
        return;
      }
      setState(() {
        order = fetchedOrder;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // Fungsi untuk mendapatkan warna badge status pembayaran
  Color _getPaymentStatusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Fungsi untuk mendapatkan label status pembayaran
  String _getPaymentStatusLabel(String status) {
    switch (status) {
      case 'paid':
        return 'Dibayar';
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'failed':
        return 'Pembayaran Gagal';
      default:
        return 'Unknown';
    }
  }

  // Fungsi untuk mendapatkan warna badge status pengiriman
  Color _getOrderStatusColor(String status) {
    switch (status) {
      case 'processing':
        return Colors.blue;
      case 'shipping':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Fungsi untuk mendapatkan label status pengiriman
  String _getOrderStatusLabel(String status) {
    switch (status) {
      case 'processing':
        return 'Diproses';
      case 'shipping':
        return 'Dikirim';
      case 'delivered':
        return 'Diterima';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return 'Unknown';
    }
  }

  // Fungsi untuk format mata uang ke Rupiah
  String _formatCurrency(int amount) {
    return 'Rp ${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }

  // Fungsi untuk format tanggal
  String _formatDate(DateTime date) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: TintaColors.line),
    boxShadow: [
      BoxShadow(
        color: TintaColors.navy.withValues(alpha: .045),
        blurRadius: 18,
        offset: const Offset(0, 7),
      ),
    ],
  );

  Widget _sectionHeading(String title, IconData icon) => Row(
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: TintaColors.pale,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: TintaColors.blue, size: 18),
      ),
      const SizedBox(width: 11),
      Text(
        title,
        style: const TextStyle(
          color: TintaColors.ink,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _statusTile({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withValues(alpha: .13)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: TintaColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  Widget _buildOrderHeader(Order order) {
    final orderCode = order.id.substring(0, 8).toUpperCase();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [TintaColors.navy, TintaColors.royal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #$orderCode',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: TintaColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 12,
                          color: TintaColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(order.createdAt),
                          style: const TextStyle(
                            color: TintaColors.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: TintaColors.line),
          ),
          Row(
            children: [
              Expanded(
                child: _statusTile(
                  title: 'Status Pembayaran',
                  value: _getPaymentStatusLabel(order.paymentStatus),
                  color: _getPaymentStatusColor(order.paymentStatus),
                  icon: Icons.payment_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statusTile(
                  title: 'Status Pengiriman',
                  value: _getOrderStatusLabel(order.orderStatus),
                  color: _getOrderStatusColor(order.orderStatus),
                  icon: Icons.local_shipping_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsCard(Order order) => Container(
    padding: const EdgeInsets.all(18),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Item Pesanan', Icons.inventory_2_outlined),
        const SizedBox(height: 16),
        ...order.items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: TintaColors.ink,
                              fontSize: 13,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${item.quantity} x ${_formatCurrency(item.unitPrice)}',
                            style: const TextStyle(
                              color: TintaColors.muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 112),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _formatCurrency(item.getSubtotal()),
                          style: const TextStyle(
                            color: TintaColors.ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (index < order.items.length - 1)
                const Divider(height: 1, color: TintaColors.line),
            ],
          );
        }),
        const Padding(
          padding: EdgeInsets.only(top: 6, bottom: 14),
          child: Divider(height: 1, color: TintaColors.line),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: TintaColors.pale.withValues(alpha: .65),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(
                    color: TintaColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    _formatCurrency(order.totalAmount),
                    style: const TextStyle(
                      color: TintaColors.blue,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _shippingInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: TintaColors.pale,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: TintaColors.blue, size: 17),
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
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: TintaColors.ink,
                fontSize: 12,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildShippingCard(Order order) => Container(
    padding: const EdgeInsets.all(18),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Detail Pengiriman', Icons.local_shipping_outlined),
        const SizedBox(height: 18),
        _shippingInfoRow(
          icon: Icons.location_on_outlined,
          label: 'Alamat Pengiriman',
          value: order.shippingAddress,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Divider(height: 1, color: TintaColors.line),
        ),
        _shippingInfoRow(
          icon: Icons.credit_card_rounded,
          label: 'Metode Pembayaran',
          value: order.paymentMethod,
        ),
      ],
    ),
  );

  Widget _buildMessageState({
    required IconData icon,
    required String title,
    required String message,
    Widget? action,
    Color color = TintaColors.blue,
  }) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: _cardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .09),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 34, color: color),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: TintaColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: TintaColors.muted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              if (action != null) ...[const SizedBox(height: 20), action],
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    bool outlined = false,
  }) => SizedBox(
    height: 50,
    width: double.infinity,
    child: outlined
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: TintaColors.blue,
              side: const BorderSide(color: TintaColors.line),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          )
        : ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: TintaColors.blue,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
  );

  Widget _buildOrderContent(Order order) => LayoutBuilder(
    builder: (context, constraints) {
      final horizontalPadding = constraints.maxWidth < 380 ? 16.0 : 20.0;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          14,
          horizontalPadding,
          28,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildOrderHeader(order),
                const SizedBox(height: 16),
                _buildItemsCard(order),
                const SizedBox(height: 16),
                _buildShippingCard(order),
                if (order.paymentStatus == 'pending' ||
                    order.orderStatus == 'cancelled') ...[
                  const SizedBox(height: 20),
                  if (order.paymentStatus == 'pending')
                    _buildActionButton(
                      label: 'Lakukan Pembayaran',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fitur pembayaran akan segera hadir'),
                          ),
                        );
                      },
                    ),
                  if (order.paymentStatus == 'pending' &&
                      order.orderStatus == 'cancelled')
                    const SizedBox(height: 10),
                  if (order.orderStatus == 'cancelled')
                    _buildActionButton(
                      label: 'Buat Ulang Pesanan',
                      outlined: true,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Pesanan telah dibatalkan'),
                          ),
                        );
                      },
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TintaColors.canvas,
      appBar: AppBar(
        backgroundColor: TintaColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: TintaColors.ink),
        title: const Text(
          'Detail Pesanan',
          style: TextStyle(
            color: TintaColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: TintaColors.blue),
            )
          : errorMessage != null
          ? _buildMessageState(
              icon: Icons.error_outline_rounded,
              title: 'Gagal memuat pesanan',
              message: 'Error: $errorMessage',
              color: TintaColors.red,
              action: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TintaColors.ink,
                    side: const BorderSide(color: TintaColors.line),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Kembali'),
                ),
              ),
            )
          : order == null
          ? _buildMessageState(
              icon: Icons.receipt_long_outlined,
              title: 'Pesanan tidak ditemukan',
              message: 'Detail pesanan ini belum tersedia.',
            )
          : _buildOrderContent(order!),
    );
  }
}
