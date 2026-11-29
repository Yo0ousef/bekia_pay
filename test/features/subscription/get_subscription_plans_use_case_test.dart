import 'dart:io';

import 'package:bekia_pay/features/subscription/domain/entities/subscription_plan_entity.dart';
import 'package:bekia_pay/features/subscription/domain/repos/subscription_repo.dart';
import 'package:bekia_pay/features/subscription/domain/use_cases/get_subscription_plans_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSubscriptionRepo extends Mock implements SubscriptionRepo {}

void main() {
  late MockSubscriptionRepo repository;
  late GetSubscriptionPlansUseCase useCase;

  setUp(() {
    repository = MockSubscriptionRepo();
    useCase = GetSubscriptionPlansUseCase(repository: repository);
  });

  test('returns the plans provided by the repository', () async {
    const plans = [
      SubscriptionPlanEntity(
        id: 'plan_1',
        title: {'en': 'Starter'},
        price: 120,
        description: {'en': 'A starter subscription'},
        features: {'en': ['Feature one']},
        isPopular: true,
      ),
    ];
    when(() => repository.getPlans()).thenAnswer((_) async => plans);

    expect(await useCase(), same(plans));

    verify(() => repository.getPlans()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates a repository error to the caller', () async {
    final error = Exception('Could not load plans');
    when(() => repository.getPlans()).thenThrow(error);

    await expectLater(() => useCase(), throwsA(same(error)));

    verify(() => repository.getPlans()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates a network failure to the caller', () async {
    when(() => repository.getPlans())
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(() => useCase(), throwsA(isA<SocketException>()));

    verify(() => repository.getPlans()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
