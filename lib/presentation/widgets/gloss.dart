import 'package:flutter/widgets.dart';

/// Kilap di tepi atas dan bayangan di tepi bawah bentuk pil atau lingkaran.
/// Menggantikan `inset box-shadow` CSS yang tidak ada di Flutter.
class GlossPainter extends CustomPainter {
  const GlossPainter({this.top = 1.5, this.alpha = 0.8, this.shade});

  /// Tombol pink.
  static const pink = GlossPainter(shade: Color(0x38D63384));

  /// Tombol dan chip biru.
  static const blue = GlossPainter(alpha: 0.45);

  final double top;
  final double alpha;
  final Color? shade;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.shortestSide / 2),
        ),
      );
    if (shade != null) {
      final hole = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(20))
        ..addPath(shape, const Offset(0, -3));
      canvas
        ..save()
        ..clipPath(shape)
        ..drawPath(
          hole,
          Paint()
            ..color = shade!
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        )
        ..restore();
    }
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        shape,
        shape.shift(Offset(0, top)),
      ),
      Paint()..color = Color.fromRGBO(255, 255, 255, alpha),
    );
  }

  @override
  bool shouldRepaint(GlossPainter old) =>
      old.top != top || old.alpha != alpha || old.shade != shade;
}
