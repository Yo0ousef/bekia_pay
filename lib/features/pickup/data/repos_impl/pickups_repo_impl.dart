import 'package:bekia_pay/features/pickup/data/data_sources/pickups_remote_data_source.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';

class PickupsRepoImpl implements PickupsRepo {
  final PickupsRemoteDataSource _remoteDataSource;

  const PickupsRepoImpl(this._remoteDataSource);

  @override
  Future<PickupEntity> requestPickup() async {
    final model = await _remoteDataSource.requestPickup();
    return model.toEntity();
  }

  @override
  Future<PickupEntity?> getCurrentPickup() async {
    final model = await _remoteDataSource.getCurrentPickup();
    return model?.toEntity();
  }

  @override
  Future<List<PickupEntity>> getPickupHistory() async {
    final models = await _remoteDataSource.getPickupHistory();
    return models.map((model) => model.toEntity()).toList();
  }
}
