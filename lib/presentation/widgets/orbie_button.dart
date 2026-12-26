import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../../core/theme/orbie_theme.dart';
import '../illustration/orbie_icons.dart';
import '../illustration/orbie_star.dart';
import 'context_ext.dart';
import 'gloss.dart';
import 'tappable.dart';

enum OrbieButtonStyle { pink, blue, outline, danger, text }

class OrbieButton extends StatelessWidget {
  const OrbieButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = OrbieButtonStyle.pink,
    this.icon,
    this.expand = true,
    this.compact = false,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final OrbieButtonStyle style;
  final OrbieIcons? icon;

  /// False untuk tombol selebar isinya.
  final bool expand;

  /// Tinggi 44 untuk tombol di dalam panel.
  final bool compact;

  /// Mengganti warna teks, misalnya untuk tombol teks di kartu malam.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground =
        color ??
        switch (style) {
          OrbieButtonStyle.blue => OrbieColors.paper,
          OrbieButtonStyle.danger => OrbieColors.errorText,
          OrbieButtonStyle.text => OrbieColors.blueDeep,
          _ => OrbieColors.ink,
        };
    final textStyle =
        (compact ? context.text.labelMedium : context.text.labelLarge)!
            .copyWith(color: foreground);
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: Tappable(
        onTap: onPressed,
        radius: 999,
        builder: (context, pressed) => AnimatedScale(
          scale: pressed ? 0.98 : 1,
          duration: OrbieMotion.of(context, OrbieMotion.press),
          child: AnimatedContainer(
            duration: OrbieMotion.of(context, OrbieMotion.press),
            width: expand ? double.infinity : null,
            constraints: BoxConstraints(minHeight: compact ? 44 : 52),
            decoration: _decoration(pressed),
            child: CustomPaint(
              painter: switch (style) {
                OrbieButtonStyle.pink => GlossPainter.pink,
                OrbieButtonStyle.blue => GlossPainter.blue,
                _ => null,
              },
              child: Padding(
                padding: compact
                    ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
                    : const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      OrbieIcon(icon!, size: 18, color: foreground),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: textStyle,
                      ),
                    ),
                    if (style == OrbieButtonStyle.pink) ...[
                      const SizedBox(width: 8),
                      const OrbieStar(size: 16, color: OrbieColors.paper),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ShapeDecoration _decoration(bool pressed) => switch (style) {
    OrbieButtonStyle.pink => ShapeDecoration(
      gradient: pressed ? OrbieGradients.pinkPressed : OrbieGradients.pink,
      shape: const StadiumBorder(),
      shadows: OrbieShadows.pink,
    ),
    OrbieButtonStyle.blue => ShapeDecoration(
      gradient: pressed ? OrbieGradients.bluePressed : OrbieGradients.blue,
      shape: const StadiumBorder(),
      shadows: OrbieShadows.blue,
    ),
    OrbieButtonStyle.outline => ShapeDecoration(
      gradient: pressed
          ? OrbieGradients.outlinePressed
          : OrbieGradients.outline,
      shape: const StadiumBorder(side: BorderSide(color: OrbieColors.chrome)),
      shadows: OrbieShadows.outline,
    ),
    OrbieButtonStyle.danger => const ShapeDecoration(
      color: OrbieColors.error,
      shape: StadiumBorder(),
    ),
    OrbieButtonStyle.text => const ShapeDecoration(shape: StadiumBorder()),
  };
}

/// Tombol ikon 44 × 44.
class OrbieIconButton extends StatelessWidget {
  const OrbieIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 20,
    this.stroke = 1.8,
    this.color = OrbieColors.ink,
    this.raised = false,
  });

  final OrbieIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final double stroke;
  final Color color;

  /// Bulat putih bergaris chrome dan berbayang, untuk header Racik.
  final bool raised;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.35 : 1,
    child: Tappable(
      onTap: onPressed,
      label: label,
      radius: 22,
      builder: (context, pressed) => Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pressed
              ? OrbieColors.iconPressed
              : raised
              ? const Color(0xFFFDFDFE)
              : null,
          border: raised ? Border.all(color: const Color(0xB3B8C3D5)) : null,
          boxShadow: raised ? OrbieShadows.round : null,
        ),
        child: OrbieIcon(icon, size: size, stroke: stroke, color: color),
      ),
    ),
  );
}
