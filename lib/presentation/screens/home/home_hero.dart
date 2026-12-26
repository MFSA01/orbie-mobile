import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../illustration/orbie_star.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_button.dart';
import 'continue_card.dart';

/// Bagian pertama Beranda: jendela gambar, judul, tombol, dan kartu lanjutkan.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _HeroWindow(),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.topStart,
          child: OrbieBadge(
            l10n.heroBadge,
            twinkle: true,
            minHeight: 30,
            outlined: true,
          ),
        ),
        const SizedBox(height: 8),
        GradientText(
          l10n.heroTitle,
          style: context.text.displaySmall!,
          wrapInset: 48,
        ),
        const SizedBox(height: 8),
        Text(l10n.heroBody, style: context.text.bodyLarge),
        const SizedBox(height: 16),
        OrbieButton(
          label: l10n.startCreating,
          onPressed: () => context.push('/racik'),
        ),
        const SizedBox(height: 12),
        OrbieButton(
          label: l10n.viewCatalog,
          style: OrbieButtonStyle.outline,
          onPressed: () => context.go('/katalog'),
        ),
        const ContinueCard(),
      ],
    );
  }
}

/// Jendela 336: bilah judul 36 dan panggung 300 berisi foto charm.
class _HeroWindow extends StatelessWidget {
  const _HeroWindow();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      height: 336,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: OrbieShadows.window,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: OrbieColors.chrome),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            const Positioned.fill(
              top: 36,
              child: StagePanel(
                framed: false,
                orbit: true,
                twinkle: true,
                stars: StarPatterns.panel,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 36,
              child: _bar(context),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 52,
              height: 272,
              child: Image.asset(
                'assets/images/hero.webp',
                width: 204,
                height: 272,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: 14,
              bottom: 22,
              child: _Sticker(
                label: l10n.stickerMix,
                gradient: OrbieGradients.stickerPink,
                degrees: -7,
              ),
            ),
            Positioned(
              right: 14,
              top: 58,
              child: _Sticker(
                label: l10n.stickerCute,
                gradient: OrbieGradients.stickerLilac,
                degrees: 7,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: const BoxDecoration(gradient: OrbieGradients.windowBar),
    child: Row(
      children: [
        for (final color in const [
          OrbieColors.pink,
          OrbieColors.lilac,
          OrbieColors.cyan,
        ])
          // Diameter 11 ditambah cincin putih 2.
          Container(
            width: 15,
            height: 15,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: OrbieColors.paper, width: 2),
            ),
          ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            context.l10n.heroWindow,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall,
          ),
        ),
      ],
    ),
  );
}

class _Sticker extends StatelessWidget {
  const _Sticker({
    required this.label,
    required this.gradient,
    required this.degrees,
  });

  final String label;
  final Gradient gradient;
  final double degrees;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: degrees * math.pi / 180,
    child: Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.only(left: 9, right: 12),
      decoration: ShapeDecoration(
        gradient: gradient,
        shape: const StadiumBorder(
          side: BorderSide(color: OrbieColors.paper, width: 2),
        ),
        shadows: OrbieShadows.sticker,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const OrbieStar(size: 13, color: OrbieColors.paper),
          const SizedBox(width: 5),
          Text(
            label,
            style: context.text.bodySmall!.copyWith(color: OrbieColors.ink),
          ),
        ],
      ),
    ),
  );
}
