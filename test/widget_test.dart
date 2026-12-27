import 'dart:math' as math;

import 'package:app_definitiva/core/router/app_router.dart';
import 'package:app_definitiva/core/theme/app_theme.dart';
import 'package:app_definitiva/core/theme/theme_mode_provider.dart';
import 'package:app_definitiva/core/theme/theme_preview_screen.dart';
import 'package:app_definitiva/core/widgets/state_views.dart';
import 'package:app_definitiva/features/auth/data/auth_repository.dart';
import 'package:app_definitiva/l10n/app_localizations.dart';
import 'package:app_definitiva/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';

double _channel(double value) {
  return value <= 0.04045
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
}

double _luminance(Color color) {
  return 0.2126 * _channel(color.r) +
      0.7152 * _channel(color.g) +
      0.0722 * _channel(color.b);
}

double _contrast(Color first, Color second) {
  final a = _luminance(first);
  final b = _luminance(second);
  final lighter = math.max(a, b);
  final darker = math.min(a, b);
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectContrast(
  Color foreground,
  Color background,
  double minimum,
  String label,
) {
  final ratio = _contrast(foreground, background);
  expect(
    ratio,
    greaterThanOrEqualTo(minimum),
    reason: '$label: contraste ${ratio.toStringAsFixed(2)} < $minimum',
  );
}

bool _hasTabularFigures(TextStyle? style) {
  return style?.fontFeatures?.any((feature) => feature.feature == 'tnum') ??
      false;
}

Widget _withLocalizations(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    locale: const Locale('es'),
    theme: theme ?? AppTheme.light,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

void main() {
  group('tema según docs/diseno.md', () {
    test('marca y acentos pedidos', () {
      expect(AppTheme.brand, const Color(0xFF2563EB));
      expect(AppTheme.light.colorScheme.primary, const Color(0xFF2563EB));
      expect(AppTheme.dark.colorScheme.primary, const Color(0xFF60A5FA));
      expect(AppTheme.light.colorScheme.secondary, const Color(0xFF2563EB));
      expect(AppTheme.dark.colorScheme.secondary, const Color(0xFF60A5FA));

      final darkStatus = AppTheme.dark.extension<AppStatusColors>()!;
      expect(darkStatus.error, const Color(0xFFF87171));
      expect(darkStatus.errorLabelBackground, const Color(0xFFEF4444));
      expect(darkStatus.errorLabelForeground, const Color(0xFF0A0D12));
    });

    test('tipografía móvil y web', () {
      final mobile = AppTheme.light.textTheme;
      expect(mobile.bodyMedium?.fontFamily, 'Montserrat');
      expect(mobile.headlineSmall?.fontSize, 24);
      expect(mobile.headlineSmall?.fontWeight, FontWeight.w600);
      expect(mobile.headlineSmall?.height, 1.2);
      expect(mobile.headlineSmall?.letterSpacing, -0.48);
      expect(mobile.titleMedium?.fontSize, 18);
      expect(mobile.titleMedium?.fontWeight, FontWeight.w600);
      expect(mobile.titleMedium?.height, 1.25);
      expect(mobile.bodyLarge?.fontSize, 16);
      expect(mobile.bodyLarge?.fontWeight, FontWeight.w400);
      expect(mobile.bodyLarge?.height, 1.5);
      expect(mobile.bodyMedium?.fontSize, 15);
      expect(mobile.bodyMedium?.fontWeight, FontWeight.w400);
      expect(mobile.bodyMedium?.height, 1.45);
      expect(mobile.labelLarge?.fontSize, 16);
      expect(mobile.labelLarge?.fontWeight, FontWeight.w600);
      expect(mobile.labelMedium?.fontSize, 13);
      expect(mobile.labelMedium?.fontWeight, FontWeight.w500);
      expect(mobile.labelSmall?.fontSize, 12);
      expect(mobile.labelSmall?.fontWeight, FontWeight.w600);

      final web = AppTheme.lightWeb.textTheme;
      expect(web.bodyMedium?.fontFamily, 'Montserrat');
      expect(web.headlineSmall?.fontSize, 26);
      expect(web.headlineSmall?.fontWeight, FontWeight.w600);
      expect(web.headlineSmall?.height, 1.2);
      expect(web.headlineSmall?.letterSpacing, -0.52);
      expect(web.titleMedium?.fontSize, 18);
      expect(web.titleMedium?.fontWeight, FontWeight.w600);
      expect(web.titleMedium?.height, 1.25);
      expect(web.bodyLarge?.fontSize, 15);
      expect(web.bodyLarge?.fontWeight, FontWeight.w400);
      expect(web.bodyLarge?.height, 1.45);
      expect(web.bodyMedium?.fontSize, 14);
      expect(web.bodyMedium?.fontWeight, FontWeight.w400);
      expect(web.bodyMedium?.height, 1.45);
      expect(web.labelLarge?.fontSize, 15);
      expect(web.labelLarge?.fontWeight, FontWeight.w600);
      expect(web.labelMedium?.fontSize, 12);
      expect(web.labelMedium?.fontWeight, FontWeight.w600);
      expect(web.labelSmall?.fontSize, 12);
      expect(web.labelSmall?.fontWeight, FontWeight.w600);

      final mobileStyles = AppTheme.light.extension<AppTextStyles>()!;
      expect(mobileStyles.price.fontSize, 16);
      expect(mobileStyles.price.fontWeight, FontWeight.w600);
      expect(mobileStyles.total.fontSize, 24);
      expect(mobileStyles.total.fontWeight, FontWeight.w600);
      expect(_hasTabularFigures(mobileStyles.price), isTrue);
      expect(_hasTabularFigures(mobileStyles.total), isTrue);

      final webStyles = AppTheme.lightWeb.extension<AppTextStyles>()!;
      expect(webStyles.cell.fontSize, 14);
      expect(webStyles.cell.fontWeight, FontWeight.w400);
      expect(webStyles.amount.fontSize, 14);
      expect(webStyles.amount.fontWeight, FontWeight.w600);
      expect(webStyles.shortcut.fontSize, 12);
      expect(webStyles.shortcut.fontWeight, FontWeight.w500);
      expect(_hasTabularFigures(webStyles.amount), isTrue);
    });

    test('estilos de tienda móvil y escritorio', () {
      final mobile = AppTheme.light.extension<AppTextStyles>()!;
      expect(mobile.storeCover.fontSize, 28);
      expect(mobile.storeCover.fontWeight, FontWeight.w700);
      expect(mobile.storeCover.height, 1.15);
      expect(mobile.storeSection.fontSize, 22);
      expect(mobile.storeSection.fontWeight, FontWeight.w600);
      expect(mobile.storeProduct.fontSize, 16);
      expect(mobile.storeProduct.fontWeight, FontWeight.w500);
      expect(mobile.storePriceCard.fontSize, 16);
      expect(mobile.storePriceCard.fontWeight, FontWeight.w600);
      expect(mobile.storePriceDetail.fontSize, 18);
      expect(mobile.storePriceDetail.fontWeight, FontWeight.w600);
      expect(mobile.storeStrikethrough.fontSize, 14);
      expect(mobile.storeStrikethrough.fontWeight, FontWeight.w400);
      expect(mobile.storeStrikethrough.decoration, TextDecoration.lineThrough);
      expect(
        mobile.storeStrikethrough.color,
        AppTheme.light.colorScheme.onSurfaceVariant,
      );
      expect(mobile.storeDescription.fontSize, 15);
      expect(mobile.storeDescription.fontWeight, FontWeight.w400);
      expect(mobile.storeCta.fontSize, 15);
      expect(mobile.storeCta.fontWeight, FontWeight.w600);
      expect(mobile.storeLabel.fontSize, 12);
      expect(mobile.storeLabel.fontWeight, FontWeight.w600);
      expect(mobile.storeTrust.fontSize, 13);
      expect(mobile.storeTrust.fontWeight, FontWeight.w400);

      final web = AppTheme.lightWeb.extension<AppTextStyles>()!;
      expect(web.storeCover.fontSize, 40);
      expect(web.storeSection.fontSize, 24);
      expect(web.storeProduct.fontSize, 18);
      expect(web.storePriceCard.fontSize, 18);
      expect(web.storePriceDetail.fontSize, 20);
      expect(web.storeDescription.fontSize, 16);
      expect(web.storeCta.fontSize, 16);
      expect(web.storeTrust.fontSize, 14);

      for (final style in [
        mobile.storePriceCard,
        mobile.storePriceDetail,
        mobile.storeStrikethrough,
        web.storePriceCard,
        web.storePriceDetail,
        web.storeStrikethrough,
      ]) {
        expect(_hasTabularFigures(style), isTrue);
      }
      for (final styles in [mobile, web]) {
        for (final style in [
          styles.price,
          styles.total,
          styles.cell,
          styles.amount,
          styles.shortcut,
          styles.storeCover,
          styles.storeSection,
          styles.storeProduct,
          styles.storePriceCard,
          styles.storePriceDetail,
          styles.storeStrikethrough,
          styles.storeDescription,
          styles.storeCta,
          styles.storeLabel,
          styles.storeTrust,
        ]) {
          expect(style.fontFamily, 'Montserrat');
          expect(style.fontStyle, FontStyle.normal);
          expect(style.fontSize, greaterThanOrEqualTo(12));
          expect(
            style.fontWeight?.value,
            greaterThanOrEqualTo(FontWeight.w400.value),
          );
        }
      }
    });

    test('botón relleno usa marca, texto blanco y alto mínimo 48', () {
      for (final theme in [
        AppTheme.light,
        AppTheme.dark,
        AppTheme.lightWeb,
        AppTheme.darkWeb,
      ]) {
        final style = theme.filledButtonTheme.style!;
        final background = style.backgroundColor?.resolve(<WidgetState>{});
        final foreground = style.foregroundColor?.resolve(<WidgetState>{});
        final minimumSize = style.minimumSize?.resolve(<WidgetState>{});
        expect(background, AppTheme.brand);
        expect(foreground, const Color(0xFFFFFFFF));
        expect(minimumSize?.height, greaterThanOrEqualTo(48));
        expect(minimumSize?.width, greaterThanOrEqualTo(48));
      }
    });
  });

  group('contraste del tema', () {
    final themes = <String, ThemeData>{
      'claro móvil': AppTheme.light,
      'oscuro móvil': AppTheme.dark,
      'claro web': AppTheme.lightWeb,
      'oscuro web': AppTheme.darkWeb,
    };

    for (final entry in themes.entries) {
      final mode = entry.key;
      final theme = entry.value;
      final scheme = theme.colorScheme;
      final status = theme.extension<AppStatusColors>()!;

      final backgrounds = <String, Color>{
        'fondo': theme.scaffoldBackgroundColor,
        'surface': scheme.surface,
      };

      test('$mode: texto y estados cumplen 4.5:1', () {
        for (final bgEntry in backgrounds.entries) {
          final bgName = bgEntry.key;
          final bg = bgEntry.value;

          _expectContrast(
            scheme.onSurface,
            bg,
            4.5,
            '$mode texto principal sobre $bgName',
          );
          _expectContrast(
            scheme.onSurfaceVariant,
            bg,
            4.5,
            '$mode texto secundario sobre $bgName',
          );
          _expectContrast(
            scheme.secondary,
            bg,
            4.5,
            '$mode acento/enlace sobre $bgName',
          );
          _expectContrast(
            scheme.error,
            bg,
            4.5,
            '$mode error sobre $bgName',
          );
          _expectContrast(
            status.success,
            bg,
            4.5,
            '$mode éxito sobre $bgName',
          );
          _expectContrast(
            status.warning,
            bg,
            4.5,
            '$mode alerta sobre $bgName',
          );
          _expectContrast(
            status.error,
            bg,
            4.5,
            '$mode error de estado sobre $bgName',
          );
        }
      });

      test('$mode: bordes de controles y foco cumplen 3:1', () {
        for (final bgEntry in backgrounds.entries) {
          final bgName = bgEntry.key;
          final bg = bgEntry.value;

          _expectContrast(
            scheme.outline,
            bg,
            3,
            '$mode borde de campos sobre $bgName',
          );
          _expectContrast(
            scheme.secondary,
            bg,
            3,
            '$mode foco sobre $bgName',
          );
        }
      });

      test('$mode: botón primario blanco cumple 4.5:1', () {
        _expectContrast(
          const Color(0xFFFFFFFF),
          AppTheme.brand,
          4.5,
          '$mode texto blanco sobre botón primario',
        );
        _expectContrast(
          scheme.onPrimary,
          scheme.primary,
          4.5,
          '$mode onPrimary sobre primary',
        );
      });

      test('$mode: etiquetas de estado cumplen 4.5:1', () {
        _expectContrast(
          status.successLabelForeground,
          status.successLabelBackground,
          4.5,
          '$mode etiqueta éxito',
        );
        _expectContrast(
          status.warningLabelForeground,
          status.warningLabelBackground,
          4.5,
          '$mode etiqueta alerta',
        );
        _expectContrast(
          status.errorLabelForeground,
          status.errorLabelBackground,
          4.5,
          '$mode etiqueta error',
        );
      });
    }
  });

  group('muestra del tema', () {
    testWidgets('arranca en claro aunque el sistema esté en oscuro', (
      tester,
    ) async {
      tester.binding.platformDispatcher.platformBrightnessTestValue =
          Brightness.dark;
      addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
      );

      final fake = FakeAuthRepository(signedIn: true);
      addTearDown(fake.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(fake)],
          child: const MyApp(),
        ),
      );
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MyApp)),
        listen: false,
      );
      container.read(routerProvider).go('/tema');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(ThemePreviewScreen));
      expect(Theme.of(context).brightness, Brightness.light);
      expect(find.byType(FilledButton), findsNWidgets(2));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
      expect(find.byType(IconButton), findsNWidgets(2));
    });

    testWidgets('el botón alterna entre claro y oscuro', (tester) async {
      final fake = FakeAuthRepository(signedIn: true);
      addTearDown(fake.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(fake)],
          child: const MyApp(),
        ),
      );
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MyApp)),
        listen: false,
      );
      container.read(routerProvider).go('/tema');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final context = tester.element(find.byType(ThemePreviewScreen));
      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(Theme.of(context).brightness, Brightness.light);

      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.wb_sunny_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(Theme.of(context).brightness, Brightness.light);
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    });

    testWidgets('cambia la tipografía al redimensionar de móvil a web', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final fake = FakeAuthRepository(signedIn: true);
      addTearDown(fake.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(fake)],
          child: const MyApp(),
        ),
      );
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MyApp)),
        listen: false,
      );
      container.read(routerProvider).go('/tema');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final context = tester.element(find.byType(ThemePreviewScreen));
      expect(Theme.of(context).textTheme.headlineSmall?.fontSize, 24);
      expect(find.textContaining('precio'), findsWidgets);
      expect(find.textContaining('tienda · portada'), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(900, 900));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final webContext = tester.element(find.byType(ThemePreviewScreen));
      expect(Theme.of(webContext).textTheme.headlineSmall?.fontSize, 26);
      expect(find.textContaining('monto'), findsWidgets);
      expect(find.textContaining('tienda · portada'), findsOneWidget);
    });

    testWidgets('se dibuja en modo claro sin excepciones', (tester) async {
      await tester.pumpWidget(
        _withLocalizations(
          ThemePreviewScreen(isDark: false, onToggleTheme: () {}),
          theme: AppTheme.light,
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(FilledButton), findsNWidgets(2));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('se dibuja en modo oscuro sin excepciones', (tester) async {
      await tester.pumpWidget(
        _withLocalizations(
          ThemePreviewScreen(isDark: true, onToggleTheme: () {}),
          theme: AppTheme.dark,
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(FilledButton), findsNWidgets(2));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });
  });

  group('estados comunes', () {
    testWidgets('LoadingView se muestra con pump', (tester) async {
      await tester.pumpWidget(
        _withLocalizations(const Scaffold(body: LoadingView())),
      );
      await tester.pump();

      expect(find.byType(LoadingView), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Cargando...'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EmptyView muestra icono, título, mensaje y acción',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _withLocalizations(
          Scaffold(
            body: EmptyView(
              icon: Icons.inventory_2_outlined,
              title: 'Sin productos',
              message: 'Agrega uno para verlo aquí.',
              action: FilledButton(
                onPressed: () => tapped = true,
                child: const Text('Agregar'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
      expect(find.text('Sin productos'), findsOneWidget);
      expect(find.text('Agrega uno para verlo aquí.'), findsOneWidget);
      await tester.tap(find.text('Agregar'));
      await tester.pump();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ErrorView muestra mensaje y reintenta', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        _withLocalizations(
          Scaffold(
            body: ErrorView(onRetry: () => retries++),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Algo salió mal. Inténtalo de nuevo.'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      expect(retries, 1);
      expect(tester.takeException(), isNull);
    });
  });
}
