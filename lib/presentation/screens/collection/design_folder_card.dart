import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../../domain/entities/saved_design.dart';
import '../../illustration/composition_art.dart';
import '../../illustration/orbie_icons.dart';
import '../../illustration/orbie_star.dart';
import '../../illustration/svg_path.dart';
import '../../state/catalog_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gloss.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/tappable.dart';

/// Kartu berbentuk map untuk satu slot terisi.
class DesignFolderCard extends ConsumerWidget {
  const DesignFolderCard({
    super.key,
    required this.record,
    required this.tint,
    required this.onOpen,
    required this.onMenu,
  });

  final SavedSlotRecord record;

  /// Urutan kartu, untuk warna lembar belakang yang bergiliran.
  final int tint;
  final VoidCallback onOpen;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    final design = catalog.codec.decode(record.payload);
    final name = record.nameIn(l10n);
    const radius = Radius.circular(16);
    final (back, backLine) =
        OrbieGradients.folders[tint % OrbieGradients.folders.length];
    return Stack(
      children: [
        Positioned.fill(
          left: 8,
          top: 8,
          bottom: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: back,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: backLine),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Tappable(
            onTap: onOpen,
            radius: 16,
            builder: (context, pressed) => Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                color: pressed ? OrbieColors.mist : OrbieColors.paper,
                borderRadius: const BorderRadius.only(
                  topRight: radius,
                  bottomLeft: radius,
                  bottomRight: radius,
                ),
                border: Border.all(color: OrbieColors.folderLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StagePanel(
                    height: 150,
                    radius: 12,
                    stars: StarPatterns.small,
                    child: design == null
                        ? null
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: CompositionArt(
                              composition: design,
                              rules: catalog.rules,
                              semanticLabel: l10n.compositionArt,
                              inset: 50,
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(right: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelMedium,
                        ),
                        Text(
                          design == null
                              ? l10n.cannotOpen
                              : formatRupiah(catalog.rules.total(design)),
                          style: orbiePrice,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatDate(record.lastSavedAt, context.lang),
                    style: context.text.bodySmall!.copyWith(
                      fontWeight: FontWeight.w400,
                      fontFeatures: tabularFigures,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          child: IgnorePointer(
            child: CustomPaint(
              size: const Size(82, 19),
              painter: const _TabPainter(),
              child: SizedBox(
                width: 82,
                height: 19,
                child: Padding(
                  padding: const EdgeInsets.only(left: 13, right: 20, top: 2),
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.slotLabel(record.slotId),
                      style: orbieSlotLabel,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 2,
          bottom: 30,
          child: OrbieIconButton(
            icon: OrbieIcons.more,
            label: l10n.designOptions(name),
            stroke: 3.6,
            onPressed: onMenu,
          ),
        ),
      ],
    );
  }
}

class _TabPainter extends CustomPainter {
  const _TabPainter();

  static const _edge =
      'M0.5 19 V10.5 A10 10 0 0 1 10.5 0.5 H55 '
      'C60 0.5 62.5 2.5 65 6 L70 13 C72.5 16.5 75 18.5 80 18.5 H82';
  static final _line = parseSvgPath(_edge);
  static final _fill = parseSvgPath('$_edge V19.5 H0.5 Z');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(_fill, Paint()..color = OrbieColors.paper);
    canvas.drawPath(
      _line,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = OrbieColors.folderLine,
    );
  }

  @override
  bool shouldRepaint(_TabPainter old) => false;
}

/// Kotak bergaris putus untuk memulai racikan baru.
class NewDesignTile extends StatelessWidget {
  const NewDesignTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Tappable(
      onTap: onTap,
      radius: 16,
      builder: (context, pressed) => CustomPaint(
        painter: _DashPainter(filled: pressed),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 200),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: OrbieGradients.pinkRound,
                    boxShadow: OrbieShadows.plus,
                  ),
                  child: const CustomPaint(
                    painter: GlossPainter(),
                    child: Center(
                      child: OrbieIcon(
                        OrbieIcons.add,
                        size: 24,
                        color: OrbieColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.newTile,
                textAlign: TextAlign.center,
                style: context.text.labelMedium,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter({required this.filled});

  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.75),
      const Radius.circular(16),
    );
    canvas.drawRRect(
      shape,
      Paint()..color = OrbieColors.paper.withValues(alpha: filled ? 1 : 0.55),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = OrbieColors.chrome;
    for (final metric in (Path()..addRRect(shape)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.filled != filled;
}
