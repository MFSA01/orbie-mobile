import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/catalog_product.dart';
import '../../domain/entities/composition.dart';
import '../../domain/entities/validation_outcome.dart';
import '../../domain/services/catalog_context.dart';
import '../../domain/services/composition_rules.dart';
import 'catalog_state.dart';

class ComposerState {
  const ComposerState({
    required this.composition,
    required this.baseline,
    this.linkedSlotId,
    this.tab = ProductRole.chain,
    this.selectedInstanceId,
    this.selectedProductId,
    this.history = const [],
  });

  /// Racikan yang sudah di-commit. Harga dan slot hanya dihitung dari sini.
  final Composition composition;

  /// Versi terakhir yang aman: racikan awal atau isi slot yang tertaut.
  final Composition baseline;
  final int? linkedSlotId;
  final ProductRole tab;

  /// Bagian terpasang yang sedang diatur.
  final String? selectedInstanceId;

  /// Kartu katalog yang dipilih sementara dan belum mengubah racikan.
  final String? selectedProductId;
  final List<Composition> history;

  bool get isDirty => composition != baseline;
  bool get canUndo => history.isNotEmpty;
}

class ComposerNotifier extends Notifier<ComposerState> {
  static const _maxHistory = 50;

  CatalogContext get _catalog => ref.read(catalogContextProvider);

  @override
  ComposerState build() =>
      _fresh(ref.watch(catalogContextProvider).starter, null);

  ComposerState _fresh(Composition c, int? slotId) => ComposerState(
    composition: c,
    baseline: c,
    linkedSlotId: slotId,
    selectedInstanceId: InstanceIds.chain,
  );

  ComposerState _with({
    Composition? composition,
    ProductRole? tab,
    required String? instanceId,
    String? productId,
    List<Composition>? history,
  }) => ComposerState(
    composition: composition ?? state.composition,
    baseline: state.baseline,
    linkedSlotId: state.linkedSlotId,
    tab: tab ?? state.tab,
    selectedInstanceId: instanceId,
    selectedProductId: productId,
    history: history ?? state.history,
  );

  ProductRole _tabOf(String instanceId) {
    final productId = state.composition.instance(instanceId)?.productId;
    final role = _catalog.rules.product(productId)?.role;
    return switch (role) {
      ProductRole.connector || null => ProductRole.base,
      _ => role,
    };
  }

  void selectTab(ProductRole tab) {
    final instanceId = switch (tab) {
      ProductRole.charm =>
        state.composition.ringCharmLinks.lastOrNull?.childInstance,
      ProductRole.chain => InstanceIds.chain,
      _ => InstanceIds.base,
    };
    state = _with(tab: tab, instanceId: instanceId);
  }

  void selectInstance(String id) =>
      state = _with(tab: _tabOf(id), instanceId: id);

  /// Hanya seleksi sementara. Kartu yang sudah terpasang membuka pilihan warnanya.
  void selectCard(String productId) {
    final role = _catalog.rules.product(productId)?.role;
    final installed = switch (role) {
      ProductRole.base => state.composition.base,
      ProductRole.chain => state.composition.chain,
      _ => null,
    };
    if (installed?.productId == productId) {
      selectInstance(installed!.id);
    } else {
      state = _with(instanceId: state.selectedInstanceId, productId: productId);
    }
  }

  /// Menjalankan tombol aksi untuk kartu terpilih.
  RuleResult? commitSelected() {
    final id = state.selectedProductId;
    return id == null ? null : _apply(_place(id));
  }

  RuleResult _place(String productId) {
    final rules = _catalog.rules;
    return switch (rules.product(productId)?.role) {
      ProductRole.base => rules.swapBase(state.composition, productId),
      ProductRole.chain => rules.swapChain(state.composition, productId),
      _ => rules.addCharm(state.composition, productId),
    };
  }

  /// Dari Detail produk: pasang komponen beserta warnanya dalam satu langkah.
  RuleResult useProduct(String productId, String colorId) {
    if (_catalog.rules.product(productId)?.role == ProductRole.connector) {
      // Ring sambung selalu terpasang. Ring 6 mm mengikuti ring 10 mm otomatis
      // untuk charm, jadi kartu ini hanya mengubah warna ring 10 mm.
      if (productId == CatalogIds.topRing) {
        return changeColor(InstanceIds.connector, colorId);
      }
      return RuleResult.rejected(
        state.composition,
        const Rejection(
          RejectionReason.invalidChoice,
          ValidationOutcome.notRepresented,
        ),
      );
    }
    var result = _place(productId);
    if (result.isAccepted) {
      result = _catalog.rules.changeColor(
        result.composition,
        result.focusId!,
        colorId,
      );
    }
    final role = _catalog.rules.product(productId)?.role;
    if (!result.isAccepted && role != null) selectTab(role);
    return _apply(result);
  }

  RuleResult changeColor(String instanceId, String colorId) => _apply(
    _catalog.rules.changeColor(state.composition, instanceId, colorId),
  );

  RuleResult remove(String instanceId) {
    final result = _apply(_catalog.rules.remove(state.composition, instanceId));
    if (result.isAccepted) state = _with(instanceId: null);
    return result;
  }

  RuleResult _apply(RuleResult result) {
    if (!result.isAccepted) return result;
    final old = state.composition;
    final history = result.composition == old
        ? state.history
        : [...state.history, old];
    state = _with(
      composition: result.composition,
      instanceId: result.focusId,
      history: history.length > _maxHistory ? history.sublist(1) : history,
    );
    // Seleksi bisa berada di instance yang baru ada setelah commit.
    state = _with(tab: _tabOf(result.focusId!), instanceId: result.focusId);
    return result;
  }

  void undo() {
    if (!state.canUndo) return;
    final previous = state.history.last;
    final history = state.history.sublist(0, state.history.length - 1);
    final keep = previous.instance(state.selectedInstanceId)?.id;
    state = _with(composition: previous, instanceId: keep, history: history);
  }

  void startOver() {
    final starter = _catalog.starter;
    if (state.composition == starter) return;
    state = _with(
      composition: starter,
      tab: ProductRole.chain,
      instanceId: InstanceIds.chain,
      history: [...state.history, state.composition],
    );
  }

  /// Membuka desain tersimpan yang sudah lolos validasi.
  void open(Composition c, int slotId) => state = _fresh(c, slotId);

  /// Racikan baru dari awal, tanpa tautan slot.
  void reset() => state = _fresh(_catalog.starter, null);

  /// Menautkan racikan ke slot. Dipanggil hanya setelah penyimpanan berhasil.
  void link(int slotId, Composition saved) => _link(slotId, saved);

  /// Slot tertaut dihapus: racikan tetap ada, hanya tautannya yang lepas.
  void unlink() => _link(null, _catalog.starter);

  void _link(int? slotId, Composition baseline) => state = ComposerState(
    composition: state.composition,
    baseline: baseline,
    linkedSlotId: slotId,
    tab: state.tab,
    selectedInstanceId: state.selectedInstanceId,
    selectedProductId: state.selectedProductId,
    history: state.history,
  );
}

final composerProvider = NotifierProvider<ComposerNotifier, ComposerState>(
  ComposerNotifier.new,
);
