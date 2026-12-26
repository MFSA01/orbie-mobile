// Satu-satunya file yang mengenal lib/data/mock/.
// Katalog sudah dari backend; akun dan desain masih mock pada tahap ini.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_account_repository.dart';
import '../../data/mock/mock_design_repository.dart';
import '../../data/remote/remote_catalog_repository.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/repositories/design_repository.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  final repository = RemoteCatalogRepository();
  ref.onDispose(repository.close);
  return repository;
});

final designRepositoryProvider = Provider<DesignRepository>(
  (ref) => MockDesignRepository(sampleCount: 0),
);

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => MockAccountRepository(),
);
