import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../illustration/orbie_star.dart';

/// Cahaya elips yang memudar dari [center] sampai jari-jari [rx] dan [ry].
void _glow(
  Canvas canvas,
  Rect area,
  Offset center,
  double rx,
  double ry,
  Color c,
) {
  final matrix = Matrix4.translationValues(center.dx, center.dy, 0)
    ..scaleByDouble(rx, ry, 1, 1);
  canvas.drawRect(
    area,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        1,
        [c, c.withValues(alpha: 0)],
        null,
        TileMode.clamp,
        matrix.storage,
      ),
  );
}

/// `radial-gradient(circle at x y, warna, transparent <stop>)` di CSS:
/// jari-jarinya diukur sampai sudut terjauh.
void _circleGlow(
  Canvas canvas,
  Rect area,
  Alignment at,
  double stop,
  Color color,
) {
  final center = at.withinRect(area);
  final far = Offset(
    math.max(center.dx - area.left, area.right - center.dx),
    math.max(center.dy - area.top, area.bottom - center.dy),
  ).distance;
  _glow(canvas, area, center, far * stop, far * stop, color);
}

/// Posisi CSS (0 sampai 1) menjadi [Alignment].
Alignment _at(double x, double y) => Alignment(x * 2 - 1, y * 2 - 1);

void _grid(Canvas canvas, Rect area, double step, Color color) {
  final paint = Paint()..color = color;
  final first = ((area.width - step) / 2 % step).roundToDouble();
  for (var x = area.left + first; x < area.right; x += step) {
    canvas.drawRect(Rect.fromLTWH(x, area.top, 1, area.height), paint);
  }
  for (var y = area.top; y < area.bottom; y += step) {
    canvas.drawRect(Rect.fromLTWH(area.left, y, area.width, 1), paint);
  }
}

/// Latar statis di belakang satu layar penuh.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.painter, required this.child});

  /// Frost, kisi, dan tiga cahaya pastel. Dipakai semua layar kecuali Racik.
  const Backdrop.page({super.key, required this.child})
    : painter = const _PagePainter();

  /// Latar Racik: cahaya hanya di bagian atas.
  const Backdrop.composer({super.key, required this.child})
    : painter = const _ComposerPainter();

  final CustomPainter painter;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: RepaintBoundary(child: CustomPaint(painter: painter)),
      ),
      Positioned.fill(child: child),
    ],
  );
}

class _PagePainter extends CustomPainter {
  const _PagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(area, Paint()..color = OrbieColors.frost);
    _grid(canvas, area, 24, const Color(0x33B8C3D5));
    final w = size.width;
    _glow(
      canvas,
      area,
      Offset(w * 0.06, 740),
      360,
      320,
      const Color(0x52BDA9FF),
    );
    _glow(
      canvas,
      area,
      Offset(w * 1.04, 330),
      330,
      300,
      const Color(0x5C83E7F2),
    );
    _glow(canvas, area, const Offset(0, 40), 380, 320, const Color(0x9EFFBEDD));
  }

  @override
  bool shouldRepaint(_PagePainter old) => false;
}

class _ComposerPainter extends CustomPainter {
  const _ComposerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(area, Paint()..color = OrbieColors.frost);
    final w = size.width;
    _glow(canvas, area, Offset(w / 2, 0), 320, 200, const Color(0xFFECE4FF));
    _glow(canvas, area, Offset(w, 0), 320, 220, const Color(0xFFD9F6FA));
    _glow(canvas, area, Offset.zero, 320, 220, const Color(0xFFFFDDED));
  }

  @override
  bool shouldRepaint(_ComposerPainter old) => false;
}

/// Latar lembar bawah: putih dengan cahaya pink, cyan, dan lilac di atas.
class SheetPainter extends CustomPainter {
  const SheetPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(area, Paint()..color = OrbieColors.paper);
    final w = size.width;
    _glow(canvas, area, Offset(w / 2, 0), 300, 110, const Color(0xFFE9DEFF));
    _glow(canvas, area, Offset(w, 0), 260, 150, const Color(0xFFD6F5FA));
    _glow(canvas, area, Offset.zero, 260, 150, const Color(0xFFFFD9EB));
    // Kilap putih mengikuti sudut atas lembar.
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          area,
          topLeft: const Radius.circular(28),
          topRight: const Radius.circular(28),
        ),
      );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        edge,
        edge.shift(const Offset(0, 2)),
      ),
      Paint()..color = OrbieColors.paper,
    );
  }

  @override
  bool shouldRepaint(SheetPainter old) => false;
}

/// Panggung: alas putih berkisi untuk gambar produk dan rangkaian.
class StagePanel extends StatelessWidget {
  const StagePanel({
    super.key,
    this.child,
    this.width,
    this.height,
    this.minHeight = 0,
    this.radius = 24,
    this.stars,
    this.orbit = false,
    this.twinkle = false,
    this.framed = true,
  });

  final Widget? child;
  final double? width;
  final double? height;
  final double minHeight;
  final double radius;
  final List<StarSpot>? stars;
  final bool orbit;
  final bool twinkle;

  /// False bila bingkainya sudah digambar induk.
  final bool framed;

  @override
  Widget build(BuildContext context) => _Panel(
    width: width,
    height: height,
    minHeight: minHeight,
    radius: framed ? radius : 0,
    shadow: framed ? OrbieShadows.stage : null,
    painter: _StagePainter(radius: radius, framed: framed),
    orbit: orbit ? OrbitPainter.onLight : null,
    stars: stars,
    twinkle: twinkle,
    child: child,
  );
}

/// Kartu malam: ink bercahaya dengan bingkai pelangi.
class NightPanel extends StatelessWidget {
  const NightPanel({
    super.key,
    this.child,
    this.height,
    this.minHeight = 0,
    this.radius = 24,
    this.orbit = false,
    this.twinkle = false,
    this.framed = true,
    this.shadow,
  });

  final Widget? child;
  final double? height;
  final double minHeight;
  final double radius;
  final bool orbit;
  final bool twinkle;
  final bool framed;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) => _Panel(
    height: height,
    minHeight: minHeight,
    radius: radius,
    shadow: shadow ?? (framed ? OrbieShadows.night : null),
    painter: _NightPainter(radius: radius, framed: framed),
    orbit: orbit ? OrbitPainter.onNight : null,
    stars: StarPatterns.night,
    twinkle: twinkle,
    child: child,
  );
}

class _Panel extends StatelessWidget {
  const _Panel({
    this.width,
    this.height,
    required this.minHeight,
    required this.radius,
    required this.shadow,
    required this.painter,
    required this.orbit,
    required this.stars,
    required this.twinkle,
    required this.child,
  });

  final double? width;
  final double? height;
  final double minHeight;
  final double radius;
  final List<BoxShadow>? shadow;
  final CustomPainter painter;
  final CustomPainter? orbit;
  final List<StarSpot>? stars;
  final bool twinkle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    return Container(
      width: width,
      height: height,
      constraints: minHeight > 0 ? BoxConstraints(minHeight: minHeight) : null,
      decoration: BoxDecoration(borderRadius: corners, boxShadow: shadow),
      child: ClipRRect(
        borderRadius: corners,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: painter, foregroundPainter: orbit),
              ),
            ),
            if (stars != null)
              Positioned.fill(child: StarField(stars!, twinkle: twinkle)),
            child ?? const SizedBox.expand(),
          ],
        ),
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  const _StagePainter({required this.radius, required this.framed});

  final double radius;
  final bool framed;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    final area = framed ? full.deflate(1) : full;
    canvas.drawRect(full, Paint()..color = OrbieColors.paper);
    _grid(canvas, area, 24, const Color(0x42B8C3D5));
    _circleGlow(canvas, area, _at(0.72, 1.04), 0.5, const Color(0x85BDA9FF));
    _circleGlow(canvas, area, _at(0.94, 0.16), 0.42, const Color(0x7A83E7F2));
    _circleGlow(canvas, area, _at(0.10, 0.06), 0.44, const Color(0x80FFAAD4));
    if (!framed) return;
    final shape = RRect.fromRectAndRadius(full, Radius.circular(radius));
    final line = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawRRect(
        shape.deflate(2.5),
        line
          ..strokeWidth = 3
          ..color = const Color(0xBFFFFFFF),
      )
      ..drawRRect(
        shape.deflate(0.5),
        line
          ..strokeWidth = 1
          ..color = OrbieColors.cardLine,
      );
  }

  @override
  bool shouldRepaint(_StagePainter old) =>
      old.radius != radius || old.framed != framed;
}

class _NightPainter extends CustomPainter {
  const _NightPainter({required this.radius, required this.framed});

  final double radius;
  final bool framed;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    final area = framed ? full.deflate(1.5) : full;
    if (framed) {
      canvas
        ..drawRect(
          full,
          Paint()..shader = OrbieGradients.nightFrame.createShader(full),
        )
        ..clipRRect(
          RRect.fromRectAndRadius(area, Radius.circular(radius - 1.5)),
        );
    }
    canvas.drawRect(area, Paint()..color = OrbieColors.ink);
    _grid(canvas, area, 28, const Color(0x0DFFFFFF));
    _circleGlow(canvas, area, _at(0.78, 1.08), 0.56, const Color(0x9E5263FF));
    _circleGlow(canvas, area, _at(1, 0.12), 0.44, const Color(0x5783E7F2));
    _circleGlow(canvas, area, _at(0.06, 0), 0.46, const Color(0x6BFF72B6));
  }

  @override
  bool shouldRepaint(_NightPainter old) =>
      old.radius != radius || old.framed != framed;
}
