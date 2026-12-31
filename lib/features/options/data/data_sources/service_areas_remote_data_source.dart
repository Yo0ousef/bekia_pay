import 'package:bekia_pay/core/services/database_service/database_client.dart';
import 'package:bekia_pay/features/options/data/models/service_area_model.dart';

abstract interface class ServiceAreasRemoteDataSource {
  Future<List<ServiceAreaModel>> getServiceAreas();
}

class ServiceAreasRemoteDataSourceImpl implements ServiceAreasRemoteDataSource {
  final DatabaseClient databaseClient;

  const ServiceAreasRemoteDataSourceImpl({required this.databaseClient});

  @override
  Future<List<ServiceAreaModel>> getServiceAreas() async {
    final rows = await databaseClient.getData(
      table: 'service_areas',
      queryParams: {'is_active': true},
      orderBy: 'governorate',
      ascending: true,
    );
    return rows.map(ServiceAreaModel.fromJson).toList();
  }
}
