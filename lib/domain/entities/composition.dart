/// ID instance struktural yang selalu ada di setiap desain.
abstract final class InstanceIds {
  static const base = 'instance-base';
  static const connector = 'instance-connector';
  static const chain = 'instance-chain';
  static String charm(int n) => 'instance-charm-$n';
  static String ring(int n) => 'instance-ring-$n';
}

class DesignInstance {
  const DesignInstance({
    required this.id,
    required this.productId,
    required this.colorId,
  });

  final String id;
  final String productId;
  final String colorId;

  @override
  bool operator ==(Object other) =>
      other is DesignInstance &&
      other.id == id &&
      other.productId == productId &&
      other.colorId == colorId;

  @override
  int get hashCode => Object.hash(id, productId, colorId);
}

class DesignAttachment {
  const DesignAttachment({
    required this.parentInstance,
    required this.parentAnchor,
    required this.childInstance,
    required this.childAnchor,
  });

  final String parentInstance;
  final String parentAnchor;
  final String childInstance;
  final String childAnchor;

  DesignAttachment movedTo(String anchor) => DesignAttachment(
    parentInstance: parentInstance,
    parentAnchor: anchor,
    childInstance: childInstance,
    childAnchor: childAnchor,
  );

  @override
  bool operator ==(Object other) =>
      other is DesignAttachment &&
      other.parentInstance == parentInstance &&
      other.parentAnchor == parentAnchor &&
      other.childInstance == childInstance &&
      other.childAnchor == childAnchor;

  @override
  int get hashCode =>
      Object.hash(parentInstance, parentAnchor, childInstance, childAnchor);
}

/// Satu charm terpasang beserta ring otomatisnya di sebuah slot rantai.
class CharmPlacement {
  const CharmPlacement({
    required this.slot,
    required this.anchor,
    required this.ring,
    required this.charm,
    required this.chainToRing,
    required this.ringToCharm,
  });

  /// Nomor slot 1-based sesuai urutan anchor rantai.
  final int slot;
  final String anchor;
  final DesignInstance ring;
  final DesignInstance charm;
  final DesignAttachment chainToRing;
  final DesignAttachment ringToCharm;
}

/// Racikan yang sudah di-commit. Tidak pernah diubah di tempat.
class Composition {
  Composition({
    required List<DesignInstance> instances,
    required List<DesignAttachment> attachments,
  }) : instances = List.unmodifiable(instances),
       attachments = List.unmodifiable(attachments);

  final List<DesignInstance> instances;
  final List<DesignAttachment> attachments;

  DesignInstance? instance(String? id) {
    for (final i in instances) {
      if (i.id == id) return i;
    }
    return null;
  }

  DesignInstance get base => instance(InstanceIds.base)!;
  DesignInstance get connector => instance(InstanceIds.connector)!;
  DesignInstance get chain => instance(InstanceIds.chain)!;

  /// Tautan dari rantai ke ring charm, belum tentu urut slot.
  List<DesignAttachment> get chainSlotLinks =>
      attachments.where((a) => a.parentInstance == InstanceIds.chain).toList();

  /// Tautan dari ring charm ke charm.
  List<DesignAttachment> get ringCharmLinks => attachments
      .where((a) => a.childInstance.startsWith('instance-charm-'))
      .toList();

  DesignInstance? ringOfCharm(String charmInstanceId) {
    for (final a in attachments) {
      if (a.childInstance == charmInstanceId) {
        final ring = instance(a.parentInstance);
        if (ring != null &&
            a.parentAnchor == 'outer' &&
            a.childAnchor == 'top-bail') {
          return ring;
        }
      }
    }
    return null;
  }

  /// Pasangan ring+charm pada rantai, urut sesuai [slotAnchors].
  List<CharmPlacement> placements(List<String> slotAnchors) {
    final result = <CharmPlacement>[];
    for (final link in chainSlotLinks) {
      final slotIndex = slotAnchors.indexOf(link.parentAnchor);
      if (slotIndex < 0) continue;
      final ring = instance(link.childInstance);
      if (ring == null) continue;
      final outgoing = attachments
          .where(
            (a) =>
                a.parentInstance == ring.id &&
                a.parentAnchor == 'outer' &&
                a.childAnchor == 'top-bail',
          )
          .firstOrNull;
      if (outgoing == null) continue;
      final charm = instance(outgoing.childInstance);
      if (charm == null) continue;
      final slot = slotIndex + 1;
      result.add(
        CharmPlacement(
          slot: slot,
          anchor: link.parentAnchor,
          ring: ring,
          charm: charm,
          chainToRing: link,
          ringToCharm: outgoing,
        ),
      );
    }
    result.sort((a, b) => a.slot.compareTo(b.slot));
    return result;
  }

  /// Nomor slot sebuah charm atau ring charm, dari posisi anchor di rantai.
  int? slotOf(String instanceId, List<String> slotAnchors) {
    final index = slotAnchors.indexWhere(
      (anchor) => chainSlotLinks.any(
        (a) =>
            a.parentAnchor == anchor &&
            (a.childInstance == instanceId ||
                ringCharmLinks.any(
                  (out) =>
                      out.parentInstance == a.childInstance &&
                      out.childInstance == instanceId,
                )),
      ),
    );
    return index < 0 ? null : index + 1;
  }

  @override
  bool operator ==(Object other) =>
      other is Composition &&
      _same(other.instances, instances) &&
      _same(other.attachments, attachments);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(instances), Object.hashAll(attachments));

  static bool _same(List<Object> a, List<Object> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
