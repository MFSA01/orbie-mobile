import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../illustration/product_art.dart';
import '../../state/composer_state.dart';
import '../../state/toast_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_button.dart';

/// Ring sambung selalu terpasang, jadi kartunya hanya menawarkan warna.
class JumpRingCard extends ConsumerStatefulWidget {
  const JumpRingCard({super.key, required this.product});

  final CatalogProduct product;

  @override
  ConsumerState<JumpRingCard> createState() => _JumpRingCardState();
}

class _JumpRingCardState extends ConsumerState<JumpRingCard> {
  String? _colorId;

  void _use(String colorId) {
    ref.read(composerProvider.notifier).useProduct(widget.product.id, colorId);
    ref.read(toastProvider.notifier).hide();
    context.push('/racik');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = widget.product;
    final color = p.colorOrDefault(_colorId);
    final muted = context.text.bodyMedium!.copyWith(
      color: OrbieColors.nightText,
    );
    final strong = context.text.labelMedium!.copyWith(color: OrbieColors.paper);
    return NightPanel(
      child: Padding(
        // Isi 18 ditambah bingkai 1.
        padding: const EdgeInsets.all(19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const RadialGradient(
                      center: Alignment(-0.4, -0.6),
                      radius: 1.06,
                      colors: [OrbieColors.paper, Color(0xFFE4E9F6)],
                    ),
                  ),
                  child: ProductArt(product: p, colorId: color.id, size: 72),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          p.name.of(context.lang),
                          style: context.text.titleMedium!.copyWith(
                            color: OrbieColors.paper,
                          ),
                        ),
                      ),
                      Text(
                        formatRupiah(p.price),
                        style: context.text.labelLarge!.copyWith(
                          height: 22 / 15,
                          color: OrbieColors.cyan,
                          fontFeatures: tabularFigures,
                        ),
                      ),
                      Text(
                        l10n.priceEach,
                        style: context.text.bodySmall!.copyWith(
                          color: OrbieColors.nightText,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.ringBody, style: muted),
            const SizedBox(height: 8),
            Wrap(
              spacing: 20,
              children: [
                for (final (label, value) in [
                  (l10n.material, p.material.of(context.lang)),
                  (l10n.size, p.size.of(context.lang)),
                ])
                  Text.rich(
                    TextSpan(
                      text: '$label: ',
                      children: [TextSpan(text: value, style: strong)],
                    ),
                    style: muted,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ColorDots(
              colors: p.selectableColors,
              selected: color,
              textColor: OrbieColors.paper,
              mutedColor: OrbieColors.nightText,
              onSelect: (c) => setState(() => _colorId = c.id),
            ),
            const SizedBox(height: 16),
            OrbieButton(
              label: l10n.useInDesign,
              style: OrbieButtonStyle.outline,
              onPressed: () => _use(color.id),
            ),
          ],
        ),
      ),
    );
  }
}
