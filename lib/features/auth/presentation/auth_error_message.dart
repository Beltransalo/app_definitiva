import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

bool isValidEmail(String email) => _emailPattern.hasMatch(email);

bool isEmailNotConfirmedError(Object error) =>
    error is AuthException && error.code == 'email_not_confirmed';

bool isEmailAlreadyRegisteredError(Object error) =>
    error is AuthException &&
    (error.code == 'user_already_exists' || error.code == 'email_exists');

String authErrorMessage(AppLocalizations l10n, Object error) {
  if (error is AuthRetryableFetchException) {
    return l10n.authErrorNoConnection;
  }
  if (error is AuthException) {
    switch (error.code) {
      case 'invalid_credentials':
        return l10n.authErrorInvalidCredentials;
      case 'email_not_confirmed':
        return l10n.authErrorEmailNotConfirmed;
      case 'over_email_send_rate_limit':
      case 'over_request_rate_limit':
        return l10n.authErrorRateLimit;
      case 'weak_password':
        return l10n.authErrorWeakPassword;
      case 'email_address_invalid':
        return l10n.authErrorEmailInvalid;
      case 'email_address_not_authorized':
        return l10n.authErrorEmailNotAuthorized;
    }
  }
  return l10n.commonError;
}
