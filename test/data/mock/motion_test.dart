import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbie_mobile/presentation/illustration/orbie_star.dart';
import 'package:orbie_mobile/presentation/state/settings_state.dart';
import 'package:orbie_mobile/presentation/widgets/marquee_ribbon.dart';

import 'harness.dart';

void main() {
  setUpAll(loadFonts);

  /// Detik yang sedang dipakai pita dan bintang hero.
  (double, double) clocks(WidgetTester t) {
    final painters = [
      for (final p in t.widgetList<CustomPaint>(
        find.byType(CustomPaint, skipOffstage: false),
      ))
        p.painter,
    ];
    return (
      painters.whereType<RibbonPainter>().first.seconds.value,
      painters
          .whereType<StarPainter>()
          .firstWhere((p) => p.seconds != null)
          .seconds!
          .value,
    );
  }

  Future<void> run(WidgetTester t, int seconds) async {
    for (var i = 0; i < seconds * 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('pita dan bintang bergerak, lalu diam saat animasi dikurangi', (
    t,
  ) async {
    final r = await AppRobot.start(t, motion: true, settle: false);
    await run(t, 2);
    final (ribbon, star) = clocks(t);
    await run(t, 1);
    final (ribbonLater, starLater) = clocks(t);
    expect(ribbonLater, greaterThan(ribbon));
    expect(starLater, greaterThan(star));

    r.container.read(settingsProvider.notifier).toggleReduceMotion();
    await t.pump();
    expect(clocks(t), (0, 0));
    // Tidak ada lagi frame yang dijadwalkan.
    await r.settle();
    expect(clocks(t), (0, 0));
  });

  testWidgets('pilihan sistem mematikan gerak', (t) async {
    await AppRobot.start(t);
    expect(clocks(t), (0, 0));
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('pita dibaca sekali oleh pembaca layar', (t) async {
    final r = await AppRobot.start(t);
    expect(
      find.bySemanticsLabel([r.l.ribbon1, r.l.ribbon2, r.l.ribbon3].join(', ')),
      findsOneWidget,
    );
    expect(find.byType(MarqueeRibbon), findsOneWidget);
  });
}
