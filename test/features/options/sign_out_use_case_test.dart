import 'dart:io';

import 'package:bekia_pay/features/options/domain/repos/options_repo.dart';
import 'package:bekia_pay/features/options/domain/use_cases/sign_out_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOptionsRepo extends Mock implements OptionsRepo {}

void main() {
  late MockOptionsRepo repository;
  late SignOutUseCase useCase;

  setUp(() {
    repository = MockOptionsRepo();
    useCase = SignOutUseCase(repository);
  });

  test('delegates sign out once', () async {
    when(() => repository.signOut()).thenAnswer((_) async {});
    await useCase();
    verify(() => repository.signOut()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not sign out');
    when(() => repository.signOut()).thenThrow(error);
    await expectLater(() => useCase(), throwsA(same(error)));
    verify(() => repository.signOut()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.signOut()).thenThrow(const SocketException('No internet connection'));
    await expectLater(() => useCase(), throwsA(isA<SocketException>()));
    verify(() => repository.signOut()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
