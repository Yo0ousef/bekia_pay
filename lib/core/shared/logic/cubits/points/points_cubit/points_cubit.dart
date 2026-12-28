import 'package:bekia_pay/core/shared/data/repos/points_repo.dart';
import 'package:bekia_pay/core/shared/logic/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'points_cubit.freezed.dart';
part 'points_state.dart';

class PointsCubit extends Cubit<PointsState> {
  final PointsRepo _repo;
  int _requestId = 0;

  PointsCubit(this._repo) : super(const PointsState.loading()) {
    getPoints();
  }

  void reset() {
    _requestId++;
    emit(const PointsState.loading());
  }

  void clearPoints() {
    _requestId++;
    emit(const PointsState.loading());
  }

  Future<void> getPoints() async {
    final requestId = ++_requestId;
    if (state is! _Loading) {
      emit(const PointsState.loading());
    }
    final result = await _repo.getPoints();
    if (isClosed || requestId != _requestId) return;
    result.when(
      success: (points) {
        emit(PointsState.success(points));
      },
      failure: (message) {
        emit(PointsState.failure(message));
      },
    );
  }
}
