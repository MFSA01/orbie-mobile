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

/// Aturan racik murni. Semua angka dibaca dari katalog aktif.
class CompositionRules {
  CompositionRules(List<CatalogProduct> products)
    : _byId = {for (final p in products) p.id: p};

  final Map<String, CatalogProduct> _byId;

  CatalogProduct? product(String? id) => _byId[id];

  int total(Composition c) =>
      c.instances.fold(0, (sum, i) => sum + _byId[i.productId]!.price);

  SlotUsage slots(Composition c) {
    final anchors = _byId[c.chain.productId]!.slotAnchors;
    final used = c.charmLinks.map((a) => a.parentAnchor).toSet();
    final free = anchors.where((a) => !used.contains(a));
    return SlotUsage(
      used: anchors.length - free.length,
      capacity: anchors.length,
      firstFree: free.firstOrNull,
    );
  }

  RuleResult addCharm(Composition c, String productId) {
    final p = _byId[productId];
    if (p == null || p.role != ProductRole.charm) return _invalid(c);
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
    var n = 1;
    while (c.instance(InstanceIds.charm(n)) != null) {
      n++;
    }
    final id = InstanceIds.charm(n);
    return RuleResult.accepted(
      Composition(
        instances: [
          ...c.instances,
          DesignInstance(id: id, productId: p.id, colorId: p.defaultColorId),
        ],
        attachments: [
          ...c.attachments,
          DesignAttachment(
            parentInstance: InstanceIds.chain,
            parentAnchor: s.firstFree!,
            childInstance: id,
            childAnchor: 'top-bail',
          ),
        ],
      ),
      id,
    );
  }

  /// Hanya charm yang boleh dilepas. Slot charm lain tidak bergeser.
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
    return RuleResult.accepted(
      Composition(
        instances: c.instances.where((i) => i.id != instanceId).toList(),
        attachments: c.attachments
            .where((a) => a.childInstance != instanceId)
            .toList(),
      ),
      InstanceIds.chain,
    );
  }

  RuleResult swapBase(Composition c, String productId) {
    final p = _byId[productId];
    if (p == null || p.role != ProductRole.base) return _invalid(c);
    return RuleResult.accepted(
      Composition(
        instances: _swap(c, InstanceIds.base, p),
        attachments: c.attachments,
      ),
      InstanceIds.base,
    );
  }

  /// Charm dipetakan ulang ke slot pertama rantai baru dengan urutan yang sama.
  RuleResult swapChain(Composition c, String productId) {
    final p = _byId[productId];
    if (p == null || p.role != ProductRole.chain) return _invalid(c);
    final links = c.charmLinks;
    final anchors = p.slotAnchors;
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
            if (links.contains(a)) a.movedTo(anchors[links.indexOf(a)]) else a,
        ],
      ),
      InstanceIds.chain,
    );
  }

  RuleResult changeColor(Composition c, String instanceId, String colorId) {
    final current = c.instance(instanceId);
    if (current == null || !_byId[current.productId]!.allowsColor(colorId)) {
      return _invalid(c);
    }
    return RuleResult.accepted(
      Composition(
        instances: [
          for (final i in c.instances)
            if (i.id == instanceId)
              DesignInstance(id: i.id, productId: i.productId, colorId: colorId)
            else
              i,
        ],
        attachments: c.attachments,
      ),
      instanceId,
    );
  }

  /// Warna lama dipertahankan bila produk baru juga memilikinya.
  List<DesignInstance> _swap(Composition c, String id, CatalogProduct p) => [
    for (final i in c.instances)
      if (i.id == id)
        DesignInstance(
          id: id,
          productId: p.id,
          colorId: p.colorOrDefault(i.colorId).id,
        )
      else
        i,
  ];

  RuleResult _invalid(Composition c) => RuleResult.rejected(
    c,
    const Rejection(
      RejectionReason.invalidChoice,
      ValidationOutcome.notRepresented,
    ),
  );
}
