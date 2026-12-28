import 'dart:async';
import 'dart:io';

import 'package:bekia_pay/core/config/app_config.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/auth/domain/errors/auth_failure.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRemoteDataSource {
  Future<void> signInWithGoogle();

  Stream<void> signedInEvents();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient supabaseClient;

  const AuthRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<void> signInWithGoogle() async {
    try {
      // On Android this opens the external browser; the browser then redirects
      // to AppConfig.oauthRedirectUrl and the OS hands the link back to the
      // app. The bool only says the browser opened, nothing more.
      final launched = await supabaseClient.auth
          .signInWithOAuth(
            OAuthProvider.google,
            redirectTo: AppConfig.oauthRedirectUrl,
          )
          .timeout(const Duration(seconds: 30));
      if (!launched) {
        throw AuthFailure(LocaleKeys.google_sign_in_failed.tr());
      }
    } on AuthFailure {
      rethrow;
    } on AuthException {
      // With one provider there is nothing useful to tell apart: a disabled
      // provider, a bad client id and a redirect mismatch all look the same to
      // the app, and all of them end in the same sentence.
      throw AuthFailure(LocaleKeys.google_sign_in_failed.tr());
    } on SocketException {
      throw AuthFailure(LocaleKeys.no_internet_connection.tr());
    } on TimeoutException {
      throw AuthFailure(LocaleKeys.request_timed_out.tr());
    } catch (_) {
      throw AuthFailure(LocaleKeys.something_went_wrong.tr());
    }
  }

  @override
  Stream<void> signedInEvents() => supabaseClient.auth.onAuthStateChange
      .where(
        (state) =>
            state.event == AuthChangeEvent.signedIn && state.session != null,
      )
      .map((_) {});
}
