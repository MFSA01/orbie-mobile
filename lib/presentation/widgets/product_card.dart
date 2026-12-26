import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../../core/theme/orbie_theme.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/catalog_product.dart';
import '../illustration/product_art.dart';
import 'context_ext.dart';
import 'shaped_card.dart';
import 'tappable.dart';

/// Kartu produk di Katalog dan daftar mendatar Beranda.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final CatalogProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    radius: 18,
    builder: (context, pressed) => ShapedCard(
      corner: CardCorner.fold,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      color: pressed ? OrbieColors.mist : OrbieColors.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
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
              errorBuilder: (_, _, _) =>
                  ProductArt(product: product, size: 104),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name.of(context.lang),
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  formatRupiah(product.price),
                  style: orbiePrice.copyWith(height: 20 / 14),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
