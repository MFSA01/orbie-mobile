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

  final List<CatalogProduct> products;
  final CompositionRules rules;
  final SavedDesignCodec codec;
  final Composition starter;
  final List<Composition> showcases;

  /// Produk yang tampil sebagai kartu. Ring sambung hanya ada di racikan.
  List<CatalogProduct> get cards =>
      products.where((p) => p.role != ProductRole.connector).toList();

  List<CatalogProduct> byRole(ProductRole role) =>
      products.where((p) => p.role == role).toList();

  /// Melempar [CatalogInvalidException] bila ada bagian yang hilang atau rusak.
  factory CatalogContext.validate(CatalogSnapshot s) {
    final ids = <String>{};
    for (final p in s.products) {
      if (!ids.add(p.id)) throw CatalogInvalidException('ID ganda: ${p.id}');
      if (p.price < 0 || !p.allowsColor(p.defaultColorId)) {
        throw CatalogInvalidException('Data produk rusak: ${p.id}');
      }
      if ((p.role == ProductRole.chain) != (p.slotCount > 0)) {
        throw CatalogInvalidException('Jumlah slot salah: ${p.id}');
      }
    }
    for (final role in ProductRole.values) {
      if (!s.products.any((p) => p.role == role)) {
        throw CatalogInvalidException('Tidak ada produk ${role.name}');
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
