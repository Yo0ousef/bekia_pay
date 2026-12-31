import 'package:bekia_pay/core/services/database_service/database_client.dart';
import 'package:bekia_pay/features/options/data/data_sources/service_areas_remote_data_source.dart';
import 'package:bekia_pay/features/options/data/repos_impl/service_areas_repo_impl.dart';

import 'package:flutter_test/flutter_test.dart';

class FakeDatabaseClient implements DatabaseClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<List<Map<String, dynamic>>> getData({
    required String table,
    String selectQuery = '*',
    Map<String, dynamic>? queryParams,
    String? orderBy,
    bool ascending = true,
    int? limit,
  }) async {
    if (table == 'service_areas') {
      return [
        {
          'id': 'sa_1',
          'governorate': 'Cairo',
          'area': 'Maadi',
          'is_active': true,
        },
        {
          'id': 'sa_2',
          'governorate': 'Cairo',
          'area': 'Zamalek',
          'is_active': true,
        },
        {
          'id': 'sa_3',
          'governorate': 'Giza',
          'area': 'Dokki',
          'is_active': true,
        },
      ];
    }
    return [];
  }
}

void main() {
  late FakeDatabaseClient fakeDb;
  late ServiceAreasRemoteDataSourceImpl dataSource;
  late ServiceAreasRepoImpl repo;

  setUp(() {
    fakeDb = FakeDatabaseClient();
    dataSource = ServiceAreasRemoteDataSourceImpl(databaseClient: fakeDb);
    repo = ServiceAreasRepoImpl(dataSource);
  });

  test('getServiceAreas returns list of active service areas', () async {
    final areas = await repo.getServiceAreas();
    expect(areas.length, equals(3));
    expect(areas.first.governorate, equals('Cairo'));
    expect(areas.first.area, equals('Maadi'));
  });
}
