import '../../domain/entities/catalog_snapshot.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'mock_catalog_data.dart';
import 'mock_saved_designs_data.dart';

class MockCatalogRepository implements CatalogRepository {
  const MockCatalogRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  @override
  Future<CatalogSnapshot> loadCatalog() async {
    await Future<void>.delayed(latency);
    return CatalogSnapshot(
      identity: mockCatalogIdentity,
      products: mockProducts,
      starterDesign: mockStarterDesign,
      showcaseDesigns: mockDesigns,
    );
  }
}
