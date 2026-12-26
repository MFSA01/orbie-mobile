import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../illustration/orbie_icons.dart';
import '../illustration/orbie_star.dart';
import 'context_ext.dart';
import 'tappable.dart';

/// Logo ORBIÉ 92 × 32. Rasio berkas 460 × 160 dikunci lewat [AspectRatio].
class OrbieLogo extends StatelessWidget {
  const OrbieLogo({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 92,
    child: AspectRatio(
      aspectRatio: 460 / 160,
      child: Image.asset(
        'assets/images/header.png',
        fit: BoxFit.contain,
        semanticLabel: 'ORBIÉ',
        filterQuality: FilterQuality.medium,
      ),
    ),
  );
}

/// Header transparan 60: logo dan dua bintang, atau tombol kembali dan logo.
class OrbieHeader extends StatelessWidget {
  const OrbieHeader({super.key, this.backLabel, this.onBack});

  final String? backLabel;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _bar(context),
      if (backLabel == null) ...const [
        Positioned(right: 20, top: 16, child: OrbieStar(size: 20)),
        Positioned(
          right: 42,
          top: 32,
          child: OrbieStar(size: 11, color: OrbieColors.lilac),
        ),
      ],
    ],
  );

  Widget _bar(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 60),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (backLabel != null)
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Tappable(
                  onTap: onBack,
                  label: '${context.l10n.back}: $backLabel',
                  radius: 12,
                  builder: (context, _) => ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 44,
                      minWidth: 44,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const OrbieIcon(
                          OrbieIcons.arrowLeft,
                          size: 24,
                          stroke: 1.75,
                          color: OrbieColors.ink,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            backLabel!,
                            style: context.text.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const OrbieLogo(),
        ],
      ),
    ),
  );
}
