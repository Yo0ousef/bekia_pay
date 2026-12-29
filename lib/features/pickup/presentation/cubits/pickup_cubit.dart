import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_current_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'pickup_cubit.freezed.dart';
part 'pickup_state.dart';

class PickupCubit extends Cubit<PickupState> {
  final RequestPickupUseCase requestPickupUseCase;
  final GetCurrentPickupUseCase getCurrentPickupUseCase;

  PickupCubit({
    required this.requestPickupUseCase,
    required this.getCurrentPickupUseCase,
  }) : super(const PickupState.idle());

  Future<void> loadCurrent({bool showLoading = true}) async {
    if (showLoading) emit(const PickupState.loading());
    try {
      final pickup = await getCurrentPickupUseCase();
      if (isClosed) return;
      emit(
        pickup == null ? const PickupState.idle() : PickupState.pending(pickup),
      );
    } catch (error) {
      if (!isClosed) {
        emit(
          PickupState.failure(
            PickupFailureReason.fromException(error),
            error.toString(),
          ),
        );
      }
    }
  }

  Future<void> requestPickup() async {
    if (state is _Loading) return;
    emit(const PickupState.loading());
    try {
      final pickup = await requestPickupUseCase();
      if (!isClosed) emit(PickupState.pending(pickup));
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
