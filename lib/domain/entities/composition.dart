/// ID instance struktural yang selalu ada di setiap desain.
abstract final class InstanceIds {
  static const base = 'instance-base';
  static const connector = 'instance-connector';
  static const chain = 'instance-chain';
  static String charm(int n) => 'instance-charm-$n';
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

  /// Tautan charm ke rantai, urut dari slot pertama.
  List<DesignAttachment> get charmLinks =>
      attachments.where((a) => a.parentInstance == InstanceIds.chain).toList()
        ..sort((a, b) => a.parentAnchor.compareTo(b.parentAnchor));

  /// Nomor slot sebuah charm, atau null bila bukan charm terpasang.
  int? slotOf(String instanceId) {
    for (final a in charmLinks) {
      if (a.childInstance == instanceId) {
        return int.tryParse(a.parentAnchor.split('-').last);
      }
    }
    return null;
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
