import '../../domain/entities/saved_design.dart';
import '../../domain/repositories/design_repository.dart';
import 'mock_saved_designs_data.dart';

/// Penyimpanan di memori. Isinya hilang saat aplikasi ditutup.
class MockDesignRepository implements DesignRepository {
  MockDesignRepository({
    int sampleCount = 3,
    this.latency = const Duration(milliseconds: 150),
  }) : _slots = {
         deviceOwnerId: {
           for (final r in mockSavedSlots(sampleCount)) r.slotId: r,
         },
       };

  final Duration latency;
  final Map<String, Map<int, SavedSlotRecord>> _slots;
  int _revision = 0;

  Map<int, SavedSlotRecord> _of(String ownerId) =>
      _slots.putIfAbsent(ownerId, () => {});

  @override
  Future<List<SavedSlotRecord>> loadSlots(String ownerId) async {
    await Future<void>.delayed(latency);
    return _of(ownerId).values.toList()
      ..sort((a, b) => a.slotId.compareTo(b.slotId));
  }

  @override
  Future<SavedSlotRecord> saveSlot({
    required String ownerId,
    required int slotId,
    required String displayName,
    required SavedDesignV3 design,
  }) async {
    RangeError.checkValueInInterval(slotId, 1, SavedSlotRecord.slotCount);
    await Future<void>.delayed(latency);
    return _of(ownerId)[slotId] = SavedSlotRecord(
      slotId: slotId,
      displayName: displayName,
      lastSavedAt: DateTime.now(),
      revisionToken: 'rev-${++_revision}',
      payload: design.toJson(),
    );
  }

  @override
  Future<void> renameSlot({
    required String ownerId,
    required int slotId,
    required String displayName,
  }) async {
    await Future<void>.delayed(latency);
    final old = _of(ownerId)[slotId];
    if (old == null) throw StateError('Slot $slotId kosong');
    _of(ownerId)[slotId] = SavedSlotRecord(
      slotId: slotId,
      displayName: displayName,
      lastSavedAt: old.lastSavedAt,
      revisionToken: 'rev-${++_revision}',
      payload: old.payload,
      thumbnail: old.thumbnail,
    );
  }

  @override
  Future<void> deleteSlot({
    required String ownerId,
    required int slotId,
  }) async {
    await Future<void>.delayed(latency);
    _of(ownerId).remove(slotId);
  }

  @override
  Future<void> restoreSlot({
    required String ownerId,
    required SavedSlotRecord record,
  }) async {
    await Future<void>.delayed(latency);
    if (_of(ownerId).containsKey(record.slotId)) {
      throw StateError('Slot ${record.slotId} sudah terisi');
    }
    _of(ownerId)[record.slotId] = record;
  }
}
