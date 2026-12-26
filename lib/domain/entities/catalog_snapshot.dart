import 'catalog_product.dart';

/// Identitas data yang harus cocok dengan setiap desain tersimpan.
class CatalogIdentity {
  const CatalogIdentity({
    required this.starterId,
    required this.fixtureVersion,
    required this.catalogId,
    required this.catalogVersion,
  });

  final String starterId;
  final String fixtureVersion;
  final String catalogId;
  final String catalogVersion;
}

/// Isi mentah dari repository. Belum tentu valid, lihat `CatalogContext.validate`.
class CatalogSnapshot {
  const CatalogSnapshot({
    required this.identity,
    required this.products,
    required this.starterDesign,
    this.showcaseDesigns = const [],
  });

  final CatalogIdentity identity;
  final List<CatalogProduct> products;

  /// Payload Saved-Design v3 untuk racikan awal.
  final Map<String, Object?> starterDesign;

  /// Contoh rangkaian untuk panel Masuk dan koleksi kosong.
  final List<Map<String, Object?>> showcaseDesigns;
}
