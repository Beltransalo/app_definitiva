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
