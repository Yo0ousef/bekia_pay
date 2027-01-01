import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_current_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakePickupsRepo implements PickupsRepo {
  Object? errorToThrow;
  PickupEntity? pickupToReturn;
  PickupEntity? currentPickupToReturn;

  @override
  Future<PickupEntity> requestPickup() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return pickupToReturn ??
        const PickupEntity(
          id: 'pick_123',
          userId: 'usr_456',
          status: 'pending',
        );
  }

  @override
  Future<PickupEntity?> getCurrentPickup() async {
    if (errorToThrow != null) throw errorToThrow!;
    return currentPickupToReturn;
  }

  @override
  Future<List<PickupEntity>> getPickupHistory() {
    // TODO: implement getPickupHistory
    throw UnimplementedError();
  }
}

void main() {
  late FakePickupsRepo fakeRepo;
  late RequestPickupUseCase useCase;
  late GetCurrentPickupUseCase getCurrentPickupUseCase;
  late PickupCubit cubit;

  setUp(() {
    fakeRepo = FakePickupsRepo();
    useCase = RequestPickupUseCase(repository: fakeRepo);
    getCurrentPickupUseCase = GetCurrentPickupUseCase(repository: fakeRepo);
    cubit = PickupCubit(
      requestPickupUseCase: useCase,
      getCurrentPickupUseCase: getCurrentPickupUseCase,
    );
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state is idle', () {
    cubit.state.when(
      idle: () => expect(true, isTrue),
      loading: () => fail('Should be idle'),
      pending: (_) => fail('Should be idle'),
      failure: (_, _) => fail('Should be idle'),
    );
  });

  test('requestPickup emits pending on valid return', () async {
    await cubit.requestPickup();
    cubit.state.when(
      idle: () => fail('Should be pending'),
      loading: () => fail('Should be pending'),
      pending: (pickup) {
        expect(pickup.id, equals('pick_123'));
        expect(pickup.status, equals('pending'));
      },
      failure: (_, _) => fail('Should be pending'),
    );
  });

  test('loadCurrent emits pending when a current pickup exists', () async {
    fakeRepo.currentPickupToReturn = const PickupEntity(
      id: 'pickup_current',
      userId: 'usr_456',
      status: 'pending',
    );

    await cubit.loadCurrent();

    cubit.state.when(
      idle: () => fail('Should be pending'),
      loading: () => fail('Should be pending'),
      pending: (pickup) => expect(pickup.id, equals('pickup_current')),
      failure: (_, _) => fail('Should be pending'),
    );
  });

  test('loadCurrent emits idle when no current pickup exists', () async {
    await cubit.loadCurrent();

    expect(cubit.state, const PickupState.idle());
  });

  test('loadCurrent maps read failures to pickup failures', () async {
    fakeRepo.errorToThrow = const PostgrestException(
      message: 'Invalid authorization token',
      code: '28000',
    );

    await cubit.loadCurrent();

    cubit.state.when(
      idle: () => fail('Should be failure'),
      loading: () => fail('Should be failure'),
      pending: (_) => fail('Should be failure'),
      failure: (reason, _) =>
          expect(reason, equals(PickupFailureReason.sessionExpired)),
    );
  });

  group('PickupFailureReason exception mapping', () {
    test('maps 23514 Free pickup used to freeAllowanceUsed', () async {
      fakeRepo.errorToThrow = const PostgrestException(
        message: 'Free pickup used for this month',
        code: '23514',
      );
      await cubit.requestPickup();

      cubit.state.when(
        idle: () => fail('Should be failure'),
        loading: () => fail('Should be failure'),
        pending: (_) => fail('Should be failure'),
        failure: (reason, _) =>
            expect(reason, equals(PickupFailureReason.freeAllowanceUsed)),
      );
    });

    test('maps 23514 Weekly allowance used to allowanceUsed', () async {
      fakeRepo.errorToThrow = const PostgrestException(
        message: 'Weekly allowance used for this week',
        code: '23514',
      );
      await cubit.requestPickup();

      cubit.state.when(
        idle: () => fail('Should be failure'),
        loading: () => fail('Should be failure'),
        pending: (_) => fail('Should be failure'),
        failure: (reason, _) =>
            expect(reason, equals(PickupFailureReason.allowanceUsed)),
      );
    });

    test('maps 22023 No active subscription to noActiveSubscription', () async {
      fakeRepo.errorToThrow = const PostgrestException(
        message: 'No active subscription found for user',
        code: '22023',
      );
      await cubit.requestPickup();

      cubit.state.when(
        idle: () => fail('Should be failure'),
        loading: () => fail('Should be failure'),
        pending: (_) => fail('Should be failure'),
        failure: (reason, _) =>
            expect(reason, equals(PickupFailureReason.noActiveSubscription)),
      );
    });

    test('maps 22023 Add your delivery address to addressMissing', () async {
      fakeRepo.errorToThrow = const PostgrestException(
        message: 'Add your delivery address first',
        code: '22023',
      );
      await cubit.requestPickup();

      cubit.state.when(
        idle: () => fail('Should be failure'),
        loading: () => fail('Should be failure'),
        pending: (_) => fail('Should be failure'),
        failure: (reason, _) =>
            expect(reason, equals(PickupFailureReason.addressMissing)),
      );
    });

    test('maps 22023 weekly allowance to planMisconfigured', () async {
      fakeRepo.errorToThrow = const PostgrestException(
        message: 'Missing weekly allowance on plan',
        code: '22023',
      );
      await cubit.requestPickup();

      cubit.state.when(
        idle: () => fail('Should be failure'),
        loading: () => fail('Should be failure'),
        pending: (_) => fail('Should be failure'),
        failure: (reason, _) =>
            expect(reason, equals(PickupFailureReason.planMisconfigured)),
      );
    });

    test('maps 28000 to sessionExpired', () async {
      fakeRepo.errorToThrow = const PostgrestException(
        message: 'Invalid authorization token',
        code: '28000',
      );
      await cubit.requestPickup();

      cubit.state.when(
        idle: () => fail('Should be failure'),
        loading: () => fail('Should be failure'),
        pending: (_) => fail('Should be failure'),
        failure: (reason, _) =>
            expect(reason, equals(PickupFailureReason.sessionExpired)),
      );
    });

    test('maps 23505 to alreadyPending', () async {
      fakeRepo.errorToThrow = const PostgrestException(
        message: 'Unique key violation',
        code: '23505',
      );
      await cubit.requestPickup();

      cubit.state.when(
        idle: () => fail('Should be failure'),
        loading: () => fail('Should be failure'),
        pending: (_) => fail('Should be failure'),
        failure: (reason, _) =>
            expect(reason, equals(PickupFailureReason.alreadyPending)),
      );
    });
  });
}
