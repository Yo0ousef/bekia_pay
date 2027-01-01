import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';

abstract interface class PickupsRepo {
  Future<PickupEntity> requestPickup();
  Future<PickupEntity?> getCurrentPickup();
  Future<List<PickupEntity>> getPickupHistory();
}
