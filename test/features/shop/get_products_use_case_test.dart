import 'dart:io';

import 'package:bekia_pay/features/shop/domain/entities/product_entity.dart';
import 'package:bekia_pay/features/shop/domain/repos/products_repo.dart';
import 'package:bekia_pay/features/shop/domain/use_cases/get_products_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductsRepo extends Mock implements ProductsRepo {}

void main() {
  late MockProductsRepo repository;
  late GetProductsUseCase useCase;

  setUp(() {
    repository = MockProductsRepo();
    useCase = GetProductsUseCase(repository: repository);
  });

  test('returns products from the repository', () async {
    const products = [ProductEntity(id: 'p1', productName: 'Bottle', description: 'Reusable', pricePoints: 10, discountPercentage: 0, finalPricePoints: 10, imageUrl: 'bottle.png', categoryId: 'c1', inStock: true, quantityAvailable: 3, orderPriority: 1)];
    when(() => repository.getProducts()).thenAnswer((_) async => products);
    expect(await useCase(), same(products));
    verify(() => repository.getProducts()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not load products');
    when(() => repository.getProducts()).thenThrow(error);
    await expectLater(() => useCase(), throwsA(same(error)));
    verify(() => repository.getProducts()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.getProducts()).thenThrow(const SocketException('No internet connection'));
    await expectLater(() => useCase(), throwsA(isA<SocketException>()));
    verify(() => repository.getProducts()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
