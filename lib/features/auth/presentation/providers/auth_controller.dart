import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/errors/failure.dart';
import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';

enum AuthActionType { email, google, apple, reset, signOut }

class AuthActionState {
  const AuthActionState({
    this.loadingAction,
    this.errorMessage,
    this.infoMessage,
  });

  final AuthActionType? loadingAction;
  final String? errorMessage;
  final String? infoMessage;

  bool get isBusy => loadingAction != null;

  bool isLoading(AuthActionType type) => loadingAction == type;
}

/// Gerencia ações de autenticação sem colocar lógica de negócio nos Widgets.
class AuthController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  void clearMessages() {
    state = AuthActionState(loadingAction: state.loadingAction);
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _run(
      AuthActionType.email,
      () => ref.read(signInWithEmailProvider)(
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final ok = await _run(
      AuthActionType.email,
      () => ref.read(signUpWithEmailProvider)(
        name: name,
        email: email,
        password: password,
      ),
    );
    if (ok) {
      ref.invalidate(authStateProvider);
    }
    return ok;
  }

  Future<bool> signInWithGoogle() async {
    return _run(
      AuthActionType.google,
      () => ref.read(signInWithGoogleProvider)(),
    );
  }

  Future<bool> signInWithApple() async {
    return _run(
      AuthActionType.apple,
      () => ref.read(signInWithAppleProvider)(),
    );
  }

  Future<bool> sendPasswordReset(String email, {required String successMessage}) async {
    state = const AuthActionState(loadingAction: AuthActionType.reset);
    final result = await ref.read(sendPasswordResetProvider)(email);
    return result.when(
      success: (_) {
        state = AuthActionState(infoMessage: successMessage);
        return true;
      },
      error: (failure) {
        state = AuthActionState(errorMessage: failure.message);
        return false;
      },
    );
  }

  Future<void> signOut() async {
    await _run(
      AuthActionType.signOut,
      () => ref.read(signOutProvider)(),
    );
  }

  Future<bool> _run<T>(
    AuthActionType action,
    Future<Result<T>> Function() call,
  ) async {
    if (state.isBusy) return false;
    state = AuthActionState(loadingAction: action);
    final result = await call();
    return result.when(
      success: (_) {
        state = const AuthActionState();
        return true;
      },
      error: (Failure failure) {
        if (failure.code == 'canceled') {
          state = const AuthActionState();
          return false;
        }
        state = AuthActionState(errorMessage: failure.message);
        return false;
      },
    );
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthActionState>(AuthController.new);
