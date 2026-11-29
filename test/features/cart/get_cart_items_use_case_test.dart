import 'dart:io';

import 'package:bekia_pay/features/cart/domain/entities/cart_item_entity.dart';
import 'package:bekia_pay/features/cart/domain/repos/cart_repo.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/get_cart_items_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepo extends Mock implements CartRepo {}

void main() {
  late MockCartRepo repository;
  late GetCartItemsUseCase useCase;

  setUp(() {
    repository = MockCartRepo();
    useCase = GetCartItemsUseCase(repository);
  });

  test('returns the list provided by the repository', () async {
    const items = [
      CartItemEntity(
        productId: 'product_1', name: 'Bottle', quantity: 2,
        imageUrl: 'bottle.png', pricePoints: 10,
      ),
    ];
    when(() => repository.getCartItems()).thenAnswer((_) async => items);

    expect(await useCase(), same(items));

    verify(() => repository.getCartItems()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not load cart');
    when(() => repository.getCartItems()).thenThrow(error);

    await expectLater(() => useCase(), throwsA(same(error)));

    verify(() => repository.getCartItems()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.getCartItems())
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(() => useCase(), throwsA(isA<SocketException>()));

    verify(() => repository.getCartItems()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
