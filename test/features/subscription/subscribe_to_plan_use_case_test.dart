import 'dart:io';

import 'package:bekia_pay/core/services/payment_service/payment_service.dart';
import 'package:bekia_pay/features/subscription/domain/use_cases/subscribe_to_plan_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPaymentService extends Mock implements PaymentService {}

class FakePaymentRequest extends Fake implements PaymentRequest {}

void main() {
  late MockPaymentService paymentService;
  late SubscribeToPlanUseCase useCase;

  setUpAll(() => registerFallbackValue(FakePaymentRequest()));

  setUp(() {
    paymentService = MockPaymentService();
    useCase = SubscribeToPlanUseCase(paymentService);
  });

  test(
    'pays for the requested plan by cash on delivery and returns result',
    () async {
      const result = PaymentResult(
        subscriptionId: 'subscription_1',
        status: 'pending',
        paymentReference: 'cash_on_delivery',
      );
      PaymentRequest? capturedRequest;
      when(() => paymentService.pay(any())).thenAnswer((invocation) async {
        capturedRequest =
            invocation.positionalArguments.single as PaymentRequest;
        return result;
      });

      final returnedResult = await useCase('plan_1');

      expect(capturedRequest?.planId, 'plan_1');
      expect(capturedRequest?.method, PaymentMethod.cashOnDelivery);
      expect(returnedResult, same(result));
      verify(() => paymentService.pay(any())).called(1);
      verifyNoMoreInteractions(paymentService);
    },
  );

  test('propagates a network failure from the payment service', () async {
    when(() => paymentService.pay(any()))
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(() => useCase('plan_1'), throwsA(isA<SocketException>()));

    verify(() => paymentService.pay(any())).called(1);
    verifyNoMoreInteractions(paymentService);
  });
}
