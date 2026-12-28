import 'package:bekia_pay/features/auth/data/data_sources/auth_remote_data_source.dart';
import 'package:bekia_pay/features/auth/domain/repos/auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final AuthRemoteDataSource remoteDataSource;

  const AuthRepoImpl(this.remoteDataSource);

  @override
  Future<void> signInWithGoogle() => remoteDataSource.signInWithGoogle();

  @override
  Stream<void> get signedInEvents => remoteDataSource.signedInEvents();
}
