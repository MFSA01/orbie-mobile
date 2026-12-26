import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/domain/entities/catalog_product.dart';
import 'package:orbie_mobile/domain/entities/catalog_snapshot.dart';
import 'package:orbie_mobile/domain/repositories/catalog_repository.dart';
import 'package:orbie_mobile/presentation/screens/home/roles_section.dart';
import 'package:orbie_mobile/presentation/state/composer_state.dart';
import 'package:orbie_mobile/presentation/widgets/brand_links.dart';
import 'package:orbie_mobile/presentation/widgets/context_ext.dart';
import 'package:orbie_mobile/presentation/widgets/orbie_card.dart';

import 'fixture_catalog.dart';
import 'harness.dart';

class _BrokenCatalog implements CatalogRepository {
  @override
  Future<CatalogSnapshot> loadCatalog() async => const CatalogSnapshot(
    identity: fixtureIdentity,
    products: [],
    starterDesign: {},
  );
}

typedef _Scene = ({
  String name,
  bool loggedIn,
  int saved,
  Future<void> Function(AppRobot r) steps,
});

_Scene _s(
  String name,
  Future<void> Function(AppRobot r) steps, {
  bool loggedIn = true,
  int saved = 3,
}) => (name: name, loggedIn: loggedIn, saved: saved, steps: steps);

final _scenes = <_Scene>[
  _s('beranda', (r) async {}),
  _s('beranda-lanjut', (r) async => r.addCharms(1)),
  _s('beranda-faq', (r) async {
    for (final q in find.byType(QuestionTile).evaluate().toList()) {
      await r.tapOn(find.byWidget(q.widget));
    }
  }),
  _s('beranda-ajakan', (r) async {
    await r.tester.ensureVisible(find.text(r.l.ctaTitle));
    await r.settle();
  }),
  for (final role in ProductRole.values)
    _s('beranda-peran-${role.name}', (r) async {
      await r.tapOn(find.text(role.labelIn(r.l)).first);
      await r.tester.ensureVisible(find.byType(RolesSection));
      await r.settle();
    }),
  _s('beranda-harga', (r) async {
    await r.tester.ensureVisible(find.text(r.l.starterDesign));
    await r.settle();
  }),
  _s('beranda-penutup', (r) async {
    await r.tester.ensureVisible(find.text(r.l.copyright));
    await r.settle();
  }),
  _s('katalog', (r) => r.go('/katalog')),
  _s('katalog-ring', (r) async {
    await r.go('/katalog');
    await r.tapOn(find.bySemanticsLabel('Gold'));
    await r.tester.ensureVisible(find.text(r.l.useInDesign));
    await r.settle();
  }),
  _s('katalog-rantai', (r) async {
    await r.go('/katalog');
    await r.tap(r.l.roleChain);
  }),
  _s('detail-base', (r) => r.go('/katalog/base-03-heart-carabiner')),
  _s('detail-rantai', (r) => r.go('/katalog/chain-02-plastic-oval')),
  _s('detail-tidak-ada', (r) => r.go('/katalog/tidak-ada')),
  _s('404', (r) => r.go('/entah')),
  _s('racik-awal', (r) => r.push('/racik')),
  _s('racik-base', (r) async {
    await r.push('/racik');
    await r.tap(r.l.roleBase);
  }),
  _s('racik-ring', (r) async {
    await r.push('/racik');
    await r.tap(r.l.change);
  }),
  _s('racik-charm-kosong', (r) async {
    await r.push('/racik');
    await r.tap(r.l.roleCharm);
  }),
  _s('racik-kartu-terpilih', (r) async {
    await r.addCharms(5);
    await r.push('/racik');
    await r.tapOn(find.textContaining('&').first);
  }),
  _s('racik-charm-terpasang', (r) async {
    await r.addCharms(5);
    await r.push('/racik');
  }),
  _s('racik-penuh', (r) async {
    await r.addCharms(14);
    await r.push('/racik');
    await r.tapOn(find.textContaining('&').first);
    await r.tap(r.l.addCharm);
    expect(find.text(r.l.rejectFull), findsOneWidget);
  }),
  _s('racik-rantai-pendek', (r) async {
    await r.addCharms(5);
    await r.push('/racik');
    await r.tap(r.l.roleChain);
    await r.tapOn(find.textContaining('Extender Chain (4-Link)').first);
    await r.tap(r.l.swapChain);
    expect(find.text(r.l.rejectShort(4, 5)), findsOneWidget);
  }),
  _s('racik-komposisi', (r) async {
    await r.addCharms(8);
    await r.push('/racik');
    await r.tap(r.l.viewDetails);
  }),
  _s('racik-komposisi-resin', (r) async {
    final notifier = r.container.read(composerProvider.notifier);
    for (var i = 0; i < 2; i++) {
      notifier.useProduct(mini, 'silver');
    }
    notifier.useProduct('charm-lichera-letter-k', 'lichera-mystic-veil');
    await r.tester.pumpAndSettle();
    await r.push('/racik');
    await r.tap(r.l.viewDetails);
  }),
  _s('racik-tamu-simpan', loggedIn: false, (r) async {
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
    expect(find.text(r.l.saveAsNew), findsOneWidget);
  }),
  _s('racik-simpan', (r) async {
    await r.addCharms(2);
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
  }),
  _s('racik-simpan-tertaut', (r) async {
    await r.go('/koleksi');
    await r.tapOn(find.textContaining('Senin'));
    await r.addCharms(1);
    await r.tap(r.l.saveDesign);
    expect(find.text(r.l.saveChanges), findsOneWidget);
  }),
  _s('racik-simpan-penuh', saved: 5, (r) async {
    await r.addCharms(2);
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
    await r.tap(r.l.replaceDesign);
    await r.tap('Bintang emas');
  }),
  _s('racik-timpa', saved: 5, (r) async {
    await r.addCharms(2);
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
    await r.tap('Bintang emas');
    await r.tap(r.l.replaceDesign);
    expect(find.text(r.l.overwriteTitle(2)), findsOneWidget);
  }),
  _s('koleksi-3', (r) => r.go('/koleksi')),
  _s('koleksi-5', saved: 5, (r) => r.go('/koleksi')),
  _s('koleksi-kosong', saved: 0, (r) => r.go('/koleksi')),
  _s('koleksi-tamu', loggedIn: false, (r) async {
    await r.go('/koleksi');
    expect(find.text(r.l.collectionCount(3, 5)), findsOneWidget);
  }),
  _s('koleksi-menu', (r) async {
    await r.go('/koleksi');
    await r.tapOn(find.bySemanticsLabel(r.l.designOptions('Pink hari Senin')));
  }),
  _s('koleksi-ubah-nama', (r) async {
    await r.go('/koleksi');
    await r.tapOn(find.bySemanticsLabel(r.l.designOptions('Pink hari Senin')));
    await r.tap(r.l.rename);
    await r.type(0, 'x' * 61);
    await r.tap(r.l.saveName);
  }),
  _s('koleksi-hapus', (r) async {
    await r.go('/koleksi');
    await r.tapOn(find.bySemanticsLabel(r.l.designOptions('Pink hari Senin')));
    await r.tap(r.l.deleteDesign);
  }),
  _s('koleksi-dirty', (r) async {
    await r.addCharms(1);
    await r.go('/koleksi');
    await r.tapOn(find.textContaining('Senin'));
    for (final t in [r.l.cancel, r.l.continueWithoutSaving, r.l.saveFirst]) {
      expect(find.text(t), findsOneWidget);
    }
  }),
  _s('masuk', loggedIn: false, (r) => r.go('/masuk')),
  _s('masuk-dari-racik', loggedIn: false, (r) => r.go('/masuk?dari=racik')),
  _s('masuk-salah', loggedIn: false, (r) async {
    await r.go('/masuk');
    await r.type(0, 'nara@contoh');
    await r.type(1, 'charm');
    await r.tapOn(find.text(r.l.logIn).last);
    expect(find.text(r.l.errEmail), findsOneWidget);
    expect(find.text(r.l.errPassword), findsOneWidget);
  }),
  _s('daftar', loggedIn: false, (r) => r.go('/daftar')),
  _s('daftar-salah', loggedIn: false, (r) async {
    await r.go('/daftar');
    await r.tapOn(find.text(r.l.signUp).last);
    expect(find.text(r.l.errName), findsOneWidget);
    expect(find.text(r.l.errConsent), findsOneWidget);
  }),
  _s('masuk-sudah', (r) => r.go('/masuk')),
  _s('profil', (r) => r.go('/profil')),
  _s('profil-tamu', loggedIn: false, (r) => r.go('/profil')),
  _s('profil-tentang', (r) async {
    await r.go('/profil');
    await r.tap(r.l.aboutTitle);
    await r.tester.ensureVisible(find.byType(BrandLinks));
    await r.settle();
  }),
  _s('profil-ubah', (r) async {
    await r.go('/profil');
    await r.tap(r.l.editProfile);
  }),
  _s('profil-bantuan', (r) async {
    await r.go('/profil');
    await r.tap(r.l.help);
    await r.tap(r.l.help1Q);
  }),
  _s('profil-keluar', (r) async {
    await r.go('/profil');
    await r.tap(r.l.logOut);
  }),
  _s('profil-hapus', (r) async {
    await r.go('/profil');
    await r.tap(r.l.deleteAccount);
  }),
];

/// Menjalankan semua layar dan lembar pada satu ukuran layar.
void runLayoutMatrix(String label, Size size, {double scale = 1}) {
  setUpAll(loadFonts);

  // Overflow apa pun dilaporkan Flutter sebagai exception dan menggagalkan test.
  for (final lang in ['id', 'en']) {
    group('$label $lang', () {
      for (final s in _scenes) {
        testWidgets(s.name, (tester) async {
          final r = await AppRobot.start(
            tester,
            size: size,
            lang: lang,
            textScale: scale,
            loggedIn: s.loggedIn,
            saved: s.saved,
          );
          await s.steps(r);
          await r.shot('${s.name}_${label}_$lang');
          // Habiskan sisa timer pesan singkat.
          await tester.pump(const Duration(seconds: 8));
        });
      }

      testWidgets('loading', (tester) async {
        final r = await AppRobot.start(
          tester,
          size: size,
          lang: lang,
          textScale: scale,
          settle: false,
        );
        await tester.pump();
        expect(find.text(r.l.loading), findsOneWidget);
        await r.settle();
        expect(find.text(r.l.loading), findsNothing);
      });

      testWidgets('blocked', (tester) async {
        final r = await AppRobot.start(
          tester,
          size: size,
          lang: lang,
          textScale: scale,
          catalog: _BrokenCatalog(),
        );
        expect(find.text(r.l.blockedTitle), findsOneWidget);
        expect(find.text(r.l.startCreating), findsNothing);
        await r.shot('blocked_${label}_$lang');
      });
    });
  }
}
