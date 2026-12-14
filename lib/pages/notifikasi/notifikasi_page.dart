// Menampilkan pembaruan status yang berasal dari pesanan Supabase.
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/tintaku_ui.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        setState(() => _orders = []);
        return;
      }

      final rows = await Supabase.instance.client
          .from('orders')
          .select('id, order_status, payment_status, created_at')
          .eq('customer_id', user.id)
          .order('created_at', ascending: false);
      if (!mounted) return;
      setState(() {
        _orders = (rows as List)
            .map((row) => row as Map<String, dynamic>)
            .toList();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _orders = [];
        _error = error.toString();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _orderMessage(Map<String, dynamic> order) {
    final payment = order['payment_status']?.toString();
    if (payment == 'pending') return 'Pembayaran menunggu konfirmasi.';
    if (payment == 'failed') return 'Pembayaran pesanan gagal.';
    return switch (order['order_status']?.toString()) {
      'processing' => 'Pesanan sedang diproses.',
      'shipping' => 'Pesanan sedang dikirim.',
      'delivered' => 'Pesanan telah selesai.',
      'cancelled' => 'Pesanan dibatalkan.',
      _ => 'Status pesanan diperbarui.',
    };
  }

  String _dateLabel(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');
    if (date == null) return '';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Notifikasi',
    subtitle: 'Pembaruan dari pesananmu',
    child: RefreshIndicator(
      onRefresh: _loadOrders,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? ListView(
              padding: const EdgeInsets.all(18),
              children: [
                TintaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pembaruan pesanan gagal dimuat dari Supabase.',
                        style: TextStyle(
                          color: TintaColors.red,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        _error!,
                        style: const TextStyle(
                          color: TintaColors.muted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TintaButton(
                        label: 'Coba Lagi',
                        icon: Icons.refresh_rounded,
                        onPressed: _loadOrders,
                      ),
                    ],
                  ),
                ),
              ],
            )
          : _orders.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 100),
                Center(
                  child: Text(
                    'Belum ada pembaruan pesanan.',
                    style: TextStyle(color: TintaColors.muted),
                  ),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              itemCount: _orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final order = _orders[index];
                final status = order['order_status']?.toString();
                final color = status == 'cancelled'
                    ? TintaColors.red
                    : TintaColors.blue;
                return TintaCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.receipt_long_rounded, color: color),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pesanan ${order['id']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: TintaColors.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _orderMessage(order),
                              style: const TextStyle(
                                color: TintaColors.muted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _dateLabel(order['created_at']),
                              style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    ),
  );
}
