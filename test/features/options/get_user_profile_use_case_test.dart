import 'dart:io';

import 'package:bekia_pay/features/options/domain/entities/user_entity.dart';
import 'package:bekia_pay/features/options/domain/repos/options_repo.dart';
import 'package:bekia_pay/features/options/domain/use_cases/get_user_profile_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOptionsRepo extends Mock implements OptionsRepo {}

void main() {
  late MockOptionsRepo repository;
  late GetUserProfileUseCase useCase;

  setUp(() {
    repository = MockOptionsRepo();
    useCase = GetUserProfileUseCase(repository);
  });

  test('returns the profile from the repository', () async {
    const user = UserEntity(id: 'u1', fullName: 'A User', pointsBalance: 4);
    when(() => repository.getUserProfile()).thenAnswer((_) async => user);
    expect(await useCase(), same(user));
    verify(() => repository.getUserProfile()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not load profile');
    when(() => repository.getUserProfile()).thenThrow(error);
    await expectLater(() => useCase(), throwsA(same(error)));
    verify(() => repository.getUserProfile()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.getUserProfile()).thenThrow(const SocketException('No internet connection'));
    await expectLater(() => useCase(), throwsA(isA<SocketException>()));
    verify(() => repository.getUserProfile()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
