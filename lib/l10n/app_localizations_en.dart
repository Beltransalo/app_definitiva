// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Point of sale';

  @override
  String get commonAccept => 'Accept';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get configErrorTitle => 'Incomplete configuration';

  @override
  String get configErrorMessage =>
      'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY are missing. Run the app with --dart-define-from-file=.env.';

  @override
  String get commonError => 'Something went wrong. Please try again.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage =>
      'The address you requested does not exist or was moved.';

  @override
  String get notFoundGoHome => 'Back to home';

  @override
  String get statesSectionTitle => 'Common states';

  @override
  String get stateEmptyTitle => 'No products';

  @override
  String get stateEmptyMessage =>
      'When you add products, they will appear here.';
}
