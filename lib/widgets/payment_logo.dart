// Widget logo metode pembayaran dengan tampilan pengganti bila aset tiada.
import 'package:flutter/material.dart';

/// Logo metode pembayaran.
///
/// Mencari file gambar di `assets/img/payment/<asset>.png`.
/// Kalau file belum ada, otomatis tampil badge teks sementara
/// (jadi aplikasi tetap jalan sebelum logo dipasang).
///
/// Nama file yang dipakai: dana, ovo, shopeepay, gopay, linkaja,
/// bca, mandiri, bni, bri  (lihat assets/img/payment/README.txt)
class PaymentLogo extends StatelessWidget {
  final String asset;
  final String fallbackText;
  final Color fallbackColor;

  const PaymentLogo({
    super.key,
    required this.asset,
    required this.fallbackText,
    required this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 34,
      child: Image.asset(
        'assets/img/payment/$asset.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            decoration: BoxDecoration(
              color: fallbackColor,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              fallbackText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          );
        },
      ),
    );
  }
}
