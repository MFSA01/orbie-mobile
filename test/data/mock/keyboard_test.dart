import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  setUpAll(loadFonts);

  for (final size in const [Size(360, 640), Size(360, 800), Size(412, 915)]) {
    testWidgets('lembar simpan tetap di atas keyboard ${size.height}', (
      t,
    ) async {
      final r = await AppRobot.start(t, size: size, loggedIn: true);
      await r.addCharms(1);
      await r.push('/racik');
      await r.tap(r.l.saveDesign);
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.showKeyboard(find.byType(TextField));
      await r.settle();
      final keyboardTop = size.height - 300;
      expect(
        t.getRect(find.byType(TextField)).bottom,
        lessThanOrEqualTo(keyboardTop),
      );
      await r.tap(r.l.saveAsNew);
      expect(find.text(r.l.designSaved(4)), findsOneWidget);
      await t.pump(const Duration(seconds: 8));
    });

    testWidgets('kolom sandi tetap di atas keyboard ${size.height}', (t) async {
      final r = await AppRobot.start(t, size: size);
      await r.go('/daftar');
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.showKeyboard(find.byType(TextField).last);
      await r.settle();
      expect(
        t.getRect(find.byType(TextField).last).bottom,
        lessThanOrEqualTo(size.height - 300),
      );
    });
  }
}
