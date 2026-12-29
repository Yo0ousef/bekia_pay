part of 'pickup_cubit.dart';

@freezed
class PickupState with _$PickupState {
  const factory PickupState.idle() = _Idle;

  const factory PickupState.loading() = _Loading;

  const factory PickupState.success(PickupEntity pickup) = _Success;

  const factory PickupState.failure(
    PickupFailureReason reason,
    String message,
  ) = _Failure;
}
