import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:orbie_mobile/data/remote/catalog_parser.dart';
import 'package:orbie_mobile/data/remote/remote_catalog_repository.dart';
import 'package:orbie_mobile/domain/entities/catalog_product.dart';
import 'package:orbie_mobile/domain/services/catalog_context.dart';

import '../mock/fixture_catalog.dart';

void main() {
  test('parser membaca fixture dan mengabaikan aset serta starter API', () {
    final snapshot = fixtureSnapshot();
    final byId = {for (final p in snapshot.products) p.id: p};

    expect(snapshot.identity.catalogId, fixtureIdentity.catalogId);
    expect(snapshot.identity.fixtureVersion, fixtureIdentity.fixtureVersion);
    expect(snapshot.products, hasLength(16));
    expect(byId.containsKey('connector-02-figure-8'), isFalse);
    expect(byId.containsKey('connector-03-split-ring'), isFalse);
    expect(
      byId.keys.where((id) => id.startsWith('connector-')),
      unorderedEquals([CatalogIds.topRing, CatalogIds.charmRing]),
    );

    final top = byId[CatalogIds.topRing]!;
    final small = byId[CatalogIds.charmRing]!;
    expect(top.sizeBadge?.id, '10 mm');
    expect(top.sizeBadge?.en, '10 mm');
    expect(small.sizeBadge?.id, '6 mm');
    expect(top.price, 100);
    expect(small.price, 80);
    expect(top.hasAnchor('outer-2'), isTrue);

    final chain4 = byId['chain-01-metal-extender-4link']!;
    final chain50 = byId['chain-01-metal-extender-50mm']!;
    final chain70 = byId['chain-01-metal-extender-70mm']!;
    final oval = byId['chain-02-plastic-oval']!;
    expect(chain4.slotCount, 4);
    expect(chain4.charmCapacity, 4);
    expect(chain50.slotCount, 14);
    expect(chain50.charmCapacity, 14);
    expect(chain70.slotCount, 19);
    expect(chain70.slotAnchors.last, 'link-19');
    expect(chain70.charmCapacity, 14);
    expect(oval.slotCount, 8);
    expect(oval.charmCapacity, 8);
    expect(oval.slotAnchors.take(4), [
      'link-01-left',
      'link-01-right',
      'link-02-left',
      'link-02-right',
    ]);

    final resin = byId['charm-lichera-letter-k']!;
    expect(resin.isResin, isTrue);
    expect(resin.name.id, 'LICHÉRA K');
    final metal = byId['charm-03-mini-star']!;
    expect(metal.isResin, isFalse);
    expect(metal.featured, isTrue);

    expect(snapshot.starterDesign['designSchemaVersion'], 3);
    expect(
      snapshot.showcaseDesigns,
      hasLength(5),
      reason: 'starter dan contoh dibuat lokal, bukan dari respons API',
    );
    final context = CatalogContext.validate(snapshot);
    expect(context.rules.total(context.starter), 2950);
    expect(context.showcases, hasLength(5));
  });

  test('parser membaca produk arsip dan warna arsip dari state', () {
    final snapshot = fixtureSnapshot(
      stateOverrides: const {
        'base-01-star-ring': {
          'status': 'archived',
          'archivedColorIds': ['pink'],
        },
        'charm-03-mini-star': {
          'status': 'active',
          'archivedColorIds': ['silver'],
        },
      },
    );
    final byId = {for (final p in snapshot.products) p.id: p};
    expect(byId['base-01-star-ring']!.archived, isTrue);
    expect(byId['base-01-star-ring']!.isSelectable, isFalse);
    expect(byId['base-01-star-ring']!.colorOrDefault('pink').archived, isTrue);
    expect(byId['base-01-star-ring']!.allowsColor('pink'), isTrue);
    expect(byId['charm-03-mini-star']!.archived, isFalse);
    expect(byId['charm-03-mini-star']!.selectableColors, isEmpty);
    expect(byId['charm-03-mini-star']!.isSelectable, isFalse);

    final archived = CatalogContext.validate(snapshot);
    expect(archived.cards, hasLength(12));
    expect(
      archived.byRole(ProductRole.base).any((p) => p.id == 'base-01-star-ring'),
      isFalse,
    );
    expect(
      archived
          .byRole(ProductRole.charm)
          .any((p) => p.id == 'charm-03-mini-star'),
      isFalse,
    );

    final original = CatalogContext.validate(fixtureSnapshot());
    final old = original.rules
        .addCharm(original.starter, 'charm-03-mini-star')
        .composition;
    final payload = original.codec.encode(old).toJson();
    expect(archived.codec.decode(payload)?.instances, old.instances);
  });

  test('parser menolak JSON rusak, field hilang, dan hex tidak valid', () {
    const parser = CatalogParser();
    expect(
      () => parser.parse('{bukan json'),
      throwsA(isA<CatalogFormatException>()),
    );
    expect(() => parser.parse('{}'), throwsA(isA<CatalogFormatException>()));
    final missing = fixtureResponse();
    (missing['data']! as Map).remove('products');
    expect(
      () => parser.parse(jsonEncode(missing)),
      throwsA(isA<CatalogFormatException>()),
    );

    final badHex = fixtureResponse();
    final manifest = (badHex['data']! as Map)['manifest']! as Map;
    final products = manifest['products']! as List;
    final firstColor =
        ((products.first as Map)['allowedColors']! as List).first as Map;
    firstColor['hex'] = 'hitam';
    expect(
      () => parser.parse(jsonEncode(badHex)),
      throwsA(isA<CatalogFormatException>()),
    );
  });

  test(
    'repository memanggil endpoint aktif dengan base URL dan header JSON',
    () async {
      Uri? requested;
      final client = MockClient((request) async {
        requested = request.url;
        expect(request.headers['Accept'], 'application/json');
        return http.Response.bytes(utf8.encode(fixtureBody()), 200);
      });
      final repository = RemoteCatalogRepository(
        client: client,
        baseUrl: 'http://contoh.test:8000/',
      );
      addTearDown(repository.close);

      final snapshot = await repository.loadCatalog();
      expect(
        requested.toString(),
        'http://contoh.test:8000/api/v1/catalog/active',
      );
      expect(snapshot.products, hasLength(16));
      expect(
        snapshot.products
            .firstWhere((p) => p.id == 'charm-lichera-letter-k')
            .name
            .id,
        'LICHÉRA K',
        reason: 'nama non-ASCII dibaca sebagai UTF-8 tanpa bergantung header',
      );
      expect(defaultApiBaseUrl, 'http://10.0.2.2:8000');
    },
  );

  test(
    'HTTP 503 dan kegagalan koneksi diteruskan sebagai error koneksi',
    () async {
      final unavailable = RemoteCatalogRepository(
        client: MockClient((_) async => http.Response('sibuk', 503)),
      );
      await expectLater(
        unavailable.loadCatalog(),
        throwsA(isA<CatalogConnectionException>()),
      );

      final offline = RemoteCatalogRepository(
        client: MockClient((_) async => throw http.ClientException('putus')),
      );
      await expectLater(
        offline.loadCatalog(),
        throwsA(isA<CatalogConnectionException>()),
      );
    },
  );

  test('timeout memakai batas waktu yang dikonfigurasi', () async {
    final client = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 80));
      return http.Response.bytes(utf8.encode(fixtureBody()), 200);
    });
    final repository = RemoteCatalogRepository(
      client: client,
      timeout: const Duration(milliseconds: 5),
    );
    await expectLater(
      repository.loadCatalog(),
      throwsA(isA<CatalogConnectionException>()),
    );
  });

  test('respons 200 yang malformed berujung CatalogFormatException', () async {
    final html = RemoteCatalogRepository(
      client: MockClient((_) async => http.Response('<html>', 200)),
    );
    await expectLater(
      html.loadCatalog(),
      throwsA(isA<CatalogFormatException>()),
    );

    final badUtf8 = RemoteCatalogRepository(
      client: MockClient((_) async => http.Response.bytes([0xff, 0xfe], 200)),
    );
    await expectLater(
      badUtf8.loadCatalog(),
      throwsA(isA<CatalogFormatException>()),
    );
  });

  test('normalizeBaseUrl menolak nilai kosong', () {
    expect(
      normalizeBaseUrl(' http://127.0.0.1:8000/ '),
      'http://127.0.0.1:8000',
    );
    expect(() => normalizeBaseUrl('  '), throwsA(isA<FormatException>()));
  });
}
