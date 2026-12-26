import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';

enum CardCorner {
  /// Kanan bawah dipotong miring dengan ujung membulat.
  cut,

  /// Kanan atas dilipat, menampilkan segitiga lilac.
  fold;

  /// Sudutnya tetap 24 dp di ukuran kartu apa pun.
  Path outline(Size s) {
    final w = s.width, h = s.height;
    final path = Path()..moveTo(18, 0.5);
    if (this == fold) {
      path
        ..lineTo(w - 23, 0.5)
        ..lineTo(w - 0.5, 23)
        ..lineTo(w - 0.5, h - 18)
        ..quadraticBezierTo(w - 0.5, h - 0.5, w - 18, h - 0.5);
    } else {
      path
        ..lineTo(w - 18, 0.5)
        ..quadraticBezierTo(w - 0.5, 0.5, w - 0.5, 18)
        ..lineTo(w - 0.5, h - 22)
        ..quadraticBezierTo(w - 0.5, h - 19, w - 2.5, h - 17)
        ..lineTo(w - 17, h - 2.5)
        ..quadraticBezierTo(w - 19, h - 0.5, w - 22, h - 0.5);
    }
    return path
      ..lineTo(18, h - 0.5)
      ..quadraticBezierTo(0.5, h - 0.5, 0.5, h - 18)
      ..lineTo(0.5, 18)
      ..quadraticBezierTo(0.5, 0.5, 18, 0.5)
      ..close();
  }
}

/// Kartu putih bersudut khas ORBIÉ dengan bayangan biru tipis.
class ShapedCard extends StatelessWidget {
  const ShapedCard({
    super.key,
    this.corner = CardCorner.cut,
    this.padding = EdgeInsets.zero,
    this.color = OrbieColors.paper,
    this.line = OrbieColors.cardLine,
    this.clip = false,
    required this.child,
  });

  final CardCorner corner;
  final EdgeInsets padding;
  final Color color;
  final Color line;

  /// Memotong isi yang berlatar sendiri, misalnya baris menu saat ditekan.
  final bool clip;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return CustomPaint(
      painter: _CardPainter(corner, color, line),
      child: clip
          ? ClipPath(clipper: _CardClipper(corner), child: content)
          : content,
    );
  }
}

class _CardClipper extends CustomClipper<Path> {
  const _CardClipper(this.corner);

  final CardCorner corner;

  @override
  Path getClip(Size size) => corner.outline(size);

  @override
  bool shouldReclip(_CardClipper old) => old.corner != corner;
}

class _CardPainter extends CustomPainter {
  const _CardPainter(this.corner, this.color, this.line);

  final CardCorner corner;
  final Color color;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = corner.outline(size);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = line;
    canvas
      ..drawPath(
        shape.shift(const Offset(0, 8)),
        Paint()
          ..color = const Color(0x1A5263FF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..drawPath(shape, Paint()..color = color)
      ..drawPath(shape, edge);
    if (corner != CardCorner.fold) return;
    final x = size.width - 23;
    final fold = Path()
      ..moveTo(x, 0.5)
      ..lineTo(x, 15)
      ..quadraticBezierTo(x, 23, x + 8, 23)
      ..lineTo(size.width - 0.5, 23)
      ..close();
    canvas
      ..drawPath(fold, Paint()..color = OrbieColors.fold)
      ..drawPath(fold, edge);
  }

  @override
  bool shouldRepaint(_CardPainter old) =>
      old.corner != corner || old.color != color || old.line != line;
}
