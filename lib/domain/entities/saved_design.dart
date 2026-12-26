import 'catalog_snapshot.dart';
import 'composition.dart';

/// Pemilik semua desain tersimpan: perangkat ini, bukan akun.
const deviceOwnerId = 'device';

/// Payload Saved-Design v3: tepat 7 key, tanpa harga, bahasa, atau seleksi.
class SavedDesignV3 {
  const SavedDesignV3({required this.identity, required this.composition});

  static const schemaVersion = 3;
  static const identityRotation = [0, 0, 0, 1];

  final CatalogIdentity identity;
  final Composition composition;

  Map<String, Object?> toJson() => {
    'designSchemaVersion': schemaVersion,
    'starterId': identity.starterId,
    'fixtureVersion': identity.fixtureVersion,
    'catalogId': identity.catalogId,
    'catalogVersion': identity.catalogVersion,
    'instances': [
      for (final i in composition.instances)
        {'id': i.id, 'productId': i.productId, 'colorId': i.colorId},
    ],
    'attachments': [
      for (final a in composition.attachments)
        {
          'parentInstance': a.parentInstance,
          'parentAnchor': a.parentAnchor,
          'childInstance': a.childInstance,
          'childAnchor': a.childAnchor,
          'rotationOffset': identityRotation,
        },
    ],
  };
}

/// Satu slot terisi. Metadata ini berada di luar payload v3.
class SavedSlotRecord {
  const SavedSlotRecord({
    required this.slotId,
    required this.displayName,
    required this.lastSavedAt,
    required this.revisionToken,
    required this.payload,
    this.thumbnail,
  });

  static const slotCount = 5;
  static const maxNameLength = 60;

  /// Nomor slot tetap, 1 sampai 5.
  final int slotId;

  /// Kosong berarti memakai nama otomatis sesuai bahasa aktif.
  final String displayName;
  final DateTime lastSavedAt;
  final String revisionToken;

  /// Payload mentah. Harus divalidasi sebelum dipakai.
  final Map<String, Object?> payload;
  final String? thumbnail;
}
