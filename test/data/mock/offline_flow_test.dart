import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/data/mock/mock_account_repository.dart';
import 'package:orbie_mobile/domain/entities/account.dart';
import 'package:orbie_mobile/domain/entities/catalog_product.dart';
import 'package:orbie_mobile/domain/entities/composition.dart';
import 'package:orbie_mobile/domain/repositories/catalog_repository.dart';
import 'package:orbie_mobile/presentation/state/catalog_state.dart';
import 'package:orbie_mobile/presentation/state/composer_state.dart';
import 'package:orbie_mobile/presentation/state/saved_designs_state.dart';
import 'package:orbie_mobile/presentation/state/session_state.dart';

import 'fixture_catalog.dart';
import 'harness.dart';

class _SwitchableCatalog implements CatalogRepository {
  bool online = true;
  int loadCalls = 0;
  int healthCalls = 0;

  @override
  Future<CatalogLoadResult> loadCatalog() async {
    loadCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    return CatalogLoadResult(
      snapshot: fixtureSnapshot(),
      source: online ? CatalogSource.server : CatalogSource.fallback,
    );
  }

  @override
  Future<bool> checkServer() async {
    healthCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    return online;
  }
}

class _SpyAccountRepository extends MockAccountRepository {
  _SpyAccountRepository({super.loggedIn})
    : super(latency: const Duration(milliseconds: 5));

  int logIns = 0;
  int signUps = 0;
  int updates = 0;
  int deletes = 0;
  int logOuts = 0;

  @override
  Future<Account> logIn({required String email, required String password}) {
    logIns++;
    return super.logIn(email: email, password: password);
  }

  @override
  Future<Account> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    signUps++;
    return super.signUp(name: name, email: email, password: password);
  }

  @override
  Future<Account> updateProfile({
    required String accountId,
    required String name,
    required String avatarProductId,
  }) {
    updates++;
    return super.updateProfile(
      accountId: accountId,
      name: name,
      avatarProductId: avatarProductId,
    );
  }

  @override
  Future<void> deleteAccount(String accountId) {
    deletes++;
    return super.deleteAccount(accountId);
  }

  @override
  Future<void> logOut() {
    logOuts++;
    return super.logOut();
  }
}

String _fieldText(WidgetTester tester, int index) =>
    tester.widget<TextField>(find.byType(TextField).at(index)).controller!.text;

Future<void> _offlineAt(WidgetTester t, AppRobot r) async {
  expect(
    r.container.read(catalogProvider).requireValue.status,
    ServerStatus.problematic,
  );
  expect(find.text(r.l.serverProblemBanner), findsOneWidget);
}

void main() {
  setUpAll(loadFonts);

  testWidgets('offline: Masuk ditolak dan isian tetap utuh', (t) async {
    final repo = _SwitchableCatalog();
    final account = _SpyAccountRepository();
    final r = await AppRobot.start(t, catalog: repo, account: account);
    await r.go('/masuk');
    await r.type(0, 'nara@contoh.id');
    await r.type(1, 'delapan8');

    repo.online = false;
    await r.tapOn(find.text(r.l.logIn).last);

    expect(repo.healthCalls, 1);
    expect(account.logIns, 0);
    expect(r.container.read(sessionProvider).value, isNull);
    expect(find.text(r.l.serverUnavailableMessage), findsOneWidget);
    expect(find.text(r.l.logIn), findsWidgets);
    expect(_fieldText(t, 0), 'nara@contoh.id');
    expect(_fieldText(t, 1), 'delapan8');
    await _offlineAt(t, r);
  });

  testWidgets('offline: Daftar ditolak dan isian tetap utuh', (t) async {
    final repo = _SwitchableCatalog();
    final account = _SpyAccountRepository();
    final r = await AppRobot.start(t, catalog: repo, account: account);
    await r.go('/daftar');
    await r.type(0, 'Sari');
    await r.type(1, 'sari@contoh.id');
    await r.type(2, 'delapan8');
    await r.tap(r.l.consent);

    repo.online = false;
    await r.tapOn(find.text(r.l.signUp).last);

    expect(repo.healthCalls, 1);
    expect(account.signUps, 0);
    expect(r.container.read(sessionProvider).value, isNull);
    expect(find.text(r.l.serverUnavailableMessage), findsOneWidget);
    expect(_fieldText(t, 0), 'Sari');
    expect(_fieldText(t, 1), 'sari@contoh.id');
    expect(_fieldText(t, 2), 'delapan8');
    await _offlineAt(t, r);
  });

  testWidgets('offline: simpan perubahan Profil ditolak, nama tetap ada', (
    t,
  ) async {
    final repo = _SwitchableCatalog();
    final account = _SpyAccountRepository(loggedIn: true);
    final r = await AppRobot.start(
      t,
      catalog: repo,
      account: account,
      loggedIn: true,
    );
    await r.go('/profil');
    await r.tap(r.l.editProfile);
    await r.type(0, 'Nama Baru');

    repo.online = false;
    await r.tap(r.l.saveProfile);

    expect(repo.healthCalls, 1);
    expect(account.updates, 0);
    expect(r.container.read(sessionProvider).value!.name, 'Nara Putri');
    expect(find.text(r.l.serverUnavailableMessage), findsOneWidget);
    expect(find.text(r.l.saveProfile), findsOneWidget);
    expect(_fieldText(t, 0), 'Nama Baru');
    await _offlineAt(t, r);
  });

  testWidgets('offline: hapus akun ditolak dan akun tetap masuk', (t) async {
    final repo = _SwitchableCatalog();
    final account = _SpyAccountRepository(loggedIn: true);
    final r = await AppRobot.start(
      t,
      catalog: repo,
      account: account,
      loggedIn: true,
    );
    await r.go('/profil');
    await r.tap(r.l.deleteAccount);
    repo.online = false;
    await r.tapOn(find.text(r.l.deleteAccount).last);

    expect(repo.healthCalls, 1);
    expect(account.deletes, 0);
    expect(r.container.read(sessionProvider).value, isNotNull);
    expect(find.text(r.l.serverUnavailableMessage), findsOneWidget);
    expect(find.text('Nara Putri'), findsOneWidget);
    await _offlineAt(t, r);
  });

  testWidgets('cek /up segar saat pulih memuat katalog asli lalu Masuk', (
    t,
  ) async {
    final repo = _SwitchableCatalog()..online = false;
    final account = _SpyAccountRepository();
    final r = await AppRobot.start(t, catalog: repo, account: account);
    await _offlineAt(t, r);
    await r.go('/masuk');
    await r.type(0, 'nara@contoh.id');
    await r.type(1, 'delapan8');

    repo.online = true;
    await r.tapOn(find.text(r.l.logIn).last);

    expect(repo.healthCalls, 1);
    expect(repo.loadCalls, 2);
    expect(account.logIns, 1);
    expect(r.container.read(sessionProvider).value!.email, 'nara@contoh.id');
    expect(
      r.container.read(catalogProvider).requireValue.status,
      ServerStatus.online,
    );
    expect(find.text(r.l.serverProblemBanner), findsNothing);
    expect(find.text('Nara Putri'), findsOneWidget);
  });

  testWidgets('Coba lagi memulihkan katalog tanpa menghapus state racikan', (
    t,
  ) async {
    final repo = _SwitchableCatalog()..online = false;
    final r = await AppRobot.start(t, catalog: repo, saved: 3);
    await _offlineAt(t, r);
    await r.go('/koleksi');
    await r.tap('Bintang emas');
    expect(r.composer.linkedSlotId, 2);
    await r.addCharms(1);
    final notifier = r.container.read(composerProvider.notifier);
    notifier.selectTab(ProductRole.base);
    notifier.selectCard(mini);
    await t.pumpAndSettle();
    final before = r.composer;
    expect(before.linkedSlotId, 2);
    expect(before.history, isNotEmpty);
    expect(before.tab, ProductRole.base);
    expect(before.selectedInstanceId, InstanceIds.base);
    expect(before.selectedProductId, mini);

    repo.online = true;
    await r.tap(r.l.serverProblemRetry);

    expect(repo.loadCalls, 2);
    expect(
      r.container.read(catalogProvider).requireValue.status,
      ServerStatus.online,
    );
    expect(find.text(r.l.serverProblemBanner), findsNothing);
    final after = r.composer;
    expect(after, same(before));
    expect(after.composition, before.composition);
    expect(after.history, before.history);
    expect(after.tab, before.tab);
    expect(after.selectedInstanceId, before.selectedInstanceId);
    expect(after.selectedProductId, before.selectedProductId);
    expect(after.linkedSlotId, before.linkedSlotId);
    expect(find.text(r.l.saveDesign), findsOneWidget);
  });

  testWidgets('resumed memuat ulang katalog dan mempertahankan racikan', (
    t,
  ) async {
    final repo = _SwitchableCatalog()..online = false;
    final r = await AppRobot.start(t, catalog: repo);
    await _offlineAt(t, r);
    await r.addCharms(2);
    await r.go('/katalog');
    final before = r.composer;
    expect(before.history, isNotEmpty);

    repo.online = true;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await r.settle();

    expect(repo.loadCalls, 2);
    expect(repo.healthCalls, 0);
    expect(
      r.container.read(catalogProvider).requireValue.status,
      ServerStatus.online,
    );
    expect(find.text(r.l.serverProblemBanner), findsNothing);
    expect(find.text(r.l.roleCharm), findsOneWidget);
    expect(r.composer, same(before));
    expect(r.composer.history, before.history);
    expect(r.composer.linkedSlotId, before.linkedSlotId);
  });

  testWidgets('offline: keluar akun dan semua aksi desain lokal tetap jalan', (
    t,
  ) async {
    final repo = _SwitchableCatalog()..online = false;
    final account = _SpyAccountRepository(loggedIn: true);
    final r = await AppRobot.start(
      t,
      catalog: repo,
      account: account,
      loggedIn: true,
      saved: 3,
    );
    await _offlineAt(t, r);

    await r.go('/katalog');
    expect(find.text(r.l.roleCharm), findsOneWidget);

    await r.addCharms(1);
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
    await r.tap(r.l.saveAsNew);
    expect(r.composer.linkedSlotId, 4);

    await r.go('/koleksi');
    await r.tap('Bintang emas');
    expect(r.composer.linkedSlotId, 2);
    await r.go('/koleksi');
    await r.tapOn(find.bySemanticsLabel(r.l.designOptions('Bintang emas')));
    await r.tap(r.l.rename);
    await r.type(0, 'Kado Offline');
    await r.tap(r.l.saveName);
    expect(find.text('Kado Offline'), findsOneWidget);

    await r.tapOn(find.bySemanticsLabel(r.l.designOptions('Kado Offline')));
    await r.tap(r.l.deleteDesign);
    await r.tap(r.l.deleteDesign);
    expect(find.text('Kado Offline'), findsNothing);
    await r.tap(r.l.undo);
    expect(find.text('Kado Offline'), findsOneWidget);

    await r.go('/profil');
    await r.tap(r.l.logOut);
    await r.tapOn(find.text(r.l.logOut).last);
    expect(account.logOuts, 1);
    expect(r.container.read(sessionProvider).value, isNull);
    expect(find.text(r.l.guestTitle), findsOneWidget);
    expect(r.container.read(savedDesignsProvider).value, hasLength(4));
    await _offlineAt(t, r);
  });

  testWidgets('spanduk server aman di layar 360 dan teks 130%', (t) async {
    final repo = _SwitchableCatalog()..online = false;
    final r = await AppRobot.start(
      t,
      catalog: repo,
      size: const Size(360, 640),
      textScale: 1.3,
    );
    await _offlineAt(t, r);
    await r.addCharms(1);
    await r.push('/racik');
    expect(find.text(r.l.saveDesign), findsOneWidget);
    await r.go('/profil');
    expect(find.text(r.l.editProfile), findsNothing);
    expect(find.text(r.l.signUp), findsWidgets);
  });
}
