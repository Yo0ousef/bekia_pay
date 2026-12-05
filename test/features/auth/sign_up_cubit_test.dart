import 'dart:async';
import 'dart:io';

import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/auth/domain/entities/auth_user_entity.dart';
import 'package:bekia_pay/features/auth/domain/errors/auth_failure.dart';
import 'package:bekia_pay/features/auth/domain/use_cases/sign_up_use_case.dart';
import 'package:bekia_pay/features/auth/presentation/cubits/sign_up_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSignUpUseCase extends Mock implements SignUpUseCase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = AuthUserEntity(
    fullName: 'Test User',
    role: 'user',
    city: 'Cairo',
    phone: '+201000000000',
    email: 'user@example.com',
    floor: '2',
    street: 'Main Street',
    governorate: 'Cairo',
    houseNumber: '10',
    apartmentNumber: '4',
    pointsBalance: 0,
  );
  const password = 'Password123!';
  late MockSignUpUseCase signUpUseCase;

  setUp(() {
    signUpUseCase = MockSignUpUseCase();
  });

  blocTest<SignUpCubit, SignUpState>(
    'emits loading then success and submits the user and password',
    build: () {
      when(() => signUpUseCase(user: user, password: password))
          .thenAnswer((_) async {});
      return SignUpCubit(signUpUseCase);
    },
    act: (cubit) => cubit.signUpWithUser(user: user, password: password),
    expect: () => [const SignUpState.loading(), const SignUpState.success()],
    verify: (_) {
      verify(() => signUpUseCase(user: user, password: password)).called(1);
    },
  );

  blocTest<SignUpCubit, SignUpState>(
    'emits loading then failure when account creation fails',
    build: () {
      when(() => signUpUseCase(user: user, password: password))
          .thenThrow(Exception('Email already used'));
      return SignUpCubit(signUpUseCase);
    },
    act: (cubit) => cubit.signUpWithUser(user: user, password: password),
    expect: () => [
      const SignUpState.loading(),
      SignUpState.failure(message: LocaleKeys.something_went_wrong.tr()),
    ],
  );
  blocTest<SignUpCubit, SignUpState>(
    'emits loading then failure when there is no internet connection',
    build: () {
      when(() => signUpUseCase(user: user, password: password))
          .thenThrow(const SocketException('No internet connection'));
      return SignUpCubit(signUpUseCase);
    },
    act: (cubit) => cubit.signUpWithUser(user: user, password: password),
    expect: () => [
      const SignUpState.loading(),
      SignUpState.failure(message: LocaleKeys.something_went_wrong.tr()),
    ],
    verify: (_) {
      verify(() => signUpUseCase(user: user, password: password)).called(1);
    },
  );

  blocTest<SignUpCubit, SignUpState>(
    'shows the message from an AuthFailure',
    build: () {
      when(() => signUpUseCase(user: user, password: password))
          .thenThrow(const AuthFailure('Email already used'));
      return SignUpCubit(signUpUseCase);
    },
    act: (cubit) => cubit.signUpWithUser(user: user, password: password),
    expect: () => [
      const SignUpState.loading(),
      const SignUpState.failure(message: 'Email already used'),
    ],
  );

  blocTest<SignUpCubit, SignUpState>(
    'shows a timeout message for a TimeoutException',
    build: () {
      when(() => signUpUseCase(user: user, password: password))
          .thenThrow(TimeoutException('request'));
      return SignUpCubit(signUpUseCase);
    },
    act: (cubit) => cubit.signUpWithUser(user: user, password: password),
    expect: () => [
      const SignUpState.loading(),
      SignUpState.failure(message: LocaleKeys.request_timed_out.tr()),
    ],
  );

  blocTest<SignUpCubit, SignUpState>(
    'shows a generic message for a TypeError',
    build: () {
      when(() => signUpUseCase(user: user, password: password))
          .thenThrow(TypeError());
      return SignUpCubit(signUpUseCase);
    },
    act: (cubit) => cubit.signUpWithUser(user: user, password: password),
    expect: () => [
      const SignUpState.loading(),
      SignUpState.failure(message: LocaleKeys.something_went_wrong.tr()),
    ],
    verify: (cubit) {
      cubit.state.maybeWhen(
        failure: (message) {
          expect(message, isNot(contains('Instance of')));
          expect(message, isNot(contains("type '")));
        },
        orElse: () => fail('Expected a failure state'),
      );
    },
  );
}
