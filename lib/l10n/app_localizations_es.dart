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

  @override
  String get authSignInTitle => 'Iniciar sesión';

  @override
  String get authSignUpTitle => 'Crear cuenta';

  @override
  String get authEmailLabel => 'Correo electrónico';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authShowPassword => 'Mostrar contraseña';

  @override
  String get authHidePassword => 'Ocultar contraseña';

  @override
  String get authSignInButton => 'Ingresar';

  @override
  String get authContinueWithGoogle => 'Continuar con Google';

  @override
  String get authCreateAccountButton => 'Crear cuenta';

  @override
  String get authHaveAccount => 'Ya tengo cuenta';

  @override
  String get authCheckEmailAction => 'Revisar mi correo';

  @override
  String get authCheckEmailTitle => 'Revisa tu correo';

  @override
  String get authCheckEmailMessage =>
      'Si el correo puede registrarse, recibirás un enlace. Confírmalo y luego ingresa. Si la página del enlace muestra un error, igual intenta ingresar.';

  @override
  String get authGoToSignIn => 'Ir a ingresar';

  @override
  String get authResend => 'Reenviar';

  @override
  String get authResendSent =>
      'Si el correo puede registrarse, recibirás un enlace.';

  @override
  String get authSignOutTooltip => 'Cerrar sesión';

  @override
  String get authEmailRequired => 'Ingresa tu correo electrónico.';

  @override
  String get authEmailInvalid => 'Ingresa un correo electrónico válido.';

  @override
  String get authPasswordRequired => 'Ingresa tu contraseña.';

  @override
  String get authPasswordTooShort =>
      'La contraseña debe tener al menos 8 caracteres.';

  @override
  String get authErrorInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Confirma tu correo antes de ingresar. Revisa tu bandeja de entrada.';

  @override
  String get authErrorRateLimit =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get authErrorWeakPassword =>
      'La contraseña es demasiado débil. Usa al menos 8 caracteres.';

  @override
  String get authErrorEmailInvalid => 'El correo electrónico no es válido.';

  @override
  String get authErrorEmailNotAuthorized =>
      'No se puede registrar este correo electrónico.';

  @override
  String get authErrorNoConnection =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get companyCreateTitle => 'Crea tu empresa';

  @override
  String get companyNameLabel => 'Nombre de la empresa';

  @override
  String get companyOwnerNameLabel => 'Tu nombre';

  @override
  String get companyCountryLabel => 'País';

  @override
  String get companyCreateButton => 'Crear empresa';

  @override
  String get companyAlreadyUsingApp =>
      'Si tu empresa ya usa la app, no crees otra: pide a tu administrador que registre este correo.';

  @override
  String get companyNameRequired => 'Ingresa el nombre de la empresa.';

  @override
  String get companyNameTooLong =>
      'El nombre de la empresa debe tener máximo 120 caracteres.';

  @override
  String get companyOwnerNameRequired => 'Ingresa tu nombre.';

  @override
  String get companyOwnerNameTooLong =>
      'Tu nombre debe tener máximo 120 caracteres.';

  @override
  String get companyMemberLabel => 'Nombre';

  @override
  String get companyRoleLabel => 'Rol';

  @override
  String get companyRoleOwner => 'Propietario';

  @override
  String get companyRoleAdmin => 'Administrador';

  @override
  String get companyRoleSeller => 'Vendedor';

  @override
  String get companyRoleWarehouse => 'Almacenero';

  @override
  String get companyRoleAccountant => 'Contador';

  @override
  String get companyLocationLabel => 'Ubicación';

  @override
  String get companyLocationTypeLabel => 'Tipo de ubicación';

  @override
  String get companyLocationStore => 'Tienda';

  @override
  String get companyLocationWarehouse => 'Almacén';

  @override
  String get companyCurrencyLabel => 'Moneda';

  @override
  String get companyThemeDarkTooltip => 'Cambiar a modo oscuro';

  @override
  String get companyThemeLightTooltip => 'Cambiar a modo claro';

  @override
  String get companyCountryBO => 'Bolivia';

  @override
  String get companyCountryPE => 'Perú';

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
  String get navCatalog => 'Catálogo';

  @override
  String get navInventory => 'Inventario';

  @override
  String get navShipping => 'Envíos';

  @override
  String get navPurchases => 'Compras';

  @override
  String get navComingSoon => 'Próximamente';

  @override
  String get navOpenMenu => 'Abrir menú';

  @override
  String get navSalesHistory => 'Historial de ventas';

  @override
  String get navWarehouse => 'Almacén';

  @override
  String get navMovements => 'Movimientos';

  @override
  String get navCount => 'Conteo';

  @override
  String get navCategories => 'Categorías';

  @override
  String get navSuppliers => 'Proveedores';

  @override
  String get navCompany => 'Empresa';

  @override
  String get navUsers => 'Usuarios';

  @override
  String get navLocations => 'Ubicaciones';

  @override
  String get navChangeTheme => 'Cambiar tema';

  @override
  String get navSignOut => 'Cerrar sesión';
}
