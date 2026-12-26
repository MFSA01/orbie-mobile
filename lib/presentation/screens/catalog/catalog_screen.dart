import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_theme.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../state/catalog_state.dart';
import '../../state/catalog_view_state.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_header.dart';
import '../../widgets/page_frame.dart';
import '../../widgets/product_card.dart';
import '../../widgets/reference_notice.dart';
import 'jump_ring_card.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _filtersKey = GlobalKey();
  final _ringKey = GlobalKey();

  void _scrollTo(CatalogTarget target) {
    if (!mounted || ref.read(catalogViewProvider).target != target) return;
    ref.read(catalogViewProvider.notifier).targetReached();
    final key = target == CatalogTarget.jumpRing ? _ringKey : _filtersKey;
    final goal = key.currentContext;
    if (goal == null) return;
    Scrollable.ensureVisible(
      goal,
      duration: OrbieMotion.of(context, OrbieMotion.rise),
      curve: OrbieMotion.curve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    final CatalogView(:filter, :target) = ref.watch(catalogViewProvider);
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(target));
    }
    final all = catalog.cards;
    final shown = [
      for (final p in all)
        if (filter == null || p.role == filter) p,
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
          const ReferenceNotice(),
          const SizedBox(height: 20),
          Wrap(
            key: _filtersKey,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in filters)
                FilterChipPill(
                  label: f?.labelIn(l10n) ?? l10n.filterAll,
                  selected: f == filter,
                  onTap: () =>
                      ref.read(catalogViewProvider.notifier).setFilter(f),
                ),
            ],
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < shown.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  for (var j = i; j < i + 2; j++)
                    Expanded(
                      child: j < shown.length
                          ? ProductCard(
                              product: shown[j],
                              onTap: () =>
                                  context.go('/katalog/${shown[j].id}'),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ],
          if (filter == null)
            if (catalog.rules.product(CatalogIds.topRing) case final ring?) ...[
              const SizedBox(height: 20),
              // Hanya ring 10 mm yang punya kartu; ring 6 mm ikut otomatis.
              JumpRingCard(key: _ringKey, product: ring),
            ],
        ],
      ),
    );
  }
}
