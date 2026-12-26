import '../../domain/entities/catalog_product.dart';
import '../../domain/entities/catalog_snapshot.dart';

const mockCatalogIdentity = CatalogIdentity(
  starterId: 'bag-charm-real-asset-starter',
  fixtureVersion: '2.0.0',
  catalogId: 'real-assets-v1',
  catalogVersion: '1.0.0',
);

ColorVariant _color(String id, String label, String labelEn, int rgb) =>
    ColorVariant(
      id: id,
      label: LocalizedText(label, labelEn),
      argb: 0xFF000000 | rgb,
    );

final _hitam = _color('hitam', 'Hitam', 'Black', 0x1E1F24);
final _putih = _color('putih', 'Putih', 'White', 0xF4F5F7);
final _merah = _color('merah', 'Merah', 'Red', 0xD92B3A);
final _pink = _color('pink', 'Pink', 'Pink', 0xF48FB1);
final _kuning = _color('kuning', 'Kuning', 'Yellow', 0xF7C948);
final _hijau = _color('hijau', 'Hijau', 'Green', 0x34A853);
final _emas = _color('emas', 'Emas', 'Gold', 0xD4AF37);
final _lima = [_hitam, _putih, _merah, _pink, _kuning];
final _logam = [
  _color('silver', 'Silver', 'Silver', 0xD8DDE6),
  _color('gold', 'Gold', 'Gold', 0xD4AF37),
  _color('rose-gold', 'Rose Gold', 'Rose Gold', 0xD99B8C),
];
final _perak = [_color('silver', 'Silver', 'Silver', 0xDCE1EA)];

const _zinc = LocalizedText('Zinc alloy', 'Zinc alloy');
const _besi = LocalizedText('Besi', 'Iron');
const _besiZinc = LocalizedText('Besi / zinc alloy', 'Iron / zinc alloy');

final List<CatalogProduct> mockProducts = [
  CatalogProduct(
    id: 'base-01-star-ring',
    role: ProductRole.base,
    name: const LocalizedText('Base Ring Bintang', 'Star Ring Base'),
    price: 1500,
    material: _zinc,
    size: const LocalizedText(
      '35 × 30 mm, tebal 3 mm',
      '35 × 30 mm, 3 mm thick',
    ),
    defaultColorId: 'hitam',
    allowedColors: _lima,
  ),
  CatalogProduct(
    id: 'base-02-round-spring-ring',
    role: ProductRole.base,
    name: const LocalizedText('Base Ring Kait Bulat', 'Round Spring Ring Base'),
    price: 1300,
    material: _zinc,
    size: const LocalizedText(
      'Ø luar 23,5 mm, Ø dalam 16,5 mm, tebal 3 mm',
      'Outer Ø 23.5 mm, inner Ø 16.5 mm, 3 mm thick',
    ),
    defaultColorId: 'hitam',
    allowedColors: [..._lima, _hijau, _emas],
  ),
  CatalogProduct(
    id: 'base-03-heart-carabiner',
    role: ProductRole.base,
    name: const LocalizedText('Base Carabiner Hati', 'Heart Carabiner Base'),
    price: 2500,
    material: _zinc,
    size: const LocalizedText(
      '41 × 44 mm, tebal kawat 4,6 mm, ±5 g',
      '41 × 44 mm, 4.6 mm wire, ±5 g',
    ),
    defaultColorId: 'hitam',
    allowedColors: [
      ..._lima,
      _hijau,
      _emas,
      _color('ungu', 'Ungu', 'Purple', 0x8E63CE),
      _color('birel', 'Birel', 'Electric Blue', 0x1E56F0),
      _color('coklat', 'Coklat', 'Brown', 0x7B4B2A),
    ],
  ),
  CatalogProduct(
    id: 'connector-01-jump-ring',
    role: ProductRole.connector,
    name: const LocalizedText('Ring Sambung 8 mm', 'Jump Ring 8 mm'),
    price: 70,
    material: _besi,
    size: const LocalizedText(
      'Ø luar 8 mm, Ø dalam ±5,6 mm, tebal 1,2 mm',
      'Outer Ø 8 mm, inner Ø ±5.6 mm, 1.2 mm thick',
    ),
    defaultColorId: 'abu-abu',
    allowedColors: [
      _color('abu-abu', 'Abu-abu', 'Gunmetal Grey', 0x7C828D),
      _emas,
      _merah,
      _color('biru', 'Biru', 'Blue', 0x2B7DE9),
      _pink,
      _hijau,
      _color('oren', 'Oren', 'Orange', 0xF27D26),
      _putih,
    ],
  ),
  CatalogProduct(
    id: 'chain-01-metal-extender-50mm',
    role: ProductRole.chain,
    name: const LocalizedText('Rantai Besi 50 mm', 'Metal Chain 50 mm'),
    price: 350,
    material: _besi,
    size: const LocalizedText(
      'Panjang 50 mm, mata rantai 5,5 × 3,5 mm',
      '50 mm long, 5.5 × 3.5 mm links',
    ),
    defaultColorId: 'silver',
    allowedColors: _logam,
    slotCount: 6,
  ),
  CatalogProduct(
    id: 'chain-01-metal-extender-70mm',
    role: ProductRole.chain,
    name: const LocalizedText('Rantai Besi 70 mm', 'Metal Chain 70 mm'),
    price: 350,
    material: _besi,
    size: const LocalizedText(
      'Panjang 70 mm, mata rantai 5,5 × 3,5 mm',
      '70 mm long, 5.5 × 3.5 mm links',
    ),
    defaultColorId: 'silver',
    allowedColors: _logam,
    slotCount: 8,
  ),
  CatalogProduct(
    id: 'chain-02-plastic-oval',
    role: ProductRole.chain,
    name: const LocalizedText('Rantai Oval Plastik', 'Plastic Oval Chain'),
    price: 450,
    material: const LocalizedText('Plastik ABS', 'ABS plastic'),
    size: const LocalizedText(
      'Panjang 25 mm, lebar link 7 mm, tebal 1,5 mm',
      '25 mm long, 7 mm wide links, 1.5 mm thick',
    ),
    defaultColorId: 'putih',
    allowedColors: [
      _color('hitam', 'Hitam', 'Black', 0x22242A),
      _color('putih', 'Putih', 'White', 0xF5F6FA),
      _color('merah', 'Merah', 'Red', 0xE03140),
      _color('pink', 'Pink', 'Pink', 0xFF8EC7),
      _color('kuning', 'Kuning', 'Yellow', 0xFFD24C),
    ],
    slotCount: 4,
  ),
  CatalogProduct(
    id: 'charm-01-double-starburst',
    role: ProductRole.charm,
    name: const LocalizedText(
      'Charm Bintang Kilau Ganda',
      'Double Starburst Charm',
    ),
    price: 900,
    material: _besiZinc,
    size: const LocalizedText('35 × 12 mm', '35 × 12 mm'),
    defaultColorId: 'silver',
    allowedColors: _perak,
    featured: true,
  ),
  CatalogProduct(
    id: 'charm-02-crescent-moon-star',
    role: ProductRole.charm,
    name: const LocalizedText(
      'Charm Bulan Sabit & Bintang',
      'Crescent Moon & Star Charm',
    ),
    price: 600,
    material: _besiZinc,
    size: const LocalizedText('20 × 16 mm', '20 × 16 mm'),
    defaultColorId: 'silver',
    allowedColors: _perak,
    featured: true,
  ),
  CatalogProduct(
    id: 'charm-03-mini-star',
    role: ProductRole.charm,
    name: const LocalizedText('Charm Bintang Mini', 'Mini Star Charm'),
    price: 400,
    material: _besiZinc,
    size: const LocalizedText('12 × 9 mm', '12 × 9 mm'),
    defaultColorId: 'silver',
    allowedColors: _perak,
    featured: true,
  ),
];

/// Menyusun payload v3 untuk data contoh.
Map<String, Object?> mockDesign({
  required (String, String) base,
  required String ring,
  required (String, String) chain,
  List<String> charms = const [],
}) => {
  'designSchemaVersion': 3,
  'starterId': mockCatalogIdentity.starterId,
  'fixtureVersion': mockCatalogIdentity.fixtureVersion,
  'catalogId': mockCatalogIdentity.catalogId,
  'catalogVersion': mockCatalogIdentity.catalogVersion,
  'instances': [
    {'id': 'instance-base', 'productId': base.$1, 'colorId': base.$2},
    {
      'id': 'instance-connector',
      'productId': 'connector-01-jump-ring',
      'colorId': ring,
    },
    {'id': 'instance-chain', 'productId': chain.$1, 'colorId': chain.$2},
    for (final (i, c) in charms.indexed)
      {'id': 'instance-charm-${i + 1}', 'productId': c, 'colorId': 'silver'},
  ],
  'attachments': [
    _link('instance-base', 'lower-eye', 'instance-connector', 'inner'),
    _link('instance-connector', 'outer', 'instance-chain', 'top-end'),
    for (var i = 1; i <= charms.length; i++)
      _link('instance-chain', 'link-0$i', 'instance-charm-$i', 'top-bail'),
  ],
};

Map<String, Object?> _link(String p, String pa, String c, String ca) => {
  'parentInstance': p,
  'parentAnchor': pa,
  'childInstance': c,
  'childAnchor': ca,
  'rotationOffset': [0, 0, 0, 1],
};

final mockStarterDesign = mockDesign(
  base: ('base-03-heart-carabiner', 'hitam'),
  ring: 'abu-abu',
  chain: ('chain-01-metal-extender-70mm', 'silver'),
);
