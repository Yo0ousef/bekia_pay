import 'dart:io';

import 'package:bekia_pay/features/cart/domain/entities/cart_item_entity.dart';
import 'package:bekia_pay/features/cart/domain/repos/cart_repo.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/add_item_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepo extends Mock implements CartRepo {}

void main() {
  late MockCartRepo repository;
  late AddItemUseCase useCase;

  const cartItem = CartItemEntity(
    productId: 'product_1',
    name: 'Bottle',
    quantity: 1,
    imageUrl: 'bottle.png',
    pricePoints: 10,
  );

  setUp(() {
    repository = MockCartRepo();
    useCase = AddItemUseCase(repository);
  });

  for (final productId in ['', '   ']) {
    test('rejects blank product id ${productId.isEmpty ? '(empty)' : '(spaces)'}', () async {
      await expectLater(
        () => useCase(CartItemEntity(
          productId: productId,
          name: 'Bottle',
          quantity: 1,
          imageUrl: 'bottle.png',
          pricePoints: 10,
        )),
        throwsA(isA<ArgumentError>()),
      );
      verifyNever(() => repository.getCartItems());
      verifyNever(() => repository.saveCartItems(any()));
    });
  }

  for (final quantity in [0, -1]) {
    test('rejects quantity $quantity', () async {
      await expectLater(
        () => useCase(CartItemEntity(
          productId: 'product_1',
          name: 'Bottle',
          quantity: quantity,
          imageUrl: 'bottle.png',
          pricePoints: 10,
        )),
        throwsA(isA<ArgumentError>()),
      );
      verifyNever(() => repository.getCartItems());
      verifyNever(() => repository.saveCartItems(any()));
    });
  }

  for (final pricePoints in [-1, double.infinity]) {
    test('rejects invalid pricePoints $pricePoints', () async {
      await expectLater(
        () => useCase(CartItemEntity(
          productId: 'product_1',
          name: 'Bottle',
          quantity: 1,
          imageUrl: 'bottle.png',
          pricePoints: pricePoints,
        )),
        throwsA(isA<ArgumentError>()),
      );
      verifyNever(() => repository.getCartItems());
      verifyNever(() => repository.saveCartItems(any()));
    });
  }

  test('appends and saves a new product', () async {
    when(() => repository.getCartItems()).thenAnswer((_) async => []);
    when(() => repository.saveCartItems(any())).thenAnswer((_) async {});

    final result = await useCase(cartItem);

    expect(result, hasLength(1));
    expect(result.single.productId, cartItem.productId);
    expect(result.single.quantity, 1);
    verify(() => repository.getCartItems()).called(1);
    final saved = verify(() => repository.saveCartItems(captureAny())).captured
        .single as List<CartItemEntity>;
    expect(saved.single.productId, cartItem.productId);
    verifyNoMoreInteractions(repository);
  });

  test('merges quantities and preserves the existing item fields', () async {
    const existing = CartItemEntity(
      productId: 'product_1',
      name: 'Original name',
      quantity: 2,
      imageUrl: 'original.png',
      pricePoints: 25,
    );
    const other = CartItemEntity(
      productId: 'product_2',
      name: 'Other',
      quantity: 4,
      imageUrl: 'other.png',
      pricePoints: 40,
    );
    const added = CartItemEntity(
      productId: 'product_1',
      name: 'Replacement name',
      quantity: 3,
      imageUrl: 'replacement.png',
      pricePoints: 99,
    );
    when(() => repository.getCartItems()).thenAnswer((_) async => [existing, other]);
    when(() => repository.saveCartItems(any())).thenAnswer((_) async {});

    final result = await useCase(added);
    final merged = result.first;

    expect(result, hasLength(2));
    expect(merged.productId, 'product_1');
    expect(merged.quantity, 5);
    expect(merged.name, 'Original name');
    expect(merged.imageUrl, 'original.png');
    expect(merged.pricePoints, 25);
    expect(result.last.productId, 'product_2');
    expect(result.last.quantity, 4);
    final saved = verify(() => repository.saveCartItems(captureAny())).captured
        .single as List<CartItemEntity>;
    expect(saved.first.productId, 'product_1');
    expect(saved.first.quantity, 5);
    expect(saved.first.name, 'Original name');
    verify(() => repository.getCartItems()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates an error from getCartItems without saving', () async {
    final error = Exception('Could not load cart');
    when(() => repository.getCartItems()).thenThrow(error);

    await expectLater(() => useCase(cartItem), throwsA(same(error)));

    verify(() => repository.getCartItems()).called(1);
    verifyNever(() => repository.saveCartItems(any()));
    verifyNoMoreInteractions(repository);
  });

  test('propagates a network failure from getCartItems without saving', () async {
    when(() => repository.getCartItems())
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(
      () => useCase(cartItem),
      throwsA(isA<SocketException>()),
    );

    verify(() => repository.getCartItems()).called(1);
    verifyNever(() => repository.saveCartItems(any()));
    verifyNoMoreInteractions(repository);
  });
}
