import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/repositories_provider.dart';
import '../../domain/services/catalog_context.dart';

/// Memuat dan memvalidasi katalog. Kesalahan apa pun berujung ke layar Blocked.
final catalogProvider = FutureProvider<CatalogContext>((ref) async {
  final snapshot = await ref.watch(catalogRepositoryProvider).loadCatalog();
  return CatalogContext.validate(snapshot);
}, retry: (_, _) => null);

/// Dipakai layar di balik gerbang startup, setelah katalog pasti tersedia.
final catalogContextProvider = Provider<CatalogContext>(
  (ref) => ref.watch(catalogProvider).requireValue,
);
