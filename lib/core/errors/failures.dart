/// Base class for all failures in the application
abstract class Failure {
  final String message;

  const Failure(this.message);

  @override
  String toString() => message;
}

/// Failure when API call times out
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Failure when network is not available
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Failure when requested resource is not found
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// Failure when input validation fails
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Failure for cache-related issues
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Failure for parsing/serialization errors
class ParseFailure extends Failure {
  const ParseFailure(super.message);
}

/// Unknown/Generic failure
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
