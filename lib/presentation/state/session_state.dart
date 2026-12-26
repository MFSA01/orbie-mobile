import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/repositories_provider.dart';
import '../../domain/entities/account.dart';

class SessionNotifier extends AsyncNotifier<Account?> {
  @override
  Future<Account?> build() =>
      ref.watch(accountRepositoryProvider).currentAccount();

  Future<void> logIn({required String email, required String password}) async {
    final repo = ref.read(accountRepositoryProvider);
    state = AsyncData(await repo.logIn(email: email, password: password));
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final repo = ref.read(accountRepositoryProvider);
    state = AsyncData(
      await repo.signUp(name: name, email: email, password: password),
    );
  }

  Future<void> updateProfile({
    required String name,
    required String avatarProductId,
  }) async {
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
    await ref.read(accountRepositoryProvider).deleteAccount(state.value!.id);
    state = const AsyncData(null);
  }
}

final sessionProvider = AsyncNotifierProvider<SessionNotifier, Account?>(
  SessionNotifier.new,
);
