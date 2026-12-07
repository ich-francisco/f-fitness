import 'package:firebase_auth/firebase_auth.dart';
import 'package:f_fitness/core/errors/failure.dart';

/// Traduz códigos do FirebaseAuthException para mensagens claras em português.
abstract final class AuthErrorMapper {
  static AuthFailure fromException(FirebaseAuthException e) {
    final message = switch (e.code) {
      'invalid-email' => 'O endereço de e-mail é inválido.',
      'user-disabled' => 'Esta conta foi desativada.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'E-mail ou senha incorretos.',
      'email-already-in-use' => 'Este e-mail já está cadastrado.',
      'weak-password' => 'A senha é muito fraca. Use pelo menos 6 caracteres.',
      'operation-not-allowed' => 'Método de login não habilitado no servidor.',
      'too-many-requests' =>
        'Muitas tentativas seguidas. Aguarde alguns minutos.',
      'network-request-failed' =>
        'Sem conexão com a internet. Verifique sua rede.',
      'requires-recent-login' =>
        'Por segurança, entre novamente antes de alterar sua senha.',
      _ => 'Não foi possível autenticar. Tente novamente.',
    };
    return AuthFailure(message, code: e.code);
  }
}
