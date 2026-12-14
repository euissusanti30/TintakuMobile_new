// Aksi bersama untuk pesanan: format total, beli ulang, dan kelola ulasan.
import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../keranjang/keranjang_page.dart';
import 'review_page.dart';

/// Format angka menjadi rupiah, contoh: 200000 -> "Rp200.000"
String rupiah(int angka) {
  return "Rp${angka.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
}

String formatTanggal(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  final day = date.day.toString().padLeft(2, '0');
  final month = months[date.month - 1];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return "$day $month ${date.year}, $hour:$minute WIB";
}

/// "Beli Lagi": masukkan semua produk pesanan ke keranjang
/// (sudah tercentang) lalu buka halaman Keranjang.
void buyAgain(BuildContext context, Order order) {
  // Hanya produk dari pesanan ini yang tercentang
  for (final c in globalCartItems) {
    c['dipilih'] = false;
  }

  for (final item in order.orderItems) {
    final productId =
        item['product_id'] ?? item['id'] ?? item['productId'];
    final idx = globalCartItems.indexWhere(
      (c) =>
          (c['product_id'] ?? c['id'] ?? c['productId'])?.toString() ==
          productId?.toString(),
    );
    if (idx != -1) {
      globalCartItems[idx]['jumlah'] += item['jumlah'] as int;
      globalCartItems[idx]['dipilih'] = true;
    } else {
      globalCartItems.add({
        'product_id': productId,
        'nama': item['nama'],
        'gambar': item['gambar'],
        'harga': item['harga'],
        'jumlah': item['jumlah'],
        'dipilih': true,
      });
    }
  }

  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const KeranjangPage()),
  );
}

/// Buka halaman untuk menulis / mengubah / menghapus ulasan.
Future<void> openReview(BuildContext context, Order order) async {
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ReviewPage(order: order)),
  );
}
