import '../../l10n/app_localizations.dart';
import 'failures.dart';

String failureMessage(AppLocalizations l10n, Failure? failure) =>
    switch (failure) {
      NetworkFailure() => l10n.errNetwork,
      RateLimitedFailure() => l10n.errRateLimited,
      NotFoundFailure() => l10n.errNotFound,
      ServerFailure(:final statusCode) => l10n.errServer(statusCode ?? 0),
      UnexpectedFailure() || null => l10n.errUnexpected,
    };
