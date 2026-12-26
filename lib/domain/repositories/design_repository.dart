import '../entities/saved_design.dart';

/// Lima slot tetap per pemilik. Setiap operasi berhasil seluruhnya atau melempar.
abstract class DesignRepository {
  Future<List<SavedSlotRecord>> loadSlots(String ownerId);

  /// Mengisi atau menimpa satu slot. Waktu simpan dan revisi dibuat di sini.
  Future<SavedSlotRecord> saveSlot({
    required String ownerId,
    required int slotId,
    required String displayName,
    required SavedDesignV3 design,
  });

  Future<void> renameSlot({
    required String ownerId,
    required int slotId,
    required String displayName,
  });

  Future<void> deleteSlot({required String ownerId, required int slotId});

  /// Mengembalikan slot yang baru dihapus. Gagal bila slot sudah terisi lagi.
  Future<void> restoreSlot({
    required String ownerId,
    required SavedSlotRecord record,
  });
}
