import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'catalog_state.dart';

class ServerUnavailableException implements Exception {
  const ServerUnavailableException();
}

/// Satu pintu pengecekan server untuk aksi yang memerlukan backend.
/// Nanti penyimpanan cloud dapat memakai guard yang sama.
class ServerGuard {
  const ServerGuard(this._ref);

  final Ref _ref;

  Future<void> requireAvailable() async {
    final available = await _ref
        .read(catalogProvider.notifier)
        .ensureServerAvailable();
    if (!available) throw const ServerUnavailableException();
  }
}

final serverGuardProvider = Provider<ServerGuard>((ref) => ServerGuard(ref));
