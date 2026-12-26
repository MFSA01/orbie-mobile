import 'package:flutter/material.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../widgets/brand_links.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_header.dart';

/// Penutup Beranda: logo, slogan, dan tautan merek.
class HomeClosing extends StatelessWidget {
  const HomeClosing({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const OrbieLogo(),
      const SizedBox(height: 8),
      Text(
        context.l10n.slogan,
        textAlign: TextAlign.center,
        style: context.text.titleMedium,
      ),
      const SizedBox(height: 16),
      const BrandLinks(),
      const SizedBox(height: 16),
      Text(
        context.l10n.copyright,
        style: context.text.bodySmall!.copyWith(color: OrbieColors.inkMuted),
      ),
    ],
  );
}
