import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../core/theme/orbie_colors.dart';
import '../widgets/motion_clock.dart';
import 'svg_path.dart';

/// Bintang empat sudut di kanvas 24.
final _star = parseSvgPath(
  'M12 2 L14.4 9.6 L22 12 L14.4 14.4 L12 22 L9.6 14.4 L2 12 L9.6 9.6 Z',
);

/// Bintang di sudut kiri atas ([x], [y]) yang dinyatakan sebagai pecahan induknya.
class StarSpot {
  const StarSpot(this.x, this.y, this.size, this.color);

  final double x;
  final double y;
  final double size;
  final Color color;
}

/// Pola taburan dari desain.
abstract final class StarPatterns {
  static const panel = [
    StarSpot(0.07, 0.12, 22, OrbieColors.pink),
    StarSpot(0.88, 0.09, 15, OrbieColors.lilac),
    StarSpot(0.90, 0.58, 24, OrbieColors.cyan),
    StarSpot(0.09, 0.74, 14, OrbieColors.blue),
    StarSpot(0.78, 0.86, 12, OrbieColors.pink),
  ];
  static const small = [
    StarSpot(0.08, 0.08, 13, OrbieColors.pink),
    StarSpot(0.84, 0.78, 12, OrbieColors.cyan),
  ];
  static const night = [
    StarSpot(0.88, 0.04, 20, OrbieColors.paper),
    StarSpot(0.82, 0.13, 10, OrbieColors.cyan),
    StarSpot(0.05, 0.90, 13, OrbieColors.lilac),
    StarSpot(0.62, 0.92, 11, OrbieColors.pink),
  ];
  static const account = [
    StarSpot(0.45, 0.09, 16, OrbieColors.pink),
    StarSpot(0.88, 0.08, 14, OrbieColors.lilac),
    StarSpot(0.91, 0.60, 20, OrbieColors.cyan),
  ];
}

/// Menggambar [spots] memenuhi induknya. Hanya hiasan.
class StarField extends StatelessWidget {
  const StarField(this.spots, {super.key, this.twinkle = false});

  final List<StarSpot> spots;
  final bool twinkle;

  @override
  Widget build(BuildContext context) {
    if (!twinkle) return CustomPaint(painter: StarPainter(spots, null));
    return RepaintBoundary(
      child: MotionClock(
        builder: (_, seconds) =>
            CustomPaint(painter: StarPainter(spots, seconds)),
      ),
    );
  }
}

class OrbieStar extends StatelessWidget {
  const OrbieStar({
    super.key,
    required this.size,
    this.color = OrbieColors.pink,
    this.twinkle = false,
  });

  final double size;
  final Color color;
  final bool twinkle;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: StarField([StarSpot(0, 0, size, color)], twinkle: twinkle),
  );
}

void paintStar(Canvas canvas, Offset topLeft, double size, Color color) {
  canvas
    ..save()
    ..translate(topLeft.dx, topLeft.dy)
    ..scale(size / 24)
    ..drawPath(_star, Paint()..color = color)
    ..restore();
}

class StarPainter extends CustomPainter {
  const StarPainter(this.spots, this.seconds) : super(repaint: seconds);

  final List<StarSpot> spots;

  /// Null untuk bintang diam.
  final ValueListenable<double>? seconds;

  @override
  void paint(Canvas canvas, Size size) {
    final time = seconds?.value ?? 0;
    for (final (i, s) in spots.indexed) {
      final corner = Offset(size.width * s.x, size.height * s.y);
      if (time == 0) {
        paintStar(canvas, corner, s.size, s.color);
        continue;
      }
      // Mengecil, berputar sedikit, dan memudar, lalu kembali.
      final phase = (time + i * 0.7) / (2.6 + i * 0.5) % 1;
      final k = Curves.easeInOut.transform(1 - (2 * phase - 1).abs());
      final half = s.size / 2;
      canvas
        ..save()
        ..translate(corner.dx + half, corner.dy + half)
        ..rotate(12 * math.pi / 180 * k)
        ..scale(1 - 0.38 * k);
      paintStar(
        canvas,
        Offset(-half, -half),
        s.size,
        s.color.withValues(alpha: 1 - 0.45 * k),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(StarPainter old) =>
      old.spots != spots || old.seconds != seconds;
}

/// Dua garis orbit dan dua titik di panel 350 × 300, memenuhi induknya.
class OrbitPainter extends CustomPainter {
  const OrbitPainter(this.line);

  static const onLight = OrbitPainter(Color(0x8096A3BE));
  static const onNight = OrbitPainter(Color(0x29FFFFFF));

  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.max(size.width / 350, size.height / 300);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = line;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale);
    for (final (rx, ry, degrees) in const [
      (168.0, 62.0, -18),
      (140.0, 104.0, 24),
    ]) {
      canvas
        ..save()
        ..rotate(degrees * math.pi / 180)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
          paint,
        )
        ..restore();
    }
    canvas
      ..translate(-175, -150)
      ..drawCircle(const Offset(18, 190), 4, Paint()..color = OrbieColors.pink)
      ..drawCircle(const Offset(318, 82), 5, Paint()..color = OrbieColors.lilac)
      ..restore();
  }

  @override
  bool shouldRepaint(OrbitPainter old) => old.line != line;
}
