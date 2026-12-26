import '../entities/catalog_product.dart';
import '../entities/catalog_snapshot.dart';
import '../entities/composition.dart';
import '../entities/saved_design.dart';
import 'composition_rules.dart';

/// Membaca payload v3 secara ketat. Payload yang tidak persis cocok ditolak,
/// tanpa migrasi dan tanpa perbaikan diam-diam.
class SavedDesignCodec {
  const SavedDesignCodec(this.identity, this.rules);

  final CatalogIdentity identity;
  final CompositionRules rules;

  static const _structural = {
    InstanceIds.base: ProductRole.base,
    InstanceIds.connector: ProductRole.connector,
    InstanceIds.chain: ProductRole.chain,
  };
  static const _structuralLinks = {
    InstanceIds.connector: DesignAttachment(
      parentInstance: InstanceIds.base,
      parentAnchor: 'lower-eye',
      childInstance: InstanceIds.connector,
      childAnchor: 'inner',
    ),
    InstanceIds.chain: DesignAttachment(
      parentInstance: InstanceIds.connector,
      parentAnchor: 'outer',
      childInstance: InstanceIds.chain,
      childAnchor: 'top-end',
    ),
  };

  SavedDesignV3 encode(Composition c) =>
      SavedDesignV3(identity: identity, composition: c);

  /// Null bila versi, identitas, warna, atau susunannya tidak cocok.
  Composition? decode(Map<String, Object?> json) {
    if (!_hasKeys(json, const {
          'designSchemaVersion',
          'starterId',
          'fixtureVersion',
          'catalogId',
          'catalogVersion',
          'instances',
          'attachments',
        }) ||
        json['designSchemaVersion'] != SavedDesignV3.schemaVersion ||
        json['starterId'] != identity.starterId ||
        json['fixtureVersion'] != identity.fixtureVersion ||
        json['catalogId'] != identity.catalogId ||
        json['catalogVersion'] != identity.catalogVersion) {
      return null;
    }
    final instances = _instances(json['instances']);
    if (instances == null) return null;
    final attachments = _attachments(json['attachments'], instances);
    if (attachments == null) return null;
    return Composition(
      instances: instances.values.toList(),
      attachments: attachments,
    );
  }

  Map<String, DesignInstance>? _instances(Object? raw) {
    if (raw is! List) return null;
    final result = <String, DesignInstance>{};
    for (final i in raw) {
      if (!_hasKeys(i, const {'id', 'productId', 'colorId'})) return null;
      final {'id': id, 'productId': productId, 'colorId': colorId} = i as Map;
      if (id is! String || productId is! String || colorId is! String) {
        return null;
      }
      final p = rules.product(productId);
      if (p == null ||
          result.containsKey(id) ||
          !p.allowsColor(colorId) ||
          p.role != (_structural[id] ?? ProductRole.charm)) {
        return null;
      }
      result[id] = DesignInstance(
        id: id,
        productId: productId,
        colorId: colorId,
      );
    }
    return _structural.keys.every(result.containsKey) ? result : null;
  }

  List<DesignAttachment>? _attachments(
    Object? raw,
    Map<String, DesignInstance> instances,
  ) {
    if (raw is! List || raw.length != instances.length - 1) return null;
    final anchors = rules
        .product(instances[InstanceIds.chain]!.productId)!
        .slotAnchors;
    final children = <String>{};
    final usedAnchors = <String>{};
    final result = <DesignAttachment>[];
    for (final a in raw) {
      if (!_hasKeys(a, const {
        'parentInstance',
        'parentAnchor',
        'childInstance',
        'childAnchor',
        'rotationOffset',
      })) {
        return null;
      }
      final {
        'parentInstance': parent,
        'parentAnchor': parentAnchor,
        'childInstance': child,
        'childAnchor': childAnchor,
        'rotationOffset': rotation,
      } = a as Map;
      if (parent is! String ||
          parentAnchor is! String ||
          child is! String ||
          childAnchor is! String ||
          !_isIdentity(rotation) ||
          !instances.containsKey(child) ||
          !children.add(child)) {
        return null;
      }
      final link = DesignAttachment(
        parentInstance: parent,
        parentAnchor: parentAnchor,
        childInstance: child,
        childAnchor: childAnchor,
      );
      if (_structural.containsKey(child)) {
        if (_structuralLinks[child] != link) return null;
      } else if (parent != InstanceIds.chain ||
          childAnchor != 'top-bail' ||
          !anchors.contains(parentAnchor) ||
          !usedAnchors.add(parentAnchor)) {
        return null;
      }
      result.add(link);
    }
    return result;
  }

  static bool _isIdentity(Object? r) {
    const identity = SavedDesignV3.identityRotation;
    if (r is! List || r.length != identity.length) return false;
    for (var i = 0; i < identity.length; i++) {
      if (r[i] != identity[i]) return false;
    }
    return true;
  }

  static bool _hasKeys(Object? o, Set<String> keys) =>
      o is Map && o.length == keys.length && keys.every(o.containsKey);
}
