import 'package:material_ui/material_ui.dart';

/// Colores semánticos de estado. Se usan solo para estados.
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.success,
    required this.warning,
    required this.error,
    required this.successLabelBackground,
    required this.successLabelForeground,
    required this.warningLabelBackground,
    required this.warningLabelForeground,
    required this.errorLabelBackground,
    required this.errorLabelForeground,
  });

  static const light = AppStatusColors(
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
    error: Color(0xFFB91C1C),
    successLabelBackground: Color(0xFF15803D),
    successLabelForeground: Color(0xFFFFFFFF),
    warningLabelBackground: Color(0xFFB45309),
    warningLabelForeground: Color(0xFFFFFFFF),
    errorLabelBackground: Color(0xFFB91C1C),
    errorLabelForeground: Color(0xFFFFFFFF),
  );

  static const dark = AppStatusColors(
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFF87171),
    successLabelBackground: Color(0xFF10B981),
    successLabelForeground: Color(0xFF0A0D12),
    warningLabelBackground: Color(0xFFF59E0B),
    warningLabelForeground: Color(0xFF0A0D12),
    errorLabelBackground: Color(0xFFEF4444),
    errorLabelForeground: Color(0xFF0A0D12),
  );

  final Color success;
  final Color warning;
  final Color error;
  final Color successLabelBackground;
  final Color successLabelForeground;
  final Color warningLabelBackground;
  final Color warningLabelForeground;
  final Color errorLabelBackground;
  final Color errorLabelForeground;

  @override
  AppStatusColors copyWith({
    Color? success,
    Color? warning,
    Color? error,
    Color? successLabelBackground,
    Color? successLabelForeground,
    Color? warningLabelBackground,
    Color? warningLabelForeground,
    Color? errorLabelBackground,
    Color? errorLabelForeground,
  }) {
    return AppStatusColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      successLabelBackground:
          successLabelBackground ?? this.successLabelBackground,
      successLabelForeground:
          successLabelForeground ?? this.successLabelForeground,
      warningLabelBackground:
          warningLabelBackground ?? this.warningLabelBackground,
      warningLabelForeground:
          warningLabelForeground ?? this.warningLabelForeground,
      errorLabelBackground: errorLabelBackground ?? this.errorLabelBackground,
      errorLabelForeground: errorLabelForeground ?? this.errorLabelForeground,
    );
  }

  @override
  AppStatusColors lerp(covariant AppStatusColors? other, double t) {
    if (other == null) return this;
    return AppStatusColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      successLabelBackground:
          Color.lerp(successLabelBackground, other.successLabelBackground, t)!,
      successLabelForeground:
          Color.lerp(successLabelForeground, other.successLabelForeground, t)!,
      warningLabelBackground:
          Color.lerp(warningLabelBackground, other.warningLabelBackground, t)!,
      warningLabelForeground:
          Color.lerp(warningLabelForeground, other.warningLabelForeground, t)!,
      errorLabelBackground:
          Color.lerp(errorLabelBackground, other.errorLabelBackground, t)!,
      errorLabelForeground:
          Color.lerp(errorLabelForeground, other.errorLabelForeground, t)!,
    );
  }
}

/// Estilos adicionales de cifras y tienda, según el ancho actual.
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.isWeb,
    required this.price,
    required this.total,
    required this.cell,
    required this.amount,
    required this.shortcut,
    required this.storeCover,
    required this.storeSection,
    required this.storeProduct,
    required this.storePriceCard,
    required this.storePriceDetail,
    required this.storeStrikethrough,
    required this.storeDescription,
    required this.storeCta,
    required this.storeLabel,
    required this.storeTrust,
  });

  final bool isWeb;
  final TextStyle price;
  final TextStyle total;
  final TextStyle cell;
  final TextStyle amount;
  final TextStyle shortcut;
  final TextStyle storeCover;
  final TextStyle storeSection;
  final TextStyle storeProduct;
  final TextStyle storePriceCard;
  final TextStyle storePriceDetail;
  final TextStyle storeStrikethrough;
  final TextStyle storeDescription;
  final TextStyle storeCta;
  final TextStyle storeLabel;
  final TextStyle storeTrust;

  @override
  AppTextStyles copyWith({
    bool? isWeb,
    TextStyle? price,
    TextStyle? total,
    TextStyle? cell,
    TextStyle? amount,
    TextStyle? shortcut,
    TextStyle? storeCover,
    TextStyle? storeSection,
    TextStyle? storeProduct,
    TextStyle? storePriceCard,
    TextStyle? storePriceDetail,
    TextStyle? storeStrikethrough,
    TextStyle? storeDescription,
    TextStyle? storeCta,
    TextStyle? storeLabel,
    TextStyle? storeTrust,
  }) {
    return AppTextStyles(
      isWeb: isWeb ?? this.isWeb,
      price: price ?? this.price,
      total: total ?? this.total,
      cell: cell ?? this.cell,
      amount: amount ?? this.amount,
      shortcut: shortcut ?? this.shortcut,
      storeCover: storeCover ?? this.storeCover,
      storeSection: storeSection ?? this.storeSection,
      storeProduct: storeProduct ?? this.storeProduct,
      storePriceCard: storePriceCard ?? this.storePriceCard,
      storePriceDetail: storePriceDetail ?? this.storePriceDetail,
      storeStrikethrough: storeStrikethrough ?? this.storeStrikethrough,
      storeDescription: storeDescription ?? this.storeDescription,
      storeCta: storeCta ?? this.storeCta,
      storeLabel: storeLabel ?? this.storeLabel,
      storeTrust: storeTrust ?? this.storeTrust,
    );
  }

  @override
  AppTextStyles lerp(covariant AppTextStyles? other, double t) {
    if (other == null) return this;
    return AppTextStyles(
      isWeb: t < 0.5 ? isWeb : other.isWeb,
      price: TextStyle.lerp(price, other.price, t)!,
      total: TextStyle.lerp(total, other.total, t)!,
      cell: TextStyle.lerp(cell, other.cell, t)!,
      amount: TextStyle.lerp(amount, other.amount, t)!,
      shortcut: TextStyle.lerp(shortcut, other.shortcut, t)!,
      storeCover: TextStyle.lerp(storeCover, other.storeCover, t)!,
      storeSection: TextStyle.lerp(storeSection, other.storeSection, t)!,
      storeProduct: TextStyle.lerp(storeProduct, other.storeProduct, t)!,
      storePriceCard: TextStyle.lerp(storePriceCard, other.storePriceCard, t)!,
      storePriceDetail: TextStyle.lerp(
        storePriceDetail,
        other.storePriceDetail,
        t,
      )!,
      storeStrikethrough: TextStyle.lerp(
        storeStrikethrough,
        other.storeStrikethrough,
        t,
      )!,
      storeDescription: TextStyle.lerp(
        storeDescription,
        other.storeDescription,
        t,
      )!,
      storeCta: TextStyle.lerp(storeCta, other.storeCta, t)!,
      storeLabel: TextStyle.lerp(storeLabel, other.storeLabel, t)!,
      storeTrust: TextStyle.lerp(storeTrust, other.storeTrust, t)!,
    );
  }
}

/// Único lugar con colores de la app.
class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'Montserrat';

  /// Color de marca. Único lugar donde se define.
  static const Color brand = Color(0xFF2563EB);

  /// Ancho a partir del cual se usa el TextTheme web.
  static const double webBreakpoint = 600;

  static const Color _white = Color(0xFFFFFFFF);
  static const Color _darkOnPrimary = Color(0xFF0A0D12);

  // Paleta clara.
  static const Color _lightBackground = Color(0xFFF8FAFC);
  static const Color _lightElevated = Color(0xFFFFFFFF);
  static const Color _lightOverlay = Color(0xFFFFFFFF);
  static const Color _lightSubtleBorder = Color(0xFFE2E8F0);
  static const Color _lightText = Color(0xFF0F172A);
  static const Color _lightSecondaryText = Color(0xFF475569);
  static const Color _lightAccent = Color(0xFF2563EB);

  // Paleta oscura.
  static const Color _darkBackground = Color(0xFF0A0D12);
  static const Color _darkElevated = Color(0xFF121821);
  static const Color _darkOverlay = Color(0xFF192230);
  static const Color _darkSubtleBorder = Color(0xFF243044);
  static const Color _darkText = Color(0xFFF1F5F9);
  static const Color _darkSecondaryText = Color(0xFF94A3B8);
  static const Color _darkAccent = Color(0xFF60A5FA);

  // Bordes de campos y controles.
  static const Color _controlBorder = Color(0xFF64748B);

  static const TextStyle tabularFigures = TextStyle(
    fontFamily: fontFamily,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static final ThemeData light = _buildTheme(
    brightness: Brightness.light,
    background: _lightBackground,
    elevated: _lightElevated,
    overlay: _lightOverlay,
    subtleBorder: _lightSubtleBorder,
    text: _lightText,
    secondaryText: _lightSecondaryText,
    accent: _lightAccent,
    onAccent: _white,
    statusColors: AppStatusColors.light,
    isWeb: false,
  );

  static final ThemeData dark = _buildTheme(
    brightness: Brightness.dark,
    background: _darkBackground,
    elevated: _darkElevated,
    overlay: _darkOverlay,
    subtleBorder: _darkSubtleBorder,
    text: _darkText,
    secondaryText: _darkSecondaryText,
    accent: _darkAccent,
    onAccent: _darkOnPrimary,
    statusColors: AppStatusColors.dark,
    isWeb: false,
  );

  static final ThemeData lightWeb = _buildTheme(
    brightness: Brightness.light,
    background: _lightBackground,
    elevated: _lightElevated,
    overlay: _lightOverlay,
    subtleBorder: _lightSubtleBorder,
    text: _lightText,
    secondaryText: _lightSecondaryText,
    accent: _lightAccent,
    onAccent: _white,
    statusColors: AppStatusColors.light,
    isWeb: true,
  );

  static final ThemeData darkWeb = _buildTheme(
    brightness: Brightness.dark,
    background: _darkBackground,
    elevated: _darkElevated,
    overlay: _darkOverlay,
    subtleBorder: _darkSubtleBorder,
    text: _darkText,
    secondaryText: _darkSecondaryText,
    accent: _darkAccent,
    onAccent: _darkOnPrimary,
    statusColors: AppStatusColors.dark,
    isWeb: true,
  );

  static ThemeData lightForWidth(double width) {
    return width >= webBreakpoint ? lightWeb : light;
  }

  static ThemeData darkForWidth(double width) {
    return width >= webBreakpoint ? darkWeb : dark;
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color background,
    required Color elevated,
    required Color overlay,
    required Color subtleBorder,
    required Color text,
    required Color secondaryText,
    required Color accent,
    required Color onAccent,
    required AppStatusColors statusColors,
    required bool isWeb,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: onAccent,
      primaryContainer: accent,
      onPrimaryContainer: onAccent,
      secondary: accent,
      onSecondary: onAccent,
      secondaryContainer: accent,
      onSecondaryContainer: onAccent,
      tertiary: accent,
      onTertiary: onAccent,
      error: statusColors.error,
      onError: statusColors.errorLabelForeground,
      errorContainer: statusColors.errorLabelBackground,
      onErrorContainer: statusColors.errorLabelForeground,
      surface: elevated,
      onSurface: text,
      onSurfaceVariant: secondaryText,
      outline: _controlBorder,
      outlineVariant: subtleBorder,
    );

    final textTheme = _buildTextTheme(
      text: text,
      secondaryText: secondaryText,
      isWeb: isWeb,
    );
    final extraStyles = _buildExtraStyles(
      text: text,
      secondaryText: secondaryText,
      isWeb: isWeb,
    );

    const minButtonSize = Size(48, 48);
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      focusColor: accent,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      iconTheme: IconThemeData(color: text),
      dividerTheme: DividerThemeData(color: subtleBorder, thickness: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: elevated,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: elevated,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: elevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: subtleBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: overlay,
        surfaceTintColor: overlay,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: overlay,
        surfaceTintColor: overlay,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: overlay,
        modalBackgroundColor: overlay,
        surfaceTintColor: overlay,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(minButtonSize),
          backgroundColor: const WidgetStatePropertyAll(brand),
          foregroundColor: const WidgetStatePropertyAll(_white),
          shape: const WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(minButtonSize),
          foregroundColor: WidgetStatePropertyAll(accent),
          side: WidgetStatePropertyAll(BorderSide(color: _controlBorder)),
          shape: const WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(minButtonSize),
          foregroundColor: WidgetStatePropertyAll(accent),
          shape: const WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevated,
        labelStyle: TextStyle(color: secondaryText),
        floatingLabelStyle: TextStyle(color: accent),
        hintStyle: TextStyle(color: secondaryText),
        helperStyle: TextStyle(color: secondaryText),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: const BorderSide(color: _controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: const BorderSide(color: _controlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: statusColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: statusColors.error, width: 2),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withAlpha(0x40),
        selectionHandleColor: accent,
      ),
      extensions: <ThemeExtension<dynamic>>[statusColors, extraStyles],
    );
  }

  static TextTheme _buildTextTheme({
    required Color text,
    required Color secondaryText,
    required bool isWeb,
  }) {
    TextStyle style({
      required double size,
      required FontWeight weight,
      double? height,
      double? letterSpacing,
      Color? color,
      bool tabular = false,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: weight,
        fontStyle: FontStyle.normal,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? text,
        fontFeatures: tabular ? [FontFeature.tabularFigures()] : null,
      );
    }

    if (isWeb) {
      return TextTheme(
        displayLarge: style(size: 52, weight: FontWeight.w700, height: 1.12),
        displayMedium: style(size: 42, weight: FontWeight.w700, height: 1.16),
        displaySmall: style(size: 34, weight: FontWeight.w700, height: 1.22),
        headlineLarge: style(size: 30, weight: FontWeight.w700, height: 1.2),
        headlineMedium: style(size: 26, weight: FontWeight.w700, height: 1.2),
        headlineSmall: style(
          size: 26,
          weight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.52,
        ),
        titleLarge: style(size: 22, weight: FontWeight.w600, height: 1.2),
        titleMedium: style(size: 18, weight: FontWeight.w600, height: 1.25),
        titleSmall: style(size: 16, weight: FontWeight.w600, height: 1.25),
        bodyLarge: style(size: 15, weight: FontWeight.w400, height: 1.45),
        bodyMedium: style(size: 14, weight: FontWeight.w400, height: 1.45),
        bodySmall: style(
          size: 12,
          weight: FontWeight.w400,
          height: 1.4,
          color: secondaryText,
        ),
        labelLarge: style(size: 15, weight: FontWeight.w600),
        labelMedium: style(size: 12, weight: FontWeight.w600),
        labelSmall: style(
          size: 12,
          weight: FontWeight.w600,
          color: secondaryText,
          tabular: true,
        ),
      );
    }

    return TextTheme(
      displayLarge: style(size: 57, weight: FontWeight.w700, height: 1.12),
      displayMedium: style(size: 45, weight: FontWeight.w700, height: 1.16),
      displaySmall: style(size: 36, weight: FontWeight.w700, height: 1.22),
      headlineLarge: style(size: 32, weight: FontWeight.w700, height: 1.2),
      headlineMedium: style(size: 28, weight: FontWeight.w700, height: 1.2),
      headlineSmall: style(
        size: 24,
        weight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.48,
      ),
      titleLarge: style(size: 22, weight: FontWeight.w600, height: 1.2),
      titleMedium: style(size: 18, weight: FontWeight.w600, height: 1.25),
      titleSmall: style(size: 16, weight: FontWeight.w600, height: 1.25),
      bodyLarge: style(size: 16, weight: FontWeight.w400, height: 1.5),
      bodyMedium: style(size: 15, weight: FontWeight.w400, height: 1.45),
      bodySmall: style(
        size: 12,
        weight: FontWeight.w400,
        height: 1.4,
        color: secondaryText,
      ),
      labelLarge: style(size: 16, weight: FontWeight.w600),
      labelMedium: style(size: 13, weight: FontWeight.w500),
      labelSmall: style(
        size: 12,
        weight: FontWeight.w600,
        color: secondaryText,
        tabular: true,
      ),
    );
  }

  static AppTextStyles _buildExtraStyles({
    required Color text,
    required Color secondaryText,
    required bool isWeb,
  }) {
    TextStyle style({
      required double size,
      required FontWeight weight,
      double? height,
      Color? color,
      bool tabular = false,
      TextDecoration? decoration,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: weight,
        fontStyle: FontStyle.normal,
        height: height,
        color: color ?? text,
        decoration: decoration,
        fontFeatures: tabular ? [FontFeature.tabularFigures()] : null,
      );
    }

    return AppTextStyles(
      isWeb: isWeb,
      price: style(
        size: 16,
        weight: FontWeight.w600,
        color: text,
        tabular: true,
      ),
      total: style(
        size: 24,
        weight: FontWeight.w600,
        color: text,
        tabular: true,
      ),
      cell: style(
        size: 14,
        weight: FontWeight.w400,
        height: 1.4,
        color: text,
      ),
      amount: style(
        size: 14,
        weight: FontWeight.w600,
        color: text,
        tabular: true,
      ),
      shortcut: style(
        size: 12,
        weight: FontWeight.w500,
        color: text,
      ),
      storeCover: style(
        size: isWeb ? 40 : 28,
        weight: FontWeight.w700,
        height: 1.15,
        color: text,
      ),
      storeSection: style(
        size: isWeb ? 24 : 22,
        weight: FontWeight.w600,
        color: text,
      ),
      storeProduct: style(
        size: isWeb ? 18 : 16,
        weight: FontWeight.w500,
        color: text,
      ),
      storePriceCard: style(
        size: isWeb ? 18 : 16,
        weight: FontWeight.w600,
        color: text,
        tabular: true,
      ),
      storePriceDetail: style(
        size: isWeb ? 20 : 18,
        weight: FontWeight.w600,
        color: text,
        tabular: true,
      ),
      storeStrikethrough: style(
        size: 14,
        weight: FontWeight.w400,
        color: secondaryText,
        tabular: true,
        decoration: TextDecoration.lineThrough,
      ),
      storeDescription: style(
        size: isWeb ? 16 : 15,
        weight: FontWeight.w400,
        color: text,
      ),
      storeCta: style(
        size: isWeb ? 16 : 15,
        weight: FontWeight.w600,
        color: text,
      ),
      storeLabel: style(
        size: 12,
        weight: FontWeight.w600,
        color: text,
      ),
      storeTrust: style(
        size: isWeb ? 14 : 13,
        weight: FontWeight.w400,
        color: text,
      ),
    );
  }
}
