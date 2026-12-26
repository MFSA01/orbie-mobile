import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/domain/entities/catalog_product.dart';
import 'package:orbie_mobile/domain/repositories/catalog_repository.dart';
import 'package:orbie_mobile/presentation/state/catalog_state.dart';
import 'package:orbie_mobile/presentation/widgets/product_card.dart';

import 'fixture_catalog.dart';
import 'harness.dart';

class _SwitchableCatalog implements CatalogRepository {
  bool online = false;
  int loadCalls = 0;
  int healthCalls = 0;

  @override
  Future<CatalogLoadResult> loadCatalog() async {
    loadCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return CatalogLoadResult(
      snapshot: fixtureSnapshot(),
      source: online ? CatalogSource.server : CatalogSource.fallback,
    );
  }

  @override
  Future<bool> checkServer() async {
    healthCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return online;
  }
}

class _BrokenThenOkayCatalog implements CatalogRepository {
  int calls = 0;

  @override
  Future<CatalogLoadResult> loadCatalog() async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (calls == 1) throw StateError('server dan salinan cadangan rusak');
    return CatalogLoadResult(
      snapshot: fixtureSnapshot(),
      source: CatalogSource.server,
    );
  }

  @override
  Future<bool> checkServer() async => calls > 1;
}

void main() {
  setUpAll(loadFonts);

  testWidgets('server mati memakai cadangan, spanduk tampil, lalu pulih', (
    t,
  ) async {
    final repository = _SwitchableCatalog();
    final r = await AppRobot.start(t, catalog: repository);
    expect(repository.loadCalls, 1);
    expect(find.text(r.l.blockedTitle), findsNothing);
    expect(find.text(r.l.serverProblemBanner), findsOneWidget);
    expect(find.text(r.l.serverProblemRetry), findsOneWidget);
    expect(find.text(r.l.startCreating), findsWidgets);
    expect(
      r.container.read(catalogProvider).requireValue.status,
      ServerStatus.problematic,
    );

    repository.online = true;
    await r.tap(r.l.serverProblemRetry);
    expect(repository.loadCalls, 2);
    expect(find.text(r.l.serverProblemBanner), findsNothing);
    expect(find.text(r.l.serverProblemRetry), findsNothing);
    expect(find.text(r.l.startCreating), findsWidgets);
    expect(
      r.container.read(catalogProvider).requireValue.status,
      ServerStatus.online,
    );
  });

  testWidgets('Blocked hanya saat server dan cadangan sama-sama gagal', (
    t,
  ) async {
    final repository = _BrokenThenOkayCatalog();
    final r = await AppRobot.start(t, catalog: repository);
    expect(repository.calls, 1);
    expect(find.text(r.l.blockedTitle), findsOneWidget);
    expect(find.text(r.l.retry), findsOneWidget);
    expect(find.text(r.l.startCreating), findsNothing);
    expect(find.text(r.l.serverProblemBanner), findsNothing);

    await r.tap(r.l.retry);
    expect(repository.calls, 2);
    expect(find.text(r.l.blockedTitle), findsNothing);
    expect(find.text(r.l.startCreating), findsWidgets);
  });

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
