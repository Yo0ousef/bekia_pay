import 'dart:io';

import 'package:bekia_pay/features/subscription/domain/repos/subscription_repo.dart';
import 'package:bekia_pay/features/subscription/domain/use_cases/cancel_subscription_request_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSubscriptionRepo extends Mock implements SubscriptionRepo {}

void main() {
  late MockSubscriptionRepo repository;
  late CancelSubscriptionRequestUseCase useCase;

  setUp(() {
    repository = MockSubscriptionRepo();
    useCase = CancelSubscriptionRequestUseCase(repository);
  });

  test('cancels a pending subscription once', () async {
    when(() => repository.cancelPendingSubscription()).thenAnswer((_) async {});

    await useCase();

    verify(() => repository.cancelPendingSubscription()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates a repository error to the caller', () async {
    final error = Exception('Could not cancel subscription');
    when(() => repository.cancelPendingSubscription()).thenThrow(error);

    await expectLater(() => useCase(), throwsA(same(error)));

    verify(() => repository.cancelPendingSubscription()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates a network failure to the caller', () async {
    when(() => repository.cancelPendingSubscription())
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(() => useCase(), throwsA(isA<SocketException>()));

    verify(() => repository.cancelPendingSubscription()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
