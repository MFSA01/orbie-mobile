import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../../domain/entities/composition.dart';
import '../../illustration/product_art.dart';
import '../../state/catalog_state.dart';
import '../../state/composer_state.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_sheet.dart';
import '../../widgets/tappable.dart';
import 'component_panel.dart';

/// Rincian bagian terpasang. Mengembalikan ID bagian yang diketuk.
Future<String?> showCompositionSheet(BuildContext context) => showOrbieSheet(
  context,
  title: context.l10n.activeComposition,
  builder: (_) => const _CompositionList(),
);

class _CompositionList extends ConsumerWidget {
  const _CompositionList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    final rules = catalog.rules;
    final c = ref.watch(composerProvider).composition;
    final slots = rules.slots(c);
    final chain = rules.product(c.chain.productId)!;
    final placements = c.placements(rules.capacityAnchors(chain));
    final parts = <DesignInstance>[
      c.base,
      c.connector,
      c.chain,
      for (final p in placements) p.charm,
    ];
    final ringCounts = <String, int>{};
    for (final part in c.instances) {
      final product = rules.product(part.productId)!;
      if (product.role == ProductRole.connector &&
          part.id != InstanceIds.connector) {
        ringCounts.update(part.productId, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.slotUsage(slots.used, slots.capacity),
          style: context.text.bodyMedium,
        ),
        for (final part in parts)
          _PartRow(part: part, slot: rules.slotOf(c, part.id)),
        for (final entry in ringCounts.entries)
          _RingAggregateRow(
            product: rules.product(entry.key)!,
            count: entry.value,
            colorId: c.connector.colorId,
          ),
        if (slots.used == 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.chainEmpty, style: context.text.bodyMedium),
          ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: OrbieGradients.track,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.total, style: context.text.labelMedium),
              ),
              Text(
                formatRupiah(rules.total(c)),
                style: orbieSheetTitle.copyWith(
                  // Biru tua supaya tetap terbaca di atas pastel.
                  color: OrbieColors.blueDeep,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(l10n.priceDisclaimer, style: context.text.bodySmall),
      ],
    );
  }
}

class _PartRow extends ConsumerWidget {
  const _PartRow({required this.part, required this.slot});

  final DesignInstance part;
  final int? slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref
        .watch(catalogContextProvider)
        .rules
        .product(part.productId)!;
    final color = product.colorOrDefault(part.colorId);
    final colorName = color.label.of(context.lang);
    return TappableRow(
      onTap: () => Navigator.pop(context, part.id),
      minHeight: 52,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: OrbieColors.cardLine)),
      ),
      children: [
        ArtTile(
          padding: const EdgeInsets.all(4),
          child: ProductArt(product: product, colorId: part.colorId, size: 32),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name.of(context.lang),
                style: context.text.labelMedium,
              ),
              Row(
                children: [
                  ColorDot(color: color, size: 10),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      slot == null
                          ? colorName
                          : '$colorName · ${context.l10n.slotLabel(slot!)}',
                      style: context.text.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Text(formatRupiah(product.price), style: orbiePrice),
      ],
    );
  }
}

/// Ring otomatis ditampilkan per jenis, bukan satu baris per charm.
class _RingAggregateRow extends ConsumerWidget {
  const _RingAggregateRow({
    required this.product,
    required this.count,
    required this.colorId,
  });

  final CatalogProduct product;
  final int count;
  final String colorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = product.colorOrDefault(colorId);
    final size =
        product.sizeBadge?.of(context.lang) ?? product.size.of(context.lang);
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: OrbieColors.cardLine)),
      ),
      child: Row(
        children: [
          ArtTile(
            padding: const EdgeInsets.all(4),
            child: ProductArt(product: product, colorId: colorId, size: 32),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.charmRingAggregate(size, count),
                  style: context.text.labelMedium,
                ),
                Row(
                  children: [
                    ColorDot(color: color, size: 10),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        color.label.of(context.lang),
                        style: context.text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(formatRupiah(product.price * count), style: orbiePrice),
        ],
      ),
    );
  }
}
