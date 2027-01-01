import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_pickup_history_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'pickup_history_cubit.freezed.dart';
part 'pickup_history_state.dart';

class PickupHistoryCubit extends Cubit<PickupHistoryState> {
  final GetPickupHistoryUseCase getPickupHistoryUseCase;

  PickupHistoryCubit({required this.getPickupHistoryUseCase})
    : super(const PickupHistoryState.idle());

  Future<void> fetchHistory({bool showLoading = true}) async {
    if (showLoading && state is! _Loading) {
      emit(const PickupHistoryState.loading());
    }
    try {
      final history = await getPickupHistoryUseCase();
      if (!isClosed) emit(PickupHistoryState.success(history));
    } catch (error) {
      if (!isClosed) {
        final reason = PickupFailureReason.fromException(error);
        emit(PickupHistoryState.failure(reason, error.toString()));
      }
    }
  }
}
