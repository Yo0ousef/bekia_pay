import 'dart:async';

import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/auth/domain/errors/auth_failure.dart';
import 'package:bekia_pay/features/auth/domain/use_cases/sign_in_with_google_use_case.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum GoogleSignInStatus { idle, waiting, success, failure }

class GoogleSignInState {
  final GoogleSignInStatus status;
  final String? message;

  const GoogleSignInState._(this.status, {this.message});

  const GoogleSignInState.idle() : this._(GoogleSignInStatus.idle);

  const GoogleSignInState.waiting() : this._(GoogleSignInStatus.waiting);

  const GoogleSignInState.success() : this._(GoogleSignInStatus.success);

  const GoogleSignInState.failure(String message)
    : this._(GoogleSignInStatus.failure, message: message);
}

/// Starts the Google flow and waits for the session to come back.
///
/// The launch proves nothing on its own: the person can close the browser.
/// Success is the auth stream saying a session exists.
class GoogleSignInCubit extends Cubit<GoogleSignInState> {
  GoogleSignInCubit({
    required SignInWithGoogleUseCase signInWithGoogle,
    required Stream<void> signedInEvents,
  }) : _signInWithGoogle = signInWithGoogle,
       _signedInEvents = signedInEvents,
       super(const GoogleSignInState.idle());

  final SignInWithGoogleUseCase _signInWithGoogle;
  final Stream<void> _signedInEvents;
  StreamSubscription<void>? _subscription;
  Timer? _giveUp;

  Future<void> signIn() async {
    if (state.status == GoogleSignInStatus.waiting) return;
    emit(const GoogleSignInState.waiting());

    _subscription = _signedInEvents.listen((_) {
      if (isClosed) return;
      _stopWatching();
      emit(const GoogleSignInState.success());
    });

    // Closing the browser sends nothing back, so the button has to come back
    // on its own.
    _giveUp = Timer(const Duration(minutes: 3), () {
      if (isClosed) return;
      _stopWatching();
      if (state.status == GoogleSignInStatus.waiting) {
        emit(const GoogleSignInState.idle());
      }
    });

    try {
      await _signInWithGoogle();
    } on AuthFailure catch (failure) {
      _stopWatching();
      if (!isClosed) emit(GoogleSignInState.failure(failure.message));
    } on TimeoutException {
      _stopWatching();
      if (!isClosed) {
        emit(GoogleSignInState.failure(LocaleKeys.request_timed_out.tr()));
      }
    } catch (_) {
      _stopWatching();
      if (!isClosed) {
        emit(GoogleSignInState.failure(LocaleKeys.something_went_wrong.tr()));
      }
    }
  }

  void _stopWatching() {
    _giveUp?.cancel();
    _subscription?.cancel();
  }

  @override
  Future<void> close() {
    _stopWatching();
    return super.close();
  }
}
