import 'dart:io';

import 'package:bekia_pay/features/favourites/domain/repos/favourite_repo.dart';
import 'package:bekia_pay/features/favourites/domain/use_cases/get_favourite_ids_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFavouriteRepo extends Mock implements FavouriteRepo {}

void main() {
  late MockFavouriteRepo repository;
  late GetFavouriteIdsUseCase useCase;

  setUp(() {
    repository = MockFavouriteRepo();
    useCase = GetFavouriteIdsUseCase(repository);
  });

  test('returns the ids provided by the repository', () async {
    final ids = ['product_1', 'product_2'];
    when(() => repository.getFavouriteProductsIds()).thenAnswer((_) async => ids);

    expect(await useCase(), same(ids));

    verify(() => repository.getFavouriteProductsIds()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not load favourites');
    when(() => repository.getFavouriteProductsIds()).thenThrow(error);

    await expectLater(() => useCase(), throwsA(same(error)));

    verify(() => repository.getFavouriteProductsIds()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.getFavouriteProductsIds())
        .thenThrow(const SocketException('No internet connection'));

    await expectLater(() => useCase(), throwsA(isA<SocketException>()));

    verify(() => repository.getFavouriteProductsIds()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
