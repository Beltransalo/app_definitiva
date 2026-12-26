// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Punto de venta';

  @override
  String get commonAccept => 'Aceptar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonSearch => 'Buscar';

  @override
  String get commonLoading => 'Cargando...';

  @override
  String get configErrorTitle => 'Configuración incompleta';

  @override
  String get configErrorMessage =>
      'Faltan SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY. Ejecuta la app con --dart-define-from-file=.env.';

  @override
  String get commonError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get notFoundTitle => 'Página no encontrada';

  @override
  String get notFoundMessage =>
      'La dirección que buscaste no existe o fue movida.';

  @override
  String get notFoundGoHome => 'Volver al inicio';

  @override
  String get statesSectionTitle => 'Estados comunes';

  @override
  String get stateEmptyTitle => 'Sin productos';

  @override
  String get stateEmptyMessage => 'Cuando agregues productos aparecerán aquí.';
}
