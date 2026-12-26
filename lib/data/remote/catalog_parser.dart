import 'dart:convert';

import '../../domain/entities/catalog_product.dart';
import '../../domain/entities/catalog_snapshot.dart';
import 'local_catalog_presets.dart';

class CatalogFormatException implements Exception {
  const CatalogFormatException(this.message);

  final String message;

  @override
  String toString() => 'CatalogFormatException: $message';
}

/// Mengubah respons `GET /api/v1/catalog/active` menjadi snapshot domain.
/// `assets` dan `starterDesignV3` sengaja diabaikan.
class CatalogParser {
  const CatalogParser();

  CatalogSnapshot parse(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException catch (e) {
      throw CatalogFormatException('JSON tidak valid: ${e.message}');
    }
    final root = _map(decoded, 'root');
    final data = _map(root['data'], 'data');
    final manifest = _map(data['manifest'], 'manifest');
    final identityMap = _map(manifest['fixtureIdentity'], 'fixtureIdentity');
    final identity = CatalogIdentity(
      starterId: _string(identityMap['starterId'], 'starterId'),
      fixtureVersion: _string(identityMap['fixtureVersion'], 'fixtureVersion'),
      catalogId: _string(identityMap['catalogId'], 'catalogId'),
      catalogVersion: _string(identityMap['catalogVersion'], 'catalogVersion'),
    );
    final rawProducts = _list(manifest['products'], 'products');
    final states = _map(data['products'], 'products state');
    final products = <CatalogProduct>[];
    for (final raw in rawProducts) {
      final json = _map(raw, 'product');
      final id = _string(json['id'], 'product.id');
      final role = _role(_string(json['role'], 'product.role'), id);
      if (role == ProductRole.connector &&
          id != CatalogIds.topRing &&
          id != CatalogIds.charmRing) {
        continue;
      }
      final state = states[id] is Map
          ? _map(states[id], 'product state $id')
          : const <String, Object?>{};
      final archived = state['status'] == 'archived';
      final archivedColors = {
        for (final c in _optionalList(state['archivedColorIds']))
          _string(c, 'archivedColorIds'),
      };
      final colors = <ColorVariant>[];
      for (final entry in _list(json['allowedColors'], '$id.allowedColors')) {
        final color = _map(entry, '$id.color');
        final colorId = _string(color['colorId'], '$id.colorId');
        colors.add(
          ColorVariant(
            id: colorId,
            label: LocalizedText(
              _string(color['labelId'], '$id.labelId'),
              _string(color['labelEn'], '$id.labelEn'),
            ),
            argb: _parseHex(_string(color['hex'], '$id.hex')),
            archived: archivedColors.contains(colorId),
          ),
        );
      }
      final anchors = <CatalogAnchor>[];
      for (final entry in _optionalList(json['anchors'])) {
        final anchor = _map(entry, '$id.anchor');
        anchors.add(
          CatalogAnchor(
            id: _string(anchor['id'], '$id.anchor.id'),
            role: _string(
              anchor['anchorRole'] ?? anchor['role'],
              '$id.anchor.role',
            ),
            connectorType: _string(
              anchor['connectorType'] ?? '',
              '$id.anchor.connectorType',
            ),
          ),
        );
      }
      final dimensions = _map(json['dimensionsMm'], '$id.dimensionsMm');
      final material = _string(json['material'], '$id.material');
      final outer = dimensions['outerDiameter'];
      products.add(
        CatalogProduct(
          id: id,
          role: role,
          name: LocalizedText(
            _string(json['nameId'], '$id.nameId'),
            _string(json['nameEn'], '$id.nameEn'),
          ),
          price: _int(json['unitPriceIdr'], '$id.unitPriceIdr'),
          material: LocalizedText(material, material),
          size: formatDimensions(dimensions),
          sizeBadge: role == ProductRole.connector && outer is num
              ? formatMillimeters(outer)
              : null,
          defaultColorId: _string(json['defaultColorId'], '$id.defaultColorId'),
          allowedColors: List.unmodifiable(colors),
          anchors: List.unmodifiable(anchors),
          archived: archived,
          featured:
              role == ProductRole.charm &&
              CatalogIds.featuredCharms.contains(id),
        ),
      );
    }

    final byId = {for (final p in products) p.id: p};
    return CatalogSnapshot(
      identity: identity,
      products: List.unmodifiable(products),
      starterDesign: buildSeedDesignPayload(
        identity: identity,
        products: byId,
        seed: localStarterSeed,
      ),
      showcaseDesigns: [
        for (final seed in localShowcaseSeeds)
          buildSeedDesignPayload(
            identity: identity,
            products: byId,
            seed: seed,
          ),
      ],
    );
  }
}

Map<String, Object?> _map(Object? raw, String what) {
  if (raw is Map) {
    return {
      for (final entry in raw.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }
  throw CatalogFormatException('$what harus berupa objek');
}

List<Object?> _list(Object? raw, String what) {
  if (raw is List) return raw;
  throw CatalogFormatException('$what harus berupa daftar');
}

List<Object?> _optionalList(Object? raw) => raw is List ? raw : const [];

String _string(Object? raw, String what) {
  if (raw is String && raw.isNotEmpty) return raw;
  throw CatalogFormatException('$what harus berupa teks');
}

int _int(Object? raw, String what) {
  if (raw is int && raw >= 0) return raw;
  if (raw is num && raw >= 0 && raw == raw.roundToDouble()) {
    return raw.toInt();
  }
  throw CatalogFormatException('$what harus berupa angka bulat');
}

ProductRole _role(String raw, String productId) {
  for (final role in ProductRole.values) {
    if (role.name == raw) return role;
  }
  throw CatalogFormatException('Peran tidak dikenal untuk $productId: $raw');
}

int _parseHex(String raw) {
  final match = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(raw);
  if (match == null) {
    throw CatalogFormatException('Warna hex tidak valid: $raw');
  }
  return 0xFF000000 | int.parse(match.group(1)!, radix: 16);
}
