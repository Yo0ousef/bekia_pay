import 'package:bekia_pay/features/options/data/data_sources/service_areas_remote_data_source.dart';
import 'package:bekia_pay/features/options/domain/entities/service_area_entity.dart';
import 'package:bekia_pay/features/options/domain/repos/service_areas_repo.dart';

class ServiceAreasRepoImpl implements ServiceAreasRepo {
  final ServiceAreasRemoteDataSource _remoteDataSource;

  const ServiceAreasRepoImpl(this._remoteDataSource);

  @override
  Future<List<ServiceAreaEntity>> getServiceAreas() async {
    final models = await _remoteDataSource.getServiceAreas();
    return models.map((model) => model.toEntity()).toList();
  }
}
