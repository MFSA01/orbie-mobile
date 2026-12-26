import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_theme.dart';
import '../illustration/orbie_icons.dart';
import '../illustration/orbie_star.dart';
import 'backdrops.dart';
import 'context_ext.dart';
import 'orbie_button.dart';
import 'tappable.dart';

/// Lembar bawah: radius 28, judul dengan tombol tutup, tinggi maksimal 88%.
Future<T?> showOrbieSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  final duration = OrbieMotion.of(context, OrbieMotion.rise);
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    clipBehavior: Clip.antiAlias,
    constraints: BoxConstraints(
      maxWidth: 480,
      maxHeight: MediaQuery.sizeOf(context).height * 0.88,
    ),
    sheetAnimationStyle: AnimationStyle(
      duration: duration,
      reverseDuration: duration,
      curve: OrbieMotion.curve,
    ),
    builder: (context) {
      final media = MediaQuery.of(context);
      final bottom = media.viewInsets.bottom > media.padding.bottom
          ? media.viewInsets.bottom
          : media.padding.bottom;
      return CustomPaint(
        painter: const SheetPainter(),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const OrbieStar(size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: orbieSheetTitle),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Transform.translate(
                    offset: const Offset(10, 0),
                    child: OrbieIconButton(
                      icon: OrbieIcons.close,
                      label: context.l10n.close,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              builder(context),
            ],
          ),
        ),
      );
    },
  );
}

/// Pilihan di lembar konfirmasi. Nilai null berarti batal.
typedef SheetChoice<T> = ({String label, OrbieButtonStyle style, T? value});

/// Lembar berisi penjelasan dan beberapa tombol bertumpuk.
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required String body,
  required List<SheetChoice<T>> choices,
}) => showOrbieSheet<T>(
  context,
  title: title,
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(body, style: context.text.bodyLarge),
      const SizedBox(height: 20),
      for (final (i, c) in choices.indexed) ...[
        if (i > 0) const SizedBox(height: 8),
        OrbieButton(
          label: c.label,
          style: c.style,
          onPressed: () => Navigator.pop(context, c.value),
        ),
      ],
    ],
  ),
);

/// Baris ikon dan label, dipakai di lembar menu dan di Profil.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = OrbieColors.ink,
    this.decoration,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
    this.minHeight = 52,
    this.trailing,
    this.tile,
  });

  final OrbieIcons icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final BoxDecoration? decoration;
  final EdgeInsets padding;
  final double minHeight;
  final Widget? trailing;

  /// Warna ubin 36 di belakang ikon.
  final Color? tile;

  @override
  Widget build(BuildContext context) => TappableRow(
    onTap: onTap,
    decoration: decoration,
    padding: padding,
    minHeight: minHeight,
    children: [
      if (tile == null)
        OrbieIcon(icon, color: color)
      else
        IconTile(icon: icon, color: tile!),
      Expanded(
        child: Text(
          label,
          style: context.text.labelLarge!.copyWith(color: color),
        ),
      ),
      ?trailing,
    ],
  );
}

/// Ikon ink di ubin pastel 36, dipakai di menu Profil.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.color});

  final OrbieIcons icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0x0F25243A)),
    ),
    child: OrbieIcon(icon, color: OrbieColors.ink),
  );
}
