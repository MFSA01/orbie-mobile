import '../../domain/entities/saved_design.dart';
import 'mock_catalog_data.dart';

const _starburst = 'charm-01-double-starburst';
const _moon = 'charm-02-crescent-moon-star';
const _mini = 'charm-03-mini-star';

final mockDesigns = [
  mockDesign(
    base: ('base-03-heart-carabiner', 'pink'),
    ring: 'putih',
    chain: ('chain-01-metal-extender-70mm', 'silver'),
    charms: [_starburst, _mini, _moon, _mini, _starburst],
  ),
  mockDesign(
    base: ('base-01-star-ring', 'kuning'),
    ring: 'emas',
    chain: ('chain-01-metal-extender-50mm', 'gold'),
    charms: [_moon, _mini, _mini],
  ),
  mockDesign(
    base: ('base-02-round-spring-ring', 'hitam'),
    ring: 'abu-abu',
    chain: ('chain-02-plastic-oval', 'pink'),
    charms: [_starburst, _moon, _mini, _mini],
  ),
  mockDesign(
    base: ('base-03-heart-carabiner', 'ungu'),
    ring: 'biru',
    chain: ('chain-01-metal-extender-50mm', 'silver'),
    charms: [_mini, _moon, _starburst, _mini, _moon, _mini],
  ),
  mockDesign(
    base: ('base-01-star-ring', 'hitam'),
    ring: 'merah',
    chain: ('chain-02-plastic-oval', 'putih'),
    charms: [_moon, _starburst],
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
