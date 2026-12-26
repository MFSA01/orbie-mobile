import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../state/catalog_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_card.dart';
import '../../widgets/shaped_card.dart';

/// Struk racikan awal dan daftar harga per peran. Semua angka dari katalog.
class PriceSection extends ConsumerWidget {
  const PriceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    final starter = catalog.starter;
    final starterIds = {for (final i in starter.instances) i.productId};
    return NightPanel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 13, 13, 19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Receipt(),
            for (final role in ProductRole.values) ...[
              const SizedBox(height: 8),
              QuestionTile(
                question: role.labelIn(l10n),
                child: Column(
                  children: [
                    for (final (i, p) in catalog.byRole(role).indexed) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _PriceRow(
                        name: p.name.of(context.lang),
                        price: p.price,
                        detail: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (starterIds.contains(p.id))
                              InfoChip(l10n.starter, accent: true),
                            if (p.slotCount > 0)
                              InfoChip(l10n.charmSlots(p.charmCapacity)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              l10n.priceNote,
              style: context.text.bodySmall!.copyWith(
                color: OrbieColors.nightText,
              ),
            ),
            const SizedBox(height: 14),
            OrbieButton(
              label: l10n.startCreating,
              onPressed: () => context.push('/racik'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Receipt extends ConsumerWidget {
  const _Receipt();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    final rules = catalog.rules;
    final starter = catalog.starter;
    final slots = rules.slots(starter);
    return ShapedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.starterDesign, style: context.text.titleLarge),
          ),
          for (final part in starter.instances) ...[
            const SizedBox(height: 12),
            Builder(
              builder: (context) {
                final product = rules.product(part.productId)!;
                final color = product.colorOrDefault(part.colorId);
                return _PriceRow(
                  name: product.name.of(context.lang),
                  price: product.price,
                  detail: Row(
                    spacing: 6,
                    children: [
                      ColorDot(color: color, size: 12),
                      Expanded(
                        child: Text(
                          color.label.of(context.lang),
                          style: context.text.bodySmall,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: OrbieGradients.track,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.total, style: context.text.labelMedium),
                      Text(
                        l10n.slotsFilled(slots.used, slots.capacity),
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  formatRupiah(rules.total(starter)),
                  style: orbieSheetTitle.copyWith(
                    // Biru tua supaya tetap terbaca di atas pastel.
                    color: OrbieColors.blueDeep,
                    fontFeatures: tabularFigures,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.name,
    required this.price,
    required this.detail,
  });

  final String name;
  final int price;
  final Widget detail;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(name, style: context.text.labelMedium),
              detail,
            ],
          ),
        ),
        Text(formatRupiah(price), style: orbiePrice),
      ],
    ),
  );
}
