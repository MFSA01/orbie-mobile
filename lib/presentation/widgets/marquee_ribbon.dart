import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../../core/theme/orbie_theme.dart';
import '../illustration/orbie_star.dart';
import 'motion_clock.dart';

/// Pita pastel selebar layar. Teksnya berulang mulus dan diam bila animasi mati.
class MarqueeRibbon extends StatefulWidget {
  const MarqueeRibbon({super.key, required this.words});

  final List<String> words;

  /// Satu putaran penuh daftar kata.
  static const loopSeconds = 12.0;

  @override
  State<MarqueeRibbon> createState() => _MarqueeRibbonState();
}

class _MarqueeRibbonState extends State<MarqueeRibbon> {
  List<TextPainter> _texts = const [];

  void _layout() {
    _dispose();
    _texts = [
      for (final word in widget.words)
        TextPainter(
          text: TextSpan(text: word.toUpperCase(), style: orbieRibbonStyle),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout(),
    ];
  }

  void _dispose() {
    for (final t in _texts) {
      t.dispose();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _layout();
  }

  @override
  void didUpdateWidget(MarqueeRibbon old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.words, widget.words)) _layout();
  }

  @override
  void dispose() {
    _dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.words.join(', '),
    child: RepaintBoundary(
      child: Container(
        height: MediaQuery.textScalerOf(context).scale(18) + 22,
        decoration: const BoxDecoration(
          gradient: OrbieGradients.ribbon,
          border: Border(
            top: BorderSide(color: OrbieColors.paper),
            bottom: BorderSide(color: Color(0x99B8C3D5)),
          ),
        ),
        child: MotionClock(
          builder: (_, seconds) => CustomPaint(
            size: Size.infinite,
            painter: RibbonPainter(_texts, seconds),
          ),
        ),
      ),
    ),
  );
}

class RibbonPainter extends CustomPainter {
  const RibbonPainter(this.texts, this.seconds) : super(repaint: seconds);

  static const _gap = 14.0;
  static const _colors = [
    OrbieColors.pink,
    OrbieColors.blue,
    OrbieColors.violet,
  ];

  final List<TextPainter> texts;
  final ValueListenable<double> seconds;

  @override
  void paint(Canvas canvas, Size size) {
    final loop = texts.fold(0.0, (sum, t) => sum + t.width + 3 * _gap);
    if (loop == 0) return;
    canvas.clipRect(Offset.zero & size);
    var x = -(seconds.value / MarqueeRibbon.loopSeconds % 1) * loop;
    while (x < size.width) {
      for (final (i, t) in texts.indexed) {
        t.paint(canvas, Offset(x, (size.height - t.height) / 2));
        x += t.width + _gap;
        paintStar(
          canvas,
          Offset(x, (size.height - _gap) / 2),
          _gap,
          _colors[i % _colors.length],
        );
        x += 2 * _gap;
      }
    }
  }

  @override
  bool shouldRepaint(RibbonPainter old) =>
      old.texts != texts || old.seconds != seconds;
}
