import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/core/utils/format.dart';
import 'package:orbie_mobile/domain/entities/catalog_product.dart';
import 'package:orbie_mobile/domain/entities/composition.dart';
import 'package:orbie_mobile/presentation/screens/catalog/jump_ring_card.dart';
import 'package:orbie_mobile/presentation/screens/home/price_section.dart';
import 'package:orbie_mobile/presentation/screens/home/roles_section.dart';
import 'package:orbie_mobile/presentation/state/catalog_state.dart';
import 'package:orbie_mobile/presentation/state/catalog_view_state.dart';
import 'package:orbie_mobile/presentation/state/composer_state.dart';
import 'package:orbie_mobile/presentation/widgets/brand_links.dart';
import 'package:orbie_mobile/presentation/widgets/choices.dart';
import 'package:orbie_mobile/presentation/widgets/orbie_button.dart';
import 'package:orbie_mobile/presentation/widgets/product_card.dart';

import 'harness.dart';

/// Informasi yang disamakan dengan versi web.
void main() {
  setUpAll(loadFonts);

  Finder card(String id) => find.byWidgetPredicate(
    (w) => w is ProductCard && w.product.id == id,
    skipOffstage: false,
  );
  Finder inside(Finder parent, Finder child) =>
      find.descendant(of: parent, matching: child);

  testWidgets('kartu katalog menampilkan warna, slot, dan Starter', (t) async {
    final handle = t.ensureSemantics();
    final r = await AppRobot.start(t);
    await r.go('/katalog');

    final base = card('base-03-heart-carabiner');
    expect(
      inside(base, find.byType(ColorDot)),
      findsNWidgets(ProductCard.maxDots),
    );
    expect(inside(base, find.text('+6')), findsOneWidget);
    expect(inside(base, find.text('Hitam')), findsOneWidget);
    expect(inside(base, find.text(r.l.starter)), findsOneWidget);
    expect(
      inside(base, find.textContaining('Zinc Alloy · 41')),
      findsOneWidget,
    );

    final chain = card('chain-01-metal-extender-70mm');
    expect(inside(chain, find.text('14 slot charm')), findsOneWidget);
    expect(inside(chain, find.text(r.l.starter)), findsOneWidget);
    await t.ensureVisible(chain);
    await t.pumpAndSettle();
    final label = t
        .getSemantics(inside(chain, find.byType(ExcludeSemantics)).first)
        .label;
    for (final part in ['3 warna', '14 slot charm', 'Starter']) {
      expect(label, contains(part));
    }

    final charm = card(mini);
    expect(inside(charm, find.text('Silver')), findsOneWidget);
    expect(inside(charm, find.textContaining('+')), findsNothing);
    expect(inside(charm, find.text(r.l.starter)), findsNothing);
    handle.dispose();
  });

  testWidgets('dua kartu sebaris sama tinggi', (t) async {
    final r = await AppRobot.start(t, size: const Size(360, 800));
    await r.go('/katalog');
    final cards = find.byType(ProductCard);
    final n = cards.evaluate().length;
    expect(n, 14);
    for (var i = 0; i + 1 < n; i += 2) {
      expect(t.getSize(cards.at(i)).height, t.getSize(cards.at(i + 1)).height);
    }
  });

  testWidgets('total starter di Beranda berasal dari aturan katalog', (
    t,
  ) async {
    final r = await AppRobot.start(t);
    final catalog = r.container.read(catalogContextProvider);
    // Racikan aktif tidak memengaruhi struk.
    await r.addCharms(2);
    await r.settle();
    final section = find.byType(PriceSection);
    final total = formatRupiah(catalog.rules.total(catalog.starter));
    expect(total, 'Rp 2.950');
    expect(inside(section, find.text(total)), findsOneWidget);
    expect(inside(section, find.text(r.l.slotsFilled(0, 14))), findsOneWidget);
  });

  testWidgets('Racik sekarang di rincian harga menjaga racikan', (t) async {
    final r = await AppRobot.start(t);
    await r.addCharms(2);
    final before = r.composition;
    await r.tapOn(inside(find.byType(PriceSection), find.byType(OrbieButton)));
    expect(find.text(r.l.saveDesign), findsOneWidget);
    expect(r.composition, same(before));
    expect(r.composer.isDirty, isTrue);
  });

  testWidgets('Lihat di katalog membuka filter peran atau Ring Sambung', (
    t,
  ) async {
    final r = await AppRobot.start(t);
    final roles = find.byType(RolesSection);
    ProductRole? filter() => r.container.read(catalogViewProvider).filter;

    await r.tapOn(inside(roles, find.text(r.l.roleChain)));
    expect(
      inside(
        roles,
        find.text(
          r.l.roleChainBody(
            r.l.localeName == 'id' ? '4, 8, atau 14' : '4, 8, or 14',
          ),
        ),
      ),
      findsOneWidget,
    );
    await r.tap(r.l.viewInCatalog);
    expect(filter(), ProductRole.chain);
    expect(find.byType(ProductCard), findsNWidgets(4));

    await r.go('/');
    await r.tapOn(inside(roles, find.text(r.l.roleConnector)));
    await r.tap(r.l.viewInCatalog);
    expect(filter(), isNull);
    await r.go('/katalog');
    expect(find.byType(JumpRingCard), findsOneWidget);
    expect(find.text('Jump Ring 10 mm'), findsOneWidget);
    expect(find.text('Jump Ring 6 mm'), findsNothing);
    final ring = t.getRect(find.byType(JumpRingCard));
    expect(ring.top, inInclusiveRange(0, 500));
    expect(
      find.text(r.l.ringBody).hitTestable(),
      findsOneWidget,
      reason: 'kartu Ring Sambung harus terlihat',
    );
  });

  testWidgets('baris Ring Sambung di Racik membuka pilihan warnanya', (
    t,
  ) async {
    final r = await AppRobot.start(t);
    await r.addCharms(1);
    await r.push('/racik');
    for (final tab in [r.l.roleBase, r.l.roleChain, r.l.roleCharm]) {
      await r.tap(tab);
      expect(find.text(r.l.connectorColor('Silver')), findsOneWidget);
    }
    await r.tap(r.l.change);
    expect(r.composer.selectedInstanceId, InstanceIds.connector);
    expect(find.text(r.l.remove), findsNothing);
    await r.tap('Gold');
    expect(r.composition.connector.colorId, 'gold');
    expect(find.text(r.l.connectorColor('Gold')), findsOneWidget);
  });

  for (final size in const [Size(360, 640), Size(390, 844)]) {
    for (final (chainId, chainColor) in [
      ('chain-01-metal-extender-70mm', 'silver'),
      ('chain-02-plastic-oval', 'putih'),
    ]) {
      testWidgets('ring di ilustrasi mudah disentuh: $size $chainId', (
        t,
      ) async {
        final handle = t.ensureSemantics();
        final r = await AppRobot.start(t, size: size);
        final notifier = r.container.read(composerProvider.notifier);
        for (final base in [
          'base-01-star-ring',
          'base-02-round-spring-ring',
          'base-03-heart-carabiner',
        ]) {
          notifier
            ..useProduct(base, 'hitam')
            ..useProduct(chainId, chainColor);
          await r.push('/racik');
          Rect area(String id) {
            final c = r.composition.instance(id)!;
            final p = r.container
                .read(catalogContextProvider)
                .rules
                .product(c.productId)!;
            final node = find.semantics
                .byLabel(
                  '${p.name.id}, ${p.colorOrDefault(c.colorId).label.id}',
                )
                .evaluate()
                .single;
            var rect = node.rect;
            SemanticsNode? n = node;
            while (n != null) {
              if (n.transform case final m?) {
                rect = MatrixUtils.transformRect(m, rect);
              }
              n = n.parent;
            }
            return rect;
          }

          final ring = area(InstanceIds.connector);
          final top = area(InstanceIds.base);
          final chain = area(InstanceIds.chain);
          expect(ring.width, greaterThanOrEqualTo(43.99));
          expect(ring.height, greaterThanOrEqualTo(43.99));
          expect(top.height, greaterThanOrEqualTo(43.99), reason: base);
          expect(top.bottom, lessThanOrEqualTo(ring.top + 0.01));
          expect(chain.top, greaterThanOrEqualTo(ring.bottom - 0.01));
          expect(chain.height, greaterThanOrEqualTo(40));
          for (final (id, rect) in [
            (InstanceIds.connector, ring),
            (InstanceIds.base, top),
            (InstanceIds.chain, chain),
          ]) {
            await t.tapAt(rect.center);
            await t.pumpAndSettle();
            expect(r.composer.selectedInstanceId, id);
          }
          await r.go('/');
        }
        handle.dispose();
      });
    }
  }

  testWidgets('tautan merek disalin lalu muncul pesan', (t) async {
    final copied = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final r = await AppRobot.start(t);
    await r.tapOn(find.text(BrandLinks.site));
    expect(find.text(r.l.copied), findsOneWidget);
    await r.go('/profil');
    await r.tapOn(find.text(r.l.brandInstagram(BrandLinks.handle)));
    expect(copied, [BrandLinks.site, BrandLinks.handle]);
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('judul Koleksi, menu bawah tetap', (t) async {
    final r = await AppRobot.start(t);
    await r.go('/koleksi');
    expect(find.text('Desain Tersimpan'), findsOneWidget);
    expect(find.text('Koleksi'), findsOneWidget);
  });
}
