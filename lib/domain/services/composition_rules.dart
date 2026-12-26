import '../entities/catalog_product.dart';
import '../entities/composition.dart';
import '../entities/validation_outcome.dart';

class SlotUsage {
  const SlotUsage({required this.used, required this.capacity, this.firstFree});

  final int used;
  final int capacity;
  final String? firstFree;
}

/// Hasil satu aksi. Bila ditolak, [composition] adalah racikan lama apa adanya.
class RuleResult {
  const RuleResult.accepted(this.composition, this.focusId) : rejection = null;
  const RuleResult.rejected(this.composition, Rejection this.rejection)
    : focusId = null;

  final Composition composition;

  /// Instance yang diubah, supaya layar bisa menyorotnya.
  final String? focusId;
  final Rejection? rejection;

  bool get isAccepted => rejection == null;
  ValidationOutcome get outcome =>
      rejection?.outcome ?? ValidationOutcome.supported;
}

/// Aturan racik murni. Semua angka, slot, dan warna dibaca dari katalog aktif.
class CompositionRules {
  CompositionRules(List<CatalogProduct> products)
    : _byId = {for (final p in products) p.id: p};

  final Map<String, CatalogProduct> _byId;

  CatalogProduct? product(String? id) => _byId[id];

  bool isRingInstance(String instanceId) =>
      instanceId.startsWith('instance-ring-');

  /// Anchor yang boleh dipakai charm, sudah dipotong batas 14.
  List<String> capacityAnchors(CatalogProduct chain) =>
      chain.slotAnchors.take(chain.charmCapacity).toList();

  /// Ring charm: 10 mm untuk resin, 6 mm untuk charm lain.
  CatalogProduct? charmRingFor(CatalogProduct charm) =>
      product(charm.isResin ? CatalogIds.topRing : CatalogIds.charmRing);

  int total(Composition c) =>
      c.instances.fold(0, (sum, i) => sum + _byId[i.productId]!.price);

  /// Nomor slot charm/ring pada rantai yang sedang dipakai.
  int? slotOf(Composition c, String instanceId) {
    final chain = _byId[c.chain.productId];
    if (chain == null) return null;
    return c.slotOf(instanceId, capacityAnchors(chain));
  }

  SlotUsage slots(Composition c) {
    final chain = _byId[c.chain.productId]!;
    final anchors = capacityAnchors(chain);
    final used = c.chainSlotLinks
        .map((a) => a.parentAnchor)
        .where(anchors.contains)
        .toSet();
    final free = anchors.where((a) => !used.contains(a));
    return SlotUsage(
      used: used.length,
      capacity: anchors.length,
      firstFree: free.firstOrNull,
    );
  }

  RuleResult addCharm(Composition c, String productId) {
    final p = _byId[productId];
    if (p == null || p.role != ProductRole.charm || !p.isSelectable) {
      return _invalid(c);
    }
    final s = slots(c);
    if (s.firstFree == null) {
      return RuleResult.rejected(
        c,
        Rejection(
          RejectionReason.slotsFull,
          ValidationOutcome.knownMismatch,
          capacity: s.capacity,
          used: s.used,
        ),
      );
    }
    final ring = charmRingFor(p);
    final topColor = c.connector.colorId;
    if (ring == null ||
        ring.role != ProductRole.connector ||
        !ring.isSelectable ||
        !ring.allowsColor(topColor)) {
      return _invalid(c);
    }
    final colors = p.selectableColors;
    if (colors.isEmpty) return _invalid(c);
    final charmColor = p.allowsSelectableColor(p.defaultColorId)
        ? p.defaultColorId
        : colors.first.id;
    var n = 1;
    while (c.instance(InstanceIds.charm(n)) != null ||
        c.instance(InstanceIds.ring(n)) != null) {
      n++;
    }
    final charmId = InstanceIds.charm(n);
    final ringId = InstanceIds.ring(n);
    return RuleResult.accepted(
      Composition(
        instances: [
          ...c.instances,
          DesignInstance(id: ringId, productId: ring.id, colorId: topColor),
          DesignInstance(id: charmId, productId: p.id, colorId: charmColor),
        ],
        attachments: [
          ...c.attachments,
          DesignAttachment(
            parentInstance: InstanceIds.chain,
            parentAnchor: s.firstFree!,
            childInstance: ringId,
            childAnchor: 'inner',
          ),
          DesignAttachment(
            parentInstance: ringId,
            parentAnchor: 'outer',
            childInstance: charmId,
            childAnchor: 'top-bail',
          ),
        ],
      ),
      charmId,
    );
  }

  /// Hanya charm yang boleh dilepas, beserta ring otomatisnya.
  RuleResult remove(Composition c, String instanceId) {
    final role = _byId[c.instance(instanceId)?.productId]?.role;
    if (role == null) return _invalid(c);
    if (role != ProductRole.charm) {
      return RuleResult.rejected(
        c,
        const Rejection(
          RejectionReason.structuralPart,
          ValidationOutcome.notSupportedByDemonstrator,
        ),
      );
    }
    final ringId = c.ringOfCharm(instanceId)?.id;
    final removed = {instanceId, ?ringId};
    return RuleResult.accepted(
      Composition(
        instances: c.instances.where((i) => !removed.contains(i.id)).toList(),
        attachments: c.attachments
            .where(
              (a) =>
                  !removed.contains(a.childInstance) &&
                  !removed.contains(a.parentInstance),
            )
            .toList(),
      ),
      InstanceIds.chain,
    );
  }

  RuleResult swapBase(Composition c, String productId) {
    final p = _byId[productId];
    if (p == null || p.role != ProductRole.base || !p.isSelectable) {
      return _invalid(c);
    }
    return RuleResult.accepted(
      Composition(
        instances: _swap(c, InstanceIds.base, p),
        attachments: c.attachments,
      ),
      InstanceIds.base,
    );
  }

  /// Pasangan ring+charm dipetakan ulang ke slot pertama rantai baru.
  RuleResult swapChain(Composition c, String productId) {
    final p = _byId[productId];
    if (p == null || p.role != ProductRole.chain || !p.isSelectable) {
      return _invalid(c);
    }
    final oldChain = _byId[c.chain.productId]!;
    final oldAnchors = capacityAnchors(oldChain);
    final anchors = capacityAnchors(p);
    final links = c.chainSlotLinks;
    if (links.length > anchors.length) {
      return RuleResult.rejected(
        c,
        Rejection(
          RejectionReason.chainTooShort,
          ValidationOutcome.knownMismatch,
          capacity: anchors.length,
          used: links.length,
        ),
      );
    }
    return RuleResult.accepted(
      Composition(
        instances: _swap(c, InstanceIds.chain, p),
        attachments: [
          for (final a in c.attachments)
            if (a.parentInstance == InstanceIds.chain &&
                oldAnchors.contains(a.parentAnchor))
              a.movedTo(anchors[oldAnchors.indexOf(a.parentAnchor)])
            else
              a,
        ],
      ),
      InstanceIds.chain,
    );
  }

  RuleResult changeColor(Composition c, String instanceId, String colorId) {
    final current = c.instance(instanceId);
    if (current == null) return _invalid(c);
    if (isRingInstance(instanceId)) {
      return RuleResult.rejected(
        c,
        const Rejection(
          RejectionReason.structuralPart,
          ValidationOutcome.notSupportedByDemonstrator,
        ),
      );
    }
    final p = _byId[current.productId];
    if (p == null || !p.allowsSelectableColor(colorId)) return _invalid(c);
    final changed = <String>{instanceId};
    if (instanceId == InstanceIds.connector) {
      // Warna semua ring charm mengikuti ring atas.
      for (final link in c.chainSlotLinks) {
        final ring = c.instance(link.childInstance);
        final ringProduct = _byId[ring?.productId];
        if (ring == null ||
            ringProduct == null ||
            ringProduct.role != ProductRole.connector ||
            !ringProduct.allowsSelectableColor(colorId)) {
          return _invalid(c);
        }
        changed.add(ring.id);
      }
    }
    return RuleResult.accepted(
      Composition(
        instances: [
          for (final i in c.instances)
            if (changed.contains(i.id))
              DesignInstance(id: i.id, productId: i.productId, colorId: colorId)
            else
              i,
        ],
        attachments: c.attachments,
      ),
      instanceId,
    );
  }

  /// Warna lama dipertahankan bila produk baru juga memilikinya dan masih aktif.
  List<DesignInstance> _swap(Composition c, String id, CatalogProduct p) => [
    for (final i in c.instances)
      if (i.id == id)
        DesignInstance(
          id: id,
          productId: p.id,
          colorId: _colorAfterSwap(p, i.colorId),
        )
      else
        i,
  ];

  String _colorAfterSwap(CatalogProduct p, String old) {
    if (p.allowsSelectableColor(old)) return old;
    if (p.allowsSelectableColor(p.defaultColorId)) return p.defaultColorId;
    final active = p.selectableColors;
    return active.isEmpty ? old : active.first.id;
  }

  RuleResult _invalid(Composition c) => RuleResult.rejected(
    c,
    const Rejection(
      RejectionReason.invalidChoice,
      ValidationOutcome.notRepresented,
    ),
  );
}
