import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/repositories_provider.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/services/catalog_context.dart';

enum ServerStatus { online, problematic }

class CatalogData {
  const CatalogData({required this.context, required this.status});

  final CatalogContext context;
  final ServerStatus status;
}

/// Memuat katalog dari server lalu cadangan, dan menyimpan status server.
class CatalogController extends AsyncNotifier<CatalogData> {
  @override
  Future<CatalogData> build() async {
    final result = await ref.read(catalogRepositoryProvider).loadCatalog();
    return CatalogData(
      context: CatalogContext.validate(result.snapshot),
      status: result.source == CatalogSource.server
          ? ServerStatus.online
          : ServerStatus.problematic,
    );
  }

  void _markProblematic() {
    final current = state.value;
    if (current == null || current.status == ServerStatus.problematic) return;
    state = AsyncData(
      CatalogData(context: current.context, status: ServerStatus.problematic),
    );
  }

  /// Jalur pemulihan bersama: katalog hanya diganti setelah respons server
  /// tervalidasi. Bila gagal, katalog yang sedang dipakai tetap dipertahankan.
  Future<bool> _recoverFromServer() async {
    try {
      final result = await ref.read(catalogRepositoryProvider).loadCatalog();
      if (result.source != CatalogSource.server) {
        _markProblematic();
        return false;
      }
      final context = CatalogContext.validate(result.snapshot);
      state = AsyncData(
        CatalogData(context: context, status: ServerStatus.online),
      );
      return true;
    } on Object {
      _markProblematic();
      return false;
    }
  }

  /// Dipakai tombol Coba lagi dan saat aplikasi kembali dibuka.
  /// Katalog yang sedang dipakai tidak dilepas bila server masih bermasalah.
  Future<void> retryCatalog() async {
    if (state.value == null) {
      ref.invalidateSelf();
      return;
    }
    await _recoverFromServer();
  }

  /// Pengecekan segar sebelum aksi yang memerlukan server.
  Future<bool> ensureServerAvailable() async {
    final current = state.value;
    if (current == null) return false;
    final repository = ref.read(catalogRepositoryProvider);
    if (!await repository.checkServer()) {
      _markProblematic();
      return false;
    }
    if (current.status == ServerStatus.online) return true;
    return _recoverFromServer();
  }
}

final catalogProvider = AsyncNotifierProvider<CatalogController, CatalogData>(
  CatalogController.new,
  retry: (_, _) => null,
);

/// Satu state server turunan dari data katalog aktif.
final serverStatusProvider = Provider<ServerStatus?>(
  (ref) => ref.watch(catalogProvider).value?.status,
);

/// Dipakai layar di balik gerbang startup, setelah katalog pasti tersedia.
final catalogContextProvider = Provider<CatalogContext>(
  (ref) => ref.watch(catalogProvider).requireValue.context,
);
