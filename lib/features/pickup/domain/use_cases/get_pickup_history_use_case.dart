import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';

class GetPickupHistoryUseCase {
  final PickupsRepo repository;

  const GetPickupHistoryUseCase({required this.repository});

  Future<List<PickupEntity>> call() => repository.getPickupHistory();
}
