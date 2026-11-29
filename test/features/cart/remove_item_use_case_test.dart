import 'dart:io';

import 'package:bekia_pay/features/cart/domain/entities/cart_item_entity.dart';
import 'package:bekia_pay/features/cart/domain/repos/cart_repo.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/remove_item_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepo extends Mock implements CartRepo {}

void main() {
  late MockCartRepo repository;
  late RemoveItemUseCase useCase;
  const keptItem = CartItemEntity(
    productId: 'keep', name: 'Keep', quantity: 2, imageUrl: 'keep.png', pricePoints: 3,
  );
  const removedItem = CartItemEntity(
    productId: 'remove', name: 'Remove', quantity: 1, imageUrl: 'remove.png', pricePoints: 4,
  );

  setUp(() {
    repository = MockCartRepo();
    useCase = RemoveItemUseCase(repository);
  });

  test('removes only the matching id, saves and returns the rest', () async {
    when(() => repository.getCartItems())
        .thenAnswer((_) async => [keptItem, removedItem]);
    when(() => repository.saveCartItems(any())).thenAnswer((_) async {});

    final result = await useCase('remove');

    expect(result, hasLength(1));
    expect(result.single.productId, 'keep');
    expect(result.single.quantity, 2);
    final saved = verify(() => repository.saveCartItems(captureAny())).captured
        .single as List<CartItemEntity>;
    expect(saved, hasLength(1));
    expect(saved.single.productId, 'keep');
    verify(() => repository.getCartItems()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('saves the unchanged list when the id is unknown', () async {
    when(() => repository.getCartItems())
        .thenAnswer((_) async => [keptItem, removedItem]);
    when(() => repository.saveCartItems(any())).thenAnswer((_) async {});

    final result = await useCase('unknown');

    expect(result, hasLength(2));
    expect(result[0].productId, 'keep');
    expect(result[0].quantity, 2);
    expect(result[1].productId, 'remove');
    final saved = verify(() => repository.saveCartItems(captureAny())).captured
        .single as List<CartItemEntity>;
    expect(saved, hasLength(2));
    expect(saved[0].productId, 'keep');
    expect(saved[1].productId, 'remove');
    verify(() => repository.getCartItems()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('does not save when loading the cart fails', () async {
    final error = Exception('Could not load cart');
    when(() => repository.getCartItems()).thenThrow(error);

    await expectLater(() => useCase('remove'), throwsA(same(error)));

    verify(() => repository.getCartItems()).called(1);
    verifyNever(() => repository.saveCartItems(any()));
    verifyNoMoreInteractions(repository);
  });

  test('propagates a network failure and does not save', () async {
    when(() => repository.getCartItems())
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(
      () => useCase('remove'),
      throwsA(isA<SocketException>()),
    );

    verify(() => repository.getCartItems()).called(1);
    verifyNever(() => repository.saveCartItems(any()));
    verifyNoMoreInteractions(repository);
  });
}
