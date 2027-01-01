part of 'pickup_history_cubit.dart';

@freezed
class PickupHistoryState with _$PickupHistoryState {
  const factory PickupHistoryState.idle() = _Idle;

  const factory PickupHistoryState.loading() = _Loading;

  const factory PickupHistoryState.success(List<PickupEntity> history) =
      _Success;

  const factory PickupHistoryState.failure(
    PickupFailureReason reason,
    String message,
  ) = _Failure;
}
