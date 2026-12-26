import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../domain/entities/saved_design.dart';
import '../../illustration/composition_art.dart';
import '../../illustration/orbie_icons.dart';
import '../../state/catalog_state.dart';
import '../../state/composer_state.dart';
import '../../state/saved_designs_state.dart';
import '../../state/toast_state.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_card.dart';
import '../../widgets/orbie_sheet.dart';
import '../../widgets/orbie_text_field.dart';
import '../../widgets/tappable.dart';

/// Alur simpan dari Racik dan dari dirty guard. True hanya bila benar tersimpan.
Future<bool> startSaveFlow(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  try {
    await ref.read(savedDesignsProvider.future);
  } on Object {
    if (context.mounted) {
      ref.read(toastProvider.notifier).error((l) => l.changeFailed);
    }
    return false;
  }
  if (!context.mounted) return false;
  final composer = ref.read(composerProvider);
  final toast = ref.read(toastProvider.notifier);
  if (composer.linkedSlotId != null && !composer.isDirty) {
    toast.show(ToastData((l) => l.nothingToSave));
    return false;
  }
  final slotId = await showOrbieSheet<int>(
    context,
    title: l10n.saveDesign,
    builder: (_) => const _SaveForm(),
  );
  if (slotId == null) return false;
  if (context.mounted) {
    final router = GoRouter.of(context);
    toast.show(
      ToastData(
        (l) => l.designSaved(slotId),
        actionLabel: (l) => l.view,
        onAction: () => router.go('/koleksi'),
      ),
    );
  }
  return true;
}

class _SaveForm extends ConsumerStatefulWidget {
  const _SaveForm();

  @override
  ConsumerState<_SaveForm> createState() => _SaveFormState();
}

class _SaveFormState extends ConsumerState<_SaveForm> {
  final _name = TextEditingController();
  String? _nameError;
  String? _error;
  int? _replaceSlot;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(int slotId, String name) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(savedDesignsProvider.notifier)
          .saveActive(slotId: slotId, name: name);
      if (mounted) Navigator.pop(context, slotId);
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = context.l10n.changeFailed;
      });
    }
  }

  Future<void> _saveAsNew() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    if (name.length > SavedSlotRecord.maxNameLength) {
      setState(
        () =>
            _nameError = l10n.designNameTooLong(SavedSlotRecord.maxNameLength),
      );
      return;
    }
    final designs = ref.read(savedDesignsProvider.notifier);
    final free = designs.firstFreeSlot;
    if (free != null) return _save(free, name);

    final target = designs.inSlot(_replaceSlot);
    if (target == null) {
      setState(() => _error = l10n.pickReplace);
      return;
    }
    final confirmed = await showChoiceSheet<bool>(
      context,
      title: l10n.overwriteTitle(target.slotId),
      body: l10n.overwriteBody(target.nameIn(l10n)),
      choices: [
        (label: l10n.replace, style: OrbieButtonStyle.danger, value: true),
        (label: l10n.cancel, style: OrbieButtonStyle.outline, value: null),
      ],
    );
    if (confirmed == true && mounted) await _save(target.slotId, name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final records = ref.watch(savedDesignsProvider).value ?? const [];
    final composer = ref.watch(composerProvider);
    final linked = ref
        .read(savedDesignsProvider.notifier)
        .inSlot(composer.linkedSlotId);
    final full = records.length >= SavedSlotRecord.slotCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (linked != null) ...[
          OrbieButton(
            label: _saving ? l10n.saving : l10n.saveChanges,
            onPressed: _saving || !composer.isDirty
                ? null
                : () => _save(linked.slotId, linked.displayName),
          ),
          const SizedBox(height: 20),
          Text(l10n.orSaveCopy, style: context.text.bodyMedium),
          const SizedBox(height: 12),
        ],
        OrbieTextField(
          label: l10n.designName,
          controller: _name,
          hint: l10n.designNameHint,
          error: _nameError,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
          onSubmitted: _saving ? null : _saveAsNew,
        ),
        if (full) ...[
          const SizedBox(height: 16),
          Text(
            l10n.collectionFull(records.length),
            style: context.text.bodyMedium!.copyWith(color: OrbieColors.ink),
          ),
          for (final r in records) ...[
            const SizedBox(height: 8),
            _ReplaceOption(
              record: r,
              selected: r.slotId == _replaceSlot,
              onTap: () => setState(() {
                _replaceSlot = r.slotId;
                _error = null;
              }),
            ),
          ],
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          InlineError(_error!),
        ],
        const SizedBox(height: 16),
        OrbieButton(
          label: _saving
              ? l10n.saving
              : full
              ? l10n.replaceDesign
              : l10n.saveAsNew,
          style: linked != null
              ? OrbieButtonStyle.outline
              : full
              ? OrbieButtonStyle.blue
              : OrbieButtonStyle.pink,
          onPressed: _saving ? null : _saveAsNew,
        ),
      ],
    );
  }
}

class _ReplaceOption extends ConsumerWidget {
  const _ReplaceOption({
    required this.record,
    required this.selected,
    required this.onTap,
  });

  final SavedSlotRecord record;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogContextProvider);
    final design = catalog.codec.decode(record.payload);
    return Tappable(
      onTap: onTap,
      selected: selected,
      radius: 16,
      builder: (context, _) => Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8) -
            EdgeInsets.all(selected ? 1 : 0),
        decoration: orbieCardDecoration(
          radius: 16,
          line: selected ? OrbieColors.blue : OrbieColors.cardLine,
          width: selected ? 2 : 1,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              height: 44,
              child: design == null
                  ? null
                  : CompositionArt(
                      composition: design,
                      rules: catalog.rules,
                      semanticLabel: context.l10n.compositionArt,
                      inset: 70,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.nameIn(context.l10n),
                    style: context.text.labelMedium,
                  ),
                  Text(
                    context.l10n.slotLabel(record.slotId),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            if (selected)
              const OrbieIcon(
                OrbieIcons.check,
                stroke: 2.4,
                color: OrbieColors.blue,
              ),
          ],
        ),
      ),
    );
  }
}
