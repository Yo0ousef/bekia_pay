import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_pickup_history_use_case.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_history_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakePickupsRepo implements PickupsRepo {
  Object? errorToThrow;
  List<PickupEntity> historyToReturn = [];

  @override
  Future<PickupEntity> requestPickup() async => throw UnimplementedError();

  @override
  Future<PickupEntity?> getCurrentPickup() async => throw UnimplementedError();

  @override
  Future<List<PickupEntity>> getPickupHistory() async {
    if (errorToThrow != null) throw errorToThrow!;
    return historyToReturn;
  }
}

void main() {
  late FakePickupsRepo fakeRepo;
  late GetPickupHistoryUseCase useCase;
  late PickupHistoryCubit cubit;

  setUp(() {
    fakeRepo = FakePickupsRepo();
    useCase = GetPickupHistoryUseCase(repository: fakeRepo);
    cubit = PickupHistoryCubit(getPickupHistoryUseCase: useCase);
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state is idle', () {
    expect(cubit.state, const PickupHistoryState.idle());
  });

  test(
    'fetchHistory emits success with empty list when no history exists',
    () async {
      fakeRepo.historyToReturn = [];

      await cubit.fetchHistory();

      cubit.state.when(
        idle: () => fail('Should be success'),
        loading: () => fail('Should be success'),
        success: (history) => expect(history, isEmpty),
        failure: (_, _) => fail('Should be success'),
      );
    },
  );

  test(
    'fetchHistory emits success with history items when history exists',
    () async {
      fakeRepo.historyToReturn = [
        PickupEntity(
          id: 'p1',
          userId: 'u1',
          status: 'completed',
          requestedAt: DateTime(2026, 1, 1),
          completedAt: DateTime(2026, 1, 2),
          pointsAwarded: 50,
        ),
        PickupEntity(
          id: 'p2',
          userId: 'u1',
          status: 'cancelled',
          requestedAt: DateTime(2025, 12, 25),
        ),
      ];

      await cubit.fetchHistory();

      cubit.state.when(
        idle: () => fail('Should be success'),
        loading: () => fail('Should be success'),
        success: (history) {
          expect(history.length, equals(2));
          expect(history.first.status, equals('completed'));
          expect(history.first.pointsAwarded, equals(50));
          expect(history.last.status, equals('cancelled'));
          expect(history.last.pointsAwarded, isNull);
        },
        failure: (_, _) => fail('Should be success'),
      );
    },
  );

  test('fetchHistory maps errors to failure reason', () async {
    fakeRepo.errorToThrow = const PostgrestException(
      message: 'Invalid authorization token',
      code: '28000',
    );

    await cubit.fetchHistory();

    cubit.state.when(
      idle: () => fail('Should be failure'),
      loading: () => fail('Should be failure'),
      success: (_) => fail('Should be failure'),
      failure: (reason, _) =>
          expect(reason, equals(PickupFailureReason.sessionExpired)),
    );
  });
}
