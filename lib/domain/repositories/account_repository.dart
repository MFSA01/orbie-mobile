import '../entities/account.dart';

abstract class AccountRepository {
  Future<Account?> currentAccount();

  /// Melempar [AccountException] bila email belum terdaftar.
  Future<Account> logIn({required String email, required String password});

  /// Melempar [AccountException] bila email sudah terdaftar.
  Future<Account> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Account> updateProfile({
    required String accountId,
    required String name,
    required String avatarProductId,
  });

  Future<void> logOut();

  Future<void> deleteAccount(String accountId);
}
