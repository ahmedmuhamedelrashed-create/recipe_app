/// Every error the data layer can surface. Cubits catch [Failure] only, so a
/// stray programming error (e.g. a null check) is never mistaken for a
/// recoverable condition and hidden behind a friendly message.
sealed class Failure implements Exception {
  const Failure();
}

/// No connection, DNS failure, or timeout.
class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// HTTP 429. DummyJSON rate-limits per IP; see docs/api-layer.md.
class RateLimitedFailure extends Failure {
  const RateLimitedFailure();
}

/// HTTP 404 for a single recipe.
class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// Any other non-2xx response.
class ServerFailure extends Failure {
  const ServerFailure(this.statusCode);
  final int? statusCode;
}

/// The response arrived but did not have the shape we expect.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}
