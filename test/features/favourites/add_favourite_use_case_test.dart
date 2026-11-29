import 'dart:io';

import 'package:bekia_pay/features/favourites/domain/repos/favourite_repo.dart';
import 'package:bekia_pay/features/favourites/domain/use_cases/add_favourite_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFavouriteRepo extends Mock implements FavouriteRepo {}

void main() {
  late MockFavouriteRepo repository;
  late AddFavouriteUseCase useCase;

  setUp(() {
    repository = MockFavouriteRepo();
    useCase = AddFavouriteUseCase(repository);
  });

  test('delegates once with the product id', () async {
    when(() => repository.addFavourite('product_1')).thenAnswer((_) async {});

    await useCase('product_1');

    verify(() => repository.addFavourite('product_1')).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not add favourite');
    when(() => repository.addFavourite('product_1')).thenThrow(error);

    await expectLater(() => useCase('product_1'), throwsA(same(error)));

    verify(() => repository.addFavourite('product_1')).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.addFavourite('product_1'))
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(
      () => useCase('product_1'),
      throwsA(isA<SocketException>()),
    );

    verify(() => repository.addFavourite('product_1')).called(1);
    verifyNoMoreInteractions(repository);
  });
}
