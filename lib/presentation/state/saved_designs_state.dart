import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/repositories_provider.dart';
import '../../domain/entities/composition.dart';
import '../../domain/entities/saved_design.dart';
import 'catalog_state.dart';
import 'composer_state.dart';

/// Slot terisi di perangkat ini, urut nomor slot. Tidak bergantung pada akun.
class SavedDesignsNotifier extends AsyncNotifier<List<SavedSlotRecord>> {
  @override
  Future<List<SavedSlotRecord>> build() =>
      ref.watch(designRepositoryProvider).loadSlots(deviceOwnerId);

  Future<void> _reload() async => state = AsyncData(
    await ref.read(designRepositoryProvider).loadSlots(deviceOwnerId),
  );

  /// Slot kosong bernomor terkecil, atau null bila sudah 5/5.
  int? get firstFreeSlot {
    final used = {for (final r in state.value ?? const []) r.slotId};
    for (var n = 1; n <= SavedSlotRecord.slotCount; n++) {
      if (!used.contains(n)) return n;
    }
    return null;
  }

  SavedSlotRecord? inSlot(int? slotId) =>
      state.value?.where((r) => r.slotId == slotId).firstOrNull;

  /// Menyimpan racikan aktif ke slot lalu menautkannya.
  Future<void> saveActive({required int slotId, required String name}) async {
    final Composition composition = ref.read(composerProvider).composition;
    await ref
        .read(designRepositoryProvider)
        .saveSlot(
          ownerId: deviceOwnerId,
          slotId: slotId,
          displayName: name,
          design: ref.read(catalogContextProvider).codec.encode(composition),
        );
    ref.read(composerProvider.notifier).link(slotId, composition);
    await _reload();
  }

  Future<void> rename(int slotId, String name) async {
    await ref
        .read(designRepositoryProvider)
        .renameSlot(ownerId: deviceOwnerId, slotId: slotId, displayName: name);
    await _reload();
  }

  /// Mengembalikan true bila slot itu sedang tertaut ke racikan aktif.
  Future<bool> delete(int slotId) async {
    await ref
        .read(designRepositoryProvider)
        .deleteSlot(ownerId: deviceOwnerId, slotId: slotId);
    final linked = ref.read(composerProvider).linkedSlotId == slotId;
    if (linked) ref.read(composerProvider.notifier).unlink();
    await _reload();
    return linked;
  }

  Future<void> undoDelete(
    SavedSlotRecord record, {
    required bool relink,
  }) async {
    await ref
        .read(designRepositoryProvider)
        .restoreSlot(ownerId: deviceOwnerId, record: record);
    final saved = ref.read(catalogContextProvider).codec.decode(record.payload);
    if (relink &&
        saved != null &&
        ref.read(composerProvider).linkedSlotId == null) {
      ref.read(composerProvider.notifier).link(record.slotId, saved);
    }
    await _reload();
  }
}

final savedDesignsProvider =
    AsyncNotifierProvider<SavedDesignsNotifier, List<SavedSlotRecord>>(
      SavedDesignsNotifier.new,
    );
