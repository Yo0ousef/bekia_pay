import 'dart:async';

import 'package:bekia_pay/features/auth/domain/errors/auth_failure.dart';
import 'package:bekia_pay/features/auth/domain/use_cases/sign_in_with_google_use_case.dart';
import 'package:bekia_pay/features/auth/presentation/cubits/google_sign_in_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSignInWithGoogleUseCase extends Mock
    implements SignInWithGoogleUseCase {}

void main() {
  late MockSignInWithGoogleUseCase signInWithGoogle;
  late StreamController<void> sessions;
  late GoogleSignInCubit cubit;

  setUp(() {
    signInWithGoogle = MockSignInWithGoogleUseCase();
    sessions = StreamController<void>.broadcast();
    cubit = GoogleSignInCubit(
      signInWithGoogle: signInWithGoogle,
      signedInEvents: sessions.stream,
    );
  });

  tearDown(() async {
    await cubit.close();
    await sessions.close();
  });

  test('starts idle', () {
    expect(cubit.state.status, GoogleSignInStatus.idle);
  });

  test('waits after the browser opens, then succeeds when a session arrives',
      () async {
    when(() => signInWithGoogle()).thenAnswer((_) async {});

    await cubit.signIn();
    expect(cubit.state.status, GoogleSignInStatus.waiting);

    sessions.add(null);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.status, GoogleSignInStatus.success);
  });

  test('reports a failure when the browser cannot be opened', () async {
    when(
      () => signInWithGoogle(),
    ).thenThrow(const AuthFailure('Could not open Google sign in.'));

    await cubit.signIn();

    expect(cubit.state.status, GoogleSignInStatus.failure);
    expect(cubit.state.message, 'Could not open Google sign in.');
  });

  test('does not start twice while it is waiting', () async {
    when(() => signInWithGoogle()).thenAnswer((_) async {});

    await cubit.signIn();
    await cubit.signIn();

    verify(() => signInWithGoogle()).called(1);
  });
}
