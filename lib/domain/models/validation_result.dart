/// Domain validation failure raised when business rules are violated.
class DomainValidationException implements Exception {
  const DomainValidationException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() =>
      code == null ? 'DomainValidationException: $message' : 'DomainValidationException($code): $message';
}

/// Raised when an optimistic version check fails or duplicate processing occurs.
class ConcurrencyException implements Exception {
  const ConcurrencyException(this.message);

  final String message;

  @override
  String toString() => 'ConcurrencyException: $message';
}
