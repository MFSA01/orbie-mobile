import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/repositories_provider.dart';
import '../../domain/entities/account.dart';
import 'server_guard.dart';

class SessionNotifier extends AsyncNotifier<Account?> {
  @override
  Future<Account?> build() =>
      ref.watch(accountRepositoryProvider).currentAccount();

  Future<void> _requireServer() =>
      ref.read(serverGuardProvider).requireAvailable();

  Future<void> logIn({required String email, required String password}) async {
    await _requireServer();
    final repo = ref.read(accountRepositoryProvider);
    state = AsyncData(await repo.logIn(email: email, password: password));
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _requireServer();
    final repo = ref.read(accountRepositoryProvider);
    state = AsyncData(
      await repo.signUp(name: name, email: email, password: password),
    );
  }

  Future<void> updateProfile({
    required String name,
    required String avatarProductId,
  }) async {
    await _requireServer();
    state = AsyncData(
      await ref
          .read(accountRepositoryProvider)
          .updateProfile(
            accountId: state.value!.id,
            name: name,
            avatarProductId: avatarProductId,
          ),
    );
  }

  /// Desain dan racikan milik perangkat, jadi tetap ada setelah keluar.
  Future<void> logOut() async {
    await ref.read(accountRepositoryProvider).logOut();
    state = const AsyncData(null);
  }

  /// Hanya menghapus nama, email, dan gambar profil.
  Future<void> deleteAccount() async {
    await _requireServer();
    await ref.read(accountRepositoryProvider).deleteAccount(state.value!.id);
    state = const AsyncData(null);
  }
}

final sessionProvider = AsyncNotifierProvider<SessionNotifier, Account?>(
  SessionNotifier.new,
);
