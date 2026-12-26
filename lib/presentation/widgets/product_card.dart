import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../../core/theme/orbie_theme.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/catalog_product.dart';
import '../illustration/product_art.dart';
import '../state/catalog_state.dart';
import 'choices.dart';
import 'context_ext.dart';
import 'shaped_card.dart';
import 'tappable.dart';

/// Kartu produk di Katalog dan daftar mendatar Beranda. Mengisi tinggi induknya
/// supaya dua kartu sebaris sama tinggi.
class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final CatalogProduct product;
  final VoidCallback onTap;

  /// Titik warna yang tampil sebelum diringkas menjadi "+n".
  static const maxDots = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final starter = ref.watch(catalogContextProvider).starter;
    final isStarter =
        product.id == starter.base.productId ||
        product.id == starter.chain.productId;
    final name = product.name.of(context.lang);
    final price = formatRupiah(product.price);
    final specs =
        '${product.material.of(context.lang)} · '
        '${product.size.of(context.lang)}';
    final colorName = product.colorOrDefault(null).label.of(context.lang);
    return Tappable(
      onTap: onTap,
      radius: 18,
      label: [
        name,
        price,
        l10n.cardColors(product.selectableColors.length, colorName),
        specs,
        if (product.slotCount > 0) l10n.charmSlots(product.charmCapacity),
        if (isStarter) l10n.starter,
      ].join('. '),
      builder: (context, pressed) => ShapedCard(
        corner: CardCorner.fold,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        color: pressed ? OrbieColors.mist : OrbieColors.paper,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                _art(),
                if (isStarter)
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: InfoChip(l10n.starter, accent: true),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  Text(price, style: orbiePrice.copyWith(height: 20 / 14)),
                  const SizedBox(height: 6),
                  _colors(context, colorName),
                  const SizedBox(height: 4),
                  Text(
                    // Panjang dan lebar tidak terpisah di ujung baris.
                    specs.replaceAll(' × ', '\u00A0×\u00A0'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall!.copyWith(
                      height: 16 / 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (product.slotCount > 0) ...[
                    const SizedBox(height: 8),
                    InfoChip(l10n.charmSlots(product.charmCapacity)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _art() => Container(
    height: 132,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      gradient: OrbieGradients.productArt,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(12),
        topRight: Radius.circular(42),
        bottomLeft: Radius.circular(12),
        bottomRight: Radius.circular(12),
      ),
    ),
    child: SvgPicture.asset(
      'assets/products/${product.id}.svg',
      width: 104,
      height: 104,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => ProductArt(product: product, size: 104),
    ),
  );

  /// Hanya informasi. Warna dipilih di Detail atau Racik.
  Widget _colors(BuildContext context, String defaultName) {
    final colors = product.selectableColors;
    final rest = colors.length - maxDots;
    return Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final c in colors.take(maxDots)) ColorDot(color: c, size: 14),
        if (rest > 0) Text('+$rest', style: context.text.labelSmall),
        Text(
          defaultName,
          style: context.text.labelSmall!.copyWith(color: OrbieColors.inkMuted),
        ),
      ],
    );
  }
}
