import 'package:flutter/material.dart';
import '../core/tintaku_ui.dart';
import '../models/favorite_store.dart';

/// Circular favorite action using TintaKu's updated rounded icon style.
class FavoriteButton extends StatefulWidget {
  final String nama;
  final String gambar;
  final int harga;
  final Color inactiveColor;
  final double size;
  final VoidCallback? onChanged;

  const FavoriteButton({
    super.key,
    required this.nama,
    required this.gambar,
    required this.harga,
    this.inactiveColor = TintaColors.muted,
    this.size = 22,
    this.onChanged,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  @override
  Widget build(BuildContext context) {
    final favorite = isFavorite(widget.nama);
    return Tooltip(
      message: favorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
      child: Material(
        color: favorite ? const Color(0xFFFFEEF0) : TintaColors.pale,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            final added = toggleFavorite(
              nama: widget.nama,
              gambar: widget.gambar,
              harga: widget.harga,
            );
            setState(() {});
            widget.onChanged?.call();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(added ? 'Ditambahkan ke favorit' : 'Dihapus dari favorit'),
                duration: const Duration(seconds: 1),
              ));
          },
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: favorite ? TintaColors.red : widget.inactiveColor,
              size: widget.size,
            ),
          ),
        ),
      ),
    );
  }
}
