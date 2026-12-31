import 'package:bekia_pay/features/options/domain/entities/service_area_entity.dart';
import 'package:bekia_pay/features/options/domain/repos/service_areas_repo.dart';

class GetServiceAreasUseCase {
  final ServiceAreasRepo repository;

  const GetServiceAreasUseCase({required this.repository});

  Future<List<ServiceAreaEntity>> call() => repository.getServiceAreas();
}
