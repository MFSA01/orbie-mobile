import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../illustration/orbie_star.dart';
import '../../illustration/product_art.dart';
import '../../state/catalog_state.dart';
import '../../state/composer_state.dart';
import '../../state/toast_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_header.dart';
import '../../widgets/page_frame.dart';
import '../../widgets/shaped_card.dart';
import '../not_found_screen.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  String? _colorId;

  void _use(CatalogProduct p, String colorId) {
    final result = ref
        .read(composerProvider.notifier)
        .useProduct(p.id, colorId);
    final toast = ref.read(toastProvider.notifier);
    if (result.rejection case final r?) {
      toast.error(rejectionMessage(r));
    } else {
      toast.hide();
    }
    context.push('/racik');
  }

  @override
  Widget build(BuildContext context) {
    final p = ref
        .watch(catalogContextProvider)
        .cards
        .where((p) => p.id == widget.productId)
        .firstOrNull;
    if (p == null) return const NotFoundView();
    final l10n = context.l10n;
    final color = p.colorOrDefault(_colorId);
    final specs = [
      (l10n.material, p.material.of(context.lang)),
      (l10n.size, p.size.of(context.lang)),
      if (p.slotCount > 0) (l10n.holds, l10n.holdsCharms(p.charmCapacity)),
    ];
    return PageFrame(
      header: OrbieHeader(
        backLabel: l10n.navCatalog,
        onBack: () => context.go('/katalog'),
      ),
      body: PageBody(
        children: [
          GradientText(
            p.name.of(context.lang),
            style: context.text.headlineMedium!,
          ),
          const SizedBox(height: 4),
          Text(
            formatRupiah(p.price),
            style: context.text.titleLarge!.copyWith(
              // Biru tua supaya tetap terbaca di atas latar pastel.
              color: OrbieColors.blueDeep,
              fontFeatures: tabularFigures,
            ),
          ),
          const SizedBox(height: 4),
          Text(l10n.priceEach, style: context.text.bodySmall),
          const SizedBox(height: 16),
          StagePanel(
            height: 280,
            stars: StarPatterns.panel,
            child: Center(
              child: ProductArt(product: p, colorId: color.id, size: 200),
            ),
          ),
          const SizedBox(height: 16),
          ColorDots(
            colors: p.selectableColors,
            selected: color,
            onSelect: (c) => setState(() => _colorId = c.id),
          ),
          const SizedBox(height: 16),
          OrbieButton(
            label: p.role == ProductRole.charm
                ? l10n.addToDesign
                : l10n.useInDesign,
            onPressed: () => _use(p, color.id),
          ),
          const SizedBox(height: 16),
          ShapedCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final (label, value) in specs)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 80,
                          child: Text(label, style: context.text.bodyMedium),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(value, style: context.text.labelMedium),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.illustrationNote,
            style: context.text.bodySmall!.copyWith(
              color: OrbieColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
