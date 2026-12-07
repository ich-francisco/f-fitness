/// Exceção lançada por fontes de dados locais (Hive).
class CacheException implements Exception {
  const CacheException(this.message);
  final String message;

  @override
  String toString() => 'CacheException: $message';
}

/// Exceção lançada por fontes de dados remotas.
class RemoteException implements Exception {
  const RemoteException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => 'RemoteException($code): $message';
}
