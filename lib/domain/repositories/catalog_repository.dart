import '../entities/catalog_snapshot.dart';

enum CatalogSource { server, fallback }

/// Hasil pemuatan katalog beserta asal datanya.
class CatalogLoadResult {
  const CatalogLoadResult({required this.snapshot, required this.source});

  final CatalogSnapshot snapshot;
  final CatalogSource source;
}

abstract class CatalogRepository {
  /// Server lebih dulu, lalu salinan cadangan bila server bermasalah.
  Future<CatalogLoadResult> loadCatalog();

  /// Pengecekan segar ke endpoint kesehatan server.
  Future<bool> checkServer();
}
