import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';

class GetCurrentPickupUseCase {
  final PickupsRepo repository;

  const GetCurrentPickupUseCase({required this.repository});

  Future<PickupEntity?> call() => repository.getCurrentPickup();
}
