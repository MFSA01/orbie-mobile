import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../illustration/orbie_icons.dart';
import '../../state/catalog_state.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_header.dart';
import '../../widgets/page_frame.dart';
import '../../widgets/product_card.dart';
import 'jump_ring_card.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  ProductRole? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    final all = catalog.cards;
    final shown = [
      for (final p in all)
        if (_filter == null || p.role == _filter) p,
    ];
    const filters = [
      null,
      ProductRole.base,
      ProductRole.chain,
      ProductRole.charm,
    ];
    return PageFrame(
      header: const OrbieHeader(),
      body: PageBody(
        children: [
          GradientText(l10n.navCatalog, style: context.text.displaySmall!),
          const SizedBox(height: 4),
          Text(l10n.catalogBody(all.length), style: context.text.bodyLarge),
          const SizedBox(height: 20),
          const _Notice(),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in filters)
                FilterChipPill(
                  label: f?.labelIn(l10n) ?? l10n.filterAll,
                  selected: f == _filter,
                  onTap: () => setState(() => _filter = f),
                ),
            ],
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < shown.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                for (var j = i; j < i + 2; j++)
                  Expanded(
                    child: j < shown.length
                        ? ProductCard(
                            product: shown[j],
                            onTap: () => context.go('/katalog/${shown[j].id}'),
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ],
          if (_filter == null)
            for (final p in catalog.byRole(ProductRole.connector)) ...[
              const SizedBox(height: 20),
              JumpRingCard(product: p),
            ],
        ],
      ),
    );
  }
}

/// Pengingat bahwa katalog hanya referensi desain.
class _Notice extends StatelessWidget {
  const _Notice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      gradient: OrbieGradients.notice,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: OrbieColors.warningLine),
    ),
    child: Row(
      spacing: 10,
      children: [
        const OrbieIcon(OrbieIcons.info, color: OrbieColors.ink),
        Expanded(
          child: Text(
            context.l10n.referenceNotice,
            style: context.text.bodySmall!.copyWith(color: OrbieColors.ink),
          ),
        ),
      ],
    ),
  );
}
