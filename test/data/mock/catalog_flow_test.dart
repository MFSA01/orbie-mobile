import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/domain/entities/catalog_product.dart';
import 'package:orbie_mobile/domain/entities/catalog_snapshot.dart';
import 'package:orbie_mobile/domain/repositories/catalog_repository.dart';
import 'package:orbie_mobile/presentation/state/catalog_state.dart';
import 'package:orbie_mobile/presentation/widgets/product_card.dart';

import 'fixture_catalog.dart';
import 'harness.dart';

class _FlakyCatalog implements CatalogRepository {
  int calls = 0;

  @override
  Future<CatalogSnapshot> loadCatalog() async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (calls == 1) {
      throw const _ConnectionFailure();
    }
    return fixtureSnapshot();
  }
}

class _ConnectionFailure implements Exception {
  const _ConnectionFailure();
}

void main() {
  setUpAll(loadFonts);

  testWidgets(
    'gagal koneksi membuka Blocked tanpa fallback, lalu bisa coba lagi',
    (t) async {
      final repository = _FlakyCatalog();
      final r = await AppRobot.start(t, catalog: repository);
      expect(repository.calls, 1);
      expect(find.text(r.l.blockedTitle), findsOneWidget);
      expect(find.text(r.l.retry), findsOneWidget);
      expect(find.text(r.l.startCreating), findsNothing);

      await r.tap(r.l.retry);
      expect(repository.calls, 2);
      expect(find.text(r.l.blockedTitle), findsNothing);
      expect(find.text(r.l.startCreating), findsWidgets);
    },
  );

  testWidgets('produk arsip hilang dari katalog, desain lama tetap terbuka', (
    t,
  ) async {
    final r = await AppRobot.start(
      t,
      catalog: const FixtureCatalogRepository(
        stateOverrides: {
          'base-01-star-ring': {
            'status': 'archived',
            'archivedColorIds': ['pink'],
          },
          mini: {'status': 'archived', 'archivedColorIds': <String>[]},
        },
      ),
    );
    Finder card(String id) => find.byWidgetPredicate(
      (w) => w is ProductCard && w.product.id == id,
      skipOffstage: false,
    );

    await r.go('/katalog');
    await r.tap(r.l.roleBase);
    expect(card('base-01-star-ring'), findsNothing);
    expect(card('base-02-round-spring-ring'), findsOneWidget);
    expect(find.text('Base Ring Bintang'), findsNothing);

    await r.tap(r.l.roleCharm);
    expect(card(mini), findsNothing);
    final charms = r.container
        .read(catalogContextProvider)
        .byRole(ProductRole.charm);
    expect(charms.any((p) => p.id == mini), isFalse);
    expect(charms, hasLength(5));

    await r.go('/koleksi');
    await r.tap('Bintang emas');
    expect(r.composition.base.productId, 'base-01-star-ring');
    expect(r.composition.base.colorId, 'kuning');
    expect(r.composition.instances.any((i) => i.productId == mini), isTrue);
  });
}
