import '../../domain/entities/catalog_snapshot.dart';
import '../../domain/entities/saved_design.dart';

const mockCatalogIdentity = CatalogIdentity(
  starterId: 'bag-charm-real-asset-starter',
  fixtureVersion: '2.4.0',
  catalogId: 'real-assets-v1',
  catalogVersion: '1.4.0',
);

const _topRing = 'connector-01-jump-ring-10mm';
const _charmRing = 'connector-01-jump-ring-6mm';
const _resinCharms = {
  'charm-lichera-letter-k',
  'charm-lichera-letter-o',
  'charm-lichera-letter-f',
};
const _starburst = 'charm-01-double-starburst';
const _moon = 'charm-02-crescent-moon-star';
const _mini = 'charm-03-mini-star';

Map<String, Object?> _design({
  required (String, String) base,
  required String ring,
  required (String, String) chain,
  required List<String> charms,
}) {
  final anchors = _anchorsFor(chain.$1);
  final instances = <Map<String, Object?>>[
    {'id': 'instance-base', 'productId': base.$1, 'colorId': base.$2},
    {'id': 'instance-connector', 'productId': _topRing, 'colorId': ring},
    {'id': 'instance-chain', 'productId': chain.$1, 'colorId': chain.$2},
  ];
  final attachments = <Map<String, Object?>>[
    _link('instance-base', 'lower-eye', 'instance-connector', 'inner'),
    _link('instance-connector', 'outer', 'instance-chain', 'top-end'),
  ];
  for (final (index, charm) in charms.indexed) {
    final n = index + 1;
    final ringId = 'instance-ring-$n';
    final charmId = 'instance-charm-$n';
    final resin = _resinCharms.contains(charm);
    instances.add({
      'id': ringId,
      'productId': resin ? _topRing : _charmRing,
      'colorId': ring,
    });
    instances.add({
      'id': charmId,
      'productId': charm,
      'colorId': _defaultColorFor(charm),
    });
    attachments.add(_link('instance-chain', anchors[index], ringId, 'inner'));
    attachments.add(_link(ringId, 'outer', charmId, 'top-bail'));
  }
  return {
    'designSchemaVersion': 3,
    'starterId': mockCatalogIdentity.starterId,
    'fixtureVersion': mockCatalogIdentity.fixtureVersion,
    'catalogId': mockCatalogIdentity.catalogId,
    'catalogVersion': mockCatalogIdentity.catalogVersion,
    'instances': instances,
    'attachments': attachments,
  };
}

List<String> _anchorsFor(String chainId) => switch (chainId) {
  'chain-02-plastic-oval' => [
    for (var i = 1; i <= 4; i++) ...[
      'link-${'$i'.padLeft(2, '0')}-left',
      'link-${'$i'.padLeft(2, '0')}-right',
    ],
  ],
  'chain-01-metal-extender-4link' => [
    for (var i = 1; i <= 4; i++) 'link-${'$i'.padLeft(2, '0')}',
  ],
  'chain-01-metal-extender-50mm' => [
    for (var i = 1; i <= 14; i++) 'link-${'$i'.padLeft(2, '0')}',
  ],
  _ => [for (var i = 1; i <= 19; i++) 'link-${'$i'.padLeft(2, '0')}'],
};

String _defaultColorFor(String charmId) => switch (charmId) {
  'charm-lichera-letter-k' => 'lichera-mystic-veil',
  'charm-lichera-letter-o' => 'lichera-dreamy-cloud',
  'charm-lichera-letter-f' => 'lichera-dark-galaxy',
  _ => 'silver',
};

Map<String, Object?> _link(
  String parent,
  String parentAnchor,
  String child,
  String childAnchor,
) => {
  'parentInstance': parent,
  'parentAnchor': parentAnchor,
  'childInstance': child,
  'childAnchor': childAnchor,
  'rotationOffset': [0, 0, 0, 1],
};

final mockDesigns = [
  _design(
    base: ('base-03-heart-carabiner', 'pink'),
    ring: 'silver',
    chain: ('chain-01-metal-extender-70mm', 'silver'),
    charms: [_starburst, _mini, _moon, _mini, _starburst],
  ),
  _design(
    base: ('base-01-star-ring', 'kuning'),
    ring: 'gold',
    chain: ('chain-01-metal-extender-50mm', 'gold'),
    charms: [_moon, _mini, _mini],
  ),
  _design(
    base: ('base-02-round-spring-ring', 'hitam'),
    ring: 'silver',
    chain: ('chain-02-plastic-oval', 'pink'),
    charms: [_starburst, _moon, _mini, _mini],
  ),
  _design(
    base: ('base-03-heart-carabiner', 'ungu'),
    ring: 'gold',
    chain: ('chain-01-metal-extender-50mm', 'silver'),
    charms: [_mini, _moon, _starburst, _mini, _moon, _mini],
  ),
  _design(
    base: ('base-04-lobster-clasp', 'silver'),
    ring: 'putih',
    chain: ('chain-02-plastic-oval', 'putih'),
    charms: [_moon, 'charm-lichera-letter-k', 'charm-lichera-letter-o'],
  ),
];

const _names = [
  'Pink hari Senin',
  'Bintang emas',
  'Tas kuliah',
  'Ungu malam',
  'Hitam putih',
];

/// Isi contoh untuk slot 1 sampai [count].
List<SavedSlotRecord> mockSavedSlots([int count = 3]) => [
  for (var i = 0; i < count; i++)
    SavedSlotRecord(
      slotId: i + 1,
      displayName: _names[i],
      lastSavedAt: DateTime.utc(2026, 12, 20 - i * 3, 9),
      revisionToken: 'contoh-${i + 1}',
      payload: mockDesigns[i],
    ),
];
