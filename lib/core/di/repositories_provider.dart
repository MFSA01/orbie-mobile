// Satu-satunya file yang mengenal lib/data/mock/.
// Saat backend siap: ganti ketiga binding di bawah, lalu hapus lib/data/mock/.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_account_repository.dart';
import '../../data/mock/mock_catalog_repository.dart';
import '../../data/mock/mock_design_repository.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/repositories/design_repository.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => const MockCatalogRepository(),
);

final designRepositoryProvider = Provider<DesignRepository>(
  (ref) => MockDesignRepository(),
);

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => MockAccountRepository(),
);
