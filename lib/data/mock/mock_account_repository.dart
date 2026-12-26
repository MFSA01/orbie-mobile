import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import 'mock_account_data.dart';

/// Akun simulasi di memori. Kata sandi diterima tetapi tidak dipakai atau disimpan.
class MockAccountRepository implements AccountRepository {
  MockAccountRepository({
    bool loggedIn = false,
    this.latency = const Duration(milliseconds: 150),
  }) : _current = loggedIn ? mockAccount.id : null;

  final Duration latency;
  final Map<String, Account> _accounts = {mockAccount.id: mockAccount};
  String? _current;
  int _next = 1;

  Account? _byEmail(String email) =>
      _accounts.values.where((a) => a.email == email).firstOrNull;

  @override
  Future<Account?> currentAccount() async => _accounts[_current];

  @override
  Future<Account> logIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    final account = _byEmail(email);
    if (account == null) {
      throw const AccountException(AccountFailure.emailUnknown);
    }
    _current = account.id;
    return account;
  }

  @override
  Future<Account> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    if (_byEmail(email) != null) {
      throw const AccountException(AccountFailure.emailTaken);
    }
    final account = Account(
      id: 'akun-${_next++}',
      email: email,
      name: name,
      avatarProductId: mockDefaultAvatar,
    );
    _accounts[account.id] = account;
    _current = account.id;
    return account;
  }

  @override
  Future<Account> updateProfile({
    required String accountId,
    required String name,
    required String avatarProductId,
  }) async {
    await Future<void>.delayed(latency);
    final old = _accounts[accountId]!;
    return _accounts[accountId] = Account(
      id: old.id,
      email: old.email,
      name: name,
      avatarProductId: avatarProductId,
    );
  }

  @override
  Future<void> logOut() async {
    await Future<void>.delayed(latency);
    _current = null;
  }

  @override
  Future<void> deleteAccount(String accountId) async {
    await Future<void>.delayed(latency);
    _accounts.remove(accountId);
    if (_current == accountId) _current = null;
  }
}
