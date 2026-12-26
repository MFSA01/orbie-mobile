import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../../domain/entities/catalog_product.dart';
import '../illustration/orbie_icons.dart';
import 'context_ext.dart';
import 'gloss.dart';
import 'tappable.dart';

/// Kelompok tab berbentuk pil. Tab aktif putih bergaris biru.
class OrbieTabs<T> extends StatelessWidget {
  const OrbieTabs({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.semanticLabelOf,
    this.expand = true,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final String Function(T)? semanticLabelOf;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    Widget tab(T value) {
      final active = value == selected;
      return Tappable(
        onTap: () => onChanged(value),
        selected: active,
        label: semanticLabelOf?.call(value),
        radius: 999,
        builder: (context, _) => Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          alignment: expand ? Alignment.center : null,
          decoration: ShapeDecoration(
            color: active ? OrbieColors.paper : null,
            shape: StadiumBorder(
              side: active
                  ? const BorderSide(color: OrbieColors.blue, width: 1.5)
                  : BorderSide.none,
            ),
            shadows: active ? OrbieShadows.tab : null,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              labelOf(value),
              textAlign: TextAlign.center,
              style: context.text.labelMedium!.copyWith(
                color: active ? OrbieColors.ink : OrbieColors.inkMuted,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      // Garis 1 ikut menambah padding, jadi totalnya 3.
      padding: const EdgeInsets.all(2),
      decoration: const ShapeDecoration(
        gradient: OrbieGradients.track,
        shape: StadiumBorder(side: BorderSide(color: Color(0x8CB8C3D5))),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        spacing: expand ? 4 : 0,
        children: [
          for (final v in values) expand ? Expanded(child: tab(v)) : tab(v),
        ],
      ),
    );
  }
}

class FilterChipPill extends StatelessWidget {
  const FilterChipPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? OrbieColors.paper : OrbieColors.ink;
    return Tappable(
      onTap: onTap,
      selected: selected,
      radius: 999,
      builder: (context, _) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        decoration: ShapeDecoration(
          gradient: selected ? OrbieGradients.chipActive : OrbieGradients.chip,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? OrbieColors.blueDeep : OrbieColors.chrome,
            ),
          ),
          shadows: selected ? OrbieShadows.chip : null,
        ),
        child: CustomPaint(
          painter: selected ? GlossPainter.blue : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                if (selected)
                  OrbieIcon(
                    OrbieIcons.checkMark,
                    size: 16,
                    stroke: 2.25,
                    color: color,
                  ),
                Text(
                  label,
                  style: context.text.labelMedium!.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keterangan kecil berbentuk pil. Bukan tombol.
class InfoChip extends StatelessWidget {
  const InfoChip(this.label, {super.key, this.color, this.accent = false});

  final String label;

  /// Titik warna di depan keterangan.
  final ColorVariant? color;

  /// Pastel, untuk penanda Starter.
  final bool accent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: ShapeDecoration(
      gradient: accent ? OrbieGradients.badge : OrbieGradients.chip,
      shape: StadiumBorder(
        side: BorderSide(
          color: accent ? OrbieColors.lilac : OrbieColors.cardLine,
        ),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        if (color != null) ColorDot(color: color!, size: 14),
        Flexible(child: Text(label, style: context.text.labelSmall)),
      ],
    ),
  );
}

class ColorDot extends StatelessWidget {
  const ColorDot({super.key, required this.color, this.size = 20});

  final ColorVariant color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Color(color.argb),
      border: Border.all(color: OrbieColors.ink.withValues(alpha: 0.28)),
    ),
  );
}

/// Pilihan warna berbentuk pil dengan nama warna yang selalu terlihat.
class ColorPill extends StatelessWidget {
  const ColorPill({
    super.key,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final ColorVariant color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    selected: selected,
    radius: 999,
    builder: (context, pressed) => Container(
      height: MediaQuery.textScalerOf(context).scale(44),
      padding: EdgeInsets.fromLTRB(selected ? 9 : 10, 0, selected ? 13 : 14, 0),
      decoration: ShapeDecoration(
        color: pressed ? OrbieColors.outlinePressed : OrbieColors.paper,
        shape: StadiumBorder(
          side: selected
              ? const BorderSide(color: OrbieColors.blue, width: 2)
              : const BorderSide(color: OrbieColors.chrome),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColorDot(color: color, size: 22),
          const SizedBox(width: 8),
          Text(color.label.of(context.lang), style: context.text.labelMedium),
          if (selected) ...[
            const SizedBox(width: 6),
            const OrbieIcon(
              OrbieIcons.check,
              size: 16,
              stroke: 2.6,
              color: OrbieColors.blue,
            ),
          ],
        ],
      ),
    ),
  );
}

/// Pilihan warna berbentuk lingkaran. Nama warna terpilih tertulis di atasnya.
class ColorDots extends StatelessWidget {
  const ColorDots({
    super.key,
    required this.colors,
    required this.selected,
    required this.onSelect,
    this.textColor = OrbieColors.ink,
    this.mutedColor = OrbieColors.inkMuted,
  });

  final List<ColorVariant> colors;
  final ColorVariant selected;
  final ValueChanged<ColorVariant> onSelect;
  final Color textColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text.rich(
        TextSpan(
          text: '${context.l10n.color}: ',
          children: [
            TextSpan(
              text: selected.label.of(context.lang),
              style: context.text.labelMedium!.copyWith(color: textColor),
            ),
          ],
        ),
        style: context.text.bodyMedium!.copyWith(color: mutedColor),
      ),
      const SizedBox(height: 4),
      // Area sentuh 48 melewati tepi 7 supaya lingkarannya sejajar teks.
      Transform.translate(
        offset: const Offset(-6, 0),
        child: Wrap(
          children: [
            for (final c in colors)
              Tappable(
                onTap: () => onSelect(c),
                selected: c.id == selected.id,
                label: c.label.of(context.lang),
                radius: 24,
                builder: (context, _) => SizedBox.square(
                  dimension: 48,
                  child: Center(child: _dot(c, c.id == selected.id)),
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _dot(ColorVariant c, bool active) {
    final color = Color(c.argb);
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: OrbieColors.ink.withValues(alpha: 0.28)),
        boxShadow: active
            ? const [
                BoxShadow(color: OrbieColors.blue, spreadRadius: 4),
                BoxShadow(color: OrbieColors.paper, spreadRadius: 2),
              ]
            : null,
      ),
      child: active
          ? OrbieIcon(
              OrbieIcons.check,
              size: 16,
              stroke: 2.6,
              color: color.g * 255 > 140 ? OrbieColors.ink : OrbieColors.paper,
            )
          : null,
    );
  }
}
