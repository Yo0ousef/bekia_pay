import 'dart:io';

import 'package:bekia_pay/features/options/domain/repos/options_repo.dart';
import 'package:bekia_pay/features/options/domain/use_cases/update_password_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOptionsRepo extends Mock implements OptionsRepo {}

void main() {
  late MockOptionsRepo repository;
  late UpdatePasswordUseCase useCase;

  setUp(() {
    repository = MockOptionsRepo();
    useCase = UpdatePasswordUseCase(repository);
  });

  test('delegates both password arguments', () async {
    when(() => repository.updatePassword(
      currentPassword: any(named: 'currentPassword'),
      newPassword: any(named: 'newPassword'),
    )).thenAnswer((_) async {});
    await useCase(currentPassword: 'old-pass', newPassword: 'new-pass');
    final captured = verify(() => repository.updatePassword(
      currentPassword: captureAny(named: 'currentPassword'),
      newPassword: captureAny(named: 'newPassword'),
    )).captured;
    expect(captured, ['old-pass', 'new-pass']);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not update password');
    when(() => repository.updatePassword(
      currentPassword: any(named: 'currentPassword'),
      newPassword: any(named: 'newPassword'),
    )).thenThrow(error);
    await expectLater(
      () => useCase(currentPassword: 'old-pass', newPassword: 'new-pass'),
      throwsA(same(error)),
    );
    verify(() => repository.updatePassword(
      currentPassword: 'old-pass',
      newPassword: 'new-pass',
    )).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.updatePassword(
      currentPassword: any(named: 'currentPassword'),
      newPassword: any(named: 'newPassword'),
    )).thenThrow(const SocketException('No internet connection'));
    await expectLater(
      () => useCase(currentPassword: 'old-pass', newPassword: 'new-pass'),
      throwsA(isA<SocketException>()),
    );
    verify(() => repository.updatePassword(
      currentPassword: 'old-pass',
      newPassword: 'new-pass',
    )).called(1);
    verifyNoMoreInteractions(repository);
  });
}
