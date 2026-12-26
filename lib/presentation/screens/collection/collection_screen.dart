import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../domain/entities/composition.dart';
import '../../../domain/entities/saved_design.dart';
import '../../illustration/composition_art.dart';
import '../../illustration/orbie_icons.dart';
import '../../illustration/orbie_star.dart';
import '../../state/catalog_state.dart';
import '../../state/composer_state.dart';
import '../../state/saved_designs_state.dart';
import '../../state/toast_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gloss.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_header.dart';
import '../../widgets/orbie_sheet.dart';
import '../../widgets/page_frame.dart';
import '../composer/save_flow.dart';
import 'design_folder_card.dart';
import 'rename_form.dart';

enum _MenuAction { open, rename, delete }

enum _DirtyChoice { discard, saveFirst }

class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final designs = ref.watch(savedDesignsProvider);
    final records = designs.value;
    final showcases = ref.watch(catalogContextProvider).showcases;
    final title = GradientText(l10n.savedDesignsTitle, style: orbiePageTitle);

    final List<Widget> content;
    if (records == null && designs.isLoading) {
      content = [title];
    } else if (records == null) {
      content = [
        title,
        _Message(title: l10n.changeFailed, body: ''),
        OrbieButton(
          label: l10n.retry,
          onPressed: () => ref.invalidate(savedDesignsProvider),
        ),
      ];
    } else if (records.isEmpty) {
      content = [
        title,
        _Message(
          art: showcases.elementAtOrNull(1),
          title: l10n.collectionEmptyTitle,
          body: l10n.collectionEmptyBody(SavedSlotRecord.slotCount),
        ),
        OrbieButton(
          label: l10n.startCreating,
          onPressed: () => context.push('/racik'),
        ),
      ];
    } else {
      final tiles = <Widget>[
        for (final (i, r) in records.indexed)
          DesignFolderCard(
            record: r,
            tint: i,
            onOpen: () => _open(context, ref, r),
            onMenu: () => _menu(context, ref, r),
          ),
        if (records.length < SavedSlotRecord.slotCount)
          NewDesignTile(onTap: () => _startNew(context, ref)),
      ];
      content = [
        title,
        const SizedBox(height: 4),
        Text(
          l10n.collectionCount(records.length, SavedSlotRecord.slotCount),
          style: context.text.bodyMedium,
        ),
        const SizedBox(height: 10),
        _SlotMeter(records.length),
        const SizedBox(height: 18),
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 20),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Expanded(child: tiles[i]),
                Expanded(
                  child: i + 1 < tiles.length
                      ? tiles[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ];
    }
    return PageFrame(
      header: const OrbieHeader(),
      body: PageBody(children: content),
    );
  }

  /// True bila racikan aktif boleh diganti: bersih, dibuang, atau baru disimpan.
  Future<bool> _guard(BuildContext context, WidgetRef ref) async {
    if (!ref.read(composerProvider).isDirty) return true;
    final l10n = context.l10n;
    final choice = await showChoiceSheet<_DirtyChoice>(
      context,
      title: l10n.dirtyTitle,
      body: l10n.dirtyBody,
      choices: [
        (
          label: l10n.saveFirst,
          style: OrbieButtonStyle.pink,
          value: _DirtyChoice.saveFirst,
        ),
        (
          label: l10n.continueWithoutSaving,
          style: OrbieButtonStyle.danger,
          value: _DirtyChoice.discard,
        ),
        (label: l10n.cancel, style: OrbieButtonStyle.outline, value: null),
      ],
    );
    if (choice == null || !context.mounted) return false;
    return choice == _DirtyChoice.discard || await startSaveFlow(context, ref);
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    SavedSlotRecord record,
  ) async {
    final codec = ref.read(catalogContextProvider).codec;
    final toast = ref.read(toastProvider.notifier);
    if (codec.decode(record.payload) == null) {
      toast.error((l) => l.rejectRestore);
      return;
    }
    if (ref.read(composerProvider).linkedSlotId != record.slotId) {
      if (!await _guard(context, ref) || !context.mounted) return;
      // Dibaca ulang karena "Simpan dahulu" bisa menimpa slot ini.
      final current = ref
          .read(savedDesignsProvider.notifier)
          .inSlot(record.slotId);
      final design = current == null ? null : codec.decode(current.payload);
      if (design == null) {
        toast.error((l) => l.rejectRestore);
        return;
      }
      ref.read(composerProvider.notifier).open(design, record.slotId);
    }
    context.push('/racik');
  }

  Future<void> _startNew(BuildContext context, WidgetRef ref) async {
    if (!await _guard(context, ref) || !context.mounted) return;
    ref.read(composerProvider.notifier).reset();
    context.push('/racik');
  }

  Future<void> _menu(
    BuildContext context,
    WidgetRef ref,
    SavedSlotRecord record,
  ) async {
    final l10n = context.l10n;
    const line = BoxDecoration(
      border: Border(bottom: BorderSide(color: OrbieColors.cardLine)),
    );
    final action = await showOrbieSheet<_MenuAction>(
      context,
      title: record.nameIn(l10n),
      builder: (context) => Column(
        children: [
          MenuRow(
            icon: OrbieIcons.folder,
            label: l10n.openInComposer,
            decoration: line,
            onTap: () => Navigator.pop(context, _MenuAction.open),
          ),
          MenuRow(
            icon: OrbieIcons.edit,
            label: l10n.rename,
            decoration: line,
            onTap: () => Navigator.pop(context, _MenuAction.rename),
          ),
          MenuRow(
            icon: OrbieIcons.delete,
            label: l10n.deleteDesign,
            color: OrbieColors.errorText,
            onTap: () => Navigator.pop(context, _MenuAction.delete),
          ),
        ],
      ),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _MenuAction.open:
        await _open(context, ref, record);
      case _MenuAction.rename:
        final renamed = await showOrbieSheet<bool>(
          context,
          title: l10n.rename,
          builder: (_) => RenameForm(record: record),
        );
        if (renamed == true && context.mounted) {
          ref.read(toastProvider.notifier).show(ToastData((l) => l.renamed));
        }
      case _MenuAction.delete:
        await _delete(context, ref, record);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavedSlotRecord record,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showChoiceSheet<bool>(
      context,
      title: l10n.deleteTitle,
      body: l10n.deleteBody(record.slotId, record.nameIn(l10n)),
      choices: [
        (label: l10n.deleteDesign, style: OrbieButtonStyle.danger, value: true),
        (label: l10n.cancel, style: OrbieButtonStyle.outline, value: null),
      ],
    );
    if (confirmed != true || !context.mounted) return;
    final designs = ref.read(savedDesignsProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    try {
      final wasLinked = await designs.delete(record.slotId);
      toast.show(
        ToastData(
          (l) => l.designDeleted,
          actionLabel: (l) => l.undo,
          onAction: () async {
            try {
              await designs.undoDelete(record, relink: wasLinked);
            } on Object {
              toast.error((l) => l.changeFailed);
            }
          },
        ),
      );
    } on Object {
      toast.error((l) => l.changeFailed);
    }
  }
}

/// Lima bar: satu per slot, terisi sebanyak desain tersimpan.
class _SlotMeter extends StatelessWidget {
  const _SlotMeter(this.filled);

  final int filled;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (var i = 0; i < SavedSlotRecord.slotCount; i++)
        Expanded(
          child: Container(
            height: 10,
            decoration: i < filled
                ? ShapeDecoration(
                    gradient: OrbieGradients.meter,
                    shape: const StadiumBorder(),
                    shadows: OrbieShadows.meter,
                  )
                : const ShapeDecoration(
                    color: OrbieColors.paper,
                    shape: StadiumBorder(
                      side: BorderSide(color: OrbieColors.chrome),
                    ),
                  ),
            child: i < filled
                ? const CustomPaint(painter: GlossPainter(top: 1))
                : null,
          ),
        ),
    ],
  );
}

class _Message extends ConsumerWidget {
  const _Message({this.art, required this.title, required this.body});

  final Composition? art;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 20),
    child: Column(
      children: [
        if (art != null) ...[
          StagePanel(
            height: 230,
            stars: StarPatterns.panel,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: CompositionArt(
                composition: art!,
                rules: ref.watch(catalogContextProvider).rules,
                semanticLabel: context.l10n.compositionArt,
                inset: 60,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        Text(title, textAlign: TextAlign.center, style: orbieCardTitle),
        if (body.isNotEmpty) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              body,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge,
            ),
          ),
        ],
      ],
    ),
  );
}
