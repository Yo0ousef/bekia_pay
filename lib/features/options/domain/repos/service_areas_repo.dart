import 'package:bekia_pay/features/options/domain/entities/service_area_entity.dart';

abstract interface class ServiceAreasRepo {
  Future<List<ServiceAreaEntity>> getServiceAreas();
}
