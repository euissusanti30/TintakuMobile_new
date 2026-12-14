// Kartu produk TintaKu dengan merek, harga, favorit, dan tombol detail.
import 'package:flutter/material.dart';
import '../core/tintaku_ui.dart';
import 'favorite_button.dart';

class TintaProductCard extends StatelessWidget {
  final String name;
  final String image;
  final String price;
  final String brand;
  final String? productId;
  final VoidCallback onTap;

  const TintaProductCard({
    super.key,
    required this.name,
    required this.image,
    required this.price,
    required this.brand,
    this.productId,
    required this.onTap,
  });

  int get _numericPrice =>
      int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Widget _productImage() {
    final uri = Uri.tryParse(image);
    final isNetworkImage = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https');
    const fallback = Center(
      child: Icon(
        Icons.inventory_2_outlined,
        color: TintaColors.blue,
        size: 42,
      ),
    );

    if (isNetworkImage) {
      return Image.network(
        image,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    if (image.trim().isEmpty) return fallback;

    return Image.asset(
      image,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(21),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: TintaColors.line),
          boxShadow: [
            BoxShadow(
              color: TintaColors.navy.withValues(alpha: .045),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: TintaColors.pale,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    brand,
                    style: const TextStyle(
                      color: TintaColors.blue,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                FavoriteButton(
                  nama: name,
                  gambar: image,
                  harga: _numericPrice,
                  productId: productId,
                  size: 17,
                ),
              ],
            ),
            const SizedBox(height: 7),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFE),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFF0F4FA)),
                ),
                clipBehavior: Clip.antiAlias,
                child: _productImage(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: TintaColors.ink,
                fontSize: 11,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              price,
              maxLines: 1,
              style: const TextStyle(
                color: TintaColors.blue,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: TintaColors.blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('Lihat Detail'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
