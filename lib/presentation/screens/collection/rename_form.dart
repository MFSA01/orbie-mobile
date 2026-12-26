import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/saved_design.dart';
import '../../state/saved_designs_state.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_text_field.dart';

/// Nama kosong diperbolehkan dan kembali ke nama otomatis.
class RenameForm extends ConsumerStatefulWidget {
  const RenameForm({super.key, required this.record});

  final SavedSlotRecord record;

  @override
  ConsumerState<RenameForm> createState() => _RenameFormState();
}

class _RenameFormState extends ConsumerState<RenameForm> {
  late final _name = TextEditingController(text: widget.record.displayName);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    if (name.length > SavedSlotRecord.maxNameLength) {
      setState(
        () => _error = l10n.designNameTooLong(SavedSlotRecord.maxNameLength),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(savedDesignsProvider.notifier)
          .rename(widget.record.slotId, name);
      if (mounted) Navigator.pop(context, true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.changeFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OrbieTextField(
        label: context.l10n.designName,
        controller: _name,
        hint: context.l10n.slotName(widget.record.slotId),
        error: _error,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: _busy ? null : _submit,
      ),
      const SizedBox(height: 16),
      OrbieButton(
        label: context.l10n.saveName,
        onPressed: _busy ? null : _submit,
      ),
    ],
  );
}
