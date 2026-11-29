import 'dart:io';

import 'package:bekia_pay/features/cart/domain/entities/cart_item_entity.dart';
import 'package:bekia_pay/features/cart/domain/repos/cart_repo.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/clear_cart_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepo extends Mock implements CartRepo {}

void main() {
  late MockCartRepo repository;
  late ClearCartUseCase useCase;

  setUp(() {
    repository = MockCartRepo();
    useCase = ClearCartUseCase(repository);
  });

  test('saves an empty list', () async {
    when(() => repository.saveCartItems(any())).thenAnswer((_) async {});

    await useCase();

    final saved = verify(() => repository.saveCartItems(captureAny())).captured
        .single as List<CartItemEntity>;
    expect(saved, isEmpty);
    verifyNoMoreInteractions(repository);
  });

  test('propagates a repository error', () async {
    final error = Exception('Could not clear cart');
    when(() => repository.saveCartItems(any())).thenThrow(error);

    await expectLater(() => useCase(), throwsA(same(error)));

    verify(() => repository.saveCartItems(any())).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates a network failure', () async {
    when(() => repository.saveCartItems(any()))
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(() => useCase(), throwsA(isA<SocketException>()));

    verify(() => repository.saveCartItems(any())).called(1);
    verifyNoMoreInteractions(repository);
  });
}
