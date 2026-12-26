import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../../domain/entities/composition.dart';
import '../../illustration/orbie_icons.dart';
import '../../illustration/product_art.dart';
import '../../state/catalog_state.dart';
import '../../state/composer_state.dart';
import '../../state/toast_state.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gloss.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/tappable.dart';

/// Panel bawah Racik: ring sambung, tab, kartu komponen, lalu inspector.
class ComponentPanel extends ConsumerWidget {
  const ComponentPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(composerProvider);
    final products = ref.watch(catalogContextProvider).byRole(state.tab);
    final notifier = ref.read(composerProvider.notifier);
    return Container(
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: OrbieColors.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          ...OrbieShadows.panel,
          const BoxShadow(color: OrbieColors.cardLine, offset: Offset(0, -1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _ConnectorRow(),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              label: context.l10n.componentType,
              container: true,
              explicitChildNodes: true,
              child: OrbieTabs(
                values: const [
                  ProductRole.base,
                  ProductRole.chain,
                  ProductRole.charm,
                ],
                selected: state.tab,
                labelOf: (r) => r.labelIn(context.l10n),
                onChanged: notifier.selectTab,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            key: ValueKey(state.tab),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
            child: Row(
              spacing: 8,
              children: [for (final p in products) _ComponentCard(product: p)],
            ),
          ),
          ConstrainedBox(
            // Setinggi baris warna, supaya ilustrasi tidak bergeser antar-isi.
            constraints: const BoxConstraints(minHeight: 78),
            child: const _Inspector(),
          ),
        ],
      ),
    );
  }
}

/// Ring sambung selalu terpasang, jadi hanya warnanya yang bisa diubah.
class _ConnectorRow extends ConsumerWidget {
  const _ConnectorRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(composerProvider);
    final part = state.composition.connector;
    final color = ref
        .watch(catalogContextProvider)
        .rules
        .product(part.productId)!
        .colorOrDefault(part.colorId);
    final selected =
        state.selectedProductId == null && state.selectedInstanceId == part.id;
    return Tappable(
      onTap: () => ref.read(composerProvider.notifier).selectInstance(part.id),
      selected: selected,
      radius: 14,
      builder: (context, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        // Garis terpilih lebih tebal 1, jadi padding dikurangi 1.
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 5) -
            EdgeInsets.all(selected ? 1 : 0),
        decoration: BoxDecoration(
          color: selected
              ? OrbieColors.pinkTint
              : pressed
              ? OrbieColors.mist
              : OrbieColors.frost,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? OrbieColors.pink : OrbieColors.cardLine,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          spacing: 10,
          children: [
            ColorDot(color: color),
            Expanded(
              child: Text(
                l10n.connectorColor(color.label.of(context.lang)),
                style: context.text.labelMedium,
              ),
            ),
            Text(
              l10n.change,
              style: context.text.labelMedium!.copyWith(
                color: OrbieColors.blueDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComponentCard extends ConsumerWidget {
  const _ComponentCard({required this.product});

  final CatalogProduct product;

  /// Nama ringkas: peran sudah terlihat dari tab.
  static final _role = RegExp(r'^Charm |^Base | Charm$| Base$');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(composerProvider);
    final installed = state.composition.instances
        .where((i) => i.productId == product.id)
        .toList();
    final isCharm = product.role == ProductRole.charm;
    final inUse = installed.isNotEmpty;
    final selected = state.selectedProductId == null
        ? !isCharm && installed.any((i) => i.id == state.selectedInstanceId)
        : state.selectedProductId == product.id;
    final compact = MediaQuery.sizeOf(context).height <= 720;
    final caption = switch (product.role) {
      ProductRole.charm => inUse ? l10n.inUseCount(installed.length) : '',
      ProductRole.chain => l10n.holdsCount(product.charmCapacity),
      _ => inUse ? l10n.inUse : '',
    };
    final nameStyle = context.text.labelSmall!.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Tappable(
      onTap: () => ref.read(composerProvider.notifier).selectCard(product.id),
      selected: selected,
      radius: 16,
      builder: (context, pressed) => Container(
        width: 112,
        // Garis terpilih lebih tebal 1, jadi padding dikurangi 1.
        padding:
            EdgeInsets.fromLTRB(10, compact ? 4 : 8, 10, compact ? 6 : 10) -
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
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ArtTile(
                  child: ProductArt(
                    product: product,
                    colorId: installed.firstOrNull?.colorId,
                    size: compact ? 40 : 48,
                  ),
                ),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.textScalerOf(context).scale(32),
                  ),
                  child: Text(
                    product.name.of(context.lang).replaceAll(_role, ''),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: nameStyle,
                  ),
                ),
                Text(
                  formatRupiah(product.price),
                  style: orbiePrice.copyWith(fontSize: 12, height: 18 / 12),
                ),
                if (!compact)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      caption,
                      style: context.text.bodySmall!.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
              ],
            ),
            if (isCharm || inUse)
              Positioned(
                top: -2,
                right: -4,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: OrbieColors.blue,
                    gradient: isCharm ? OrbieGradients.pinkRound : null,
                    boxShadow: isCharm
                        ? const [
                            BoxShadow(
                              color: OrbieColors.paper,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: CustomPaint(
                    painter: isCharm ? const GlossPainter(top: 1) : null,
                    child: Center(
                      child: OrbieIcon(
                        isCharm ? OrbieIcons.add : OrbieIcons.check,
                        size: 16,
                        stroke: 2.3,
                        color: isCharm ? OrbieColors.ink : OrbieColors.paper,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Alas pastel di belakang gambar komponen.
class ArtTile extends StatelessWidget {
  const ArtTile({
    super.key,
    this.padding = EdgeInsets.zero,
    required this.child,
  });

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: OrbieColors.frost,
      borderRadius: BorderRadius.circular(12),
      gradient: OrbieGradients.componentArt,
    ),
    child: Padding(
      padding: padding,
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    ),
  );
}

/// Kartu terpilih, warna bagian terpasang, atau charm terpasang.
class _Inspector extends ConsumerWidget {
  const _Inspector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(composerProvider);
    final rules = ref.watch(catalogContextProvider).rules;
    final card = rules.product(state.selectedProductId);
    if (card != null) return _SelectedCard(product: card);
    final part = state.composition.instance(state.selectedInstanceId);
    if (part == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        child: Text(
          state.composition.ringCharmLinks.isEmpty
              ? context.l10n.chainEmpty
              : context.l10n.pickCharm,
          style: context.text.bodyMedium,
        ),
      );
    }
    final product = rules.product(part.productId)!;
    return product.role == ProductRole.charm
        ? _InstalledCharm(part: part, product: product)
        : _InstalledPart(part: part, product: product);
  }
}

class _SelectedCard extends ConsumerWidget {
  const _SelectedCard({required this.product});

  final CatalogProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.cardSelected(product.name.of(context.lang)),
                style: context.text.bodySmall!.copyWith(color: OrbieColors.ink),
              ),
            ),
          ),
          const SizedBox(width: 12),
          OrbieButton(
            label: switch (product.role) {
              ProductRole.base => l10n.swapBase,
              ProductRole.chain => l10n.swapChain,
              _ => l10n.addCharm,
            },
            compact: true,
            expand: false,
            onPressed: () {
              final result = ref
                  .read(composerProvider.notifier)
                  .commitSelected();
              final toast = ref.read(toastProvider.notifier);
              if (result?.rejection case final r?) {
                toast.error(rejectionMessage(r));
              } else {
                toast.hide();
              }
            },
          ),
        ],
      ),
    );
  }
}

class _InstalledPart extends ConsumerWidget {
  const _InstalledPart({required this.part, required this.product});

  final DesignInstance part;
  final CatalogProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
        child: Text.rich(
          TextSpan(
            text: '${product.name.of(context.lang)}: ',
            children: [
              TextSpan(
                text: product
                    .colorOrDefault(part.colorId)
                    .label
                    .of(context.lang),
                style: const TextStyle(
                  color: OrbieColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          style: context.text.bodySmall,
        ),
      ),
      SingleChildScrollView(
        key: ValueKey(part.id),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Row(
          spacing: 6,
          children: [
            for (final c in product.selectableColors)
              ColorPill(
                color: c,
                selected: c.id == part.colorId,
                onTap: () => ref
                    .read(composerProvider.notifier)
                    .changeColor(part.id, c.id),
              ),
          ],
        ),
      ),
    ],
  );
}

class _InstalledCharm extends ConsumerWidget {
  const _InstalledCharm({required this.part, required this.product});

  final DesignInstance part;
  final CatalogProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = ref.watch(composerProvider).composition;
    final rules = ref.watch(catalogContextProvider).rules;
    final slot = rules.slotOf(c, part.id)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name.of(context.lang),
                  style: context.text.labelMedium,
                ),
                Text(
                  l10n.charmFixed(
                    slot,
                    product.colorOrDefault(part.colorId).label.of(context.lang),
                  ),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OrbieButton(
            label: l10n.remove,
            icon: OrbieIcons.delete,
            style: OrbieButtonStyle.danger,
            compact: true,
            expand: false,
            onPressed: () =>
                ref.read(composerProvider.notifier).remove(part.id),
          ),
        ],
      ),
    );
  }
}
