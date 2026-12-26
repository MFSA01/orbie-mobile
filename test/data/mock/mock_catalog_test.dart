import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/core/di/repositories_provider.dart';
import 'package:orbie_mobile/data/mock/mock_catalog_data.dart';
import 'package:orbie_mobile/data/mock/mock_saved_designs_data.dart';
import 'package:orbie_mobile/domain/entities/catalog_product.dart';
import 'package:orbie_mobile/domain/entities/catalog_snapshot.dart';
import 'package:orbie_mobile/domain/entities/composition.dart';
import 'package:orbie_mobile/domain/entities/validation_outcome.dart';
import 'package:orbie_mobile/domain/services/catalog_context.dart';

const _mini = 'charm-03-mini-star';
const _oval = 'chain-02-plastic-oval';

CatalogSnapshot _snapshot({
  List<CatalogProduct>? products,
  Map<String, Object?>? starter,
}) => CatalogSnapshot(
  identity: mockCatalogIdentity,
  products: products ?? mockProducts,
  starterDesign: starter ?? mockStarterDesign,
  showcaseDesigns: mockDesigns,
);

void main() {
  final catalog = CatalogContext.validate(_snapshot());
  final rules = catalog.rules;

  Composition withCharms(Composition c, int n) {
    for (var i = 0; i < n; i++) {
      final r = rules.addCharm(c, _mini);
      expect(r.isAccepted, isTrue);
      c = r.composition;
    }
    return c;
  }

  test('provider DI memakai kontrak domain', () {
    expect(catalogRepositoryProvider, isNotNull);
  });

  test('10 produk, 9 kartu, 3 per tab', () {
    expect(catalog.products, hasLength(10));
    expect(catalog.cards, hasLength(9));
    for (final r in [ProductRole.base, ProductRole.chain, ProductRole.charm]) {
      expect(catalog.byRole(r), hasLength(3));
    }
  });

  test('starter Rp 2.920 dan 0/8, tambah Mini Star jadi Rp 3.320 dan 1/8', () {
    expect(rules.total(catalog.starter), 2920);
    expect(rules.slots(catalog.starter).used, 0);
    expect(rules.slots(catalog.starter).capacity, 8);
    final c = withCharms(catalog.starter, 1);
    expect(rules.total(c), 3320);
    expect(rules.slots(c).used, 1);
    expect(c.charmLinks.single.parentAnchor, 'link-01');
  });

  for (final (chain, cap) in [
    ('chain-01-metal-extender-50mm', 6),
    ('chain-01-metal-extender-70mm', 8),
    (_oval, 4),
  ]) {
    test('$chain penuh di $cap', () {
      final start = rules.swapChain(catalog.starter, chain).composition;
      final full = withCharms(start, cap);
      final r = rules.addCharm(full, _mini);
      expect(r.rejection!.reason, RejectionReason.slotsFull);
      expect(r.outcome, ValidationOutcome.knownMismatch);
      expect(r.composition, same(full));
    });
  }

  test('5 charm ke rantai 4 slot ditolak tanpa perubahan', () {
    final c = withCharms(catalog.starter, 5);
    final r = rules.swapChain(c, _oval);
    expect(r.rejection!.reason, RejectionReason.chainTooShort);
    expect((r.rejection!.capacity, r.rejection!.used), (4, 5));
    expect(r.composition, same(c));
  });

  test('ganti rantai memetakan ulang slot dari awal dengan urutan sama', () {
    var c = withCharms(catalog.starter, 5);
    c = rules.remove(c, 'instance-charm-1').composition;
    expect(c.charmLinks.first.parentAnchor, 'link-02');
    final r = rules.swapChain(c, _oval);
    expect(r.isAccepted, isTrue);
    expect(
      r.composition.charmLinks.map((a) => (a.parentAnchor, a.childInstance)),
      [
        ('link-01', 'instance-charm-2'),
        ('link-02', 'instance-charm-3'),
        ('link-03', 'instance-charm-4'),
        ('link-04', 'instance-charm-5'),
      ],
    );
  });

  test('charm baru mengisi slot kosong pertama', () {
    var c = withCharms(catalog.starter, 3);
    c = rules.remove(c, 'instance-charm-2').composition;
    final r = rules.addCharm(c, _mini);
    expect(r.composition.slotOf(r.focusId!), 2);
  });

  test('ganti base mempertahankan sisanya', () {
    final c = withCharms(catalog.starter, 2);
    final r = rules.swapBase(c, 'base-01-star-ring').composition;
    expect(r.attachments, c.attachments);
    expect(r.instances.skip(1), c.instances.skip(1));
  });

  test('bagian struktural tidak bisa dihapus', () {
    for (final id in [
      InstanceIds.base,
      InstanceIds.connector,
      InstanceIds.chain,
    ]) {
      final r = rules.remove(catalog.starter, id);
      expect(r.rejection!.reason, RejectionReason.structuralPart);
      expect(r.composition, same(catalog.starter));
    }
  });

  test('warna di luar allowedColors ditolak', () {
    expect(
      rules.changeColor(catalog.starter, InstanceIds.base, 'pink').isAccepted,
      isTrue,
    );
    expect(
      rules
          .changeColor(catalog.starter, InstanceIds.base, 'rose-gold')
          .isAccepted,
      isFalse,
    );
    final c = withCharms(catalog.starter, 1);
    expect(
      rules.changeColor(c, 'instance-charm-1', 'gold').isAccepted,
      isFalse,
    );
  });

  group('Saved-Design v3', () {
    final codec = catalog.codec;

    test('tepat 7 key dan bolak-balik tanpa kehilangan', () {
      final c = withCharms(catalog.starter, 3);
      final json = codec.encode(c).toJson();
      expect(json.keys, [
        'designSchemaVersion',
        'starterId',
        'fixtureVersion',
        'catalogId',
        'catalogVersion',
        'instances',
        'attachments',
      ]);
      expect(codec.decode(json), c);
    });

    test('payload lain versi, identitas, atau rusak ditolak', () {
      final ok = codec.encode(withCharms(catalog.starter, 2)).toJson();
      List<Object?> list(String k) => [...ok[k]! as List];
      final bad = <String, Map<String, Object?>>{
        'v1': {...ok, 'designSchemaVersion': 1},
        'v2': {...ok, 'designSchemaVersion': 2},
        'versi teks': {...ok, 'designSchemaVersion': '3'},
        for (final k in [
          'starterId',
          'fixtureVersion',
          'catalogId',
          'catalogVersion',
        ])
          k: {...ok, k: 'lain'},
        'key tambahan': {...ok, 'total': 1},
        'key hilang': {...ok}..remove('catalogId'),
        'instances null': {...ok, 'instances': null},
        'tautan kurang': {
          ...ok,
          'attachments': list('attachments')..removeLast(),
        },
        'warna asing': {
          ...ok,
          'instances': [
            {
              'id': 'instance-base',
              'productId': 'base-01-star-ring',
              'colorId': 'ungu',
            },
            ...list('instances').skip(1),
          ],
        },
        'slot ganda': {
          ...ok,
          'attachments': [
            ...list('attachments').take(3),
            {...(list('attachments')[3]! as Map), 'parentAnchor': 'link-01'},
          ],
        },
        'slot di luar rantai': {
          ...ok,
          'attachments': [
            ...list('attachments').take(3),
            {...(list('attachments')[3]! as Map), 'parentAnchor': 'link-09'},
          ],
        },
        'rotasi lain': {
          ...ok,
          'attachments': [
            {
              ...(list('attachments')[0]! as Map),
              'rotationOffset': [0, 0, 1, 0],
            },
            ...list('attachments').skip(1),
          ],
        },
        'kosong': {},
      };
      expect(codec.decode(ok), isNotNull);
      bad.forEach(
        (name, json) => expect(codec.decode(json), isNull, reason: name),
      );
    });
  });

  test('katalog rusak tidak pernah lolos', () {
    final invalid = throwsA(isA<CatalogInvalidException>());
    expect(() => CatalogContext.validate(_snapshot(products: [])), invalid);
    expect(() => CatalogContext.validate(_snapshot(starter: {})), invalid);
    expect(
      () => CatalogContext.validate(
        _snapshot(products: [...mockProducts, mockProducts.first]),
      ),
      invalid,
    );
  });
}
