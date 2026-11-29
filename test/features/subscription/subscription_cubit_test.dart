import 'dart:async';
import 'dart:io';

import 'package:bekia_pay/core/services/payment_service/payment_service.dart';
import 'package:bekia_pay/features/subscription/domain/entities/subscription_plan_entity.dart';
import 'package:bekia_pay/features/subscription/domain/repos/subscription_repo.dart';
import 'package:bekia_pay/features/subscription/domain/use_cases/cancel_subscription_request_use_case.dart';
import 'package:bekia_pay/features/subscription/domain/use_cases/get_subscription_plans_use_case.dart';
import 'package:bekia_pay/features/subscription/domain/use_cases/subscribe_to_plan_use_case.dart';
import 'package:bekia_pay/features/subscription/presentation/cubits/subscription_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPaymentService extends Mock implements PaymentService {}

class MockSubscriptionRepo extends Mock implements SubscriptionRepo {}

class MockGetSubscriptionPlansUseCase extends Mock
    implements GetSubscriptionPlansUseCase {}

class MockCancelSubscriptionRequestUseCase extends Mock
    implements CancelSubscriptionRequestUseCase {}

class FakePaymentRequest extends Fake implements PaymentRequest {}

void main() {
  late MockPaymentService paymentService;
  late MockSubscriptionRepo repository;
  late MockGetSubscriptionPlansUseCase getPlansUseCase;
  late MockCancelSubscriptionRequestUseCase cancelUseCase;
  late Completer<PaymentResult> pendingPayment;

  setUpAll(() => registerFallbackValue(FakePaymentRequest()));

  setUp(() {
    paymentService = MockPaymentService();
    repository = MockSubscriptionRepo();
    getPlansUseCase = MockGetSubscriptionPlansUseCase();
    cancelUseCase = MockCancelSubscriptionRequestUseCase();
    when(() => getPlansUseCase()).thenAnswer((_) async => <SubscriptionPlanEntity>[]);
    when(() => repository.getCurrentSubscription()).thenAnswer((_) async => null);
  });

  SubscriptionCubit buildCubit() => SubscriptionCubit(
    getPlansUseCase: getPlansUseCase,
    subscribeToPlanUseCase: SubscribeToPlanUseCase(paymentService),
    subscriptionRepository: repository,
    cancelSubscriptionRequestUseCase: cancelUseCase,
  );

  blocTest<SubscriptionCubit, SubscriptionState>(
    'cancels a subscription request once and reloads plans',
    build: () {
      when(() => cancelUseCase()).thenAnswer((_) async {});
      return buildCubit();
    },
    act: (cubit) => cubit.cancelRequest(),
    expect: () => [
      const SubscriptionState.success(<SubscriptionPlanEntity>[], null),
    ],
    verify: (_) {
      verify(() => cancelUseCase()).called(1);
      verify(() => getPlansUseCase()).called(2);
    },
  );

  blocTest<SubscriptionCubit, SubscriptionState>(
    'emits a failure state when loading plans fails due to network loss',
    build: () {
      when(() => getPlansUseCase())
          .thenThrow(const SocketException('No internet connection'));
      return buildCubit();
    },
    act: (cubit) => cubit.getPlans(),
    expect: () => [
      const SubscriptionState.loading(),
      const SubscriptionState.failure(
        'SocketException: No internet connection',
      ),
    ],
    verify: (_) {
      verify(() => getPlansUseCase()).called(2);
    },
  );

  blocTest<SubscriptionCubit, SubscriptionState>(
    'rejects cancellation while a payment is in flight',
    build: () {
      pendingPayment = Completer<PaymentResult>();
      when(() => paymentService.pay(any()))
          .thenAnswer((_) => pendingPayment.future);
      return buildCubit();
    },
    act: (cubit) async {
      final paymentAttempt = cubit.subscribe('plan_1');
      await Future<void>.delayed(Duration.zero);

      await expectLater(
        () => cubit.cancelRequest(),
        throwsA(isA<StateError>()),
      );

      pendingPayment.complete(const PaymentResult(
        subscriptionId: 'subscription_1',
        status: 'pending',
      ));
      await paymentAttempt;
    },
    expect: () => [
      const SubscriptionState.success(<SubscriptionPlanEntity>[], null),
    ],
    verify: (_) {
      verify(() => paymentService.pay(any())).called(1);
      verifyNever(() => cancelUseCase());
    },
  );

  blocTest<SubscriptionCubit, SubscriptionState>(
    'rejects a second tap while the first payment is in flight',
    build: () {
      pendingPayment = Completer<PaymentResult>();
      when(() => paymentService.pay(any()))
          .thenAnswer((_) => pendingPayment.future);
      return buildCubit();
    },
    act: (cubit) async {
      final firstAttempt = cubit.subscribe('plan_1');
      await Future<void>.delayed(Duration.zero);

      await expectLater(
        () => cubit.subscribe('plan_1'),
        throwsA(isA<StateError>()),
      );

      pendingPayment.complete(const PaymentResult(
        subscriptionId: 'subscription_1',
        status: 'pending',
      ));
      await firstAttempt;
    },
    expect: () => [
      const SubscriptionState.success(<SubscriptionPlanEntity>[], null),
    ],
    verify: (_) {
      verify(() => paymentService.pay(any())).called(1);
    },
  );

  blocTest<SubscriptionCubit, SubscriptionState>(
    'allows another payment attempt after a payment failure',
    build: () {
      var callCount = 0;
      when(() => paymentService.pay(any())).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) throw StateError('Payment failed');
        return const PaymentResult(subscriptionId: 'subscription_1', status: 'pending');
      });
      return buildCubit();
    },
    act: (cubit) async {
      await expectLater(() => cubit.subscribe('plan_1'), throwsStateError);
      expect(await cubit.subscribe('plan_1'), isTrue);
    },
    expect: () => [
      const SubscriptionState.success(<SubscriptionPlanEntity>[], null),
    ],
    verify: (_) {
      verify(() => paymentService.pay(any())).called(2);
    },
  );
}
