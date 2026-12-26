enum ProductRole { base, connector, chain, charm }

/// Teks dua bahasa yang ikut data katalog. ID produk dan warna tidak pernah diterjemahkan.
class LocalizedText {
  const LocalizedText(this.id, this.en);

  final String id;
  final String en;

  String of(String languageCode) => languageCode == 'en' ? en : id;
}

class ColorVariant {
  const ColorVariant({
    required this.id,
    required this.label,
    required this.argb,
  });

  final String id;
  final LocalizedText label;
  final int argb;
}

class CatalogProduct {
  const CatalogProduct({
    required this.id,
    required this.role,
    required this.name,
    required this.price,
    required this.material,
    required this.size,
    required this.defaultColorId,
    required this.allowedColors,
    this.slotCount = 0,
    this.featured = false,
  });

  final String id;
  final ProductRole role;
  final LocalizedText name;

  /// Harga simulasi dalam rupiah.
  final int price;
  final LocalizedText material;
  final LocalizedText size;
  final String defaultColorId;
  final List<ColorVariant> allowedColors;

  /// Jumlah slot charm. Hanya rantai yang punya nilai di atas nol.
  final int slotCount;

  /// Tampil di "Charm pilihan" di Beranda.
  final bool featured;

  bool allowsColor(String colorId) => allowedColors.any((c) => c.id == colorId);

  ColorVariant colorOrDefault(String? colorId) => allowedColors.firstWhere(
    (c) => c.id == colorId,
    orElse: () => allowedColors.firstWhere((c) => c.id == defaultColorId),
  );

  /// Anchor slot berurutan: `link-01`, `link-02`, dan seterusnya.
  List<String> get slotAnchors => [
    for (var i = 1; i <= slotCount; i++) 'link-${'$i'.padLeft(2, '0')}',
  ];
}
