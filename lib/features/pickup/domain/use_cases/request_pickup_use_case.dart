import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';

class RequestPickupUseCase {
  final PickupsRepo repository;

  const RequestPickupUseCase({required this.repository});

  Future<PickupEntity> call() => repository.requestPickup();
}
