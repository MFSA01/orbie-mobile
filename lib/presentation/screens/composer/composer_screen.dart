import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../core/utils/format.dart';
import '../../illustration/composition_art.dart';
import '../../illustration/orbie_icons.dart';
import '../../illustration/orbie_star.dart';
import '../../state/catalog_state.dart';
import '../../state/composer_state.dart';
import '../../state/saved_designs_state.dart';
import '../../state/session_state.dart';
import '../../state/toast_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_toast.dart';
import '../../widgets/tappable.dart';
import 'component_panel.dart';
import 'composition_sheet.dart';
import 'save_flow.dart';

/// Layar Racik penuh: header, ilustrasi, panel komponen, lalu harga dan simpan.
class ComposerScreen extends StatelessWidget {
  const ComposerScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    body: Backdrop.composer(
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: const ToastHost(
              top: 64,
              // Mengisi layar. Bila layar terlalu pendek, halaman bisa digulir.
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(),
                        Expanded(child: _Canvas()),
                        SizedBox(height: 12),
                        ComponentPanel(),
                        _Footer(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(composerProvider);
    final notifier = ref.read(composerProvider.notifier);
    ref.watch(savedDesignsProvider);
    final record = ref
        .read(savedDesignsProvider.notifier)
        .inSlot(state.linkedSlotId);
    final starter = ref.watch(catalogContextProvider).starter;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          OrbieIconButton(
            icon: OrbieIcons.back,
            raised: true,
            label: l10n.back,
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    record?.nameIn(l10n) ?? l10n.newDesign,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium!.copyWith(height: 22 / 17),
                  ),
                ),
                Text(
                  state.isDirty
                      ? l10n.notSaved
                      : record != null
                      ? l10n.statusSaved
                      : l10n.statusClean,
                  style: context.text.bodySmall!.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OrbieIconButton(
            icon: OrbieIcons.undo,
            raised: true,
            label: l10n.undo,
            onPressed: state.canUndo
                ? () {
                    notifier.undo();
                    ref.read(toastProvider.notifier).hide();
                  }
                : null,
          ),
          const SizedBox(width: 8),
          OrbieIconButton(
            icon: OrbieIcons.restart,
            raised: true,
            label: l10n.startOver,
            onPressed: state.composition == starter
                ? null
                : () {
                    notifier.startOver();
                    ref
                        .read(toastProvider.notifier)
                        .show(ToastData((l) => l.startedOver));
                  },
          ),
        ],
      ),
    );
  }
}

class _Canvas extends ConsumerWidget {
  const _Canvas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(composerProvider);
    final rules = ref.watch(catalogContextProvider).rules;
    final slots = rules.slots(state.composition);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: StagePanel(
        minHeight: 240,
        stars: StarPatterns.panel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    left: 8,
                    top: 8,
                    right: 8,
                    bottom: 8,
                    child: CompositionArt(
                      composition: state.composition,
                      rules: rules,
                      semanticLabel: l10n.compositionArt,
                      languageCode: context.lang,
                      selectedInstanceId: state.selectedInstanceId,
                      onSelect: ref
                          .read(composerProvider.notifier)
                          .selectInstance,
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: IgnorePointer(
                      child: OrbieBadge(
                        l10n.slotUsage(slots.used, slots.capacity),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: const Color(0xF0FFF0CC),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                spacing: 8,
                children: [
                  const OrbieIcon(
                    OrbieIcons.info,
                    size: 18,
                    color: OrbieColors.ink,
                  ),
                  Expanded(
                    child: Text(
                      l10n.referenceNotice,
                      style: context.text.labelSmall!.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends ConsumerWidget {
  const _Footer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final composition = ref.watch(composerProvider).composition;
    final total = formatRupiah(
      ref.watch(catalogContextProvider).rules.total(composition),
    );
    final ready = !ref.watch(sessionProvider).isLoading;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        10 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: OrbieColors.paper,
        border: Border(top: BorderSide(color: OrbieColors.cardLine)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Tappable(
                    label: '${l10n.total} $total. ${l10n.viewDetails}',
                    radius: 12,
                    onTap: () async {
                      final id = await showCompositionSheet(context);
                      if (id != null) {
                        ref.read(composerProvider.notifier).selectInstance(id);
                      }
                    },
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.simulatedPrice,
                          style: context.text.bodySmall!.copyWith(
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          total,
                          style: orbieSheetTitle.copyWith(
                            height: 24 / 20,
                            color: OrbieColors.blue,
                            fontFeatures: tabularFigures,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.viewDetails,
                                style: context.text.bodySmall!.copyWith(
                                  color: OrbieColors.blueDeep,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            const RotatedBox(
                              quarterTurns: 3,
                              child: OrbieIcon(
                                OrbieIcons.forward,
                                size: 14,
                                stroke: 2.2,
                                color: OrbieColors.blueDeep,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OrbieButton(
                label: l10n.saveDesign,
                expand: false,
                onPressed: ready ? () => startSaveFlow(context, ref) : null,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.priceDisclaimer,
            style: context.text.labelSmall!.copyWith(
              color: OrbieColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
