import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/app.dart';
import 'package:orbie_mobile/core/di/repositories_provider.dart';
import 'package:orbie_mobile/core/l10n/generated/app_localizations.dart';
import 'package:orbie_mobile/core/router/app_router.dart';
import 'package:orbie_mobile/data/mock/mock_account_repository.dart';
import 'package:orbie_mobile/data/mock/mock_design_repository.dart';
import 'package:orbie_mobile/domain/entities/composition.dart';
import 'package:orbie_mobile/domain/repositories/account_repository.dart';
import 'package:orbie_mobile/domain/repositories/catalog_repository.dart';
import 'package:orbie_mobile/presentation/state/catalog_state.dart';
import 'package:orbie_mobile/presentation/state/composer_state.dart';
import 'package:orbie_mobile/presentation/state/settings_state.dart';

import 'fixture_catalog.dart';

/// Isi folder ini memakai salinan fixture manifest dan mock desain/akun.
const mini = 'charm-03-mini-star';

Future<void> loadFonts() async {
  const files = {
    'Space Grotesk': ['SpaceGrotesk-SemiBold', 'SpaceGrotesk-Bold'],
    'Inter': ['Inter-Regular', 'Inter-Medium', 'Inter-SemiBold'],
  };
  for (final e in files.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

class AppRobot {
  AppRobot(this.tester, this.l);

  final WidgetTester tester;
  final AppLocalizations l;

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(OrbieApp)));
  ComposerState get composer => container.read(composerProvider);
  Composition get composition => composer.composition;
  int get total =>
      container.read(catalogContextProvider).rules.total(composition);

  static Future<AppRobot> start(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    String lang = 'id',
    double textScale = 1,
    bool loggedIn = false,
    int saved = 3,
    AccountRepository? account,
    CatalogRepository? catalog,
    bool settle = true,
    bool motion = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = const FakeViewPadding(top: 24, bottom: 24)
      ..viewPadding = const FakeViewPadding(top: 24, bottom: 24);
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      // Hiasan yang bergerak terus membuat pumpAndSettle tidak pernah selesai.
      ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        disableAnimations: !motion,
      );
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountRepositoryProvider.overrideWithValue(
            account ?? MockAccountRepository(loggedIn: loggedIn),
          ),
          designRepositoryProvider.overrideWithValue(
            MockDesignRepository(sampleCount: saved),
          ),
          catalogRepositoryProvider.overrideWithValue(
            catalog ?? const FixtureCatalogRepository(),
          ),
        ],
        child: const OrbieApp(),
      ),
    );
    final robot = AppRobot(tester, lookupAppLocalizations(Locale(lang)));
    robot.container.read(settingsProvider.notifier).setLanguage(lang);
    if (settle) await robot.settle();
    return robot;
  }

  Future<void> go(String path) async {
    container.read(routerProvider).go(path);
    await settle();
  }

  Future<void> push(String path) async {
    container.read(routerProvider).push(path);
    await settle();
  }

  /// Mengetuk teks yang terlihat, setelah digulir ke layar.
  Future<void> tap(String text, {bool last = true}) =>
      tapOn(last ? find.text(text).last : find.text(text).first);

  Future<void> tapOn(Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await settle();
  }

  /// Menunggu latensi repository mock (beberapa panggilan berurutan) dan animasi.
  Future<void> settle() async {
    for (var i = 0; i < 4; i++) {
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 160));
    }
    await tester.pumpAndSettle();
  }

  Future<void> addCharms(int n) async {
    final notifier = container.read(composerProvider.notifier);
    for (var i = 0; i < n; i++) {
      notifier.useProduct(mini, 'silver');
    }
    await tester.pumpAndSettle();
  }

  Future<void> type(int field, String text) async {
    await tester.enterText(find.byType(TextField).at(field), text);
    await tester.pumpAndSettle();
  }

  /// Menyimpan gambar layar bila dijalankan dengan --dart-define=SHOTS=folder.
  Future<void> shot(String name) async {
    const dir = String.fromEnvironment('SHOTS');
    if (dir.isEmpty) return;
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
      await Future<void>.delayed(const Duration(milliseconds: 60));
    });
    await tester.pumpAndSettle();
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }
}
