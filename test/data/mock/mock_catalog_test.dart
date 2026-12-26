import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/core/di/repositories_provider.dart';
import 'package:orbie_mobile/domain/entities/catalog_product.dart';
import 'package:orbie_mobile/domain/entities/catalog_snapshot.dart';
import 'package:orbie_mobile/domain/entities/composition.dart';
import 'package:orbie_mobile/domain/entities/validation_outcome.dart';
import 'package:orbie_mobile/domain/services/catalog_context.dart';

import 'fixture_catalog.dart';

const _mini = 'charm-03-mini-star';
const _moon = 'charm-02-crescent-moon-star';
const _resinK = 'charm-lichera-letter-k';
const _chain4 = 'chain-01-metal-extender-4link';
const _chain50 = 'chain-01-metal-extender-50mm';
const _chain70 = 'chain-01-metal-extender-70mm';
const _oval = 'chain-02-plastic-oval';

Map<String, Object?> _copy(Map<String, Object?> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, Object?>;

void main() {
  final catalog = CatalogContext.validate(fixtureSnapshot());
  final rules = catalog.rules;

  Composition addMany(Composition c, String charmId, int n) {
    for (var i = 0; i < n; i++) {
      final result = rules.addCharm(c, charmId);
      expect(result.isAccepted, isTrue, reason: 'charm ke-${i + 1}');
      c = result.composition;
    }
    return c;
  }

  test('provider DI memakai kontrak domain', () {
    expect(catalogRepositoryProvider, isNotNull);
  });

  test('katalog fixture: 16 produk didukung, 14 kartu, 2 ring', () {
    expect(catalog.products, hasLength(16));
    expect(catalog.cards, hasLength(14));
    expect(catalog.byRole(ProductRole.base), hasLength(4));
    expect(catalog.byRole(ProductRole.chain), hasLength(4));
    expect(catalog.byRole(ProductRole.charm), hasLength(6));
    expect(catalog.byRole(ProductRole.connector), hasLength(2));
    expect(catalog.byRole(ProductRole.connector).map((p) => p.id), [
      CatalogIds.topRing,
      CatalogIds.charmRing,
    ]);
    expect(
      catalog
          .byRole(ProductRole.charm)
          .where((p) => p.featured)
          .map((p) => p.id),
      ['charm-01-double-starburst', 'charm-02-crescent-moon-star', _mini],
    );
  });

  test('starter lokal Rp 2.950, kapasitas 14, ring dan charm berpasangan', () {
    var c = catalog.starter;
    expect(rules.total(c), 2950);
    expect(c.base.productId, 'base-03-heart-carabiner');
    expect(c.connector.productId, CatalogIds.topRing);
    expect(c.chain.productId, _chain70);
    expect(rules.slots(c).used, 0);
    expect(rules.slots(c).capacity, 14);

    final added = rules.addCharm(c, _mini);
    expect(added.isAccepted, isTrue);
    expect(added.outcome, ValidationOutcome.supported);
    expect(added.focusId, InstanceIds.charm(1));
    c = added.composition;
    expect(rules.total(c), 3430);
    expect(rules.slots(c).used, 1);
    expect(c.instances, hasLength(5));
    expect(c.attachments, hasLength(4));

    final ring = c.instance(InstanceIds.ring(1))!;
    final charm = c.instance(InstanceIds.charm(1))!;
    expect(ring.productId, CatalogIds.charmRing);
    expect(ring.colorId, c.connector.colorId);
    expect(charm.productId, _mini);
    expect(charm.colorId, 'silver');
    expect(c.ringOfCharm(charm.id), ring);
    expect(rules.slotOf(c, charm.id), 1);
    expect(rules.slotOf(c, ring.id), 1);

    final links = c.chainSlotLinks;
    expect(links, hasLength(1));
    expect(links.single.parentAnchor, 'link-01');
    expect(links.single.childInstance, ring.id);
    expect(links.single.childAnchor, 'inner');
    final placements = c.placements(
      rules.capacityAnchors(rules.product(_chain70)!),
    );
    expect(placements, hasLength(1));
    expect(placements.single.ringToCharm.parentAnchor, 'outer');
    expect(placements.single.ringToCharm.childInstance, charm.id);
    expect(placements.single.ringToCharm.childAnchor, 'top-bail');
  });

  test('hapus charm menghapus ring dan kedua tautannya', () {
    final c = addMany(catalog.starter, _mini, 2);
    final ring1 = c.instance(InstanceIds.ring(1))!;
    final removed = rules.remove(c, InstanceIds.charm(1));
    expect(removed.isAccepted, isTrue);
    final after = removed.composition;
    expect(after.instance(InstanceIds.charm(1)), isNull);
    expect(after.instance(ring1.id), isNull);
    expect(after.instance(InstanceIds.charm(2)), isNotNull);
    expect(after.instances, hasLength(5));
    expect(after.attachments, hasLength(4));
    expect(after.chainSlotLinks.single.parentAnchor, 'link-02');

    final structural = rules.remove(after, InstanceIds.chain);
    expect(structural.rejection!.reason, RejectionReason.structuralPart);
    expect(structural.outcome, ValidationOutcome.notSupportedByDemonstrator);
    expect(rules.remove(after, InstanceIds.ring(1)).composition, same(after));

    final refill = rules.addCharm(after, _mini);
    expect(refill.isAccepted, isTrue);
    expect(refill.focusId, InstanceIds.charm(1));
    expect(refill.composition.chainSlotLinks, hasLength(2));
    expect(
      refill.composition.chainSlotLinks.map((a) => a.parentAnchor),
      containsAll(['link-01', 'link-02']),
    );
  });

  test('charm resin memakai ring 10 mm; charm lain memakai ring 6 mm', () {
    var c = catalog.starter;
    final mini = rules.addCharm(c, _mini);
    c = mini.composition;
    expect(c.instance(InstanceIds.ring(1))!.productId, CatalogIds.charmRing);
    final resin = rules.addCharm(c, _resinK);
    expect(resin.isAccepted, isTrue);
    c = resin.composition;
    expect(c.instance(InstanceIds.ring(2))!.productId, CatalogIds.topRing);
    expect(c.instance(InstanceIds.charm(2))!.colorId, 'lichera-mystic-veil');
    expect(rules.total(c), 2950 + 400 + 80 + 5000 + 100);
  });

  test('warna ring mengikuti ring atas; ring tidak bisa diubah sendiri', () {
    var c = rules.addCharm(catalog.starter, _mini).composition;
    c = rules.addCharm(c, _resinK).composition;
    final recolored = rules.changeColor(c, InstanceIds.connector, 'gold');
    expect(recolored.isAccepted, isTrue);
    c = recolored.composition;
    for (final link in c.chainSlotLinks) {
      expect(c.instance(link.childInstance)!.colorId, 'gold');
    }
    expect(c.connector.colorId, 'gold');

    final direct = rules.changeColor(c, InstanceIds.ring(1), 'putih');
    expect(direct.rejection!.reason, RejectionReason.structuralPart);
    expect(
      rules.changeColor(c, InstanceIds.charm(1), 'gold').isAccepted,
      isFalse,
      reason: 'charm hanya punya warna silver',
    );
  });

  test('kapasitas memakai anchor asli lalu dibatasi 14', () {
    for (final (chainId, count) in [
      (_chain4, 4),
      (_oval, 8),
      (_chain50, 14),
      (_chain70, 14),
    ]) {
      final swapped = rules.swapChain(catalog.starter, chainId);
      expect(swapped.isAccepted, isTrue);
      expect(rules.slots(swapped.composition).capacity, count);
    }

    final full = addMany(catalog.starter, _mini, 14);
    expect(rules.slots(full).used, 14);
    expect(rules.slots(full).capacity, 14);
    expect(full.instances, hasLength(31));
    expect(rules.total(full), 2950 + 14 * (400 + 80));
    expect(
      full.chainSlotLinks.map((a) => a.parentAnchor),
      containsAll([
        for (var i = 1; i <= 14; i++) 'link-${i.toString().padLeft(2, '0')}',
      ]),
    );
    expect(
      full.chainSlotLinks.any((a) => a.parentAnchor == 'link-15'),
      isFalse,
    );
    // Anchor ke-19 tetap ada di katalog walau tidak masuk kapasitas 14.
    expect(rules.product(_chain70)!.slotAnchors, hasLength(19));

    final rejected = rules.addCharm(full, _mini);
    expect(rejected.isAccepted, isFalse);
    expect(rejected.rejection!.reason, RejectionReason.slotsFull);
    expect(rejected.rejection!.capacity, 14);
    expect(rejected.rejection!.used, 14);
    expect(rejected.composition, same(full));
  });

  test('ganti rantai memindahkan pasangan ring+charm ke slot awal', () {
    var c = catalog.starter;
    c = rules.swapChain(c, _chain50).composition;
    c = rules.addCharm(c, _mini).composition;
    c = rules.addCharm(c, _moon).composition;
    expect(c.chainSlotLinks.map((a) => a.parentAnchor), ['link-01', 'link-02']);

    final toOval = rules.swapChain(c, _oval);
    expect(toOval.isAccepted, isTrue);
    final oval = toOval.composition;
    expect(oval.chain.productId, _oval);
    expect(oval.chainSlotLinks.map((a) => a.parentAnchor), [
      'link-01-left',
      'link-01-right',
    ]);
    expect(oval.chainSlotLinks.map((a) => a.childInstance), [
      InstanceIds.ring(1),
      InstanceIds.ring(2),
    ]);
    expect(oval.instance(InstanceIds.charm(1))!.productId, _mini);
    expect(oval.instance(InstanceIds.charm(2))!.productId, _moon);

    final tooShort = addMany(catalog.starter, _mini, 9);
    final rejected = rules.swapChain(tooShort, _oval);
    expect(rejected.isAccepted, isFalse);
    expect(rejected.rejection!.reason, RejectionReason.chainTooShort);
    expect(rejected.rejection!.capacity, 8);
    expect(rejected.rejection!.used, 9);
    expect(rejected.composition, same(tooShort));

    final to4 = rules.swapChain(addMany(catalog.starter, _mini, 4), _chain4);
    expect(to4.isAccepted, isTrue);
    expect(to4.composition.chainSlotLinks, hasLength(4));
  });

  test(
    'produk dan warna arsip tidak ditawarkan, tetapi desain lama tetap dibuka',
    () {
      final archived = CatalogContext.validate(
        fixtureSnapshot(
          stateOverrides: const {
            'base-01-star-ring': {
              'status': 'archived',
              'archivedColorIds': ['pink'],
            },
            _mini: {'status': 'archived', 'archivedColorIds': <String>[]},
            'base-03-heart-carabiner': {
              'status': 'active',
              'archivedColorIds': ['hitam'],
            },
          },
        ),
      );
      final byId = {for (final p in archived.products) p.id: p};
      expect(byId['base-01-star-ring']!.archived, isTrue);
      expect(byId[_mini]!.archived, isTrue);
      expect(byId['base-03-heart-carabiner']!.allowsColor('hitam'), isTrue);
      expect(
        byId['base-03-heart-carabiner']!.allowsSelectableColor('hitam'),
        isFalse,
      );
      expect(archived.cards, hasLength(12));
      expect(
        archived
            .byRole(ProductRole.base)
            .any((p) => p.id == 'base-01-star-ring'),
        isFalse,
      );
      expect(
        archived.byRole(ProductRole.charm).any((p) => p.id == _mini),
        isFalse,
      );

      // Starter memakai base03 hitam yang kini berstatus warna arsip dan tetap valid.
      expect(archived.starter.base.colorId, 'hitam');
      final changeArchived = archived.rules.changeColor(
        archived.starter,
        InstanceIds.base,
        'hitam',
      );
      expect(changeArchived.isAccepted, isFalse);
      expect(
        archived.rules
            .changeColor(archived.starter, InstanceIds.base, 'pink')
            .isAccepted,
        isTrue,
      );
      expect(
        archived.rules
            .swapBase(archived.starter, 'base-01-star-ring')
            .isAccepted,
        isFalse,
      );
      expect(
        archived.rules.addCharm(archived.starter, _mini).isAccepted,
        isFalse,
      );
      expect(
        archived.rules.addCharm(archived.starter, _moon).isAccepted,
        isTrue,
      );

      // Payload lama memakai produk arsip base01 dan charm arsip mini.
      var old = rules
          .swapBase(catalog.starter, 'base-01-star-ring')
          .composition;
      old = rules.changeColor(old, InstanceIds.base, 'pink').composition;
      old = rules.addCharm(old, _mini).composition;
      final payload = catalog.codec.encode(old).toJson();
      final decoded = archived.codec.decode(payload);
      expect(decoded, isNotNull);
      expect(decoded!.base.productId, 'base-01-star-ring');
      expect(decoded.base.colorId, 'pink');
      expect(decoded.instance(InstanceIds.charm(1))!.productId, _mini);
    },
  );

  test('codec menyimpan tepat 7 key dan membaca ulang komposisi yang sama', () {
    final c = addMany(catalog.starter, _mini, 2);
    final saved = catalog.codec.encode(c);
    final json = saved.toJson();
    expect(json.keys.toSet(), {
      'designSchemaVersion',
      'starterId',
      'fixtureVersion',
      'catalogId',
      'catalogVersion',
      'instances',
      'attachments',
    });
    expect(json['designSchemaVersion'], 3);
    expect(json['catalogVersion'], '1.4.0');
    final attachments = json['attachments']! as List;
    for (final a in attachments) {
      expect((a as Map)['rotationOffset'], [0, 0, 0, 1]);
    }
    expect(catalog.codec.decode(_copy(json)), c);
    expect(
      catalog.starter,
      catalog.codec.decode(catalog.codec.encode(catalog.starter).toJson()),
    );
  });

  test('codec menolak versi, identitas, key, rotasi, dan tautan tidak sah', () {
    final two = addMany(catalog.starter, _mini, 2);
    final base = catalog.codec.encode(two).toJson();

    Map<String, Object?> mutated(void Function(Map<String, Object?> j) edit) {
      final json = _copy(base);
      edit(json);
      return json;
    }

    expect(
      catalog.codec.decode(mutated((j) => j['designSchemaVersion'] = 2)),
      isNull,
    );
    expect(
      catalog.codec.decode(mutated((j) => j['catalogId'] = 'lain')),
      isNull,
    );
    expect(catalog.codec.decode(mutated((j) => j['extra'] = true)), isNull);
    expect(catalog.codec.decode(mutated((j) => j.remove('starterId'))), isNull);

    expect(
      catalog.codec.decode(
        mutated((j) {
          ((j['attachments']! as List).first as Map)['rotationOffset'] = [
            0,
            0,
            0,
            -1,
          ];
        }),
      ),
      isNull,
    );

    expect(
      catalog.codec.decode(
        mutated((j) {
          (j['instances']! as List).removeWhere(
            (i) => (i as Map)['id'] == InstanceIds.ring(2),
          );
        }),
      ),
      isNull,
    );

    // Charm harus menempel ke ring, bukan langsung ke rantai.
    expect(
      catalog.codec.decode(
        mutated((j) {
          final attachments = j['attachments']! as List;
          final link = attachments.firstWhere(
            (a) => (a as Map)['childInstance'] == InstanceIds.charm(1),
          ) as Map;
          link['parentInstance'] = InstanceIds.chain;
        }),
      ),
      isNull,
    );

    // Anchor ke-15 ada di produk 70 mm, tetapi di luar kapasitas 14.
    expect(
      catalog.codec.decode(
        mutated((j) {
          final list = j['attachments']! as List;
          final link = list.firstWhere(
            (a) => (a as Map)['childInstance'] == InstanceIds.ring(1),
          ) as Map;
          link['parentAnchor'] = 'link-15';
        }),
      ),
      isNull,
    );

    // Dua ring tidak boleh memakai anchor slot yang sama.
    expect(
      catalog.codec.decode(
        mutated((j) {
          final list = j['attachments']! as List;
          final second = list.firstWhere(
            (a) => (a as Map)['childInstance'] == InstanceIds.ring(2),
          ) as Map;
          second['parentAnchor'] = 'link-01';
        }),
      ),
      isNull,
    );

    // Warna ring harus sama dengan ring atas.
    expect(
      catalog.codec.decode(
        mutated((j) {
          final list = j['instances']! as List;
          final ring = list.firstWhere(
            (i) => (i as Map)['id'] == InstanceIds.ring(1),
          ) as Map;
          ring['colorId'] = 'gold';
        }),
      ),
      isNull,
    );
  });

  test(
    'codec menolak ring salah untuk resin, ID tidak berpasangan, dan 15 charm',
    () {
      final resin = rules.addCharm(catalog.starter, _resinK).composition;
      final resinPayload = catalog.codec.encode(resin).toJson();
      final wrongRing = _copy(resinPayload);
      ((wrongRing['instances']! as List).firstWhere(
        (i) => (i as Map)['id'] == InstanceIds.ring(1),
      ) as Map)['productId'] = CatalogIds.charmRing;
      expect(catalog.codec.decode(wrongRing), isNull);

      final two = addMany(catalog.starter, _mini, 2);
      final mismatch = catalog.codec.encode(two).toJson();
      for (final raw in mismatch['instances']! as List) {
        final i = raw as Map;
        if (i['id'] == InstanceIds.charm(2)) i['id'] = InstanceIds.charm(4);
      }
      for (final raw in mismatch['attachments']! as List) {
        final a = raw as Map;
        if (a['childInstance'] == InstanceIds.charm(2)) {
          a['childInstance'] = InstanceIds.charm(4);
        }
      }
      expect(catalog.codec.decode(mismatch), isNull);

      final fourteen = addMany(catalog.starter, _mini, 14);
      final overflow = _copy(catalog.codec.encode(fourteen).toJson());
      (overflow['instances']! as List).addAll([
        {
          'id': InstanceIds.ring(15),
          'productId': CatalogIds.charmRing,
          'colorId': 'silver',
        },
        {'id': InstanceIds.charm(15), 'productId': _mini, 'colorId': 'silver'},
      ]);
      (overflow['attachments']! as List).addAll([
        {
          'parentInstance': InstanceIds.chain,
          'parentAnchor': 'link-15',
          'childInstance': InstanceIds.ring(15),
          'childAnchor': 'inner',
          'rotationOffset': [0, 0, 0, 1],
        },
        {
          'parentInstance': InstanceIds.ring(15),
          'parentAnchor': 'outer',
          'childInstance': InstanceIds.charm(15),
          'childAnchor': 'top-bail',
          'rotationOffset': [0, 0, 0, 1],
        },
      ]);
      expect(catalog.codec.decode(overflow), isNull);
    },
  );

  test('CatalogContext menolak snapshot rusak atau preset tidak cocok', () {
    final snapshot = fixtureSnapshot();
    expect(
      () => CatalogContext.validate(
        CatalogSnapshot(
          identity: snapshot.identity,
          products: snapshot.products,
          starterDesign: const {'designSchemaVersion': 3},
        ),
      ),
      throwsA(isA<CatalogInvalidException>()),
    );
    expect(
      () => CatalogContext.validate(
        CatalogSnapshot(
          identity: snapshot.identity,
          products: [...snapshot.products, snapshot.products.first],
          starterDesign: snapshot.starterDesign,
        ),
      ),
      throwsA(isA<CatalogInvalidException>()),
    );
    expect(
      () => CatalogContext.validate(
        CatalogSnapshot(
          identity: snapshot.identity,
          products: [
            for (final p in snapshot.products)
              if (p.id != CatalogIds.charmRing) p,
          ],
          starterDesign: snapshot.starterDesign,
        ),
      ),
      throwsA(isA<CatalogInvalidException>()),
    );
  });
}
