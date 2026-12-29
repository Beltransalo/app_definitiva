import 'package:app_definitiva/features/auth/data/auth_repository.dart';
import 'package:app_definitiva/features/company/data/company_repository.dart';
import 'package:app_definitiva/features/company/presentation/home_screen.dart';
import 'package:app_definitiva/features/auth/presentation/check_email_screen.dart';
import 'package:app_definitiva/features/auth/presentation/sign_in_screen.dart';
import 'package:app_definitiva/features/auth/presentation/sign_up_screen.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:app_definitiva/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'fake_auth_repository.dart';
import 'fake_company_repository.dart';

const _membership = Membership(
  companyName: 'Empresa de prueba',
  countryCode: 'BO',
  currency: 'BOB',
  memberName: 'Persona de prueba',
  role: 'propietario',
  locationName: 'Almacén principal',
  locationType: 'almacen',
);

Widget _app(FakeAuthRepository fake, {bool? googleSignInAvailable}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(fake),
      companyRepositoryProvider.overrideWithValue(
        FakeCompanyRepository(membership: _membership),
      ),
      if (googleSignInAvailable != null)
        googleSignInAvailableProvider.overrideWithValue(googleSignInAvailable),
    ],
    child: const MyApp(),
  );
}

Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

AppLocalizations _l10n(WidgetTester tester) {
  return AppLocalizations.of(tester.element(find.byType(Scaffold).first));
}

void main() {
  testWidgets('sin sesión muestra ingresar', (tester) async {
    final fake = FakeAuthRepository();
    addTearDown(fake.dispose);

    await tester.pumpWidget(_app(fake));
    await _pumpRoute(tester);

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(SignUpScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('contraseña de 7 no llama signUp', (tester) async {
    final fake = FakeAuthRepository();
    addTearDown(fake.dispose);

    await tester.pumpWidget(_app(fake));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);
    await tester.tap(
      find.widgetWithText(TextButton, l10n.authCreateAccountButton),
    );
    await _pumpRoute(tester);
    expect(find.byType(SignUpScreen), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'persona@example.com');
    await tester.enterText(fields.at(1), '1234567');
    await tester.tap(
      find.widgetWithText(FilledButton, l10n.authCreateAccountButton),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(fake.calls, isNot(contains('signUp')));
    expect(find.text(l10n.authPasswordTooShort), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registro correcto va a revisar correo', (tester) async {
    final fake = FakeAuthRepository();
    addTearDown(fake.dispose);

    await tester.pumpWidget(_app(fake));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);
    await tester.tap(
      find.widgetWithText(TextButton, l10n.authCreateAccountButton),
    );
    await _pumpRoute(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '  persona@example.com  ');
    await tester.enterText(fields.at(1), '12345678');
    await tester.tap(
      find.widgetWithText(FilledButton, l10n.authCreateAccountButton),
    );
    await _pumpRoute(tester);

    expect(fake.calls, contains('signUp'));
    expect(fake.lastEmail, 'persona@example.com');
    expect(find.byType(CheckEmailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('user_already_exists también va a revisar correo', (
    tester,
  ) async {
    final fake = FakeAuthRepository();
    addTearDown(fake.dispose);
    fake.signUpError = AuthException(
      'User already exists',
      code: 'user_already_exists',
    );

    await tester.pumpWidget(_app(fake));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);
    await tester.tap(
      find.widgetWithText(TextButton, l10n.authCreateAccountButton),
    );
    await _pumpRoute(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'persona@example.com');
    await tester.enterText(fields.at(1), '12345678');
    await tester.tap(
      find.widgetWithText(FilledButton, l10n.authCreateAccountButton),
    );
    await _pumpRoute(tester);

    expect(fake.calls, contains('signUp'));
    expect(find.byType(CheckEmailScreen), findsOneWidget);
    expect(find.text(l10n.authErrorInvalidCredentials), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('credenciales malas muestran su mensaje', (tester) async {
    final fake = FakeAuthRepository();
    addTearDown(fake.dispose);
    fake.signInError = AuthException(
      'Invalid credentials',
      code: 'invalid_credentials',
    );

    await tester.pumpWidget(_app(fake));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'persona@example.com');
    await tester.enterText(fields.at(1), 'password123');
    await tester.tap(
      find.widgetWithText(FilledButton, l10n.authSignInButton),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(l10n.authErrorInvalidCredentials), findsOneWidget);
    expect(fake.isSignedIn, isFalse);
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cerrar sesión vuelve a ingresar', (tester) async {
    final fake = FakeAuthRepository(signedIn: true);
    addTearDown(fake.dispose);

    await tester.pumpWidget(_app(fake));
    await _pumpRoute(tester);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await _pumpRoute(tester);
    await tester.tap(find.byIcon(Icons.logout_outlined));
    await _pumpRoute(tester);

    expect(fake.calls, contains('signOut'));
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Google aparece y llama signInWithGoogle', (tester) async {
    final fake = FakeAuthRepository();
    addTearDown(fake.dispose);

    await tester.pumpWidget(_app(fake, googleSignInAvailable: true));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    expect(find.text(l10n.authContinueWithGoogle), findsOneWidget);
    await tester.tap(find.text(l10n.authContinueWithGoogle));
    await _pumpRoute(tester);

    expect(fake.calls, contains('signInWithGoogle'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Google no aparece si no está disponible', (tester) async {
    final fake = FakeAuthRepository();
    addTearDown(fake.dispose);

    await tester.pumpWidget(_app(fake, googleSignInAvailable: false));
    await _pumpRoute(tester);
    final l10n = _l10n(tester);

    expect(find.text(l10n.authContinueWithGoogle), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
