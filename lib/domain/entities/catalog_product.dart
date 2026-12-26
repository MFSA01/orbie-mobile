enum ProductRole { base, connector, chain, charm }

/// ID yang aturannya melekat di aplikasi, bukan data yang boleh berubah bebas.
abstract final class CatalogIds {
  static const topRing = 'connector-01-jump-ring-10mm';
  static const charmRing = 'connector-01-jump-ring-6mm';

  /// Penanda "Charm pilihan" di Beranda. API tidak punya penanda featured.
  static const featuredCharms = {
    'charm-01-double-starburst',
    'charm-02-crescent-moon-star',
    'charm-03-mini-star',
  };
}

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
    this.archived = false,
  });

  final String id;
  final LocalizedText label;
  final int argb;

  /// Warna arsip tetap boleh dipakai desain lama, tetapi tidak ditawarkan lagi.
  final bool archived;
}

class CatalogAnchor {
  const CatalogAnchor({
    required this.id,
    required this.role,
    required this.connectorType,
  });

  final String id;
  final String role;
  final String connectorType;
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
    this.sizeBadge,
    this.anchors = const [],
    this.archived = false,
    this.featured = false,
  });

  /// Server menolak lebih dari 32 instance. Satu charm memakai dua instance
  /// (charm dan ring), ditambah tiga bagian struktural, jadi batasnya 14 charm.
  static const maxCharmInstances = 14;

  final String id;
  final ProductRole role;
  final LocalizedText name;
  final int price;
  final LocalizedText material;
  final LocalizedText size;

  /// Ukuran ringkas dari data ukuran, misalnya \"6 mm\" untuk ring.
  final LocalizedText? sizeBadge;
  final String defaultColorId;
  final List<ColorVariant> allowedColors;
  final List<CatalogAnchor> anchors;

  /// Produk arsip tidak ditawarkan untuk racikan baru, tetapi tetap bisa dibuka.
  final bool archived;

  /// Produk arsip atau tanpa warna aktif tidak ditawarkan untuk racikan baru,
  /// tetapi tetap bisa dibuka lewat desain lama.
  bool get isSelectable => !archived && selectableColors.isNotEmpty;

  /// Tampil di "Charm pilihan" di Beranda. Daftar ID lokal, bukan dari API.
  final bool featured;

  bool allowsColor(String colorId) => allowedColors.any((c) => c.id == colorId);

  bool allowsSelectableColor(String colorId) =>
      selectableColors.any((c) => c.id == colorId);

  List<ColorVariant> get selectableColors =>
      allowedColors.where((c) => !c.archived).toList();

  ColorVariant colorOrDefault(String? colorId) {
    if (colorId != null) {
      for (final c in allowedColors) {
        if (c.id == colorId) return c;
      }
    }
    if (allowsSelectableColor(defaultColorId)) {
      return allowedColors.firstWhere((c) => c.id == defaultColorId);
    }
    final active = selectableColors;
    if (active.isNotEmpty) return active.first;
    return allowedColors.firstWhere((c) => c.id == defaultColorId);
  }

  /// Anchor slot berurutan seperti di manifest, bukan dibuat dari nomor.
  List<String> get slotAnchors => [
    for (final a in anchors)
      if (a.role == 'decorative-slot') a.id,
  ];

  /// Jumlah anchor slot pada rantai.
  int get slotCount => slotAnchors.length;

  /// Kapasitas pemakaian charm setelah dibatasi batas instance server.
  int get charmCapacity =>
      slotCount < maxCharmInstances ? slotCount : maxCharmInstances;

  bool get isResin =>
      material.id.toLowerCase() == 'resin' ||
      material.en.toLowerCase() == 'resin';

  bool hasAnchor(String id) => anchors.any((a) => a.id == id);
}
