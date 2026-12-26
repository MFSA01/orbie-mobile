import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/domain/entities/composition.dart';
import 'package:orbie_mobile/presentation/state/catalog_state.dart';
import 'package:orbie_mobile/presentation/state/composer_state.dart';
import 'package:orbie_mobile/presentation/state/saved_designs_state.dart';
import 'package:orbie_mobile/presentation/widgets/orbie_bottom_nav.dart';

import 'harness.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> done(WidgetTester t) => t.pump(const Duration(seconds: 8));

  testWidgets('kartu hanya memilih, tombol aksi yang menambah charm', (
    t,
  ) async {
    final r = await AppRobot.start(t);
    await r.tap(r.l.startCreating);
    expect(find.text('Rp 2.950'), findsOneWidget);
    expect(find.text('0/14 slot'), findsOneWidget);
    expect(find.text(r.l.priceDisclaimer), findsOneWidget);
    expect(find.text(r.l.referenceNotice), findsOneWidget);

    await r.tap(r.l.roleCharm);
    await r.tap('Bintang Mini');
    expect(find.text(r.l.cardSelected('Charm Bintang Mini')), findsOneWidget);
    expect(find.text('Rp 2.950'), findsOneWidget);
    expect(find.text('0/14 slot'), findsOneWidget);

    await r.tap(r.l.addCharm);
    expect(find.text('Rp 3.430'), findsOneWidget);
    expect(find.text('1/14 slot'), findsOneWidget);

    await r.tap(r.l.remove);
    expect(find.text('Rp 2.950'), findsOneWidget);
    await r.tapOn(find.bySemanticsLabel(r.l.undo));
    expect(find.text('Rp 3.430'), findsOneWidget);
  });

  testWidgets('bagian struktural tidak punya tombol hapus', (t) async {
    final r = await AppRobot.start(t);
    await r.addCharms(1);
    await r.push('/racik');
    expect(find.text(r.l.remove), findsOneWidget);
    for (final tab in [r.l.roleBase, r.l.roleChain]) {
      await r.tap(tab);
      expect(find.text(r.l.remove), findsNothing);
    }
    await r.tap(r.l.viewDetails);
    await r.tap('Jump Ring 10 mm');
    expect(r.composer.selectedInstanceId, InstanceIds.connector);
    expect(find.text(r.l.remove), findsNothing);
    await r.tap('Gold');
    expect(r.composition.connector.colorId, 'gold');
  });

  testWidgets('rantai lebih pendek ditolak tanpa mengubah racikan', (t) async {
    final r = await AppRobot.start(t);
    await r.addCharms(5);
    final before = r.composition;
    await r.push('/racik');
    await r.tap(r.l.roleChain);
    await r.tap('Rantai Besi / Extender Chain (4-Link)');
    await r.tap(r.l.swapChain);
    expect(find.text(r.l.rejectShort(4, 5)), findsOneWidget);
    expect(r.composition, same(before));
  });

  testWidgets('rincian harga mengagregasi ring charm 6 mm dan 10 mm', (
    t,
  ) async {
    final r = await AppRobot.start(t);
    final notifier = r.container.read(composerProvider.notifier);
    for (var i = 0; i < 2; i++) {
      notifier.useProduct(mini, 'silver');
    }
    notifier.useProduct('charm-lichera-letter-k', 'lichera-mystic-veil');
    await t.pumpAndSettle();
    expect(r.total, 2950 + 2 * (400 + 80) + 5000 + 100);
    await r.push('/racik');
    expect(find.text('Rp 9.010'), findsOneWidget);
    await r.tap(r.l.viewDetails);
    expect(find.text(r.l.charmRingAggregate('6 mm', 2)), findsOneWidget);
    expect(find.text(r.l.charmRingAggregate('10 mm', 1)), findsOneWidget);
  });

  testWidgets('mengetuk ilustrasi memilih bagian', (t) async {
    final r = await AppRobot.start(t);
    await r.push('/racik');
    final art = find.semantics.byLabel('Base Carabiner Hati, Hitam');
    expect(art, findsOneWidget);
    await t.tapAt(
      t.getCenter(find.text('Racikan baru')) + const Offset(100, 70),
    );
    await t.pumpAndSettle();
    expect(r.composer.selectedInstanceId, InstanceIds.base);
  });

  testWidgets('tamu menyimpan tanpa diminta masuk', (t) async {
    final r = await AppRobot.start(t);
    await r.addCharms(2);
    final before = r.composition;
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
    expect(find.text(r.l.logIn), findsNothing);
    expect(find.text(r.l.saveAsNew), findsOneWidget);
    expect(r.composition, before);
    await r.tap(r.l.saveAsNew);
    // Slot 1 sampai 3 terisi, jadi slot kosong terkecil adalah 4.
    expect(find.text(r.l.designSaved(4)), findsOneWidget);
    expect(r.composer.linkedSlotId, 4);
    expect(r.composer.isDirty, isFalse);
    expect(find.text(r.l.slotName(4)), findsOneWidget);
    await r.tap(r.l.view);
    expect(find.text(r.l.collectionCount(4, 5)), findsOneWidget);
    await done(t);
  });

  testWidgets('daftar akun baru, email ganda ditolak', (t) async {
    final r = await AppRobot.start(t);
    await r.go('/profil');
    await r.tap(r.l.signUp);
    await r.type(0, 'Sari');
    await r.type(1, 'nara@contoh.id');
    await r.type(2, 'delapan8');
    await r.tap(r.l.consent);
    await r.tapOn(find.text(r.l.signUp).last);
    expect(find.text(r.l.errEmailTaken), findsOneWidget);
    await r.type(1, 'sari@contoh.id');
    await r.tapOn(find.text(r.l.signUp).last);
    expect(find.text('Sari'), findsOneWidget);
    // Desain di perangkat tidak ikut berganti saat akun berganti.
    expect(find.text(r.l.profileCount(3, 5)), findsOneWidget);
  });

  testWidgets('5/5: batal menjaga slot, ganti menimpa slot terpilih', (
    t,
  ) async {
    final r = await AppRobot.start(t, loggedIn: true, saved: 5);
    await r.addCharms(1);
    await r.go('/koleksi');
    final designs = r.container.read(savedDesignsProvider.notifier);
    final before = designs.inSlot(2)!;
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
    await r.tap(r.l.replaceDesign);
    expect(find.text(r.l.pickReplace), findsOneWidget);
    await r.type(0, 'Baru');
    await r.tap('Bintang emas');
    await r.tap(r.l.replaceDesign);
    await r.tap(r.l.cancel);
    expect(designs.inSlot(2), same(before));
    await r.tap(r.l.replaceDesign);
    await r.tap(r.l.replace);
    expect(designs.inSlot(2)!.displayName, 'Baru');
    expect(designs.inSlot(2)!.revisionToken, isNot(before.revisionToken));
    expect(r.composer.linkedSlotId, 2);
    await done(t);
  });

  testWidgets('hapus slot tertaut melepas tautan, slot lain tetap', (t) async {
    final r = await AppRobot.start(t, loggedIn: true);
    await r.go('/koleksi');
    await r.tap('Bintang emas');
    expect(r.composer.linkedSlotId, 2);
    final before = r.composition;
    await r.go('/koleksi');
    await r.tapOn(find.bySemanticsLabel(r.l.designOptions('Bintang emas')));
    await r.tap(r.l.deleteDesign);
    expect(find.text(r.l.deleteBody(2, 'Bintang emas')), findsOneWidget);
    await r.tap(r.l.deleteDesign);
    final designs = r.container.read(savedDesignsProvider.notifier);
    expect(designs.inSlot(2), isNull);
    expect(designs.inSlot(3)!.displayName, 'Tas kuliah');
    expect(designs.firstFreeSlot, 2);
    expect(r.composer.linkedSlotId, isNull);
    expect(r.composition, before);
    await r.tap(r.l.undo);
    expect(designs.inSlot(2)!.displayName, 'Bintang emas');
    expect(r.composer.linkedSlotId, 2);
    expect(r.composer.isDirty, isFalse);
    await done(t);
  });

  testWidgets('dirty guard: batal, simpan dahulu, lanjut', (t) async {
    final r = await AppRobot.start(t, loggedIn: true);
    await r.addCharms(1);
    final mine = r.composition;
    await r.go('/koleksi');
    await r.tap('Tas kuliah');
    await r.tap(r.l.cancel);
    expect(r.composition, mine);
    await r.tap('Tas kuliah');
    await r.tap(r.l.saveFirst);
    await r.type(0, 'Punyaku');
    await r.tap(r.l.saveAsNew);
    final designs = r.container.read(savedDesignsProvider.notifier);
    expect(designs.inSlot(4)!.displayName, 'Punyaku');
    expect(r.composer.linkedSlotId, 3);
    await done(t);

    await r.addCharms(0);
    await r.tap(r.l.roleBase);
    await r.tap('Merah');
    expect(r.composer.isDirty, isTrue);
    await r.go('/koleksi');
    await r.tap('Punyaku');
    await r.tap(r.l.continueWithoutSaving);
    expect(r.composer.linkedSlotId, 4);
    expect(r.composition, mine);
  });

  testWidgets('ID ke EN tidak mengubah racikan', (t) async {
    final r = await AppRobot.start(t);
    await r.addCharms(3);
    final before = r.composition;
    await r.tapOn(
      find.descendant(
        of: find.byType(OrbieBottomNav),
        matching: find.text(r.l.navProfile),
      ),
    );
    await r.tap('EN');
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Bahasa'), findsNothing);
    expect(r.composition, same(before));
    await r.push('/racik');
    expect(find.text('Rp 4.390'), findsOneWidget);
    expect(find.text('3/14 slots'), findsOneWidget);
  });

  for (final delete in [false, true]) {
    final name = delete ? 'hapus akun' : 'keluar';
    testWidgets('$name mempertahankan desain dan racikan', (t) async {
      final r = await AppRobot.start(t, loggedIn: true);
      await r.addCharms(1);
      final before = r.composition;
      await r.go('/profil');
      final label = delete ? r.l.deleteAccount : r.l.logOut;
      await r.tap(label);
      await r.tap(label);
      expect(find.text(r.l.guestTitle), findsOneWidget);
      expect(r.composition, same(before));
      expect(r.composer.isDirty, isTrue);
      await r.go('/koleksi');
      expect(find.text(r.l.collectionCount(3, 5)), findsOneWidget);
      await done(t);
    });
  }

  testWidgets('tamu membuka, mengganti nama, menghapus, dan mengurungkan', (
    t,
  ) async {
    final r = await AppRobot.start(t);
    await r.go('/koleksi');
    expect(find.text(r.l.collectionCount(3, 5)), findsOneWidget);
    expect(find.text(r.l.logIn), findsNothing);

    await r.tap('Bintang emas');
    expect(r.composer.linkedSlotId, 2);
    await r.go('/koleksi');

    await r.tapOn(find.bySemanticsLabel(r.l.designOptions('Bintang emas')));
    await r.tap(r.l.rename);
    await r.type(0, 'Kado Rani');
    await r.tap(r.l.saveName);
    expect(find.text('Kado Rani'), findsOneWidget);
    expect(find.text('Bintang emas'), findsNothing);

    await r.tapOn(find.bySemanticsLabel(r.l.designOptions('Kado Rani')));
    await r.tap(r.l.deleteDesign);
    await r.tap(r.l.deleteDesign);
    expect(find.text('Kado Rani'), findsNothing);
    expect(find.text(r.l.collectionCount(2, 5)), findsOneWidget);
    await r.tap(r.l.undo);
    expect(find.text('Kado Rani'), findsOneWidget);
    await done(t);
  });

  testWidgets('tamu mengisi slot sampai 5, lalu harus mengganti', (t) async {
    final r = await AppRobot.start(t, saved: 4);
    final designs = r.container.read(savedDesignsProvider.notifier);
    await r.addCharms(1);
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
    await r.tap(r.l.saveAsNew);
    expect(r.composer.linkedSlotId, 5);
    expect(designs.firstFreeSlot, isNull);
    await r.addCharms(1);
    await r.tap(r.l.saveDesign);
    expect(find.text(r.l.collectionFull(5)), findsOneWidget);
    expect(find.text(r.l.saveAsNew), findsNothing);
    await done(t);
  });

  testWidgets('kartu ring sambung mengubah warna dan bisa diurungkan', (
    t,
  ) async {
    final r = await AppRobot.start(t);
    final before = r.composition;
    await r.go('/katalog');
    await r.tapOn(find.bySemanticsLabel('Gold'));
    await r.tap(r.l.useInDesign);
    expect(r.composition.connector.colorId, 'gold');
    expect(r.composition.base, before.base);
    expect(
      r.total,
      r.container.read(catalogContextProvider).rules.total(before),
    );
    expect(r.composer.selectedInstanceId, InstanceIds.connector);
    await r.tapOn(find.bySemanticsLabel(r.l.undo));
    expect(r.composition, before);

    await r.go('/katalog');
    await r.tap(r.l.roleBase);
    expect(find.text(r.l.ringBody), findsNothing);
  });

  testWidgets('detail memasang komponen beserta warnanya', (t) async {
    final r = await AppRobot.start(t);
    await r.go('/katalog/base-01-star-ring');
    await r.tapOn(find.bySemanticsLabel('Pink'));
    expect(find.textContaining('Pink', findRichText: true), findsOneWidget);
    await r.tap(r.l.useInDesign);
    expect(r.composition.base.productId, 'base-01-star-ring');
    expect(r.composition.base.colorId, 'pink');
    await r.tapOn(find.bySemanticsLabel(r.l.back));
    expect(find.text(r.l.illustrationNote), findsOneWidget);
  });
}
