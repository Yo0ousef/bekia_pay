abstract class AuthRepo {
  Future<void> signInWithGoogle();

  /// Emits every time a session becomes active, including the one the browser
  /// hands back after Google sign-in.
  Stream<void> get signedInEvents;
}
