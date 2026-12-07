import 'package:equatable/equatable.dart';

/// Representa falhas de domínio tratadas e apresentáveis ao usuário.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Sem conexão com a internet.',
  ]) : super(code: 'network');
}

final class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'Não foi possível ler ou salvar os dados locais.',
  ]) : super(code: 'cache');
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message) : super(code: 'validation');
}

final class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Ocorreu um erro inesperado. Tente novamente.',
  ]) : super(code: 'unknown');
}
