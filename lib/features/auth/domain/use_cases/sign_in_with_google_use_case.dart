import 'package:bekia_pay/features/auth/domain/repos/auth_repo.dart';

class SignInWithGoogleUseCase {
  final AuthRepo repository;

  const SignInWithGoogleUseCase({required this.repository});

  Future<void> call() => repository.signInWithGoogle();
}
