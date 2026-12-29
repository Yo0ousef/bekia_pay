import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'pickup_cubit.freezed.dart';
part 'pickup_state.dart';

class PickupCubit extends Cubit<PickupState> {
  final RequestPickupUseCase requestPickupUseCase;

  PickupCubit({required this.requestPickupUseCase})
    : super(const PickupState.idle());

  Future<void> requestPickup() async {
    if (state is _Loading) return;
    emit(const PickupState.loading());
    try {
      final pickup = await requestPickupUseCase();
      if (!isClosed) emit(PickupState.success(pickup));
    } catch (error) {
      if (!isClosed) {
        final reason = PickupFailureReason.fromException(error);
        emit(PickupState.failure(reason, error.toString()));
      }
    }
  }

  void reset() {
    if (!isClosed) emit(const PickupState.idle());
  }
}
