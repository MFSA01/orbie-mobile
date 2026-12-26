import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/catalog_product.dart';

/// Bagian Katalog yang harus digulir ke layar saat dibuka dari halaman lain.
enum CatalogTarget { filters, jumpRing }

class CatalogView {
  const CatalogView({this.filter, this.target});

  /// Null berarti semua produk.
  final ProductRole? filter;
  final CatalogTarget? target;
}

/// Tab Katalog tetap hidup saat berpindah tab, jadi filternya disimpan di sini
/// supaya Beranda bisa mengarahkannya.
class CatalogViewNotifier extends Notifier<CatalogView> {
  @override
  CatalogView build() => const CatalogView();

  void setFilter(ProductRole? role) => state = CatalogView(filter: role);

  /// Ring sambung hanya tampil di filter Semua.
  void showRole(ProductRole role) => state = role == ProductRole.connector
      ? const CatalogView(target: CatalogTarget.jumpRing)
      : CatalogView(filter: role, target: CatalogTarget.filters);

  void targetReached() => state = CatalogView(filter: state.filter);
}

final catalogViewProvider = NotifierProvider<CatalogViewNotifier, CatalogView>(
  CatalogViewNotifier.new,
);
