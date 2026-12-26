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
  static final _charmId = RegExp(r'^instance-charm-([1-9]\d*)$');
  static final _ringId = RegExp(r'^instance-ring-([1-9]\d*)$');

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
    var charms = 0;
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
          !_validId(id, p, productId)) {
        return null;
      }
      if (p.role == ProductRole.charm) {
        charms++;
        if (charms > CatalogProduct.maxCharmInstances) return null;
      }
      result[id] = DesignInstance(
        id: id,
        productId: productId,
        colorId: colorId,
      );
    }
    return _structural.keys.every(result.containsKey) &&
            result.length == _structural.length + charms * 2
        ? result
        : null;
  }

  bool _validId(String id, CatalogProduct product, String productId) {
    final structuralRole = _structural[id];
    if (structuralRole != null) {
      if (product.role != structuralRole) return false;
      return id != InstanceIds.connector || productId == CatalogIds.topRing;
    }
    final charm = _charmId.firstMatch(id);
    if (charm != null) return product.role == ProductRole.charm;
    final ring = _ringId.firstMatch(id);
    if (ring != null) return product.role == ProductRole.connector;
    return false;
  }

  List<DesignAttachment>? _attachments(
    Object? raw,
    Map<String, DesignInstance> instances,
  ) {
    if (raw is! List || raw.length != instances.length - 1) return null;
    final chain = rules.product(instances[InstanceIds.chain]!.productId)!;
    final anchors = rules.capacityAnchors(chain);
    final children = <String>{};
    final usedAnchors = <String>{};
    final occupied = <String>{};
    final ringLink = <String, DesignAttachment>{};
    final charmLink = <String, DesignAttachment>{};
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
          !instances.containsKey(parent) ||
          !instances.containsKey(child) ||
          !children.add(child) ||
          !occupied.add('$parent/$parentAnchor') ||
          !occupied.add('$child/$childAnchor')) {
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
      } else if (_ringId.hasMatch(child)) {
        if (parent != InstanceIds.chain ||
            childAnchor != 'inner' ||
            !anchors.contains(parentAnchor) ||
            !usedAnchors.add(parentAnchor)) {
          return null;
        }
        ringLink[child] = link;
      } else if (_charmId.hasMatch(child)) {
        if (!_ringId.hasMatch(parent) ||
            parentAnchor != 'outer' ||
            childAnchor != 'top-bail') {
          return null;
        }
        charmLink[child] = link;
      } else {
        return null;
      }
      result.add(link);
    }

    if (!anchors.toSet().containsAll(usedAnchors) ||
        ringLink.length != charmLink.length) {
      return null;
    }
    final connectorColor = instances[InstanceIds.connector]!.colorId;
    for (final entry in charmLink.entries) {
      final charmInstance = instances[entry.key]!;
      final ringInstance = instances[entry.value.parentInstance];
      if (ringInstance == null) return null;
      final ringAttachment = ringLink[ringInstance.id];
      if (ringAttachment == null) return null;
      final charmSuffix = _charmId.firstMatch(charmInstance.id)!.group(1);
      final ringSuffix = _ringId.firstMatch(ringInstance.id)!.group(1);
      if (charmSuffix != ringSuffix) return null;

      final charmProduct = rules.product(charmInstance.productId)!;
      final ringProduct = rules.product(ringInstance.productId)!;
      final expectedRing = rules.charmRingFor(charmProduct);
      if (expectedRing == null || expectedRing.id != ringProduct.id) {
        return null;
      }
      if (!ringProduct.allowsColor(ringInstance.colorId) ||
          ringInstance.colorId != connectorColor) {
        return null;
      }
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
