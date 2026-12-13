// Tombol favorit dengan animasi saat produk ditambah atau dihapus.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/tintaku_ui.dart';
import '../models/favorite_store.dart';

/// Circular favorite action using TintaKu's updated rounded icon style.
class FavoriteButton extends StatefulWidget {
  final String nama;
  final String gambar;
  final int harga;
  final String? productId;
  final Color inactiveColor;
  final double size;
  final double buttonSize;
  final Color? inactiveBackgroundColor;
  final Color? activeBackgroundColor;
  final List<BoxShadow>? boxShadow;
  final bool showSnackBar;
  final ValueChanged<bool>? onChanged;

  const FavoriteButton({
    super.key,
    required this.nama,
    required this.gambar,
    required this.harga,
    this.productId,
    this.inactiveColor = TintaColors.muted,
    this.size = 22,
    this.buttonSize = 34,
    this.inactiveBackgroundColor,
    this.activeBackgroundColor,
    this.boxShadow,
    this.showSnackBar = true,
    this.onChanged,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst;
  late final Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: .72,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: .72,
          end: 1.38,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.38,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 42,
      ),
    ]).animate(_burst);
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favorite = isFavorite(widget.nama);
    return Tooltip(
      message: favorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
      child: Material(
        color: favorite
            ? (widget.activeBackgroundColor ?? const Color(0xFFFFEEF0))
            : (widget.inactiveBackgroundColor ?? TintaColors.pale),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            HapticFeedback.selectionClick();
            final added = toggleFavorite(
              nama: widget.nama,
              gambar: widget.gambar,
              harga: widget.harga,
              productId: widget.productId,
            );
            if (added) {
              _burst.forward(from: 0);
            } else {
              _burst.value = 0;
            }
            setState(() {});
            widget.onChanged?.call(added);
            if (widget.showSnackBar) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      added ? 'Ditambahkan ke favorit' : 'Dihapus dari favorit',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
            }
          },
          child: Container(
            width: widget.buttonSize,
            height: widget.buttonSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: widget.boxShadow,
            ),
            child: AnimatedBuilder(
              animation: _burst,
              builder: (context, _) => Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -widget.buttonSize * .35,
                    top: -widget.buttonSize * .35,
                    width: widget.buttonSize * 1.7,
                    height: widget.buttonSize * 1.7,
                    child: CustomPaint(
                      painter: _HeartBurstPainter(
                        progress: _burst.value,
                        color: TintaColors.red,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: _heartScale.value,
                    child: Icon(
                      favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: favorite ? TintaColors.red : widget.inactiveColor,
                      size: widget.size,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeartBurstPainter extends CustomPainter {
  const _HeartBurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height);
    final startRadius = radius * .22;
    final endRadius = startRadius + progress * radius * .28;
    final paint = Paint()
      ..color = color.withValues(alpha: 1 - progress)
      ..strokeWidth = 2 * (1 - progress)
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final angle = math.pi * 2 * i / 8;
      final start =
          center +
          Offset(math.cos(angle) * startRadius, math.sin(angle) * startRadius);
      final end =
          center +
          Offset(math.cos(angle) * endRadius, math.sin(angle) * endRadius);
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeartBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
