import 'dart:convert';
import 'dart:io';

import 'package:orbie_mobile/data/remote/catalog_parser.dart';
import 'package:orbie_mobile/domain/entities/catalog_snapshot.dart';
import 'package:orbie_mobile/domain/repositories/catalog_repository.dart';

const fixturePath = 'test/fixtures/real-assets-v1_manifest.json';

/// Identitas yang tertulis di salinan fixture manifest.
const fixtureIdentity = CatalogIdentity(
  starterId: 'bag-charm-real-asset-starter',
  fixtureVersion: '2.4.0',
  catalogId: 'real-assets-v1',
  catalogVersion: '1.4.0',
);

Map<String, Object?> loadFixtureManifest() =>
    jsonDecode(File(fixturePath).readAsStringSync()) as Map<String, Object?>;

/// Respons lengkap dengan peta state produk. State bisa ditimpa per produk.
Map<String, Object?> fixtureResponse({
  Map<String, Map<String, Object?>> stateOverrides = const {},
}) {
  final manifest = loadFixtureManifest();
  final products = manifest['products']! as List;
  final states = <String, Object?>{};
  for (final product in products) {
    final id = (product as Map)['id']! as String;
    states[id] =
        stateOverrides[id] ??
        const <String, Object?>{'status': 'active', 'archivedColorIds': []};
  }
  for (final entry in stateOverrides.entries) {
    states.putIfAbsent(entry.key, () => entry.value);
  }
  return {
    'data': {
      'manifest': manifest,
      'starterDesignV3': {
        'designSchemaVersion': 3,
        'starterId': fixtureIdentity.starterId,
        'fixtureVersion': fixtureIdentity.fixtureVersion,
        'catalogId': fixtureIdentity.catalogId,
        'catalogVersion': fixtureIdentity.catalogVersion,
        'instances': <Object?>[],
        'attachments': <Object?>[],
      },
      'assets': <Object?>[],
      'products': states,
    },
  };
}

String fixtureBody({
  Map<String, Map<String, Object?>> stateOverrides = const {},
}) => jsonEncode(fixtureResponse(stateOverrides: stateOverrides));

CatalogSnapshot fixtureSnapshot({
  Map<String, Map<String, Object?>> stateOverrides = const {},
}) => const CatalogParser().parse(fixtureBody(stateOverrides: stateOverrides));

class FixtureCatalogRepository implements CatalogRepository {
  const FixtureCatalogRepository({
    this.latency = const Duration(milliseconds: 100),
    this.stateOverrides = const {},
    this.source = CatalogSource.server,
    this.serverAvailable = true,
  });

  final Duration latency;
  final Map<String, Map<String, Object?>> stateOverrides;
  final CatalogSource source;
  final bool serverAvailable;

  @override
  Future<CatalogLoadResult> loadCatalog() async {
    await Future<void>.delayed(latency);
    return CatalogLoadResult(
      snapshot: fixtureSnapshot(stateOverrides: stateOverrides),
      source: source,
    );
  }

  @override
  Future<bool> checkServer() async {
    await Future<void>.delayed(latency);
    return serverAvailable;
  }
}
