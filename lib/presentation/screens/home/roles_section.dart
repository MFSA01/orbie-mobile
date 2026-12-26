import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../../domain/services/catalog_context.dart';
import '../../illustration/product_art.dart';
import '../../state/catalog_state.dart';
import '../../state/catalog_view_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/shaped_card.dart';
import '../../widgets/tappable.dart';

/// Empat peran bag charm: pemilih 01 sampai 04 dan satu panel penjelasan.
class RolesSection extends ConsumerStatefulWidget {
  const RolesSection({super.key});

  @override
  ConsumerState<RolesSection> createState() => _RolesSectionState();
}

class _RolesSectionState extends ConsumerState<RolesSection> {
  ProductRole _role = ProductRole.base;

  @override
  Widget build(BuildContext context) {
    const roles = ProductRole.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < roles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (var j = i; j < i + 2; j++)
                  Expanded(
                    child: _RoleTab(
                      number: j + 1,
                      label: roles[j].labelIn(context.l10n),
                      selected: roles[j] == _role,
                      onTap: () => setState(() => _role = roles[j]),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        ShapedCard(
          padding: const EdgeInsets.all(12),
          child: AnimatedSwitcher(
            duration: OrbieMotion.of(context, OrbieMotion.press),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: _RolePanel(key: ValueKey(_role), role: _role),
          ),
        ),
      ],
    );
  }
}

class _RoleTab extends StatelessWidget {
  const _RoleTab({
    required this.number,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    selected: selected,
    radius: 16,
    builder: (context, pressed) => Container(
      constraints: const BoxConstraints(minHeight: 48),
      // Garis terpilih lebih tebal 1, jadi padding dikurangi 1.
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 8) -
          EdgeInsets.all(selected ? 1 : 0),
      decoration: BoxDecoration(
        color: selected
            ? OrbieColors.pinkTint
            : pressed
            ? OrbieColors.mist
            : OrbieColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? OrbieColors.pink : OrbieColors.cardLine,
          width: selected ? 2 : 1,
        ),
        boxShadow: selected ? OrbieShadows.selected : null,
      ),
      child: Row(
        spacing: 8,
        children: [
          Text(
            '$number'.padLeft(2, '0'),
            style: orbieSlotLabel.copyWith(color: OrbieColors.inkMuted),
          ),
          Expanded(child: Text(label, style: context.text.labelMedium)),
        ],
      ),
    ),
  );
}

class _RolePanel extends ConsumerWidget {
  const _RolePanel({super.key, required this.role});

  final ProductRole role;

  /// Base, ring, dan rantai dari racikan awal, ditambah satu charm pilihan.
  (CatalogProduct, String?) _example(CatalogContext catalog) {
    final starter = catalog.starter;
    final part = switch (role) {
      ProductRole.base => starter.base,
      ProductRole.connector => starter.connector,
      ProductRole.chain => starter.chain,
      ProductRole.charm => null,
    };
    if (part != null) {
      return (catalog.rules.product(part.productId)!, part.colorId);
    }
    final charms = catalog.byRole(ProductRole.charm);
    return (
      charms.firstWhere((p) => p.featured, orElse: () => charms.first),
      null,
    );
  }

  String _body(
    BuildContext context,
    CatalogContext catalog,
    CatalogProduct product,
  ) {
    final l10n = context.l10n;
    switch (role) {
      case ProductRole.base:
        return l10n.roleBaseBody;
      case ProductRole.connector:
        return l10n.roleConnectorBody;
      case ProductRole.charm:
        return l10n.roleCharmBody(
          product.colorOrDefault(null).label.of(context.lang).toLowerCase(),
        );
      case ProductRole.chain:
        final counts = {
          for (final p in catalog.byRole(role)) p.charmCapacity,
        }.toList()..sort();
        final last = '${counts.removeLast()}';
        return l10n.roleChainBody(
          counts.isEmpty ? last : l10n.orLast(counts.join(', '), last),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    final (product, colorId) = _example(catalog);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StagePanel(
          height: 188,
          radius: 14,
          child: Center(
            child: ProductArt(product: product, colorId: colorId, size: 148),
          ),
        ),
        const SizedBox(height: 14),
        Text(_body(context, catalog, product), style: context.text.bodyMedium),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(
            product.name.of(context.lang),
            style: context.text.titleLarge,
          ),
        ),
        const SizedBox(height: 10),
        for (final (label, value, style) in [
          (l10n.simulatedPrice, formatRupiah(product.price), orbiePrice),
          (l10n.material, product.material.of(context.lang), null),
          (l10n.size, product.size.of(context.lang), null),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text.rich(
              TextSpan(
                text: '$label: ',
                children: [
                  TextSpan(
                    text: value,
                    style:
                        style ??
                        context.text.labelMedium!.copyWith(height: 21 / 14),
                  ),
                ],
              ),
              style: context.text.bodyMedium,
            ),
          ),
        const SizedBox(height: 6),
        Text(l10n.availableColors, style: context.text.bodyMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final c in product.selectableColors)
              InfoChip(c.label.of(context.lang), color: c),
          ],
        ),
        const SizedBox(height: 16),
        OrbieButton(
          label: l10n.viewInCatalog,
          style: OrbieButtonStyle.outline,
          onPressed: () {
            ref.read(catalogViewProvider.notifier).showRole(role);
            context.go('/katalog');
          },
        ),
      ],
    );
  }
}
