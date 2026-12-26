import '../../domain/entities/catalog_product.dart';
import '../../domain/entities/catalog_snapshot.dart';

/// Satuan angka dari `dimensionsMm` diformat ke teks Indonesia dan Inggris.
LocalizedText formatDimensions(Map<String, Object?> dimensions) {
  String id(num v) => _number(v, ',');
  String en(num v) => _number(v, '.');

  num? value(String key) {
    final raw = dimensions[key];
    return raw is num ? raw : null;
  }

  final idParts = <String>[];
  final enParts = <String>[];

  final height = value('height');
  final width = value('width');
  if (height != null && width != null) {
    idParts.add('${id(height)} × ${id(width)} mm');
    enParts.add('${en(height)} × ${en(width)} mm');
  } else if (height != null) {
    idParts.add('tinggi ${id(height)} mm');
    enParts.add('${en(height)} mm high');
  } else if (width != null) {
    idParts.add('lebar ${id(width)} mm');
    enParts.add('${en(width)} mm wide');
  }

  final outer = value('outerDiameter');
  if (outer != null) {
    idParts.add('Ø luar ${id(outer)} mm');
    enParts.add('outer Ø ${en(outer)} mm');
  }
  final inner = value('innerDiameter');
  if (inner != null) {
    idParts.add('Ø dalam ${id(inner)} mm');
    enParts.add('inner Ø ${en(inner)} mm');
  }

  final length = value('length');
  if (length != null) {
    idParts.add('Panjang ${id(length)} mm');
    enParts.add('${en(length)} mm long');
  }

  final linkLength = value('linkLength');
  final linkWidth = value('linkWidth');
  if (linkLength != null && linkWidth != null) {
    idParts.add('mata rantai ${id(linkLength)} × ${id(linkWidth)} mm');
    enParts.add('${en(linkLength)} × ${en(linkWidth)} mm links');
  } else if (linkLength != null) {
    idParts.add('mata rantai ${id(linkLength)} mm');
    enParts.add('${en(linkLength)} mm links');
  } else if (linkWidth != null) {
    idParts.add('lebar mata rantai ${id(linkWidth)} mm');
    enParts.add('${en(linkWidth)} mm wide links');
  }

  final thickness = value('thickness');
  if (thickness != null) {
    idParts.add('tebal ${id(thickness)} mm');
    enParts.add('${en(thickness)} mm thick');
  }
  final wire = value('wireThickness');
  if (wire != null) {
    idParts.add('tebal kawat ${id(wire)} mm');
    enParts.add('${en(wire)} mm wire');
  }

  final weight = value('estimatedWeightG');
  if (weight != null) {
    idParts.add('±${id(weight)} g');
    enParts.add('±${en(weight)} g');
  }

  if (idParts.isEmpty) {
    throw const FormatException(
      'dimensionsMm tidak punya ukuran yang dikenali',
    );
  }
  return LocalizedText(idParts.join(', '), enParts.join(', '));
}

/// Ukuran ringkas sebuah diameter dari `dimensionsMm`.
LocalizedText formatMillimeters(num value) =>
    LocalizedText('${_number(value, ',')} mm', '${_number(value, '.')} mm');

String _number(num value, String decimalMark) {
  final rounded = (value * 100).round() / 100;
  if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
  final text = rounded
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return text.replaceAll('.', decimalMark);
}

class LocalSeedCharm {
  const LocalSeedCharm(this.productId, this.colorId);

  final String productId;
  final String colorId;
}

class LocalSeedDesign {
  const LocalSeedDesign({
    required this.baseId,
    required this.baseColorId,
    required this.ringColorId,
    required this.chainId,
    required this.chainColorId,
    this.charms = const [],
  });

  final String baseId;
  final String baseColorId;
  final String ringColorId;
  final String chainId;
  final String chainColorId;
  final List<LocalSeedCharm> charms;
}

/// Racikan awal lokal, karena starter dari API tidak punya rantai.
const localStarterSeed = LocalSeedDesign(
  baseId: 'base-03-heart-carabiner',
  baseColorId: 'hitam',
  ringColorId: 'silver',
  chainId: 'chain-01-metal-extender-70mm',
  chainColorId: 'silver',
);

const _starburst = 'charm-01-double-starburst';
const _moon = 'charm-02-crescent-moon-star';
const _mini = 'charm-03-mini-star';

/// Contoh rangkaian untuk panel Masuk dan koleksi kosong.
const localShowcaseSeeds = [
  LocalSeedDesign(
    baseId: 'base-03-heart-carabiner',
    baseColorId: 'pink',
    ringColorId: 'silver',
    chainId: 'chain-01-metal-extender-70mm',
    chainColorId: 'silver',
    charms: [
      LocalSeedCharm(_starburst, 'silver'),
      LocalSeedCharm(_mini, 'silver'),
      LocalSeedCharm(_moon, 'silver'),
      LocalSeedCharm(_mini, 'silver'),
      LocalSeedCharm(_starburst, 'silver'),
    ],
  ),
  LocalSeedDesign(
    baseId: 'base-01-star-ring',
    baseColorId: 'kuning',
    ringColorId: 'gold',
    chainId: 'chain-01-metal-extender-50mm',
    chainColorId: 'gold',
    charms: [
      LocalSeedCharm(_moon, 'silver'),
      LocalSeedCharm(_mini, 'silver'),
      LocalSeedCharm(_mini, 'silver'),
    ],
  ),
  LocalSeedDesign(
    baseId: 'base-02-round-spring-ring',
    baseColorId: 'hitam',
    ringColorId: 'silver',
    chainId: 'chain-02-plastic-oval',
    chainColorId: 'pink',
    charms: [
      LocalSeedCharm(_starburst, 'silver'),
      LocalSeedCharm(_moon, 'silver'),
      LocalSeedCharm(_mini, 'silver'),
      LocalSeedCharm(_mini, 'silver'),
    ],
  ),
  LocalSeedDesign(
    baseId: 'base-03-heart-carabiner',
    baseColorId: 'ungu',
    ringColorId: 'gold',
    chainId: 'chain-01-metal-extender-50mm',
    chainColorId: 'silver',
    charms: [
      LocalSeedCharm(_mini, 'silver'),
      LocalSeedCharm(_moon, 'silver'),
      LocalSeedCharm(_starburst, 'silver'),
      LocalSeedCharm(_mini, 'silver'),
      LocalSeedCharm(_moon, 'silver'),
      LocalSeedCharm(_mini, 'silver'),
    ],
  ),
  LocalSeedDesign(
    baseId: 'base-04-lobster-clasp',
    baseColorId: 'silver',
    ringColorId: 'putih',
    chainId: 'chain-02-plastic-oval',
    chainColorId: 'putih',
    charms: [
      LocalSeedCharm(_moon, 'silver'),
      LocalSeedCharm('charm-lichera-letter-k', 'lichera-mystic-veil'),
      LocalSeedCharm('charm-lichera-letter-o', 'lichera-dreamy-cloud'),
    ],
  ),
];

Map<String, Object?> buildSeedDesignPayload({
  required CatalogIdentity identity,
  required Map<String, CatalogProduct> products,
  required LocalSeedDesign seed,
}) {
  CatalogProduct need(String id) {
    final p = products[id];
    if (p == null) throw FormatException('Produk preset tidak ada: $id');
    return p;
  }

  final base = need(seed.baseId);
  final topRing = need(CatalogIds.topRing);
  final chain = need(seed.chainId);
  final anchors = chain.slotAnchors.take(chain.charmCapacity).toList();
  if (seed.charms.length > anchors.length) {
    throw const FormatException(
      'Contoh memakai charm melebihi kapasitas rantai',
    );
  }
  if (base.role != ProductRole.base ||
      chain.role != ProductRole.chain ||
      !base.allowsColor(seed.baseColorId) ||
      !chain.allowsColor(seed.chainColorId) ||
      !topRing.allowsColor(seed.ringColorId)) {
    throw const FormatException('Warna atau peran preset tidak cocok');
  }

  final instances = <Map<String, Object?>>[
    {'id': 'instance-base', 'productId': base.id, 'colorId': seed.baseColorId},
    {
      'id': 'instance-connector',
      'productId': topRing.id,
      'colorId': seed.ringColorId,
    },
    {
      'id': 'instance-chain',
      'productId': chain.id,
      'colorId': seed.chainColorId,
    },
  ];
  final attachments = <Map<String, Object?>>[
    _link('instance-base', 'lower-eye', 'instance-connector', 'inner'),
    _link('instance-connector', 'outer', 'instance-chain', 'top-end'),
  ];

  for (final (index, entry) in seed.charms.indexed) {
    final n = index + 1;
    final charm = need(entry.productId);
    if (charm.role != ProductRole.charm || !charm.allowsColor(entry.colorId)) {
      throw FormatException('Charm preset tidak cocok: ${charm.id}');
    }
    final ring = need(
      charm.isResin ? CatalogIds.topRing : CatalogIds.charmRing,
    );
    if (!ring.allowsColor(seed.ringColorId)) {
      throw FormatException('Warna ring tidak tersedia untuk ${ring.id}');
    }
    final ringId = 'instance-ring-$n';
    final charmId = 'instance-charm-$n';
    instances.add({
      'id': ringId,
      'productId': ring.id,
      'colorId': seed.ringColorId,
    });
    instances.add({
      'id': charmId,
      'productId': charm.id,
      'colorId': entry.colorId,
    });
    attachments.add(_link('instance-chain', anchors[index], ringId, 'inner'));
    attachments.add(_link(ringId, 'outer', charmId, 'top-bail'));
  }

  return {
    'designSchemaVersion': 3,
    'starterId': identity.starterId,
    'fixtureVersion': identity.fixtureVersion,
    'catalogId': identity.catalogId,
    'catalogVersion': identity.catalogVersion,
    'instances': instances,
    'attachments': attachments,
  };
}

Map<String, Object?> _link(
  String parent,
  String parentAnchor,
  String child,
  String childAnchor,
) => {
  'parentInstance': parent,
  'parentAnchor': parentAnchor,
  'childInstance': child,
  'childAnchor': childAnchor,
  'rotationOffset': [0, 0, 0, 1],
};
