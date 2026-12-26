import 'package:flutter/material.dart';

import '../../../core/theme/orbie_gradients.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../illustration/product_art.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/shaped_card.dart';

/// Satu langkah di "Cara meracik". [number] mulai dari 1.
class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    required this.number,
    required this.product,
    this.colorId,
    required this.title,
    required this.body,
  });

  final int number;
  final CatalogProduct product;
  final String? colorId;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => ShapedCard(
    padding: const EdgeInsets.fromLTRB(14, 14, 18, 14),
    child: Row(
      children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: OrbieGradients
                .steps[(number - 1) % OrbieGradients.steps.length],
            borderRadius: BorderRadius.circular(16),
          ),
          child: ProductArt(product: product, colorId: colorId, size: 52),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.text.titleMedium!.copyWith(height: 24 / 17),
              ),
              Text(body, style: context.text.bodyMedium),
            ],
          ),
        ),
        const SizedBox(width: 12),
        ExcludeSemantics(
          child: GradientText(
            '$number'.padLeft(2, '0'),
            header: false,
            style: context.text.headlineMedium!,
            gradient: OrbieGradients.stepNumber,
          ),
        ),
      ],
    ),
  );
}
