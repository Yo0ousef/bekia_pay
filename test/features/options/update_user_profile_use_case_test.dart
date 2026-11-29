import 'dart:io';

import 'package:bekia_pay/features/options/domain/entities/user_entity.dart';
import 'package:bekia_pay/features/options/domain/repos/options_repo.dart';
import 'package:bekia_pay/features/options/domain/use_cases/update_user_profile_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOptionsRepo extends Mock implements OptionsRepo {}

void main() {
  late MockOptionsRepo repository;
  late UpdateUserProfileUseCase useCase;

  setUp(() {
    repository = MockOptionsRepo();
    useCase = UpdateUserProfileUseCase(repository);
  });

  test('passes the same user entity to the repository', () async {
    const user = UserEntity(id: 'u1', fullName: 'A User', pointsBalance: 4);
    when(() => repository.updateUserProfile(user))
        .thenAnswer((_) async {});
    await useCase(user);
    verify(() => repository.updateUserProfile(user)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    const user = UserEntity(id: 'u1', fullName: 'A User', pointsBalance: 4);
    final error = Exception('Could not update profile');
    when(() => repository.updateUserProfile(user))
        .thenThrow(error);
    await expectLater(() => useCase(user), throwsA(same(error)));
    verify(() => repository.updateUserProfile(user)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    const user = UserEntity(id: 'u1', fullName: 'A User', pointsBalance: 4);
    when(() => repository.updateUserProfile(user))
        .thenThrow(const SocketException('No internet connection'));
    await expectLater(() => useCase(user), throwsA(isA<SocketException>()));
    verify(() => repository.updateUserProfile(user)).called(1);
    verifyNoMoreInteractions(repository);
  });
}
