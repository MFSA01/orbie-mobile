import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../illustration/composition_art.dart';
import '../../illustration/orbie_icons.dart';
import '../../state/catalog_state.dart';
import '../../state/composer_state.dart';
import '../../state/saved_designs_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/shaped_card.dart';
import '../../widgets/tappable.dart';

/// Hanya tampil bila ada racikan yang tertaut atau belum disimpan.
class ContinueCard extends ConsumerWidget {
  const ContinueCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final composer = ref.watch(composerProvider);
    if (!composer.isDirty && composer.linkedSlotId == null) {
      return const SizedBox.shrink();
    }
    ref.watch(savedDesignsProvider);
    final record = ref
        .read(savedDesignsProvider.notifier)
        .inSlot(composer.linkedSlotId);
    final rules = ref.watch(catalogContextProvider).rules;
    final l10n = context.l10n;
    final price = formatRupiah(rules.total(composer.composition));
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Tappable(
        onTap: () => context.push('/racik'),
        radius: 18,
        builder: (context, pressed) => ShapedCard(
          color: pressed ? OrbieColors.mist : OrbieColors.paper,
          padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
          child: Row(
            children: [
              StagePanel(
                width: 68,
                height: 84,
                radius: 14,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CompositionArt(
                    composition: composer.composition,
                    rules: rules,
                    semanticLabel: l10n.compositionArt,
                    inset: 60,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.continueDesign,
                      style: context.text.bodySmall!.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      record?.nameIn(l10n) ?? l10n.newDesign,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    _price(
                      context,
                      price,
                      composer.isDirty ? l10n.priceNotSaved(price) : price,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const OrbieIcon(OrbieIcons.forward, color: OrbieColors.ink),
            ],
          ),
        ),
      ),
    );
  }

  /// Harga biru, sisa kalimatnya mengikuti warna teks pendamping.
  Widget _price(BuildContext context, String price, String full) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: price, style: orbiePrice),
        TextSpan(text: full.replaceFirst(price, '')),
      ],
    ),
    style: context.text.bodyMedium,
  );
}
