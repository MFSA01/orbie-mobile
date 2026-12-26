import 'package:flutter/material.dart';

import '../../core/theme/orbie_gradients.dart';
import '../illustration/orbie_star.dart';
import 'context_ext.dart';

/// Teks yang diisi gradient. Gradient mengikuti lebar teksnya.
class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    super.key,
    required this.style,
    this.gradient = OrbieGradients.title,
    this.align = TextAlign.start,
    this.header = true,
    this.wrapInset = 0,
  });

  final String text;
  final TextStyle style;
  final Gradient gradient;
  final TextAlign align;

  /// Ditandai sebagai judul untuk pembaca layar.
  final bool header;

  /// Ruang kanan supaya baris judul terbagi rata.
  final double wrapInset;

  @override
  Widget build(BuildContext context) => Semantics(
    header: header,
    child: Align(
      alignment: align == TextAlign.center
          ? Alignment.topCenter
          : AlignmentDirectional.topStart,
      heightFactor: 1,
      widthFactor: 1,
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: gradient.createShader,
        child: Padding(
          padding: EdgeInsets.only(right: 2 + wrapInset),
          child: Text(text, textAlign: align, style: style),
        ),
      ),
    ),
  );
}

/// Pil pastel berbintang, misalnya jumlah slot di Racik.
class OrbieBadge extends StatelessWidget {
  const OrbieBadge(
    this.label, {
    super.key,
    this.twinkle = false,
    this.minHeight = 28,
    this.outlined = false,
  });

  final String label;
  final bool twinkle;
  final double minHeight;

  /// Garis chrome langsung di tepi, tanpa garis putih.
  final bool outlined;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: minHeight),
    padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
    decoration: ShapeDecoration(
      gradient: OrbieGradients.badge,
      shape: StadiumBorder(
        side: BorderSide(
          color: outlined ? const Color(0xFFB8C3D5) : const Color(0xFFFFFFFF),
        ),
      ),
      shadows: outlined
          ? null
          : const [BoxShadow(color: Color(0xB3B8C3D5), spreadRadius: 1)],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OrbieStar(size: 14, twinkle: twinkle),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: context.text.labelSmall!.copyWith(
              height: 18 / 12,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ),
  );
}
