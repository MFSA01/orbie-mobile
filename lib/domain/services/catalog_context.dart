import '../entities/catalog_product.dart';
import '../entities/catalog_snapshot.dart';
import '../entities/composition.dart';
import 'composition_rules.dart';
import 'saved_design_codec.dart';

class CatalogInvalidException implements Exception {
  const CatalogInvalidException(this.reason);

  final String reason;

  @override
  String toString() => 'CatalogInvalidException: $reason';
}

/// Katalog yang sudah lolos validasi, beserta aturan dan racikan awalnya.
class CatalogContext {
  const CatalogContext._({
    required this.products,
    required this.rules,
    required this.codec,
    required this.starter,
    required this.showcases,
  });

  /// Semua produk yang didukung, termasuk arsip untuk membuka desain lama.
  final List<CatalogProduct> products;
  final CompositionRules rules;
  final SavedDesignCodec codec;
  final Composition starter;
  final List<Composition> showcases;

  /// Produk aktif yang tampil sebagai kartu. Ring sambung tidak menjadi kartu.
  List<CatalogProduct> get cards => products
      .where((p) => p.role != ProductRole.connector && p.isSelectable)
      .toList();

  /// Pilihan baru per peran; produk arsip disembunyikan.
  List<CatalogProduct> byRole(ProductRole role) =>
      products.where((p) => p.role == role && p.isSelectable).toList();

  /// Melempar [CatalogInvalidException] bila ada bagian yang hilang atau rusak.
  factory CatalogContext.validate(CatalogSnapshot s) {
    final ids = <String>{};
    for (final p in s.products) {
      if (!ids.add(p.id)) throw CatalogInvalidException('ID ganda: ${p.id}');
      final colorIds = <String>{};
      if (p.price < 0 ||
          p.allowedColors.isEmpty ||
          !p.allowsColor(p.defaultColorId) ||
          !p.allowedColors.every((c) => colorIds.add(c.id))) {
        throw CatalogInvalidException('Data produk rusak: ${p.id}');
      }
      if ((p.role == ProductRole.chain) != (p.slotCount > 0)) {
        throw CatalogInvalidException('Jumlah slot salah: ${p.id}');
      }
      final anchors = switch (p.role) {
        ProductRole.base => const {'lower-eye'},
        ProductRole.chain => const {'top-end'},
        ProductRole.charm => const {'top-bail'},
        ProductRole.connector => const {'inner', 'outer'},
      };
      if (!anchors.every(p.hasAnchor)) {
        throw CatalogInvalidException('Anchor hilang: ${p.id}');
      }
    }
    for (final role in ProductRole.values) {
      if (!s.products.any((p) => p.role == role)) {
        throw CatalogInvalidException('Tidak ada produk ${role.name}');
      }
    }
    for (final role in [
      ProductRole.base,
      ProductRole.chain,
      ProductRole.charm,
    ]) {
      if (!s.products.any((p) => p.role == role && p.isSelectable)) {
        throw CatalogInvalidException('Tidak ada pilihan ${role.name}');
      }
    }
    final byId = {for (final p in s.products) p.id: p};
    final topRing = byId[CatalogIds.topRing];
    final charmRing = byId[CatalogIds.charmRing];
    if (topRing == null ||
        topRing.role != ProductRole.connector ||
        !topRing.isSelectable ||
        charmRing == null ||
        charmRing.role != ProductRole.connector ||
        !charmRing.isSelectable) {
      throw const CatalogInvalidException('Ring otomatis tidak lengkap');
    }
    for (final color in topRing.selectableColors) {
      if (!charmRing.allowsSelectableColor(color.id)) {
        throw const CatalogInvalidException('Warna ring tidak sinkron');
      }
    }
    final rules = CompositionRules(s.products);
    final codec = SavedDesignCodec(s.identity, rules);
    Composition read(Map<String, Object?> json, String what) =>
        codec.decode(json) ?? (throw CatalogInvalidException('$what rusak'));
    return CatalogContext._(
      products: List.unmodifiable(s.products),
      rules: rules,
      codec: codec,
      starter: read(s.starterDesign, 'Racikan awal'),
      showcases: [for (final d in s.showcaseDesigns) read(d, 'Contoh')],
    );
  }
}
