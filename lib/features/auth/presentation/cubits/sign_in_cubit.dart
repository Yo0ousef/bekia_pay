import 'dart:async';

import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/auth/domain/errors/auth_failure.dart';
import 'package:bekia_pay/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sign_in_cubit.freezed.dart';
part 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  final SignInUseCase _signIn;

  SignInCubit(this._signIn) : super(const SignInState.initial());
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> signIn() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    await signInWithCredentials(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
  }

  Future<void> signInWithCredentials({
    required String email,
    required String password,
  }) async {
    emit(const SignInState.loading());
    try {
      await _signIn(email: email, password: password);
      if (isClosed) return;
      emit(const SignInState.success());
      emailController.clear();
      passwordController.clear();
    } on AuthFailure catch (failure) {
      if (!isClosed) emit(SignInState.failure(message: failure.message));
    } on TimeoutException {
      if (!isClosed) {
        emit(SignInState.failure(message: LocaleKeys.request_timed_out.tr()));
      }
    } catch (_) {
      if (!isClosed) {
        emit(SignInState.failure(message: LocaleKeys.something_went_wrong.tr()));
      }
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
