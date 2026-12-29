import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakePickupsRepo implements PickupsRepo {
  Object? errorToThrow;
  PickupEntity? pickupToReturn;

  @override
  Future<PickupEntity> requestPickup() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return pickupToReturn ??
        const PickupEntity(id: 'pick_123', userId: 'usr_456', status: 'pending');
  }
}

void main() {
  late FakePickupsRepo fakeRepo;
  late RequestPickupUseCase useCase;
  late PickupCubit cubit;

  setUp(() {
    fakeRepo = FakePickupsRepo();
    useCase = RequestPickupUseCase(repository: fakeRepo);
    cubit = PickupCubit(requestPickupUseCase: useCase);
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state is idle', () {
    cubit.state.when(
      idle: () => expect(true, isTrue),
      loading: () => fail('Should be idle'),
      success: (_) => fail('Should be idle'),
      failure: (_, __) => fail('Should be idle'),
    );
  });

  test('requestPickup emits success on valid return', () async {
    await cubit.requestPickup();
    cubit.state.when(
      idle: () => fail('Should be success'),
      loading: () => fail('Should be success'),
      success: (pickup) {
        expect(pickup.id, equals('pick_123'));
        expect(pickup.status, equals('pending'));
      },
      failure: (_, __) => fail('Should be success'),
    );
  });

  group('PickupFailureReason exception mapping', () {
    test('maps 23514 to allowanceUsed', () async {
      fakeRepo.errorToThrow = const PostgrestException(
        message: 'Check constraint violation',
        code: '23514',
      );
      await cubit.requestPickup();

      cubit.state.when(
        idle: () => fail('Should be failure'),
        loading: () => fail('Should be failure'),
        success: (_) => fail('Should be failure'),
        failure: (reason, _) => expect(reason, equals(PickupFailureReason.allowanceUsed)),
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
        success: (_) => fail('Should be failure'),
        failure: (reason, _) => expect(reason, equals(PickupFailureReason.noActiveSubscription)),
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
        success: (_) => fail('Should be failure'),
        failure: (reason, _) => expect(reason, equals(PickupFailureReason.addressMissing)),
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
        success: (_) => fail('Should be failure'),
        failure: (reason, _) => expect(reason, equals(PickupFailureReason.planMisconfigured)),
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
        success: (_) => fail('Should be failure'),
        failure: (reason, _) => expect(reason, equals(PickupFailureReason.sessionExpired)),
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
        success: (_) => fail('Should be failure'),
        failure: (reason, _) => expect(reason, equals(PickupFailureReason.alreadyPending)),
      );
    });
  });
}
