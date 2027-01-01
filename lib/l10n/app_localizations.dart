import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Punto de venta'**
  String get appTitle;

  /// No description provided for @commonAccept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get commonAccept;

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get commonBack;

  /// No description provided for @commonSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get commonSearch;

  /// No description provided for @commonLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando...'**
  String get commonLoading;

  /// No description provided for @configErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración incompleta'**
  String get configErrorTitle;

  /// No description provided for @configErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Faltan SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY. Ejecuta la app con --dart-define-from-file=.env.'**
  String get configErrorMessage;

  /// No description provided for @commonError.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Inténtalo de nuevo.'**
  String get commonError;

  /// No description provided for @notFoundTitle.
  ///
  /// In es, this message translates to:
  /// **'Página no encontrada'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In es, this message translates to:
  /// **'La dirección que buscaste no existe o fue movida.'**
  String get notFoundMessage;

  /// No description provided for @notFoundGoHome.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio'**
  String get notFoundGoHome;

  /// No description provided for @statesSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Estados comunes'**
  String get statesSectionTitle;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin productos'**
  String get stateEmptyTitle;

  /// No description provided for @stateEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando agregues productos aparecerán aquí.'**
  String get stateEmptyMessage;

  /// No description provided for @authSignInTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get authSignInTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get authSignUpTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get authPasswordLabel;

  /// No description provided for @authShowPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get authHidePassword;

  /// No description provided for @authSignInButton.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get authSignInButton;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get authCreateAccountButton;

  /// No description provided for @authHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo cuenta'**
  String get authHaveAccount;

  /// No description provided for @authCheckEmailAction.
  ///
  /// In es, this message translates to:
  /// **'Revisar mi correo'**
  String get authCheckEmailAction;

  /// No description provided for @authCheckEmailTitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo'**
  String get authCheckEmailTitle;

  /// No description provided for @authCheckEmailMessage.
  ///
  /// In es, this message translates to:
  /// **'Si el correo puede registrarse, recibirás un enlace. Confírmalo y luego ingresa. Si la página del enlace muestra un error, igual intenta ingresar.'**
  String get authCheckEmailMessage;

  /// No description provided for @authGoToSignIn.
  ///
  /// In es, this message translates to:
  /// **'Ir a ingresar'**
  String get authGoToSignIn;

  /// No description provided for @authResend.
  ///
  /// In es, this message translates to:
  /// **'Reenviar'**
  String get authResend;

  /// No description provided for @authResendSent.
  ///
  /// In es, this message translates to:
  /// **'Si el correo puede registrarse, recibirás un enlace.'**
  String get authResendSent;

  /// No description provided for @authSignOutTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get authSignOutTooltip;

  /// No description provided for @authEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo electrónico.'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo electrónico válido.'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña.'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 8 caracteres.'**
  String get authPasswordTooShort;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailNotConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu correo antes de ingresar. Revisa tu bandeja de entrada.'**
  String get authErrorEmailNotConfirmed;

  /// No description provided for @authErrorRateLimit.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera un momento e inténtalo de nuevo.'**
  String get authErrorRateLimit;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In es, this message translates to:
  /// **'La contraseña es demasiado débil. Usa al menos 8 caracteres.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'El correo electrónico no es válido.'**
  String get authErrorEmailInvalid;

  /// No description provided for @authErrorEmailNotAuthorized.
  ///
  /// In es, this message translates to:
  /// **'No se puede registrar este correo electrónico.'**
  String get authErrorEmailNotAuthorized;

  /// No description provided for @authErrorNoConnection.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu internet e inténtalo de nuevo.'**
  String get authErrorNoConnection;

  /// No description provided for @companyCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu empresa'**
  String get companyCreateTitle;

  /// No description provided for @companyNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la empresa'**
  String get companyNameLabel;

  /// No description provided for @companyOwnerNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get companyOwnerNameLabel;

  /// No description provided for @companyCountryLabel.
  ///
  /// In es, this message translates to:
  /// **'País'**
  String get companyCountryLabel;

  /// No description provided for @companyCreateButton.
  ///
  /// In es, this message translates to:
  /// **'Crear empresa'**
  String get companyCreateButton;

  /// No description provided for @companyAlreadyUsingApp.
  ///
  /// In es, this message translates to:
  /// **'Si tu empresa ya usa la app, no crees otra: pide a tu administrador que registre este correo.'**
  String get companyAlreadyUsingApp;

  /// No description provided for @companyNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el nombre de la empresa.'**
  String get companyNameRequired;

  /// No description provided for @companyNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'El nombre de la empresa debe tener máximo 120 caracteres.'**
  String get companyNameTooLong;

  /// No description provided for @companyOwnerNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu nombre.'**
  String get companyOwnerNameRequired;

  /// No description provided for @companyOwnerNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre debe tener máximo 120 caracteres.'**
  String get companyOwnerNameTooLong;

  /// No description provided for @companyMemberLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get companyMemberLabel;

  /// No description provided for @companyRoleLabel.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get companyRoleLabel;

  /// No description provided for @companyRoleOwner.
  ///
  /// In es, this message translates to:
  /// **'Propietario'**
  String get companyRoleOwner;

  /// No description provided for @companyRoleAdmin.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get companyRoleAdmin;

  /// No description provided for @companyRoleSeller.
  ///
  /// In es, this message translates to:
  /// **'Vendedor'**
  String get companyRoleSeller;

  /// No description provided for @companyRoleWarehouse.
  ///
  /// In es, this message translates to:
  /// **'Almacenero'**
  String get companyRoleWarehouse;

  /// No description provided for @companyRoleAccountant.
  ///
  /// In es, this message translates to:
  /// **'Contador'**
  String get companyRoleAccountant;

  /// No description provided for @companyLocationLabel.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get companyLocationLabel;

  /// No description provided for @companyLocationTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de ubicación'**
  String get companyLocationTypeLabel;

  /// No description provided for @companyLocationStore.
  ///
  /// In es, this message translates to:
  /// **'Tienda'**
  String get companyLocationStore;

  /// No description provided for @companyLocationWarehouse.
  ///
  /// In es, this message translates to:
  /// **'Almacén'**
  String get companyLocationWarehouse;

  /// No description provided for @companyCurrencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get companyCurrencyLabel;

  /// No description provided for @companyThemeDarkTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a modo oscuro'**
  String get companyThemeDarkTooltip;

  /// No description provided for @companyThemeLightTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a modo claro'**
  String get companyThemeLightTooltip;

  /// No description provided for @companyCountryBO.
  ///
  /// In es, this message translates to:
  /// **'Bolivia'**
  String get companyCountryBO;

  /// No description provided for @companyCountryPE.
  ///
  /// In es, this message translates to:
  /// **'Perú'**
  String get companyCountryPE;

  /// No description provided for @companyCountryCL.
  ///
  /// In es, this message translates to:
  /// **'Chile'**
  String get companyCountryCL;

  /// No description provided for @companyCountryAR.
  ///
  /// In es, this message translates to:
  /// **'Argentina'**
  String get companyCountryAR;

  /// No description provided for @companyCountryCO.
  ///
  /// In es, this message translates to:
  /// **'Colombia'**
  String get companyCountryCO;

  /// No description provided for @companyCountryEC.
  ///
  /// In es, this message translates to:
  /// **'Ecuador'**
  String get companyCountryEC;

  /// No description provided for @companyCountryPY.
  ///
  /// In es, this message translates to:
  /// **'Paraguay'**
  String get companyCountryPY;

  /// No description provided for @companyCountryUY.
  ///
  /// In es, this message translates to:
  /// **'Uruguay'**
  String get companyCountryUY;

  /// No description provided for @navPos.
  ///
  /// In es, this message translates to:
  /// **'POS'**
  String get navPos;

  /// No description provided for @navCatalog.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get navCatalog;

  /// No description provided for @navInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario'**
  String get navInventory;

  /// No description provided for @navShipping.
  ///
  /// In es, this message translates to:
  /// **'Envíos'**
  String get navShipping;

  /// No description provided for @navPurchases.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get navPurchases;

  /// No description provided for @navComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get navComingSoon;

  /// No description provided for @navOpenMenu.
  ///
  /// In es, this message translates to:
  /// **'Abrir menú'**
  String get navOpenMenu;

  /// No description provided for @navSalesHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial de ventas'**
  String get navSalesHistory;

  /// No description provided for @navWarehouse.
  ///
  /// In es, this message translates to:
  /// **'Almacén'**
  String get navWarehouse;

  /// No description provided for @navMovements.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get navMovements;

  /// No description provided for @navCount.
  ///
  /// In es, this message translates to:
  /// **'Conteo'**
  String get navCount;

  /// No description provided for @navCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get navCategories;

  /// No description provided for @navSuppliers.
  ///
  /// In es, this message translates to:
  /// **'Proveedores'**
  String get navSuppliers;

  /// No description provided for @navCompany.
  ///
  /// In es, this message translates to:
  /// **'Empresa'**
  String get navCompany;

  /// No description provided for @navUsers.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get navUsers;

  /// No description provided for @navLocations.
  ///
  /// In es, this message translates to:
  /// **'Ubicaciones'**
  String get navLocations;

  /// No description provided for @navChangeTheme.
  ///
  /// In es, this message translates to:
  /// **'Cambiar tema'**
  String get navChangeTheme;

  /// No description provided for @navSignOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get navSignOut;

  /// No description provided for @inventoryNewInStore.
  ///
  /// In es, this message translates to:
  /// **'Nuevo en Tienda'**
  String get inventoryNewInStore;

  /// No description provided for @inventoryNewInWarehouse.
  ///
  /// In es, this message translates to:
  /// **'Nuevo en Almacén'**
  String get inventoryNewInWarehouse;

  /// No description provided for @productNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo producto'**
  String get productNewTitle;

  /// No description provided for @productCatalogSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Catálogo general · {location}'**
  String productCatalogSubtitle(String location);

  /// No description provided for @productCreateNew.
  ///
  /// In es, this message translates to:
  /// **'Crear nuevo'**
  String get productCreateNew;

  /// No description provided for @productAddExisting.
  ///
  /// In es, this message translates to:
  /// **'Agregar existente'**
  String get productAddExisting;

  /// No description provided for @productTabGeneralStock.
  ///
  /// In es, this message translates to:
  /// **'General y Stock'**
  String get productTabGeneralStock;

  /// No description provided for @productTabPricesPos.
  ///
  /// In es, this message translates to:
  /// **'Precios y POS'**
  String get productTabPricesPos;

  /// No description provided for @productTabCostControl.
  ///
  /// In es, this message translates to:
  /// **'Costo y Control'**
  String get productTabCostControl;

  /// No description provided for @productTabAdvanced.
  ///
  /// In es, this message translates to:
  /// **'Avanzado'**
  String get productTabAdvanced;

  /// No description provided for @productIdentityTitle.
  ///
  /// In es, this message translates to:
  /// **'Identidad del producto'**
  String get productIdentityTitle;

  /// No description provided for @productRequiredBadge.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get productRequiredBadge;

  /// No description provided for @productPhotoAdd.
  ///
  /// In es, this message translates to:
  /// **'+ Foto'**
  String get productPhotoAdd;

  /// No description provided for @productNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del producto *'**
  String get productNameLabel;

  /// No description provided for @productNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el nombre del producto.'**
  String get productNameRequired;

  /// No description provided for @productSkuLabel.
  ///
  /// In es, this message translates to:
  /// **'SKU / Código interno *'**
  String get productSkuLabel;

  /// No description provided for @productSkuRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el SKU.'**
  String get productSkuRequired;

  /// No description provided for @productAuto.
  ///
  /// In es, this message translates to:
  /// **'Auto'**
  String get productAuto;

  /// No description provided for @productBarcodesLabel.
  ///
  /// In es, this message translates to:
  /// **'Código de barras (opcional)'**
  String get productBarcodesLabel;

  /// No description provided for @productBarcodesAssociated.
  ///
  /// In es, this message translates to:
  /// **'{count} asociado(s)'**
  String productBarcodesAssociated(int count);

  /// No description provided for @productBarcodeHint.
  ///
  /// In es, this message translates to:
  /// **'Escanear o escribir código...'**
  String get productBarcodeHint;

  /// No description provided for @productCamera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get productCamera;

  /// No description provided for @productGenerateBarcode.
  ///
  /// In es, this message translates to:
  /// **'Generar código'**
  String get productGenerateBarcode;

  /// No description provided for @productAddBarcode.
  ///
  /// In es, this message translates to:
  /// **'Asociar código'**
  String get productAddBarcode;

  /// No description provided for @productRemoveBarcode.
  ///
  /// In es, this message translates to:
  /// **'Quitar código'**
  String get productRemoveBarcode;

  /// No description provided for @productBarcodeInvalid.
  ///
  /// In es, this message translates to:
  /// **'El código de barras debe tener entre 8 y 14 dígitos.'**
  String get productBarcodeInvalid;

  /// No description provided for @productBarcodeDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Ese código ya está agregado.'**
  String get productBarcodeDuplicate;

  /// No description provided for @productScannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Escanear código de barras'**
  String get productScannerTitle;

  /// No description provided for @productScannerHint.
  ///
  /// In es, this message translates to:
  /// **'Apunta la cámara al código de barras'**
  String get productScannerHint;

  /// No description provided for @productScannerError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar la cámara. Revisa el permiso o escribe el código.'**
  String get productScannerError;

  /// No description provided for @productScannerClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar escáner'**
  String get productScannerClose;

  /// No description provided for @productScannerDone.
  ///
  /// In es, this message translates to:
  /// **'Código escaneado: {code}'**
  String productScannerDone(String code);

  /// No description provided for @productPhotoSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Imagen del producto'**
  String get productPhotoSheetTitle;

  /// No description provided for @productPhotoTake.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get productPhotoTake;

  /// No description provided for @productPhotoGallery.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get productPhotoGallery;

  /// No description provided for @productPhotoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar imagen actual'**
  String get productPhotoRemove;

  /// No description provided for @productPhotoChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get productPhotoChange;

  /// No description provided for @productPhotoInvalid.
  ///
  /// In es, this message translates to:
  /// **'La foto debe ser JPG, PNG o WEBP y pesar máximo 2 MB.'**
  String get productPhotoInvalid;

  /// No description provided for @productPhotoPickError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la cámara o la galería. Revisa el permiso.'**
  String get productPhotoPickError;

  /// No description provided for @productPhotoUploadTitle.
  ///
  /// In es, this message translates to:
  /// **'El producto se guardó'**
  String get productPhotoUploadTitle;

  /// No description provided for @productPhotoUploadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo subir la foto.'**
  String get productPhotoUploadError;

  /// No description provided for @productPhotoRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get productPhotoRetry;

  /// No description provided for @productPhotoSkip.
  ///
  /// In es, this message translates to:
  /// **'Seguir sin foto'**
  String get productPhotoSkip;

  /// No description provided for @productCategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get productCategoryLabel;

  /// No description provided for @productSubcategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Subcategoría'**
  String get productSubcategoryLabel;

  /// No description provided for @productNoCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get productNoCategory;

  /// No description provided for @productNoSubcategory.
  ///
  /// In es, this message translates to:
  /// **'Sin subcategoría'**
  String get productNoSubcategory;

  /// No description provided for @productAddCategoryTooltip.
  ///
  /// In es, this message translates to:
  /// **'Crear categoría'**
  String get productAddCategoryTooltip;

  /// No description provided for @productAddSubcategoryTooltip.
  ///
  /// In es, this message translates to:
  /// **'Crear subcategoría'**
  String get productAddSubcategoryTooltip;

  /// No description provided for @productNewCategoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get productNewCategoryTitle;

  /// No description provided for @productNewSubcategoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva subcategoría'**
  String get productNewSubcategoryTitle;

  /// No description provided for @productCategoryNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get productCategoryNameLabel;

  /// No description provided for @productCategoryNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el nombre.'**
  String get productCategoryNameRequired;

  /// No description provided for @productSelectCategoryFirst.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una categoría primero.'**
  String get productSelectCategoryFirst;

  /// No description provided for @productSupplierLabel.
  ///
  /// In es, this message translates to:
  /// **'Proveedor'**
  String get productSupplierLabel;

  /// No description provided for @productNoSupplier.
  ///
  /// In es, this message translates to:
  /// **'Sin proveedor'**
  String get productNoSupplier;

  /// No description provided for @productBrandLabel.
  ///
  /// In es, this message translates to:
  /// **'Marca'**
  String get productBrandLabel;

  /// No description provided for @productBrandHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Fino'**
  String get productBrandHint;

  /// No description provided for @productTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de producto'**
  String get productTypeLabel;

  /// No description provided for @productTypePhysical.
  ///
  /// In es, this message translates to:
  /// **'Producto físico'**
  String get productTypePhysical;

  /// No description provided for @productTypeRawMaterial.
  ///
  /// In es, this message translates to:
  /// **'Materia prima'**
  String get productTypeRawMaterial;

  /// No description provided for @productTypeConsumable.
  ///
  /// In es, this message translates to:
  /// **'Consumible'**
  String get productTypeConsumable;

  /// No description provided for @productTypeService.
  ///
  /// In es, this message translates to:
  /// **'Servicio'**
  String get productTypeService;

  /// No description provided for @productUnitLabel.
  ///
  /// In es, this message translates to:
  /// **'Unidad de medida'**
  String get productUnitLabel;

  /// No description provided for @productUnitUnit.
  ///
  /// In es, this message translates to:
  /// **'Unidad'**
  String get productUnitUnit;

  /// No description provided for @productUnitBox.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get productUnitBox;

  /// No description provided for @productUnitPack.
  ///
  /// In es, this message translates to:
  /// **'Paquete'**
  String get productUnitPack;

  /// No description provided for @productUnitKg.
  ///
  /// In es, this message translates to:
  /// **'Kilogramo'**
  String get productUnitKg;

  /// No description provided for @productUnitLiter.
  ///
  /// In es, this message translates to:
  /// **'Litro'**
  String get productUnitLiter;

  /// No description provided for @productUnitMeter.
  ///
  /// In es, this message translates to:
  /// **'Metro'**
  String get productUnitMeter;

  /// No description provided for @productDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get productDescriptionLabel;

  /// No description provided for @productDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Descripción breve, empaque o notas (opcional)...'**
  String get productDescriptionHint;

  /// No description provided for @productStockTitle.
  ///
  /// In es, this message translates to:
  /// **'Stock · {location}'**
  String productStockTitle(String location);

  /// No description provided for @productPositionLabel.
  ///
  /// In es, this message translates to:
  /// **'Posición'**
  String get productPositionLabel;

  /// No description provided for @productPositionHint.
  ///
  /// In es, this message translates to:
  /// **'Elegir o escribir posición'**
  String get productPositionHint;

  /// No description provided for @productChoosePosition.
  ///
  /// In es, this message translates to:
  /// **'Elegir posición existente'**
  String get productChoosePosition;

  /// No description provided for @productQuantityLabel.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get productQuantityLabel;

  /// No description provided for @productSummaryPhysical.
  ///
  /// In es, this message translates to:
  /// **'Físico'**
  String get productSummaryPhysical;

  /// No description provided for @productSummaryReserve.
  ///
  /// In es, this message translates to:
  /// **'Reserva'**
  String get productSummaryReserve;

  /// No description provided for @productSummaryCommitted.
  ///
  /// In es, this message translates to:
  /// **'Comprom.'**
  String get productSummaryCommitted;

  /// No description provided for @productSummaryAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get productSummaryAvailable;

  /// No description provided for @productServiceNoStock.
  ///
  /// In es, this message translates to:
  /// **'Los servicios no requieren inventario físico ni ubicaciones.'**
  String get productServiceNoStock;

  /// No description provided for @productSaveAnotherTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar y crear otro producto'**
  String get productSaveAnotherTitle;

  /// No description provided for @productSaveAnotherSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige cómo iniciar el siguiente registro'**
  String get productSaveAnotherSubtitle;

  /// No description provided for @productSaveSameData.
  ///
  /// In es, this message translates to:
  /// **'Con los mismos datos'**
  String get productSaveSameData;

  /// No description provided for @productSaveSameDataHint.
  ///
  /// In es, this message translates to:
  /// **'Mantiene categoría, precios y stock; solo cambias nombre, SKU y foto'**
  String get productSaveSameDataHint;

  /// No description provided for @productSaveBlank.
  ///
  /// In es, this message translates to:
  /// **'En blanco (desde cero)'**
  String get productSaveBlank;

  /// No description provided for @productSaveBlankHint.
  ///
  /// In es, this message translates to:
  /// **'Guarda el actual y limpia todos los campos'**
  String get productSaveBlankHint;

  /// No description provided for @productSaveAnotherButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar y otro'**
  String get productSaveAnotherButton;

  /// No description provided for @productSaveButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar producto'**
  String get productSaveButton;

  /// No description provided for @productSaved.
  ///
  /// In es, this message translates to:
  /// **'Producto creado en {location}'**
  String productSaved(String location);

  /// No description provided for @productErrorDuplicate.
  ///
  /// In es, this message translates to:
  /// **'El SKU o código de barras ya está registrado.'**
  String get productErrorDuplicate;

  /// No description provided for @productErrorForbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para registrar productos.'**
  String get productErrorForbidden;

  /// No description provided for @productErrorOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu internet e inténtalo de nuevo.'**
  String get productErrorOffline;

  /// No description provided for @productErrorGeneric.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el producto. Inténtalo de nuevo.'**
  String get productErrorGeneric;

  /// No description provided for @productLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los datos del producto.'**
  String get productLoadError;

  /// No description provided for @productStockInvalid.
  ///
  /// In es, this message translates to:
  /// **'La cantidad debe ser un número entero mayor o igual a 0.'**
  String get productStockInvalid;

  /// No description provided for @productCostsPricesTitle.
  ///
  /// In es, this message translates to:
  /// **'Costos y precios en Tienda'**
  String get productCostsPricesTitle;

  /// No description provided for @productLocalBadge.
  ///
  /// In es, this message translates to:
  /// **'Local'**
  String get productLocalBadge;

  /// No description provided for @productCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo adquisición (Bs.)'**
  String get productCostLabel;

  /// No description provided for @productPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio venta normal (Bs.)'**
  String get productPriceLabel;

  /// No description provided for @productAmountPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'0.00'**
  String get productAmountPlaceholder;

  /// No description provided for @productBsValue.
  ///
  /// In es, this message translates to:
  /// **'Bs. {value}'**
  String productBsValue(String value);

  /// No description provided for @productPriceTiersTitle.
  ///
  /// In es, this message translates to:
  /// **'Niveles de precio (POS)'**
  String get productPriceTiersTitle;

  /// No description provided for @productPriceTiersHint.
  ///
  /// In es, this message translates to:
  /// **'Se aplican solos en POS según la cantidad.'**
  String get productPriceTiersHint;

  /// No description provided for @productAddTierButton.
  ///
  /// In es, this message translates to:
  /// **'+ Nivel'**
  String get productAddTierButton;

  /// No description provided for @productTierLabelHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Docena'**
  String get productTierLabelHint;

  /// No description provided for @productTierFromHint.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get productTierFromHint;

  /// No description provided for @productTierPriceHint.
  ///
  /// In es, this message translates to:
  /// **'Bs.'**
  String get productTierPriceHint;

  /// No description provided for @productRemoveTierTooltip.
  ///
  /// In es, this message translates to:
  /// **'Quitar nivel'**
  String get productRemoveTierTooltip;

  /// No description provided for @productQuickButtonsTitle.
  ///
  /// In es, this message translates to:
  /// **'Botones de venta rápida'**
  String get productQuickButtonsTitle;

  /// No description provided for @productQuickButtonsHint.
  ///
  /// In es, this message translates to:
  /// **'Cantidades sugeridas para vender con un toque en POS.'**
  String get productQuickButtonsHint;

  /// No description provided for @productAddQuickButton.
  ///
  /// In es, this message translates to:
  /// **'+ Botón'**
  String get productAddQuickButton;

  /// No description provided for @productQuickButtonLabelHint.
  ///
  /// In es, this message translates to:
  /// **'Etiqueta (opcional)'**
  String get productQuickButtonLabelHint;

  /// No description provided for @productQuickButtonQtyHint.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get productQuickButtonQtyHint;

  /// No description provided for @productRemoveQuickButtonTooltip.
  ///
  /// In es, this message translates to:
  /// **'Quitar botón'**
  String get productRemoveQuickButtonTooltip;

  /// No description provided for @productSalesConfigTitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración de ventas en Tienda'**
  String get productSalesConfigTitle;

  /// No description provided for @productPosAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible en POS'**
  String get productPosAvailable;

  /// No description provided for @productPosAvailableHint.
  ///
  /// In es, this message translates to:
  /// **'Visible para cobro inmediato en caja'**
  String get productPosAvailableHint;

  /// No description provided for @productSalesEnabled.
  ///
  /// In es, this message translates to:
  /// **'Habilitado para la venta'**
  String get productSalesEnabled;

  /// No description provided for @productAllowNoStock.
  ///
  /// In es, this message translates to:
  /// **'Permitir venta sin stock disponible'**
  String get productAllowNoStock;

  /// No description provided for @productMinStockAlertLabel.
  ///
  /// In es, this message translates to:
  /// **'Alerta stock mínimo'**
  String get productMinStockAlertLabel;

  /// No description provided for @productAvailabilityLabel.
  ///
  /// In es, this message translates to:
  /// **'Disponibilidad'**
  String get productAvailabilityLabel;

  /// No description provided for @productAvailabilityAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get productAvailabilityAvailable;

  /// No description provided for @productAvailabilityBackorder.
  ///
  /// In es, this message translates to:
  /// **'Bajo pedido'**
  String get productAvailabilityBackorder;

  /// No description provided for @productAvailabilityDisplayOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo exhibición'**
  String get productAvailabilityDisplayOnly;

  /// No description provided for @productAvailabilityPaused.
  ///
  /// In es, this message translates to:
  /// **'Pausado'**
  String get productAvailabilityPaused;

  /// No description provided for @productWarehouseCostTitle.
  ///
  /// In es, this message translates to:
  /// **'Costo y valoración en Almacén'**
  String get productWarehouseCostTitle;

  /// No description provided for @productOptionalBadge.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get productOptionalBadge;

  /// No description provided for @productInitialValuation.
  ///
  /// In es, this message translates to:
  /// **'Valoración inicial'**
  String get productInitialValuation;

  /// No description provided for @productStockLevelsTitle.
  ///
  /// In es, this message translates to:
  /// **'Niveles y control de reposición'**
  String get productStockLevelsTitle;

  /// No description provided for @productStockMinLabel.
  ///
  /// In es, this message translates to:
  /// **'Stock mínimo'**
  String get productStockMinLabel;

  /// No description provided for @productStockMaxLabel.
  ///
  /// In es, this message translates to:
  /// **'Stock máximo (opc.)'**
  String get productStockMaxLabel;

  /// No description provided for @productStockTargetLabel.
  ///
  /// In es, this message translates to:
  /// **'Stock objetivo'**
  String get productStockTargetLabel;

  /// No description provided for @productReorderPointLabel.
  ///
  /// In es, this message translates to:
  /// **'Punto de reposición'**
  String get productReorderPointLabel;

  /// No description provided for @productEnableSalePrice.
  ///
  /// In es, this message translates to:
  /// **'Habilitar precios de venta'**
  String get productEnableSalePrice;

  /// No description provided for @productEnableSalePriceHint.
  ///
  /// In es, this message translates to:
  /// **'Solo si este almacén también vende'**
  String get productEnableSalePriceHint;

  /// No description provided for @productWarehousePriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio referencial (Bs.)'**
  String get productWarehousePriceLabel;

  /// No description provided for @productVariantsTitle.
  ///
  /// In es, this message translates to:
  /// **'Variantes y presentaciones'**
  String get productVariantsTitle;

  /// No description provided for @productVariantsHintStore.
  ///
  /// In es, this message translates to:
  /// **'Talla, color, modelo o presentación'**
  String get productVariantsHintStore;

  /// No description provided for @productVariantsHintWarehouse.
  ///
  /// In es, this message translates to:
  /// **'Caja, paquete, formato o presentación'**
  String get productVariantsHintWarehouse;

  /// No description provided for @productVariantAttrLabel.
  ///
  /// In es, this message translates to:
  /// **'Atributo'**
  String get productVariantAttrLabel;

  /// No description provided for @productAttrPresentation.
  ///
  /// In es, this message translates to:
  /// **'Presentación'**
  String get productAttrPresentation;

  /// No description provided for @productAttrSize.
  ///
  /// In es, this message translates to:
  /// **'Talla'**
  String get productAttrSize;

  /// No description provided for @productAttrColor.
  ///
  /// In es, this message translates to:
  /// **'Color'**
  String get productAttrColor;

  /// No description provided for @productAttrModel.
  ///
  /// In es, this message translates to:
  /// **'Modelo'**
  String get productAttrModel;

  /// No description provided for @productAttrMaterial.
  ///
  /// In es, this message translates to:
  /// **'Material'**
  String get productAttrMaterial;

  /// No description provided for @productVariantNameHintStore.
  ///
  /// In es, this message translates to:
  /// **'Ej: Rojo / XL'**
  String get productVariantNameHintStore;

  /// No description provided for @productVariantNameHintWarehouse.
  ///
  /// In es, this message translates to:
  /// **'Ej: Caja x 12'**
  String get productVariantNameHintWarehouse;

  /// No description provided for @productVariantSkuHint.
  ///
  /// In es, this message translates to:
  /// **'SKU'**
  String get productVariantSkuHint;

  /// No description provided for @productVariantPriceHint.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get productVariantPriceHint;

  /// No description provided for @productVariantCostHint.
  ///
  /// In es, this message translates to:
  /// **'Costo'**
  String get productVariantCostHint;

  /// No description provided for @productVariantStockHint.
  ///
  /// In es, this message translates to:
  /// **'Stock'**
  String get productVariantStockHint;

  /// No description provided for @productAddVariantButton.
  ///
  /// In es, this message translates to:
  /// **'+ Agregar variante'**
  String get productAddVariantButton;

  /// No description provided for @productRemoveVariantTooltip.
  ///
  /// In es, this message translates to:
  /// **'Quitar variante'**
  String get productRemoveVariantTooltip;

  /// No description provided for @productTraceabilityTitle.
  ///
  /// In es, this message translates to:
  /// **'Trazabilidad e inventario avanzado'**
  String get productTraceabilityTitle;

  /// No description provided for @productTrackLot.
  ///
  /// In es, this message translates to:
  /// **'Lote'**
  String get productTrackLot;

  /// No description provided for @productTrackExpiry.
  ///
  /// In es, this message translates to:
  /// **'Vencim.'**
  String get productTrackExpiry;

  /// No description provided for @productTrackSerial.
  ///
  /// In es, this message translates to:
  /// **'Serie'**
  String get productTrackSerial;

  /// No description provided for @productLotCodeHint.
  ///
  /// In es, this message translates to:
  /// **'Código de lote inicial (Ej: LOT-2026)'**
  String get productLotCodeHint;

  /// No description provided for @productExpiryDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Vencimiento'**
  String get productExpiryDateLabel;

  /// No description provided for @productExpiryDateHint.
  ///
  /// In es, this message translates to:
  /// **'AAAA-MM-DD'**
  String get productExpiryDateHint;

  /// No description provided for @productSerialPrefixHint.
  ///
  /// In es, this message translates to:
  /// **'Prefijo de serie (Ej: SN-)'**
  String get productSerialPrefixHint;

  /// No description provided for @productStorageReqLabel.
  ///
  /// In es, this message translates to:
  /// **'Requisitos de almacenamiento'**
  String get productStorageReqLabel;

  /// No description provided for @productStorageReqHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Lugar seco, refrigerado 4°C...'**
  String get productStorageReqHint;

  /// No description provided for @productDistRulesLabel.
  ///
  /// In es, this message translates to:
  /// **'Reglas de distribución'**
  String get productDistRulesLabel;

  /// No description provided for @productDistRulesHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Despachar en cajas de 12 uds'**
  String get productDistRulesHint;

  /// No description provided for @productCurrencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get productCurrencyLabel;

  /// No description provided for @productCurrencyBob.
  ///
  /// In es, this message translates to:
  /// **'BOB (Bs.)'**
  String get productCurrencyBob;

  /// No description provided for @productCurrencyUsd.
  ///
  /// In es, this message translates to:
  /// **'USD (\$)'**
  String get productCurrencyUsd;

  /// No description provided for @productCurrencyEur.
  ///
  /// In es, this message translates to:
  /// **'EUR (€)'**
  String get productCurrencyEur;

  /// No description provided for @productTaxLabel.
  ///
  /// In es, this message translates to:
  /// **'Impuesto'**
  String get productTaxLabel;

  /// No description provided for @productTaxNone.
  ///
  /// In es, this message translates to:
  /// **'Sin impuesto'**
  String get productTaxNone;

  /// No description provided for @productTaxIva.
  ///
  /// In es, this message translates to:
  /// **'IVA 13%'**
  String get productTaxIva;

  /// No description provided for @productTaxIt.
  ///
  /// In es, this message translates to:
  /// **'IT 3%'**
  String get productTaxIt;

  /// No description provided for @productTechInfoLabel.
  ///
  /// In es, this message translates to:
  /// **'Información técnica'**
  String get productTechInfoLabel;

  /// No description provided for @productTechInfoHint.
  ///
  /// In es, this message translates to:
  /// **'Especificaciones, peso, medidas...'**
  String get productTechInfoHint;

  /// No description provided for @productStatusLabel.
  ///
  /// In es, this message translates to:
  /// **'Estado en catálogo'**
  String get productStatusLabel;

  /// No description provided for @productStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get productStatusActive;

  /// No description provided for @productStatusInactive.
  ///
  /// In es, this message translates to:
  /// **'Inactivo'**
  String get productStatusInactive;

  /// No description provided for @productCostInvalid.
  ///
  /// In es, this message translates to:
  /// **'El costo debe ser un monto válido con hasta 2 decimales.'**
  String get productCostInvalid;

  /// No description provided for @productPriceInvalid.
  ///
  /// In es, this message translates to:
  /// **'El precio debe ser un monto válido con hasta 6 decimales.'**
  String get productPriceInvalid;

  /// No description provided for @productPriceRequiredForLevels.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el precio venta normal para usar niveles de precio.'**
  String get productPriceRequiredForLevels;

  /// No description provided for @productTierFromInvalid.
  ///
  /// In es, this message translates to:
  /// **'El \'Desde\' de cada nivel debe ser un número entero mayor o igual a 2.'**
  String get productTierFromInvalid;

  /// No description provided for @productTierFromDuplicate.
  ///
  /// In es, this message translates to:
  /// **'No puede haber niveles con el mismo \'Desde\'.'**
  String get productTierFromDuplicate;

  /// No description provided for @productTierPriceInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un precio válido para cada nivel.'**
  String get productTierPriceInvalid;

  /// No description provided for @productQuickButtonQtyInvalid.
  ///
  /// In es, this message translates to:
  /// **'La cantidad de cada botón de venta rápida debe ser mayor a 0.'**
  String get productQuickButtonQtyInvalid;

  /// No description provided for @productQuickButtonQtyDuplicate.
  ///
  /// In es, this message translates to:
  /// **'No puede haber botones de venta rápida con la misma cantidad.'**
  String get productQuickButtonQtyDuplicate;

  /// No description provided for @productStockLevelInvalid.
  ///
  /// In es, this message translates to:
  /// **'Los niveles de stock deben ser números enteros mayores o iguales a 0.'**
  String get productStockLevelInvalid;

  /// No description provided for @productVariantPriceInvalid.
  ///
  /// In es, this message translates to:
  /// **'El precio o costo de la variante no es válido.'**
  String get productVariantPriceInvalid;

  /// No description provided for @productVariantStockInvalid.
  ///
  /// In es, this message translates to:
  /// **'El stock de la variante debe ser un entero mayor o igual a 0.'**
  String get productVariantStockInvalid;

  /// No description provided for @inventoryFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get inventoryFilterAll;

  /// No description provided for @inventoryFilterLowStock.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo'**
  String get inventoryFilterLowStock;

  /// No description provided for @inventoryFilterOutOfStock.
  ///
  /// In es, this message translates to:
  /// **'Agotados'**
  String get inventoryFilterOutOfStock;

  /// No description provided for @inventoryStatNormal.
  ///
  /// In es, this message translates to:
  /// **'{count} normales'**
  String inventoryStatNormal(int count);

  /// No description provided for @inventoryStatLowHint.
  ///
  /// In es, this message translates to:
  /// **'Por reponer'**
  String get inventoryStatLowHint;

  /// No description provided for @inventoryStatOutHint.
  ///
  /// In es, this message translates to:
  /// **'Sin stock'**
  String get inventoryStatOutHint;

  /// No description provided for @inventoryFloorValueLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor en piso (Tienda):'**
  String get inventoryFloorValueLabel;

  /// No description provided for @inventoryCostWord.
  ///
  /// In es, this message translates to:
  /// **'costo'**
  String get inventoryCostWord;

  /// No description provided for @inventoryValueMissing.
  ///
  /// In es, this message translates to:
  /// **'—'**
  String get inventoryValueMissing;

  /// No description provided for @inventoryToolScan.
  ///
  /// In es, this message translates to:
  /// **'Escanear'**
  String get inventoryToolScan;

  /// No description provided for @inventoryToolCount.
  ///
  /// In es, this message translates to:
  /// **'Conteo'**
  String get inventoryToolCount;

  /// No description provided for @inventoryToolTransfer.
  ///
  /// In es, this message translates to:
  /// **'Transferir'**
  String get inventoryToolTransfer;

  /// No description provided for @inventoryToolHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get inventoryToolHistory;

  /// No description provided for @inventorySearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, SKU o bin...'**
  String get inventorySearchHint;

  /// No description provided for @inventoryClearSearch.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get inventoryClearSearch;

  /// No description provided for @inventoryViewCards.
  ///
  /// In es, this message translates to:
  /// **'Vista tarjetas'**
  String get inventoryViewCards;

  /// No description provided for @inventoryViewTable.
  ///
  /// In es, this message translates to:
  /// **'Vista tabla'**
  String get inventoryViewTable;

  /// No description provided for @inventoryBinLabel.
  ///
  /// In es, this message translates to:
  /// **'Bin {position}'**
  String inventoryBinLabel(String position);

  /// No description provided for @inventoryStatusNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get inventoryStatusNormal;

  /// No description provided for @inventoryStatusLow.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo'**
  String get inventoryStatusLow;

  /// No description provided for @inventoryStatusOut.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get inventoryStatusOut;

  /// No description provided for @inventoryPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get inventoryPriceLabel;

  /// No description provided for @inventoryNoPrice.
  ///
  /// In es, this message translates to:
  /// **'Sin precio'**
  String get inventoryNoPrice;

  /// No description provided for @inventoryCostSeparator.
  ///
  /// In es, this message translates to:
  /// **'· {cost}'**
  String inventoryCostSeparator(String cost);

  /// No description provided for @inventoryStockLabel.
  ///
  /// In es, this message translates to:
  /// **'Existencias'**
  String get inventoryStockLabel;

  /// No description provided for @inventoryStockValue.
  ///
  /// In es, this message translates to:
  /// **'{count} uds (Res: {reserved})'**
  String inventoryStockValue(int count, int reserved);

  /// No description provided for @inventoryKardex.
  ///
  /// In es, this message translates to:
  /// **'Kardex'**
  String get inventoryKardex;

  /// No description provided for @inventoryEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get inventoryEdit;

  /// No description provided for @inventoryAdjust.
  ///
  /// In es, this message translates to:
  /// **'Ajustar'**
  String get inventoryAdjust;

  /// No description provided for @inventoryEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get inventoryEmptyTitle;

  /// No description provided for @inventoryEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Ajusta el filtro o la búsqueda.'**
  String get inventoryEmptyMessage;

  /// No description provided for @inventoryTableProduct.
  ///
  /// In es, this message translates to:
  /// **'Producto'**
  String get inventoryTableProduct;

  /// No description provided for @inventoryTableSku.
  ///
  /// In es, this message translates to:
  /// **'SKU'**
  String get inventoryTableSku;

  /// No description provided for @inventoryTableBin.
  ///
  /// In es, this message translates to:
  /// **'Bin'**
  String get inventoryTableBin;

  /// No description provided for @inventoryTableStock.
  ///
  /// In es, this message translates to:
  /// **'Stock'**
  String get inventoryTableStock;

  /// No description provided for @inventoryTableReserved.
  ///
  /// In es, this message translates to:
  /// **'Reserv.'**
  String get inventoryTableReserved;

  /// No description provided for @inventoryTableCost.
  ///
  /// In es, this message translates to:
  /// **'Costo'**
  String get inventoryTableCost;

  /// No description provided for @inventoryTableUnit.
  ///
  /// In es, this message translates to:
  /// **'Unidad'**
  String get inventoryTableUnit;

  /// No description provided for @inventoryTableWholesale.
  ///
  /// In es, this message translates to:
  /// **'Mayor'**
  String get inventoryTableWholesale;

  /// No description provided for @inventoryTableVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get inventoryTableVolume;

  /// No description provided for @warehouseSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{name} · {count, plural, =0 {0 ítems} =1 {1 ítem} other {{count} ítems}}'**
  String warehouseSubtitle(String name, int count);

  /// Warehouse stat card label for SKU count
  ///
  /// In es, this message translates to:
  /// **'SKUs'**
  String get warehouseStatSkus;

  /// No description provided for @warehouseStatStock.
  ///
  /// In es, this message translates to:
  /// **'Existencias'**
  String get warehouseStatStock;

  /// No description provided for @warehouseStatStockHint.
  ///
  /// In es, this message translates to:
  /// **'unidades'**
  String get warehouseStatStockHint;

  /// No description provided for @warehouseStatRestock.
  ///
  /// In es, this message translates to:
  /// **'Reponer'**
  String get warehouseStatRestock;

  /// No description provided for @warehouseStatRestockHint.
  ///
  /// In es, this message translates to:
  /// **'Bajo o agotado'**
  String get warehouseStatRestockHint;

  /// No description provided for @warehouseInvestedLabel.
  ///
  /// In es, this message translates to:
  /// **'Invertido (costo)'**
  String get warehouseInvestedLabel;

  /// No description provided for @warehouseToolExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get warehouseToolExport;

  /// No description provided for @warehouseAisleTitle.
  ///
  /// In es, this message translates to:
  /// **'Pasillo {letter}'**
  String warehouseAisleTitle(String letter);

  /// No description provided for @warehouseNoAisle.
  ///
  /// In es, this message translates to:
  /// **'Sin pasillo'**
  String get warehouseNoAisle;

  /// No description provided for @warehouseProductCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0 {0 productos} =1 {1 producto} other {{count} productos}}'**
  String warehouseProductCount(int count);

  /// No description provided for @warehouseNewProduct.
  ///
  /// In es, this message translates to:
  /// **'Nuevo producto'**
  String get warehouseNewProduct;

  /// No description provided for @warehouseCardMeta.
  ///
  /// In es, this message translates to:
  /// **'{sku} · Res: 0 uds'**
  String warehouseCardMeta(String sku);

  /// No description provided for @warehouseCardCost.
  ///
  /// In es, this message translates to:
  /// **'Costo {cost}'**
  String warehouseCardCost(String cost);

  /// No description provided for @warehouseStockPhysical.
  ///
  /// In es, this message translates to:
  /// **'Stock físico'**
  String get warehouseStockPhysical;

  /// No description provided for @warehouseStockMinimum.
  ///
  /// In es, this message translates to:
  /// **'{count} / mín. {minimum} uds'**
  String warehouseStockMinimum(int count, int minimum);

  /// No description provided for @warehouseAddButton.
  ///
  /// In es, this message translates to:
  /// **'+ Almacén'**
  String get warehouseAddButton;

  /// No description provided for @warehouseRegisterTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar almacén'**
  String get warehouseRegisterTitle;

  /// No description provided for @warehouseNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Depósito Sur'**
  String get warehouseNameHint;

  /// No description provided for @warehouseSaveButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar almacén'**
  String get warehouseSaveButton;

  /// No description provided for @warehouseCreated.
  ///
  /// In es, this message translates to:
  /// **'Almacén creado'**
  String get warehouseCreated;

  /// No description provided for @warehouseErrorDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Ya existe un almacén con ese nombre'**
  String get warehouseErrorDuplicate;

  /// No description provided for @warehouseErrorInvalidName.
  ///
  /// In es, this message translates to:
  /// **'El nombre debe tener entre 1 y 80 caracteres'**
  String get warehouseErrorInvalidName;

  /// No description provided for @warehouseErrorForbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para crear almacenes'**
  String get warehouseErrorForbidden;

  /// No description provided for @warehouseErrorOffline.
  ///
  /// In es, this message translates to:
  /// **'Necesitas internet para crear un almacén'**
  String get warehouseErrorOffline;

  /// No description provided for @warehouseErrorUnknown.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear el almacén. Inténtalo de nuevo.'**
  String get warehouseErrorUnknown;

  /// No description provided for @warehouseStatSkusHint.
  ///
  /// In es, this message translates to:
  /// **'En almacén'**
  String get warehouseStatSkusHint;

  /// No description provided for @transferTitle.
  ///
  /// In es, this message translates to:
  /// **'Transferir stock'**
  String get transferTitle;

  /// No description provided for @transferOriginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Origen: {name}'**
  String transferOriginSubtitle(String name);

  /// No description provided for @transferScanTooltip.
  ///
  /// In es, this message translates to:
  /// **'Escanear código de barras'**
  String get transferScanTooltip;

  /// No description provided for @transferSelectProduct.
  ///
  /// In es, this message translates to:
  /// **'Elegir producto'**
  String get transferSelectProduct;

  /// No description provided for @transferChangeProduct.
  ///
  /// In es, this message translates to:
  /// **'Cambiar producto'**
  String get transferChangeProduct;

  /// No description provided for @transferPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar producto a transferir'**
  String get transferPickerTitle;

  /// No description provided for @transferPickerSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o SKU...'**
  String get transferPickerSearchHint;

  /// No description provided for @transferPickerEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get transferPickerEmpty;

  /// No description provided for @transferProductMetaUnit.
  ///
  /// In es, this message translates to:
  /// **'Unidad: {unit}'**
  String transferProductMetaUnit(String unit);

  /// No description provided for @transferAvailableInOrigin.
  ///
  /// In es, this message translates to:
  /// **'Disponible en origen: {value}'**
  String transferAvailableInOrigin(String value);

  /// No description provided for @transferQuantityTitle.
  ///
  /// In es, this message translates to:
  /// **'Cantidad a transferir'**
  String get transferQuantityTitle;

  /// No description provided for @transferMax.
  ///
  /// In es, this message translates to:
  /// **'Máx: {value}'**
  String transferMax(String value);

  /// No description provided for @transferQuantityOf.
  ///
  /// In es, this message translates to:
  /// **'/ {value}'**
  String transferQuantityOf(String value);

  /// No description provided for @transferQtyMax.
  ///
  /// In es, this message translates to:
  /// **'Máx'**
  String get transferQtyMax;

  /// No description provided for @transferOriginLabel.
  ///
  /// In es, this message translates to:
  /// **'Ubicación de origen'**
  String get transferOriginLabel;

  /// No description provided for @transferDestinationLabel.
  ///
  /// In es, this message translates to:
  /// **'Ubicación de destino'**
  String get transferDestinationLabel;

  /// No description provided for @transferCurrentStock.
  ///
  /// In es, this message translates to:
  /// **'Stock actual: {value}'**
  String transferCurrentStock(String value);

  /// No description provided for @transferLocationWithRack.
  ///
  /// In es, this message translates to:
  /// **'{name} (Pasillo {rack})'**
  String transferLocationWithRack(String name, String rack);

  /// No description provided for @transferNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get transferNoteLabel;

  /// No description provided for @transferNoteHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Reposición de vitrina / pedido urgente'**
  String get transferNoteHint;

  /// No description provided for @transferCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get transferCancel;

  /// No description provided for @transferConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar transferencia'**
  String get transferConfirm;

  /// No description provided for @transferSuccess.
  ///
  /// In es, this message translates to:
  /// **'Transferencia registrada'**
  String get transferSuccess;

  /// No description provided for @transferScanNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró un producto con ese código.'**
  String get transferScanNotFound;

  /// No description provided for @transferNoProducts.
  ///
  /// In es, this message translates to:
  /// **'No hay productos disponibles.'**
  String get transferNoProducts;

  /// No description provided for @transferNeedTwoLocations.
  ///
  /// In es, this message translates to:
  /// **'Necesitas al menos dos ubicaciones para transferir.'**
  String get transferNeedTwoLocations;

  /// No description provided for @transferNoReason.
  ///
  /// In es, this message translates to:
  /// **'No hay un motivo disponible para esta transferencia.'**
  String get transferNoReason;

  /// No description provided for @transferStockError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el stock del producto.'**
  String get transferStockError;

  /// No description provided for @transferExpiredTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmar transferencia con vencidos'**
  String get transferExpiredTitle;

  /// No description provided for @transferExpiredMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta transferencia incluye lotes vencidos. ¿Quieres continuar?'**
  String get transferExpiredMessage;

  /// No description provided for @transferExpiredConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get transferExpiredConfirm;

  /// No description provided for @transferErrorInsufficientStock.
  ///
  /// In es, this message translates to:
  /// **'Stock insuficiente en la ubicación de origen.'**
  String get transferErrorInsufficientStock;

  /// No description provided for @transferErrorSameLocation.
  ///
  /// In es, this message translates to:
  /// **'El origen y el destino deben ser diferentes.'**
  String get transferErrorSameLocation;

  /// No description provided for @transferErrorTextRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe una nota para este motivo.'**
  String get transferErrorTextRequired;

  /// No description provided for @transferErrorInvalid.
  ///
  /// In es, this message translates to:
  /// **'Los datos de la transferencia no son válidos.'**
  String get transferErrorInvalid;

  /// No description provided for @transferErrorForbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para transferir stock.'**
  String get transferErrorForbidden;

  /// No description provided for @transferErrorOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu internet e inténtalo de nuevo.'**
  String get transferErrorOffline;

  /// No description provided for @transferErrorUnknown.
  ///
  /// In es, this message translates to:
  /// **'No se pudo registrar la transferencia. Inténtalo de nuevo.'**
  String get transferErrorUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
