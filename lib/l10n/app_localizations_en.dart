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

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authSignUpTitle => 'Create account';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSignInButton => 'Sign in';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authCreateAccountButton => 'Create account';

  @override
  String get authHaveAccount => 'I already have an account';

  @override
  String get authCheckEmailAction => 'Check my email';

  @override
  String get authCheckEmailTitle => 'Check your email';

  @override
  String get authCheckEmailMessage =>
      'If the email can be registered, you will receive a link. Confirm it and then sign in. If the link page shows an error, try signing in anyway.';

  @override
  String get authGoToSignIn => 'Go to sign in';

  @override
  String get authResend => 'Resend';

  @override
  String get authResendSent =>
      'If the email can be registered, you will receive a link.';

  @override
  String get authSignOutTooltip => 'Sign out';

  @override
  String get authEmailRequired => 'Enter your email.';

  @override
  String get authEmailInvalid => 'Enter a valid email address.';

  @override
  String get authPasswordRequired => 'Enter your password.';

  @override
  String get authPasswordTooShort => 'Password must be at least 8 characters.';

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Confirm your email before signing in. Check your inbox.';

  @override
  String get authErrorRateLimit =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get authErrorWeakPassword =>
      'The password is too weak. Use at least 8 characters.';

  @override
  String get authErrorEmailInvalid => 'The email address is not valid.';

  @override
  String get authErrorEmailNotAuthorized =>
      'This email address cannot be registered.';

  @override
  String get authErrorNoConnection =>
      'No connection. Check your internet and try again.';

  @override
  String get companyCreateTitle => 'Set up your company';

  @override
  String get companyNameLabel => 'Company name';

  @override
  String get companyOwnerNameLabel => 'Your name';

  @override
  String get companyCountryLabel => 'Country';

  @override
  String get companyCreateButton => 'Create company';

  @override
  String get companyAlreadyUsingApp =>
      'If your company already uses the app, do not create another one: ask your administrator to register this email.';

  @override
  String get companyNameRequired => 'Enter the company name.';

  @override
  String get companyNameTooLong =>
      'Company name must be at most 120 characters.';

  @override
  String get companyOwnerNameRequired => 'Enter your name.';

  @override
  String get companyOwnerNameTooLong =>
      'Your name must be at most 120 characters.';

  @override
  String get companyMemberLabel => 'Name';

  @override
  String get companyRoleLabel => 'Role';

  @override
  String get companyRoleOwner => 'Owner';

  @override
  String get companyRoleAdmin => 'Administrator';

  @override
  String get companyRoleSeller => 'Seller';

  @override
  String get companyRoleWarehouse => 'Warehouse keeper';

  @override
  String get companyRoleAccountant => 'Accountant';

  @override
  String get companyLocationLabel => 'Location';

  @override
  String get companyLocationTypeLabel => 'Location type';

  @override
  String get companyLocationStore => 'Store';

  @override
  String get companyLocationWarehouse => 'Warehouse';

  @override
  String get companyCurrencyLabel => 'Currency';

  @override
  String get companyThemeDarkTooltip => 'Switch to dark mode';

  @override
  String get companyThemeLightTooltip => 'Switch to light mode';

  @override
  String get companyCountryBO => 'Bolivia';

  @override
  String get companyCountryPE => 'Peru';

  @override
  String get companyCountryCL => 'Chile';

  @override
  String get companyCountryAR => 'Argentina';

  @override
  String get companyCountryCO => 'Colombia';

  @override
  String get companyCountryEC => 'Ecuador';

  @override
  String get companyCountryPY => 'Paraguay';

  @override
  String get companyCountryUY => 'Uruguay';

  @override
  String get navPos => 'POS';

  @override
  String get navCatalog => 'Catalog';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navShipping => 'Shipping';

  @override
  String get navPurchases => 'Purchases';

  @override
  String get navComingSoon => 'Coming soon';

  @override
  String get navOpenMenu => 'Open menu';

  @override
  String get navSalesHistory => 'Sales history';

  @override
  String get navWarehouse => 'Warehouse';

  @override
  String get navMovements => 'Movements';

  @override
  String get navCount => 'Count';

  @override
  String get navCategories => 'Categories';

  @override
  String get navSuppliers => 'Suppliers';

  @override
  String get navCompany => 'Company';

  @override
  String get navUsers => 'Users';

  @override
  String get navLocations => 'Locations';

  @override
  String get navChangeTheme => 'Change theme';

  @override
  String get navSignOut => 'Sign out';
}
