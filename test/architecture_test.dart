import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));
  String path(File f) => f.path.replaceAll(r'\', '/');

  test('hanya file DI yang mengimpor data/mock', () {
    final users = [
      for (final f in files)
        if (!path(f).startsWith('lib/data/mock/') &&
            RegExp(r'''import ['"].*data/mock/''')
                .hasMatch(f.readAsStringSync()))
          path(f),
    ];
    expect(users, ['lib/core/di/repositories_provider.dart']);
  });

  test('domain tidak bergantung pada Flutter, UI, atau data', () {
    final banned = RegExp(
      r'''import ['"](package:|.*(presentation|data|core)/)''',
    );
    expect([
      for (final f in files)
        if (path(f).startsWith('lib/domain/') &&
            banned.hasMatch(f.readAsStringSync()))
          path(f),
    ], isEmpty);
  });
}
