import 'dart:io';

import 'package:bekia_pay/features/home/domain/entities/offer_entity.dart';
import 'package:bekia_pay/features/home/domain/repos/offers_repo.dart';
import 'package:bekia_pay/features/home/domain/use_cases/get_offers_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOffersRepo extends Mock implements OffersRepo {}

void main() {
  late MockOffersRepo repository;
  late GetOffersUseCase useCase;

  setUp(() {
    repository = MockOffersRepo();
    useCase = GetOffersUseCase(repository: repository);
  });

  test('returns offers from the repository', () async {
    const offers = [OfferEntity(title: 'Offer', description: 'Details', imageUrl: 'offer.png')];
    when(() => repository.getOffers()).thenAnswer((_) async => offers);
    expect(await useCase(), same(offers));
    verify(() => repository.getOffers()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not load offers');
    when(() => repository.getOffers()).thenThrow(error);
    await expectLater(() => useCase(), throwsA(same(error)));
    verify(() => repository.getOffers()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.getOffers()).thenThrow(const SocketException('No internet connection'));
    await expectLater(() => useCase(), throwsA(isA<SocketException>()));
    verify(() => repository.getOffers()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
