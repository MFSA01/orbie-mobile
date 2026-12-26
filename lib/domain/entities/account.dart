/// Akun simulasi di perangkat. Tidak ada kata sandi di sini.
class Account {
  const Account({
    required this.id,
    required this.email,
    required this.name,
    required this.avatarProductId,
  });

  static const maxNameLength = 40;

  final String id;
  final String email;
  final String name;
  final String avatarProductId;
}

enum AccountFailure { emailTaken, emailUnknown }

class AccountException implements Exception {
  const AccountException(this.failure);

  final AccountFailure failure;
}
