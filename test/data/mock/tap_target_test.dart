import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  setUpAll(loadFonts);

  // Layar dibuat tinggi supaya tidak ada tombol yang terpotong gulungan.
  void check(
    String name,
    Future<void> Function(AppRobot r) go, {
    bool loggedIn = true,
    int saved = 3,
  }) {
    testWidgets('area sentuh minimal 44: $name', (t) async {
      final handle = t.ensureSemantics();
      final r = await AppRobot.start(
        t,
        size: const Size(390, 5200),
        loggedIn: loggedIn,
        saved: saved,
      );
      await go(r);
      await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
      await t.pump(const Duration(seconds: 8));
      handle.dispose();
    });
  }

  check('beranda', (r) => r.addCharms(1));
  check('katalog', (r) => r.go('/katalog'));
  check('detail', (r) => r.go('/katalog/base-01-star-ring'));
  check('koleksi', (r) => r.go('/koleksi'));
  check('koleksi kosong', saved: 0, (r) => r.go('/koleksi'));
  check('profil', (r) => r.go('/profil'));
  check('profil tamu', loggedIn: false, (r) => r.go('/profil'));
  check('masuk', loggedIn: false, (r) => r.go('/masuk'));
  check('daftar', loggedIn: false, (r) => r.go('/daftar'));
  check('404', (r) => r.go('/entah'));
  check('racik base', (r) async {
    await r.push('/racik');
    await r.tap(r.l.roleBase);
  });
  check('racik ring', (r) async {
    await r.push('/racik');
    await r.tap(r.l.change);
  });
  check('racik charm', (r) async {
    await r.addCharms(2);
    await r.push('/racik');
    await r.tap(r.l.roleCharm);
  });
  check('komposisi', (r) async {
    await r.push('/racik');
    await r.tap(r.l.viewDetails);
  });
  check('simpan', loggedIn: false, (r) async {
    await r.push('/racik');
    await r.tap(r.l.saveDesign);
  });
}
